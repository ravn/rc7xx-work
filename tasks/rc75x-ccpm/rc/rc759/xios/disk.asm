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
	mov al, cl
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

io_seldsk__calc_dph_offset:
	mov dx, 1
	shl dx, cl
	or word ptr cs:[fdc_active_drive_mask], dx

io_seldsk__dph_found:
	and al, (NOT FDC_CTRL_PRECOMP_EN) AND 0FFh	; sluk forhåndskomp.
	mov ah, al
	and al, 0F0h
	mov al, ah
	mov bx, offset fdc_dpb_drive_a
	mov ch, cl
	je io_seldsk__check_logged_in
	mov cl, 4
	shr al, cl
	mov bx, offset fdc_dpb_drive_b

io_seldsk__check_logged_in:
	dec al
	mov cl, 11h
	mul cl
	add ax, bx
	push ax
	mov cl, ch
	mov bx, offset dph_drive_a
	mov al, 14h
	mul cl
	add bx, ax
	pop ax
	mov word ptr [bx + 8], ax
	mov ax, bx
	ret

io_seldsk__seldsk_error:
	mov bx, ax
	ret

; DRI XIOS fn (IO_READ): læs sektorer fra floppy, M-disk eller Winchester via DMA.
io_read:
	mov bp, sp
	mov al, 1
	cmp byte ptr [bp + 0Fh], 0
	jne io_read__read_start
	ret

io_read__read_start:
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_read_ops
	call fdc_inc_stats_counter
	mov al, byte ptr [bp + 0Eh]
	mov cl, al
	mov bx, offset fdc_drive_unit_map
	xlat byte ptr [bx]
	cmp al, 0
	jne io_read__read_dma_loop
	mov al, 1
	mov bl, al
	ret

io_read__read_dma_loop:
	cmp al, FDC_UNIT_MDISK		; M-disk enhedstype → direkte overførsel
	je io_read__read_done
	cmp al, FDC_UNIT_WDISK		; Winchester → næste sektor
	je io_read__read_next_sector
	jmp near ptr io_read__read_transfer_done

io_read__read_done:
	jmp near ptr fdc_dma_buf_loop

io_read__read_next_sector:
	jmp near ptr fdc_dma_alt_buf_loop

io_read__read_transfer_done:
	mov byte ptr cs:[fdc_rw_flags], 8
	and byte ptr cs:[fdc_rw_flags], al
	and al, (NOT FDC_CTRL_PRECOMP_EN) AND 0FFh	; sluk forhåndskomp.
	push ax
	mov bx, offset dph_drive_a
	mov al, 14h
	mul cl
	add ax, bx
	mov word ptr cs:[fdc_cur_dpb_ptr], ax
	mov si, ax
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

io_read__read_error_lookup:
	call word ptr cs:[bx + fdc_op_jump_table]
	cmp byte ptr cs:[fdc_read_error_code], 0
	je io_read__read_error_exit

io_read__read_retry_step:
	cmp byte ptr cs:[fdc_retry_counter], 0Ah
	jae io_read__read_status_ok
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_read_retries
	call fdc_inc_stats_counter
	inc byte ptr cs:[fdc_retry_counter]
	jmp short io_read__read_retry_step

io_read__read_status_ok:
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_read_errors
	call fdc_inc_stats_counter

io_read__read_error_exit:
	mov al, byte ptr cs:[fdc_read_error_code]
	mov bl, al
	ret

; DRI XIOS fn (IO_WRITE): skriv sektorer til floppy, M-disk eller Winchester via DMA.
io_write:
	mov bp, sp
	mov al, 1
	cmp byte ptr [bp + 0Fh], 0
	jne io_write__write_start
	ret

io_write__write_start:
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_write_ops
	call fdc_inc_stats_counter
	mov al, byte ptr [bp + 0Eh]
	mov cl, al
	mov bx, offset fdc_drive_unit_map
	xlat byte ptr [bx]
	cmp al, 0
	jne io_write__write_dma_loop
	mov al, 1
	mov bl, al
	ret

io_write__write_dma_loop:
	cmp al, 0C0h
	je io_write__write_done
	cmp al, 0D0h
	je io_write__write_next_sector
	jmp near ptr io_write__write_transfer_done

io_write__write_done:
	jmp near ptr fdc_dma_buf_next

io_write__write_next_sector:
	jmp near ptr fdc_dma_alt_buf_done

io_write__write_transfer_done:
	mov byte ptr cs:[fdc_rw_flags], 8
	and byte ptr cs:[fdc_rw_flags], al
	and al, (NOT FDC_CTRL_PRECOMP_EN) AND 0FFh	; sluk forhåndskomp.
	push ax
	mov bx, offset dph_drive_a
	mov al, 14h
	mul cl
	add ax, bx
	mov word ptr cs:[fdc_cur_dpb_ptr], ax
	mov si, ax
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

io_write__write_error_lookup:
	call word ptr cs:[bx + fdc_op_jump_table]
	cmp byte ptr cs:[fdc_write_error_code], 0
	je io_write__write_error_exit

io_write__write_retry_step:
	cmp byte ptr cs:[fdc_retry_counter], 0Ah
	jae io_write__write_status_ok
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_write_retries
	call fdc_inc_stats_counter
	inc byte ptr cs:[fdc_retry_counter]
	jmp short io_write__write_retry_step

io_write__write_status_ok:
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_write_errors
	call fdc_inc_stats_counter

io_write__write_error_exit:
	mov al, byte ptr cs:[fdc_write_error_code]
	mov bl, al
	ret

fdc_op_jump_table       dw fdc_exec_op_init
; DRI XIOS fn (IO_FLUSHBUF): no-op (returnerer AL=0, succes).
io_flushbuf:
	xor al, al
	ret

; Start næste disk-I/O-operation: vælg drev og forbered sektortransfer.
fdc_exec_op_init:
	inc word ptr [bp + 0Ah]
	mov byte ptr cs:[fdc_op_in_progress], 1
	mov ah, byte ptr [bp + 0Eh]
	call fdc_select_drive_unit
	mov byte ptr cs:[fdc_multi_track_flag], 0

fdc_exec_prep_command:
	mov ax, word ptr cs:[fdc_cur_spt]
	sub ax, word ptr [bp + 0Ah]
	inc ax
	mov dl, byte ptr [bp + 0Fh]
	xor dh, dh
	cmp ax, dx
	jae fdc_exec_prep_command__prep_retry
	mov word ptr cs:[fdc_sectors_to_transfer], ax
	sub dx, ax
	push dx
	call fdc_exec_command_check
	pop dx
	jb fdc_exec_prep_command__prep_exit
	mov byte ptr [bp + 0Fh], dl
	mov word ptr [bp + 0Ah], 1
	inc word ptr [bp + 0Ch]
	inc byte ptr cs:[fdc_multi_track_flag]
	jmp near ptr fdc_exec_prep_command

fdc_exec_prep_command__prep_retry:
	mov word ptr cs:[fdc_sectors_to_transfer], dx
	call fdc_exec_command_check

fdc_exec_prep_command__prep_exit:
	mov ah, byte ptr [bp + 0Eh]
	call fdc_load_drive_timing_byte
	mov byte ptr cs:[fdc_op_in_progress], 0
	ret

fdc_exec_command_check:
	call xios_fdc_test_busy
	jae fdc_exec_command_check__check_drive_config
	call fdc_set_error_flags
	ret

fdc_exec_command_check__check_drive_config:
	mov ax, 1
	mov cl, byte ptr [bp + 0Eh]
	shl ax, cl
	and ax, word ptr cs:[fdc_active_drive_mask]
	jne fdc_exec_command_check__drive_ready_check
	mov bl, byte ptr [bp + 0Eh]
	xor bh, bh
	cmp byte ptr cs:[bx + fdc_drive_cur_cyl_table], 0FFh
	jne fdc_exec_command_check__send_fdc_cmd_byte

fdc_exec_command_check__drive_ready_check:
	not ax
	and word ptr cs:[fdc_active_drive_mask], ax
	call xios_fdc_restore_track0
	jae fdc_exec_command_check__send_fdc_cmd_byte
	call fdc_set_error_flags
	ret

fdc_exec_command_check__send_fdc_cmd_byte:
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

fdc_exec_command_check__check_result_bytes:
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

fdc_exec_command_check__read_result_status:
	call xios_fdc_step_in
	jae fdc_exec_command_check__calc_result_length
	call fdc_set_error_flags
	ret

fdc_exec_command_check__calc_result_length:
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

fdc_exec_command_check__result_transfer_loop:
	mov byte ptr cs:[fdc_density_flag], 0
	test word ptr [bp + 0Ch], 1
	je fdc_exec_command_check__result_check_status
	and byte ptr cs:[fdc_rw_flags], 8
	jne fdc_exec_command_check__result_check_status
	mov byte ptr cs:[fdc_density_flag], 2

fdc_exec_command_check__result_check_status:
	mov cx, 0Ah

fdc_exec_command_check__result_success:
	push cx
	cmp cx, 5
	jne fdc_exec_command_check__cmd_exec_retry
	call fdc_set_motor_enable
	call fdc_seek_track
	jae fdc_exec_command_check__cmd_exec_retry
	pop cx
	call fdc_set_error_flags
	ret

fdc_exec_command_check__cmd_exec_retry:
	cli
	call fdc_seek_track_zero
	sti
	xor al, al
	call fdc_wait_dma_channel_ready
	xor al, al
	call xios_dma_chan_ctrl
	mov ah, 4
	xor al, al
	call xios_dma_mask_reg
	mov si, offset fdc_dma_descriptor_block
	xor al, al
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

fdc_exec_command_check__cmd_retry_delay:
	call xios_fdc_read_track_reg
	mov al, 0
	call fdc_release_dma_channel
	call fdc_check_completion_status
	mov bx, offset fdc_stats_write_retries
	jb fdc_exec_command_check__recalibrate_drive
	jmp near ptr fdc_exec_command_check__error_flag_set

fdc_exec_command_check__recalibrate_drive:
	mov al, byte ptr [bp + 0Eh]
	call fdc_inc_stats_counter
	inc byte ptr cs:[fdc_retry_counter]
	pop cx
	dec cx
	je fdc_exec_command_check__exec_error_exit
	jmp near ptr fdc_exec_command_check__result_success

fdc_exec_command_check__error_flag_set:
	pop cx
	clc
	ret

fdc_exec_command_check__exec_error_exit:
	stc
	ret

; Sæt både læse- og skrivefejlkode til 1 og returner CF=1.
fdc_set_error_flags:
	mov byte ptr cs:[fdc_read_error_code], 1
	mov byte ptr cs:[fdc_write_error_code], 1
	stc
	ret

; Tæl 16-bit diskstatistik-tæller i tabel BX op for drev AL.
fdc_inc_stats_counter:
	mov cl, al
	mov ax, 1
	shl ax, cl
	test word ptr cs:[fdc_drive_ready_mask], ax
	je fdc_inc_stats_counter__ret
	shl cl, 1
	xor ch, ch
	mov si, cx
	inc word ptr [bx + si]
fdc_inc_stats_counter__ret:
	ret

; Opdatér WD2797-fejlstatistik-tællere ud fra satte bits i fdc_status_reg_0.
fdc_clear_stats_counters:
	mov cl, byte ptr [bp + 0Eh]
	mov al, cl
	mov ax, 1
	shl ax, cl
	test word ptr cs:[fdc_drive_ready_mask], ax
	je fdc_clear_stats_counters__stats_done
	shl cl, 1
	xor ch, ch
	mov si, cx
	mov cx, 8
	mov al, 1

fdc_clear_stats_counters__stats_clear_loop:
	test byte ptr cs:[fdc_status_reg_0], al
	je fdc_clear_stats_counters__stats_next_entry
	inc word ptr [bx + si]

fdc_clear_stats_counters__stats_next_entry:
	add si, 4
	shl al, 1
	loop fdc_clear_stats_counters__stats_clear_loop

fdc_clear_stats_counters__stats_done:
	ret

; Reserver delt FDC, tænd motor/vælg fysisk drev AH og nulstil motor-timeout.
fdc_select_drive_unit:
	cli
	push ax
	call dpc_reserve_fdc
	pop ax
	sti
	mov cl, ah
	mov ch, 2
	shl ch, cl
	and ch, byte ptr cs:[fdc_active_drive_fcr]
	mov al, 2
	and ah, 1
	je fdc_select_drive_unit__drive_unit_selected
	shl al, 1

fdc_select_drive_unit__drive_unit_selected:
	cli
	mov byte ptr cs:[fdc_motor_timeout_counter], 0
	sti
	or al, ah
	mov ah, byte ptr cs:[fdc_active_drive_fcr]
	and ah, (NOT FDC_CTRL_DRIVE_B) AND 0FFh	; vælg drev A
	or al, ah
	mov byte ptr cs:[fdc_active_drive_fcr], al

; Skriv FCR-register AL til PORT_FDC_CTRL og vent motor-opstart hvis den var slukket.
fdc_fcr_setup:
	mov dx, PORT_FDC_CTRL
	out dx, al
	cmp ch, 0
	jne fdc_fcr_setup__ret
	mov dx, 3Ch
	mov cl, RTM_SVC_SLEEP
	pusha
	call rtm_process_svc_call
	popa
fdc_fcr_setup__ret:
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

fdc_motor_timeout_tick__motor_off_check:
	mov byte ptr cs:[xt_door], 0FFh
	mov di, offset dph_drive_a
	mov byte ptr [di + 5], 0FFh
	mov di, offset dph_drive_b
	mov byte ptr [di + 5], 0FFh
	mov byte ptr cs:[xios_fdc_reserve_flag], 0FFh

fdc_motor_timeout_tick__motor_timeout_exit:
	ret

; Sluk motor for drev AH (0=A, 1=B) i fdc_active_drive_fcr og PORT_FDC_CTRL.
fdc_deselect_drive_unit:
	mov al, (NOT FDC_CTRL_MOTOR_A) AND 0FFh	; sluk motor A
	and ah, 1
	je fdc_deselect_drive_unit__deselect_port_write
	mov al, (NOT FDC_CTRL_MOTOR_B) AND 0FFh	; sluk motor B

fdc_deselect_drive_unit__deselect_port_write:
	and al, byte ptr cs:[fdc_active_drive_fcr]
	mov byte ptr cs:[fdc_active_drive_fcr], al
	mov dx, PORT_FDC_CTRL
	out dx, al
	ret

; Genindlæs floppy motor-timeout fra NVRAM (NVM_FLOPPY_TIMEOUT).
fdc_load_drive_timing_byte:
	cli
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + NVM_FLOPPY_TIMEOUT]
	mov byte ptr cs:[fdc_motor_timeout_counter], al
	sti
	ret

; Periodisk dør-/ready-tjek for drev A og B (hvis ingen FDC-operation er aktiv).
fdc_recalibrate_all_drives:
	cmp byte ptr cs:[fdc_op_in_progress], 1
	je fdc_fcr_write_direct

fdc_seek_track_zero:
	test byte ptr cs:[fdc_drive_unit_map], 0Fh
	je fdc_seek_track_zero__seek_drive_b
	mov di, offset dph_drive_a
	mov al, byte ptr cs:[fdc_active_drive_fcr]
	and al, (NOT FDC_CTRL_DRIVE_B) AND 0FFh	; vælg drev A
	mov ah, 2
	call xios_fdc_select_drive

fdc_seek_track_zero__seek_drive_b:
	test byte ptr cs:[fdc_drive_b_unit_map], 0Fh
	je fdc_seek_track_zero__seek_zero_done
	mov di, offset dph_drive_b
	mov al, byte ptr cs:[fdc_active_drive_fcr]
	or al, 1
	mov ah, 4
	call xios_fdc_select_drive

fdc_seek_track_zero__seek_zero_done:
	mov al, byte ptr cs:[fdc_active_drive_fcr]

fdc_fcr_write:
	mov dx, PORT_FDC_CTRL
	out dx, al

fdc_fcr_write_direct:
	ret

; Tjek drev-ready for et valgt drev (AH=motor-bitmask) og sæt xt_door ved skift.
xios_fdc_select_drive:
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
xios_fdc_select_drive__ret:
	ret

; Genstart motor på aktivt drev og rekalibrer til spor 0 (Restore 0Ch).
fdc_set_motor_enable:
	mov ah, (NOT FDC_CTRL_MOTOR_A) AND 0FFh	; sluk motor A
	cmp byte ptr [bp + 0Eh], 0
	je fdc_set_motor_enable__motor_enable_port_write
	mov ah, (NOT FDC_CTRL_MOTOR_B) AND 0FFh	; sluk motor B

fdc_set_motor_enable__motor_enable_port_write:
	mov al, byte ptr cs:[fdc_active_drive_fcr]
	mov dx, PORT_FDC_CTRL
	and al, ah
	out dx, al
	not ah
	or al, ah
	out dx, al
	mov dx, 3Ch
	mov cl, RTM_SVC_SLEEP
	pusha
	call rtm_process_svc_call
	popa

xios_fdc_restore_track0:
	mov dx, PORT_FDC_CMD
	mov al, 0Ch
	out dx, al
	call fdc_wait
	xor bh, bh
	test byte ptr cs:[fdc_status_reg_0], 4
	mov bl, byte ptr [bp + 0Eh]
	mov byte ptr cs:[bx + fdc_drive_cur_cyl_table], 0
	jne xios_fdc_restore_track0__seek_retry
	mov byte ptr cs:[bx + fdc_drive_cur_cyl_table], 0FFh

xios_fdc_restore_track0__seek_retry:
	clc
	test byte ptr cs:[fdc_status_reg_0], FDC_ST_SEEK_ERR
	je xios_fdc_restore_track0__ret
	stc
xios_fdc_restore_track0__ret:
	ret

; -----------------------------------------------------------------------------
; WD2797 Søg Spor (Seek Track med op til 3 retries)
; Skriver målspor til PORT_FDC_DATA (0x286) og sender Type I SEEK-kommando (0x1C)
; til PORT_FDC_CMD (0x280) med 6 ms steprate og verifikation.
; WD179X datasheet (WD279X kompatibel): http://www.bitsavers.org/components/westernDigital/FD179X-01_Data_Sheet_Oct1979.pdf
; -----------------------------------------------------------------------------
fdc_seek_track:
	mov cx, 3

fdc_seek_track__seek_to_cylinder:
	push cx
	mov bl, byte ptr [bp + 0Eh]
	xor bh, bh
	mov al, byte ptr cs:[bx + fdc_drive_cur_cyl_table]
	cmp al, 0FFh
	je fdc_seek_track__seek_direction_out
	mov dx, PORT_FDC_TRACK
	out dx, al

fdc_seek_track__seek_direction_out:
	mov ax, word ptr [bp + 0Ch]
	and byte ptr cs:[fdc_rw_flags], 8
	jne fdc_seek_track__seek_step_loop
	shr ax, 1

fdc_seek_track__seek_step_loop:
	mov dx, PORT_FDC_DATA
	out dx, al
	push ax
	mov al, 1Ch
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	xor bh, bh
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
fdc_seek_track__ret:
	ret

; Send WD2797 Step-In (5Ch) og rekalibrer ved søgefejl.
xios_fdc_step_in:
	mov al, 5Ch
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	xor bh, bh
	mov bl, byte ptr [bp + 0Eh]
	inc byte ptr cs:[bx + fdc_drive_cur_cyl_table]
	test byte ptr cs:[fdc_status_reg_0], FDC_ST_ERR_MASK
	clc
	je xios_fdc_step_in__ret
	mov byte ptr cs:[bx + fdc_drive_cur_cyl_table], 0FFh
	call xios_fdc_restore_track0
	call fdc_seek_track
xios_fdc_step_in__ret:
	ret

; Send WD2797 Read Sector (88h) eller vilkårlig kommando AL og afvent ISR.
xios_fdc_cmd_read_sector:
	mov ax, word ptr [bp + 0Ah]
	mov dx, PORT_FDC_SECTOR
	out dx, al
	mov al, 88h
	or al, byte ptr cs:[fdc_density_flag]
	or al, byte ptr cs:[fdc_sector_size_code]

fdc_send_cmd:
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	ret

; Send WD2797 Write Sector (A8h) med precomp afhængigt af spor >= 42 (2Ah).
xios_fdc_read_track_reg:
	mov ah, byte ptr cs:[fdc_active_drive_fcr]
	and ah, 0EFh
	mov dx, PORT_FDC_TRACK
	in al, dx
	cmp al, 2Ah
	jb xios_fdc_read_track_reg__read_track_wait
	or ah, 10h

xios_fdc_read_track_reg__read_track_wait:
	mov al, ah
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

; Sæt venteflag og sov på RTM-timer til FDC ISR vækker flag 8.
fdc_wait:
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

fdc_transfer_isr__transfer_complete:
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

fdc_transfer_isr__transfer_error:
	jmp near ptr xios_isr_exit_dispatch

; Test om WD2797 er optaget eller ikke klar (CF=1 hvis busy/not-ready).
xios_fdc_test_busy:
	mov dx, PORT_FDC_CMD
	in al, dx
	and al, 81h
	clc
	je xios_fdc_test_busy__ret
	stc
xios_fdc_test_busy__ret:
	ret

; Kontrollér FDC læse-status og DMA-resttæller; tæl fejl op ved fejl (CF=1).
fdc_check_status_register:
	mov byte ptr cs:[fdc_read_error_code], 0
	mov al, byte ptr cs:[fdc_status_reg_0]
	test al, 0BFh
	jne fdc_check_status_register__status_error_lookup
	cmp word ptr cs:[fdc_status_reg_1_2], 0
	jne fdc_check_status_register__status_error_lookup
	clc
	ret

fdc_check_status_register__status_error_lookup:
	mov bx, offset fdc_stats_seek_errors
	call fdc_clear_stats_counters
	inc byte ptr cs:[fdc_read_error_code]
	stc
	ret

; Kontrollér FDC skrive-status (skrivebeskyttet -> kode 2, anden fejl -> kode 1).
fdc_check_completion_status:
	mov byte ptr cs:[fdc_write_error_code], 0
	mov al, byte ptr cs:[fdc_status_reg_0]
	test al, 0FFh
	jne fdc_check_completion_status__completion_error_lookup
	cmp word ptr cs:[fdc_status_reg_1_2], 0
	jne fdc_check_completion_status__completion_error_lookup
	clc
	ret

fdc_check_completion_status__completion_error_lookup:
	mov bx, offset fdc_stats_recal_errors
	call fdc_clear_stats_counters
	mov byte ptr cs:[fdc_write_error_code], 1
	mov al, byte ptr cs:[fdc_status_reg_0]
	test al, FDC_ST_WRITE_FAULT	; bit 6 = skrivefejl / skrivebeskyttet
	je fdc_check_completion_status__completion_status_exit
	mov byte ptr cs:[fdc_write_error_code], 2

fdc_check_completion_status__completion_status_exit:
	stc
	ret

; INT 28h fn 5: Rekalibrer drev til spor 0.
int28_fn_05_recalibrate:
	mov byte ptr cs:[fdc_op_in_progress], 1
	mov bp, sp
	mov ah, byte ptr [bp + 14h]
	call fdc_select_drive_unit
	mov al, 0Ch
	and al, (NOT FDC_CTRL_MOTOR_B) AND 0FFh	; sluk motor B

fdc_read_path:
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	jmp near ptr fdc_track_rw_common_exit

; INT 28h fn 6-7 (reserveret): tom stub.
int28_fn_06_reserved:
	ret

int28_fn_07_reserved:
	ret

; INT 28h fn 8: Step ét spor ind (5Ch).
int28_fn_08_step_in:
	mov byte ptr cs:[fdc_op_in_progress], 1
	mov bp, sp
	mov ah, byte ptr [bp + 14h]
	call fdc_select_drive_unit
	mov al, 5Ch
	and al, (NOT FDC_CTRL_MOTOR_B) AND 0FFh	; sluk motor B
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	jmp near ptr fdc_track_rw_common_exit

; INT 28h fn 9 (reserveret): tom stub.
int28_fn_09_step_out:
	ret

; INT 28h fn 10: Skriv råt spor via DMA (formatér/Write Track 0F4h).
int28_fn_10_write_track:
	mov byte ptr cs:[fdc_op_in_progress], 1
	mov bp, sp
	mov ax, word ptr [bp + 0Ch]
	mov bx, word ptr [bp + 0Ah]
	call fdc_calc_phys_address_pair
	mov word ptr cs:[fdc_dma_command_word], 76A6h
	xor al, al
	call fdc_wait_dma_channel_ready
	xor al, al
	call xios_dma_chan_ctrl
	mov ah, 4
	xor al, al
	call xios_dma_mask_reg
	mov ah, byte ptr [bp + 14h]
	call fdc_select_drive_unit
	mov byte ptr cs:[fdc_write_error_code], 1
	call xios_fdc_test_busy
	jae int28_fn_10_write_track__write_track_prep
	jmp near ptr int28_fn_10_write_track__write_track_done

int28_fn_10_write_track__write_track_prep:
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

int28_fn_10_write_track__write_track_status:
	mov si, offset fdc_dma_descriptor_block
	xor al, al
	call fdc_send_dma_param_block
	mov al, 0F4h
	call xios_fdc_send_cmd_wait

int28_fn_10_write_track__write_track_done:
	xor al, al
	call fdc_release_dma_channel
	jmp near ptr fdc_track_rw_common_exit

xios_fdc_send_cmd_wait:
	mov dl, byte ptr [bp + 12h]
	shl dl, 1
	or al, dl
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	ret

; INT 28h fn 11: Læs råt spor via DMA (Read Track 0E4h).
int28_fn_11_read_track:
	mov byte ptr cs:[fdc_op_in_progress], 1
	mov bp, sp
	mov ax, word ptr [bp + 0Ch]
	mov bx, word ptr [bp + 0Ah]
	call fdc_calc_phys_address_pair
	mov word ptr cs:[fdc_dma_command_word], 0AE66h
	xor al, al
	call fdc_wait_dma_channel_ready
	xor al, al
	call xios_dma_chan_ctrl
	mov ah, 4
	xor al, al
	call xios_dma_mask_reg
	mov ah, byte ptr [bp + 14h]
	call fdc_select_drive_unit
	mov byte ptr cs:[fdc_write_error_code], 1
	call xios_fdc_test_busy
	jae int28_fn_11_read_track__read_track_prep
	jmp near ptr int28_fn_11_read_track__read_track_done

int28_fn_11_read_track__read_track_prep:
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

int28_fn_11_read_track__read_track_status:
	mov si, offset fdc_dma_descriptor_block
	xor al, al
	call fdc_send_dma_param_block
	mov al, 0E4h
	call xios_fdc_send_cmd_wait

int28_fn_11_read_track__read_track_done:
	xor al, al
	call fdc_release_dma_channel
	jmp near ptr fdc_track_rw_common_exit
	ret

; Fælles afslutning for INT 28h spor-operationer: genindlæs motor-timer og frigiv flag.
fdc_track_rw_common_exit:
	mov ah, byte ptr [bp + 14h]
	call fdc_load_drive_timing_byte
	mov al, byte ptr cs:[fdc_status_reg_0]
	mov byte ptr cs:[fdc_op_in_progress], 0
	ret

; INT 28h fn 13: Returner ES:AX -> diskstatistik-tællere (fdc_stats_read_ops).
int28_fn_13_disk_stats:
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov ax, offset fdc_stats_read_ops
	ret

; INT 28h fn 14 (reserveret): tom stub.
int28_fn_14_reserved:
	ret

fdc_dma_buf_seg         db 00h, 00h	; ..

; M-disk læsning: kopiér CX*64 ord fra RAM-disk segment til callers buffer.
fdc_dma_buf_loop:
	call fdc_calc_dma_buffer_offset
	push es
	les di, dword ptr [bp + 6]
	xor si, si
	push ds
	mov ds, bx
	rep movsw
	pop ds
	pop es
	xor ax, ax
	ret

; M-disk skrivning: kopiér CX*64 ord fra callers buffer til RAM-disk segment.
fdc_dma_buf_next:
	call fdc_calc_dma_buffer_offset
	push es
	mov es, bx
	xor di, di
	push ds
	lds si, dword ptr [bp + 6]
	rep movsw
	pop ds
	pop es
	xor ax, ax
	ret

; Beregn M-diskens fysiske segment BX og ord-antal CX ud fra spor/sektor.
fdc_calc_dma_buffer_offset:
	mov bx, word ptr [bp + 0Ch]
	mov cl, 3
	shl bx, cl
	mov cx, word ptr [bp + 0Ah]
	add bx, cx
	mov cl, 3
	shl bx, cl
	add bx, word ptr cs:[fdc_dma_buf_seg]
	mov cx, 40h
	mov al, byte ptr [bp + 0Fh]
	xor ah, ah
	mul cx
	mov cx, ax
	cld
	ret

fdc_mdisk_dma_seg       db 00h		; .
	inc ax

; Winchester / alternativ RAM-buffer læsning (kopiér CX*64 ord).
fdc_dma_alt_buf_loop:
	call fdc_calc_dma_alt_buffer_offset
	push es
	les di, dword ptr [bp + 6]
	xor si, si
	push ds
	mov ds, bx

fdc_dma_alt_buf_loop__alt_buf_next:
	mov ax, word ptr [si]
	lodsw
	stosw
	loop fdc_dma_alt_buf_loop__alt_buf_next
	pop ds
	pop es
	xor ax, ax
	ret

; Winchester skrivning: ikke understøttet i denne sti (returnerer fejl AX=1).
fdc_dma_alt_buf_done:
	mov ax, 1
	ret

fdc_calc_dma_alt_buffer_offset:
	mov bx, word ptr [bp + 0Ch]
	mov cl, 3
	shl bx, cl
	mov cx, word ptr [bp + 0Ah]
	add bx, cx
	mov cl, 3
	shl bx, cl
	add bx, word ptr cs:[fdc_mdisk_dma_seg]
	mov cx, 40h
	mov al, byte ptr [bp + 0Fh]
	xor ah, ah
	mul cx
	mov cx, ax
	cld
	ret

; Udfyld 12-byte 80186 DMA-descriptorblok (kilde, destination, antal, kontrolord).
fdc_setup_dma_transfer_size:
	mov cl, byte ptr cs:[fdc_cur_sector_shift]
	add cl, 7
	shl ax, cl

fdc_setup_dma_descriptor:
	mov word ptr [si + 8], ax
	mov ax, word ptr cs:[fdc_dma_command_word]
	mov word ptr [si + 0Ah], ax
	mov bl, byte ptr cs:[fdc_dma_phys_addr_high]
	xor bh, bh
	cmp ax, 0AE66h
	mov ax, word ptr cs:[fdc_dma_phys_addr_low]
	je fdc_setup_dma_descriptor__descriptor_direct
	mov word ptr [si], 0
	mov word ptr [si + 2], dx
	mov word ptr [si + 4], bx
	mov word ptr [si + 6], ax
	ret

fdc_setup_dma_descriptor__descriptor_direct:
	mov word ptr [si], bx
	mov word ptr [si + 2], ax
	mov word ptr [si + 4], 0
	mov word ptr [si + 6], dx
	ret

; Omregn segment:offset AX:BX til 20-bit fysisk DMA-adresse i fdc_dma_phys_addr_*.
fdc_calc_phys_address_pair:
	mov cl, 4
	rol ax, cl
	mov ch, al
	and al, 0F0h
	add ax, bx
	adc ch, 0
	and ch, 0Fh
	mov word ptr cs:[fdc_dma_phys_addr_low], ax
	mov byte ptr cs:[fdc_dma_phys_addr_high], ch
	ret

; Skriv 6-words DMA-parameterblok SI til 80186 DMA kanal 0 (AL=0) eller 1 (AL=1).
fdc_send_dma_param_block:
	cli
	mov di, offset fdc_dma_ch0_ctrl_block
	test al, 1
	je fdc_send_dma_param_block__send_dma_ch1
	mov di, offset fdc_dma_ch1_ctrl_block

fdc_send_dma_param_block__send_dma_ch1:
	mov cx, 6

fdc_send_dma_param_block__dma_send_param_loop:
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

; Anmod om RTM MX-lås på DMA kanal 0 eller 1 før overførsel.
fdc_wait_dma_channel_ready:
	mov dx, offset xios_mx_dma0_msg
	or al, al
	je fdc_wait_dma_channel_ready__dma_channel_wait_call
	mov dx, offset xios_mx_dma1_msg

fdc_wait_dma_channel_ready__dma_channel_wait_call:
	pusha
	mov cl, RTM_SVC_MX_REQUEST
	call rtm_process_svc_call
	popa
	cli
	mov ah, 1
	mov cl, al
	shl ah, cl
	xor byte ptr cs:[fdc_dma_channel_mask], ah
	sti
	ret

; Frigiv RTM MX-lås på DMA kanal 0 eller 1 efter overførsel.
fdc_release_dma_channel:
	cli
	mov ah, 1
	mov cl, al
	shl ah, cl
	or byte ptr cs:[fdc_dma_channel_mask], ah
	mov dx, offset xios_mx_dma0_msg
	or al, al
	je fdc_release_dma_channel__dma_release_ch1
	mov dx, offset xios_mx_dma1_msg

fdc_release_dma_channel__dma_release_ch1:
	pusha
	mov cl, RTM_SVC_MX_RELEASE
	call rtm_process_svc_call
	popa
	sti
	ret

; Styr DMA-kanalvalg og maskering via PPI Control / Port C.
xios_dma_chan_ctrl:
	or al, 0Ah
	out PORT_PPI_CTRL, al
	ret

xios_dma_mask_reg:
	cli
	mov ch, 0F3h
	cmp al, 0
	je xios_dma_mask_reg__mask_reg_wait
	mov ch, 0C7h
	mov cl, 3
	shl ah, cl

xios_dma_mask_reg__mask_reg_wait:
	in al, PORT_PPI_PORTC
	and al, ch
	or al, ah
	out PORT_PPI_PORTC, al
	sti
	ret

; FDC/DMA afbrydelses-stubs: nulstiller FDC-kommando hvis aktiv og sender PCB EOI.
fdc_int10_handler:
	push dx
	mov word ptr cs:[fdc_isr_saved_ax], ax
	cmp byte ptr cs:[fdc_op_in_progress], 1
	jne fdc_isr_chain_next

fdc_isr:
	mov dx, PORT_FDC_CMD
	mov al, 0D8h
	out dx, al

fdc_isr_chain_next:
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
; NMI-handler: gemmer alle CPU-registre i IVT-området 0x0200 og resetter via diag-hook.
xios_nmi_handler:
	mov es, word ptr cs:[xios_auxin_es]
	mov word ptr es:[8], offset xios_auxin_handler
	mov word ptr cs:[xios_auxin_ds], ds
	mov word ptr cs:[xios_auxin_bx], bx
	xor bx, bx
	mov ds, bx
	mov bx, 200h
	mov word ptr [bx], ax
	mov word ptr [bx + 2], dx
	mov word ptr [bx + 4], cx
	mov cx, 0Ah

xios_nmi_handler__nmi_check_port:
	push cx
	mov cx, 0FFFFh

xios_nmi_handler__nmi_exit:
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
