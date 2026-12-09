; =============================================================================
; RC759 Piccoline XIOS — Modul DISK: Floppydisk (WD2797), M-disk, Winchester & DPH/DPB/BCB
; =============================================================================

.186
OPTION CASEMAP:NONE

INCLUDE hardware.inc
INCLUDE xios.inc

XIOS SEGMENT BYTE PUBLIC 'CODE'
XIOS ENDS
XIOS_CB SEGMENT WORD PUBLIC 'CODE'
XIOS_CB ENDS
XIOS_GRP GROUP XIOS, XIOS_CB

PUBLIC dph_drive_a
PUBLIC dph_drive_b
PUBLIC dph_drive_m
PUBLIC fdc_active_drive_fcr
PUBLIC fdc_dirbcb_drive_a
PUBLIC fdc_dma_buf_seg
PUBLIC fdc_dpb_m_param
PUBLIC fdc_drive_unit_map
PUBLIC fdc_dtabcb_drive_a
PUBLIC fdc_int10_handler
PUBLIC fdc_int11_handler
PUBLIC fdc_motor_timeout_tick
PUBLIC fdc_recalibrate_all_drives
PUBLIC fdc_transfer_isr
PUBLIC int28_fn_05_recalibrate
PUBLIC int28_fn_06_reserved
PUBLIC int28_fn_07_reserved
PUBLIC int28_fn_08_step_in
PUBLIC int28_fn_09_step_out
PUBLIC int28_fn_10_write_track
PUBLIC int28_fn_11_read_track
PUBLIC int28_fn_13_disk_stats
PUBLIC int28_fn_14_reserved
PUBLIC io_flushbuf
PUBLIC io_read
PUBLIC io_seldsk
PUBLIC io_write
PUBLIC xios_nmi_handler

XIOS SEGMENT BYTE PUBLIC 'CODE'
    ASSUME CS:XIOS_GRP, DS:XIOS_GRP
    EXTRN crt_82730_cb_status:BYTE
    EXTRN dpc_reserve_fdc:NEAR
    EXTRN eoi_helper:NEAR
    EXTRN rtm_process_svc_call:NEAR
    EXTRN rtm_set_flag:NEAR
    EXTRN rtm_timer_wait:NEAR
    EXTRN xios_diag_enter_menu:NEAR
    EXTRN xios_fdc_reserve_flag:BYTE
    EXTRN xios_isr_exit_dispatch:NEAR
    EXTRN xios_mx_dma0_msg:NEAR
    EXTRN xios_mx_dma1_msg:NEAR
    EXTRN xios_nvram_table:BYTE
    EXTRN xios_switch_to_priv_stack:NEAR
    EXTRN xios_sysdat_segment_val:NEAR
    EXTRN xt_door:BYTE

; =============================================================================
; Sektion 5: Floppydisk Driver (Fælles for XIOS1 og XIOS4)
; DRI disk I/O struktur: DRI xios.a86 p. 66-83 (Disk I/O + Disk I/O Data)
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
; WD2797 FDC: Western Digital WD179X-01 Data Sheet (WD279X er opadkompatibel variant)
;   http://www.bitsavers.org/components/westernDigital/FD179X-01_Data_Sheet_Oct1979.pdf
; RC759 diskformat: Piccoline Programmer's Guide v2, §8 (p. 97+)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=107
; =============================================================================
io_seldsk:
	mov ax, 0
	mov al, cl			; 0991E
	mov bx, offset fdc_drive_unit_map
	xlat byte ptr [bx]
	cmp al, 0
	je io_seldsk__seldsk_error
	test dl, 1
	je io_seldsk__calc_dph_offset
	mov dx, 0FFFEh
	stc
	rcl dx, cl
	and word ptr cs:[fdc_active_drive_mask], dx
	jmp near ptr io_seldsk__dph_found

io_seldsk__calc_dph_offset:		; 0993B
	mov dx, 1
	shl dx, cl
	or word ptr cs:[fdc_active_drive_mask], dx

io_seldsk__dph_found:			; 09945
	and al, (NOT FDC_CTRL_PRECOMP_EN) AND 0FFh	; sluk forhåndskomp.
	mov ah, al			; 09947
	and al, 0F0h
	mov al, ah			; 0994B
	mov bx, offset fdc_dpb_drive_a
	mov ch, cl			; 09950
	je io_seldsk__check_logged_in
	mov cl, 4
	shr al, cl
	mov bx, offset fdc_dpb_drive_b

io_seldsk__check_logged_in:		; 0995B
	dec al
	mov cl, 11h
	mul cl				; 0995F
	add ax, bx			; 09961
	push ax
	mov cl, ch			; 09964
	mov bx, offset dph_drive_a
	mov al, 14h
	mul cl				; 0996B
	add bx, ax			; 0996D
	pop ax
	mov word ptr [bx + 8], ax
	mov ax, bx			; 09973
	ret

io_seldsk__seldsk_error:		; 09976
	mov bx, ax			; 09976
	ret

io_read:
	mov bp, sp			; 09979
	mov al, 1
	cmp byte ptr [bp + 0Fh], 0
	jne io_read__read_start
	ret

io_read__read_start:			; 09984
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_read_ops
	call fdc_inc_stats_counter
	mov al, byte ptr [bp + 0Eh]
	mov cl, al			; 09990
	mov bx, offset fdc_drive_unit_map
	xlat byte ptr [bx]
	cmp al, 0
	jne io_read__read_dma_loop
	mov al, 1
	mov bl, al			; 0999C
	ret

io_read__read_dma_loop:			; 0999F
	cmp al, FDC_UNIT_MDISK		; M-disk enhedstype → direkte overførsel
	je io_read__read_done
	cmp al, FDC_UNIT_WDISK		; Winchester → næste sektor
	je io_read__read_next_sector
	jmp near ptr io_read__read_transfer_done

io_read__read_done:			; 099AA
	jmp near ptr fdc_dma_buf_loop

io_read__read_next_sector:		; 099AD
	jmp near ptr fdc_dma_alt_buf_loop

io_read__read_transfer_done:		; 099B0
	mov byte ptr cs:[fdc_rw_flags], 8
	and byte ptr cs:[fdc_rw_flags], al
	and al, (NOT FDC_CTRL_PRECOMP_EN) AND 0FFh	; sluk forhåndskomp.
	push ax
	mov bx, offset dph_drive_a
	mov al, 14h
	mul cl				; 099C3
	add ax, bx			; 099C5
	mov word ptr cs:[fdc_cur_dpb_ptr], ax
	mov si, ax			; 099CB
	mov bx, word ptr [si + 8]
	mov ax, word ptr [bx]
	mov word ptr cs:[fdc_cur_spt], ax
	mov al, byte ptr [bx + NVM_RTS_INITIAL]
	mov byte ptr cs:[fdc_cur_sector_shift], al
	mov ax, word ptr [bp + 8]
	mov bx, word ptr [bp + 6]
	call fdc_calc_phys_address_pair
	mov word ptr cs:[fdc_dma_command_word], 0AE66h
	pop ax
	and al, 0F0h
	mov bx, 0
	mov byte ptr cs:[fdc_retry_counter], 0
	je io_read__read_error_lookup
	mov bx, 2
	mov byte ptr cs:[fdc_retry_counter], 0Ah

io_read__read_error_lookup:		; 09A04
	call word ptr cs:[bx + fdc_op_jump_table]
	cmp byte ptr cs:[fdc_read_error_code], 0
	je io_read__read_error_exit

io_read__read_retry_step:		; 09A11
	cmp byte ptr cs:[fdc_retry_counter], 0Ah
	jae io_read__read_status_ok
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_read_retries
	call fdc_inc_stats_counter
	inc byte ptr cs:[fdc_retry_counter]
	jmp short io_read__read_retry_step

io_read__read_status_ok:		; 09A29
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_read_errors
	call fdc_inc_stats_counter

io_read__read_error_exit:		; 09A32
	mov al, byte ptr cs:[fdc_read_error_code]
	mov bl, al			; 09A36
	ret

io_write:
	mov bp, sp			; 09A39
	mov al, 1
	cmp byte ptr [bp + 0Fh], 0
	jne io_write__write_start
	ret

io_write__write_start:			; 09A44
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_write_ops
	call fdc_inc_stats_counter
	mov al, byte ptr [bp + 0Eh]
	mov cl, al			; 09A50
	mov bx, offset fdc_drive_unit_map
	xlat byte ptr [bx]
	cmp al, 0
	jne io_write__write_dma_loop
	mov al, 1
	mov bl, al			; 09A5C
	ret

io_write__write_dma_loop:		; 09A5F
	cmp al, 0C0h
	je io_write__write_done
	cmp al, 0D0h
	je io_write__write_next_sector
	jmp near ptr io_write__write_transfer_done

io_write__write_done:			; 09A6A
	jmp near ptr fdc_dma_buf_next

io_write__write_next_sector:		; 09A6D
	jmp near ptr fdc_dma_alt_buf_done

io_write__write_transfer_done:		; 09A70
	mov byte ptr cs:[fdc_rw_flags], 8
	and byte ptr cs:[fdc_rw_flags], al
	and al, (NOT FDC_CTRL_PRECOMP_EN) AND 0FFh	; sluk forhåndskomp.
	push ax
	mov bx, offset dph_drive_a
	mov al, 14h
	mul cl				; 09A83
	add ax, bx			; 09A85
	mov word ptr cs:[fdc_cur_dpb_ptr], ax
	mov si, ax			; 09A8B
	mov bx, word ptr [si + 8]
	mov ax, word ptr [bx]
	mov word ptr cs:[fdc_cur_spt], ax
	mov al, byte ptr [bx + NVM_RTS_INITIAL]
	mov byte ptr cs:[fdc_cur_sector_shift], al
	mov ax, word ptr [bp + 8]
	mov bx, word ptr [bp + 6]
	call fdc_calc_phys_address_pair
	mov word ptr cs:[fdc_dma_command_word], 76A6h
	pop ax
	and al, 0F0h
	mov bx, 0
	mov byte ptr cs:[fdc_retry_counter], 0
	je io_write__write_error_lookup
	mov bx, 2
	mov byte ptr cs:[fdc_retry_counter], 0Ah

io_write__write_error_lookup:		; 09AC4
	call word ptr cs:[bx + fdc_op_jump_table]
	cmp byte ptr cs:[fdc_write_error_code], 0
	je io_write__write_error_exit

io_write__write_retry_step:		; 09AD1
	cmp byte ptr cs:[fdc_retry_counter], 0Ah
	jae io_write__write_status_ok
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_write_retries
	call fdc_inc_stats_counter
	inc byte ptr cs:[fdc_retry_counter]
	jmp short io_write__write_retry_step

io_write__write_status_ok:		; 09AE9
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_write_errors
	call fdc_inc_stats_counter

io_write__write_error_exit:		; 09AF2
	mov al, byte ptr cs:[fdc_write_error_code]
	mov bl, al			; 09AF6
	ret

fdc_op_jump_table       dw fdc_exec_op_init
io_flushbuf:
	xor al, al			; 09AFB
	ret

fdc_exec_op_init:
	inc word ptr [bp + 0Ah]
	mov byte ptr cs:[fdc_op_in_progress], 1
	mov ah, byte ptr [bp + 0Eh]
	call fdc_select_drive_unit
	mov byte ptr cs:[fdc_multi_track_flag], 0

fdc_exec_prep_command:			; 09B13
	mov ax, word ptr cs:[fdc_cur_spt]
	sub ax, word ptr [bp + 0Ah]
	inc ax
	mov dl, byte ptr [bp + 0Fh]
	xor dh, dh			; 09B1E
	cmp ax, dx			; 09B20
	jae fdc_exec_prep_command__prep_retry
	mov word ptr cs:[fdc_sectors_to_transfer], ax
	sub dx, ax			; 09B28
	push dx
	call fdc_exec_command_check
	pop dx
	jb fdc_exec_prep_command__prep_exit
	mov byte ptr [bp + 0Fh], dl
	mov word ptr [bp + 0Ah], 1
	inc word ptr [bp + 0Ch]
	inc byte ptr cs:[fdc_multi_track_flag]
	jmp near ptr fdc_exec_prep_command

fdc_exec_prep_command__prep_retry:	; 09B44
	mov word ptr cs:[fdc_sectors_to_transfer], dx
	call fdc_exec_command_check

fdc_exec_prep_command__prep_exit:	; 09B4C
	mov ah, byte ptr [bp + 0Eh]
	call fdc_load_drive_timing_byte
	mov byte ptr cs:[fdc_op_in_progress], 0
	ret

fdc_exec_command_check:			; 09B59
	call xios_fdc_test_busy
	jae fdc_exec_command_check__check_drive_config
	call fdc_set_error_flags
	ret

fdc_exec_command_check__check_drive_config:	; 09B62
	mov ax, 1
	mov cl, byte ptr [bp + 0Eh]
	shl ax, cl
	and ax, word ptr cs:[fdc_active_drive_mask]
	jne fdc_exec_command_check__drive_ready_check
	mov bl, byte ptr [bp + 0Eh]
	xor bh, bh			; 09B74
	cmp byte ptr cs:[bx + fdc_drive_cur_cyl_table], 0FFh
	jne fdc_exec_command_check__send_fdc_cmd_byte

fdc_exec_command_check__drive_ready_check:	; 09B7E
	not ax
	and word ptr cs:[fdc_active_drive_mask], ax
	call xios_fdc_restore_track0
	jae fdc_exec_command_check__send_fdc_cmd_byte
	call fdc_set_error_flags
	ret

fdc_exec_command_check__send_fdc_cmd_byte:	; 09B8E
	cmp byte ptr cs:[fdc_multi_track_flag], 0
	jne fdc_exec_command_check__check_result_bytes
	mov ax, word ptr cs:[fdc_sectors_to_transfer]
	mov word ptr cs:[fdc_sectors_remaining], ax
	mov dx, PORT_FDC_DATA
	mov si, offset fdc_dma_descriptor_block
	call fdc_setup_dma_transfer_size
	call fdc_seek_track
	jae fdc_exec_command_check__calc_result_length
	call fdc_set_error_flags
	ret

fdc_exec_command_check__check_result_bytes:	; 09BB0
	mov ax, word ptr cs:[fdc_sectors_remaining]
	mov cl, byte ptr cs:[fdc_cur_sector_shift]
	add cl, 7
	shl ax, cl
	add word ptr cs:[fdc_dma_phys_addr_low], ax
	adc byte ptr cs:[fdc_dma_phys_addr_high], 0
	mov ax, word ptr cs:[fdc_sectors_to_transfer]
	mov word ptr cs:[fdc_sectors_remaining], ax
	mov dx, PORT_FDC_DATA
	mov si, offset fdc_dma_descriptor_block
	call fdc_setup_dma_transfer_size
	and byte ptr cs:[fdc_rw_flags], 8
	jne fdc_exec_command_check__read_result_status
	test word ptr [bp + 0Ch], 1
	jne fdc_exec_command_check__calc_result_length

fdc_exec_command_check__read_result_status:	; 09BE9
	call xios_fdc_step_in
	jae fdc_exec_command_check__calc_result_length
	call fdc_set_error_flags
	ret

fdc_exec_command_check__calc_result_length:	; 09BF2
	mov byte ptr cs:[fdc_cmd_byte_count], 1
	mov byte ptr cs:[fdc_sector_size_code], 0
	mov bx, 0FEFFh
	mov si, offset fdc_dma_descriptor_block
	and word ptr [si + 0Ah], bx
	cmp byte ptr [bp + 0Fh], 1
	je fdc_exec_command_check__result_transfer_loop
	mov byte ptr cs:[fdc_sector_size_code], 10h
	inc byte ptr cs:[fdc_cmd_byte_count]
	not bx
	mov si, offset fdc_dma_descriptor_block
	or word ptr [si + 0Ah], bx
	mov ax, word ptr cs:[fdc_cur_spt]
	sub ax, word ptr [bp + 0Ah]
	inc ax
	cmp ax, word ptr cs:[fdc_sectors_to_transfer]
	je fdc_exec_command_check__result_transfer_loop
	inc byte ptr cs:[fdc_cmd_byte_count]

fdc_exec_command_check__result_transfer_loop:	; 09C34
	mov byte ptr cs:[fdc_density_flag], 0
	test word ptr [bp + 0Ch], 1
	je fdc_exec_command_check__result_check_status
	and byte ptr cs:[fdc_rw_flags], 8
	jne fdc_exec_command_check__result_check_status
	mov byte ptr cs:[fdc_density_flag], 2

fdc_exec_command_check__result_check_status:	; 09C4F
	mov cx, 0Ah

fdc_exec_command_check__result_success:	; 09C52
	push cx
	cmp cx, 5
	jne fdc_exec_command_check__cmd_exec_retry
	call fdc_set_motor_enable
	call fdc_seek_track
	jae fdc_exec_command_check__cmd_exec_retry
	pop cx
	call fdc_set_error_flags
	ret

fdc_exec_command_check__cmd_exec_retry:	; 09C65
	cli
	call fdc_seek_track_zero
	sti
	xor al, al			; 09C6A
	call fdc_wait_dma_channel_ready
	xor al, al			; 09C6F
	call xios_dma_chan_ctrl
	mov ah, 4
	xor al, al			; 09C76
	call xios_dma_mask_reg
	mov si, offset fdc_dma_descriptor_block
	xor al, al			; 09C7E
	call fdc_send_dma_param_block
	cmp word ptr cs:[fdc_dma_command_word], 0AE66h
	jne fdc_exec_command_check__cmd_retry_delay
	call xios_fdc_cmd_read_sector
	mov al, 0
	call fdc_release_dma_channel
	call fdc_check_status_register
	mov bx, offset fdc_stats_read_retries
	jb fdc_exec_command_check__recalibrate_drive
	jmp near ptr fdc_exec_command_check__error_flag_set

fdc_exec_command_check__cmd_retry_delay:	; 09C9F
	call xios_fdc_read_track_reg
	mov al, 0
	call fdc_release_dma_channel
	call fdc_check_completion_status
	mov bx, offset fdc_stats_write_retries
	jb fdc_exec_command_check__recalibrate_drive
	jmp near ptr fdc_exec_command_check__error_flag_set

fdc_exec_command_check__recalibrate_drive:	; 09CB2
	mov al, byte ptr [bp + 0Eh]
	call fdc_inc_stats_counter
	inc byte ptr cs:[fdc_retry_counter]
	pop cx
	dec cx
	je fdc_exec_command_check__exec_error_exit
	jmp near ptr fdc_exec_command_check__result_success

fdc_exec_command_check__error_flag_set:	; 09CC4
	pop cx
	clc
	ret

fdc_exec_command_check__exec_error_exit:	; 09CC7
	stc
	ret

fdc_set_error_flags:			; 09CC9
	mov byte ptr cs:[fdc_read_error_code], 1
	mov byte ptr cs:[fdc_write_error_code], 1
	stc
	ret

fdc_inc_stats_counter:			; 09CD7
	mov cl, al			; 09CD7
	mov ax, 1
	shl ax, cl
	test word ptr cs:[fdc_drive_ready_mask], ax
	je fdc_inc_stats_counter__ret
	shl cl, 1
	xor ch, ch			; 09CE7
	mov si, cx			; 09CE9
	inc word ptr [bx + si]
fdc_inc_stats_counter__ret:		; 09CED
	ret

fdc_clear_stats_counters:		; 09CEE
	mov cl, byte ptr [bp + 0Eh]
	mov al, cl			; 09CF1
	mov ax, 1
	shl ax, cl
	test word ptr cs:[fdc_drive_ready_mask], ax
	je fdc_clear_stats_counters__stats_done
	shl cl, 1
	xor ch, ch			; 09D01
	mov si, cx			; 09D03
	mov cx, 8
	mov al, 1

fdc_clear_stats_counters__stats_clear_loop:	; 09D0A
	test byte ptr cs:[fdc_status_reg_0], al
	je fdc_clear_stats_counters__stats_next_entry
	inc word ptr [bx + si]

fdc_clear_stats_counters__stats_next_entry:	; 09D13
	add si, 4
	shl al, 1
	loop fdc_clear_stats_counters__stats_clear_loop

fdc_clear_stats_counters__stats_done:	; 09D1A
	ret

fdc_select_drive_unit:			; 09D1B
	cli
	push ax
	call dpc_reserve_fdc
	pop ax
	sti
	mov cl, ah			; 09D22
	mov ch, 2
	shl ch, cl
	and ch, byte ptr cs:[fdc_active_drive_fcr]
	mov al, 2
	and ah, 1
	je fdc_select_drive_unit__drive_unit_selected
	shl al, 1

fdc_select_drive_unit__drive_unit_selected:	; 09D36
	cli
	mov byte ptr cs:[fdc_motor_timeout_counter], 0
	sti
	or al, ah			; 09D3E
	mov ah, byte ptr cs:[fdc_active_drive_fcr]
	and ah, (NOT FDC_CTRL_DRIVE_B) AND 0FFh	; vælg drev A
	or al, ah			; 09D48
	mov byte ptr cs:[fdc_active_drive_fcr], al

fdc_fcr_setup:				; 09D4E
	mov dx, PORT_FDC_CTRL
	out dx, al
	cmp ch, 0
	jne fdc_fcr_setup__ret
	mov dx, 3Ch
	mov cl, RTM_SVC_SLEEP
	pusha				; 09D5C  60
	call rtm_process_svc_call
	popa				; 09D60  61
fdc_fcr_setup__ret:			; 09D61
	ret

; -----------------------------------------------------------------------------
; Diskettedrev Motor Timeout Nedtælling (Kaldes hvert sekund af RTC-afbrydelsen)
; Tæller inaktivitetstimeren i cs:0x376D ned. Når timeren når 0, slukkes motoren
; for Drev A/B via PORT_FDC_CTRL (0x0288), jvf. NVRAM byte 20.
; -----------------------------------------------------------------------------
fdc_motor_timeout_tick:
	cmp byte ptr cs:[fdc_motor_timeout_counter], 0
	je fdc_motor_timeout_tick__motor_timeout_exit
	dec byte ptr cs:[fdc_motor_timeout_counter]
	jne fdc_motor_timeout_tick__motor_timeout_exit
	push bx
	push ax
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + NVM_FLOPPY_TIMEOUT]
	cmp al, 5
	pop ax
	pop bx
	jb fdc_motor_timeout_tick__motor_off_check
	mov ah, 0
	call fdc_deselect_drive_unit
	mov ah, 1
	call fdc_deselect_drive_unit

fdc_motor_timeout_tick__motor_off_check:	; 09D89
	mov byte ptr cs:[xt_door], 0FFh
	mov di, offset dph_drive_a
	mov byte ptr [di + 5], 0FFh
	mov di, offset dph_drive_b
	mov byte ptr [di + 5], 0FFh
	mov byte ptr cs:[xios_fdc_reserve_flag], 0FFh

fdc_motor_timeout_tick__motor_timeout_exit:	; 09DA3
	ret

fdc_deselect_drive_unit:		; 09DA4
	mov al, (NOT FDC_CTRL_MOTOR_A) AND 0FFh	; sluk motor A
	and ah, 1
	je fdc_deselect_drive_unit__deselect_port_write
	mov al, (NOT FDC_CTRL_MOTOR_B) AND 0FFh	; sluk motor B

fdc_deselect_drive_unit__deselect_port_write:	; 09DAD
	and al, byte ptr cs:[fdc_active_drive_fcr]
	mov byte ptr cs:[fdc_active_drive_fcr], al
	mov dx, PORT_FDC_CTRL
	out dx, al
	ret

fdc_load_drive_timing_byte:		; 09DBB
	cli
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + NVM_FLOPPY_TIMEOUT]
	mov byte ptr cs:[fdc_motor_timeout_counter], al
	sti
	ret

fdc_recalibrate_all_drives:		; 09DC8
	cmp byte ptr cs:[fdc_op_in_progress], 1
	je fdc_fcr_write_direct

fdc_seek_track_zero:			; 09DD0
	test byte ptr cs:[fdc_drive_unit_map], 0Fh
	je fdc_seek_track_zero__seek_drive_b
	mov di, offset dph_drive_a
	mov al, byte ptr cs:[fdc_active_drive_fcr]
	and al, (NOT FDC_CTRL_DRIVE_B) AND 0FFh	; vælg drev A
	mov ah, 2
	call xios_fdc_select_drive

fdc_seek_track_zero__seek_drive_b:	; 09DE6
	test byte ptr cs:[fdc_drive_b_unit_map], 0Fh
	je fdc_seek_track_zero__seek_zero_done
	mov di, offset dph_drive_b
	mov al, byte ptr cs:[fdc_active_drive_fcr]
	or al, 1
	mov ah, 4
	call xios_fdc_select_drive

fdc_seek_track_zero__seek_zero_done:	; 09DFC
	mov al, byte ptr cs:[fdc_active_drive_fcr]

fdc_fcr_write:				; 09E00
	mov dx, PORT_FDC_CTRL
	out dx, al

fdc_fcr_write_direct:			; 09E04
	ret

xios_fdc_select_drive:			; 09E05
	test al, ah
	je xios_fdc_select_drive__ret
	mov dx, PORT_FDC_CTRL
	out dx, al
	mov dx, PORT_FDC_CMD
	in al, dx
	test al, FDC_ST_NOT_READY	; bit 7 = drev ikke klar
	je xios_fdc_select_drive__ret
	mov byte ptr cs:[xt_door], 0FFh
	mov byte ptr [di + 5], 0FFh
	xor byte ptr cs:[fdc_active_drive_fcr], ah
xios_fdc_select_drive__ret:		; 09E24
	ret

fdc_set_motor_enable:			; 09E25
	mov ah, (NOT FDC_CTRL_MOTOR_A) AND 0FFh	; sluk motor A
	cmp byte ptr [bp + 0Eh], 0
	je fdc_set_motor_enable__motor_enable_port_write
	mov ah, (NOT FDC_CTRL_MOTOR_B) AND 0FFh	; sluk motor B

fdc_set_motor_enable__motor_enable_port_write:	; 09E2F
	mov al, byte ptr cs:[fdc_active_drive_fcr]
	mov dx, PORT_FDC_CTRL
	and al, ah			; 09E36
	out dx, al
	not ah
	or al, ah			; 09E3B
	out dx, al
	mov dx, 3Ch
	mov cl, RTM_SVC_SLEEP
	pusha				; 09E43  60
	call rtm_process_svc_call
	popa				; 09E47  61

xios_fdc_restore_track0:		; 09E48
	mov dx, PORT_FDC_CMD
	mov al, 0Ch
	out dx, al
	call fdc_wait
	xor bh, bh			; 09E51
	test byte ptr cs:[fdc_status_reg_0], 4
	mov bl, byte ptr [bp + 0Eh]
	mov byte ptr cs:[bx + fdc_drive_cur_cyl_table], 0
	jne xios_fdc_restore_track0__seek_retry
	mov byte ptr cs:[bx + fdc_drive_cur_cyl_table], 0FFh

xios_fdc_restore_track0__seek_retry:	; 09E6A
	clc
	test byte ptr cs:[fdc_status_reg_0], FDC_ST_SEEK_ERR
	je xios_fdc_restore_track0__ret
	stc
xios_fdc_restore_track0__ret:		; 09E74
	ret

; -----------------------------------------------------------------------------
; WD2797 Søg Spor (Seek Track med op til 3 retries)
; Skriver målspor til PORT_FDC_DATA (0x286) og sender Type I SEEK-kommando (0x1C)
; til PORT_FDC_CMD (0x280) med 6 ms steprate og verifikation.
; WD179X datasheet (WD279X kompatibel): http://www.bitsavers.org/components/westernDigital/FD179X-01_Data_Sheet_Oct1979.pdf
; -----------------------------------------------------------------------------
fdc_seek_track:
	mov cx, 3

fdc_seek_track__seek_to_cylinder:	; 09E78
	push cx
	mov bl, byte ptr [bp + 0Eh]
	xor bh, bh			; 09E7C
	mov al, byte ptr cs:[bx + fdc_drive_cur_cyl_table]
	cmp al, 0FFh
	je fdc_seek_track__seek_direction_out
	mov dx, PORT_FDC_TRACK
	out dx, al

fdc_seek_track__seek_direction_out:	; 09E8B
	mov ax, word ptr [bp + 0Ch]
	and byte ptr cs:[fdc_rw_flags], 8
	jne fdc_seek_track__seek_step_loop
	shr ax, 1

fdc_seek_track__seek_step_loop:		; 09E98
	mov dx, PORT_FDC_DATA
	out dx, al
	push ax
	mov al, 1Ch
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	xor bh, bh			; 09EA6
	pop ax
	mov bl, byte ptr [bp + 0Eh]
	mov byte ptr cs:[bx + fdc_drive_cur_cyl_table], al
	test byte ptr cs:[fdc_status_reg_0], FDC_ST_ERR_MASK
	clc
	pop cx
	je fdc_seek_track__ret
	mov byte ptr cs:[bx + fdc_drive_cur_cyl_table], 0FFh
	push cx
	call fdc_set_motor_enable
	pop cx
	loop fdc_seek_track__seek_to_cylinder
	stc
fdc_seek_track__ret:			; 09EC9
	ret

xios_fdc_step_in:			; 09ECA
	mov al, 5Ch
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	xor bh, bh			; 09ED3
	mov bl, byte ptr [bp + 0Eh]
	inc byte ptr cs:[bx + fdc_drive_cur_cyl_table]
	test byte ptr cs:[fdc_status_reg_0], FDC_ST_ERR_MASK
	clc
	je xios_fdc_step_in__ret
	mov byte ptr cs:[bx + fdc_drive_cur_cyl_table], 0FFh
	call xios_fdc_restore_track0
	call fdc_seek_track
xios_fdc_step_in__ret:			; 09EF2
	ret

xios_fdc_cmd_read_sector:		; 09EF3
	mov ax, word ptr [bp + 0Ah]
	mov dx, PORT_FDC_SECTOR
	out dx, al
	mov al, 88h
	or al, byte ptr cs:[fdc_density_flag]
	or al, byte ptr cs:[fdc_sector_size_code]

fdc_send_cmd:				; 09F06
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	ret

xios_fdc_read_track_reg:		; 09F0E
	mov ah, byte ptr cs:[fdc_active_drive_fcr]
	and ah, 0EFh
	mov dx, PORT_FDC_TRACK
	in al, dx
	cmp al, 2Ah
	jb xios_fdc_read_track_reg__read_track_wait
	or ah, 10h

xios_fdc_read_track_reg__read_track_wait:	; 09F21
	mov al, ah			; 09F21
	mov byte ptr cs:[fdc_active_drive_fcr], al
	mov dx, PORT_FDC_CTRL
	out dx, al
	mov ax, word ptr [bp + 0Ah]
	mov dx, PORT_FDC_SECTOR
	out dx, al
	mov al, 0A8h
	or al, byte ptr cs:[fdc_density_flag]
	or al, byte ptr cs:[fdc_sector_size_code]
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	ret
	mov al, 0D8h
	mov dx, PORT_FDC_CMD
	out dx, al
	ret

fdc_wait:				; 09F4D
	mov byte ptr cs:[fdc_wait_flag], 1
	mov dx, 8
	call rtm_timer_wait
	ret

; -----------------------------------------------------------------------------
; WD2797 Diskettedrev Afbrydelsesrutine (Floppy ISR, IR0 / Vektor 0x80)
; 1. Læser FDC status fra PORT_FDC_CMD (0x280).
; 2. Sender Type IV FORCE INTERRUPT (0xD0) for at afslutte kommandoen.
; 3. Læser PORT_PCB_DMA0_CNT (0xFFC8) for at verificere fuldført DMA transfer.
; WD179X datasheet: http://www.bitsavers.org/components/westernDigital/FD179X-01_Data_Sheet_Oct1979.pdf
; 4. Kvitterer med EOI via eoi_helper.
; 5. Vækker den ventende proces ved at signalere Flag 8 ("Floppy disk flag").
; -----------------------------------------------------------------------------
fdc_transfer_isr:
	call xios_switch_to_priv_stack
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	mov dx, PORT_FDC_CMD
	in al, dx
	mov byte ptr cs:[fdc_status_reg_0], al
	mov al, FDC_CMD_FORCE_INT
	out dx, al
	mov cx, 9

fdc_transfer_isr__transfer_complete:	; 09F70
	loop fdc_transfer_isr__transfer_complete
	in al, dx
	mov dx, PORT_PCB_DMA0_CNT
	in ax, dx
	mov word ptr cs:[fdc_status_reg_1_2], ax
	call eoi_helper
	cmp byte ptr cs:[fdc_wait_flag], 1
	jne fdc_transfer_isr__transfer_error
	mov byte ptr cs:[fdc_wait_flag], 0
	mov dx, 8
	call rtm_set_flag

fdc_transfer_isr__transfer_error:	; 09F92
	jmp near ptr xios_isr_exit_dispatch

xios_fdc_test_busy:			; 09F95
	mov dx, PORT_FDC_CMD
	in al, dx
	and al, 81h
	clc
	je xios_fdc_test_busy__ret
	stc
xios_fdc_test_busy__ret:		; 09F9F
	ret

fdc_check_status_register:		; 09FA0
	mov byte ptr cs:[fdc_read_error_code], 0
	mov al, byte ptr cs:[fdc_status_reg_0]
	test al, 0BFh
	jne fdc_check_status_register__status_error_lookup
	cmp word ptr cs:[fdc_status_reg_1_2], 0
	jne fdc_check_status_register__status_error_lookup
	clc
	ret

fdc_check_status_register__status_error_lookup:	; 09FB8
	mov bx, offset fdc_stats_seek_errors
	call fdc_clear_stats_counters
	inc byte ptr cs:[fdc_read_error_code]
	stc
	ret

fdc_check_completion_status:		; 09FC5
	mov byte ptr cs:[fdc_write_error_code], 0
	mov al, byte ptr cs:[fdc_status_reg_0]
	test al, 0FFh
	jne fdc_check_completion_status__completion_error_lookup
	cmp word ptr cs:[fdc_status_reg_1_2], 0
	jne fdc_check_completion_status__completion_error_lookup
	clc
	ret

fdc_check_completion_status__completion_error_lookup:	; 09FDD
	mov bx, offset fdc_stats_recal_errors
	call fdc_clear_stats_counters
	mov byte ptr cs:[fdc_write_error_code], 1
	mov al, byte ptr cs:[fdc_status_reg_0]
	test al, FDC_ST_WRITE_FAULT	; bit 6 = skrivefejl / skrivebeskyttet
	je fdc_check_completion_status__completion_status_exit
	mov byte ptr cs:[fdc_write_error_code], 2

fdc_check_completion_status__completion_status_exit:	; 09FF7
	stc
	ret

int28_fn_05_recalibrate:		; 09FF9
	mov byte ptr cs:[fdc_op_in_progress], 1
	mov bp, sp			; 09FFF
	mov ah, byte ptr [bp + 14h]
	call fdc_select_drive_unit
	mov al, 0Ch
	and al, (NOT FDC_CTRL_MOTOR_B) AND 0FFh	; sluk motor B

fdc_read_path:				; 0A00B
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	jmp near ptr fdc_track_rw_common_exit

int28_fn_06_reserved:			; 0A015
	ret

int28_fn_07_reserved:			; 0A016
	ret

int28_fn_08_step_in:			; 0A017
	mov byte ptr cs:[fdc_op_in_progress], 1
	mov bp, sp			; 0A01D
	mov ah, byte ptr [bp + 14h]
	call fdc_select_drive_unit
	mov al, 5Ch
	and al, (NOT FDC_CTRL_MOTOR_B) AND 0FFh	; sluk motor B
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	jmp near ptr fdc_track_rw_common_exit

int28_fn_09_step_out:			; 0A033
	ret

int28_fn_10_write_track:		; 0A034
	mov byte ptr cs:[fdc_op_in_progress], 1
	mov bp, sp			; 0A03A
	mov ax, word ptr [bp + 0Ch]
	mov bx, word ptr [bp + 0Ah]
	call fdc_calc_phys_address_pair
	mov word ptr cs:[fdc_dma_command_word], 76A6h
	xor al, al			; 0A04C
	call fdc_wait_dma_channel_ready
	xor al, al			; 0A051
	call xios_dma_chan_ctrl
	mov ah, 4
	xor al, al			; 0A058
	call xios_dma_mask_reg
	mov ah, byte ptr [bp + 14h]
	call fdc_select_drive_unit
	mov byte ptr cs:[fdc_write_error_code], 1
	call xios_fdc_test_busy
	jae int28_fn_10_write_track__write_track_prep
	jmp near ptr int28_fn_10_write_track__write_track_done

int28_fn_10_write_track__write_track_prep:	; 0A071
	mov ax, word ptr [bp + 0Eh]
	mov dx, PORT_FDC_DATA
	mov si, offset fdc_dma_descriptor_block
	call fdc_setup_dma_descriptor
	mov byte ptr cs:[fdc_sector_size_code], 0
	mov byte ptr cs:[fdc_cmd_byte_count], 0
	mov byte ptr cs:[fdc_density_flag], 0
	cmp byte ptr [bp + 12h], 0
	je int28_fn_10_write_track__write_track_status
	mov byte ptr cs:[fdc_density_flag], 2

int28_fn_10_write_track__write_track_status:	; 0A09B
	mov si, offset fdc_dma_descriptor_block
	xor al, al			; 0A09E
	call fdc_send_dma_param_block
	mov al, 0F4h
	call xios_fdc_send_cmd_wait

int28_fn_10_write_track__write_track_done:	; 0A0A8
	xor al, al			; 0A0A8
	call fdc_release_dma_channel
	jmp near ptr fdc_track_rw_common_exit

xios_fdc_send_cmd_wait:			; 0A0B0
	mov dl, byte ptr [bp + 12h]
	shl dl, 1
	or al, dl			; 0A0B5
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	ret

int28_fn_11_read_track:			; 0A0BF
	mov byte ptr cs:[fdc_op_in_progress], 1
	mov bp, sp			; 0A0C5
	mov ax, word ptr [bp + 0Ch]
	mov bx, word ptr [bp + 0Ah]
	call fdc_calc_phys_address_pair
	mov word ptr cs:[fdc_dma_command_word], 0AE66h
	xor al, al			; 0A0D7
	call fdc_wait_dma_channel_ready
	xor al, al			; 0A0DC
	call xios_dma_chan_ctrl
	mov ah, 4
	xor al, al			; 0A0E3
	call xios_dma_mask_reg
	mov ah, byte ptr [bp + 14h]
	call fdc_select_drive_unit
	mov byte ptr cs:[fdc_write_error_code], 1
	call xios_fdc_test_busy
	jae int28_fn_11_read_track__read_track_prep
	jmp near ptr int28_fn_11_read_track__read_track_done

int28_fn_11_read_track__read_track_prep:	; 0A0FC
	mov ax, word ptr [bp + 0Eh]
	mov dx, PORT_FDC_DATA
	mov si, offset fdc_dma_descriptor_block
	call fdc_setup_dma_descriptor
	mov byte ptr cs:[fdc_sector_size_code], 0
	mov byte ptr cs:[fdc_cmd_byte_count], 0
	mov byte ptr cs:[fdc_density_flag], 0
	cmp byte ptr [bp + 12h], 0
	je int28_fn_11_read_track__read_track_status
	mov byte ptr cs:[fdc_density_flag], 2

int28_fn_11_read_track__read_track_status:	; 0A126
	mov si, offset fdc_dma_descriptor_block
	xor al, al			; 0A129
	call fdc_send_dma_param_block
	mov al, 0E4h
	call xios_fdc_send_cmd_wait

int28_fn_11_read_track__read_track_done:	; 0A133
	xor al, al			; 0A133
	call fdc_release_dma_channel
	jmp near ptr fdc_track_rw_common_exit
	ret

fdc_track_rw_common_exit:		; 0A13C
	mov ah, byte ptr [bp + 14h]
	call fdc_load_drive_timing_byte
	mov al, byte ptr cs:[fdc_status_reg_0]
	mov byte ptr cs:[fdc_op_in_progress], 0
	ret

int28_fn_13_disk_stats:			; 0A14D
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov ax, offset fdc_stats_read_ops
	ret

int28_fn_14_reserved:			; 0A156
	ret

fdc_dma_buf_seg         db 00h, 00h	; 0A157  ..

fdc_dma_buf_loop:			; 0A159
	call fdc_calc_dma_buffer_offset
	push es
	les di, dword ptr [bp + 6]
	xor si, si			; 0A160
	push ds
	mov ds, bx
	rep movsw
	pop ds
	pop es
	xor ax, ax			; 0A169
	ret

fdc_dma_buf_next:			; 0A16C
	call fdc_calc_dma_buffer_offset
	push es
	mov es, bx
	xor di, di			; 0A172
	push ds
	lds si, dword ptr [bp + 6]
	rep movsw
	pop ds
	pop es
	xor ax, ax			; 0A17C
	ret

fdc_calc_dma_buffer_offset:		; 0A17F
	mov bx, word ptr [bp + 0Ch]
	mov cl, 3
	shl bx, cl
	mov cx, word ptr [bp + 0Ah]
	add bx, cx			; 0A189
	mov cl, 3
	shl bx, cl
	add bx, word ptr cs:[fdc_dma_buf_seg]
	mov cx, 40h
	mov al, byte ptr [bp + 0Fh]
	xor ah, ah			; 0A19A
	mul cx				; 0A19C
	mov cx, ax			; 0A19E
	cld
	ret

fdc_mdisk_dma_seg       db 00h		; 0A1A2  .
	inc ax

fdc_dma_alt_buf_loop:			; 0A1A4
	call fdc_calc_dma_alt_buffer_offset
	push es
	les di, dword ptr [bp + 6]
	xor si, si			; 0A1AB
	push ds
	mov ds, bx

fdc_dma_alt_buf_loop__alt_buf_next:	; 0A1B0
	mov ax, word ptr [si]
	lodsw
	stosw
	loop fdc_dma_alt_buf_loop__alt_buf_next
	pop ds
	pop es
	xor ax, ax			; 0A1B8
	ret

fdc_dma_alt_buf_done:			; 0A1BB
	mov ax, 1
	ret

fdc_calc_dma_alt_buffer_offset:		; 0A1BF
	mov bx, word ptr [bp + 0Ch]
	mov cl, 3
	shl bx, cl
	mov cx, word ptr [bp + 0Ah]
	add bx, cx			; 0A1C9
	mov cl, 3
	shl bx, cl
	add bx, word ptr cs:[fdc_mdisk_dma_seg]
	mov cx, 40h
	mov al, byte ptr [bp + 0Fh]
	xor ah, ah			; 0A1DA
	mul cx				; 0A1DC
	mov cx, ax			; 0A1DE
	cld
	ret

fdc_setup_dma_transfer_size:		; 0A1E2
	mov cl, byte ptr cs:[fdc_cur_sector_shift]
	add cl, 7
	shl ax, cl

fdc_setup_dma_descriptor:		; 0A1EC
	mov word ptr [si + 8], ax
	mov ax, word ptr cs:[fdc_dma_command_word]
	mov word ptr [si + 0Ah], ax
	mov bl, byte ptr cs:[fdc_dma_phys_addr_high]
	xor bh, bh			; 0A1FB
	cmp ax, 0AE66h
	mov ax, word ptr cs:[fdc_dma_phys_addr_low]
	je fdc_setup_dma_descriptor__descriptor_direct
	mov word ptr [si], 0
	mov word ptr [si + 2], dx
	mov word ptr [si + 4], bx
	mov word ptr [si + 6], ax
	ret

fdc_setup_dma_descriptor__descriptor_direct:	; 0A214
	mov word ptr [si], bx
	mov word ptr [si + 2], ax
	mov word ptr [si + 4], 0
	mov word ptr [si + 6], dx
	ret

fdc_calc_phys_address_pair:		; 0A222
	mov cl, 4
	rol ax, cl
	mov ch, al			; 0A226
	and al, 0F0h
	add ax, bx			; 0A22A
	adc ch, 0
	and ch, 0Fh
	mov word ptr cs:[fdc_dma_phys_addr_low], ax
	mov byte ptr cs:[fdc_dma_phys_addr_high], ch
	ret

fdc_send_dma_param_block:		; 0A23C
	cli
	mov di, offset fdc_dma_ch0_ctrl_block
	test al, 1
	je fdc_send_dma_param_block__send_dma_ch1
	mov di, offset fdc_dma_ch1_ctrl_block

fdc_send_dma_param_block__send_dma_ch1:	; 0A247
	mov cx, 6

fdc_send_dma_param_block__dma_send_param_loop:	; 0A24A
	mov dx, word ptr [di]
	mov ax, word ptr [si]
	out dx, ax
	inc di
	inc di
	inc si
	inc si
	loop fdc_send_dma_param_block__dma_send_param_loop
	sti
	ret

fdc_wait_dma_channel_ready:		; 0A257
	mov dx, offset xios_mx_dma0_msg
	or al, al			; 0A25A
	je fdc_wait_dma_channel_ready__dma_channel_wait_call
	mov dx, offset xios_mx_dma1_msg

fdc_wait_dma_channel_ready__dma_channel_wait_call:	; 0A261
	pusha				; 0A261  60
	mov cl, RTM_SVC_MX_REQUEST
	call rtm_process_svc_call
	popa				; 0A267  61
	cli
	mov ah, 1
	mov cl, al			; 0A26B
	shl ah, cl
	xor byte ptr cs:[fdc_dma_channel_mask], ah
	sti
	ret

fdc_release_dma_channel:		; 0A276
	cli
	mov ah, 1
	mov cl, al			; 0A279
	shl ah, cl
	or byte ptr cs:[fdc_dma_channel_mask], ah
	mov dx, offset xios_mx_dma0_msg
	or al, al			; 0A285
	je fdc_release_dma_channel__dma_release_ch1
	mov dx, offset xios_mx_dma1_msg

fdc_release_dma_channel__dma_release_ch1:	; 0A28C
	pusha				; 0A28C  60
	mov cl, RTM_SVC_MX_RELEASE
	call rtm_process_svc_call
	popa				; 0A292  61
	sti
	ret

xios_dma_chan_ctrl:			; 0A295
	or al, 0Ah
	out PORT_PPI_CTRL, al
	ret

xios_dma_mask_reg:			; 0A29A
	cli
	mov ch, 0F3h
	cmp al, 0
	je xios_dma_mask_reg__mask_reg_wait
	mov ch, 0C7h
	mov cl, 3
	shl ah, cl

xios_dma_mask_reg__mask_reg_wait:	; 0A2A7
	in al, PORT_PPI_PORTC
	and al, ch			; 0A2A9
	or al, ah			; 0A2AB
	out PORT_PPI_PORTC, al
	sti
	ret

fdc_int10_handler:
	push dx
	mov word ptr cs:[fdc_isr_saved_ax], ax
	cmp byte ptr cs:[fdc_op_in_progress], 1
	jne fdc_isr_chain_next

fdc_isr:				; 0A2BE
	mov dx, PORT_FDC_CMD
	mov al, 0D8h
	out dx, al

fdc_isr_chain_next:			; 0A2C4
	pop dx
	mov ax, word ptr cs:[fdc_isr_saved_ax]
fdc_int11_handler:
	push dx
	mov word ptr cs:[fdc_isr_saved_ax], ax
	mov dx, PORT_PCB_EOI
	mov ax, PCB_EOI_NONSPEC
	out dx, ax
	mov ax, word ptr cs:[fdc_isr_saved_ax]
	pop dx
	iret
; Floppy parameter tables & scratch buffers (CS:373B..3941)
; Floppy disk DMA transfer configuration (Intel 80186 integreret DMA controller)
; Port-adresser i I/O space sendes som word-par (DX) i out dx, ax (fdc_send_dma_param_block).
; Værdierne parres med de 6 words i fdc_dma_descriptor_block (SI).
fdc_dma_command_word    dw 0000h	; 80186 DMA Control Word (0xAE66 = read/verify, 0x76A6 = write)

; I/O portadresser for 80186 DMA kanal 0 (PCB registerblok 0xFFC0..0xFFCA)
fdc_dma_ch0_ctrl_block  dw PORT_PCB_DMA0_DSTHI	; 0xFFC6: Destinationsadresse høj (bits 16..19)
	dw PORT_PCB_DMA0_DSTLO		; 0xFFC4: Destinationsadresse lav (bits 0..15)
	dw PORT_PCB_DMA0_SRCHI		; 0xFFC2: Kildeadresse høj (bits 16..19)
	dw PORT_PCB_DMA0_SRCLO		; 0xFFC0: Kildeadresse lav (bits 0..15)
	dw PORT_PCB_DMA0_CNT		; 0xFFC8: Transfer count (antal bytes/ord)
	dw PORT_PCB_DMA0_CON		; 0xFFCA: DMA kontrolregister / start

; I/O portadresser for 80186 DMA kanal 1 (PCB registerblok 0xFFD0..0xFFDA)
fdc_dma_ch1_ctrl_block  dw PORT_PCB_DMA1_DSTHI	; 0xFFD6: Destinationsadresse høj (bits 16..19)
	dw PORT_PCB_DMA1_DSTLO		; 0xFFD4: Destinationsadresse lav (bits 0..15)
	dw PORT_PCB_DMA1_SRCHI		; 0xFFD2: Kildeadresse høj (bits 16..19)
	dw PORT_PCB_DMA1_SRCLO		; 0xFFD0: Kildeadresse lav (bits 0..15)
	dw PORT_PCB_DMA1_CNT		; 0xFFD8: Transfer count (antal bytes/ord)
	dw PORT_PCB_DMA1_CON		; 0xFFDA: DMA kontrolregister / start

fdc_dma_channel_mask    db 03h		; Bitmaske over ledige DMA-kanaler (bit 0 = Ch 0, bit 1 = Ch 1)
fdc_read_error_code     db 00h		; Sidst modtaget WD2797 læsefejl-status (0=ingen fejl)
fdc_write_error_code    db 00h		; Sidst modtaget WD2797 skrivefejl-status (0=ingen fejl)
fdc_dma_phys_addr_low   db 00h, 00h	; Fysisk DMA-adresse bits 0..15 (sættes af fdc_setup_dma_descriptor)
fdc_dma_phys_addr_high  db 00h		; Fysisk DMA-adresse bits 16..19 (sættes af fdc_setup_dma_descriptor)
; Intel 80186 DMA Parameter Blok (12 bytes = 6 ord, overføres via fdc_send_dma_param_block)
; Udfyldes dynamisk af fdc_setup_dma_descriptor før overførsel:
fdc_dma_descriptor_block dw 0000h	; +0: Kildeadresse lav (bits 0..15)
	dw 0000h			; +2: Kildeadresse høj (bits 16..19)
	dw 0000h			; +4: Destinationsadresse lav (bits 0..15)
	dw 0000h			; +6: Destinationsadresse høj (bits 16..19)
	dw 0000h			; +8: Transfer count (antal overførte bytes)
	dw 0000h			; +10: DMA Control Word (0xAE66 = read, 0x76A6 = write)
fdc_multi_track_flag    db 00h		; Multi-track flag: 0=single track, non-zero=multi-track (begge sider)
fdc_rw_flags            db 08h		; bit 3 = 1: læse-operation (0=skriv); sættes til 8, AND-es med statusbyte
fdc_cmd_byte_count      db 00h		; Antal WD2797 kommandobytes i kommandosekvens
fdc_density_flag        db 00h		; Densitet: 0=enkelt (FM/SD), non-zero=dobbelt (MFM/DD)
fdc_sector_size_code    db 00h		; WD2797 sektorstørrelse: 0=128B, 1=256B, 2=512B, 3=1024B
fdc_active_drive_fcr    db 48h		; FDC_CTRL_CLOCK_2MHZ|FDC_CTRL_PRECOMP_EN: 2MHz ur + forhåndskomp., motor=off, drev A
fdc_motor_timeout_counter db 00h	; Motor auto-sluk nedtæller (dekr. pr. VRTC-tick, 0=sluk)
fdc_wait_flag           db 00h, 00h, 00h	; ISR synkroniseringsflags: [0]=afvent DRQ, [1]=afvent int, [2]=status
fdc_drive_cur_cyl_table db 00h, 00h	; Aktuel cylinder for drev A og B (én byte pr. drev)
fdc_cur_dpb_ptr         db 00h, 00h	; Offset til aktiv DPB (Disk Parameter Block) i dph_drive_a-tabel
fdc_cur_spt             db 00h, 00h	; Sektorer pr. spor på aktiv disk (sættes fra DPB)
fdc_cur_sector_shift    db 00h		; Sektorstørrelse skiftfaktor (1=256B, 2=512B, 3=1024B)
fdc_sectors_to_transfer db 00h, 00h	; Antal sektorer i igangværende DMA-overførsel
fdc_sectors_remaining   db 00h, 00h	; Resterende sektorer i igangværende læse-/skrivekommando
fdc_active_drive_mask   db 00h, 00h	; Bitmask over drev med motor i gang (bit n = drev n aktiv)
fdc_retry_counter       db 00h		; Fejl-gentagelsestæller (initialiseret til 3 ved fejl)
fdc_drive_ready_mask    db 0FFh, 00h	; 0x00FF: alle 8 drev markeret klar ved boot
fdc_op_in_progress      db 00h		; FDC læse-/skriveoperationsmarkør (non-zero = operation aktiv)
fdc_status_reg_0        db 00h		; WD2797 statusregister 0 fra sidst udlæste kommandostatus
fdc_status_reg_1_2      db 00h, 00h	; WD2797 statusregister 1 og 2 fra sidst udlæste kommandostatus
fdc_stats_read_ops      db 32 dup (0)	; 16 drev x 1 word statistik-tællere
fdc_stats_write_ops     db 32 dup (0)	; 16 drev x 1 word statistik-tællere
fdc_stats_read_errors   db 32 dup (0)	; 16 drev x 1 word statistik-tællere
fdc_stats_write_errors  db 32 dup (0)	; 16 drev x 1 word statistik-tællere
fdc_stats_read_retries  db 32 dup (0)	; 16 drev x 1 word statistik-tællere
fdc_stats_write_retries db 32 dup (0)	; 16 drev x 1 word statistik-tællere
fdc_stats_seek_errors   db 32 dup (0)	; 16 drev x 1 word statistik-tællere
fdc_stats_recal_errors  db 32 dup (0)	; 16 drev x 1 word statistik-tællere
	db 80 dup (0CCh)		; FDC INT3-guard (uinitialiseret hukommelse)
fdc_error_state_a       db 6 dup (0)	; FDC drev A fejl-tilstand (6 bytes)
	db 80 dup (0CCh)		; FDC INT3-guard fortsat
fdc_error_state_b       db 4 dup (0)	; FDC drev B fejl-tilstand (4 bytes)
fdc_isr_saved_ax        db 00h, 00h, 00h	; Gemt AX (3 bytes: AL=status, AH=cmd, +1=padding) fra FDC ISR
fdc_drive_unit_map      db 00h		; Enhedskort for drev A (bit-indeks til fysisk FDC-enhed)
fdc_drive_b_unit_map    db 15 dup (0)

dph_drive_a             dw 0		; XLT (Translation table: none)
	dw 0, 0, 0			; Scratch words
	dw fdc_dpb_drive_a		; DPB (Disk Parameter Block)
	dw 0, 0				; CSV, ALV (Checksum vector, Allocation vector)
	dw fdc_dirbcb_drive_a		; DIRBCB (Directory Buffer Control Block)
	dw fdc_dtabcb_drive_a		; DTABCB (Data Buffer Control Block)
	dw 0				; HASH / reserveret

dph_drive_b             dw 0		; XLT (Translation table: none)
	dw 0, 0, 0			; Scratch words
	dw fdc_dpb_drive_a		; DPB (Disk Parameter Block)
	dw 0, 0				; CSV, ALV (Checksum vector, Allocation vector)
	dw fdc_dirbcb_drive_a		; DIRBCB (Directory Buffer Control Block)
	dw fdc_dtabcb_drive_a		; DTABCB (Data Buffer Control Block)
	dw 0				; HASH / reserveret

	db 200 dup (0)			; Disk buffere (CSV/ALV for Floppy A og B)

dph_drive_m             dw 0		; XLT (Translation table: none)
	dw 0, 0, 0			; Scratch words
	dw fdc_dpb_drive_m		; DPB (Disk Parameter Block for M-Disk)
	dw 0, 0				; CSV, ALV
	dw fdc_dirbcb_drive_a		; DIRBCB (Directory Buffer Control Block)
	dw fdc_dtabcb_drive_a		; DTABCB (Data Buffer Control Block)
	dw 0				; HASH / reserveret

	db 60 dup (0)			; Bufferområde for M-disk
; =============================================================================
; RC759 Piccoline DPB (Disk Parameter Block) — 17 bytes
; Standard CCP/M-86 15-byte DPB (spt..off) + psh + pmk (RC759-udvidelse)
; DRI standard DPB: xios.a86 p. 80 (Disk I/O Data) + kern/xioscb.def
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86, kern/xioscb.def)
; RC759-specifikke felter psh/pmk: Piccoline Programmer's Guide v2, §8 (p. 97+)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=107
; =============================================================================

fdc_dpb_drive_a:
	RC759_DPB 8, 4, 0Fh, 0, 0257h, 01FFh, 0FFh, 0, 8080h, 4, 3, 7
	RC759_DPB 8, 4, 0Fh, 0, 0257h, 01FFh, 0FFh, 0, 8080h, 4, 3, 7

fdc_dpb_drive_b:
	RC759_DPB 18, 5, 1Fh, 1, 0AB0h, 04FFh, 0FFh, 0C0h, 8000h, 4, 2, 3
	RC759_DPB 18, 5, 1Fh, 0, 0AB0h, 04FFh, 0FFh, 0C0h, 8000h, 4, 2, 3
	db 152 dup (0)			; CSV/ALV buffer-plads
	db 00h				; Justeringsbyte (align til 2-byte grænse)

fdc_dpb_drive_m         dw 8		; spt=8
	db 3, 7, 0			; bsh, blm, exm
fdc_dpb_m_param         dw 0000h	; dsm (overskrives af INIT efter RAM-test)
	dw 003Fh			; drm=63
	db 0C0h, 0			; al0=0xC0, al1=0
	dw 0, 0				; cks=0 (fast disk), off=0
	db 0, 0				; psh=0, pmk=0
	db 67 dup (0)			; CSV/ALV buffer-plads
fdc_dirbcb_drive_a      db 15 dup (0)
fdc_dtabcb_drive_a      db 15 dup (0)
xios_nmi_handler:
	mov es, word ptr cs:[xios_auxin_es]
	mov word ptr es:[8], offset xios_auxin_handler
	mov word ptr cs:[xios_auxin_ds], ds
	mov word ptr cs:[xios_auxin_bx], bx
	xor bx, bx			; 0A787
	mov ds, bx
	mov bx, 200h
	mov word ptr [bx], ax
	mov word ptr [bx + 2], dx
	mov word ptr [bx + 4], cx
	mov cx, 0Ah

xios_nmi_handler__nmi_check_port:	; 0A799
	push cx
	mov cx, 0FFFFh

xios_nmi_handler__nmi_exit:		; 0A79D
	loop xios_nmi_handler__nmi_exit
	pop cx
	loop xios_nmi_handler__nmi_check_port
	mov ax, word ptr cs:[xios_auxin_bx]
	mov word ptr [bx + 6], ax
	mov word ptr [bx + 8], bp
	mov word ptr [bx + 0Ah], si
	mov word ptr [bx + 0Ch], di
	; CPU-kontekst gem ved BX=0x0200 (IVT-dataområde) — NVM-equates passer ikke her
	mov word ptr [bx + 0Eh], sp	; +0x0E: SP (stak pointer)
	mov word ptr [bx + 10h], cs	; +0x10: CS (kodesegment)
	mov ax, word ptr cs:[xios_auxin_ds]
	mov word ptr [bx + 12h], ax	; +0x12: DS (datasegment)
	mov word ptr [bx + 14h], ss	; +0x14: SS (staksegment)
	mov word ptr [bx + 16h], es	; +0x16: ES (extra segment)
	pop ax
	mov word ptr [bx + 18h], ax	; +0x18: IP/FLAGS (fra stakken)
	pop ax
	mov word ptr [bx + 1Ah], ax	; +0x1A: FLAGS
	pop ax
	mov word ptr [bx + 1Ch], ax
	mov byte ptr ds:[67h], 50h
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov bx, offset crt_82730_cb_status
	jmp near ptr xios_diag_enter_menu

xios_auxin_ds           dw 0000h	; Gemt DS ved auxin ISR-entry
xios_auxin_bx           dw 0000h	; Gemt BX ved auxin ISR-entry
xios_auxin_es           dw 0000h	; Gemt ES ved auxin ISR-entry
xios_auxin_handler:
	iret


XIOS ENDS
END
