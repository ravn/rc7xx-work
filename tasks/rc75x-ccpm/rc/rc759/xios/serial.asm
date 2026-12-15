; =============================================================================
; RC759 Piccoline XIOS — Modul SERIAL: Seriel I/O (SIO/AUX), Netværksprinter & Centronics/DPC
; =============================================================================

IF HAS_V31_EXT
	INCLUDE serial_v31.asm
ELSE
; DRI XIOS fn (IO_AUXIN): returner EOF (1Ah) for standard AUX.
io_auxin:
	mov al, 1Ah					; return 0x1A; /* EOF */
	ret

; DRI XIOS fn (IO_AUXOUT): stub (no-op).
io_auxout:
	ret

; Læs tegn fra udvidet konsol/AUX-enhed DL (SIO eller NetConI-kø).
io_auxout_loop:
	cmp dl, cs:[xt_nccbs]				; if (dl >= xt_nccbs)
	jb io_auxout_loop__aux_output_wait
	mov al, 1Ah					;   return 0x1A;
	ret

io_auxout_loop__aux_output_wait:
	mov bl, dl					; bx = dl - 4;
	sub bl, 4
	xor bh, bh
	shl bx, 1
	call word ptr cs:[bx + xios_aux_jump_table]	; return xios_aux_jump_table[bx]();
	ret

xios_aux_jump_table     dw sio_auxin_read_char
		dw sio_auxin_read_char
		dw net_auxin_ret
		dw net_auxin_ret
xios_aux_state_word     dw net_auxin_init
; Vedhæft til NetConI MX-kø første gang; skift derefter til net_auxin_poll.
net_auxin_init:
		push bx
	push cx
	mov dx, offset net_auxin_queue_desc
	mov cl, RTM_SVC_MX_ATTACH
	call rtm_process_svc_call			; ax = rtm_svc(MX_ATTACH, &net_auxin_queue_desc);
	pop cx
	pop bx
	test ax, ax					; if (ax != 0) {
	je net_auxin_init__aux_fn_poll
	mov cs:[xios_aux_state_word], offset net_auxin_ret	;   xios_aux_state_word = net_auxin_ret;
	ret						;   return; }

net_auxin_init__aux_fn_poll:
	mov cs:[xios_aux_state_word], offset net_auxin_poll	; xios_aux_state_word = net_auxin_poll;
; Hent næste tegn fra NetConI-køen via RTM_SVC_MX_REQUEST (flush net-printer først).
net_auxin_poll:
	cmp cs:[net_prn_buf_len], 0			; if (net_prn_buf_len != 0)
	je net_auxin_poll__aux_fn_exit
	call printer_wait_completion			;   printer_wait_completion();

net_auxin_poll__aux_fn_exit:
	mov cl, RTM_SVC_MX_REQUEST
	mov dx, offset net_auxin_queue_desc
	call rtm_process_svc_call			; rtm_svc(MX_REQUEST, &net_auxin_queue_desc);
	mov al, byte ptr cs:[net_auxin_char_buf]	; return net_auxin_char_buf;
	ret

net_auxin_char_buf      dw 0000h			; Modtaget tegn / status

; CCP/M-86 Queue Control Block (QCB) for netværks-konsol input (NetConI)
net_auxin_queue_desc:
	dw 0000h, 0000h, 0000h				; CCP/M-86 Queue Control Block (16 bytes) ; Q_LINK, Q_NET, Q_FLAGS
	dw net_auxin_char_buf				; Q_BUF_PTR
	db "NetConI "					; Q_NAME (8 bytes)
net_auxin_ret:
		ret

; I dette og de efterfølgende SIO ISR-funktioner peger BX på en SIO_CHAN (kanal A eller B).
sio_auxin_read_char:
	cli
	call sio_check_rx_status			; if (!rx_ready()) {
	jne sio_auxin_read_char__aux_ret_check
	push bx
	or [bx].SIO_CHAN.rx_flags, 4			;   bx->rx_flags |= RX_WAIT
	mov dx, [bx].SIO_CHAN.rx_flag_num
	call rtm_timer_wait				;   rtm_timer_wait(bx->rx_flag_num);
	pop bx						; }

sio_auxin_read_char__aux_ret_check:
	mov ax, [bx].SIO_CHAN.rx_buf_size
	sub ax, word ptr 0Ah
	cmp [bx].SIO_CHAN.rx_free, ax			; if (rx_free == rx_buf_size - 10
	jne sio_auxin_read_char__aux_ret_done
	cmp [bx].SIO_CHAN.xon_xoff_mode, 1		;     && bx->xon_xoff_mode == 1) {
	jne sio_auxin_read_char__aux_ret_done
	or [bx].SIO_CHAN.tx_flags, 20h			;   bx->tx_flags |= SEND_XON;
	test [bx].SIO_CHAN.tx_flags, 1			;   if (tx_ready)
	je sio_auxin_read_char__aux_ret_done
	call sio_tx_byte_from_buffer			;     sio_tx_byte_from_buffer(); }

sio_auxin_read_char__aux_ret_done:
	mov si, [bx].SIO_CHAN.rx_head			; si = bx->rx_head
	push es
	mov es, [bx].SIO_CHAN.rx_buf_seg
	mov al, es:[si]					; al = rx_buf[si]
	pop es
	mov ah, 0
	inc [bx].SIO_CHAN.rx_head			; bx->rx_head = (rx_head + 1)
	mov dx, [bx].SIO_CHAN.rx_buf_size
	dec dx						;   & (bx->rx_buf_size - 1)
	and [bx].SIO_CHAN.rx_head, dx
	inc [bx].SIO_CHAN.rx_free			; bx->rx_free++
	sti
	ret

; Test om SIO-modtagebuffer for enhed DL indeholder data (NZ = tegn klar).
sio_check_rx_status:
	cmp dl, 8					; if (dl == 8) return;
	je sio_check_rx_status__ret
	call sio_get_channel_b_struct			; bx = &sio_chan_a_ctrl_block;
	mov ax, [bx].SIO_CHAN.rx_buf_size
	cmp [bx].SIO_CHAN.rx_free, ax			; ax = (bx->rx_free == bx->rx_buf_size) ? 0 : 0xFF;
	mov ax, 0
	je sio_check_rx_status__done
	mov ax, 0FFh

sio_check_rx_status__done:
	or ax, ax					; set ZF; return ax;
	ret

sio_check_rx_status__ret:
	ret
	dec ax
	ret

; Rut konsol-output til udvidet AUX/netværksprinter for enhed DL.
io_conout_aux_route:
	cmp dl, cs:[xt_nccbs]				; if (dl >= xt_nccbs) return;
	jb io_conout_aux_route__aux_route_wait
	ret

io_conout_aux_route__aux_route_wait:
	mov bl, dl					; bx = dl - 4;
	sub bl, 4
	xor bh, bh
	shl bx, 1
	call word ptr cs:[bx + net_prn_jump_table]	; net_prn_jump_table[bx]();
	ret

net_prn_jump_table      dw xios_prn_isr
		dw xios_prn_isr
		dw net_prn_ret
		dw net_prn_ret
xios_prn_state_word     dw net_prn_init
net_prn_ret:
		ret

; Vedhæft til NetConO MX-kø første gang; skift derefter til net_prn_write_char.
net_prn_init:
		push bx
		push cx
	mov dx, offset net_prn_queue_desc
	mov cl, RTM_SVC_MX_ATTACH
	call rtm_process_svc_call			; ax = rtm_svc(MX_ATTACH, &net_prn_queue_desc);
	pop cx
	pop bx
	test ax, ax					; if (ax != 0) {
	je net_prn_init__prn_fn_wait
	mov cs:[xios_prn_state_word], offset net_prn_ret	;   xios_prn_state_word = net_prn_ret;
	ret						;   return; }

net_prn_init__prn_fn_wait:
	mov cs:[xios_prn_state_word], offset net_prn_write_char	; xios_prn_state_word = net_prn_write_char;
; Bufferér tegn CL i netværksprinter-linjebuffer; flush ved CR eller 127 tegn.
net_prn_write_char:
	mov bl, cs:[net_prn_buf_len]
	xor bh, bh
	mov cs:[bx + net_prn_line_buf], cl		; net_prn_line_buf[net_prn_buf_len++] = cl;
	inc bx
	mov cs:[net_prn_buf_len], bl
	cmp cl, 0Dh					; if (cl == '\r' || bx == 127)
	je printer_wait_completion
	cmp bx, 7Fh
	je printer_wait_completion			;   printer_wait_completion();
	ret

; Frigiv NetConO MX-kø og nulstil linjebufferlængde.
printer_wait_completion:
	mov dx, offset net_prn_queue_desc
	mov cl, RTM_SVC_MX_RELEASE
	call rtm_process_svc_call			; rtm_svc(MX_RELEASE, &net_prn_queue_desc);
	mov cs:[net_prn_buf_len], 0			; net_prn_buf_len = 0;
	ret

net_prn_buf_len         db 00h				; Antal tegn i netværksprinter-linjebuffer
net_prn_line_buf        db 127 dup (0)			; Linjebuffer for netværksprinter output (op til 127 tegn)

; CCP/M-86 Queue Control Block (QCB) for netværks-konsol output (NetConO)
net_prn_queue_desc:
	dw 0000h, 0000h, 0000h				; CCP/M-86 Queue Control Block (16 bytes) ; Q_LINK, Q_NET, Q_FLAGS
	dw net_prn_buf_len				; Q_BUF_PTR
	db "NetConO "					; Q_NAME (8 bytes)

; Send tegn CL til SIO-sendebuffer med valgfri XON/XOFF-flowkontrol og vent hvis fuld.
xios_prn_isr:
	call sio_get_channel_b_struct			; bx = &sio_chan_a_ctrl_block
	pushf
	cli
	cmp [bx].SIO_CHAN.tx_free, 0			; if (bx->tx_free == 0) {
	jne xios_prn_isr__prn_isr_eoi
	push bx
	push cx
	or [bx].SIO_CHAN.tx_flags, 4			;   bx->tx_flags |= TX_WAIT
	mov dx, [bx].SIO_CHAN.tx_flag_num
	call rtm_timer_wait				;   rtm_timer_wait(bx->tx_flag_num);
	pop cx
	pop bx						; }

xios_prn_isr__prn_isr_eoi:
	mov si, [bx].SIO_CHAN.tx_tail			; si = bx->tx_tail
	push es
	mov es, [bx].SIO_CHAN.tx_buf_seg
	mov es:[si], cl					; tx_buf[si] = cl
	pop es
	inc [bx].SIO_CHAN.tx_tail			; bx->tx_tail = (tx_tail + 1)
	mov ax, [bx].SIO_CHAN.tx_buf_size
	dec ax						;   & (bx->tx_buf_size - 1)
	and [bx].SIO_CHAN.tx_tail, ax
	dec [bx].SIO_CHAN.tx_free			; bx->tx_free--
	test [bx].SIO_CHAN.tx_flags, 1			; if (bx->tx_flags & TX_READY)
	je xios_prn_isr__prn_isr_done
	call sio_tx_byte_from_buffer			;   sio_tx_byte_from_buffer();

xios_prn_isr__prn_isr_done:
	popf
	ret

int28_fn_25_reserved    db 2Eh, 3Ah, 16h		; ; 0A9FE  .:.

int28_fn_25_reserved__reserved_fn_exit:
	adc cl, [si]
	jae int28_fn_25_reserved__ret
	mov bl, dl					; if (dl - 4 >= 2) return;
	sub bl, 4
	xor bh, bh
	cmp bx, 2
	jb int28_fn_25_reserved__timer_hook_check
int28_fn_25_reserved__ret:
	ret

int28_fn_25_reserved__timer_hook_check:
	call sio_get_channel_b_struct			; bx = &sio_chan_a_ctrl_block;
	pushf
	cli
	mov [bx].SIO_CHAN.tx_imm_char, cl		; bx->tx_imm_char = cl;
	or [bx].SIO_CHAN.tx_flags, 8			; bx->tx_flags |= TX_IMM;
	test [bx].SIO_CHAN.tx_flags, 1			; if (bx->tx_flags & TX_READY)
	je int28_fn_25_reserved__timer_hook_done
	call sio_tx_byte_from_buffer			;   sio_tx_byte_from_buffer();

int28_fn_25_reserved__timer_hook_done:
	mov dx, [bx].SIO_CHAN.ctrl_flag_num
	call rtm_timer_wait				; rtm_timer_wait(bx->ctrl_flag_num);
	popf
	ret
	call xios_switch_to_priv_stack			; /* kanal B Tx-timer ISR indgang */
	mov bx, offset sio_chan_b_ctrl_block		; bx = &sio_chan_b_ctrl_block;
	jmp short xios_timer_isr_poll

; SIO Tx-timer ISR (kanal A / kanal B): send næste byte fra ringbuffer.
xios_timer_isr:
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_a_ctrl_block		; bx = &sio_chan_a_ctrl_block;

xios_timer_isr_poll:
	mov dx, [bx].SIO_CHAN.port_ctrl
	call pic_send_eoi_command			; pic_send_eoi();
	call sio_tx_byte_from_buffer			; sio_tx_byte_from_buffer();
	cmp [bx].SIO_CHAN.tx_free, 0			; if (bx->tx_free != 0
	je xios_timer_isr_poll__timer_isr_done
	test [bx].SIO_CHAN.tx_flags, 4			;     && (bx->tx_flags & TX_WAIT)) {
	je xios_timer_isr_poll__timer_isr_done
	and [bx].SIO_CHAN.tx_flags, 0FBh		;   bx->tx_flags &= ~TX_WAIT;
	mov dx, [bx].SIO_CHAN.tx_flag_num
	call rtm_set_flag				;   rtm_set_flag(bx->tx_flag_num);
	jmp near ptr xios_isr_exit_dispatch		;   dispatch(); }

xios_timer_isr_poll__timer_isr_done:
	jmp near ptr xios_isr_exit_iret			; iret;

; Send næste byte fra SIO-ringbuffer eller ventende flowkontrol (XOFF/XON/single-char).
sio_tx_byte_from_buffer:
	test [bx].SIO_CHAN.tx_flags, 8			; if (bx->tx_flags & TX_IMM) {
	je sio_tx_byte_from_buffer__sio_tx_check_empty
	mov al, [bx].SIO_CHAN.tx_imm_char
	call sio_write_tx_data_reg			;   out(port_data, bx->tx_imm_char);
	and [bx].SIO_CHAN.tx_flags, 0F7h		;   bx->tx_flags &= ~TX_IMM;
	push bx
	mov dx, [bx].SIO_CHAN.ctrl_flag_num
	call rtm_set_flag				;   rtm_set_flag(bx->ctrl_flag_num);
	pop bx
	ret						; }

sio_tx_byte_from_buffer__sio_tx_check_empty:
	test [bx].SIO_CHAN.tx_flags, 10h		; if (bx->tx_flags & SEND_XOFF) {
	je sio_tx_byte_from_buffer__sio_tx_load_next
	mov al, 13h					;   out(port_data, XOFF);
	call sio_write_tx_data_reg
	and [bx].SIO_CHAN.tx_flags, 0EFh		;   bx->tx_flags &= ~SEND_XOFF;
	ret						; }

sio_tx_byte_from_buffer__sio_tx_load_next:
	test [bx].SIO_CHAN.tx_flags, 20h		; if (bx->tx_flags & SEND_XON) {
	je sio_tx_byte_from_buffer__sio_tx_update_ptrs
	mov al, 11h					;   out(port_data, XON);
	call sio_write_tx_data_reg
	and [bx].SIO_CHAN.tx_flags, 0DFh		;   bx->tx_flags &= ~SEND_XON;
	ret						; }

sio_tx_byte_from_buffer__sio_tx_update_ptrs:
	test [bx].SIO_CHAN.tx_flags, 2			; if (bx->tx_flags & XOFF_HELD) {
	je sio_tx_byte_from_buffer__sio_tx_advance_tail
	or [bx].SIO_CHAN.tx_flags, 1			;   bx->tx_flags |= TX_READY;
	ret						; }

sio_tx_byte_from_buffer__sio_tx_advance_tail:
	mov ax, [bx].SIO_CHAN.tx_free
	cmp ax, [bx].SIO_CHAN.tx_buf_size		; if (tx_free == tx_buf_size) {
	jne sio_tx_byte_from_buffer__sio_tx_done
	or [bx].SIO_CHAN.tx_flags, 1			;   bx->tx_flags |= TX_READY; (tom)
	ret						; }

sio_tx_byte_from_buffer__sio_tx_done:
	mov si, [bx].SIO_CHAN.tx_head
	push es
	mov es, [bx].SIO_CHAN.tx_buf_seg
	mov al, es:[si]					; al = tx_buf[bx->tx_head]
	pop es
	inc [bx].SIO_CHAN.tx_head			; bx->tx_head = (tx_head + 1)
	mov dx, [bx].SIO_CHAN.tx_buf_size
	dec dx						;   & (bx->tx_buf_size - 1)
	and [bx].SIO_CHAN.tx_head, dx
	inc [bx].SIO_CHAN.tx_free			; bx->tx_free++
	call sio_write_tx_data_reg			; out(port_data, al)
	ret

; Skriv AL til SIO-dataregister (port i SIO_CHAN.port_data) og ryd Tx-ready-flag.
sio_write_tx_data_reg:
	mov dx, [bx].SIO_CHAN.port_data
	out dx, al					; outb(bx->port_data, al);
	and [bx].SIO_CHAN.tx_flags, 0FEh		; bx->tx_flags &= ~TX_READY;
	ret
	call xios_switch_to_priv_stack			; /* kanal B ext/status ISR */
	mov bx, offset sio_chan_b_ctrl_block		; bx = &sio_chan_b_ctrl_block;
	jmp near ptr sio_write_tx_data_reg__sio_write_loop
	call xios_switch_to_priv_stack			; /* kanal A ext/status ISR */
	mov bx, offset sio_chan_a_ctrl_block		; bx = &sio_chan_a_ctrl_block;

sio_write_tx_data_reg__sio_write_loop:
	mov dx, [bx].SIO_CHAN.port_status
	in al, dx					; bx->ext_status = inb(bx->port_status);
	mov [bx].SIO_CHAN.ext_status, al
	mov al, 10h					; outb(bx->port_status, 0x10); /* reset ext/status IRQ */
	out dx, al

sio_write_tx_done:
	call pic_send_eoi_command			; pic_send_eoi();
	jmp near ptr xios_isr_exit_iret			; iret;
	call xios_switch_to_priv_stack			; /* kanal B Rx ISR */
	mov bx, offset sio_chan_b_ctrl_block		; bx = &sio_chan_b_ctrl_block;
	jmp near ptr xios_sio_isr_rx_check

; SIO Rx ISR (kanal A / kanal B): læs modtaget byte og gem i ringbuffer.
xios_serial_isr:
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_a_ctrl_block

xios_sio_isr_rx_check:
	mov dx, [bx].SIO_CHAN.port_data
	in al, dx					; al = in(bx->port_data)
	push ax
	call pic_send_eoi_command
	pop ax
	cmp [bx].SIO_CHAN.xon_xoff_mode, 1		; if (bx->xon_xoff_mode == 1) {
	jne xios_sio_isr_rx_check__sio_isr_rx_signal
	push ax
	and ax, word ptr 7Fh
	cmp al, 13h					;   if ((al & 0x7F) == XOFF) {
	pop ax
	jne xios_sio_isr_rx_check__sio_isr_rx_store
	or [bx].SIO_CHAN.tx_flags, 2			;     bx->tx_flags |= XOFF_HELD; return; }

xios_sio_isr_rx_check__sio_isr_rx_read:
	jmp near ptr xios_isr_exit_iret

xios_sio_isr_rx_check__sio_isr_rx_store:
	cmp al, 11h					;   if (al == XON) {
	jne xios_sio_isr_rx_check__sio_isr_rx_advance
	test [bx].SIO_CHAN.tx_flags, 2			;     if (XOFF_HELD) {
	je xios_sio_isr_rx_check__sio_isr_rx_read
	and [bx].SIO_CHAN.tx_flags, 0FDh		;       tx_flags &= ~XOFF_HELD;
	test [bx].SIO_CHAN.tx_flags, 1			;       if (TX_READY) sio_tx_byte_from_buffer();
	je xios_sio_isr_rx_check__sio_isr_rx_read
	call sio_tx_byte_from_buffer
	jmp short xios_sio_isr_rx_check__sio_isr_rx_read	;     } return; }

xios_sio_isr_rx_check__sio_isr_rx_advance:
	cmp [bx].SIO_CHAN.rx_free, 21h			;   if (rx_free == 0x21) { /* høj vandstand */
	jne xios_sio_isr_rx_check__sio_isr_rx_signal
	or [bx].SIO_CHAN.tx_flags, 10h			;     tx_flags |= SEND_XOFF;
	test [bx].SIO_CHAN.tx_flags, 1			;     if (TX_READY) {
	je xios_sio_isr_rx_check__sio_isr_rx_signal
	push ax
	push dx
	mov dx, PORT_ISBX_MCS0_02

xios_sio_isr_rx_check__sio_isr_rx_poll:
	in al, dx					;       while (!(in(0x02) & 1)) ;
	and al, 1
	je xios_sio_isr_rx_check__sio_isr_rx_poll
	pop dx
	call sio_tx_byte_from_buffer			;       sio_tx_byte_from_buffer();
	pop ax						;     } } }

xios_sio_isr_rx_check__sio_isr_rx_signal:
	cmp [bx].SIO_CHAN.rx_free, 0			; if (bx->rx_free == 0) { /* overrun */
	ja xios_sio_isr_rx_check__sio_isr_done
	inc cs:[crt_timer_flag]				;   crt_timer_flag++; return;
	jmp short xios_sio_isr_rx_check__sio_isr_rx_read	; }

xios_sio_isr_rx_check__sio_isr_done:
	mov si, [bx].SIO_CHAN.rx_tail			; rx_buf[bx->rx_tail] = al
	push es
	mov es, [bx].SIO_CHAN.rx_buf_seg
	mov es:[si], al
	pop es
	inc [bx].SIO_CHAN.rx_tail			; bx->rx_tail = (rx_tail + 1)
	mov ax, [bx].SIO_CHAN.rx_buf_size
	dec ax						;   & (bx->rx_buf_size - 1)
	and [bx].SIO_CHAN.rx_tail, ax
	dec [bx].SIO_CHAN.rx_free			; bx->rx_free--
	test [bx].SIO_CHAN.rx_flags, 4			; if (bx->rx_flags & RX_WAIT) {
	je xios_sio_isr_rx_check__sio_isr_rx_read
	mov dx, [bx].SIO_CHAN.rx_flag_num
	push bx
	call rtm_set_flag				;   rtm_set_flag(bx->rx_flag_num);
	pop bx
	and [bx].SIO_CHAN.rx_flags, 0FBh		;   bx->rx_flags &= ~RX_WAIT;
	jmp near ptr xios_isr_exit_dispatch		;   dispatch(); }
	call xios_switch_to_priv_stack			; /* kanal B special Rx condition ISR */
	mov bx, offset sio_chan_b_ctrl_block		; bx = &sio_chan_b_ctrl_block;
	jmp near ptr xios_sio_isr_rx_check__sio_rx_ret_stub
	call xios_switch_to_priv_stack			; /* kanal A special Rx condition ISR */
	mov bx, offset sio_chan_a_ctrl_block		; bx = &sio_chan_a_ctrl_block;

xios_sio_isr_rx_check__sio_rx_ret_stub:
	mov dx, [bx].SIO_CHAN.port_ctrl
	mov al, 1					; outb(bx->port_ctrl, 1); /* vælg RR1 */
	out dx, al
	in al, dx					; bx->rx_err_status = inb(bx->port_ctrl);
	mov [bx].SIO_CHAN.rx_err_status, al
	mov al, 30h					; outb(bx->port_ctrl, 0x30); /* error reset */
	out dx, al
	jmp near ptr sio_write_tx_done

; Send non-specific EOI til 80186 PCB interrupt controller.
pic_send_eoi_command:
	mov dx, PORT_PCB_EOI
	mov ax, PCB_EOI_NONSPEC
	out dx, ax					; outw(PORT_PCB_EOI, PCB_EOI_NONSPEC);
	ret

; Returner kanal A's SIO-kontrolblok i BX (og kanal-ID DX=2).
sio_get_channel_b_struct:
	mov dx, 2
	mov bx, offset sio_chan_a_ctrl_block
	ret

; INT 28h fn 18 (reserveret): sæt SIO-tilstandsbyte SIO_CHAN.xon_xoff_mode = DL.
int28_fn_18_reserved:
	mov bx, offset sio_chan_a_ctrl_block
	mov [bx].SIO_CHAN.xon_xoff_mode, dl
	ret
		dw sio_chan_b_ctrl_block
		dw sio_chan_a_ctrl_block
sio_chan_b_ctrl_block SIO_CHAN <0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 000Dh, 000Eh, 0011h, 01h, 01h, 0, 0, 0, 0, 7Fh, 14h, 00h, 02FEh, 0300h, 0300h>
sio_chan_a_ctrl_block SIO_CHAN <0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 000Dh, 000Eh, 0011h, 01h, 01h, 0, 0, 0, 0, 7Fh, 14h, 00h, 0300h, 0302h, 0302h>
; DRI XIOS fn (IO_POLL): tjek hardware-reservation for enhed DL=1 (FDC) eller DL=2 (printer).
io_poll:
	cmp dl, 2					; if (dl == 2) { /* printer reservation */
	jne floppy_ack_done
	push dx

floppy_ack:
	mov dx, PORT_PRN_RESERVE
	mov al, 0FFh					;   outb(PORT_PRN_RESERVE, 0xFF);
	out dx, al
	in al, dx					;   if (!(inb(PORT_PRN_RESERVE) & 0x80))
	and al, 80h
	pop dx
	jne floppy_ack__floppy_ack_wait
	mov al, 0FFh					;     return 0xFF;
	mov bl, al
	jmp near ptr floppy_ack_ret

floppy_ack__floppy_ack_wait:
	mov al, 0					;   return 0; }
	mov bl, al
	jmp near ptr floppy_ack_ret

floppy_ack_done:
	cmp dl, 1					; if (dl == 1) { /* FDC reservation */
	jne floppy_ack_ret
	push dx
	mov dx, PORT_FDC_RESERVE
	mov al, 0FFh					;   outb(PORT_FDC_RESERVE, 0xFF);
	out dx, al
	in al, dx					;   if (!(inb(PORT_FDC_RESERVE) & 0x80))
	and al, 80h
	pop dx
	jne floppy_ack_done__floppy_ack_signal
	mov al, 0FFh					;     return 0xFF;
	mov bl, al
	jmp near ptr floppy_ack_ret

floppy_ack_done__floppy_ack_signal:
	mov al, 0					;   return 0; }
	mov bl, al

floppy_ack_ret:
	ret




; DRI XIOS fn (IO_LIST): send tegn CL til printer DL (0=Centronics, 1=iSBX, 2=DPC); spørg ved fejl.
io_list:
	push cx
	push dx
	call io_listst					; if (!io_listst(dl)) {
	pop dx
	pop cx
	or ax, ax
	jne io_list__list_out_done
	push ds
	push es
	push cx
	push dx
	push cs
	pop ds
	mov si, cs:[sysdat_rlr]
	mov es, [si].PROC_DESC.uda
	mov si, offset boot_msg_printer_retry
	call con_puts					;   al = prompt("1:Retry 2:Ready 3:Cancel");
	pop dx
	pop cx
	pop es
	pop ds
	cmp al, '1'					;   if (al == '1') continue;
	je io_list
	cmp al, '2'					;   if (al == '2') {
	jne io_list__list_out_poll
	push ds
	push es
	push cs
	pop ds
	mov bx, cs:[sysdat_rlr]
	mov es, [bx].PROC_DESC.uda
	mov cx, RTM_SVC_PROC_READY
	call rtm_process_svc_call			;     rtm_svc(PROC_READY); return;
	pop es
	pop ds
	ret						;   }

io_list__list_out_poll:
	cmp al, '3'					;   if (al != '3') continue;
	jne io_list
	ret						;   return; }

io_list__list_out_done:
	cmp dl, 0					; if (dl == 0) goto prn_centronics_out;
	je prn_centronics_out
	cmp dl, 2					; if (dl != 2) goto prn_dpc_done;
	jne prn_dpc_done
	cli
	cmp cs:[xios_prn_reserve_flag], 0FFh
	mov cs:[xios_prn_reserve_timer], 0Ah		; genindlæs DPC-reserve timeout (10 s)
	sti
	je prn_dpc_out					; if (!xios_prn_reserve_flag)
	push cx
	call dpc_reserve_printer			;   dpc_reserve_printer();
	pop cx

; -----------------------------------------------------------------------------
; Ekstern DPC Parallel Printer Output
; Skriver tegn i CL til PORT_DPC_PRN_DATA (0x28A) og pulser STROBE via PORT_DPC_PRN_CTRL.
; Reference: Piccoline Programmer's Guide v2, §6 Printer (p. 72+)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=82
; -----------------------------------------------------------------------------
prn_dpc_out:
IF XIOS_VER GE 230
	mov dx, PORT_DPC_PRN_CTRL
	mov al, 8					; outb(PORT_DPC_PRN_CTRL, 0x08); /* aktiver IRQ */
	out dx, al
	mov dx, 19h
	push cx
	call rtm_timer_wait				; rtm_timer_wait(0x19);
	pop cx
	mov al, cl
	mov dx, PORT_DPC_PRN_DATA
	out dx, al					; outb(PORT_DPC_PRN_DATA, cl);
	mov al, 89h					; outb(PORT_DPC_PRN_CTRL, 0x89); /* STROBE høj */
	mov dx, PORT_DPC_PRN_CTRL
	out dx, al
	mov al, 88h					; outb(PORT_DPC_PRN_CTRL, 0x88); /* STROBE lav */
	out dx, al
ELSE
	mov al, cl
	mov dx, PORT_DPC_PRN_DATA
	out dx, al					; outb(PORT_DPC_PRN_DATA, cl);
	mov al, 89h					; outb(PORT_DPC_PRN_CTRL, 0x89); /* STROBE høj */
	mov dx, PORT_DPC_PRN_CTRL
	out dx, al
	mov al, 88h					; outb(PORT_DPC_PRN_CTRL, 0x88); /* STROBE lav */
	out dx, al
	mov cx, 3
	loop $						; /* kort strobe-puls forsinkelse */
	mov al, 8					; outb(PORT_DPC_PRN_CTRL, 0x08); /* aktiver IRQ */
	out dx, al
	mov dx, 19h
	call rtm_timer_wait				; rtm_timer_wait(0x19);
ENDIF
	cli
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.floppy_timeout		; al = max(nvram.floppy_timeout, 5);
	cmp al, 5
	jae prn_dpc_out__prn_dpc_poll
	mov al, 5

prn_dpc_out__prn_dpc_poll:
	mov cs:[xios_prn_reserve_timer], al		; xios_prn_reserve_timer = al;
	pop ds
	sti
	jmp near ptr prn_centronics_poll

prn_dpc_done:
	cmp dl, 1					; if (dl == 1 && (nvram.isbx_baud_mode & 0x0F) == 1)
	jne prn_centronics_poll
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.isbx_baud_mode
	and al, 0Fh
	cmp al, 1
	jne prn_centronics_poll
	mov dl, 5					;   return xios_prn_isr(dl = 5, cl);
	jmp near ptr xios_prn_isr

; -----------------------------------------------------------------------------
; Lokal Centronics Parallel Printer Output
; Skriver tegn i CL til PORT_PRN_DATA (0x250) og pulser STROBE lav/høj via PORT_PRN_CTRL.
; Reference: Piccoline Programmer's Guide v2, §6 Printer (p. 72+)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=82
; -----------------------------------------------------------------------------
prn_centronics_out:
IF XIOS_VER GE 230
	mov dx, PORT_PRN_CTRL
	mov al, 8					; outb(PORT_PRN_CTRL, 0x08); /* aktiver IRQ */
	out dx, al
	mov dx, 0Ch
	push cx
	call rtm_timer_wait				; rtm_timer_wait(0x0C);
	pop cx
	mov al, cl
	mov dx, PORT_PRN_DATA
	out dx, al					; outb(PORT_PRN_DATA, cl);
	mov al, 89h					; outb(PORT_PRN_CTRL, 0x89); /* STROBE høj */
	mov dx, PORT_PRN_CTRL
	out dx, al
	mov al, 88h					; outb(PORT_PRN_CTRL, 0x88); /* STROBE lav */
	out dx, al
ELSE
	mov al, cl
	mov dx, PORT_PRN_DATA
	out dx, al					; outb(PORT_PRN_DATA, cl);
	mov al, 89h					; outb(PORT_PRN_CTRL, 0x89); /* STROBE høj */
	mov dx, PORT_PRN_CTRL
	out dx, al
	mov al, 88h					; outb(PORT_PRN_CTRL, 0x88); /* STROBE lav */
	out dx, al
	mov cx, 3
	loop $						; /* kort strobe-puls forsinkelse */
	mov al, 8					; outb(PORT_PRN_CTRL, 0x08); /* aktiver IRQ */
	out dx, al
	mov dx, 0Ch
	call rtm_timer_wait				; rtm_timer_wait(0x0C);
ENDIF

prn_centronics_poll:
	ret

; DRI XIOS fn (IO_LISTST): returner 0FFFFh hvis printer DL er klar, ellers 0.
io_listst:
	cmp dl, 0					; if (dl == 0) goto check_centronics;
	je floppy_status_signal
	cmp dl, 2					; if (dl != 2) goto check_isbx;
	jne floppy_status_wait
	cmp cs:[xios_prn_reserve_flag], 0FFh		; if (!xios_prn_reserve_flag) {
	je floppy_status_check
	mov cs:[xios_prn_pending_flag], 0FFh		;   xios_prn_pending_flag = 0xFF;
	call dpc_reserve_printer			;   dpc_reserve_printer();
	cli
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.floppy_timeout		;   al = max(nvram.floppy_timeout, 5);
	cmp al, 5
	jae io_listst__listst_poll_ret
	mov al, 5

io_listst__listst_poll_ret:
	mov cs:[xios_prn_reserve_timer], al		;   xios_prn_reserve_timer = al; }
	pop ds
	sti

floppy_status_check:
	mov dx, PORT_DPC_PRN_CTRL
	in al, dx					; al = inb(PORT_DPC_PRN_CTRL);
	test al, 10h					; if (al & BUSY) return 0;
	jne floppy_status_ret
	test al, 8					; if (!(al & READY)) return 0;
	je floppy_status_ret
	jmp near ptr floppy_status_done			; return 0xFFFF;

floppy_status_wait:
	cmp dl, 1					; if (dl == 1) return con_status_poll();
	jne floppy_status_ret
	jmp near ptr con_status_poll

floppy_status_signal:
	mov dx, PORT_PRN_CTRL
	in al, dx					; al = inb(PORT_PRN_CTRL);
	test al, 10h					; if (al & BUSY) return 0;
	jne floppy_status_ret
	test al, 8					; if (!(al & READY)) return 0;
	je floppy_status_ret

floppy_status_done:
	mov ax, 0FFFFh					; return 0xFFFF;
	ret

floppy_status_ret:
	xor ax, ax					; return 0;
	ret

; Læs iSBX351-printerstatus (bit 7 = klar).
con_status_poll:
	mov dx, PORT_ISBX_MCS0_02
	in al, dx
	test al, 80h					; bit 7 = iSBX printer klar-status
	mov ax, 0FFFFh					; return (al & 0x80) ? 0xFFFF : 0;
	jne con_status_poll__ret
	inc ax						; ax = 0;
con_status_poll__ret:
	ret

; Lokal Centronics-printer ACK/strobe ISR: nulstil strobe og sæt RTM-flag 0Ch.
prn_strobe_isr:
	call xios_switch_to_priv_stack
	mov al, 80h					; outb(PORT_PRN_CTRL, 0x80); /* nulstil STROBE */
	mov dx, PORT_PRN_CTRL
	out dx, al
	call eoi_helper					; eoi_helper();
	mov dx, 0Ch
	call rtm_set_flag				; rtm_set_flag(0x0C);
	jmp near ptr xios_isr_exit_dispatch		; dispatch();

; Ekstern DPC-printer ACK/strobe ISR: nulstil strobe og sæt RTM-flag 19h.
xios_crt_isr:
	call xios_switch_to_priv_stack
	mov al, 80h					; outb(PORT_DPC_PRN_CTRL, 0x80); /* nulstil STROBE */
	mov dx, PORT_DPC_PRN_CTRL
	out dx, al
	call eoi_helper					; eoi_helper();
	mov dx, 19h
	call rtm_set_flag				; rtm_set_flag(0x19);
	jmp near ptr xios_isr_exit_dispatch		; dispatch();
ENDIF

