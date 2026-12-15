; =============================================================================
; RC759 Piccoline XIOS (v1.0) — Diskettedriver (FDC) og ramdisk (v1.0)
; =============================================================================

; -----------------------------------------------------------------------------
; DRI XIOS SELDSK: Vælg logisk drev CL og opdatér DPH->DPB ud fra fdc_drive_unit_map.
; Returnerer AX -> DPH (eller 0 hvis enheden ikke findes).
; -----------------------------------------------------------------------------
io_seldsk:
	mov ax, 0000h
	mov al, cl
	mov bx, offset fdc_drive_unit_map
	xlat
	cmp al, 00h
	je io_seldsk__seldsk_error
	test dl, 01h
	je io_seldsk__calc_dph_offset
	mov dx, 0FFFEh
	stc
	rcl dx, cl
	and word ptr cs:[fdc_active_drive_mask], dx
	jmp near ptr io_seldsk__dph_found
io_seldsk__calc_dph_offset:
	mov dx, 0001h
	shl dx, cl
	or word ptr cs:[fdc_active_drive_mask], dx
io_seldsk__dph_found:
	and al, 0F7h
	mov ah, al
	and al, 0F0h
	mov al, ah
	mov bx, offset fdc_dpb_drive_a
	mov ch, cl
	je io_seldsk__check_logged_in
	mov cl, 04h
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
	mov word ptr [bx + 08h], ax
	mov ax, bx
	ret
io_seldsk__seldsk_error:
	mov bx, ax
	ret

; -----------------------------------------------------------------------------
; DRI XIOS READ: Læs sektorer fra floppy (DMA), M-disk (0C0h) eller Winchester (0D0h).
; Opdaterer læsestatistik og returnerer fejlstatus i AL/BL.
; -----------------------------------------------------------------------------
io_read:
	mov bp, sp
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_read_ops
	call fdc_inc_stats_counter
	mov al, byte ptr [bp + 0Eh]
	mov cl, al
	mov bx, offset fdc_drive_unit_map
	xlat
	cmp al, 00h
	je io_read__invalid_unit
	cmp al, 0C0h
	je io_read__mdisk
	cmp al, 0D0h
	je io_read__wdisk
	jmp near ptr io_read__floppy
io_read__mdisk:
	jmp near ptr mdisk_read
io_read__wdisk:
	jmp near ptr wdisk_read
io_read__floppy:
	mov byte ptr cs:[fdc_rw_flags], 08h
	and byte ptr cs:[fdc_rw_flags], al
	and al, 0F7h
	push ax
	mov bx, offset dph_drive_a
	mov al, 14h
	mul cl
	add ax, bx
	mov word ptr cs:[fdc_cur_dph_ptr], ax
	mov si, ax
	mov bx, word ptr [si + 08h]
	mov ax, word ptr [bx]
	mov word ptr cs:[fdc_cur_spt], ax
	mov al, byte ptr [bx + 0Fh]
	mov byte ptr cs:[fdc_cur_sector_shift], al
	mov ax, word ptr [bp + 08h]
	mov bx, word ptr [bp + 06h]
	call fdc_calc_phys_address_pair
	mov word ptr cs:[fdc_dma_command_word], 0AE66h
	pop ax
	and al, 0F0h
	mov bx, 0000h
	je io_read__dispatch_rw
	mov bx, 0002h
io_read__dispatch_rw:
	call word ptr cs:[bx + v10_disk_rw_table]
	cmp byte ptr cs:[fdc_read_error_code], 00h
	je io_read__exit
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_read_errors
	call fdc_inc_stats_counter
io_read__exit:
	mov al, byte ptr cs:[fdc_read_error_code]
	mov bl, al
	ret
io_read__invalid_unit:
	mov al, 01h
	mov bl, al
	ret

; -----------------------------------------------------------------------------
; DRI XIOS WRITE: Skriv sektorer til floppy (DMA), M-disk (0C0h) eller Winchester (0D0h).
; Opdaterer skrivestatistik og returnerer fejlstatus i AL/BL.
; -----------------------------------------------------------------------------
io_write:
	mov bp, sp
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_write_ops
	call fdc_inc_stats_counter
	mov al, byte ptr [bp + 0Eh]
	mov cl, al
	mov bx, offset fdc_drive_unit_map
	xlat
	cmp al, 00h
	je io_write__invalid_unit
	cmp al, 0C0h
	je io_write__mdisk
	cmp al, 0D0h
	je io_write__wdisk
	jmp near ptr io_write__floppy
io_write__mdisk:
	jmp near ptr mdisk_write
io_write__wdisk:
	jmp near ptr wdisk_write
io_write__floppy:
	mov byte ptr cs:[fdc_rw_flags], 08h
	and byte ptr cs:[fdc_rw_flags], al
	and al, 0F7h
	push ax
	mov bx, offset dph_drive_a
	mov al, 14h
	mul cl
	add ax, bx
	mov word ptr cs:[fdc_cur_dph_ptr], ax
	mov si, ax
	mov bx, word ptr [si + 08h]
	mov ax, word ptr [bx]
	mov word ptr cs:[fdc_cur_spt], ax
	mov al, byte ptr [bx + 0Fh]
	mov byte ptr cs:[fdc_cur_sector_shift], al
	mov ax, word ptr [bp + 08h]
	mov bx, word ptr [bp + 06h]
	call fdc_calc_phys_address_pair
	mov word ptr cs:[fdc_dma_command_word], 76A6h
	pop ax
	and al, 0F0h
	mov bx, 0000h
	je io_write__dispatch_rw
	mov bx, 0002h
io_write__dispatch_rw:
	call word ptr cs:[bx + v10_disk_rw_table]
	cmp byte ptr cs:[fdc_write_error_code], 00h
	je io_write__exit
	mov al, byte ptr [bp + 0Eh]
	mov bx, offset fdc_stats_write_errors
	call fdc_inc_stats_counter
io_write__exit:
	mov al, byte ptr cs:[fdc_write_error_code]
	mov bl, al
	ret
io_write__invalid_unit:
	mov al, 01h
	mov bl, al
	ret
v10_disk_rw_table:
	dw fdc_exec_op_init

; -----------------------------------------------------------------------------
; DRI XIOS FLUSHBUF: No-op i v1.0 (returnerer AL=0, succes).
; -----------------------------------------------------------------------------
io_flushbuf:
	xor al, al
	ret

; -----------------------------------------------------------------------------
; Start floppy-I/O: konvertér til 1-baseret sektor, vælg drev og fordel sektorer over sporgrænser.
; Genindlæser motor-timeout og nulstiller fdc_op_in_progress ved afslutning.
; -----------------------------------------------------------------------------
fdc_exec_op_init:
	mov byte ptr cs:[fdc_dma_channel_num], 00h
	inc word ptr [bp + 0Ah]
	mov byte ptr cs:[fdc_op_in_progress], 01h
	mov ah, byte ptr [bp + 0Eh]
	call fdc_select_drive_unit
	mov byte ptr cs:[fdc_multi_track_flag], 00h
fdc_exec_prep_command:
	mov ax, word ptr cs:[fdc_cur_spt]
	sub ax, word ptr [bp + 0Ah]
	inc ax
	mov dl, byte ptr [bp + 0Fh]
	xor dh, dh
	cmp ax, dx
	jae fdc_exec_prep_command__single_track
	mov word ptr cs:[fdc_sectors_to_transfer], ax
	sub dx, ax
	push dx
	call fdc_exec_command_check
	pop dx
	jb fdc_exec_prep_command__prep_exit
	mov byte ptr [bp + 0Fh], dl
	mov word ptr [bp + 0Ah], 0001h
	inc word ptr [bp + 0Ch]
	inc byte ptr cs:[fdc_multi_track_flag]
	jmp near ptr fdc_exec_prep_command
fdc_exec_prep_command__single_track:
	mov word ptr cs:[fdc_sectors_to_transfer], dx
	call fdc_exec_command_check
fdc_exec_prep_command__prep_exit:
	mov ah, byte ptr [bp + 0Eh]
	call fdc_load_drive_timing_byte
	mov byte ptr cs:[fdc_op_in_progress], 00h
	ret

; -----------------------------------------------------------------------------
; Udfør enkeltspors DMA-overførsel på WD2797 med søgning og op til 10 forsøg.
; Rekalibrerer drev ved første adgang eller halvvejs gennem forsøgene.
; -----------------------------------------------------------------------------
fdc_exec_command_check:
	call fdc_test_busy
	jae fdc_exec_command_check__check_drive_config
	call fdc_set_error_flags
	ret
fdc_exec_command_check__check_drive_config:
	mov ax, 0001h
	mov cl, byte ptr [bp + 0Eh]
	shl ax, cl
	and ax, word ptr cs:[fdc_active_drive_mask]
	jne fdc_exec_command_check__restore_drive
	mov bl, byte ptr [bp + 0Eh]
	xor bh, bh
	cmp byte ptr cs:[bx + fdc_drive_cur_cyl_table], 0FFh
	jne fdc_exec_command_check__setup_seek
fdc_exec_command_check__restore_drive:
	not ax
	and word ptr cs:[fdc_active_drive_mask], ax
	call fdc_restore_track0
	jae fdc_exec_command_check__setup_seek
	call fdc_set_error_flags
	ret
fdc_exec_command_check__setup_seek:
	cmp byte ptr cs:[fdc_multi_track_flag], 00h
	jne fdc_exec_command_check__advance_dma_and_step
	mov ax, word ptr cs:[fdc_sectors_to_transfer]
	mov word ptr cs:[fdc_sectors_remaining], ax
	mov dx, PORT_FDC_DATA
	mov si, offset fdc_dma_descriptor_block
	call fdc_setup_dma_transfer_size
	call fdc_seek_track
	jae fdc_exec_command_check__setup_dma_ctrl
	call fdc_set_error_flags
	ret
fdc_exec_command_check__advance_dma_and_step:
	mov ax, word ptr cs:[fdc_sectors_remaining]
	mov cl, byte ptr cs:[fdc_cur_sector_shift]
	add cl, 07h
	shl ax, cl
	add word ptr cs:[fdc_dma_phys_addr_low], ax
	adc byte ptr cs:[fdc_dma_phys_addr_high], 00h
	mov ax, word ptr cs:[fdc_sectors_to_transfer]
	mov word ptr cs:[fdc_sectors_remaining], ax
	mov dx, PORT_FDC_DATA
	mov si, offset fdc_dma_descriptor_block
	call fdc_setup_dma_transfer_size
	and byte ptr cs:[fdc_rw_flags], 08h
	jne fdc_exec_command_check__step_in
	test word ptr [bp + 0Ch], 0001h
	jne fdc_exec_command_check__setup_dma_ctrl
fdc_exec_command_check__step_in:
	call fdc_step_in
	jae fdc_exec_command_check__setup_dma_ctrl
	call fdc_set_error_flags
	ret
fdc_exec_command_check__setup_dma_ctrl:
	mov byte ptr cs:[fdc_cmd_byte_count], 01h
	mov byte ptr cs:[fdc_sector_size_code], 00h
	mov bx, 0FEFFh
	mov si, offset fdc_dma_descriptor_block
	and word ptr [si + 0Ah], bx
	cmp byte ptr [bp + 0Fh], 01h
	je fdc_exec_command_check__setup_density
	mov byte ptr cs:[fdc_sector_size_code], 10h
	inc byte ptr cs:[fdc_cmd_byte_count]
	not bx
	mov si, offset fdc_dma_descriptor_block
	or word ptr [si + 0Ah], bx
	mov ax, word ptr cs:[fdc_cur_spt]
	sub ax, word ptr [bp + 0Ah]
	inc ax
	cmp ax, word ptr cs:[fdc_sectors_to_transfer]
	je fdc_exec_command_check__setup_density
	inc byte ptr cs:[fdc_cmd_byte_count]
fdc_exec_command_check__setup_density:
	mov byte ptr cs:[fdc_density_flag], 00h
	test word ptr [bp + 0Ch], 0001h
	je fdc_exec_command_check__retry_init
	and byte ptr cs:[fdc_rw_flags], 08h
	jne fdc_exec_command_check__retry_init
	mov byte ptr cs:[fdc_density_flag], 02h
fdc_exec_command_check__retry_init:
	mov cx, 000Ah
fdc_exec_command_check__retry_loop:
	push cx
	cmp cx, 0005h
	jne fdc_exec_command_check__exec_transfer
	call fdc_set_motor_enable
	call fdc_seek_track
	jae fdc_exec_command_check__exec_transfer
	pop cx
	call fdc_set_error_flags
	ret
fdc_exec_command_check__exec_transfer:
	cli
	call fdc_check_door_active_drives
	sti
	mov al, 00h
	call fdc_wait_dma_channel_ready
	mov ah, 04h
	mov al, byte ptr cs:[fdc_dma_channel_num]
	call fdc_dma_mask_reg
	mov si, offset fdc_dma_descriptor_block
	mov al, byte ptr cs:[fdc_dma_channel_num]
	call fdc_send_dma_param_block
	cmp word ptr cs:[fdc_dma_command_word], 0AE66h
	jne fdc_exec_command_check__exec_write
	call fdc_cmd_read_sector
	mov al, 00h
	call fdc_release_dma_channel
	call fdc_check_read_status
	mov bx, offset fdc_stats_read_retries
	jb fdc_exec_command_check__retry_next
	jmp near ptr fdc_exec_command_check__success
fdc_exec_command_check__exec_write:
	call fdc_cmd_write_sector
	mov al, 00h
	call fdc_release_dma_channel
	call fdc_check_write_status
	mov bx, offset fdc_stats_write_retries
	jb fdc_exec_command_check__retry_next
	jmp near ptr fdc_exec_command_check__success
fdc_exec_command_check__retry_next:
	mov al, byte ptr [bp + 0Eh]
	call fdc_inc_stats_counter
	pop cx
	dec cx
	je fdc_exec_command_check__fail
	jmp near ptr fdc_exec_command_check__retry_loop
fdc_exec_command_check__success:
	pop cx
	clc
	ret
fdc_exec_command_check__fail:
	stc
	ret

; -----------------------------------------------------------------------------
; Sæt både læse- og skrivefejlkode til 1 og returnér CF=1.
; -----------------------------------------------------------------------------
fdc_set_error_flags:
	mov byte ptr cs:[fdc_read_error_code], 01h
	mov byte ptr cs:[fdc_write_error_code], 01h
	stc
	ret

; -----------------------------------------------------------------------------
; Tæl 16-bit diskstatistik-tæller i tabel BX op for drev AL, hvis drevet er markeret klar.
; -----------------------------------------------------------------------------
fdc_inc_stats_counter:
	mov cl, al
	mov ax, 0001h
	shl ax, cl
	test word ptr cs:[fdc_drive_ready_mask], ax
	je fdc_inc_stats_counter__ret
	shl cl, 1
	xor ch, ch
	mov si, cx
	inc word ptr [bx + si]
fdc_inc_stats_counter__ret:
	ret

; -----------------------------------------------------------------------------
; Opdatér WD2797-fejlstatistik ud fra satte statusbits i fdc_status_reg_0.
; -----------------------------------------------------------------------------
fdc_update_err_stats_counters:
	mov cl, byte ptr [bp + 0Eh]
	mov al, cl
	mov ax, 0001h
	shl ax, cl
	test word ptr cs:[fdc_drive_ready_mask], ax
	je fdc_update_err_stats_counters__ret
	shl cl, 1
	xor ch, ch
	mov si, cx
	mov cx, 0008h
	mov al, 01h
fdc_update_err_stats_counters__loop:
	test byte ptr cs:[fdc_status_reg_0], al
	je fdc_update_err_stats_counters__next
	inc word ptr [bx + si]
fdc_update_err_stats_counters__next:
	add si, 0004h
	shl al, 1
	loop fdc_update_err_stats_counters__loop
fdc_update_err_stats_counters__ret:
	ret

; -----------------------------------------------------------------------------
; Reservér delt FDC via DPC, tænd motor/vælg fysisk drev AH i PORT_FDC_CTRL.
; Sover 141 ticks (xios_rtm_svc_call 8Dh) hvis motoren var slukket.
; -----------------------------------------------------------------------------
fdc_select_drive_unit:
	cli
	push ax
	call dpc_reserve_fdc
	pop ax
	sti
	mov cl, ah
	mov ch, 02h
	shl ch, cl
	and ch, byte ptr cs:[fdc_active_drive_fcr]
	mov al, 02h
	and ah, 01h
	je fdc_select_drive_unit__motor_selected
	shl al, 1
fdc_select_drive_unit__motor_selected:
	cli
	mov byte ptr cs:[fdc_motor_timeout_counter], 00h
	sti
	or al, ah
	mov ah, byte ptr cs:[fdc_active_drive_fcr]
	and ah, 0FEh
	or al, ah
	mov byte ptr cs:[fdc_active_drive_fcr], al
	mov dx, PORT_FDC_CTRL
	out dx, al
	cmp ch, 00h
	jne fdc_select_drive_unit__ret
	mov dx, 003Ch
	mov cl, 8Dh
	pusha
	call xios_rtm_svc_call
	popa
fdc_select_drive_unit__ret:
	ret

; -----------------------------------------------------------------------------
; Kaldes hvert sekund fra RTC-ISR: tæller fdc_motor_timeout_counter ned.
; Slukker motorer og sætter mediaskift-flag (xt_door / dph.mf) ved udløb.
; -----------------------------------------------------------------------------
fdc_motor_timeout_tick:
	cmp byte ptr cs:[fdc_motor_timeout_counter], 00h
	je fdc_motor_timeout_tick__ret
	dec byte ptr cs:[fdc_motor_timeout_counter]
	jne fdc_motor_timeout_tick__ret
	mov ah, 00h
	call fdc_deselect_drive_unit
	mov ah, 01h
	call fdc_deselect_drive_unit
	mov byte ptr cs:[xt_door], 0FFh
	mov di, offset dph_drive_a
	mov byte ptr [di + 05h], 0FFh
	mov di, offset dph_drive_b
	mov byte ptr [di + 05h], 0FFh
	mov byte ptr cs:[dpc_fdc_reserve_flag], 0FFh
fdc_motor_timeout_tick__ret:
	ret

; -----------------------------------------------------------------------------
; Sluk motor for drev AH (0=A, 1=B) i fdc_active_drive_fcr og PORT_FDC_CTRL.
; -----------------------------------------------------------------------------
fdc_deselect_drive_unit:
	mov al, 0FDh
	and ah, 01h
	je fdc_deselect_drive_unit__write_port
	mov al, 0FBh
fdc_deselect_drive_unit__write_port:
	and al, byte ptr cs:[fdc_active_drive_fcr]
	mov byte ptr cs:[fdc_active_drive_fcr], al
	mov dx, PORT_FDC_CTRL
	out dx, al
	ret

; -----------------------------------------------------------------------------
; Genindlæs floppy motor-timeout fra NVRAM (+14h) til fdc_motor_timeout_counter.
; -----------------------------------------------------------------------------
fdc_load_drive_timing_byte:
	cli
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + 14h]
	mov byte ptr cs:[fdc_motor_timeout_counter], al
	sti
	ret

; -----------------------------------------------------------------------------
; Periodisk dør-/ready-tjek for aktive drev A og B, hvis ingen FDC-operation er aktiv.
; -----------------------------------------------------------------------------
fdc_check_door_all_drives:
	cmp byte ptr cs:[fdc_op_in_progress], 01h
	je fdc_check_door_active_drives__ret
fdc_check_door_active_drives:
	test byte ptr cs:[fdc_drive_unit_map], 0Fh
	je fdc_check_door_active_drives__check_b
	mov di, offset dph_drive_a
	mov al, byte ptr cs:[fdc_active_drive_fcr]
	and al, 0FEh
	call fdc_check_drive_ready
fdc_check_door_active_drives__check_b:
	test byte ptr cs:[fdc_drive_b_unit_map], 0Fh
	je fdc_check_door_active_drives__restore_fcr
	mov di, offset dph_drive_b
	mov al, byte ptr cs:[fdc_active_drive_fcr]
	or al, 01h
	call fdc_check_drive_ready
fdc_check_door_active_drives__restore_fcr:
	mov al, byte ptr cs:[fdc_active_drive_fcr]
	mov dx, PORT_FDC_CTRL
	out dx, al
fdc_check_door_active_drives__ret:
	ret

; -----------------------------------------------------------------------------
; Tjek NOT_READY (bit 7) på PORT_FDC_CMD og sæt xt_door + dph.mf = 0FFh ved døråbning.
; -----------------------------------------------------------------------------
fdc_check_drive_ready:
	mov dx, PORT_FDC_CTRL
	out dx, al
	mov dx, PORT_FDC_CMD
	in al, dx
	test al, 80h
	je fdc_check_drive_ready__ret
	mov byte ptr cs:[xt_door], 0FFh
	mov byte ptr [di + 05h], 0FFh
fdc_check_drive_ready__ret:
	ret

; -----------------------------------------------------------------------------
; Genstart motor på aktivt drev med kort impuls og fald igennem til fdc_restore_track0.
; -----------------------------------------------------------------------------
fdc_set_motor_enable:
	mov ah, 0FDh
	cmp byte ptr [bp + 0Eh], 00h
	je fdc_set_motor_enable__pulse_port
	mov ah, 0FBh
fdc_set_motor_enable__pulse_port:
	mov al, byte ptr cs:[fdc_active_drive_fcr]
	mov dx, PORT_FDC_CTRL
	and al, ah
	out dx, al
	not ah
	or al, ah
	out dx, al
	mov dx, 003Ch
	mov cl, 8Dh
	pusha
	call xios_rtm_svc_call
	popa

; -----------------------------------------------------------------------------
; Send WD2797 Restore (0Ch) til spor 0 og opdatér fdc_drive_cur_cyl_table.
; -----------------------------------------------------------------------------
fdc_restore_track0:
	mov dx, PORT_FDC_CMD
	mov al, 0Ch
	out dx, al
	call fdc_wait
	xor bh, bh
	test byte ptr cs:[fdc_status_reg_0], 04h
	mov bl, byte ptr [bp + 0Eh]
	mov byte ptr cs:[bx + fdc_drive_cur_cyl_table], 00h
	jne fdc_restore_track0__check_err
	mov byte ptr cs:[bx + fdc_drive_cur_cyl_table], 0FFh
fdc_restore_track0__check_err:
	clc
	test byte ptr cs:[fdc_status_reg_0], 10h
	je fdc_restore_track0__ret
	stc
fdc_restore_track0__ret:
	ret

; -----------------------------------------------------------------------------
; WD2797 Seek (1Ch) til målspor med op til 3 forsøg; rekalibrerer ved søgefejl.
; -----------------------------------------------------------------------------
fdc_seek_track:
	mov cx, 0003h
fdc_seek_track__retry_loop:
	push cx
	mov bl, byte ptr [bp + 0Eh]
	xor bh, bh
	mov al, byte ptr cs:[bx + fdc_drive_cur_cyl_table]
	cmp al, 0FFh
	je fdc_seek_track__write_target_cyl
	mov dx, PORT_FDC_TRACK
	out dx, al
fdc_seek_track__write_target_cyl:
	mov ax, word ptr [bp + 0Ch]
	and byte ptr cs:[fdc_rw_flags], 08h
	jne fdc_seek_track__send_seek
	shr ax, 1
fdc_seek_track__send_seek:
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
	test byte ptr cs:[fdc_status_reg_0], 99h
	clc
	pop cx
	je fdc_seek_track__ret
	mov byte ptr cs:[bx + fdc_drive_cur_cyl_table], 0FFh
	push cx
	call fdc_set_motor_enable
	pop cx
	loop fdc_seek_track__retry_loop
	stc
fdc_seek_track__ret:
	ret

; -----------------------------------------------------------------------------
; Send WD2797 Step-In (5Ch) ét spor ind og genopret sporposition ved fejl.
; -----------------------------------------------------------------------------
fdc_step_in:
	mov al, 5Ch
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	xor bh, bh
	mov bl, byte ptr [bp + 0Eh]
	inc byte ptr cs:[bx + fdc_drive_cur_cyl_table]
	test byte ptr cs:[fdc_status_reg_0], 99h
	clc
	je fdc_step_in__ret
	mov byte ptr cs:[bx + fdc_drive_cur_cyl_table], 0FFh
	call fdc_restore_track0
	call fdc_seek_track
fdc_step_in__ret:
	ret

; -----------------------------------------------------------------------------
; Send WD2797 Read Sector (88h) med densitet og multisektor-flag og afvent IRQ.
; -----------------------------------------------------------------------------
fdc_cmd_read_sector:
	mov ax, word ptr [bp + 0Ah]
	mov dx, PORT_FDC_SECTOR
	out dx, al
	mov al, 88h
	or al, byte ptr cs:[fdc_density_flag]
	or al, byte ptr cs:[fdc_sector_size_code]
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	ret

; -----------------------------------------------------------------------------
; Aktiver precomp ved spor >= 42 (2Ah) og send WD2797 Write Sector (A8h).
; -----------------------------------------------------------------------------
fdc_cmd_write_sector:
	mov ah, byte ptr cs:[fdc_active_drive_fcr]
	and ah, 0EFh
	mov dx, PORT_FDC_TRACK
	in al, dx
	cmp al, 2Ah
	jb fdc_cmd_write_sector__write_ctrl
	or ah, 10h
fdc_cmd_write_sector__write_ctrl:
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
	db 0B0h, 0D8h, 0BAh, 80h, 02h, 0EEh, 0C3h

; -----------------------------------------------------------------------------
; Sæt fdc_wait_flag=1 og sov på RTM-flag 8 indtil FDC-ISR vækker processen.
; -----------------------------------------------------------------------------
fdc_wait:
	mov byte ptr cs:[fdc_wait_flag], 01h
	mov dx, 0008h
	call rtm_timer_wait
	ret

; -----------------------------------------------------------------------------
; WD2797 FDC IRQ-handler: læser status, sender Force Interrupt (0D0h) og læser DMA-resttæller.
; Kvitterer 8259A/80186 EOI og signalerer RTM-flag 8.
; -----------------------------------------------------------------------------
fdc_irq_handler:
	cli
	mov word ptr cs:[fdc_irq_saved_ax], ax
	mov word ptr cs:[fdc_irq_saved_ss], ss
	mov word ptr cs:[fdc_irq_saved_sp], sp
	mov ax, cs
	mov ss, ax
	mov sp, offset fdc_irq_saved_ss
	pusha
	push ds
	push es
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	mov dx, PORT_FDC_CMD
	in al, dx
	mov byte ptr cs:[fdc_status_reg_0], al
	mov al, 0D0h
	out dx, al
	mov cx, 0009h
fdc_irq_handler__delay:
	loop fdc_irq_handler__delay
	in al, dx
	mov dx, 0FFC8h
	cmp byte ptr cs:[fdc_dma_channel_num], 00h
	je fdc_irq_handler__read_dma_cnt
	mov dx, 0FFD8h
fdc_irq_handler__read_dma_cnt:
	in ax, dx
	mov word ptr cs:[fdc_status_reg_1_2], ax
	mov dx, 0000h
	mov al, 20h
	out dx, al
	mov dx, PORT_PCB_EOI
	mov ax, 8000h
	out dx, ax
	cmp byte ptr cs:[fdc_wait_flag], 01h
	jne fdc_irq_handler__exit
	mov byte ptr cs:[fdc_wait_flag], 00h
	mov dx, 0008h
	call rtm_set_flag
fdc_irq_handler__exit:
	pop es
	pop ds
	popa
	mov ss, word ptr cs:[fdc_irq_saved_ss]
	mov sp, word ptr cs:[fdc_irq_saved_sp]
	mov ax, word ptr cs:[fdc_irq_saved_ax]
	jmp dword ptr cs:[0038h]

; -----------------------------------------------------------------------------
; Test om WD2797 er optaget eller ikke klar (PORT_FDC_CMD & 81h); returnerer CF=1 hvis optaget.
; -----------------------------------------------------------------------------
fdc_test_busy:
	mov dx, PORT_FDC_CMD
	in al, dx
	and al, 81h
	clc
	je fdc_test_busy__ret
	stc
fdc_test_busy__ret:
	ret

; -----------------------------------------------------------------------------
; Kontrollér WD2797 læsestatus og DMA-resttæller; tæl fejl op ved fejl (CF=1).
; -----------------------------------------------------------------------------
fdc_check_read_status:
	mov byte ptr cs:[fdc_read_error_code], 00h
	mov al, byte ptr cs:[fdc_status_reg_0]
	test al, 0BFh
	jne fdc_check_read_status__error
	cmp word ptr cs:[fdc_status_reg_1_2], 0000h
	jne fdc_check_read_status__error
	clc
	ret
fdc_check_read_status__error:
	mov bx, offset fdc_stats_seek_errors
	call fdc_update_err_stats_counters
	inc byte ptr cs:[fdc_read_error_code]
	stc
	ret

; -----------------------------------------------------------------------------
; Kontrollér WD2797 skrivestatus; returnerer kode 2 ved skrivebeskyttelse (bit 6), ellers 1.
; -----------------------------------------------------------------------------
fdc_check_write_status:
	mov byte ptr cs:[fdc_write_error_code], 00h
	mov al, byte ptr cs:[fdc_status_reg_0]
	test al, 0FFh
	jne fdc_check_write_status__error
	cmp word ptr cs:[fdc_status_reg_1_2], 0000h
	jne fdc_check_write_status__error
	clc
	ret
fdc_check_write_status__error:
	mov bx, offset fdc_stats_recal_errors
	call fdc_update_err_stats_counters
	mov byte ptr cs:[fdc_write_error_code], 01h
	mov al, byte ptr cs:[fdc_status_reg_0]
	test al, 40h
	je fdc_check_write_status__fail_ret
	mov byte ptr cs:[fdc_write_error_code], 02h
fdc_check_write_status__fail_ret:
	stc
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 5: Rekalibrér drev til spor 0 med Restore (0Ch).
; -----------------------------------------------------------------------------
int28_fn_05_recalibrate:
	mov byte ptr cs:[fdc_op_in_progress], 01h
	mov bp, sp
	mov ah, byte ptr [bp + 14h]
	call fdc_select_drive_unit
	mov al, 0Ch
	and al, 0FBh
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	jmp near ptr fdc_track_rw_common_exit
int28_fn_06_reserved:
	ret
int28_fn_07_reserved:
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 8: Step ét spor ind (5Ch) på valgt drev.
; -----------------------------------------------------------------------------
int28_fn_08_step_in:
	mov byte ptr cs:[fdc_op_in_progress], 01h
	mov bp, sp
	mov ah, byte ptr [bp + 14h]
	call fdc_select_drive_unit
	mov al, 5Ch
	and al, 0FBh
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	jmp near ptr fdc_track_rw_common_exit
int28_fn_09_step_out:
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 10: Skriv råt spor via DMA (Write Track 0F4h til formatering).
; -----------------------------------------------------------------------------
int28_fn_10_write_track:
	mov byte ptr cs:[fdc_op_in_progress], 01h
	mov bp, sp
	mov ax, word ptr [bp + 0Ch]
	mov bx, word ptr [bp + 0Ah]
	call fdc_calc_phys_address_pair
	mov word ptr cs:[fdc_dma_command_word], 76A6h
	mov al, 00h
	call fdc_wait_dma_channel_ready
	mov byte ptr cs:[fdc_dma_channel_num], al
	mov ah, 04h
	mov al, byte ptr cs:[fdc_dma_channel_num]
	call fdc_dma_mask_reg
	mov ah, byte ptr [bp + 14h]
	call fdc_select_drive_unit
	mov byte ptr cs:[fdc_write_error_code], 01h
	call fdc_test_busy
	jae int28_fn_10_write_track__prep
	jmp near ptr int28_fn_10_write_track__done
int28_fn_10_write_track__prep:
	mov ax, word ptr [bp + 0Eh]
	mov dx, PORT_FDC_DATA
	mov si, offset fdc_dma_descriptor_block
	call fdc_setup_dma_descriptor
	mov byte ptr cs:[fdc_sector_size_code], 00h
	mov byte ptr cs:[fdc_cmd_byte_count], 00h
	mov byte ptr cs:[fdc_density_flag], 00h
	cmp byte ptr [bp + 12h], 00h
	je int28_fn_10_write_track__send_dma
	mov byte ptr cs:[fdc_density_flag], 02h
int28_fn_10_write_track__send_dma:
	mov si, offset fdc_dma_descriptor_block
	mov al, byte ptr cs:[fdc_dma_channel_num]
	call fdc_send_dma_param_block
	mov al, 0F4h
	call fdc_send_raw_track_cmd
int28_fn_10_write_track__done:
	mov al, byte ptr cs:[fdc_dma_channel_num]
	call fdc_release_dma_channel
	jmp near ptr fdc_track_rw_common_exit
fdc_send_raw_track_cmd:
	mov dl, byte ptr [bp + 12h]
	shl dl, 1
	or al, dl
	mov dx, PORT_FDC_CMD
	out dx, al
	call fdc_wait
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 11: Læs råt spor via DMA (Read Track 0E4h).
; -----------------------------------------------------------------------------
int28_fn_11_read_track:
	mov byte ptr cs:[fdc_op_in_progress], 01h
	mov bp, sp
	mov ax, word ptr [bp + 0Ch]
	mov bx, word ptr [bp + 0Ah]
	call fdc_calc_phys_address_pair
	mov word ptr cs:[fdc_dma_command_word], 0AE66h
	mov al, 00h
	call fdc_wait_dma_channel_ready
	mov byte ptr cs:[fdc_dma_channel_num], al
	mov ah, 04h
	mov al, byte ptr cs:[fdc_dma_channel_num]
	call fdc_dma_mask_reg
	mov ah, byte ptr [bp + 14h]
	call fdc_select_drive_unit
	mov byte ptr cs:[fdc_write_error_code], 01h
	call fdc_test_busy
	jae int28_fn_11_read_track__prep
	jmp near ptr int28_fn_11_read_track__done
int28_fn_11_read_track__prep:
	mov ax, word ptr [bp + 0Eh]
	mov dx, PORT_FDC_DATA
	mov si, offset fdc_dma_descriptor_block
	call fdc_setup_dma_descriptor
	mov byte ptr cs:[fdc_sector_size_code], 00h
	mov byte ptr cs:[fdc_cmd_byte_count], 00h
	mov byte ptr cs:[fdc_density_flag], 00h
	cmp byte ptr [bp + 12h], 00h
	je int28_fn_11_read_track__send_dma
	mov byte ptr cs:[fdc_density_flag], 02h
int28_fn_11_read_track__send_dma:
	mov si, offset fdc_dma_descriptor_block
	mov al, byte ptr cs:[fdc_dma_channel_num]
	call fdc_send_dma_param_block
	mov al, 0E4h
	call fdc_send_raw_track_cmd
int28_fn_11_read_track__done:
	mov al, byte ptr cs:[fdc_dma_channel_num]
	call fdc_release_dma_channel
	jmp near ptr fdc_track_rw_common_exit
	db 0C3h
fdc_track_rw_common_exit:
	mov ah, byte ptr [bp + 14h]
	call fdc_load_drive_timing_byte
	mov al, byte ptr cs:[fdc_status_reg_0]
	mov byte ptr cs:[fdc_op_in_progress], 00h
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 13: Returnér ES:AX -> diskstatistik-tabeller (fdc_stats_read_ops).
; -----------------------------------------------------------------------------
int28_fn_13_disk_stats:
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov ax, offset fdc_stats_read_ops
	ret
int28_fn_14_reserved:
	ret
mdisk_base_seg:
	db 00h, 00h

; -----------------------------------------------------------------------------
; M-disk læsning: kopiér CX ord fra RAM-disk segment til callerens buffer.
; -----------------------------------------------------------------------------
mdisk_read:
	call mdisk_calc_seg_and_words
	push es
	les di, dword ptr [bp + 06h]
	xor si, si
	push ds
	mov ds, bx
	rep movsw
	pop ds
	pop es
	xor ax, ax
	ret

; -----------------------------------------------------------------------------
; M-disk skrivning: kopiér CX ord fra callerens buffer til RAM-disk segment.
; -----------------------------------------------------------------------------
mdisk_write:
	call mdisk_calc_seg_and_words
	push es
	mov es, bx
	xor di, di
	push ds
	lds si, dword ptr [bp + 06h]
	rep movsw
	pop ds
	pop es
	xor ax, ax
	ret
mdisk_calc_seg_and_words:
	mov bx, word ptr [bp + 0Ch]
	mov cl, 03h
	shl bx, cl
	mov cx, word ptr [bp + 0Ah]
	add bx, cx
	mov cl, 03h
	shl bx, cl
	add bx, word ptr cs:[mdisk_base_seg]
	mov cx, 0040h
	mov al, byte ptr [bp + 0Fh]
	xor ah, ah
	mul cx
	mov cx, ax
	cld
	ret
wdisk_alt_base_seg:
	db 00h, 40h

; -----------------------------------------------------------------------------
; Alternativ RAM-disk/Winchester læsning fra segment 4000h.
; -----------------------------------------------------------------------------
wdisk_read:
	call wdisk_calc_seg_and_words
	push es
	les di, dword ptr [bp + 06h]
	xor si, si
	push ds
	mov ds, bx
wdisk_read__copy_loop:
	mov ax, word ptr [si]
	lodsw
	stosw
	loop wdisk_read__copy_loop
	pop ds
	pop es
	xor ax, ax
	ret

; -----------------------------------------------------------------------------
; Alternativ RAM-disk/Winchester skrivning: ikke understøttet (returnerer AX=1).
; -----------------------------------------------------------------------------
wdisk_write:
	mov ax, 0001h
	ret
wdisk_calc_seg_and_words:
	mov bx, word ptr [bp + 0Ch]
	mov cl, 03h
	shl bx, cl
	mov cx, word ptr [bp + 0Ah]
	add bx, cx
	mov cl, 03h
	shl bx, cl
	add bx, word ptr cs:[wdisk_alt_base_seg]
	mov cx, 0040h
	mov al, byte ptr [bp + 0Fh]
	xor ah, ah
	mul cx
	mov cx, ax
	cld
	ret

; -----------------------------------------------------------------------------
; Beregn byte-antal (sektorer << (psh + 7)) og udfyld 12-byte 80186 DMA-deskriptor.
; -----------------------------------------------------------------------------
fdc_setup_dma_transfer_size:
	mov cl, byte ptr cs:[fdc_cur_sector_shift]
	add cl, 07h
	shl ax, cl
fdc_setup_dma_descriptor:
	mov word ptr [si + 08h], ax
	mov ax, word ptr cs:[fdc_dma_command_word]
	mov word ptr [si + 0Ah], ax
	mov bl, byte ptr cs:[fdc_dma_phys_addr_high]
	xor bh, bh
	cmp ax, 0AE66h
	mov ax, word ptr cs:[fdc_dma_phys_addr_low]
	je fdc_setup_dma_descriptor__read_dir
	mov word ptr [si], 0000h
	mov word ptr [si + 02h], dx
	mov word ptr [si + 04h], bx
	mov word ptr [si + 06h], ax
	ret
fdc_setup_dma_descriptor__read_dir:
	mov word ptr [si], bx
	mov word ptr [si + 02h], ax
	mov word ptr [si + 04h], 0000h
	mov word ptr [si + 06h], dx
	ret

; -----------------------------------------------------------------------------
; Omregn segment:offset AX:BX til 20-bit fysisk DMA-adresse i fdc_dma_phys_addr_*.
; -----------------------------------------------------------------------------
fdc_calc_phys_address_pair:
	mov cl, 04h
	rol ax, cl
	mov ch, al
	and al, 0F0h
	add ax, bx
	adc ch, 00h
	db 80h
v10_xios_fn_14:
	db 0E5h, 0Fh					; and ch, 0Fh (v10_xios_fn_14 = +1)
	mov word ptr cs:[fdc_dma_phys_addr_low], ax
	mov byte ptr cs:[fdc_dma_phys_addr_high], ch
	ret

; -----------------------------------------------------------------------------
; Skriv 6-words DMA-deskriptor SI til 80186 DMA kanal 0 eller 1 PCB-registre.
; -----------------------------------------------------------------------------
fdc_send_dma_param_block:
	cli
	mov di, offset fdc_dma_ch0_ctrl_block
	test al, 01h
	je fdc_send_dma_param_block__loop_init
	mov di, offset fdc_dma_ch1_ctrl_block
fdc_send_dma_param_block__loop_init:
	mov cx, 0006h
fdc_send_dma_param_block__out_loop:
	mov dx, word ptr [di]
	mov ax, word ptr [si]
	out dx, ax
	inc di
	inc di
	inc si
	inc si
	loop fdc_send_dma_param_block__out_loop
	sti
	ret

; -----------------------------------------------------------------------------
; Anmod om RTM MX-lås på DMA kanal 0 eller 1 før overførsel.
; -----------------------------------------------------------------------------
fdc_wait_dma_channel_ready:
	mov dx, offset xios_mx_dma0_msg
	or al, al
	je fdc_wait_dma_channel_ready__mx_req
	mov dx, offset xios_mx_dma1_msg
fdc_wait_dma_channel_ready__mx_req:
	pusha
	mov cl, 89h
	call xios_rtm_svc_call
	popa
	cli
	mov ah, 01h
	mov cl, al
	shl ah, cl
	xor byte ptr cs:[fdc_dma_channel_mask], ah
	sti
	ret

; -----------------------------------------------------------------------------
; Frigiv RTM MX-lås på DMA kanal 0 eller 1 efter overførsel.
; -----------------------------------------------------------------------------
fdc_release_dma_channel:
	cli
	mov ah, 01h
	mov cl, al
	shl ah, cl
	or byte ptr cs:[fdc_dma_channel_mask], ah
	mov dx, offset xios_mx_dma0_msg
	or al, al
	je fdc_release_dma_channel__mx_rel
	mov dx, offset xios_mx_dma1_msg
fdc_release_dma_channel__mx_rel:
	pusha
	mov cl, 8Bh
	call xios_rtm_svc_call
	popa
	sti
	ret

; -----------------------------------------------------------------------------
; Opdatér PPI Port C (74h) DMA-request routing for kanal 0 eller 1.
; -----------------------------------------------------------------------------
fdc_dma_mask_reg:
	cli
	mov ch, 0F3h
	cmp al, 00h
	je fdc_dma_mask_reg__write_port
	mov ch, 0C7h
	mov cl, 03h
	shl ah, cl
fdc_dma_mask_reg__write_port:
	in al, PORT_PPI_PORTC
	and al, ch
	or al, ah
	out PORT_PPI_PORTC, al
	sti
	ret

; -----------------------------------------------------------------------------
; DMA/FDC afbrydelses-handler: sender Force Interrupt (0D8h) hvis kanal 0 er aktiv, og kvitterer PCB EOI.
; -----------------------------------------------------------------------------
fdc_dma_irq_handler:
	push dx
	mov word ptr cs:[fdc_dma_irq_saved_ax], ax
	cmp byte ptr cs:[fdc_op_in_progress], 01h
	jne fdc_dma_irq_handler__eoi
	cmp byte ptr cs:[fdc_dma_channel_num], 00h
	jne fdc_dma_irq_handler__eoi
	mov dx, PORT_FDC_CMD
	mov al, 0D8h
	out dx, al
fdc_dma_irq_handler__eoi:
	mov dx, PORT_PCB_EOI
	mov ax, 8000h
	out dx, ax
	mov ax, word ptr cs:[fdc_dma_irq_saved_ax]
	pop dx
	iret
fdc_dma_command_word:
	db 00h, 00h
fdc_dma_ch0_ctrl_block:
	db 0C6h, 0FFh, 0C4h, 0FFh, 0C2h, 0FFh, 0C0h, 0FFh
	db 0C8h, 0FFh, 0CAh, 0FFh
fdc_dma_ch1_ctrl_block:
	db 0D6h, 0FFh, 0D4h, 0FFh, 0D2h, 0FFh, 0D0h, 0FFh
	db 0D8h, 0FFh, 0DAh, 0FFh
fdc_dma_channel_mask:
	db 03h
fdc_read_error_code:
	db 00h
fdc_write_error_code:
	db 00h
fdc_dma_phys_addr_low:
	db 00h, 00h
fdc_dma_phys_addr_high:
	db 00h
fdc_dma_descriptor_block:
	db 12 dup (0)
fdc_dma_channel_num:
	db 00h
fdc_multi_track_flag:
	db 00h
fdc_rw_flags:
	db 08h
fdc_cmd_byte_count:
	db 00h
fdc_density_flag:
	db 00h
fdc_sector_size_code:
	db 00h
fdc_active_drive_fcr:
	db 48h, 3Ch
fdc_motor_timeout_counter:
	db 00h
fdc_wait_flag:
	db 00h, 00h, 00h
fdc_drive_cur_cyl_table:
	db 00h, 00h
fdc_cur_dph_ptr:
	db 00h, 00h
fdc_cur_spt:
	db 00h, 00h
fdc_cur_sector_shift:
	db 00h
fdc_sectors_to_transfer:
	db 00h, 00h
fdc_sectors_remaining:
	db 00h, 00h
fdc_active_drive_mask:
	db 00h, 00h
fdc_drive_ready_mask:
	db 07h, 00h
fdc_op_in_progress:
	db 00h
fdc_status_reg_0:
	db 00h
fdc_status_reg_1_2:
	db 00h, 00h
fdc_stats_read_ops:
	db 32 dup (0)
fdc_stats_write_ops:
	db 32 dup (0)
fdc_stats_read_errors:
	db 32 dup (0)
fdc_stats_write_errors:
	db 32 dup (0)
fdc_stats_read_retries:
	db 32 dup (0)
fdc_stats_write_retries:
	db 32 dup (0)
fdc_stats_seek_errors:
	db 32 dup (0)
fdc_stats_recal_errors:
	db 19 dup (0)
fdc_stats_recal_errors_tail:
	db 48 dup (0)
fdc_uninit_zero_pool:
	db 1757 dup (0)
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
fdc_irq_saved_ss:
	db 00h, 00h
fdc_irq_saved_sp:
	db 00h, 00h
fdc_irq_saved_ax:
	db 00h, 00h, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 00h, 00h, 00h, 00h
fdc_dma_irq_saved_ax:
	db 00h, 00h, 00h

; -----------------------------------------------------------------------------
; Enhedskort (16 bytes): mapper logisk drev 0..15 til enhedstype (0=ingen, 1=floppy, C0h=M-disk, D0h=W-disk).
; -----------------------------------------------------------------------------
fdc_drive_unit_map:
	db 01h
fdc_drive_b_unit_map:
	db 01h
	db 14 dup (0)

; -----------------------------------------------------------------------------
; Disk Parameter Header (DPH) tabel for logiske drev A..M (20 bytes pr. post).
; -----------------------------------------------------------------------------
dph_drive_a:
	db 8 dup (0)
	db 0Ah, 39h, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
	db 0FFh, 0FFh, 0FFh, 0FFh
dph_drive_b:
	db 8 dup (0)
	db 0Ah, 39h, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
	db 0FFh, 0FFh, 0FFh, 0FFh
	db 200 dup (0)
dph_drive_m:
	db 8 dup (0)
	db 0E7h, 39h, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
	db 0FFh, 0FFh, 0FFh, 0FFh
	db 60 dup (0)

; -----------------------------------------------------------------------------
; Disk Parameter Block (DPB) tabel for drev A (5.25" diskette, 17 bytes pr. format).
; -----------------------------------------------------------------------------
fdc_dpb_drive_a:
	db 08h, 00h, 04h, 0Fh, 00h, 57h, 02h, 0FFh
	db 01h, 0FFh, 00h, 80h, 80h, 04h, 00h, 03h
	db 07h, 08h, 00h, 04h, 0Fh, 00h, 57h, 02h
	db 0FFh, 01h, 0FFh, 00h, 80h, 80h, 04h, 00h
	db 03h, 07h

; -----------------------------------------------------------------------------
; Disk Parameter Block (DPB) tabel for drev B (8"/højdensitet format, 17 bytes pr. format).
; -----------------------------------------------------------------------------
fdc_dpb_drive_b:
	db 12h, 00h, 05h, 1Fh, 01h, 0B0h, 0Ah, 0FFh
	db 04h, 0FFh, 0C0h, 00h, 80h, 04h, 00h, 02h
	db 03h, 12h, 00h, 05h, 1Fh, 00h, 0B0h, 0Ah
	db 0FFh, 04h, 0FFh, 0C0h, 00h, 80h, 04h, 00h
	db 02h, 03h
	db 153 dup (0)
	db 08h, 00h, 03h, 07h, 00h
fdc_dpb_drive_m_params:
	db 0FFh, 00h, 3Fh, 00h, 0C0h
	db 105 dup (0)
cas_crc_accum:
	db 0FFh, 0FFh
cas_prev_timer_cnt:
	db 00h, 00h
cas_last_bit:
	db 00h, 00h, 00h
cas_byte_count:
	db 00h, 00h
cas_block_num:
	db 00h, 00h
cas_record_type:
	db 01h

; -----------------------------------------------------------------------------
; INT 28h fn 26: Læs filhoved-blok (type 1, blok 0) fra kassettebånd.
; -----------------------------------------------------------------------------
int28_fn_26_cas_read_hdr:
	call cas_swap_caller_ds
	mov bx, dx
	mov word ptr cs:[cas_block_num], 0000h
	mov byte ptr cs:[cas_record_type], 01h
	mov word ptr cs:[cas_byte_count], cx
	call cas_read_record
	xchg bx, dx
	xchg bx, cx
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 27: Skriv filhoved-blok (type 1, blok 0) til kassettebånd.
; -----------------------------------------------------------------------------
int28_fn_27_cas_write_hdr:
	call cas_swap_caller_ds
	mov bx, dx
	mov word ptr cs:[cas_block_num], 0000h
	mov word ptr cs:[cas_byte_count], cx
	mov byte ptr cs:[cas_record_type], 01h
	call cas_write_record
	mov dx, bx
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 28: Læs næste datablok (type 2) fra kassettebånd.
; -----------------------------------------------------------------------------
int28_fn_28_cas_read_data:
	call cas_swap_caller_ds
	mov bx, dx
	mov byte ptr cs:[cas_record_type], 02h
	inc word ptr cs:[cas_block_num]
	mov word ptr cs:[cas_byte_count], cx
	call cas_read_record
	xchg bx, dx
	xchg bx, cx
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 29: Skriv næste datablok (type 2) til kassettebånd.
; -----------------------------------------------------------------------------
int28_fn_29_cas_write_data:
	call cas_swap_caller_ds
	mov bx, dx
	mov byte ptr cs:[cas_record_type], 02h
	mov word ptr cs:[cas_byte_count], cx
	inc word ptr cs:[cas_block_num]
	call cas_write_record
	mov dx, bx
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 30 (v1.0): Skriv EOF-blok (type 3) til kassettebånd.
; -----------------------------------------------------------------------------
int28_fn_30_mouse:
	call cas_swap_caller_ds
	mov bx, dx
	mov byte ptr cs:[cas_record_type], 03h
	mov word ptr cs:[cas_byte_count], 0000h
	inc word ptr cs:[cas_block_num]
	call cas_write_record
	mov dx, bx
	ret

; -----------------------------------------------------------------------------
; Læs synk-leader, blokhoved, 128-byte datablokke og CRC fra kassettebånd via Timer 0.
; -----------------------------------------------------------------------------
cas_read_record:
	cli
	push bx
	push cx
	push si
	mov si, 000Ah
	call cas_delay_motor_settle
	mov ax, 0FFFFh
	mov dx, PORT_PCB_T0_MAXA
	out dx, ax
	mov dx, PORT_PCB_T0_MAXB
	out dx, ax
	mov ax, 0C013h
	mov dx, PORT_PCB_T0_CON
	out dx, ax
	mov ax, 0001h
	out 76h, ax
cas_read_record__poll_leader:
	in al, PORT_PPI_PORTA
	and al, 01h
	mov byte ptr cs:[cas_last_bit], al
	mov dx, 3F7Ah
cas_read_record__wait_edge:
	dec dx
	jne cas_read_record__check_edge
	jmp near ptr cas_read_record__err_no_leader
cas_read_record__check_edge:
	call cas_read_bit_period
	jcxz cas_read_record__wait_edge
	mov cx, 0512h
	mov dx, 0465h
cas_read_record__leader_loop:
	push cx
	call cas_read_bit_period
	or cx, cx
	pop cx
	je cas_read_record__poll_leader
	cmp dx, bx
	jcxz cas_read_record__leader_done
	jae cas_read_record__poll_leader
	loop cas_read_record__leader_loop
cas_read_record__leader_done:
	jb cas_read_record__leader_loop
	call cas_read_bit_period
	call cas_read_byte
	cmp al, 03h
	je cas_read_record__check_eof
	cmp al, byte ptr cs:[cas_record_type]
	jne cas_read_record__retry_header
	pop si
	pop cx
	pop bx
	call cas_read_byte
	mov ah, al
	call cas_read_byte
	cmp ax, word ptr cs:[cas_block_num]
	mov al, 04h
	push ax
	jne cas_read_record__exit
	pop ax
	call cas_read_byte
	mov ah, al
	call cas_read_byte
	cmp ax, cx
	jae cas_read_record__start_data
	mov cx, ax
cas_read_record__start_data:
	push cx
cas_read_record__block_loop:
	mov ax, 0000h
	mov word ptr cs:[cas_crc_accum], 0FFFFh
	mov dx, 0080h
cas_read_record__byte_loop:
	call cas_read_byte
	jb cas_read_record__err_no_data
	jcxz cas_read_record__next_byte
	mov byte ptr [bx], al
	inc bx
	dec cx
cas_read_record__next_byte:
	dec dx
	jg cas_read_record__byte_loop
	call cas_read_byte
	mov ah, al
	call cas_read_byte
	not ax
	cmp word ptr cs:[cas_crc_accum], offset vram_scroll_window_block_body
	mov al, 00h
	jne cas_read_record__err_inc
	jcxz cas_read_record__finish_read
	jmp near ptr cas_read_record__block_loop
cas_read_record__err_no_data:
	mov al, 01h
cas_read_record__err_inc:
	inc al
cas_read_record__finish_read:
	pop dx
	sub dx, cx
	push ax
	test al, 03h
	jne cas_read_record__exit
	call cas_read_byte
	jmp near ptr cas_read_record__exit
cas_read_record__retry_header:
	dec si
	je cas_read_record__err_no_leader
	jmp near ptr cas_read_record__poll_leader
cas_read_record__err_no_leader:
	mov al, 03h
	jmp near ptr cas_read_record__err_pop
cas_read_record__check_eof:
	cmp byte ptr cs:[cas_record_type], 01h
	je cas_read_record__retry_header
	mov al, 05h
cas_read_record__err_pop:
	pop si
	pop cx
	pop bx
	sub dx, dx
	push ax
cas_read_record__exit:
	mov ax, 0003h
	out 76h, ax
	pop ax
	cmp ah, 01h
	cmc
	call cas_sync_rtc_sysdat
	sti
	ret

; -----------------------------------------------------------------------------
; Læs 1 byte (8 bit, MSB først) fra kassetteindgang og opdatér CRC (CF=1 ved timeout).
; -----------------------------------------------------------------------------
cas_read_byte:
	push bx
	push cx
	push ax
	mov cl, 08h
cas_read_byte__bit_loop:
	push cx
	call cas_read_bit_period
	jcxz cas_read_byte__timeout
	push bx
	call cas_read_bit_period
	pop ax
	jcxz cas_read_byte__timeout
	add bx, ax
	cmp bx, 08CAh
	cmc
	lahf
	pop cx
	rcl ch, 1
	sahf
	call cas_calc_crc_step
	dec cl
	jne cas_read_byte__bit_loop
	pop ax
	mov al, ch
	clc
cas_read_byte__ret:
	pop cx
	pop bx
	ret
cas_read_byte__timeout:
	pop cx
	pop ax
	stc
	jmp near ptr cas_read_byte__ret

; -----------------------------------------------------------------------------
; Mål tidsperiode mellem to flanker på PPI Port A bit 0 via Timer 0 -> BX.
; -----------------------------------------------------------------------------
cas_read_bit_period:
	mov cx, 0190h
	mov ah, byte ptr cs:[cas_last_bit]
cas_read_bit_period__wait_edge:
	in al, PORT_PPI_PORTA
	and al, 01h
	cmp al, ah
	loope cas_read_bit_period__wait_edge
	mov byte ptr cs:[cas_last_bit], al
	push dx
	mov dx, PORT_PCB_T0_CNT
	in ax, dx
	pop dx
	mov bx, ax
	mov ax, word ptr cs:[cas_prev_timer_cnt]
	mov word ptr cs:[cas_prev_timer_cnt], bx
	sub bx, ax
	ret

; -----------------------------------------------------------------------------
; Skriv synk-leader, blokhoved, 128-byte datablokke, CRC og trailer til kassettebånd.
; -----------------------------------------------------------------------------
cas_write_record:
	cli
	push bx
	push cx
	mov ax, 0C013h
	mov dx, PORT_PCB_T0_CON
	out dx, ax
	mov ax, 05DCh
	mov dx, PORT_PCB_T0_MAXA
	out dx, ax
	mov dx, PORT_PCB_T0_MAXB
	out dx, ax
	call cas_delay_motor_settle
	mov ax, 0001h
	out 76h, ax
	mov cx, 07E8h
cas_write_record__leader_loop:
	stc
	call cas_write_bit
	loop cas_write_record__leader_loop
	clc
	call cas_write_bit
	mov al, byte ptr cs:[cas_record_type]
	push ax
	call cas_write_byte
	pop ax
	cmp al, 03h
	je cas_write_record__eof_pop
	mov ax, word ptr cs:[cas_block_num]
	push ax
	xchg ah, al
	call cas_write_byte
	pop ax
	call cas_write_byte
	mov ax, word ptr cs:[cas_byte_count]
	push ax
	xchg ah, al
	call cas_write_byte
	pop ax
	call cas_write_byte
	pop cx
	pop bx
cas_write_record__block_loop:
	mov word ptr cs:[cas_crc_accum], 0FFFFh
	mov dx, 0080h
cas_write_record__byte_loop:
	mov al, byte ptr [bx]
	call cas_write_byte
	jcxz cas_write_record__next_byte
	inc bx
	dec cx
cas_write_record__next_byte:
	dec dx
	jg cas_write_record__byte_loop
	mov ax, word ptr cs:[cas_crc_accum]
	not ax
	push ax
	xchg ah, al
	call cas_write_byte
	pop ax
	call cas_write_byte
	or cx, cx
	jne cas_write_record__block_loop
	push cx
	mov cx, 0020h
cas_write_record__trailer_loop:
	stc
	call cas_write_bit
	loop cas_write_record__trailer_loop
	pop cx
	jmp near ptr cas_write_record__exit
cas_write_record__eof_pop:
	pop cx
	pop bx
cas_write_record__exit:
	mov ax, 0000h
	out 76h, ax
	mov ax, 0003h
	out 76h, ax
	sub ax, ax
	call cas_sync_rtc_sysdat
	sti
	ret

; -----------------------------------------------------------------------------
; Skriv 1 byte (MSB først) til kassettebånd og opdatér løbende CRC.
; -----------------------------------------------------------------------------
cas_write_byte:
	push cx
	push ax
	mov ch, al
	mov cl, 08h
cas_write_byte__bit_loop:
	rcl ch, 1
	pushf
	call cas_write_bit
	popf
	call cas_calc_crc_step
	dec cl
	jne cas_write_byte__bit_loop
	pop ax
	pop cx
	ret

; -----------------------------------------------------------------------------
; Modulér 1 bit (1-puls=05DCh, 0-puls=02EEh) via 80186 Timer 0 MAXA/MAXB.
; -----------------------------------------------------------------------------
cas_write_bit:
	mov ax, 05DCh
	jb cas_write_bit__send_pulses
	mov ax, 02EEh
cas_write_bit__send_pulses:
	push dx
	push ax
cas_write_bit__wait_maxa:
	mov dx, PORT_PCB_T0_CON
	in ax, dx
	db 25h, 20h, 00h			; and ax, 0x20
	je cas_write_bit__wait_maxa
	in ax, dx
	db 25h, 0DFh, 0FFh			; and ax, 0xffdf
	out dx, ax
	pop ax
	push ax
	mov dx, PORT_PCB_T0_MAXA
	out dx, ax
cas_write_bit__wait_maxb:
	mov dx, PORT_PCB_T0_CON
	in ax, dx
	db 25h, 20h, 00h			; and ax, 0x20
	je cas_write_bit__wait_maxb
	in ax, dx
	db 25h, 0DFh, 0FFh			; and ax, 0xffdf
	out dx, ax
	pop ax
	mov dx, PORT_PCB_T0_MAXB
	out dx, ax
	pop dx
	ret

; -----------------------------------------------------------------------------
; Opdatér 16-bit CRC (polynomium 0810h) for én bit i CF.
; -----------------------------------------------------------------------------
cas_calc_crc_step:
	mov ax, word ptr cs:[cas_crc_accum]
	rcr ax, 1
	rcl ax, 1
	clc
	jno cas_calc_crc_step__shift
	xor ax, 0810h
	stc
cas_calc_crc_step__shift:
	rcl ax, 1
	mov word ptr cs:[cas_crc_accum], ax
	ret

; -----------------------------------------------------------------------------
; Tænd kassettemotor (PPI kontrolord 2) og vent fast opstartsforsinkelse.
; -----------------------------------------------------------------------------
cas_delay_motor_settle:
	mov ax, 0002h
	out 76h, ax
	mov bl, 96h
cas_delay_motor_settle__outer:
	mov cx, offset kbd_irq_stack_pad
cas_delay_motor_settle__inner:
	loop cas_delay_motor_settle__inner
	dec bl
	jne cas_delay_motor_settle__outer
	ret

; -----------------------------------------------------------------------------
; Læs sekund/minut/time fra RTC og opdatér SYSDAT's TOD-felter efter bånd-I/O.
; -----------------------------------------------------------------------------
cas_sync_rtc_sysdat:
	push dx
	push ax
	push es
	push bx
	mov ax, word ptr cs:[xios_sysdat_segment_val]
	mov es, ax
	mov bx, 0000h
	mov al, 02h
	call rtc_read_reg
	mov byte ptr es:[bx + 82h], al
	mov al, 03h
	call rtc_read_reg
	mov byte ptr es:[bx + 81h], al
	mov al, 04h
	call rtc_read_reg
	mov byte ptr es:[bx + 80h], al
	pop bx
	pop es
	pop ax
	pop dx
	ret

; -----------------------------------------------------------------------------
; Hent callerens DS-segment fra stakken og bevar returadresse/BX.
; -----------------------------------------------------------------------------
cas_swap_caller_ds:
	pop ax
	pop bx
	pop ds
	push ds
	push bx
	push ax
	ret
dpc_prn_reserve_flag:
	db 00h
dpc_prn_reserve_timer:
	db 00h
dpc_fdc_reserve_flag:
	db 00h
dpc_prn_client_mode:
	db 00h
dpc_fdc_client_mode:
	db 00h
dpc_prn_pending_flag:
	db 00h
dpc_prn_statline_flag:
	db 00h

; -----------------------------------------------------------------------------
; INT 28h fn 31 (v1.0 DPC printer): Reservér (AH=1), frigiv (AH=2) eller styr statuslinje-flag (AH=3/4).
; -----------------------------------------------------------------------------
int28_fn_31_palette:
	cmp ah, 01h
	jne dpc_prn_ctrl_subfn
	mov byte ptr cs:[dpc_prn_client_mode], 0FFh

; -----------------------------------------------------------------------------
; Reservér delt DPC-printer via port 0292h; venter på RTM-flag 2 hvis optaget.
; -----------------------------------------------------------------------------
dpc_reserve_printer:
	mov dx, PORT_PRN_RESERVE
	out dx, al
	mov cl, 83h
	mov dl, 02h
	call xios_rtm_svc_call
	mov byte ptr cs:[dpc_prn_reserve_flag], 0FFh
	mov byte ptr cs:[dpc_prn_reserve_timer], 0Ah
	cmp byte ptr cs:[dpc_prn_statline_flag], 0FFh
	jne dpc_reserve_printer__done
	mov cl, 0Ch
	mov dl, 02h
	call io_listst
	mov byte ptr cs:[dpc_prn_pending_flag], 0FFh
dpc_reserve_printer__done:
	xor ax, ax
	ret
dpc_prn_ctrl_subfn:
	cmp ah, 02h
	jne dpc_prn_ctrl_subfn__chk_3
	mov byte ptr cs:[dpc_prn_client_mode], 00h
	ret
dpc_prn_ctrl_subfn__chk_3:
	cmp ah, 03h
	jne dpc_prn_ctrl_subfn__chk_4
	mov byte ptr cs:[dpc_prn_statline_flag], 0FFh
	ret
dpc_prn_ctrl_subfn__chk_4:
	cmp ah, 04h
	jne dpc_prn_ctrl_subfn__err
	mov byte ptr cs:[dpc_prn_statline_flag], 00h
	ret
dpc_prn_ctrl_subfn__err:
	mov ax, 0FFFFh
	ret

; -----------------------------------------------------------------------------
; Periodisk nedtælling: frigiver delt DPC-printer (port 0294h) når timeren udløber.
; -----------------------------------------------------------------------------
dpc_check_prn_release:
	cmp byte ptr cs:[dpc_prn_reserve_flag], 0FFh
	jne dpc_check_prn_release__ret
	cmp byte ptr cs:[dpc_prn_reserve_timer], 00h
	je dpc_check_prn_release__try_rel
	dec byte ptr cs:[dpc_prn_reserve_timer]
	jmp near ptr dpc_check_prn_release__ret
dpc_check_prn_release__try_rel:
	cmp byte ptr cs:[dpc_prn_client_mode], 0FFh
	je dpc_check_prn_release__ret
	mov dx, PORT_PRN_RELEASE
	out dx, al
	xor ax, ax
	mov byte ptr cs:[dpc_prn_reserve_flag], 00h
	mov byte ptr cs:[dpc_prn_reserve_timer], 00h
	mov byte ptr cs:[dpc_prn_pending_flag], 00h
dpc_check_prn_release__ret:
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 32 (v1.0 DPC disk): Reservér (AH=1) eller frigiv (AH=2) delt FDC.
; -----------------------------------------------------------------------------
int28_fn_32_reserved:
	cmp ah, 01h
	jne dpc_fdc_ctrl_subfn
	mov byte ptr cs:[dpc_fdc_client_mode], 0FFh

; -----------------------------------------------------------------------------
; Reservér delt DPC-FDC via port 028Eh; venter på RTM-flag 1 hvis optaget.
; -----------------------------------------------------------------------------
dpc_reserve_fdc:
	mov dx, PORT_FDC_RESERVE
	mov al, 0FFh
	out dx, al
	in al, dx
	and al, 80h
	je dpc_reserve_fdc__ret
	mov dl, 01h
	mov cl, 83h
	call xios_rtm_svc_call
dpc_reserve_fdc__ret:
	ret
dpc_fdc_ctrl_subfn:
	cmp ah, 02h
	jne dpc_fdc_ctrl_subfn__err
	mov byte ptr cs:[dpc_fdc_client_mode], 00h
	ret
dpc_fdc_ctrl_subfn__err:
	mov ax, 0FFFFh
	ret

; -----------------------------------------------------------------------------
; Frigiver delt DPC-FDC (port 0290h) hvis reserveret og ikke klient-låst.
; -----------------------------------------------------------------------------
dpc_check_fdc_release:
	cmp byte ptr cs:[dpc_fdc_reserve_flag], 0FFh
	jne dpc_check_fdc_release__ret
	cmp byte ptr cs:[dpc_fdc_client_mode], 0FFh
	je dpc_check_fdc_release__ret
	mov ax, word ptr cs:[0088h]
	and ax, 0EFFFh
	jne dpc_check_fdc_release__ret
	mov dx, PORT_FDC_RELEASE
	out dx, al
	mov byte ptr cs:[dpc_fdc_reserve_flag], 00h
dpc_check_fdc_release__ret:
	ret

; -----------------------------------------------------------------------------
; Periodisk oprydning (kaldes fra RTC-ISR): frigiv både delt FDC og delt printer.
; -----------------------------------------------------------------------------
dpc_release_shared_devices:
	call dpc_check_fdc_release
	call dpc_check_prn_release
	ret
