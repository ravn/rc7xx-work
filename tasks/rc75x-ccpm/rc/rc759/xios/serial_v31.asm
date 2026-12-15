; =============================================================================
; RC759 Piccoline XIOS v3.1 — Modul SERIAL: 8251A USART, Modem & 3-Printer
; =============================================================================
; Inkluderes fra serial.asm under IF HAS_V31_EXT.
; Indeholder:
;   1. Enkeltkanals 8251A USART seriel driver (iSBX351, uden NetConI/NetConO)
;   2. Modem-driver via INT 28h fn 68 (lokal skriver 0 eller DPC-skriver 2)
;   3. Datadrevet 3-printer dispatcher (io_poll, io_list, io_listst, ISR'er)

; -----------------------------------------------------------------------------
; 1. 8251A USART Seriel Driver (AUX / udvidet konsol)
; -----------------------------------------------------------------------------
io_auxin:
	mov al, 01Ah				; return EOF (Ctrl-Z)
	ret

io_auxout_loop:
	cmp dl, byte ptr cs:[xt_nccbs]		; if (dl >= xt_nccbs) return EOF;
	jc io_auxout_loop__dispatch
	mov al, 01Ah
	ret
io_auxout_loop__dispatch:
	mov dl, 005h				; rout til den ene iSBX351-kanal
	call sio_auxin_read_char
	ret
	; Ubrugt v2.x-hoppetabel-levn (bevaret for byte-match)
	dw sio_auxin_read_char, sio_auxin_read_char
	ret

; Læs næste byte fra serial_cb Rx-ringbuffer (blokerer ved tom buffer).
sio_auxin_read_char:
	cli
	call sio_check_rx_status		; if (!rx_ready())
	jnz sio_auxin_read_char__check_xon
sio_auxin_read_char__wait_rx:
	push bx
	or [bx].SIO_CHAN.rx_flags, 004h		;   rx_flags |= RX_WAIT;
	mov dx, [bx].SIO_CHAN.rx_flag_num
	call rtm_timer_wait			;   wait(rx_flag);
	pop bx
sio_auxin_read_char__check_xon:
	mov ax, [bx].SIO_CHAN.rx_buf_size
	cmp [bx].SIO_CHAN.rx_free, ax		; while (rx_free == rx_buf_size) wait;
	jz sio_auxin_read_char__wait_rx
	db 2Dh, 0Ah, 00h			; sub ax, 000Ah (3-byte form for byte-match)
	cmp [bx].SIO_CHAN.rx_free, ax		; if (rx_free == rx_buf_size - 10 && XON/XOFF)
	jnz sio_auxin_read_char__pop_byte
	cmp [bx].SIO_CHAN.xon_xoff_mode, 001h
	jnz sio_auxin_read_char__pop_byte
	or [bx].SIO_CHAN.tx_flags, 020h		;   tx_flags |= SEND_XON;
	test [bx].SIO_CHAN.tx_flags, 001h
	jz sio_auxin_read_char__pop_byte
	call sio_tx_byte_from_buffer
sio_auxin_read_char__pop_byte:
	mov si, [bx].SIO_CHAN.rx_head
	push es
	mov es, [bx].SIO_CHAN.rx_buf_seg
	mov al, byte ptr es:[si]		; al = rx_buf[rx_head];
	pop es
	mov ah, 000h
	inc [bx].SIO_CHAN.rx_head
	mov dx, [bx].SIO_CHAN.rx_buf_size
	dec dx
	and [bx].SIO_CHAN.rx_head, dx		; rx_head = (rx_head + 1) & (size - 1);
	inc [bx].SIO_CHAN.rx_free
	sti
	ret

sio_check_rx_status:
	call sio_get_channel_struct
	mov ax, [bx].SIO_CHAN.rx_buf_size
	cmp [bx].SIO_CHAN.rx_free, ax
	mov ax, 00000h
	jz sio_check_rx_status__done
	mov ax, 000FFh
sio_check_rx_status__done:
	or ax, ax
	ret
	; Ubrugt v2.x-levn (bevaret for byte-match)
	ret
	dec ax
	ret

io_auxout:
	ret

io_conout_aux_route:
	cmp dl, byte ptr cs:[xt_nccbs]
	jc io_conout_aux_route__dispatch
	ret
io_conout_aux_route__dispatch:
	mov dl, 005h
	call sio_tx_enqueue_char
	ret
	; Ubrugt v2.x-hoppetabel-levn (bevaret for byte-match)
	dw sio_tx_enqueue_char, sio_tx_enqueue_char

; Læg tegn CL i serial_cb Tx-ringbuffer (blokerer ved fuld buffer).
sio_tx_enqueue_char:
	call sio_get_channel_struct
	pushf
	cli
	cmp [bx].SIO_CHAN.tx_free, +000h	; while (tx_free == 0)
	jnz sio_tx_enqueue_char__push_byte
	push bx
	push cx
	or [bx].SIO_CHAN.tx_flags, 004h		;   tx_flags |= TX_WAIT;
	mov dx, [bx].SIO_CHAN.tx_flag_num
	call rtm_timer_wait			;   wait(tx_flag);
	pop cx
	pop bx
sio_tx_enqueue_char__push_byte:
	mov si, [bx].SIO_CHAN.tx_tail
	push es
	mov es, [bx].SIO_CHAN.tx_buf_seg
	mov byte ptr es:[si], cl		; tx_buf[tx_tail] = cl;
	pop es
	inc [bx].SIO_CHAN.tx_tail
	mov ax, [bx].SIO_CHAN.tx_buf_size
	dec ax
	and [bx].SIO_CHAN.tx_tail, ax
	dec [bx].SIO_CHAN.tx_free
	test [bx].SIO_CHAN.tx_flags, 001h	; if (tx_flags & TX_READY)
	jz sio_tx_enqueue_char__done
	call sio_tx_byte_from_buffer		;   start transmission straks
sio_tx_enqueue_char__done:
	popf
	ret

; INT 28h fn 25: send umiddelbart kontroltegn CL (bypass ringbuffer).
int28_fn_25_reserved:
	cmp dl, byte ptr cs:[xt_nccbs]
	jnc int28_fn_25_reserved__ret
	mov dl, 005h
	mov bx, 00001h
	jmp short int28_fn_25_reserved__send_imm
int28_fn_25_reserved__ret:
	ret
int28_fn_25_reserved__send_imm:
	call sio_get_channel_struct
	pushf
	cli
	mov [bx].SIO_CHAN.tx_imm_char, cl
	or [bx].SIO_CHAN.tx_flags, 008h		; tx_flags |= TX_IMM;
	test [bx].SIO_CHAN.tx_flags, 001h
	jz int28_fn_25_reserved__wait
	call sio_tx_byte_from_buffer
int28_fn_25_reserved__wait:
	mov dx, [bx].SIO_CHAN.ctrl_flag_num
	call rtm_timer_wait
	popf
	ret

; 8251A TxRDY ISR (vektor sat i init_v31.asm / Multi-iSBX).
sio_tx_isr:
	call xios_switch_to_priv_stack
	mov bx, offset serial_cb
	mov dx, [bx].SIO_CHAN.port_ctrl
	call pic_send_eoi_command
	call sio_tx_byte_from_buffer		; send næste byte fra Tx-kø
	cmp [bx].SIO_CHAN.tx_free, +000h
	jz sio_tx_isr__iret
	test [bx].SIO_CHAN.tx_flags, 004h	; if (TX_WAIT && tx_free > 0)
	jz sio_tx_isr__iret
	and [bx].SIO_CHAN.tx_flags, 0FBh
	mov dx, [bx].SIO_CHAN.tx_flag_num
	call rtm_set_flag			;   væk ventende skriver
	jmp near ptr xios_isr_exit_dispatch
sio_tx_isr__iret:
	jmp near ptr xios_isr_exit_iret

; Send næste byte fra Tx-kø med prioritet: TX_IMM -> SEND_XOFF -> SEND_XON -> ringbuffer.
sio_tx_byte_from_buffer:
	test [bx].SIO_CHAN.tx_flags, 008h	; 1. TX_IMM
	jz sio_tx_byte_from_buffer__chk_xoff
	mov al, [bx].SIO_CHAN.tx_imm_char
	call sio_write_tx_data_reg
	and [bx].SIO_CHAN.tx_flags, 0F7h
	push bx
	mov dx, [bx].SIO_CHAN.ctrl_flag_num
	call rtm_set_flag
	pop bx
	ret
sio_tx_byte_from_buffer__chk_xoff:
	test [bx].SIO_CHAN.tx_flags, 010h	; 2. SEND_XOFF
	jz sio_tx_byte_from_buffer__chk_xon
	mov al, 013h				; XOFF (^S)
	call sio_write_tx_data_reg
	and [bx].SIO_CHAN.tx_flags, 0EFh
	ret
sio_tx_byte_from_buffer__chk_xon:
	test [bx].SIO_CHAN.tx_flags, 020h	; 3. SEND_XON
	jz sio_tx_byte_from_buffer__chk_held
	mov al, 011h				; XON (^Q)
	call sio_write_tx_data_reg
	and [bx].SIO_CHAN.tx_flags, 0DFh
	ret
sio_tx_byte_from_buffer__chk_held:
	test [bx].SIO_CHAN.tx_flags, 002h	; 4. XOFF_HELD
	jz sio_tx_byte_from_buffer__chk_empty
	or [bx].SIO_CHAN.tx_flags, 001h		; marker TX_READY til XON ankommer
	ret
sio_tx_byte_from_buffer__chk_empty:
	mov ax, [bx].SIO_CHAN.tx_free
	cmp ax, [bx].SIO_CHAN.tx_buf_size	; if (tx_free == tx_buf_size)
	jnz sio_tx_byte_from_buffer__pop_byte
	or [bx].SIO_CHAN.tx_flags, 001h		;   tx_flags |= TX_READY;
	ret
sio_tx_byte_from_buffer__pop_byte:
	mov si, [bx].SIO_CHAN.tx_head
	push es
	mov es, [bx].SIO_CHAN.tx_buf_seg
	mov al, byte ptr es:[si]
	pop es
	inc [bx].SIO_CHAN.tx_head
	mov dx, [bx].SIO_CHAN.tx_buf_size
	dec dx
	and [bx].SIO_CHAN.tx_head, dx
	inc [bx].SIO_CHAN.tx_free
	call sio_write_tx_data_reg
	ret

sio_write_tx_data_reg:
	mov dx, [bx].SIO_CHAN.port_data
	out dx, al
	and [bx].SIO_CHAN.tx_flags, 0FEh	; ryd TX_READY
	ret

; Spurious Multi-iSBX ISR (bruges af xios_v31_serial_isr_entry for inaktive kanaler).
sio_spurious_isr_eoi:
	call pic_send_eoi_command
	jmp near ptr xios_isr_exit_iret

; Tæl 8251A Rx-fejl (FE/OE/PE) og nulstil fejlflag via Error Reset (cmd | 10h).
usart8251_check_rx_errors:
	mov dx, [bx].SIO_CHAN.port_status
	in al, dx
	test al, USART8251_ST_ERR_MASK
	jnz usart8251_check_rx_errors__fe
	ret
usart8251_check_rx_errors__fe:
	test al, USART8251_ST_FE
	jz usart8251_check_rx_errors__oe
	inc byte ptr cs:[usart8251_err_framing]
usart8251_check_rx_errors__oe:
	test al, USART8251_ST_OE
	jz usart8251_check_rx_errors__pe
	inc byte ptr cs:[usart8251_err_overrun]
usart8251_check_rx_errors__pe:
	test al, USART8251_ST_PE
	jz usart8251_check_rx_errors__reset
	inc byte ptr cs:[usart8251_err_parity]
usart8251_check_rx_errors__reset:
	mov al, byte ptr cs:[usart8251_cmd_shadow]
	or al, USART8251_CMD_ERR_RST
	mov dx, [bx].SIO_CHAN.port_ctrl
	out dx, al
	ret

; 8251A RxRDY ISR: læs byte, tjek fejl, håndter XON/XOFF, læg i Rx-ringbuffer.
sio_rx_isr:
	call xios_switch_to_priv_stack
	mov bx, offset serial_cb
	mov dx, [bx].SIO_CHAN.port_data
	in al, dx
	push ax
	call pic_send_eoi_command
	call usart8251_check_rx_errors
	pop ax
	cmp [bx].SIO_CHAN.xon_xoff_mode, 001h	; if (xon_xoff_mode == 1) {
	jnz sio_rx_isr__check_free
	push ax
	db 25h, 7Fh, 00h			;   and ax, 007Fh (3-byte form)
	cmp al, 013h				;   if (ch == XOFF) {
	pop ax
	jnz sio_rx_isr__chk_xon
	or [bx].SIO_CHAN.tx_flags, 002h		;     tx_flags |= XOFF_HELD;
sio_rx_isr__iret:
	jmp near ptr xios_isr_exit_iret		;     return; }
sio_rx_isr__chk_xon:
	cmp al, 011h				;   if (ch == XON) {
	jnz sio_rx_isr__chk_hwm
	test [bx].SIO_CHAN.tx_flags, 002h
	jz sio_rx_isr__iret
	and [bx].SIO_CHAN.tx_flags, 0FDh	;     tx_flags &= ~XOFF_HELD;
	test [bx].SIO_CHAN.tx_flags, 001h
	jz sio_rx_isr__iret
	call sio_tx_byte_from_buffer
	jmp short sio_rx_isr__iret		;     return; }
sio_rx_isr__chk_hwm:
	cmp [bx].SIO_CHAN.rx_free, +021h	;   if (rx_free == 33) {
	jnz sio_rx_isr__check_free
	or [bx].SIO_CHAN.tx_flags, 010h		;     tx_flags |= SEND_XOFF;
	test [bx].SIO_CHAN.tx_flags, 001h
	jz sio_rx_isr__check_free
	push ax
	push dx
	mov dx, PORT_ISBX_MCS0_02
sio_rx_isr__poll_txrdy:
	in al, dx
	and al, USART8251_ST_TXRDY
	jz sio_rx_isr__poll_txrdy
	pop dx
	call sio_tx_byte_from_buffer
	pop ax					; } }
sio_rx_isr__check_free:
	cmp [bx].SIO_CHAN.rx_free, +000h	; if (rx_free == 0) {
	ja sio_rx_isr__store_byte
	inc byte ptr cs:[crt_timer_flag]	;   bip ved Rx-overrun
	jmp short sio_rx_isr__iret		;   return; }
sio_rx_isr__store_byte:
	mov si, [bx].SIO_CHAN.rx_tail
	push es
	mov es, [bx].SIO_CHAN.rx_buf_seg
	mov byte ptr es:[si], al		; rx_buf[rx_tail] = al;
	pop es
	inc [bx].SIO_CHAN.rx_tail
	mov ax, [bx].SIO_CHAN.rx_buf_size
	dec ax
	and [bx].SIO_CHAN.rx_tail, ax
	dec [bx].SIO_CHAN.rx_free
	test [bx].SIO_CHAN.rx_flags, 004h	; if (RX_WAIT) {
	jz sio_rx_isr__iret
	mov dx, [bx].SIO_CHAN.rx_flag_num
	push bx
	call rtm_set_flag			;   væk ventende læser
	pop bx
	and [bx].SIO_CHAN.rx_flags, 0FBh
	jmp near ptr xios_isr_exit_dispatch

pic_send_eoi_command:
	mov dx, PORT_PCB_EOI
	mov ax, PCB_EOI_NONSPEC
	out dx, ax
	ret

sio_get_channel_struct:
	mov dx, 00002h
	mov bx, offset serial_cb
	ret

; INT 28h fn 18: sæt XON/XOFF-tilstand og nulstil ringbuffere.
int28_fn_18_reserved:
	mov bx, offset serial_cb
	pushf
	cli
	mov [bx].SIO_CHAN.xon_xoff_mode, dl
	call serial_reset_buffers_4849
	popf
	ret

; --- Data 4CAEh..4CDCh (serial_cb & 8251A skygge/fejltællere) ---
sio_chan_a_ctrl_block LABEL SIO_CHAN
serial_cb:
	db 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h
	db 000h, 000h, 000h, 000h, 00Dh, 000h, 00Eh, 000h, 011h, 000h, 001h, 001h, 000h, 000h, 000h, 000h
	db 07Fh, 014h, 000h, 000h, 003h, 002h, 003h, 002h, 003h
usart8251_cmd_shadow    db 000h			; Senest skrevne 8251A Command-byte
usart8251_mode_shadow   db 000h			; Senest skrevne 8251A Mode-byte
usart8251_err_framing   db 000h			; Framing Error-tæller (FE)
usart8251_err_parity    db 000h			; Parity Error-tæller (PE)
usart8251_err_overrun   db 000h			; Overrun Error-tæller (OE)

; -----------------------------------------------------------------------------
; 2. Modem-driver — INT 28h fn 68 (Partner Guide v3, App. A p. 215)
; -----------------------------------------------------------------------------
; Indgang: caller_DS:DX = NUL-termineret kommandostreng (L,Q,K,!,S,M,T,P,W,R,A)
; Retur:   AX = MODEM_ERR_* (bit 15 sat ved timeout), SI = sidste tegnindeks
int28_fn_68_modem_cmd:
	pop ax
	pop ds
	push ds
	push ax
	mov word ptr cs:[modem_cmd_start], dx
	mov word ptr cs:[modem_cmd_ptr], dx
	mov word ptr cs:[modem_cmd_seg], ds
	call modem_ensure_ready			; if (!modem_ready()) return ERR_NOT_INST;
	jnc int28_fn_68_modem_cmd__next_cmd
	mov si, 00000h
	jmp near ptr int28_fn_68_modem_cmd__return

int28_fn_68_modem_cmd__next_cmd:
	mov word ptr cs:[modem_err_code], MODEM_ERR_OK
	mov word ptr cs:[modem_timeout_flag], 00000h
	mov word ptr cs:[modem_timeout_cnt], 00000h
	call modem_next_char
	cmp al, 000h				; if (*p == '\0') break;
	jz int28_fn_68_modem_cmd__calc_len
	mov bx, offset modem_cmd_table
	jmp near ptr modem_dispatch_cmd

int28_fn_68_modem_cmd__calc_len:
	mov si, word ptr cs:[modem_cmd_ptr]
	dec si
	sub si, word ptr cs:[modem_cmd_start]	; si = forbrugt længde
int28_fn_68_modem_cmd__return:
	mov ax, word ptr cs:[modem_err_code]
	or ax, word ptr cs:[modem_timeout_flag]
	ret

modem_cmd_invalid:
	mov word ptr cs:[modem_err_code], MODEM_ERR_SYNTAX
	jmp near ptr int28_fn_68_modem_cmd__calc_len

; 'L': Off-hook + 1000 ms pause
modem_cmd_lift_hook:
	call modem_set_off_hook
	mov dx, 003E8h
	call modem_delay_ms
	jmp near ptr int28_fn_68_modem_cmd__next_cmd

; 'Q': On-hook + 1000 ms pause
modem_cmd_quit_hook:
	call modem_set_on_hook
	mov dx, 003E8h
	call modem_delay_ms
	jmp near ptr int28_fn_68_modem_cmd__next_cmd

; 'K': Vent på summetone (status bit 2 stabil i 1,2 s; default timeout 6 s)
modem_cmd_wait_dialtone:
	mov dx, 00006h
	call modem_start_timeout
modem_cmd_wait_dialtone__wait_on:
	mov cx, 0000Ah
modem_cmd_wait_dialtone__poll_on:
	mov dx, 00064h				; 100 ms
	call modem_delay_ms
	call modem_read_status
	test al, 004h				; summetone til stede?
	jnz modem_cmd_wait_dialtone__confirm
	loop modem_cmd_wait_dialtone__poll_on
	cmp word ptr cs:[modem_timeout_flag], +000h
	jz modem_cmd_wait_dialtone__wait_on
	mov word ptr cs:[modem_err_code], MODEM_ERR_NO_TONE
	jmp near ptr int28_fn_68_modem_cmd__calc_len
modem_cmd_wait_dialtone__confirm:
	mov cx, 0000Ch				; bekræft stabil i 12 * 100 ms = 1,2 s
modem_cmd_wait_dialtone__confirm_loop:
	call modem_read_status
	test al, 004h
	jz modem_cmd_wait_dialtone__lost
	mov dx, 00064h
	call modem_delay_ms
	loop modem_cmd_wait_dialtone__confirm_loop
	jmp near ptr int28_fn_68_modem_cmd__next_cmd
modem_cmd_wait_dialtone__lost:
	cmp word ptr cs:[modem_timeout_flag], +000h
	jz modem_cmd_wait_dialtone__wait_on
	mov word ptr cs:[modem_err_code], MODEM_ERR_UNSTABLE_TONE
	jmp near ptr int28_fn_68_modem_cmd__calc_len

; '!': Hook-flash (1000 ms)
modem_cmd_flash:
	call modem_send_flash
	jmp near ptr int28_fn_68_modem_cmd__next_cmd

; 'S': Vent på svar-tone / carrier (default timeout 20 s)
modem_cmd_wait_carrier:
	mov dx, 00014h
	call modem_start_timeout
	call modem_wait_carrier
	jnc modem_cmd_wait_carrier__ok
	jmp near ptr int28_fn_68_modem_cmd__calc_len
modem_cmd_wait_carrier__ok:
	jmp near ptr int28_fn_68_modem_cmd__next_cmd

; 'M0'..'M3': Vælg V.21 (300/300) eller V.23 (1200/75, 75/1200) og konfigurer 8251A
modem_cmd_mode:
	call modem_next_char
	mov bx, offset modem_mode_table
	jmp near ptr modem_dispatch_cmd
modem_cmd_mode__m0_v21_orig:
	mov byte ptr cs:[modem_ctrl_byte], 0A4h
	jmp near ptr modem_cmd_mode__set_300
modem_cmd_mode__m1_v21_ans:
	mov byte ptr cs:[modem_ctrl_byte], 0A5h
	jmp near ptr modem_cmd_mode__set_300
modem_cmd_mode__set_300:
	mov byte ptr cs:[modem_isbx_tx_baud], 004h	; 300 baud
	mov byte ptr cs:[modem_isbx_rx_baud], 004h
	jmp near ptr modem_cmd_mode__apply
modem_cmd_mode__m2_v23_1200_75:
	mov byte ptr cs:[modem_isbx_tx_baud], 006h	; 1200 baud Tx
	mov byte ptr cs:[modem_isbx_rx_baud], 000h	; 75 baud Rx (el. 50/75 index)
	mov byte ptr cs:[modem_ctrl_byte], 0AFh
	jmp near ptr modem_cmd_mode__apply
modem_cmd_mode__m3_v23_75_1200:
	mov byte ptr cs:[modem_isbx_tx_baud], 000h
	mov byte ptr cs:[modem_isbx_rx_baud], 006h	; 1200 baud Rx
	mov byte ptr cs:[modem_ctrl_byte], 08Fh
	jmp near ptr modem_cmd_mode__apply
modem_cmd_mode__apply:
	call modem_write_ctrl_byte
	mov byte ptr cs:[modem_wr5_mask], 08Ah	; DTR | TxEN | RTS
	mov byte ptr cs:[modem_wr3_mask], 001h	; RxEN
	call modem_apply_isbx_params
	jmp near ptr int28_fn_68_modem_cmd__next_cmd
modem_cmd_mode__invalid:
	mov word ptr cs:[modem_err_code], MODEM_ERR_MODE
	jmp near ptr int28_fn_68_modem_cmd__calc_len

; 'P' (puls) og 'T' (DTMF tone): opkaldscifre afsluttet af '.'
modem_cmd_dial_pulse:
	mov bx, offset modem_pulse_table
	mov dx, offset modem_send_pulses
	jmp short modem_cmd_dial__loop
modem_cmd_dial_tone:
	mov bx, offset modem_dtmf_table
	mov dx, offset modem_send_dtmf
modem_cmd_dial__loop:
	mov word ptr cs:[modem_dial_tbl], bx
	mov word ptr cs:[modem_dial_fn], dx
	call modem_next_char
	call modem_lookup_byte
	jnc modem_cmd_dial__emit
	mov word ptr cs:[modem_err_code], MODEM_ERR_ILLEGAL_KEY
	jmp near ptr int28_fn_68_modem_cmd__calc_len
modem_cmd_dial__emit:
	cmp al, 000h
	jz modem_cmd_dial__done
	call dx
	mov bx, word ptr cs:[modem_dial_tbl]
	mov dx, word ptr cs:[modem_dial_fn]
	jmp near ptr modem_cmd_dial__loop
modem_cmd_dial__done:
	jmp near ptr int28_fn_68_modem_cmd__next_cmd
	; Urefereret dead code (original fejlkode 4, bevaret for byte-match)
	mov word ptr cs:[modem_err_code], MODEM_ERR_DIGIT_EXP
	jmp near ptr int28_fn_68_modem_cmd__calc_len

; 'W[N]': Vent N sekunder (min. 1)
modem_cmd_wait_sec:
	call modem_parse_dec
	jg modem_cmd_wait_sec__start
	mov ax, 00001h
modem_cmd_wait_sec__start:
	mov cx, ax
modem_cmd_wait_sec__loop:
	mov dx, 003E8h
	call modem_delay_ms
	loop modem_cmd_wait_sec__loop
	jmp near ptr int28_fn_68_modem_cmd__next_cmd

; 'R[N]': Vent på indgående ring-interrupt (evt. med N sekunders timeout)
modem_cmd_wait_ring:
	mov dx, 00000h
	call modem_start_timeout
	call modem_set_on_hook
	mov dx, 003E8h
	call modem_delay_ms
	mov al, 000h
	mov dx, word ptr cs:[modem_port_ctrl]
	out dx, al				; aktivér ring-interrupt på modemport
	call modem_wait_ring_irq
	mov dx, 00514h				; vent 1300 ms
	call modem_delay_ms
	cmp word ptr cs:[modem_timeout_flag], +000h
	jz modem_cmd_wait_ring__ok
	jmp near ptr int28_fn_68_modem_cmd__calc_len
modem_cmd_wait_ring__ok:
	jmp near ptr int28_fn_68_modem_cmd__next_cmd

; 'A': Besvar opkald (off-hook, A5h, bit 7 lav i 5,5 s, bit 7 høj)
modem_cmd_answer:
	call modem_set_off_hook
	mov dx, 003E8h
	call modem_delay_ms
	call modem_set_off_hook
	mov byte ptr cs:[modem_ctrl_byte], 0A5h
	call modem_write_ctrl_byte
	and byte ptr cs:[modem_ctrl_byte], 07Fh
	call modem_write_ctrl_byte
	mov cx, 00037h				; 55 * 100 ms = 5,5 s
modem_cmd_answer__delay:
	mov dx, 00064h
	call modem_delay_ms
	loop modem_cmd_answer__delay
	or byte ptr cs:[modem_ctrl_byte], 080h
	call modem_write_ctrl_byte
	jmp near ptr int28_fn_68_modem_cmd__next_cmd

; Initialisér modem-port DL (0 = lokal skriver, 2 = ekstern DPC-skriver).
modem_init_port:
	cmp dl, 002h
	jnz modem_init_port__local
	mov word ptr cs:[modem_port_data], PORT_DPC_PRN_DATA
	mov word ptr cs:[modem_port_ctrl], PORT_DPC_PRN_CTRL
	mov word ptr cs:[modem_port_status], PORT_DPC_PRN_CTRL
	mov byte ptr cs:[modem_active], 001h
	mov byte ptr cs:[modem_prn_num], 002h
	mov word ptr cs:[modem_rtm_flag], 00019h
	call modem_dpc_reserve
	jnc modem_init_port__hw_reset
	mov byte ptr cs:[modem_hw_ready], 000h
	jmp near ptr modem_init_port__ret
modem_init_port__local:
	cmp dl, 000h
	jnz modem_init_port__ret
	mov word ptr cs:[modem_port_data], PORT_PRN_DATA
	mov word ptr cs:[modem_port_ctrl], PORT_PRN_CTRL
	mov word ptr cs:[modem_port_status], PORT_PRN_CTRL
	mov byte ptr cs:[modem_active], 001h
	mov byte ptr cs:[modem_prn_num], 000h
	mov word ptr cs:[modem_rtm_flag], 0000Ch
modem_init_port__hw_reset:
	mov byte ptr cs:[modem_ctrl_byte], 0A4h
	mov byte ptr cs:[modem_wr5_mask], 000h
	mov byte ptr cs:[modem_wr3_mask], 000h
	call modem_write_ctrl_byte
	; Original quirk: sætter shadow=80h, men skriver forrige AL til modem_port_ctrl
	mov byte ptr cs:[modem_port_ctrl_shadow], 080h
	mov dx, word ptr cs:[modem_port_ctrl]
	out dx, al
	mov byte ptr cs:[modem_hw_ready], 0FFh
modem_init_port__ret:
	ret

; Returnér CF=0 (NC) hvis modem er aktivt og ejer skriverport DL, ellers CF=1 (C).
modem_owns_printer_port:
	cmp byte ptr cs:[modem_active], 000h
	jz modem_owns_printer_port__no
	cmp dl, byte ptr cs:[modem_prn_num]
	jnz modem_owns_printer_port__no
	clc
	ret
modem_owns_printer_port__no:
	stc
	ret

; 1-sekunds timeout-nedtæller (kaldes hvert sekund fra rtc_1sec_isr).
modem_1sec_timeout_tick:
	cmp word ptr cs:[modem_timeout_cnt], +000h
	jle modem_1sec_timeout_tick__ret
	dec word ptr cs:[modem_timeout_cnt]
	jg modem_1sec_timeout_tick__ret
	mov word ptr cs:[modem_timeout_cnt], 00000h
	mov word ptr cs:[modem_timeout_flag], MODEM_ERR_TIMEOUT
	cmp word ptr cs:[modem_waiting_irq], +000h
	jz modem_1sec_timeout_tick__ret
	mov dx, word ptr cs:[modem_rtm_flag]
	call rtm_set_flag			; afbryd ring-vent ved timeout
modem_1sec_timeout_tick__ret:
	ret

; Genindlæs modemport-konfiguration fra NVRAM (kaldes ved INT 28h fn 24).
modem_sync_nvram_config:
	mov bx, offset xios_nvram_table
	mov dl, [bx].NVRAM.isbx_module_id
	cmp dl, 010h				; signed < 10h -> deaktiveret
	jl modem_sync_nvram_config__disable
	mov cl, 004h
	shr dl, cl
	dec dl
	shl dl, 1
	cmp byte ptr cs:[modem_active], 001h
	jnz modem_sync_nvram_config__init
	cmp dl, byte ptr cs:[modem_prn_num]
	jz modem_sync_nvram_config__ret
	cmp byte ptr cs:[modem_prn_num], 002h
	jnz modem_sync_nvram_config__init
	call modem_dpc_release
modem_sync_nvram_config__init:
	call modem_init_port
modem_sync_nvram_config__ret:
	ret
modem_sync_nvram_config__disable:
	cmp byte ptr cs:[modem_prn_num], 002h
	jnz modem_sync_nvram_config__clear
	call modem_dpc_release
modem_sync_nvram_config__clear:
	mov byte ptr cs:[modem_active], 000h
	mov byte ptr cs:[modem_prn_num], 0FFh
	mov byte ptr cs:[modem_hw_ready], 000h
	ret

; Case-insensitiv opslag i 3-byte tabel (db ch, dw fn; slut FFh) -> jmp [bx+1].
modem_dispatch_cmd:
	test al, 040h
	jz modem_dispatch_cmd__loop
	and al, 0DFh				; toupper('a'..'z')
modem_dispatch_cmd__loop:
	mov ah, byte ptr cs:[bx]
	cmp ah, 0FFh
	jz modem_dispatch_cmd__jump
	cmp al, ah
	jz modem_dispatch_cmd__jump
	add bx, +003h
	jmp near ptr modem_dispatch_cmd__loop
modem_dispatch_cmd__jump:
	jmp word ptr cs:[bx + 001h]

; Case-insensitiv opslag i 2-byte tabel (db ch, db val; slut FFh) -> AL, CF=0/1.
modem_lookup_byte:
	test al, 040h
	jz modem_lookup_byte__loop
	and al, 0DFh
modem_lookup_byte__loop:
	mov ah, byte ptr cs:[bx]
	cmp ah, 0FFh
	jz modem_lookup_byte__not_found
	cmp al, ah
	jz modem_lookup_byte__found
	add bx, +002h
	jmp near ptr modem_lookup_byte__loop
modem_lookup_byte__found:
	mov al, byte ptr cs:[bx + 001h]
	clc
	ret
modem_lookup_byte__not_found:
	stc
	ret

; Hent næste ikke-whitespace tegn (> 20h eller NUL) fra modem_cmd_ptr.
modem_next_char:
	lds si, dword ptr cs:[modem_cmd_ptr]
modem_next_char__loop:
	lodsb
	cmp al, 000h
	jz modem_next_char__done
	cmp al, 020h
	jle modem_next_char__loop
modem_next_char__done:
	mov word ptr cs:[modem_cmd_ptr], si
	ret

modem_wait_ring_irq:
	mov word ptr cs:[modem_waiting_irq], 000FFh
	mov dx, word ptr cs:[modem_rtm_flag]
	call rtm_timer_wait
	mov word ptr cs:[modem_waiting_irq], 00000h
	ret

modem_ensure_ready:
	cmp byte ptr cs:[modem_active], 000h
	jz modem_ensure_ready__err
	cmp byte ptr cs:[modem_prn_num], 002h
	jnz modem_ensure_ready__ok
	cmp byte ptr cs:[modem_hw_ready], 0FFh
	jz modem_ensure_ready__ok
	call modem_dpc_reserve
	jc modem_ensure_ready__err
	call modem_init_port__hw_reset
modem_ensure_ready__ok:
	clc
	ret
modem_ensure_ready__err:
	mov word ptr cs:[modem_err_code], MODEM_ERR_NOT_INST
	stc
	ret

modem_read_status:
	mov dx, word ptr cs:[modem_port_status]
	in al, dx
	ret

modem_send_flash:
	mov al, byte ptr cs:[modem_port_ctrl_shadow]
	or al, 008h				; sæt flash-bit 3
	mov dx, word ptr cs:[modem_port_ctrl]
	out dx, al
	mov dx, 003E8h				; 1000 ms
	call modem_delay_ms
	mov al, byte ptr cs:[modem_port_ctrl_shadow]
	mov dx, word ptr cs:[modem_port_ctrl]
	out dx, al
	ret

modem_send_pulses:
	mov cl, al
	xor ch, ch
modem_send_pulses__loop:
	push cx
	call modem_set_on_hook
	mov dx, 00040h				; 64 ms on-hook
	call modem_delay_ms
	call modem_set_off_hook
	mov dx, 00020h				; 32 ms off-hook
	call modem_delay_ms
	pop cx
	loop modem_send_pulses__loop
	mov dx, 001D0h				; 464 ms inter-digit pause
	call modem_delay_ms
	ret

modem_set_off_hook:
	mov byte ptr cs:[modem_wr5_mask], 080h	; DTR til
	call modem_apply_isbx_params
	ret

modem_set_on_hook:
	mov byte ptr cs:[modem_wr5_mask], 000h
	mov byte ptr cs:[modem_wr3_mask], 000h
	call modem_apply_isbx_params
	ret

modem_apply_isbx_params:
	mov ax, offset modem_isbx_parm
	push cs
	push ax
	mov ax, 00018h				; INT 28h fn 24 (iSBX351 init)
	int 028h
	add sp, +004h
	ret

modem_write_ctrl_byte:
	mov dx, word ptr cs:[modem_port_data]
	mov al, byte ptr cs:[modem_ctrl_byte]
	out dx, al
	mov al, byte ptr cs:[modem_port_ctrl_shadow]
	or al, 001h				; puls strobe bit 0
	mov dx, word ptr cs:[modem_port_ctrl]
	out dx, al
	xor al, 001h
	out dx, al
	ret

modem_send_dtmf:
	mov dx, word ptr cs:[modem_port_data]
	out dx, al
	mov al, byte ptr cs:[modem_port_ctrl_shadow]
	or al, 002h				; DTMF tone til (bit 1)
	mov dx, word ptr cs:[modem_port_ctrl]
	out dx, al
	mov dx, 00050h				; 80 ms tone
	call modem_delay_ms
	mov al, byte ptr cs:[modem_port_ctrl_shadow]
	and al, 0FDh
	mov dx, word ptr cs:[modem_port_ctrl]
	out dx, al
	mov dx, 00078h				; 120 ms pause
	call modem_delay_ms
	ret

; Vent DX ms via RTM_SVC_SLEEP (8Dh): ticks = DX * fdc_v31_spinup_ticks / 1000.
modem_delay_ms:
	push cx
	mov ax, dx
	mov cl, byte ptr cs:[fdc_v31_spinup_ticks]
	xor ch, ch
	mul cx
	mov cx, 003E8h
	div cx
	mov dx, ax
	mov cl, RTM_SVC_SLEEP
	int 0E0h
	pop cx
	ret

; Vent på svar-tone/carrier (status bit 4 stabil i 1,5 s = 15 * 100 ms).
modem_wait_carrier:
	mov byte ptr cs:[modem_ctrl_byte], 08Fh
	call modem_write_ctrl_byte
modem_wait_carrier__wait_on:
	mov cx, 0000Ah
modem_wait_carrier__poll_on:
	call modem_read_status
	test al, 010h				; carrier til stede?
	jnz modem_wait_carrier__confirm
	mov dx, 00064h
	call modem_delay_ms
	loop modem_wait_carrier__poll_on
	cmp word ptr cs:[modem_timeout_flag], +000h
	jz modem_wait_carrier__wait_on
	mov word ptr cs:[modem_err_code], MODEM_ERR_NO_ANS
	jmp near ptr modem_wait_carrier__err
modem_wait_carrier__confirm:
	mov cx, 0000Fh				; 15 * 100 ms = 1,5 s
modem_wait_carrier__confirm_loop:
	call modem_read_status
	test al, 010h
	jz modem_wait_carrier__lost
	mov dx, 00064h
	call modem_delay_ms
	loop modem_wait_carrier__confirm_loop
	clc
	ret
modem_wait_carrier__lost:
	cmp word ptr cs:[modem_timeout_flag], +000h
	jz modem_wait_carrier__wait_on
	mov word ptr cs:[modem_err_code], MODEM_ERR_UNSTABLE_ANS
modem_wait_carrier__err:
	stc
	ret

modem_dpc_reserve:
	mov dx, PORT_PRN_RESERVE
	mov al, 0FFh
	out dx, al
	in al, dx
	test al, 080h
	jnz modem_dpc_reserve__busy
	clc
	ret
modem_dpc_reserve__busy:
	stc
	ret

modem_dpc_release:
	push dx
	mov dx, PORT_PRN_RELEASE
	out dx, al
	pop dx
	ret

modem_start_timeout:
	mov word ptr cs:[modem_timeout_cnt], dx
	call modem_parse_dec
	jle modem_start_timeout__clear_flag
	mov word ptr cs:[modem_timeout_cnt], ax
modem_start_timeout__clear_flag:
	mov word ptr cs:[modem_timeout_flag], 00000h
	ret

modem_parse_dec:
	mov bx, 00000h
modem_parse_dec__loop:
	call modem_next_char
	cmp al, '0'
	jl modem_parse_dec__done
	cmp al, '9'
	jg modem_parse_dec__done
	sub al, '0'
	xor ah, ah
	xchg ax, bx
	mul word ptr cs:[modem_dec_base]
	add bx, ax
	jmp near ptr modem_parse_dec__loop
modem_parse_dec__done:
	mov ax, bx
	dec word ptr cs:[modem_cmd_ptr]
	db 3Dh, 00h, 00h			; cmp ax, 0 (3-byte form for byte-match)
	ret

; --- Modem-tabeller & tilstandsvariabler (5213h..52B9h) ---
modem_cmd_table:
	db 'L'
	dw modem_cmd_lift_hook
	db 'K'
	dw modem_cmd_wait_dialtone
	db '!'
	dw modem_cmd_flash
	db 'S'
	dw modem_cmd_wait_carrier
	db 'Q'
	dw modem_cmd_quit_hook
	db 'M'
	dw modem_cmd_mode
	db 'T'
	dw modem_cmd_dial_tone
	db 'P'
	dw modem_cmd_dial_pulse
	db 'W'
	dw modem_cmd_wait_sec
	db 'R'
	dw modem_cmd_wait_ring
	db 'A'
	dw modem_cmd_answer
	db '<'
	dw int28_fn_68_modem_cmd__next_cmd
	db '>'
	dw int28_fn_68_modem_cmd__next_cmd
	db 'D'
	dw int28_fn_68_modem_cmd__next_cmd
	db 0FFh
	dw modem_cmd_invalid

modem_mode_table:
	db '0'
	dw modem_cmd_mode__m0_v21_orig
	db '1'
	dw modem_cmd_mode__m1_v21_ans
	db '2'
	dw modem_cmd_mode__m2_v23_1200_75
	db '3'
	dw modem_cmd_mode__m3_v23_75_1200
	db 0FFh
	dw modem_cmd_mode__invalid

modem_dtmf_table:
	db '0',28h, '1',11h, '2',21h, '3',41h, '4',12h, '5',22h, '6',42h, '7',14h
	db '8',24h, '9',44h, 'A',81h, 'B',82h, 'C',84h, 'D',88h, '*',18h, '#',48h
	db '.',00h, 0FFh,00h

modem_pulse_table:
	db '0',0Ah, '1',01h, '2',02h, '3',03h, '4',04h, '5',05h, '6',06h, '7',07h
	db '8',08h, '9',09h, '.',00h, 0FFh,00h

modem_cmd_start         dw 0000h		; Start-offset for kommandostreng
modem_cmd_ptr           dw 0000h		; Aktuel læse-offset i kommandostreng
modem_cmd_seg           dw 0000h		; Segment for kommandostreng (DS)
modem_dial_fn           dw 0000h		; Aktiv ciffer-sendefunktion
modem_dial_tbl          dw 0000h		; Aktiv ciffer-tabel
modem_timeout_cnt       dw 0000h		; Resterende sekunder til timeout
modem_waiting_irq       dw 0000h		; 00FFh mens modem_wait_ring_irq venter
modem_timeout_flag      dw 0000h		; 8000h når timeout er udløbet
modem_dec_base          dw 000Ah		; Konstant 10 til decimal-parsing
modem_active            db 000h			; 1 hvis modem er installeret, ellers 0
modem_wr5_mask          db 000h			; WR5-override (DTR/TxEN/RTS)
modem_wr3_mask          db 000h			; WR3-override (RxEN)
modem_prn_num           db 0FFh			; Skriverport (0, 2 eller 0FFh)
modem_hw_ready          db 000h			; 0FFh hvis hardware er initialiseret/reserveret
modem_rtm_flag          dw 0000h		; RTM-flagnummer (000Ch lokal / 0019h DPC)
modem_err_code          dw 0000h		; Fejlkode (MODEM_ERR_*)
modem_port_data         dw 0000h		; I/O-port for modemdata (0250h / 028Ah)
modem_port_ctrl         dw 0000h		; I/O-port for modemkontrol (0260h / 028Ch)
modem_port_status       dw 0000h		; I/O-port for modemstatus (0260h / 028Ch)
modem_ctrl_byte         db 000h			; Senest skrevne modem-tilstandsbyte
modem_port_ctrl_shadow  db 000h, 000h		; Skyggekopi af kontrolport (+1 padding)
modem_isbx_parm:				; 10-byte ISBX_INIT_PARM til INT 28h fn 24
	db 001h, 000h, 000h			; chan=1, mode=0, xon=0
modem_isbx_rx_baud      db 000h			; +03h Rx baudrate-indeks
modem_isbx_tx_baud      db 000h			; +04h Tx baudrate-indeks
	db 002h					; +05h reg_count=2
	db 003h					; +06h WR3
modem_isbx_wr3_val      db 000h			; +07h WR3 værdi (patchet af fn 24)
	db 005h					; +08h WR5
modem_isbx_wr5_val      db 000h			; +09h WR5 værdi (patchet af fn 24)

; -----------------------------------------------------------------------------
; 3. Polling & Datadrevet 3-Printer Dispatcher (io_poll, io_list, io_listst)
; -----------------------------------------------------------------------------
io_poll:
	call modem_owns_printer_port
	jnc io_poll__busy			; afvis hvis modem ejer porten
	cmp dl, 002h				; DL == 2 -> DPC-printer
	jnz io_poll__check_fdc
	cmp byte ptr cs:[xios_prn_abort_flag], 0FFh
	jz io_poll__ready
	push dx
	mov dx, PORT_PRN_RESERVE
	mov al, 0FFh
	out dx, al
	in al, dx
	and al, 080h
	pop dx
	jnz io_poll__busy
io_poll__ready:
	mov al, 0FFh
	mov bl, al
	jmp near ptr io_poll__ret
io_poll__busy:
	mov al, 000h
	mov bl, al
	jmp near ptr io_poll__ret
io_poll__check_fdc:
	cmp dl, 001h				; DL == 1 -> DPC-FDC
	jnz io_poll__ret
	push dx
	mov dx, PORT_FDC_RESERVE
	mov al, 0FFh
	out dx, al
	in al, dx
	and al, 080h
	pop dx
	jnz io_poll__fdc_busy
	mov al, 0FFh
	mov bl, al
	jmp near ptr io_poll__ret
io_poll__fdc_busy:
	mov al, 000h
	mov bl, al
io_poll__ret:
	ret

; DRI XIOS IO_LIST: udskriv tegn CL til printer DL (via PRN_DESC-tabel).
io_list:
	mov bl, dl
	xor bh, bh
	shl bx, 1
	mov bx, word ptr cs:[bx + prn_desc_table]
	cmp dl, 002h
	jnz io_list__check_ready
	cmp byte ptr cs:[xios_prn_abort_flag], 0FFh
	jnz io_list__check_ready
	mov [bx].PRN_DESC.abort_timer, 00Ah	; undertryk fejl i 10 s ved DPC-abort
	ret
io_list__check_ready:
	push cx
	push bx
	call [bx].PRN_DESC.status_fn
	pop bx
	pop cx
	or ax, ax
	jz io_list__not_ready
	jmp [bx].PRN_DESC.out_fn		; klar -> kald printerens output-handler
io_list__not_ready:
	cmp [bx].PRN_DESC.abort_timer, 000h
	jz io_list__prompt
	mov [bx].PRN_DESC.abort_timer, 00Ah	; kassér tegn mens abort_timer kører
	ret
io_list__prompt:
	push cx
	push bx
	mov si, word ptr cs:[sysdat_rlr]
	mov es, [si].PROC_DESC.uda
	mov si, offset boot_msg_printer_retry	; "1=gentag, 2=ignorer"
	call con_puts
	pop bx
	pop cx
	cmp al, '1'
	jz io_list__check_ready
	cmp al, '2'
	jnz io_list__check_ready
	mov [bx].PRN_DESC.abort_timer, 00Ah	; ignorer i 10 sekunder
	ret

; Output-handler for printer 1 (iSBX351 seriel).
prn_serial_out:
	mov [bx].PRN_DESC.abort_timer, 000h
	mov dl, byte ptr [bx].PRN_DESC.port_data
	jmp near ptr sio_tx_enqueue_char

; Fælles parallel Centronics output-handler (lokal printer 0 og DPC-printer 2).
prn_parallel_out:
	mov [bx].PRN_DESC.abort_timer, 000h
	mov al, cl
	mov dx, [bx].PRN_DESC.port_data
	out dx, al				; skriv tegn til dataport
	mov al, 089h
	mov dx, [bx].PRN_DESC.port_ctrl
	out dx, al				; strobe høj
	mov al, 088h
	out dx, al				; strobe lav
	mov cx, 00003h
prn_parallel_out__strobe_delay:
	loop prn_parallel_out__strobe_delay
	mov al, 008h
	out dx, al				; aktivér ACK-interrupt
	mov dx, [bx].PRN_DESC.rtm_flag_num
	cmp dx, +019h				; DPC-printer?
	jnz prn_parallel_out__wait
	mov byte ptr cs:[xios_prn_busy_flag], 0FFh
prn_parallel_out__wait:
	call rtm_timer_wait			; vent på ACK-ISR
	ret

; DRI XIOS IO_LISTST: returnér 0FFFFh hvis printer DL er klar, ellers 0.
io_listst:
	call modem_owns_printer_port
	jc io_listst__dispatch			; afvis hvis modem ejer porten
	xor ax, ax
	ret
io_listst__dispatch:
	mov bl, dl
	xor bh, bh
	shl bx, 1
	mov bx, word ptr cs:[bx + prn_desc_table]
	cmp dl, 002h
	jnz io_listst__call_status
	cmp byte ptr cs:[xios_prn_abort_flag], 000h
	jz io_listst__call_status
	mov [bx].PRN_DESC.abort_timer, 00Ah
	jmp near ptr prn_parallel_status_check__not_ready
io_listst__call_status:
	jmp [bx].PRN_DESC.status_fn

; Status-handler for printer 1 (iSBX351 seriel).
prn_serial_status:
	mov dl, byte ptr [bx].PRN_DESC.port_data
	jmp near ptr con_status_poll

; Status-handler for printer 0 (lokal Centronics).
prn_local_status:
	mov dl, 000h
	call modem_owns_printer_port
	jc prn_parallel_status_check
	xor ax, ax
	ret

prn_parallel_status_check:
	mov dx, [bx].PRN_DESC.port_ctrl
	in al, dx
	test al, 010h				; fejl/offline bit 4?
	jnz prn_parallel_status_check__not_ready
	test al, 008h				; klar bit 3?
	jz prn_parallel_status_check__not_ready
	mov ax, 0FFFFh
	ret
prn_parallel_status_check__not_ready:
	xor ax, ax
	ret

; Status-handler for printer 2 (ekstern DPC Centronics).
prn_dpc_status:
	mov dl, 002h
	call modem_owns_printer_port
	jc prn_dpc_status__reserve
	xor ax, ax
	ret
prn_dpc_status__reserve:
	push bx
	cmp byte ptr cs:[xios_prn_reserve_flag], 0FFh
	jz prn_dpc_status__check
	mov byte ptr cs:[xios_prn_pending_flag], 0FFh
	call dpc_reserve_printer_internal
	cmp byte ptr cs:[xios_prn_abort_flag], 000h
	jz prn_dpc_status__check
	pop bx
	xor ax, ax
	mov [bx].PRN_DESC.abort_timer, 00Ah
	ret
prn_dpc_status__check:
	call prn_dpc_reload_timer
	pop bx
	jmp near ptr prn_parallel_status_check

; Output-handler for printer 2 (ekstern DPC Centronics).
prn_dpc_out:
	push bx
	cli
	cmp byte ptr cs:[xios_prn_reserve_flag], 0FFh
	mov byte ptr cs:[xios_prn_reserve_timer], 064h	; 100 s under udskrift
	sti
	jz prn_dpc_out__write
	push cx
	call dpc_reserve_printer_internal
	pop cx
	cmp byte ptr cs:[xios_prn_abort_flag], 000h
	jz prn_dpc_out__write
	pop bx
	xor ax, ax
	mov [bx].PRN_DESC.abort_timer, 00Ah
	ret
prn_dpc_out__write:
	pop bx
	call prn_parallel_out
	push bx
	call prn_dpc_reload_timer
	pop bx
	ret

prn_dpc_reload_timer:
	cli
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.floppy_timeout
	cmp al, 00Ah
	jnc prn_dpc_reload_timer__store
	mov al, 00Ah
prn_dpc_reload_timer__store:
	mov cs:[xios_prn_reserve_timer], al
	pop ds
	sti
	ret

con_status_poll:
	mov dx, PORT_ISBX_MCS0_02
	in al, dx
	test al, USART8251_ST_DSR		; 8251A DSR = klar
	mov ax, 0FFFFh
	jnz con_status_poll__ret
	inc ax
con_status_poll__ret:
	ret

; Lokal Centronics ACK ISR.
prn_strobe_isr:
	call xios_switch_to_priv_stack
	mov bx, offset prn_desc_local
	jmp short prn_strobe_isr__common

; DPC-printer ACK ISR (bevarer historisk navn xios_crt_isr fra v2.x).
xios_crt_isr:
	call xios_switch_to_priv_stack
	mov bx, offset prn_desc_dpc
	mov byte ptr cs:[xios_prn_busy_flag], 000h
	mov byte ptr cs:[xios_prn_reserve_timer], 00Ah
prn_strobe_isr__common:
	mov al, 080h
	mov dx, [bx].PRN_DESC.port_ctrl
	out dx, al				; nulstil ACK-interrupt
	call eoi_helper
	mov dx, [bx].PRN_DESC.rtm_flag_num
	call rtm_set_flag			; væk ventende printer-proces
	jmp near ptr xios_isr_exit_dispatch

; --- Printer-deskriptortabel (5492h..54B3h) ---
prn_desc_table:
	dw prn_desc_local
	dw prn_desc_serial
	dw prn_desc_dpc
prn_desc_local:
	dw prn_parallel_out
	db 000h
	dw prn_local_status
	dw PORT_PRN_DATA, PORT_PRN_CTRL, 000Ch
prn_desc_serial:
	dw prn_serial_out
	db 000h
	dw prn_serial_status
	db 005h
prn_desc_dpc:
	dw prn_dpc_out
	db 000h
	dw prn_dpc_status
	dw PORT_DPC_PRN_DATA, PORT_DPC_PRN_CTRL, 0019h

xios_serial_isr EQU sio_rx_isr
xios_timer_isr EQU sio_tx_isr
