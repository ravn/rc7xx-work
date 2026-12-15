; =============================================================================
; RC759 Piccoline XIOS — Modul DISK: Floppydisk (WD2797), M-disk, Winchester & DPH/DPB/BCB
; =============================================================================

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
	xlat byte ptr [bx]				; al = fdc_drive_unit_map[cl]
	cmp al, 0					; if (unit == 0) return 0;
	je io_seldsk__seldsk_error
	test dl, 1					; if (dl & 1) /* ikke førstegangs-login */
	je io_seldsk__calc_dph_offset
	mov dx, 0FFFEh
	stc
	rcl dx, cl
	and cs:[fdc_active_drive_mask], dx		;   active_mask &= ~(1 << cl);
	jmp near ptr io_seldsk__dph_found

io_seldsk__calc_dph_offset:
	mov dx, 1
	shl dx, cl
	or cs:[fdc_active_drive_mask], dx		; else active_mask |= (1 << cl);

io_seldsk__dph_found:
	and al, (NOT FDC_CTRL_PRECOMP_EN) AND 0FFh	; sluk forhåndskomp.
	mov ah, al
	and al, 0F0h
	mov al, ah
	mov bx, offset fdc_dpb_drive_a			; dpb_base = fdc_dpb_drive_a
	mov ch, cl
	je io_seldsk__check_logged_in			; if (unit & 0xF0) {
	mov cl, 4
	shr al, cl					;   unit >>= 4;
	mov bx, offset fdc_dpb_drive_b			;   dpb_base = fdc_dpb_drive_b; }

io_seldsk__check_logged_in:
	dec al
	mov cl, 11h
	mul cl
	add ax, bx					; ax = dpb_base + (unit - 1) * 17
	push ax
	mov cl, ch
	mov bx, offset dph_drive_a
	mov al, 14h
	mul cl
	add bx, ax					; bx = &dph_drive_a[drive]
	pop ax
	mov [bx].DPH.dpb, ax				; dph->dpb = dpb
	mov ax, bx					; return dph;
	ret

io_seldsk__seldsk_error:
	mov bx, ax
	ret						; return 0;

; DRI XIOS fn (IO_READ): læs sektorer fra floppy, M-disk eller Winchester via DMA.
io_read:
	mov bp, sp
	mov al, 1
	cmp [bp].DISK_IO_FRAME.mult_cnt, 0		; if (bp->mult_cnt == 0) return 1;
	jne io_read__read_start
	ret

io_read__read_start:
	mov al, [bp].DISK_IO_FRAME.drive
	mov bx, offset fdc_stats_read_ops
	call fdc_inc_stats_counter			; fdc_stats_read_ops[bp->drive]++
	mov al, [bp].DISK_IO_FRAME.drive
	mov cl, al
	mov bx, offset fdc_drive_unit_map
	xlat byte ptr [bx]				; al = fdc_drive_unit_map[bp->drive]
	cmp al, 0					; if (unit == 0) return 1;
	jne io_read__read_dma_loop
	mov al, 1
	mov bl, al
	ret

io_read__read_dma_loop:
	cmp al, FDC_UNIT_MDISK				; if (unit == FDC_UNIT_MDISK) return fdc_dma_buf_loop();
	je io_read__read_done
IF HAS_V31_EXT
	cmp al, 0B0h					; if (unit == L-disk)
	je io_read__ldisk
ENDIF
	cmp al, FDC_UNIT_WDISK				; if (unit == FDC_UNIT_WDISK) return fdc_dma_alt_buf_loop();
	je io_read__read_next_sector
	jmp near ptr io_read__read_transfer_done

io_read__read_done:
	jmp near ptr fdc_dma_buf_loop

io_read__read_next_sector:
	jmp near ptr fdc_dma_alt_buf_loop

IF HAS_V31_EXT
io_read__ldisk:
	jmp near ptr ldisk_read
ENDIF

io_read__read_transfer_done:
	mov cs:[fdc_rw_flags], 8
	and cs:[fdc_rw_flags], al			; rw_flags = unit & 8;
	and al, (NOT FDC_CTRL_PRECOMP_EN) AND 0FFh	; sluk forhåndskomp.
	push ax
	mov bx, offset dph_drive_a
	mov al, 14h
	mul cl
	add ax, bx
	mov cs:[fdc_cur_dpb_ptr], ax			; cur_dph = &dph_drive_a[drive];
	mov si, ax
	mov bx, [si].DPH.dpb				; dpb = cur_dph->dpb;
	mov ax, [bx]
	mov cs:[fdc_cur_spt], ax			; cur_spt = dpb->spt;
	mov al, [bx].DPB.psh
	mov cs:[fdc_cur_sector_shift], al		; cur_sector_shift = dpb->psh;
	mov ax, [bp].DISK_IO_FRAME.dma_seg
	mov bx, [bp].DISK_IO_FRAME.dma_off
	call fdc_calc_phys_address_pair			; calc_phys_addr(dma_seg, dma_off);
	mov cs:[fdc_dma_command_word], 0AE66h		; dma_cmd = DMA_READ_CMD;
	pop ax
	and al, 0F0h
	mov bx, 0
	mov cs:[fdc_retry_counter], 0			; retry_cnt = (unit & 0xF0) ? 10 : 0;
	je io_read__read_error_lookup
	mov bx, 2
	mov cs:[fdc_retry_counter], 0Ah

io_read__read_error_lookup:
	call word ptr cs:[bx + fdc_op_jump_table]	; fdc_op_jump_table[bx/2]();
	cmp cs:[fdc_read_error_code], 0			; if (read_err) {
	je io_read__read_error_exit

io_read__read_retry_step:
	cmp cs:[fdc_retry_counter], 0Ah			;   while (retry_cnt < 10) {
	jae io_read__read_status_ok
	mov al, [bp].DISK_IO_FRAME.drive
	mov bx, offset fdc_stats_read_retries
	call fdc_inc_stats_counter			;     stats_read_retries[drive]++;
	inc cs:[fdc_retry_counter]			;     retry_cnt++;
	jmp short io_read__read_retry_step		;   }

io_read__read_status_ok:
	mov al, [bp].DISK_IO_FRAME.drive
	mov bx, offset fdc_stats_read_errors
	call fdc_inc_stats_counter			;   stats_read_errors[drive]++; }

io_read__read_error_exit:
	mov al, cs:[fdc_read_error_code]
	mov bl, al
	ret						; return read_err;

; DRI XIOS fn (IO_WRITE): skriv sektorer til floppy, M-disk eller Winchester via DMA.
io_write:
	mov bp, sp
	mov al, 1
	cmp [bp].DISK_IO_FRAME.mult_cnt, 0		; if (bp->mult_cnt == 0) return 1;
	jne io_write__write_start
	ret

io_write__write_start:
	mov al, [bp].DISK_IO_FRAME.drive
	mov bx, offset fdc_stats_write_ops
	call fdc_inc_stats_counter			; fdc_stats_write_ops[bp->drive]++
	mov al, [bp].DISK_IO_FRAME.drive
	mov cl, al
	mov bx, offset fdc_drive_unit_map
	xlat byte ptr [bx]				; al = fdc_drive_unit_map[bp->drive]
	cmp al, 0					; if (unit == 0) return 1;
	jne io_write__write_dma_loop
	mov al, 1
	mov bl, al
	ret

io_write__write_dma_loop:
	cmp al, 0C0h					; if (unit == M-disk) return fdc_dma_buf_next();
	je io_write__write_done
	cmp al, 0D0h					; if (unit == W-disk) return fdc_dma_alt_buf_done();
	je io_write__write_next_sector
IF HAS_V31_EXT
	cmp al, 0B0h					; if (unit == L-disk)
	je io_write__ldisk
ENDIF
	jmp near ptr io_write__write_transfer_done

io_write__write_done:
	jmp near ptr fdc_dma_buf_next

io_write__write_next_sector:
	jmp near ptr fdc_dma_alt_buf_done

IF HAS_V31_EXT
io_write__ldisk:
	jmp near ptr ldisk_write
ENDIF

io_write__write_transfer_done:
	mov cs:[fdc_rw_flags], 8
	and cs:[fdc_rw_flags], al			; rw_flags = unit & 8;
	and al, (NOT FDC_CTRL_PRECOMP_EN) AND 0FFh	; sluk forhåndskomp.
	push ax
	mov bx, offset dph_drive_a
	mov al, 14h
	mul cl
	add ax, bx
	mov cs:[fdc_cur_dpb_ptr], ax			; cur_dph = &dph_drive_a[drive];
	mov si, ax
	mov bx, [si].DPH.dpb				; dpb = cur_dph->dpb;
	mov ax, [bx]
	mov cs:[fdc_cur_spt], ax			; cur_spt = dpb->spt;
	mov al, [bx].DPB.psh
	mov cs:[fdc_cur_sector_shift], al		; cur_sector_shift = dpb->psh;
	mov ax, [bp].DISK_IO_FRAME.dma_seg
	mov bx, [bp].DISK_IO_FRAME.dma_off
	call fdc_calc_phys_address_pair			; calc_phys_addr(dma_seg, dma_off);
	mov cs:[fdc_dma_command_word], 76A6h		; dma_cmd = DMA_WRITE_CMD;
	pop ax
	and al, 0F0h
	mov bx, 0
	mov cs:[fdc_retry_counter], 0			; retry_cnt = (unit & 0xF0) ? 10 : 0;
	je io_write__write_error_lookup
	mov bx, 2
	mov cs:[fdc_retry_counter], 0Ah

io_write__write_error_lookup:
	call word ptr cs:[bx + fdc_op_jump_table]	; fdc_op_jump_table[bx/2]();
	cmp cs:[fdc_write_error_code], 0		; if (write_err) {
	je io_write__write_error_exit

io_write__write_retry_step:
	cmp cs:[fdc_retry_counter], 0Ah			;   while (retry_cnt < 10) {
	jae io_write__write_status_ok
	mov al, [bp].DISK_IO_FRAME.drive
	mov bx, offset fdc_stats_write_retries
	call fdc_inc_stats_counter			;     stats_write_retries[drive]++;
	inc cs:[fdc_retry_counter]			;     retry_cnt++;
	jmp short io_write__write_retry_step		;   }

io_write__write_status_ok:
	mov al, [bp].DISK_IO_FRAME.drive
	mov bx, offset fdc_stats_write_errors
	call fdc_inc_stats_counter			;   stats_write_errors[drive]++; }

io_write__write_error_exit:
	mov al, cs:[fdc_write_error_code]
	mov bl, al
	ret						; return write_err;

fdc_op_jump_table       dw fdc_exec_op_init
; DRI XIOS fn (IO_FLUSHBUF): no-op (returnerer AL=0, succes).
io_flushbuf:
	xor al, al
	ret						; return 0;

; Start næste disk-I/O-operation: vælg drev og forbered sektortransfer.
fdc_exec_op_init:
	inc [bp].DISK_IO_FRAME.sector			; bp->sector++; /* 1-baseret WD2797 */
	mov cs:[fdc_op_in_progress], 1			; op_in_progress = 1;
	mov ah, [bp].DISK_IO_FRAME.drive
	call fdc_select_drive_unit			; fdc_select_drive_unit(bp->drive);
	mov cs:[fdc_multi_track_flag], 0		; multi_track = 0;

fdc_exec_prep_command:
	mov ax, cs:[fdc_cur_spt]
	sub ax, [bp].DISK_IO_FRAME.sector
	inc ax						; avail = cur_spt - bp->sector + 1;
	mov dl, [bp].DISK_IO_FRAME.mult_cnt
	xor dh, dh
	cmp ax, dx					; if (avail < bp->mult_cnt) {
	jae fdc_exec_prep_command__prep_retry
	mov cs:[fdc_sectors_to_transfer], ax		;   sectors_to_xfer = avail;
	sub dx, ax					;   rem = mult_cnt - avail;
	push dx
	call fdc_exec_command_check			;   if (fdc_exec_command_check() < 0)
	pop dx
	jb fdc_exec_prep_command__prep_exit		;     break;
	mov [bp].DISK_IO_FRAME.mult_cnt, dl		;   bp->mult_cnt = rem;
	mov [bp].DISK_IO_FRAME.sector, 1		;   bp->sector = 1;
	inc [bp].DISK_IO_FRAME.track			;   bp->track++;
	inc cs:[fdc_multi_track_flag]			;   multi_track++;
	jmp near ptr fdc_exec_prep_command		; }

fdc_exec_prep_command__prep_retry:
	mov cs:[fdc_sectors_to_transfer], dx		; else { sectors_to_xfer = mult_cnt;
	call fdc_exec_command_check			;   fdc_exec_command_check(); }

fdc_exec_prep_command__prep_exit:
	mov ah, [bp].DISK_IO_FRAME.drive
	call fdc_load_drive_timing_byte			; fdc_load_drive_timing_byte(drive);
	mov cs:[fdc_op_in_progress], 0			; op_in_progress = 0;
	ret						; return;

fdc_exec_command_check:
	call xios_fdc_test_busy				; if (fdc_test_busy())
	jae fdc_exec_command_check__check_drive_config
	call fdc_set_error_flags			;   return fdc_set_error_flags();
	ret

fdc_exec_command_check__check_drive_config:
	mov ax, 1
	mov cl, [bp].DISK_IO_FRAME.drive
	shl ax, cl
	and ax, cs:[fdc_active_drive_mask]		; if ((active_mask & (1 << drive))
	jne fdc_exec_command_check__drive_ready_check
	mov bl, [bp].DISK_IO_FRAME.drive
	xor bh, bh
	cmp cs:[bx + fdc_drive_cur_cyl_table], 0FFh	;     || cur_cyl[drive] == 0xFF)
	jne fdc_exec_command_check__send_fdc_cmd_byte

fdc_exec_command_check__drive_ready_check:
	not ax
	and cs:[fdc_active_drive_mask], ax		;   active_mask &= ~(1 << drive);
	call xios_fdc_restore_track0			;   restore_track0();
	jae fdc_exec_command_check__send_fdc_cmd_byte
	call fdc_set_error_flags
	ret

fdc_exec_command_check__send_fdc_cmd_byte:
	cmp cs:[fdc_multi_track_flag], 0		; if (!fdc_multi_track_flag) {
	jne fdc_exec_command_check__check_result_bytes
	mov ax, cs:[fdc_sectors_to_transfer]
	mov cs:[fdc_sectors_remaining], ax
	mov dx, PORT_FDC_DATA
	mov si, offset fdc_dma_descriptor_block
	call fdc_setup_dma_transfer_size		;   setup_dma_xfer_size();
	call fdc_seek_track				;   seek_track();
	jae fdc_exec_command_check__calc_result_length
	call fdc_set_error_flags
	ret						; }

fdc_exec_command_check__check_result_bytes:
	mov ax, cs:[fdc_sectors_remaining]		; else { /* advance DMA + step */
	mov cl, cs:[fdc_cur_sector_shift]
	add cl, 7
	shl ax, cl					;   bytes = sectors_rem << (psh + 7)
	add cs:[fdc_dma_phys_addr_low], ax
	adc cs:[fdc_dma_phys_addr_high], 0		;   dma_phys_addr += bytes;
	mov ax, cs:[fdc_sectors_to_transfer]
	mov cs:[fdc_sectors_remaining], ax
	mov dx, PORT_FDC_DATA
	mov si, offset fdc_dma_descriptor_block
	call fdc_setup_dma_transfer_size
	and cs:[fdc_rw_flags], 8
	jne fdc_exec_command_check__read_result_status
	test [bp].DISK_IO_FRAME.track, 1		;   if (even_track || rw_flags&8)
	jne fdc_exec_command_check__calc_result_length

fdc_exec_command_check__read_result_status:
	call xios_fdc_step_in				;     fdc_step_in(); }
	jae fdc_exec_command_check__calc_result_length
	call fdc_set_error_flags
	ret

fdc_exec_command_check__calc_result_length:
	mov cs:[fdc_cmd_byte_count], 1			; single-sector DMA
	mov cs:[fdc_sector_size_code], 0
	mov bx, 0FEFFh
	mov si, offset fdc_dma_descriptor_block
	and [si].DMA_DESC.ctrl, bx
	cmp [bp].DISK_IO_FRAME.mult_cnt, 1		; if (bp->mult_cnt != 1) { /* multi */
	je fdc_exec_command_check__result_transfer_loop
	mov cs:[fdc_sector_size_code], 10h
	inc cs:[fdc_cmd_byte_count]
	not bx
	mov si, offset fdc_dma_descriptor_block
	or [si].DMA_DESC.ctrl, bx
	mov ax, cs:[fdc_cur_spt]
	sub ax, [bp].DISK_IO_FRAME.sector
	inc ax
	cmp ax, cs:[fdc_sectors_to_transfer]
	je fdc_exec_command_check__result_transfer_loop
	inc cs:[fdc_cmd_byte_count]			; }

fdc_exec_command_check__result_transfer_loop:
	mov cs:[fdc_density_flag], 0			; FM/MFM ud fra track & rw_flags
	test [bp].DISK_IO_FRAME.track, 1
	je fdc_exec_command_check__result_check_status
	and cs:[fdc_rw_flags], 8
	jne fdc_exec_command_check__result_check_status
	mov cs:[fdc_density_flag], 2

fdc_exec_command_check__result_check_status:
	mov cx, 0Ah					; for (retry = 10; retry > 0; retry--) {

fdc_exec_command_check__result_success:
	push cx
	cmp cx, 5					;   if (retry == 5) {
	jne fdc_exec_command_check__cmd_exec_retry
	call fdc_set_motor_enable			;     set_motor_enable();
	call fdc_seek_track				;     seek_track(); }
	jae fdc_exec_command_check__cmd_exec_retry
	pop cx
	call fdc_set_error_flags
	ret

fdc_exec_command_check__cmd_exec_retry:
	cli
	call fdc_seek_track_zero			;   fdc_seek_track_zero(); /* dør/ready */
	sti
	xor al, al
	call fdc_wait_dma_channel_ready			;   wait_dma_chan_ready(0);
	xor al, al
	call xios_dma_chan_ctrl				;   dma_chan_ctrl(0);
	mov ah, 4
	xor al, al
	call xios_dma_mask_reg				;   dma_mask_reg(0, 4);
	mov si, offset fdc_dma_descriptor_block
	xor al, al
	call fdc_send_dma_param_block			;   send_dma_param_block(0, &dma_desc);
	cmp cs:[fdc_dma_command_word], 0AE66h		;   if (dma_cmd == DMA_READ_CMD) {
	jne fdc_exec_command_check__cmd_retry_delay
	call xios_fdc_cmd_read_sector			;     fdc_cmd_read_sector();
	mov al, 0
	call fdc_release_dma_channel			;     release_dma_chan(0);
	call fdc_check_status_register			;     if (check_read_status() < 0)
	mov bx, offset fdc_stats_read_retries
	jb fdc_exec_command_check__recalibrate_drive	;       goto retry;
	jmp near ptr fdc_exec_command_check__error_flag_set	;     return 0; }

fdc_exec_command_check__cmd_retry_delay:
	call xios_fdc_read_track_reg			;   else { fdc_cmd_write_sector();
	mov al, 0
	call fdc_release_dma_channel			;     release_dma_chan(0);
	call fdc_check_completion_status		;     if (check_write_status() < 0)
	mov bx, offset fdc_stats_write_retries
	jb fdc_exec_command_check__recalibrate_drive	;       goto retry;
	jmp near ptr fdc_exec_command_check__error_flag_set	;     return 0; }

fdc_exec_command_check__recalibrate_drive:
	mov al, [bp].DISK_IO_FRAME.drive
	call fdc_inc_stats_counter			;   stats_retries[drive]++;
	inc cs:[fdc_retry_counter]			;   retry_cnt++;
	pop cx
	dec cx
	je fdc_exec_command_check__exec_error_exit
	jmp near ptr fdc_exec_command_check__result_success	; }

fdc_exec_command_check__error_flag_set:
	pop cx
	clc
	ret						; return 0;

fdc_exec_command_check__exec_error_exit:
	stc
	ret						; return -1;

; Sæt både læse- og skrivefejlkode til 1 og returner CF=1.
fdc_set_error_flags:
	mov cs:[fdc_read_error_code], 1			; read_err = 1;
	mov cs:[fdc_write_error_code], 1		; write_err = 1;
	stc
	ret						; return -1;

; Tæl 16-bit diskstatistik-tæller i tabel BX op for drev AL.
fdc_inc_stats_counter:
	mov cl, al
	mov ax, 1
	shl ax, cl
	test word ptr cs:[fdc_drive_ready_mask], ax	; if (!(drive_ready_mask & (1<<drive)))
	je fdc_inc_stats_counter__ret			;   return;
	shl cl, 1
	xor ch, ch
	mov si, cx
	inc word ptr [bx + si]				; table[drive]++;
fdc_inc_stats_counter__ret:
	ret

; Opdatér WD2797-fejlstatistik-tællere ud fra satte bits i fdc_status_reg_0.
fdc_clear_stats_counters:
	mov cl, [bp].DISK_IO_FRAME.drive
	mov al, cl
	mov ax, 1
	shl ax, cl
	test word ptr cs:[fdc_drive_ready_mask], ax	; if (!(drive_ready_mask & (1<<drive)))
	je fdc_clear_stats_counters__stats_done		;   return;
	shl cl, 1
	xor ch, ch
	mov si, cx
	mov cx, 8
	mov al, 1					; for (bit = 1; bit; bit <<= 1) {

fdc_clear_stats_counters__stats_clear_loop:
	test cs:[fdc_status_reg_0], al			;   if (status_reg_0 & bit)
	je fdc_clear_stats_counters__stats_next_entry
	inc word ptr [bx + si]				;     table[si/2]++;

fdc_clear_stats_counters__stats_next_entry:
	add si, 4
	shl al, 1
	loop fdc_clear_stats_counters__stats_clear_loop	; }

fdc_clear_stats_counters__stats_done:
	ret

; Reserver delt FDC, tænd motor/vælg fysisk drev AH og nulstil motor-timeout.
fdc_select_drive_unit:
	cli
	push ax
IF HAS_V31_EXT
	call dpc_reserve_fdc + 6			; dpc_reserve_fdc() v3.1
ELSE
	call dpc_reserve_fdc				; dpc_reserve_fdc();
ENDIF
	pop ax
	sti
	mov cl, ah
	mov ch, 2
	shl ch, cl
	and ch, cs:[fdc_active_drive_fcr]		; was_on = fcr & (2 << drive);
	mov al, 2
	and ah, 1					; motor_bit = (drive & 1) ? 4 : 2;
	je fdc_select_drive_unit__drive_unit_selected
	shl al, 1

fdc_select_drive_unit__drive_unit_selected:
	cli
	mov cs:[fdc_motor_timeout_counter], 0		; motor_timeout_cnt = 0;
	sti
	or al, ah
	mov ah, cs:[fdc_active_drive_fcr]
	and ah, (NOT FDC_CTRL_DRIVE_B) AND 0FFh		; vælg drev A
	or al, ah
	mov cs:[fdc_active_drive_fcr], al		; fcr = (fcr & ~DRIVE_B) | motor | unit;

; Skriv FCR-register AL til PORT_FDC_CTRL og vent motor-opstart hvis den var slukket.
fdc_fcr_setup:
	mov dx, PORT_FDC_CTRL
	out dx, al					; outb(PORT_FDC_CTRL, fcr);
	cmp ch, 0					; if (!was_on)
	jne fdc_fcr_setup__ret
IF HAS_V31_EXT
	mov dl, byte ptr cs:[fdc_v31_spinup_ticks]
	xor dh, dh
ELSE
	mov dx, 3Ch
ENDIF
	mov cl, RTM_SVC_SLEEP
	pusha
	call rtm_process_svc_call			;   rtm_sleep(60); /* 1s opstart */
	popa
fdc_fcr_setup__ret:
	ret

; -----------------------------------------------------------------------------
; Diskettedrev Motor Timeout Nedtælling (Kaldes hvert sekund af RTC-afbrydelsen)
; Tæller inaktivitetstimeren i cs:0x376D ned. Når timeren når 0, slukkes motoren
; for Drev A/B via PORT_FDC_CTRL (0x0288), jvf. NVRAM byte 20.
; -----------------------------------------------------------------------------
fdc_motor_timeout_tick:
	cmp cs:[fdc_motor_timeout_counter], 0		; if (motor_timeout_cnt == 0)
	je fdc_motor_timeout_tick__motor_timeout_exit	;   return;
	dec cs:[fdc_motor_timeout_counter]		; if (--motor_timeout_cnt != 0)
	jne fdc_motor_timeout_tick__motor_timeout_exit	;   return;
	push bx
	push ax
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.floppy_timeout
	cmp al, 5					; if (nvram.floppy_timeout >= 5) {
	pop ax
	pop bx
	jb fdc_motor_timeout_tick__motor_off_check
	mov ah, 0
	call fdc_deselect_drive_unit			;   fdc_deselect_drive_unit(0);
	mov ah, 1
	call fdc_deselect_drive_unit			;   fdc_deselect_drive_unit(1); }

fdc_motor_timeout_tick__motor_off_check:
	mov cs:[xt_door], 0FFh				; xt_door = 0xFF;
	mov di, offset dph_drive_a
	mov byte ptr [di + 5], 0FFh			; dph_a.lsn = 0xFF;
	mov di, offset dph_drive_b
	mov byte ptr [di + 5], 0FFh			; dph_b.lsn = 0xFF;
	mov cs:[xios_fdc_reserve_flag], 0FFh		; fdc_reserve_flag = 0xFF;

fdc_motor_timeout_tick__motor_timeout_exit:
	ret

; Sluk motor for drev AH (0=A, 1=B) i fdc_active_drive_fcr og PORT_FDC_CTRL.
fdc_deselect_drive_unit:
	mov al, (NOT FDC_CTRL_MOTOR_A) AND 0FFh		; sluk motor A
	and ah, 1					; mask = (drive & 1) ? ~MOTOR_B : ~MOTOR_A;
	je fdc_deselect_drive_unit__deselect_port_write
	mov al, (NOT FDC_CTRL_MOTOR_B) AND 0FFh		; sluk motor B

fdc_deselect_drive_unit__deselect_port_write:
	and al, cs:[fdc_active_drive_fcr]
	mov cs:[fdc_active_drive_fcr], al		; active_drive_fcr &= mask;
	mov dx, PORT_FDC_CTRL
	out dx, al					; outb(PORT_FDC_CTRL, active_drive_fcr);
	ret

; Genindlæs floppy motor-timeout fra NVRAM (NVM_FLOPPY_TIMEOUT).
fdc_load_drive_timing_byte:
	cli
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.floppy_timeout
	mov cs:[fdc_motor_timeout_counter], al		; motor_timeout_cnt = nvram.floppy_timeout;
	sti
	ret

; Periodisk dør-/ready-tjek for drev A og B (hvis ingen FDC-operation er aktiv).
fdc_recalibrate_all_drives:
	cmp cs:[fdc_op_in_progress], 1			; if (op_in_progress == 1) return;
	je fdc_fcr_write_direct

fdc_seek_track_zero:
	test cs:[fdc_drive_unit_map], 0Fh		; if (drive_unit_map & 0x0F)
	je fdc_seek_track_zero__seek_drive_b
	mov di, offset dph_drive_a
	mov al, cs:[fdc_active_drive_fcr]
	and al, (NOT FDC_CTRL_DRIVE_B) AND 0FFh		; vælg drev A
	mov ah, 2
	call xios_fdc_select_drive			;   xios_fdc_select_drive(&dph_a, fcr&~B, 2);

fdc_seek_track_zero__seek_drive_b:
	test cs:[fdc_drive_b_unit_map], 0Fh		; if (drive_b_unit_map & 0x0F)
	je fdc_seek_track_zero__seek_zero_done
	mov di, offset dph_drive_b
	mov al, cs:[fdc_active_drive_fcr]
	or al, 1
	mov ah, 4
	call xios_fdc_select_drive			;   xios_fdc_select_drive(&dph_b, fcr|1, 4);

fdc_seek_track_zero__seek_zero_done:
	mov al, cs:[fdc_active_drive_fcr]

fdc_fcr_write:
	mov dx, PORT_FDC_CTRL
	out dx, al					; outb(PORT_FDC_CTRL, active_drive_fcr);

fdc_fcr_write_direct:
	ret

; Tjek drev-ready for et valgt drev (AH=motor-bitmask) og sæt xt_door ved skift.
xios_fdc_select_drive:
	test al, ah					; if (!(fcr & motor_mask)) return;
	je xios_fdc_select_drive__ret
	mov dx, PORT_FDC_CTRL
	out dx, al					; outb(PORT_FDC_CTRL, fcr);
	mov dx, PORT_FDC_CMD
	in al, dx
	test al, FDC_ST_NOT_READY			; bit 7 = drev ikke klar
	je xios_fdc_select_drive__ret			; if (inb(PORT_FDC_CMD) & NOT_READY) {
	mov cs:[xt_door], 0FFh				;   xt_door = 0xFF;
	mov byte ptr [di + 5], 0FFh			;   dph->lsn = 0xFF;
	xor cs:[fdc_active_drive_fcr], ah		;   active_drive_fcr ^= motor_mask; }
xios_fdc_select_drive__ret:
	ret

; Genstart motor på aktivt drev og rekalibrer til spor 0 (Restore 0Ch).
fdc_set_motor_enable:
	mov ah, (NOT FDC_CTRL_MOTOR_A) AND 0FFh		; sluk motor A
	cmp [bp].DISK_IO_FRAME.drive, 0			; mask = (drive == 0) ? ~MOTOR_A : ~MOTOR_B;
	je fdc_set_motor_enable__motor_enable_port_write
	mov ah, (NOT FDC_CTRL_MOTOR_B) AND 0FFh		; sluk motor B

fdc_set_motor_enable__motor_enable_port_write:
	mov al, cs:[fdc_active_drive_fcr]
	mov dx, PORT_FDC_CTRL
	and al, ah
	out dx, al					; outb(PORT_FDC_CTRL, fcr & mask);
	not ah
	or al, ah
	out dx, al					; outb(PORT_FDC_CTRL, (fcr & mask) | ~mask);
IF HAS_V31_EXT
	mov dl, byte ptr cs:[fdc_v31_spinup_ticks]
	xor dh, dh
ELSE
	mov dx, 3Ch
ENDIF
	mov cl, RTM_SVC_SLEEP
	pusha
	call rtm_process_svc_call			; rtm_sleep(60); /* 1s motor-opstart */
	popa

xios_fdc_restore_track0:
	mov dx, PORT_FDC_CMD
	mov al, 0Ch
	out dx, al					; outb(PORT_FDC_CMD, 0x0C); /* Restore */
	call fdc_wait					; fdc_wait();
	xor bh, bh
	test cs:[fdc_status_reg_0], 4			; if (status_reg_0 & TRACK0)
	mov bl, [bp].DISK_IO_FRAME.drive
	mov cs:[bx + fdc_drive_cur_cyl_table], 0	;   cur_cyl[drive] = 0;
	jne xios_fdc_restore_track0__seek_retry
	mov cs:[bx + fdc_drive_cur_cyl_table], 0FFh	; else cur_cyl[drive] = 0xFF;

xios_fdc_restore_track0__seek_retry:
	clc
	test cs:[fdc_status_reg_0], FDC_ST_SEEK_ERR	; return (status_reg_0 & SEEK_ERR) ? -1 : 0;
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
	mov cx, 3					; for (retry = 3; retry > 0; retry--) {

fdc_seek_track__seek_to_cylinder:
	push cx
	mov bl, [bp].DISK_IO_FRAME.drive
	xor bh, bh
	mov al, cs:[bx + fdc_drive_cur_cyl_table]
	cmp al, 0FFh					;   if (cur_cyl[drive] != 0xFF)
	je fdc_seek_track__seek_direction_out
	mov dx, PORT_FDC_TRACK
	out dx, al					;     outb(PORT_FDC_TRACK, cur_cyl[drive]);

fdc_seek_track__seek_direction_out:
	mov ax, [bp].DISK_IO_FRAME.track
	and cs:[fdc_rw_flags], 8			;   cyl = (rw_flags & 8) ? track : track >> 1;
	jne fdc_seek_track__seek_step_loop
	shr ax, 1

fdc_seek_track__seek_step_loop:
	mov dx, PORT_FDC_DATA
	out dx, al					;   outb(PORT_FDC_DATA, cyl);
	push ax
	mov al, 1Ch
	mov dx, PORT_FDC_CMD
	out dx, al					;   outb(PORT_FDC_CMD, 0x1C); /* Seek+verify */
	call fdc_wait					;   fdc_wait();
	xor bh, bh
	pop ax
	mov bl, [bp].DISK_IO_FRAME.drive
	mov cs:[bx + fdc_drive_cur_cyl_table], al	;   cur_cyl[drive] = cyl;
	test cs:[fdc_status_reg_0], FDC_ST_ERR_MASK	;   if (!(status_reg_0 & ERR_MASK))
	clc
	pop cx
	je fdc_seek_track__ret				;     return 0;
	mov cs:[bx + fdc_drive_cur_cyl_table], 0FFh	;   cur_cyl[drive] = 0xFF;
	push cx
	call fdc_set_motor_enable			;   fdc_set_motor_enable();
	pop cx
	loop fdc_seek_track__seek_to_cylinder		; }
	stc						; return -1;
fdc_seek_track__ret:
	ret

; Send WD2797 Step-In (5Ch) og rekalibrer ved søgefejl.
xios_fdc_step_in:
	mov al, 5Ch
	mov dx, PORT_FDC_CMD
	out dx, al					; outb(PORT_FDC_CMD, 0x5C); /* Step-In */
	call fdc_wait					; fdc_wait();
	xor bh, bh
	mov bl, [bp].DISK_IO_FRAME.drive
	inc cs:[bx + fdc_drive_cur_cyl_table]		; cur_cyl[drive]++;
	test cs:[fdc_status_reg_0], FDC_ST_ERR_MASK	; if (!(status_reg_0 & ERR_MASK))
	clc
	je xios_fdc_step_in__ret			;   return 0;
	mov cs:[bx + fdc_drive_cur_cyl_table], 0FFh	; cur_cyl[drive] = 0xFF;
	call xios_fdc_restore_track0			; restore_track0();
	call fdc_seek_track				; return fdc_seek_track();
xios_fdc_step_in__ret:
	ret

; Send WD2797 Read Sector (88h) eller vilkårlig kommando AL og afvent ISR.
xios_fdc_cmd_read_sector:
	mov ax, [bp].DISK_IO_FRAME.sector
	mov dx, PORT_FDC_SECTOR
	out dx, al					; outb(PORT_FDC_SECTOR, bp->sector);
	mov al, 88h
	or al, cs:[fdc_density_flag]
	or al, cs:[fdc_sector_size_code]		; cmd = 0x88 | density | size_code;

fdc_send_cmd:
	mov dx, PORT_FDC_CMD
	out dx, al					; outb(PORT_FDC_CMD, cmd);
	call fdc_wait					; fdc_wait();
	ret

; Send WD2797 Write Sector (A8h) med precomp afhængigt af spor >= 42 (2Ah).
xios_fdc_read_track_reg:
	mov ah, cs:[fdc_active_drive_fcr]
	and ah, 0EFh					; fcr &= ~FDC_CTRL_PRECOMP_EN;
	mov dx, PORT_FDC_TRACK
	in al, dx
	cmp al, 2Ah					; if (inb(PORT_FDC_TRACK) >= 42)
	jb xios_fdc_read_track_reg__read_track_wait
	or ah, 10h					;   fcr |= FDC_CTRL_PRECOMP_EN;

xios_fdc_read_track_reg__read_track_wait:
	mov al, ah
	mov cs:[fdc_active_drive_fcr], al
	mov dx, PORT_FDC_CTRL
	out dx, al					; outb(PORT_FDC_CTRL, fcr);
	mov ax, [bp].DISK_IO_FRAME.sector
	mov dx, PORT_FDC_SECTOR
	out dx, al					; outb(PORT_FDC_SECTOR, bp->sector);
	mov al, 0A8h
	or al, cs:[fdc_density_flag]
	or al, cs:[fdc_sector_size_code]		; cmd = 0xA8 | density | size_code;
	mov dx, PORT_FDC_CMD
	out dx, al					; outb(PORT_FDC_CMD, cmd);
	call fdc_wait					; fdc_wait();
	ret
	mov al, 0D8h
	mov dx, PORT_FDC_CMD
	out dx, al					; outb(PORT_FDC_CMD, 0xD8); /* dead code */
	ret

; Sæt venteflag og sov på RTM-timer til FDC ISR vækker flag 8.
fdc_wait:
	mov cs:[fdc_wait_flag], 1			; wait_flag = 1;
	mov dx, 8
	call rtm_timer_wait				; rtm_timer_wait(8);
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
	call xios_switch_to_priv_stack			; switch_to_priv_stack();
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	mov dx, PORT_FDC_CMD
	in al, dx
	mov cs:[fdc_status_reg_0], al			; status_reg_0 = inb(PORT_FDC_CMD);
	mov al, FDC_CMD_FORCE_INT
	out dx, al					; outb(PORT_FDC_CMD, FORCE_INT);
	mov cx, 9

fdc_transfer_isr__transfer_complete:
	loop fdc_transfer_isr__transfer_complete	; /* kort FDC-delay */
	in al, dx
	mov dx, PORT_PCB_DMA0_CNT
	in ax, dx
	mov cs:[fdc_status_reg_1_2], ax			; status_reg_1_2 = inw(PORT_PCB_DMA0_CNT);
	call eoi_helper					; eoi_helper();
	cmp cs:[fdc_wait_flag], 1			; if (wait_flag == 1) {
	jne fdc_transfer_isr__transfer_error
	mov cs:[fdc_wait_flag], 0			;   wait_flag = 0;
	mov dx, 8
	call rtm_set_flag				;   rtm_set_flag(8); }

fdc_transfer_isr__transfer_error:
	jmp near ptr xios_isr_exit_dispatch		; goto xios_isr_exit_dispatch;

; Test om WD2797 er optaget eller ikke klar (CF=1 hvis busy/not-ready).
xios_fdc_test_busy:
	mov dx, PORT_FDC_CMD
	in al, dx
	and al, 81h					; return (inb(PORT_FDC_CMD) & 0x81) ? -1 : 0;
	clc
	je xios_fdc_test_busy__ret
	stc
xios_fdc_test_busy__ret:
	ret

; Kontrollér FDC læse-status og DMA-resttæller; tæl fejl op ved fejl (CF=1).
fdc_check_status_register:
	mov cs:[fdc_read_error_code], 0			; read_err = 0;
	mov al, cs:[fdc_status_reg_0]
	test al, 0BFh					; if (!(status_reg_0 & 0xBF)
	jne fdc_check_status_register__status_error_lookup
	cmp cs:[fdc_status_reg_1_2], 0			;     && status_reg_1_2 == 0)
	jne fdc_check_status_register__status_error_lookup
	clc
	ret						;   return 0;

fdc_check_status_register__status_error_lookup:
	mov bx, offset fdc_stats_seek_errors
	call fdc_clear_stats_counters			; fdc_clear_stats_counters(seek_errors);
	inc cs:[fdc_read_error_code]			; read_err++;
	stc
	ret						; return -1;

; Kontrollér FDC skrive-status (skrivebeskyttet -> kode 2, anden fejl -> kode 1).
fdc_check_completion_status:
	mov cs:[fdc_write_error_code], 0		; write_err = 0;
	mov al, cs:[fdc_status_reg_0]
	test al, 0FFh					; if (status_reg_0 == 0
	jne fdc_check_completion_status__completion_error_lookup
	cmp cs:[fdc_status_reg_1_2], 0			;     && status_reg_1_2 == 0)
	jne fdc_check_completion_status__completion_error_lookup
	clc
	ret						;   return 0;

fdc_check_completion_status__completion_error_lookup:
	mov bx, offset fdc_stats_recal_errors
	call fdc_clear_stats_counters			; fdc_clear_stats_counters(recal_errors);
	mov cs:[fdc_write_error_code], 1		; write_err = 1;
	mov al, cs:[fdc_status_reg_0]
	test al, FDC_ST_WRITE_FAULT			; bit 6 = skrivefejl / skrivebeskyttet
	je fdc_check_completion_status__completion_status_exit
	mov cs:[fdc_write_error_code], 2		; if (status_reg_0 & WRITE_FAULT) write_err = 2;

fdc_check_completion_status__completion_status_exit:
	stc
	ret						; return -1;

; INT 28h fn 5: Rekalibrer drev til spor 0.
int28_fn_05_recalibrate:
	mov cs:[fdc_op_in_progress], 1			; op_in_progress = 1;
	mov bp, sp
	mov ah, [bp].INT28_FRAME.drive
	call fdc_select_drive_unit			; fdc_select_drive_unit(bp->drive);
	mov al, 0Ch
	and al, (NOT FDC_CTRL_MOTOR_B) AND 0FFh		; sluk motor B

fdc_read_path:
	mov dx, PORT_FDC_CMD
	out dx, al					; outb(PORT_FDC_CMD, 0x08); /* Restore */
	call fdc_wait					; fdc_wait();
	jmp near ptr fdc_track_rw_common_exit		; return fdc_track_rw_common_exit();

; INT 28h fn 6-7 (reserveret): tom stub.
int28_fn_06_reserved:
	ret

int28_fn_07_reserved:
	ret

; INT 28h fn 8: Step ét spor ind (5Ch).
int28_fn_08_step_in:
	mov cs:[fdc_op_in_progress], 1			; op_in_progress = 1;
	mov bp, sp
	mov ah, [bp].INT28_FRAME.drive
	call fdc_select_drive_unit			; fdc_select_drive_unit(bp->drive);
	mov al, 5Ch
	and al, (NOT FDC_CTRL_MOTOR_B) AND 0FFh		; sluk motor B
	mov dx, PORT_FDC_CMD
	out dx, al					; outb(PORT_FDC_CMD, 0x58); /* Step-In */
	call fdc_wait					; fdc_wait();
	jmp near ptr fdc_track_rw_common_exit		; return fdc_track_rw_common_exit();

; INT 28h fn 9 (reserveret): tom stub.
int28_fn_09_step_out:
	ret

; INT 28h fn 10: Skriv råt spor via DMA (formatér/Write Track 0F4h).
int28_fn_10_write_track:
	mov cs:[fdc_op_in_progress], 1			; op_in_progress = 1;
	mov bp, sp
	mov ax, [bp].INT28_FRAME.buf_seg
	mov bx, [bp].INT28_FRAME.buf_off
	call fdc_calc_phys_address_pair			; calc_phys_addr(buf_seg, buf_off);
	mov cs:[fdc_dma_command_word], 76A6h		; dma_cmd = DMA_WRITE_CMD;
	xor al, al
	call fdc_wait_dma_channel_ready			; wait_dma_chan_ready(0);
	xor al, al
	call xios_dma_chan_ctrl				; dma_chan_ctrl(0);
	mov ah, 4
	xor al, al
	call xios_dma_mask_reg				; dma_mask_reg(0, 4);
	mov ah, [bp].INT28_FRAME.drive
	call fdc_select_drive_unit			; fdc_select_drive_unit(bp->drive);
	mov cs:[fdc_write_error_code], 1		; write_err = 1;
	call xios_fdc_test_busy				; if (!fdc_test_busy()) {
	jae int28_fn_10_write_track__write_track_prep
	jmp near ptr int28_fn_10_write_track__write_track_done

int28_fn_10_write_track__write_track_prep:
	mov ax, [bp].INT28_FRAME.byte_count
	mov dx, PORT_FDC_DATA
	mov si, offset fdc_dma_descriptor_block
	call fdc_setup_dma_descriptor			;   setup_dma_desc(byte_count, FDC_DATA);
	mov cs:[fdc_sector_size_code], 0
	mov cs:[fdc_cmd_byte_count], 0
	mov cs:[fdc_density_flag], 0			;   density_flag = bp->density ? 2 : 0;
	cmp [bp].INT28_FRAME.density, 0
	je int28_fn_10_write_track__write_track_status
	mov cs:[fdc_density_flag], 2

int28_fn_10_write_track__write_track_status:
	mov si, offset fdc_dma_descriptor_block
	xor al, al
	call fdc_send_dma_param_block			;   send_dma_param_block(0, &dma_desc);
	mov al, 0F4h
	call xios_fdc_send_cmd_wait			;   fdc_send_cmd_wait(0xF4); /* Write Trk */

int28_fn_10_write_track__write_track_done:
	xor al, al					; }
	call fdc_release_dma_channel			; release_dma_chan(0);
	jmp near ptr fdc_track_rw_common_exit		; return fdc_track_rw_common_exit();

; Send FDC-kommando AL med densitet-bit fra INT28_FRAME og afvent ISR.
xios_fdc_send_cmd_wait:
	mov dl, [bp].INT28_FRAME.density
	shl dl, 1
	or al, dl					; cmd |= (bp->density << 1);
	mov dx, PORT_FDC_CMD
	out dx, al					; outb(PORT_FDC_CMD, cmd);
	call fdc_wait					; fdc_wait();
	ret

; INT 28h fn 11: Læs råt spor via DMA (Read Track 0E4h).
int28_fn_11_read_track:
	mov cs:[fdc_op_in_progress], 1			; op_in_progress = 1;
	mov bp, sp
	mov ax, [bp].INT28_FRAME.buf_seg
	mov bx, [bp].INT28_FRAME.buf_off
	call fdc_calc_phys_address_pair			; calc_phys_addr(buf_seg, buf_off);
	mov cs:[fdc_dma_command_word], 0AE66h		; dma_cmd = DMA_READ_CMD;
	xor al, al
	call fdc_wait_dma_channel_ready			; wait_dma_chan_ready(0);
	xor al, al
	call xios_dma_chan_ctrl				; dma_chan_ctrl(0);
	mov ah, 4
	xor al, al
	call xios_dma_mask_reg				; dma_mask_reg(0, 4);
	mov ah, [bp].INT28_FRAME.drive
	call fdc_select_drive_unit			; fdc_select_drive_unit(bp->drive);
	mov cs:[fdc_write_error_code], 1		; write_err = 1;
	call xios_fdc_test_busy				; if (!fdc_test_busy()) {
	jae int28_fn_11_read_track__read_track_prep
	jmp near ptr int28_fn_11_read_track__read_track_done

int28_fn_11_read_track__read_track_prep:
	mov ax, [bp].INT28_FRAME.byte_count
	mov dx, PORT_FDC_DATA
	mov si, offset fdc_dma_descriptor_block
	call fdc_setup_dma_descriptor			;   setup_dma_desc(byte_count, FDC_DATA);
	mov cs:[fdc_sector_size_code], 0
	mov cs:[fdc_cmd_byte_count], 0
	mov cs:[fdc_density_flag], 0			;   density_flag = bp->density ? 2 : 0;
	cmp [bp].INT28_FRAME.density, 0
	je int28_fn_11_read_track__read_track_status
	mov cs:[fdc_density_flag], 2

int28_fn_11_read_track__read_track_status:
	mov si, offset fdc_dma_descriptor_block
	xor al, al
	call fdc_send_dma_param_block			;   send_dma_param_block(0, &dma_desc);
	mov al, 0E4h
	call xios_fdc_send_cmd_wait			;   fdc_send_cmd_wait(0xE4); /* Read Trk */

int28_fn_11_read_track__read_track_done:
	xor al, al					; }
	call fdc_release_dma_channel			; release_dma_chan(0);
	jmp near ptr fdc_track_rw_common_exit		; return fdc_track_rw_common_exit();
	ret

; Fælles afslutning for INT 28h spor-operationer: genindlæs motor-timer og frigiv flag.
fdc_track_rw_common_exit:
	mov ah, [bp].INT28_FRAME.drive
	call fdc_load_drive_timing_byte			; fdc_load_drive_timing_byte(drive);
	mov al, cs:[fdc_status_reg_0]			; return status_reg_0;
	mov cs:[fdc_op_in_progress], 0			; op_in_progress = 0;
	ret

; INT 28h fn 13: Returner ES:AX -> diskstatistik-tællere (fdc_stats_read_ops).
int28_fn_13_disk_stats:
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov ax, offset fdc_stats_read_ops
	ret						; return MK_FP(sysdat_seg, stats_read_ops);

; INT 28h fn 14 (reserveret): tom stub.
int28_fn_14_reserved:
	ret

IF HAS_V31_EXT
ldisk_bank_reg_ptr      dd 0E8000000h			; Bank-register (E800:0000)

ldisk_read:
	xor ch, ch
	mov cl, [bp].DISK_IO_FRAME.mult_cnt
ldisk_read_loop:
	push cx
	call ldisk_calc_addr
	push es
	les di, dword ptr cs:[ldisk_bank_reg_ptr]
	stosw
	les di, dword ptr [bp].DISK_IO_FRAME.dma_off
	xor si, si
	push ds
	mov ds, bx
	cld
	mov cx, 200h
ldisk_read_copy:
	mov ax, [si]
	lodsw
	stosw
	loop ldisk_read_copy
	pop ds
	pop es
	pop cx
	inc word ptr [bp].DISK_IO_FRAME.sector
	add word ptr [bp].DISK_IO_FRAME.dma_off, 400h
	loop ldisk_read_loop
	xor ax, ax
	ret

ldisk_write:
	xor ch, ch
	mov cl, [bp].DISK_IO_FRAME.mult_cnt
ldisk_write_loop:
	push cx
	call ldisk_calc_addr
	push es
	les di, dword ptr cs:[ldisk_bank_reg_ptr]
	stosw
	push ds
	lds si, dword ptr [bp].DISK_IO_FRAME.dma_off
	mov es, bx
	xor di, di
	mov cx, 200h
	rep movsw
	pop ds
	pop es
	pop cx
	add word ptr [bp].DISK_IO_FRAME.dma_off, 400h
	inc word ptr [bp].DISK_IO_FRAME.sector
	loop ldisk_write_loop
	xor ax, ax
	ret

ldisk_calc_addr:
	mov bx, [bp].DISK_IO_FRAME.track
	mov cl, 3
	shl bx, cl
	mov cx, [bp].DISK_IO_FRAME.sector
	add bx, [bp].DISK_IO_FRAME.sector
	push bx
	mov cl, 5
	shr bx, cl
	mov ax, bx
	pop bx
	db 81h, 0E3h, 1Fh, 00h				; and bx, 001Fh (4-byte form)
	mov cl, 6
	shl bx, cl
	add bx, 0E000h
	ret

ldisk_init:
	mov bx, offset xios_autoconfig_table
	mov al, [bx + 10h]
	test al, 7
	jnz ldisk_init_present
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + 0Bh], 0
	ret

ldisk_init_present:
	mov cl, al
	and cl, 7
	add cl, 30h
	mov byte ptr cs:[boot_msg_ldisk_kbytes + 04h], cl
	mov bx, offset xios_nvram_table
	mov cl, [bx + 4Ch]
	cmp cl, 1
	mov bx, offset fdc_drive_unit_map
	jne ldisk_init_enable
	mov byte ptr [bx + 0Bh], 0
	jmp short ldisk_init_done

ldisk_init_enable:
	mov byte ptr [bx + 0Bh], 0B0h
	mov ah, al
	and al, 7
	mov dl, al
	xor dh, dh
	mov cl, 9
	shl dx, cl
	dec dx
	mov bx, offset fdc_dpb_drive_l
	mov word ptr [bx + 5], dx
	cmp dx, 200h
	ja ldisk_init_large
	mov word ptr [bx + 7], 1FFh
	mov byte ptr [bx + 0Ah], 0
	jmp short ldisk_init_clear

ldisk_init_large:
	mov word ptr [bx + 7], 3FFh
	mov byte ptr [bx + 0Ah], 0FFh

ldisk_init_clear:
	test ah, 80h
	jnz ldisk_init_done
	push es
	les di, dword ptr cs:[ldisk_bank_reg_ptr]
	xor ax, ax
	stosw
	cld
	mov cx, 4000h
	xor di, di
	mov ax, 0E000h
	mov es, ax
	mov ax, 0E5E5h
	rep stosw
	pop es
ldisk_init_done:
	ret

ldisk_print_status:
	mov bx, offset xios_autoconfig_table
	mov al, [bx + 10h]
	test al, 7
	jz ldisk_print_done
	mov si, offset boot_msg_ldisk_kbytes
	call boot_print_str
	mov bx, offset xios_nvram_table
	mov al, [bx + 4Ch]
	and al, 3
	xor ah, ah
	shl ax, 1
	mov si, ax
	mov si, word ptr cs:[si + boot_msg_ldisk_table]
	call boot_print_str
ldisk_print_done:
	ret
ENDIF

fdc_dma_buf_seg         dw 0000h			; ..

; M-disk læsning: kopiér CX*64 ord fra RAM-disk segment til callers buffer.
fdc_dma_buf_loop:
IF HAS_V31_EXT
	call mdisk_lazy_clear
ENDIF
	call fdc_calc_dma_buffer_offset			; bx = mdisk_seg, cx = words;
	push es
	les di, dword ptr [bp].DISK_IO_FRAME.dma_off
	xor si, si
	push ds
	mov ds, bx
	rep movsw					; memcpy_w(dma_ptr, MK_FP(bx, 0), cx);
	pop ds
	pop es
	xor ax, ax
	ret						; return 0;

; M-disk skrivning: kopiér CX*64 ord fra callers buffer til RAM-disk segment.
fdc_dma_buf_next:
IF HAS_V31_EXT
	call mdisk_lazy_clear
ENDIF
	call fdc_calc_dma_buffer_offset			; bx = mdisk_seg, cx = words;
	push es
	mov es, bx
	xor di, di
	push ds
	lds si, dword ptr [bp].DISK_IO_FRAME.dma_off
	rep movsw					; memcpy_w(MK_FP(bx, 0), dma_ptr, cx);
	pop ds
	pop es
	xor ax, ax
	ret						; return 0;

; Beregn M-diskens fysiske segment BX og ord-antal CX ud fra spor/sektor.
fdc_calc_dma_buffer_offset:
	mov bx, [bp].DISK_IO_FRAME.track
	mov cl, 3
	shl bx, cl
	mov cx, [bp].DISK_IO_FRAME.sector
	add bx, cx
	mov cl, 3
	shl bx, cl
	add bx, cs:[fdc_dma_buf_seg]			; seg = ((trk<<3)+sec)<<3 + buf_seg;
	mov cx, 40h
	mov al, [bp].DISK_IO_FRAME.mult_cnt
	xor ah, ah
	mul cx
	mov cx, ax					; words = bp->mult_cnt * 64;
	cld
	ret

fdc_mdisk_dma_seg       db 00h				; .
	inc ax

; Winchester / alternativ RAM-buffer læsning (kopiér CX*64 ord).
fdc_dma_alt_buf_loop:
	call fdc_calc_dma_alt_buffer_offset		; bx = alt_seg, cx = words;
	push es
	les di, dword ptr [bp].DISK_IO_FRAME.dma_off
	xor si, si
	push ds
	mov ds, bx

fdc_dma_alt_buf_loop__alt_buf_next:
	mov ax, [si]
	lodsw
	stosw
	loop fdc_dma_alt_buf_loop__alt_buf_next		; for (i=cx; i>0; i--) *dst++ = *src++;
	pop ds
	pop es
	xor ax, ax
	ret						; return 0;

; Winchester skrivning: ikke understøttet i denne sti (returnerer fejl AX=1).
fdc_dma_alt_buf_done:
	mov ax, 1
	ret						; return 1;

; Beregn alternativ RAM-buffers fysiske segment BX og ord-antal CX ud fra spor/sektor.
fdc_calc_dma_alt_buffer_offset:
	mov bx, [bp].DISK_IO_FRAME.track
	mov cl, 3
	shl bx, cl
	mov cx, [bp].DISK_IO_FRAME.sector
	add bx, cx
	mov cl, 3
	shl bx, cl
	add bx, word ptr cs:[fdc_mdisk_dma_seg]		; seg = ((trk<<3)+sec)<<3 + alt_seg;
	mov cx, 40h
	mov al, [bp].DISK_IO_FRAME.mult_cnt
	xor ah, ah
	mul cx
	mov cx, ax					; words = bp->mult_cnt * 64;
	cld
	ret

IF HAS_V31_EXT
	INCLUDE disk_v31.asm
ENDIF

; Udfyld 12-byte 80186 DMA-descriptorblok (kilde, destination, antal, kontrolord).
fdc_setup_dma_transfer_size:
	mov cl, cs:[fdc_cur_sector_shift]
	add cl, 7
	shl ax, cl					; bytes = sectors << (psh + 7);

fdc_setup_dma_descriptor:
	mov [si].DMA_DESC.count, ax			; desc->count = bytes;
	mov ax, cs:[fdc_dma_command_word]
	mov [si].DMA_DESC.ctrl, ax			; desc->ctrl = dma_cmd;
	mov bl, cs:[fdc_dma_phys_addr_high]
	xor bh, bh
	cmp ax, 0AE66h					; if (dma_cmd == DMA_READ_CMD)
	mov ax, cs:[fdc_dma_phys_addr_low]
	je fdc_setup_dma_descriptor__descriptor_direct	;   goto descriptor_direct;
	mov word ptr [si], 0				; /* write: src=RAM, dst=FDC_DATA */
	mov [si].DMA_DESC.src_hi, dx			; desc->src_hi = port;
	mov [si].DMA_DESC.dst_lo, bx			; desc->dst_lo = phys_hi;
	mov [si].DMA_DESC.dst_hi, ax			; desc->dst_hi = phys_lo;
	ret

fdc_setup_dma_descriptor__descriptor_direct:
	mov [si], bx					; /* read: src=FDC_DATA, dst=RAM */
	mov [si].DMA_DESC.src_hi, ax			; desc->src_hi = phys_lo;
	mov [si].DMA_DESC.dst_lo, 0			; desc->dst_lo = 0;
	mov [si].DMA_DESC.dst_hi, dx			; desc->dst_hi = port;
	ret

; Omregn segment:offset AX:BX til 20-bit fysisk DMA-adresse i fdc_dma_phys_addr_*.
fdc_calc_phys_address_pair:
	mov cl, 4
	rol ax, cl
	mov ch, al
	and al, 0F0h
	add ax, bx
	adc ch, 0
	and ch, 0Fh					; phys20 = ((uint32_t)seg << 4) + off;
	mov cs:[fdc_dma_phys_addr_low], ax		; dma_phys_addr_low = phys20 & 0xFFFF;
	mov cs:[fdc_dma_phys_addr_high], ch		; dma_phys_addr_high = phys20 >> 16;
	ret

; Skriv 6-words DMA-parameterblok SI til 80186 DMA kanal 0 (AL=0) eller 1 (AL=1).
fdc_send_dma_param_block:
	cli
	mov di, offset fdc_dma_ch0_ctrl_block		; ports = (chan & 1) ? ch1 : ch0;
	test al, 1
	je fdc_send_dma_param_block__send_dma_ch1
	mov di, offset fdc_dma_ch1_ctrl_block

fdc_send_dma_param_block__send_dma_ch1:
	mov cx, 6					; for (i = 0; i < 6; i++) {

fdc_send_dma_param_block__dma_send_param_loop:
	mov dx, [di]
	mov ax, [si]
	out dx, ax					;   outw(ports[i], desc[i]);
	inc di
	inc di
	inc si
	inc si
	loop fdc_send_dma_param_block__dma_send_param_loop	; }
	sti
	ret

; Anmod om RTM MX-lås på DMA kanal 0 eller 1 før overførsel.
fdc_wait_dma_channel_ready:
	mov dx, offset xios_mx_dma0_msg			; msg = chan ? mx_dma1 : mx_dma0;
	or al, al
	je fdc_wait_dma_channel_ready__dma_channel_wait_call
	mov dx, offset xios_mx_dma1_msg

fdc_wait_dma_channel_ready__dma_channel_wait_call:
	pusha
	mov cl, RTM_SVC_MX_REQUEST
	call rtm_process_svc_call			; rtm_mx_request(msg);
	popa
	cli
	mov ah, 1
	mov cl, al
	shl ah, cl
	xor cs:[fdc_dma_channel_mask], ah		; dma_channel_mask ^= (1 << chan);
	sti
	ret

; Frigiv RTM MX-lås på DMA kanal 0 eller 1 efter overførsel.
fdc_release_dma_channel:
	cli
	mov ah, 1
	mov cl, al
	shl ah, cl
	or cs:[fdc_dma_channel_mask], ah		; dma_channel_mask |= (1 << chan);
	mov dx, offset xios_mx_dma0_msg			; msg = chan ? mx_dma1 : mx_dma0;
	or al, al
	je fdc_release_dma_channel__dma_release_ch1
	mov dx, offset xios_mx_dma1_msg

fdc_release_dma_channel__dma_release_ch1:
	pusha
	mov cl, RTM_SVC_MX_RELEASE
	call rtm_process_svc_call			; rtm_mx_release(msg);
	popa
	sti
	ret

; Styr DMA-kanalvalg og maskering via PPI Control / Port C.
xios_dma_chan_ctrl:
	or al, 0Ah
	out PORT_PPI_CTRL, al				; outb(PORT_PPI_CTRL, chan | 0x0A);
	ret

xios_dma_mask_reg:
	cli
	mov ch, 0F3h					; mask = (chan == 0) ? 0xF3 : 0xC7;
	cmp al, 0
	je xios_dma_mask_reg__mask_reg_wait
	mov ch, 0C7h
	mov cl, 3
	shl ah, cl					; if (chan != 0) val <<= 3;

xios_dma_mask_reg__mask_reg_wait:
	in al, PORT_PPI_PORTC
	and al, ch
	or al, ah
	out PORT_PPI_PORTC, al				; outb(PORT_PPI_PORTC, (inb & mask)|val);
	sti
	ret

; FDC/DMA afbrydelses-stubs: nulstiller FDC-kommando hvis aktiv og sender PCB EOI.
fdc_int10_handler:
	push dx
	mov cs:[fdc_isr_saved_ax], ax
	cmp cs:[fdc_op_in_progress], 1			; if (op_in_progress == 1)
	jne fdc_isr_chain_next

fdc_isr:
	mov dx, PORT_FDC_CMD
	mov al, 0D8h
	out dx, al					;   outb(PORT_FDC_CMD, 0xD8); /* Force Int */

fdc_isr_chain_next:
	pop dx
	mov ax, cs:[fdc_isr_saved_ax]
fdc_int11_handler:
	push dx
	mov cs:[fdc_isr_saved_ax], ax
	mov dx, PORT_PCB_EOI
	mov ax, PCB_EOI_NONSPEC
	out dx, ax					; outw(PORT_PCB_EOI, PCB_EOI_NONSPEC);
	mov ax, cs:[fdc_isr_saved_ax]
	pop dx
	iret						; return;
; Floppy parameter tables & scratch buffers (CS:373B..3941)
; Floppy disk DMA transfer configuration (Intel 80186 integreret DMA controller)
; Port-adresser i I/O space sendes som word-par (DX) i out dx, ax (fdc_send_dma_param_block).
; Værdierne parres med de 6 words i fdc_dma_descriptor_block (SI).
fdc_dma_command_word    dw 0000h			; 80186 DMA Control Word (0xAE66 = read/verify, 0x76A6 = write)

; I/O portadresser for 80186 DMA kanal 0 (PCB registerblok 0xFFC0..0xFFCA)
fdc_dma_ch0_ctrl_block:
	dw PORT_PCB_DMA0_DSTHI				; 0xFFC6: Destinationsadresse høj (bits 16..19)
	dw PORT_PCB_DMA0_DSTLO				; 0xFFC4: Destinationsadresse lav (bits 0..15)
	dw PORT_PCB_DMA0_SRCHI				; 0xFFC2: Kildeadresse høj (bits 16..19)
	dw PORT_PCB_DMA0_SRCLO				; 0xFFC0: Kildeadresse lav (bits 0..15)
	dw PORT_PCB_DMA0_CNT				; 0xFFC8: Transfer count (antal bytes/ord)
	dw PORT_PCB_DMA0_CON				; 0xFFCA: DMA kontrolregister / start

; I/O portadresser for 80186 DMA kanal 1 (PCB registerblok 0xFFD0..0xFFDA)
fdc_dma_ch1_ctrl_block:
	dw PORT_PCB_DMA1_DSTHI				; 0xFFD6: Destinationsadresse høj (bits 16..19)
	dw PORT_PCB_DMA1_DSTLO				; 0xFFD4: Destinationsadresse lav (bits 0..15)
	dw PORT_PCB_DMA1_SRCHI				; 0xFFD2: Kildeadresse høj (bits 16..19)
	dw PORT_PCB_DMA1_SRCLO				; 0xFFD0: Kildeadresse lav (bits 0..15)
	dw PORT_PCB_DMA1_CNT				; 0xFFD8: Transfer count (antal bytes/ord)
	dw PORT_PCB_DMA1_CON				; 0xFFDA: DMA kontrolregister / start

fdc_dma_channel_mask    db 03h				; Bitmaske over ledige DMA-kanaler (bit 0 = Ch 0, bit 1 = Ch 1)
fdc_read_error_code     db 00h				; Sidst modtaget WD2797 læsefejl-status (0=ingen fejl)
fdc_write_error_code    db 00h				; Sidst modtaget WD2797 skrivefejl-status (0=ingen fejl)
fdc_dma_phys_addr_low   dw 0000h			; Fysisk DMA-adresse bits 0..15 (sættes af fdc_setup_dma_descriptor)
fdc_dma_phys_addr_high  db 00h				; Fysisk DMA-adresse bits 16..19 (sættes af fdc_setup_dma_descriptor)
; Intel 80186 DMA Parameter Blok (12 bytes = 6 ord, overføres via fdc_send_dma_param_block)
; Udfyldes dynamisk af fdc_setup_dma_descriptor før overførsel:
fdc_dma_descriptor_block:
	dw 0000h					; +0: Kildeadresse lav (bits 0..15)
	dw 0000h					; +2: Kildeadresse høj (bits 16..19)
	dw 0000h					; +4: Destinationsadresse lav (bits 0..15)
	dw 0000h					; +6: Destinationsadresse høj (bits 16..19)
	dw 0000h					; +8: Transfer count (antal overførte bytes)
	dw 0000h					; +10: DMA Control Word (0xAE66 = read, 0x76A6 = write)
fdc_multi_track_flag    db 00h				; Multi-track flag: 0=single track, non-zero=multi-track (begge sider)
fdc_rw_flags            db 08h				; bit 3 = 1: læse-operation (0=skriv); sættes til 8, AND-es med statusbyte
fdc_cmd_byte_count      db 00h				; Antal WD2797 kommandobytes i kommandosekvens
fdc_density_flag        db 00h				; Densitet: 0=enkelt (FM/SD), non-zero=dobbelt (MFM/DD)
fdc_sector_size_code    db 00h				; WD2797 sektorstørrelse: 0=128B, 1=256B, 2=512B, 3=1024B
fdc_active_drive_fcr    db 48h				; FDC_CTRL_CLOCK_2MHZ|FDC_CTRL_PRECOMP_EN: 2MHz ur + forhåndskomp., motor=off, drev A
fdc_motor_timeout_counter db 00h			; Motor auto-sluk nedtæller (dekr. pr. VRTC-tick, 0=sluk)
fdc_wait_flag           db 00h, 00h, 00h		; ISR synkroniseringsflags: [0]=afvent DRQ, [1]=afvent int, [2]=status
fdc_drive_cur_cyl_table db 00h, 00h			; Aktuel cylinder for drev A og B (én byte pr. drev)
fdc_cur_dpb_ptr         dw 0000h			; Offset til aktiv DPB (Disk Parameter Block) i dph_drive_a-tabel
fdc_cur_spt             dw 0000h			; Sektorer pr. spor på aktiv disk (sættes fra DPB)
fdc_cur_sector_shift    db 00h				; Sektorstørrelse skiftfaktor (1=256B, 2=512B, 3=1024B)
fdc_sectors_to_transfer dw 0000h			; Antal sektorer i igangværende DMA-overførsel
fdc_sectors_remaining   dw 0000h			; Resterende sektorer i igangværende læse-/skrivekommando
fdc_active_drive_mask   dw 0000h			; Bitmask over drev med motor i gang (bit n = drev n aktiv)
fdc_retry_counter       db 00h				; Fejl-gentagelsestæller (initialiseret til 3 ved fejl)
fdc_drive_ready_mask    db 0FFh, 00h			; 0x00FF: alle 8 drev markeret klar ved boot
fdc_op_in_progress      db 00h				; FDC læse-/skriveoperationsmarkør (non-zero = operation aktiv)
fdc_status_reg_0        db 00h				; WD2797 statusregister 0 fra sidst udlæste kommandostatus
fdc_status_reg_1_2      dw 0000h			; WD2797 statusregister 1 og 2 fra sidst udlæste kommandostatus
fdc_stats_read_ops      db 32 dup (0)			; 16 drev x 1 word statistik-tællere
fdc_stats_write_ops     db 32 dup (0)			; 16 drev x 1 word statistik-tællere
fdc_stats_read_errors   db 32 dup (0)			; 16 drev x 1 word statistik-tællere
fdc_stats_write_errors  db 32 dup (0)			; 16 drev x 1 word statistik-tællere
fdc_stats_read_retries  db 32 dup (0)			; 16 drev x 1 word statistik-tællere
fdc_stats_write_retries db 32 dup (0)			; 16 drev x 1 word statistik-tællere
fdc_stats_seek_errors   db 32 dup (0)			; 16 drev x 1 word statistik-tællere
fdc_stats_recal_errors:
	db 32 dup (0)					; 16 drev x 1 word statistik-tællere
	db 80 dup (0CCh)				; FDC INT3-guard (uinitialiseret hukommelse)
fdc_error_state_a:
	db 6 dup (0)					; FDC drev A fejl-tilstand (6 bytes)
	db 80 dup (0CCh)				; FDC INT3-guard fortsat
fdc_error_state_b       db 4 dup (0)			; FDC drev B fejl-tilstand (4 bytes)
fdc_isr_saved_ax        dw 0000h			; Gemt AX (AL=status, AH=cmd) fra FDC ISR
	db 00h						; +1 byte padding
fdc_drive_unit_map      db 00h				; Enhedskort for drev A (bit-indeks til fysisk FDC-enhed)
fdc_drive_b_unit_map    db 15 dup (0)

dph_drive_a:
	dw 0						; XLT (Translation table: none)
	dw 0, 0, 0					; Scratch words
	dw fdc_dpb_drive_a				; DPB (Disk Parameter Block)
	dw 0, 0						; CSV, ALV (Checksum vector, Allocation vector)
	dw fdc_dirbcb_drive_a				; DIRBCB (Directory Buffer Control Block)
	dw fdc_dtabcb_drive_a				; DTABCB (Data Buffer Control Block)
	dw 0						; HASH / reserveret

dph_drive_b:
	dw 0						; XLT (Translation table: none)
	dw 0, 0, 0					; Scratch words
	dw fdc_dpb_drive_a				; DPB (Disk Parameter Block)
	dw 0, 0						; CSV, ALV (Checksum vector, Allocation vector)
	dw fdc_dirbcb_drive_a				; DIRBCB (Directory Buffer Control Block)
	dw fdc_dtabcb_drive_a				; DTABCB (Data Buffer Control Block)
	dw 0						; HASH / reserveret

IF HAS_V31_EXT
	db 180 dup (0)					; Disk buffere (CSV/ALV for Floppy A og B)

dph_drive_l:
	dw 0						; XLT (Translation table: none)
	dw 0, 0, 0					; Scratch words
	dw fdc_dpb_drive_l				; DPB (Disk Parameter Block for L-Disk)
	dw 0, 0						; CSV, ALV
	dw fdc_dirbcb_drive_a				; DIRBCB (Directory Buffer Control Block)
	dw fdc_dtabcb_drive_a				; DTABCB (Data Buffer Control Block)
	dw 0						; HASH / reserveret
ELSE
	db 200 dup (0)					; Disk buffere (CSV/ALV for Floppy A og B)
ENDIF

dph_drive_m:
	dw 0						; XLT (Translation table: none)
	dw 0, 0, 0					; Scratch words
	dw fdc_dpb_drive_m				; DPB (Disk Parameter Block for M-Disk)
	dw 0, 0						; CSV, ALV
	dw fdc_dirbcb_drive_a				; DIRBCB (Directory Buffer Control Block)
	dw fdc_dtabcb_drive_a				; DTABCB (Data Buffer Control Block)
	dw 0						; HASH / reserveret

	db 60 dup (0)					; Bufferområde for M-disk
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
IF HAS_V31_EXT
	db 136 dup (0)					; CSV/ALV buffer-plads

fdc_dpb_drive_l:
	RC759_DPB 8, 4, 0Fh, 0, 01FFh, 01FFh, 0FFh, 0, 8000h, 0, 3, 7
ELSE
	db 152 dup (0)					; CSV/ALV buffer-plads
	db 00h						; Justeringsbyte (align til 2-byte grænse)
ENDIF

fdc_dpb_drive_m:
	dw 8						; spt=8
	db 3, 7, 0					; bsh, blm, exm
fdc_dpb_m_param         dw 0000h			; dsm (overskrives af INIT efter RAM-test)
	dw 003Fh					; drm=63
	db 0C0h, 0					; al0=0xC0, al1=0
	dw 0, 0						; cks=0 (fast disk), off=0
	db 0, 0						; psh=0, pmk=0
	db 67 dup (0)					; CSV/ALV buffer-plads
IF HAS_V31_EXT
fdc_dirbcb_drive_a      db 3 dup (0)
fdc_dtabcb_drive_a      db 3 dup (0)
ELSE
fdc_dirbcb_drive_a      db 15 dup (0)
fdc_dtabcb_drive_a      db 15 dup (0)
ENDIF
; NMI-handler: gemmer alle CPU-registre i IVT-området 0x0200 og resetter via diag-hook.
xios_nmi_handler:
	mov es, cs:[xios_auxin_es]
	mov word ptr es:[8], offset xios_auxin_handler	; es:[8] = xios_auxin_handler;
	mov cs:[xios_auxin_ds], ds
	mov cs:[xios_auxin_bx], bx
	xor bx, bx
	mov ds, bx
	mov bx, 200h					; dump = (NMI_REG_DUMP *)0x0000:0x0200;
	mov [bx], ax					; dump->ax = ax;
	mov [bx].NMI_REG_DUMP.dx_reg, dx		; dump->dx = dx;
	mov [bx].NMI_REG_DUMP.cx_reg, cx		; dump->cx = cx;
	mov cx, 0Ah					; for (i = 10; i > 0; i--)

xios_nmi_handler__nmi_check_port:
	push cx
	mov cx, 0FFFFh

xios_nmi_handler__nmi_exit:
	loop xios_nmi_handler__nmi_exit			;   delay(65535);
	pop cx
	loop xios_nmi_handler__nmi_check_port
	mov ax, cs:[xios_auxin_bx]
	mov [bx].NMI_REG_DUMP.bx_reg, ax		; dump->bx = saved_bx;
	mov [bx].NMI_REG_DUMP.bp_reg, bp		; dump->bp = bp;
	mov [bx].NMI_REG_DUMP.si_reg, si		; dump->si = si;
	mov [bx].NMI_REG_DUMP.di_reg, di		; dump->di = di;
	; CPU-kontekst gem ved BX=0x0200 (IVT-dataområde) — NVM-equates passer ikke her
	mov [bx].NMI_REG_DUMP.sp_reg, sp		; +0x0E: SP (stak pointer)
	mov [bx].NMI_REG_DUMP.cs_reg, cs		; +0x10: CS (kodesegment)
	mov ax, cs:[xios_auxin_ds]
	mov [bx].NMI_REG_DUMP.ds_reg, ax		; +0x12: DS (datasegment)
	mov [bx].NMI_REG_DUMP.ss_reg, ss		; +0x14: SS (staksegment)
	mov [bx].NMI_REG_DUMP.es_reg, es		; +0x16: ES (extra segment)
	pop ax
	mov [bx].NMI_REG_DUMP.ip_reg, ax		; +0x18: IP/FLAGS (fra stakken)
	pop ax
	mov [bx].NMI_REG_DUMP.flags_reg, ax		; +0x1A: FLAGS
	pop ax
	mov [bx].NMI_REG_DUMP.err_code, ax		; dump->err_code = pop();
	mov byte ptr ds:[67h], 50h			; ds:[0x67] = 0x50;
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov bx, offset crt_82730_cb_status
	jmp near ptr xios_diag_enter_menu		; goto xios_diag_enter_menu;

xios_auxin_ds           dw 0000h			; Gemt DS ved auxin ISR-entry
xios_auxin_bx           dw 0000h			; Gemt BX ved auxin ISR-entry
xios_auxin_es           dw 0000h			; Gemt ES ved auxin ISR-entry
xios_auxin_handler:
	iret

IF HAS_V31_EXT
serial_reset_buffers_4849:
	mov bx, offset serial_cb
	and byte ptr [bx + 1Bh], 0FDh
	mov word ptr [bx + 4], 0
	mov word ptr [bx + 6], 0
	mov ax, [bx + 2]
	mov [bx + 8], ax
	mov word ptr [bx + 0Eh], 0
	mov word ptr [bx + 10h], 0
	mov ax, [bx + 0Ch]
	mov [bx + 12h], ax
	mov byte ptr cs:[usart8251_err_framing], 0
	mov byte ptr cs:[usart8251_err_overrun], 0
	mov byte ptr cs:[usart8251_err_parity], 0
	ret

int28_fn_65:
	mov bx, offset serial_cb
	mov ah, [bx + 1Dh]
	cmp cl, 0
	jne int28_fn_65_tx
	mov cx, [bx + 8]
	mov al, [bx + 1Ah]
	mov bx, [bx + 2]
	ret

int28_fn_65_tx:
	mov cx, [bx + 12h]
	mov al, [bx + 1Bh]
	mov bx, [bx + 0Ch]
	push bx
	mov bx, offset xios_nvram_table
	mov dh, [bx + 0Dh]
	and dh, 0Fh
	pop bx
	ret

int28_fn_55:
	call int28_fn_23_isbx_status
	and al, 8
	cmp byte ptr cs:[modem_active], 0
	je int28_fn_55_done
	mov bl, al
	mov dx, word ptr cs:[modem_port_status]
	in al, dx
	test al, 1
	jz int28_fn_55_no_cts
	or bl, 4
int28_fn_55_no_cts:
	test al, 10h
	jz int28_fn_55_no_dcd
	or bl, 2
int28_fn_55_no_dcd:
	test byte ptr cs:[modem_wr5_mask], 80h
	jz int28_fn_55_no_dtr
	or bl, 80h
int28_fn_55_no_dtr:
	test byte ptr cs:[modem_wr5_mask], 2
	jz int28_fn_55_no_rts
	or bl, 40h
	or bl, 1
int28_fn_55_no_rts:
	mov al, bl
int28_fn_55_done:
	mov ch, byte ptr cs:[usart8251_err_framing]
	mov cl, byte ptr cs:[usart8251_err_overrun]
	mov dh, byte ptr cs:[usart8251_err_parity]
	ret

int28_fn_54:
	push bp
	mov bp, sp
	add bp, 2
	les di, dword ptr [bp + 0Ah]
	mov dl, es:[di + 2]
	mov cl, 1
	call int28_fn_18_reserved
	mov bl, es:[di + 3]
	xor bh, bh
	shl bx, 1
	mov bx, offset diag_err_record_buf
	mov al, 1
	mov [bx], al
	inc bx
	mov al, es:[di + 1]
	mov [bx], al
	inc bx
	mov al, es:[di + 2]
	mov [bx], al
	inc bx
	mov al, es:[di + 3]
	mov [bx], al
	inc bx
	mov al, es:[di + 4]
	mov [bx], al
	inc bx
	mov byte ptr [bx], 4
	inc bx
	mov byte ptr [bx], 4
	inc bx
	mov al, 40h
	mov cl, es:[di + 7]
	inc cl
	shl cl, 1
	shl cl, 1
	or al, cl
	mov cl, es:[di + 8]
	cmp cl, 0
	jne int28_fn_54_parity_chk
	or al, 1
	jmp short int28_fn_54_wr4_store
int28_fn_54_parity_chk:
	cmp cl, 1
	jne int28_fn_54_wr4_store
	or al, 3
int28_fn_54_wr4_store:
	mov [bx], al
	inc bx
	mov byte ptr [bx], 5
	inc bx
	mov al, 8Ah
	mov cl, es:[di + 6]
	cmp cl, 5
	jne int28_fn_54_tx_6
	jmp short int28_fn_54_wr5_store
int28_fn_54_tx_6:
	cmp cl, 6
	jne int28_fn_54_tx_7
	or al, 40h
	jmp short int28_fn_54_wr5_store
int28_fn_54_tx_7:
	cmp cl, 7
	jne int28_fn_54_tx_8
	or al, 20h
	jmp short int28_fn_54_wr5_store
int28_fn_54_tx_8:
	cmp cl, 8
	jne int28_fn_54_wr5_store
	or al, 60h
int28_fn_54_wr5_store:
	mov [bx], al
	inc bx
	mov byte ptr [bx], 1
	inc bx
	mov byte ptr [bx], 17h
	inc bx
	mov byte ptr [bx], 3
	inc bx
	mov al, 21h
	mov cl, es:[di + 5]
	cmp cl, 5
	jne int28_fn_54_rx_6
	jmp short int28_fn_54_wr3_store
int28_fn_54_rx_6:
	cmp cl, 6
	jne int28_fn_54_rx_7
	or al, 80h
	jmp short int28_fn_54_wr3_store
int28_fn_54_rx_7:
	cmp cl, 7
	jne int28_fn_54_rx_8
	or al, 40h
	jmp short int28_fn_54_wr3_store
int28_fn_54_rx_8:
	cmp cl, 8
	jne int28_fn_54_wr3_store
	or al, 0C0h
int28_fn_54_wr3_store:
	mov [bx], al
	push cs
	push offset diag_err_record_buf
	mov ax, 18h
	int 28h
	add sp, 4
	pop bp
	ret

int28_fn_70:
	cmp byte ptr cs:[modem_active], 0
	jne int28_fn_70_done
	push dx
	call sio_get_channel_struct
	pop dx
	mov al, 0FFh
	test cl, 8
	jz int28_fn_70_no_clear_bit5
	and al, 0DFh
int28_fn_70_no_clear_bit5:
	test cl, 10h
	jz int28_fn_70_no_clear_bit1
	and al, 0FDh
int28_fn_70_no_clear_bit1:
	test cl, 20h
	jz int28_fn_70_no_clear_bit3
	and al, 0F7h
int28_fn_70_no_clear_bit3:
	xor ah, ah
	test cl, 1
	jz int28_fn_70_no_set_bit5
	or ah, 20h
int28_fn_70_no_set_bit5:
	test cl, 2
	jz int28_fn_70_no_set_bit1
	or ah, 2
int28_fn_70_no_set_bit1:
	test cl, 4
	jz int28_fn_70_no_set_bit3
	or ah, 8
int28_fn_70_no_set_bit3:
	mov dx, [bx + 25h]
	pushf
	cli
	and byte ptr cs:[usart8251_cmd_shadow], al
	or byte ptr cs:[usart8251_cmd_shadow], ah
	mov al, byte ptr cs:[usart8251_cmd_shadow]
	out dx, al
	popf
int28_fn_70_done:
	ret
ENDIF

