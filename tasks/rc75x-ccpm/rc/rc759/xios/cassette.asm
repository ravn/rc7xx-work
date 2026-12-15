; =============================================================================
; RC759 Piccoline XIOS — Modul CASSETTE: Kassettebånd-driver, RTC-synk & DPC Reserve/Release
; =============================================================================

; INT 28H Function 26 — Read file header record from cassette tape (Manual p. 202)
; Entry:  AL=26, CX=max bytes to read, DX=input buffer offset, [SP+0]=buffer segment
; Return: AL=0 ok / 1 CRC err / 2 no data / 3 no leader / 4 wrong rec# / 5 EOF
;         CX=bytes read, DX=next byte offset; AH, BX undefined; stack unchanged
int28_fn_26_cas_read_hdr:				; Båndoptager læs filhoved
	call stack_swap_context				; ds = caller_ds
	mov bx, dx
	mov cs:[xios_cas_block_num], 0			; xios_cas_block_num = 0;
	mov cs:[xios_cas_state], 1			; xios_cas_state = 1 (header);
	mov cs:[xios_cas_byte_count], cx		; xios_cas_byte_count = cx;
	call cas_stop_motor_and_timer			; (al, cx, bx) = cas_read_record(dx, cx);
	xchg bx, dx
	xchg bx, cx					; dx = next_off; cx = bytes_read;
	ret						; return;

; INT 28H Function 27 — Write file header on cassette tape (Manual p. 202)
; Entry:  AL=27, CX=bytes to write, DX=output buffer offset, [SP+0]=buffer segment
; Return: AX,CX=0, BX undefined, DX=next byte offset; stack unchanged
int28_fn_27_cas_write_hdr:				; Båndoptager skriv filhoved
	call stack_swap_context				; ds = caller_ds
	mov bx, dx
	mov cs:[xios_cas_block_num], 0			; xios_cas_block_num = 0;
	mov cs:[xios_cas_byte_count], cx		; xios_cas_byte_count = cx;
	mov cs:[xios_cas_state], 1			; xios_cas_state = 1 (header);
	call cas_write_leader_and_header		; (ax, cx, bx) = cas_write_record(dx, cx);
	mov dx, bx					; dx = next_off;
	ret						; return;

; INT 28H Function 28 — Read next data record from cassette tape (Manual p. 203)
; Entry:  AL=28, CX=max bytes to read, DX=input buffer offset, [SP+0]=buffer segment
; Return: AL=0 ok / 1 CRC err / 2 no data / 3 no leader / 4 wrong rec# / 5 EOF
;         CX=bytes read, DX=next byte offset; AH, BX undefined; stack unchanged
int28_fn_28_cas_read_data:				; Båndoptager læs datablok
	call stack_swap_context				; ds = caller_ds
	mov bx, dx
	mov cs:[xios_cas_state], 2			; xios_cas_state = 2 (data);
	inc cs:[xios_cas_block_num]			; xios_cas_block_num++;
	mov cs:[xios_cas_byte_count], cx		; xios_cas_byte_count = cx;
	call cas_stop_motor_and_timer			; (al, cx, bx) = cas_read_record(dx, cx);
	xchg bx, dx
	xchg bx, cx					; dx = next_off; cx = bytes_read;
	ret						; return;

; INT 28H Function 29 — Write next data record on cassette tape (Manual p. 204)
; Entry:  AL=29, CX=bytes to write, DX=output buffer offset, [SP+0]=buffer segment
; Return: AX,CX=0, BX undefined, DX=next byte offset; stack unchanged
int28_fn_29_cas_write_data:				; Båndoptager skriv datablok
	call stack_swap_context				; ds = caller_ds
	mov bx, dx
	mov cs:[xios_cas_state], 2			; xios_cas_state = 2 (data);
	mov cs:[xios_cas_byte_count], cx		; xios_cas_byte_count = cx;
	inc cs:[xios_cas_block_num]			; xios_cas_block_num++;
	call cas_write_leader_and_header		; (ax, cx, bx) = cas_write_record(dx, cx);
	mov dx, bx					; dx = next_off;
	ret						; return;

; INT 28H Function 40 — Write end of file record on cassette tape (Manual p. 208)
; Entry:  AL=40
; Return: AX=0
int28_fn_40_cas_write_eof:				; Båndoptager skriv EOF-blok
	call stack_swap_context				; ds = caller_ds
	mov bx, dx
	mov cs:[xios_cas_state], 3			; xios_cas_state = 3 (EOF);
	mov cs:[xios_cas_byte_count], 0			; xios_cas_byte_count = 0;
	inc cs:[xios_cas_block_num]			; xios_cas_block_num++;
	call cas_write_leader_and_header		; cas_write_record();
	mov dx, bx					; dx = next_off;
	ret						; return;

; Stop kassettebåndmotor, synkroniser RTC til SYSDAT og re-enable interrupts.
cas_stop_motor_and_timer:
	cli						; cli();
	push bx
	push cx
	push si
	mov si, 0Ah					; retries = 10;
	call cas_delay_motor_settle			; cas_delay_motor_settle(); /* vent på stabil motortakt */
	mov ax, 0FFFFh
	mov dx, PORT_PCB_T0_MAXA			; setup_timer0_free_run(0xFFFF)
	out dx, ax
	mov dx, PORT_PCB_T0_MAXB
	out dx, ax
	mov ax, PCB_TCR_EN OR PCB_TCR_INH OR PCB_TCR_RTG OR PCB_TCR_ALT OR PCB_TCR_CONT	; 0xC013: internt ur, MAXB, continuous
	mov dx, PORT_PCB_T0_CON
	out dx, ax
	mov ax, 1
	out PORT_PPI_CTRL, ax				; outb(PORT_PPI_CTRL, 1);

cas_stop_motor_and_timer__cas_stop_poll:
	in al, PORT_PPI_PORTA				; vent på synk-leader (0x512 pulser)
	and al, 1
	mov cs:[xios_cas_last_bit], al			; xios_cas_last_bit = inb(PORT_PPI_PORTA) & 1;
	mov dx, 3F7Ah					; timeout = 0x3F7A;

cas_stop_motor_and_timer__cas_stop_turn_off:
	dec dx						; if (--timeout == 0)
	jne cas_stop_motor_and_timer__cas_stop_check_motor
	jmp near ptr cas_stop_motor_and_timer__cas_read_record_type_check	;   goto no_leader;

cas_stop_motor_and_timer__cas_stop_check_motor:
	call cas_read_bit_period			; period = cas_read_bit_period();
	jcxz cas_stop_motor_and_timer__cas_stop_turn_off	; if (timeout) continue;
	mov cx, 512h					; leader_cnt = 0x512;
IF HAS_V31_EXT
	mov dx, word ptr cs:[xios_cpu_mhz_const + 4]
ELSE
	mov dx, 465h					; thresh = 0x465;
ENDIF

cas_stop_motor_and_timer__cas_stop_done:
	push cx
	call cas_read_bit_period			; period = cas_read_bit_period();
	or cx, cx
	pop cx
	je cas_stop_motor_and_timer__cas_stop_poll	; if (cx == 0) goto poll;
	cmp dx, bx					; /* 0x465 vs period */
	jcxz cas_stop_motor_and_timer__cas_read_header_loop	; if (leader_cnt == 0) break;
	jae cas_stop_motor_and_timer__cas_stop_poll	; if (period <= 0x465) goto poll;
	loop cas_stop_motor_and_timer__cas_stop_done	; while (--leader_cnt);

cas_stop_motor_and_timer__cas_read_header_loop:
	jb cas_stop_motor_and_timer__cas_stop_done	; if (period > 0x465) continue_leader;
	call cas_read_bit_period			; skip_sync_edge();
	call cas_read_byte				; type = cas_read_byte()
	cmp al, 3					; if (type == 3) goto valid_header;
	je cas_stop_motor_and_timer__cas_read_valid_header
	cmp al, cs:[xios_cas_state]			; if (type != xios_cas_state) goto err;
	jne cas_stop_motor_and_timer__cas_read_data_record	; if (type != xios_cas_state) goto retry_header;
	pop si
	pop cx
	pop bx
	call cas_read_byte
	mov ah, al
	call cas_read_byte				; blk = cas_read_word()
	cmp ax, cs:[xios_cas_block_num]			; if (blk != xios_cas_block_num) return 4;
	mov al, 4
	push ax
	jne cas_stop_motor_and_timer__cas_read_hdr_done
	pop ax
	call cas_read_byte
	mov ah, al
	call cas_read_byte				; len = min(cas_read_word(), cx)
	cmp ax, cx
	jae cas_stop_motor_and_timer__cas_read_record_block
	mov cx, ax					; cx = min(len, cx);

cas_stop_motor_and_timer__cas_read_record_block:
	push cx

cas_stop_motor_and_timer__cas_read_record_retry:
	mov ax, 0
	mov word ptr cs:[xios_cas_timeout_counter], 0FFFFh	; reset_crc()
	mov dx, PORT_NVRAM_BASE				; for (i = 128; i > 0; i--) {

cas_stop_motor_and_timer__cas_read_record_loop:
	call cas_read_byte				;   b = cas_read_byte();
	jb cas_stop_motor_and_timer__cas_read_error_eof
	jcxz cas_stop_motor_and_timer__cas_read_record_next
	mov [bx], al					;   if (cx > 0) { *bx++ = b; cx--; }
	inc bx
	dec cx

cas_stop_motor_and_timer__cas_read_record_next:
	dec dx
	jg cas_stop_motor_and_timer__cas_read_record_loop	; }
	call cas_read_byte
	mov ah, al
	call cas_read_byte
	not ax						; expected_crc = ~cas_read_word();
	cmp word ptr cs:[xios_cas_timeout_counter], 1D0Fh	; check_crc(0x1D0F)
	mov al, 0					; status = 0 (OK);
	jne cas_stop_motor_and_timer__cas_read_crc_error	; if (crc != 0x1D0F) goto crc_err;
	jcxz cas_stop_motor_and_timer__cas_read_success_ret	; if (cx == 0) break;
	jmp near ptr cas_stop_motor_and_timer__cas_read_record_retry	; continue; /* næste 128B blok */

cas_stop_motor_and_timer__cas_read_error_eof:
	mov al, 1					; status = 2 (no data);

cas_stop_motor_and_timer__cas_read_crc_error:
	inc al						; status++; /* 1=CRC err, 2=no data */

cas_stop_motor_and_timer__cas_read_success_ret:
	pop dx
	sub dx, cx					; bytes_read = orig_cx - cx;
	push ax
	test al, 3					; if ((status & 3) == 0)
	jne cas_stop_motor_and_timer__cas_read_hdr_done
	call cas_read_byte				;   cas_read_byte(); /* læs trailer-byte */
	jmp near ptr cas_stop_motor_and_timer__cas_read_hdr_done	; goto done;

cas_stop_motor_and_timer__cas_read_data_record:
	dec si						; if (--retries == 0)
	je cas_stop_motor_and_timer__cas_read_record_type_check	;   goto no_leader;
	jmp near ptr cas_stop_motor_and_timer__cas_stop_poll	; goto poll;

cas_stop_motor_and_timer__cas_read_record_type_check:
	mov al, 3					; status = 3 (no leader);
	jmp near ptr cas_stop_motor_and_timer__cas_read_hdr_crc_ok

cas_stop_motor_and_timer__cas_read_valid_header:
	cmp cs:[xios_cas_state], 1			; if (xios_cas_state == 1) goto retry_header;
	je cas_stop_motor_and_timer__cas_read_data_record
	mov al, 5					; else status = 5 (EOF);

cas_stop_motor_and_timer__cas_read_hdr_crc_ok:
	pop si
	pop cx
	pop bx
	sub dx, dx					; bytes_read = 0;
	push ax

cas_stop_motor_and_timer__cas_read_hdr_done:
	mov ax, 3
	out PORT_PPI_CTRL, ax				; outb(PORT_PPI_CTRL, 3);
	pop ax
	cmp ah, 1
	cmc
	call rtc_sync_sysdat_clock			; rtc_sync_sysdat_clock();
	sti						; sti();
	ret						; return;

; Læs 1 byte (8 bit) fra kassettebånd via kant-perioder og opdatér CRC (CF=1 ved fejl).
cas_read_byte:
	push bx
	push cx
	push ax
	mov cl, 8					; for (bit = 8; bit > 0; bit--) {

cas_read_byte__cas_read_bits_loop:
	push cx
	call cas_read_bit_period			;   t1 = cas_read_bit_period();
	jcxz cas_read_byte__cas_read_bit_done		;   if (timeout) goto err;
	push bx
	call cas_read_bit_period			;   t2 = cas_read_bit_period();
	pop ax
	jcxz cas_read_byte__cas_read_bit_done		;   if (timeout) goto err;
	add bx, ax					;   t_sum = t1 + t2;
IF HAS_V31_EXT
	cmp bx, word ptr cs:[xios_cpu_mhz_const + 2]
ELSE
	cmp bx, 8CAh					;   CF = (t_sum >= 0x8CA); /* 1-bit hvis lang periode */
ENDIF
	cmc
	lahf
	pop cx
	rcl ch, 1					;   byte = (byte << 1) | CF;
	sahf
	call cas_calc_crc_step				;   cas_calc_crc_step(CF);
	dec cl
	jne cas_read_byte__cas_read_bits_loop		; }
	pop ax
	mov al, ch					; return byte; /* CF=0 */
	clc

cas_read_byte__cas_read_bit_one:
	pop cx
	pop bx
	ret

cas_read_byte__cas_read_bit_done:
	pop cx
	pop ax
	stc						; CF = 1; /* timeout fejl */
	jmp near ptr cas_read_byte__cas_read_bit_one

; Mål tid mellem to flanker på kassette-indgang (PPI Port A bit 0) via Timer 0 -> BX.
cas_read_bit_period:
	mov cx, 190h					; timeout = 0x190;
	mov ah, cs:[xios_cas_last_bit]			; prev = xios_cas_last_bit;

cas_read_bit_period__wait_edge:
	in al, PORT_PPI_PORTA				; while (--timeout && ((inb(PORT_PPI_PORTA) & 1) == prev));
	and al, 1
	cmp al, ah
	loope cas_read_bit_period__wait_edge
	mov cs:[xios_cas_last_bit], al			; xios_cas_last_bit = bit;
	push dx
	mov dx, PORT_PCB_T0_CNT
	in ax, dx					; now = inw(PORT_PCB_T0_CNT);
	pop dx
	mov bx, ax
	mov ax, cs:[xios_cas_buf_ptr]
	mov cs:[xios_cas_buf_ptr], bx			; prev_cnt = xios_cas_buf_ptr; xios_cas_buf_ptr = now;
	sub bx, ax					; return now - prev_cnt;
	ret

; Skriv synk-leader, blokhoved, datablokke og CRC til kassettebånd via Timer 0.
cas_write_leader_and_header:
	cli						; cli();
	push bx
	push cx
	mov ax, PCB_TCR_EN OR PCB_TCR_INH OR PCB_TCR_RTG OR PCB_TCR_ALT OR PCB_TCR_CONT	; 0xC013: internt ur, MAXB, continuous
	mov dx, PORT_PCB_T0_CON
	out dx, ax
IF HAS_V31_EXT
	mov ax, word ptr cs:[xios_cpu_mhz_const + 6]
ELSE
	mov ax, 5DCh					; setup_timer0_1500Hz(0x5DC)
ENDIF
	mov dx, PORT_PCB_T0_MAXA
	out dx, ax
	mov dx, PORT_PCB_T0_MAXB
	out dx, ax
	call cas_delay_motor_settle			; cas_delay_motor_settle();
	mov ax, 1
	out PORT_PPI_CTRL, ax				; outb(PORT_PPI_CTRL, 1);
	mov cx, 7E8h					; write_leader(0x7E8 * 1-bit + 0-bit)

cas_write_leader_and_header__cas_write_leader_pulses:
	stc
	call cas_write_bit				;   cas_write_bit(1);
	loop cas_write_leader_and_header__cas_write_leader_pulses
	clc
	call cas_write_bit				; cas_write_bit(0); /* startbit */
	mov al, cs:[xios_cas_state]
	push ax
	call cas_write_byte				; cas_write_byte(xios_cas_state)
	pop ax
	cmp al, 3					; if (xios_cas_state == 3) return;
	je cas_write_leader_and_header__cas_write_error_exit
	mov ax, cs:[xios_cas_block_num]
	push ax
	xchg ah, al
	call cas_write_byte				; cas_write_word(xios_cas_block_num)
	pop ax
	call cas_write_byte
	mov ax, cs:[xios_cas_byte_count]
	push ax
	xchg ah, al
	call cas_write_byte				; cas_write_word(xios_cas_byte_count)
	pop ax
	call cas_write_byte
	pop cx
	pop bx

cas_write_leader_and_header__cas_write_block_loop:
	mov word ptr cs:[xios_cas_timeout_counter], 0FFFFh	; do { reset_crc();
	mov dx, PORT_NVRAM_BASE				;   for (i = 128; i > 0; i--) {

cas_write_leader_and_header__cas_write_byte_loop:
	mov al, [bx]
	call cas_write_byte				;     cas_write_byte(cx > 0 ? *bx++ : 0);
	jcxz cas_write_leader_and_header__cas_write_next_byte
	inc bx
	dec cx

cas_write_leader_and_header__cas_write_next_byte:
	dec dx
	jg cas_write_leader_and_header__cas_write_byte_loop	;   }
	mov ax, word ptr cs:[xios_cas_timeout_counter]
	not ax						;   cas_write_word(~crc);
	push ax
	xchg ah, al
	call cas_write_byte
	pop ax
	call cas_write_byte
	or cx, cx
	jne cas_write_leader_and_header__cas_write_block_loop	; } while (cx > 0);
	push cx
	mov cx, 20h					; for (i = 0x20; i > 0; i--)

cas_write_leader_and_header__cas_write_trailer_bits:
	stc
	call cas_write_bit				;   cas_write_bit(1); /* trailer */
	loop cas_write_leader_and_header__cas_write_trailer_bits
	pop cx
	jmp near ptr cas_write_leader_and_header__cas_write_finish_ports

cas_write_leader_and_header__cas_write_error_exit:
	pop cx
	pop bx

cas_write_leader_and_header__cas_write_finish_ports:
	mov ax, 0
	out PORT_PPI_CTRL, ax				; outb(PORT_PPI_CTRL, 0);
	mov ax, 3
	out PORT_PPI_CTRL, ax				; outb(PORT_PPI_CTRL, 3);
	sub ax, ax					; ax = 0;
	call rtc_sync_sysdat_clock			; rtc_sync_sysdat_clock();
	sti						; sti();
	ret						; return;

; Skriv 1 byte (MSB først) til kassettebånd og opdatér løbende CRC.
cas_write_byte:
	push cx
	push ax
	mov ch, al
	mov cl, 8					; for (bit = 8; bit > 0; bit--) {

cas_write_byte__cas_write_bits_loop:
	rcl ch, 1					;   CF = msb(byte); byte <<= 1;
	pushf
	call cas_write_bit				;   cas_write_bit(CF);
	popf
	call cas_calc_crc_step				;   cas_calc_crc_step(CF);
	dec cl
	jne cas_write_byte__cas_write_bits_loop		; }
	pop ax
	pop cx
	ret

; Moduler 1 bit (CF=1 -> 1-puls, CF=0 -> 0-puls) via PCB Timer 0 MAXA/MAXB.
cas_write_bit:
IF HAS_V31_EXT
	mov ax, word ptr cs:[xios_cpu_mhz_const + 6]
	jb cas_write_bit__cas_write_bit_zero
	mov ax, word ptr cs:[xios_cpu_mhz_const]
ELSE
	mov ax, 5DCh					; half_period = 0x5DC; /* 1-bit */
	jb cas_write_bit__cas_write_bit_zero		; if (!CF)
	mov ax, 2EEh					;   half_period = 0x2EE; /* 0-bit */
ENDIF

cas_write_bit__cas_write_bit_zero:
	push dx
	push ax

cas_write_bit__cas_write_bit_toggle:
	mov dx, PORT_PCB_T0_CON
	in ax, dx
	and ax, word ptr 20h
	je cas_write_bit__cas_write_bit_toggle		; while (!(inw(PORT_PCB_T0_CON) & 0x20)); /* vent MC */
	in ax, dx
	and ax, word ptr 0FFDFh
	out dx, ax					; outw(PORT_PCB_T0_CON, ctrl & ~0x20);
	pop ax
	push ax
	mov dx, PORT_PCB_T0_MAXA
	out dx, ax					; outw(PORT_PCB_T0_MAXA, half_period);

cas_write_bit__cas_write_bit_done:
	mov dx, PORT_PCB_T0_CON
	in ax, dx
	and ax, word ptr 20h
	je cas_write_bit__cas_write_bit_done		; while (!(inw(PORT_PCB_T0_CON) & 0x20)); /* vent MC */
	in ax, dx
	and ax, word ptr 0FFDFh
	out dx, ax					; outw(PORT_PCB_T0_CON, ctrl & ~0x20);
	pop ax
	mov dx, PORT_PCB_T0_MAXB
	out dx, ax					; outw(PORT_PCB_T0_MAXB, half_period);
	pop dx
	ret

; Opdatér 16-bit CRC (polynomium 0x0810) for én bit i CF.
cas_calc_crc_step:
	mov ax, word ptr cs:[xios_cas_timeout_counter]	; crc = xios_cas_crc;
	rcr ax, 1
	rcl ax, 1					; OF = (crc >> 15) ^ CF_in;
	clc
	jno cas_calc_crc_step__cas_crc_done		; if (OF) {
	xor ax, 810h					;   crc ^= 0x0810;
	stc						;   CF = 1; }

cas_calc_crc_step__cas_crc_done:
	rcl ax, 1					; crc = (crc << 1) | CF;
	mov word ptr cs:[xios_cas_timeout_counter], ax	; xios_cas_crc = crc;
	ret

; Tænd kassettemotor (PPI bit 1) og vent fast opstartsforsinkelse.
cas_delay_motor_settle:
	mov ax, 2
	out PORT_PPI_CTRL, ax				; outb(PORT_PPI_CTRL, 2); /* motor til */
	mov bl, 96h					; for (i = 0x96; i > 0; i--)

cas_delay_motor_settle__cas_delay_loop:
	mov cx, 0FA0h					;   for (j = 0xFA0; j > 0; j--);

cas_delay_motor_settle__cas_delay_inner_loop:
	loop cas_delay_motor_settle__cas_delay_inner_loop
	dec bl
	jne cas_delay_motor_settle__cas_delay_loop
	ret

; Læs sekund/minut/time fra RTC og opdatér SYSDAT's TOD-felter.
rtc_sync_sysdat_clock:
	push dx
	push ax
	push es
	push bx
	mov ax, word ptr cs:[xios_sysdat_segment_val]
	mov es, ax					; es = xios_sysdat_segment_val;
	mov bx, 0
	mov al, RTC_REG_SEC
	call rtc_read_reg
	mov es:[bx].SYSDAT.tod_sec, al			; sysdat->tod_sec = rtc_read_reg(RTC_REG_SEC);
	mov al, RTC_REG_MIN
	call rtc_read_reg
	mov es:[bx].SYSDAT.tod_min, al			; sysdat->tod_min = rtc_read_reg(RTC_REG_MIN);
	mov al, RTC_REG_HOUR
	call rtc_read_reg
	mov es:[bx].SYSDAT.tod_hr, al			; sysdat->tod_hr = rtc_read_reg(RTC_REG_HOUR);
	pop bx
	pop es
	pop ax
	pop dx
	ret

; Hent callers DS-segment fra stakken og bevar returadresse/BX (bruges af INT 28h fn 26-29).
stack_swap_context:
IF HAS_V31_EXT
	pop ax
	pop bx
	pop ds
	push ds
	push bx
	push ax
	ret

vmenu_clear_line_buffer:
	mov di, offset vmenu_line_buffer
	push es
	push di
	push di
	push ds
	pop es
	mov cx, 50h
	mov al, 20h
	rep stosb
	lodsb
	mov cl, al
	pop di
	rep movsb
	pop cx
	mov dx, cs
	pop es
	call io_statline
	ret

dpc_v31_err_ret:
	mov ax, 0FFFFh
	ret

int28_fn_41_dpc_parallel:
	push ax
	push es
	call int28_fn_04_get_autoconfig
	add si, 13h
	mov al, [si]
	cmp al, 0
	pop es
	pop ax
	je dpc_v31_err_ret
	cmp ah, 1
	jne dpc_v31_prn_chk_rel

dpc_reserve_printer:
	cmp byte ptr cs:[xios_prn_abort_flag], 0
	jne dpc_v31_err_ret
	mov byte ptr cs:[xios_prn_client_mode], 0FFh
dpc_reserve_printer_internal:
	cmp byte ptr cs:[xios_prn_abort_flag], 0
	jne dpc_v31_err_ret
	mov dx, 0292h
	mov al, 0FFh
	out dx, al
	in al, dx
	and al, 80h
	jz dpc_v31_prn_acquired
	push ds
	push es
	push cx
	push dx
	push cs
	pop ds
	mov si, cs:[sysdat_rlr]
	mov es, [si + 10h]
	mov si, offset xios_msg_shared_prn
	call vmenu_clear_line_buffer
	pop dx
	pop cx
	pop es
	pop ds
	mov byte ptr cs:[xios_prn_waiting_flag], 0FFh
	mov byte ptr cs:[xios_prn_abort_flag], 0
	mov cl, RTM_SVC_FLAG_WAIT
	mov dl, 2
	call rtm_process_svc_call
	cmp byte ptr cs:[xios_prn_abort_flag], 0
	jne dpc_v31_prn_aborted
	mov byte ptr cs:[xios_prn_reserve_flag], 0FFh
	mov cx, 0FFFFh
	call io_statline

dpc_v31_prn_acquired:
	cmp byte ptr cs:[xios_prn_pending_flag], 0FFh
	mov byte ptr cs:[xios_prn_pending_flag], 0
	mov byte ptr cs:[xios_prn_reserve_flag], 0FFh
	mov byte ptr cs:[xios_prn_reserve_timer], 0Ah
	jnz dpc_v31_prn_ok_ret
	ret
dpc_v31_prn_ok_ret:
	xor ax, ax
	ret

dpc_v31_prn_chk_rel:
	cmp ah, 2
	je dpc_release_printer
	jmp near ptr dpc_v31_err_ret

dpc_release_printer:
	mov byte ptr cs:[xios_prn_client_mode], 0
	ret

dpc_check_prn_release:
	cmp byte ptr cs:[xios_prn_reserve_flag], 0FFh
	jne dpc_check_prn_release_ret
	cmp byte ptr cs:[xios_prn_reserve_timer], 0
	je dpc_check_prn_try_rel
	dec byte ptr cs:[xios_prn_reserve_timer]
	jmp near ptr dpc_check_prn_release_ret
dpc_check_prn_try_rel:
	cmp byte ptr cs:[xios_prn_client_mode], 0FFh
	je dpc_check_prn_release_ret
	cmp byte ptr cs:[xios_prn_busy_flag], 0FFh
	je dpc_check_prn_release_ret
	mov dx, PORT_PRN_RELEASE
	out dx, al
	xor ax, ax
	mov byte ptr cs:[xios_prn_reserve_flag], 0
	mov byte ptr cs:[xios_prn_reserve_timer], 0
dpc_check_prn_release_ret:
	ret

dpc_v31_prn_aborted:
	mov byte ptr cs:[xios_prn_waiting_flag], 0
	mov byte ptr cs:[xios_prn_reserve_flag], 0
	mov byte ptr cs:[xios_prn_client_mode], 0
	mov cx, 0FFFFh
	call io_statline
	mov dx, PORT_PRN_RELEASE
	out dx, al
	mov ax, 0FFFFh
	ret

int28_fn_42_shared_disk:
	push ax
	push es
	call int28_fn_04_get_autoconfig
	add si, 13h
	mov al, es:[si]
	cmp al, 0
	pop es
	pop ax
	je dpc_v31_fdc_err_ret
	cmp ah, 1
	jne dpc_v31_fdc_chk_rel
dpc_reserve_fdc:
	mov byte ptr cs:[xios_fdc_client_mode], 0FFh
	mov byte ptr cs:[xios_fdc_reserve_flag], 0
	mov dx, 028Eh
	mov al, 0FFh
	out dx, al
	in al, dx
	and al, 80h
	jz dpc_v31_fdc_done
	push ds
	push es
	push cx
	push dx
	push cs
	pop ds
	mov si, cs:[sysdat_rlr]
	mov es, [si + 10h]
	mov si, offset xios_msg_shared_fdc
	call vmenu_clear_line_buffer
	pop dx
	pop cx
	pop es
	pop ds
	mov dl, 1
	mov cl, RTM_SVC_FLAG_WAIT
	call rtm_process_svc_call
	mov cx, 0FFFFh
	call io_statline
dpc_v31_fdc_done:
	ret

dpc_v31_fdc_chk_rel:
	cmp ah, 2
	jne dpc_v31_fdc_err_ret
	mov byte ptr cs:[xios_fdc_client_mode], 0
	ret
dpc_v31_fdc_err_ret:
	mov ax, 0FFFFh
	ret

dpc_check_fdc_release:
	cmp byte ptr cs:[xios_fdc_reserve_flag], 0FFh
	jne dpc_check_fdc_release_ret
	cmp byte ptr cs:[xios_fdc_client_mode], 0FFh
	je dpc_check_fdc_release_ret
	mov ax, word ptr cs:[sysdat_nlstdev]
	and ax, 0EFFFh
	jne dpc_check_fdc_release_ret
	mov dx, PORT_FDC_RELEASE
	out dx, al
	mov byte ptr cs:[xios_fdc_reserve_flag], 0
dpc_check_fdc_release_ret:
	ret

dpc_release_shared_devices:
	call dpc_check_fdc_release
	call dpc_check_prn_release
	ret

xios_prn_reserve_flag   db 00h				; 78EEh
xios_prn_reserve_timer  db 00h				; 78EFh
xios_fdc_reserve_flag   db 00h				; 78F0h
xios_prn_client_mode    db 00h				; 78F1h
xios_fdc_client_mode    db 00h				; 78F2h
xios_prn_pending_flag   db 00h				; 78F3h
xios_prn_waiting_flag   db 00h				; 78F4h
xios_prn_abort_flag     db 00h				; 78F5h
xios_prn_busy_flag      db 00h				; 78F6h
ELSE
	pop ax
	pop bx
	pop ds						; ds = caller_ds; /* bevar ret_ip og bx på stakken */
	push ds
	push bx
	push ax
	ret

xios_prn_reserve_flag   db 00h
xios_prn_reserve_timer  db 00h
xios_fdc_reserve_flag   db 00h
xios_prn_client_mode    db 00h
xios_fdc_client_mode    db 00h
xios_prn_pending_flag   db 00h

; Skriv besked (CS:SI længde-præfikset) til 80-tegns statuslinje-buffer og vis den.
vmenu_clear_line_buffer:
	push es
	mov di, offset vmenu_line_buffer
	push di
	push di
	push ds
	pop es
	mov cx, 50h
	mov al, 20h
	rep stosb					; memset(vmenu_line_buffer, ' ', 80);
	lodsb						; len = *si++;
	mov cl, al
	pop di
	rep movsb					; memcpy(vmenu_line_buffer, si, len);
	pop cx
	mov dx, cs
	pop es
	call io_statline				; io_statline(cs, vmenu_line_buffer);
	ret

; INT 28H Function 41 — Reserve/release DPC parallel interface (Manual p. 209)
; Entry: AL=41, AH=1 (reserver) eller AH=2 (frigiv)
; Return: Undefined
int28_fn_41_dpc_parallel:				; Reserver/frigiv DPC interface
IF XIOS_VER GE 230
	push ax
	push es
	call int28_fn_04_get_autoconfig			; autoconf = get_autoconfig();
	add si, AUTOCONF.num_floppies
	mov al, [si]
	cmp al, 0
	pop es
	pop ax
	je dpc_prn_reserve_done				; if (autoconf[AUTOCONF.num_floppies] == 0) return -1;
ENDIF
	cmp ah, 1
	jne dpc_prn_reserve_wait			; if (ah != 1) goto check_release;
	mov cs:[xios_prn_client_mode], 0FFh		; xios_prn_client_mode = 0xFF;

; Reserver delt DPC-printer; venter via RTM flag 2 og viser statuslinje hvis optaget.
dpc_reserve_printer:
	mov dx, PORT_PRN_RESERVE
	mov al, 0FFh
	out dx, al					; outb(PORT_PRN_RESERVE, 0xFF);
	in al, dx
	and al, 80h
	je dpc_reserve_printer__prn_reserve_poll	; if (inb(PORT_PRN_RESERVE) & 0x80) { /* optaget */
	push ds
	push es
	push cx
	push dx
	push cs
	pop ds
	mov si, cs:[sysdat_rlr]
	mov es, [si].PROC_DESC.uda
	mov si, offset xios_msg_shared_prn
	call vmenu_clear_line_buffer			;   show_statline(xios_msg_shared_prn);
	pop dx
	pop cx
	pop es
	pop ds
	mov cl, RTM_SVC_FLAG_WAIT
	mov dl, 2
	call rtm_process_svc_call			;   rtm_flag_wait(2);
	mov cs:[xios_prn_reserve_flag], 0FFh		;   xios_prn_reserve_flag = 0xFF;
	mov cx, 0FFFFh
	call io_statline				;   io_statline(-1); /* ryd statuslinje */

dpc_reserve_printer__prn_reserve_poll:
	cmp cs:[xios_prn_pending_flag], 0FFh		; }
	mov cs:[xios_prn_pending_flag], 0		; was_pending = (xios_prn_pending_flag == 0xFF); xios_prn_pending_flag = 0;
	mov cs:[xios_prn_reserve_flag], 0FFh		; xios_prn_reserve_flag = 0xFF;
	mov cs:[xios_prn_reserve_timer], 0Ah		; xios_prn_reserve_timer = 10;
	jne dpc_reserve_printer__prn_reserve_ok		; if (!was_pending) return 0;
	ret

dpc_reserve_printer__prn_reserve_ok:
	xor ax, ax					; return 0;
	ret

; Håndter AH=2 (frigiv klient-reservation af DPC-printer); ellers fejl -1.
dpc_prn_reserve_wait:
	cmp ah, 2
	jne dpc_prn_reserve_done			; if (ah != 2) return -1;
	mov cs:[xios_prn_client_mode], 0		; xios_prn_client_mode = 0;
	ret

; Returner AX=0FFFFh ved ukendt underfunktion eller manglende delt hardware.
dpc_prn_reserve_done:
	mov ax, 0FFFFh					; return -1;
	ret

; Frigiv DPC-printeren når nedtælleren udløber (hvis ikke klient-låst).
dpc_release_printer:
	cmp cs:[xios_prn_reserve_flag], 0FFh
	jne dpc_release_printer__ret			; if (xios_prn_reserve_flag != 0xFF) return;
	cmp cs:[xios_prn_reserve_timer], 0
	je dpc_release_printer__release			; if (xios_prn_reserve_timer != 0) {
	dec cs:[xios_prn_reserve_timer]			;   xios_prn_reserve_timer--;
	jmp near ptr dpc_release_printer__ret		;   return;

dpc_release_printer__release:
	cmp cs:[xios_prn_client_mode], 0FFh		; }
	je dpc_release_printer__ret			; if (xios_prn_client_mode == 0xFF) return;
	mov dx, PORT_PRN_RELEASE
	out dx, al					; outb(PORT_PRN_RELEASE, al);
	xor ax, ax
	mov cs:[xios_prn_reserve_flag], 0		; xios_prn_reserve_flag = 0;
	mov cs:[xios_prn_reserve_timer], 0		; xios_prn_reserve_timer = 0;
dpc_release_printer__ret:
	ret

; INT 28H Function 42 — Reserve/release shared disk (Manual p. 209)
; Entry: AL=42, AH=1 (reserver) eller AH=2 (frigiv)
; Return: Undefined
int28_fn_42_shared_disk:				; Reserver/frigiv delt disk
IF XIOS_VER GE 230
	push ax
	push es
	call int28_fn_04_get_autoconfig			; autoconf = get_autoconfig();
	add si, AUTOCONF.num_floppies
	mov al, es:[si]
	cmp al, 0
	pop es
	pop ax
	je shared_disk_error_ret			; if (autoconf->num_floppies == 0) return -1;
ENDIF
	cmp ah, 1
	jne shared_disk_client_mode			; if (ah != 1) goto check_release;
	mov cs:[xios_fdc_client_mode], 0FFh		; xios_fdc_client_mode = 0xFF;

; Reserver delt DPC-diskettecontroller (FDC); venter via RTM flag 1 hvis optaget.
dpc_reserve_fdc:
	mov cs:[xios_fdc_reserve_flag], 0		; xios_fdc_reserve_flag = 0;
	mov dx, PORT_FDC_RESERVE
	mov al, 0FFh
	out dx, al					; outb(PORT_FDC_RESERVE, 0xFF);
	in al, dx
	and al, 80h
	je dpc_reserve_fdc__ret				; if (inb(PORT_FDC_RESERVE) & 0x80) { /* optaget */
	push ds
	push es
	push cx
	push dx
	push cs
	pop ds
	mov si, cs:[sysdat_rlr]
	mov es, [si].PROC_DESC.uda
	mov si, offset xios_msg_shared_fdc
	call vmenu_clear_line_buffer			;   show_statline(xios_msg_shared_fdc);
	pop dx
	pop cx
	pop es
	pop ds
	mov dl, 1
	mov cl, RTM_SVC_FLAG_WAIT
	call rtm_process_svc_call			;   rtm_flag_wait(1);
	mov cx, 0FFFFh
	call io_statline				;   io_statline(-1); /* ryd statuslinje */
dpc_reserve_fdc__ret:
	ret						; }

; Håndter AH=2 (frigiv klient-reservation af delt disk); ellers fejl -1.
shared_disk_client_mode:
	cmp ah, 2
	jne shared_disk_error_ret			; if (ah != 2) return -1;
	mov cs:[xios_fdc_client_mode], 0		; xios_fdc_client_mode = 0;
	ret

; Returner AX=0FFFFh ved fejl i delt disk-kald.
shared_disk_error_ret:
	mov ax, 0FFFFh					; return -1;
	ret

; Frigiv delt FDC hvis reserveret og ingen åbne netværks-/låse-enheder blokerer.
dpc_check_fdc_release:
	cmp cs:[xios_fdc_reserve_flag], 0FFh
	jne dpc_check_fdc_release__ret			; if (xios_fdc_reserve_flag != 0xFF) return;
	cmp cs:[xios_fdc_client_mode], 0FFh
	je dpc_check_fdc_release__ret			; if (xios_fdc_client_mode == 0xFF) return;
	mov ax, word ptr cs:[sysdat_nlstdev]
	and ax, 0EFFFh
	jne dpc_check_fdc_release__ret			; if (sysdat_nlstdev & 0xEFFF) return;

dpc_check_fdc_release__release:
	mov dx, PORT_FDC_RELEASE
	out dx, al					; outb(PORT_FDC_RELEASE, al);
	mov cs:[xios_fdc_reserve_flag], 0		; xios_fdc_reserve_flag = 0;
dpc_check_fdc_release__ret:
	ret

; Periodisk oprydning: frigiv både delt FDC og delt printer hvis klar.
dpc_release_shared_devices:
	call dpc_check_fdc_release			; dpc_check_fdc_release();
	call dpc_release_printer			; dpc_release_printer();
	ret
ENDIF

