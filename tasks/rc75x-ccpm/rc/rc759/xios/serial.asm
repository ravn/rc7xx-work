; =============================================================================
; RC759 Piccoline XIOS — Modul SERIAL: Seriel I/O (SIO/AUX), Netværksprinter & Centronics/DPC
; =============================================================================

; DRI XIOS fn (IO_AUXIN): returner EOF (1Ah) for standard AUX.
io_auxin:
	mov al, 1Ah
	ret

; DRI XIOS fn (IO_AUXOUT): stub (no-op).
io_auxout:
	ret

; Læs tegn fra udvidet konsol/AUX-enhed DL (SIO eller NetConI-kø).
io_auxout_loop:
	cmp dl, byte ptr cs:[xt_nccbs]
	jb io_auxout_loop__aux_output_wait
	mov al, 1Ah
	ret

io_auxout_loop__aux_output_wait:
	mov bl, dl
	sub bl, 4
	xor bh, bh
	shl bx, 1
	call word ptr cs:[bx + xios_aux_jump_table]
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
	call rtm_process_svc_call
	pop cx
	pop bx
	test ax, ax
	je net_auxin_init__aux_fn_poll
	mov word ptr cs:[xios_aux_state_word], offset net_auxin_ret
	ret

net_auxin_init__aux_fn_poll:
	mov word ptr cs:[xios_aux_state_word], offset net_auxin_poll
; Hent næste tegn fra NetConI-køen via RTM_SVC_MX_REQUEST (flush net-printer først).
net_auxin_poll:
	cmp byte ptr cs:[net_prn_buf_len], 0
	je net_auxin_poll__aux_fn_exit
	call printer_wait_completion

net_auxin_poll__aux_fn_exit:
	mov cl, RTM_SVC_MX_REQUEST
	mov dx, offset net_auxin_queue_desc
	call rtm_process_svc_call
	mov al, byte ptr cs:[net_auxin_char_buf]
	ret

net_auxin_char_buf      dw 0000h	; Modtaget tegn / status

; CCP/M-86 Queue Control Block (QCB) for netværks-konsol input (NetConI)
net_auxin_queue_desc    dw 0000h, 0000h, 0000h	; CCP/M-86 Queue Control Block (16 bytes) ; Q_LINK, Q_NET, Q_FLAGS
	dw net_auxin_char_buf		; Q_BUF_PTR
	db "NetConI "			; Q_NAME (8 bytes)
net_auxin_ret:
		ret

; I dette og de efterfølgende SIO ISR-funktioner peger BX på en SIO_CHAN (kanal A eller B).
sio_auxin_read_char:
	cli
	call sio_check_rx_status
	jne sio_auxin_read_char__aux_ret_check
	push bx
	or [bx].SIO_CHAN.rx_flags, 4
	mov dx, [bx].SIO_CHAN.rx_flag_num
	call rtm_timer_wait
	pop bx

sio_auxin_read_char__aux_ret_check:
	mov ax, [bx].SIO_CHAN.rx_buf_size
	sub ax, word ptr 0Ah
	cmp [bx].SIO_CHAN.rx_free, ax
	jne sio_auxin_read_char__aux_ret_done
	cmp [bx].SIO_CHAN.xon_xoff_mode, 1
	jne sio_auxin_read_char__aux_ret_done
	or [bx].SIO_CHAN.tx_flags, 20h
	test [bx].SIO_CHAN.tx_flags, 1
	je sio_auxin_read_char__aux_ret_done
	call sio_tx_byte_from_buffer

sio_auxin_read_char__aux_ret_done:
	mov si, [bx].SIO_CHAN.rx_head
	push es
	mov es, [bx].SIO_CHAN.rx_buf_seg
	mov al, byte ptr es:[si]
	pop es
	mov ah, 0
	inc [bx].SIO_CHAN.rx_head
	mov dx, [bx].SIO_CHAN.rx_buf_size
	dec dx
	and [bx].SIO_CHAN.rx_head, dx
	inc [bx].SIO_CHAN.rx_free
	sti
	ret

; Test om SIO-modtagebuffer for enhed DL indeholder data (NZ = tegn klar).
sio_check_rx_status:
	cmp dl, 8
	je sio_check_rx_status__ret
	call sio_get_channel_b_struct
	mov ax, [bx].SIO_CHAN.rx_buf_size
	cmp [bx].SIO_CHAN.rx_free, ax
	mov ax, 0
	je sio_check_rx_status__done
	mov ax, 0FFh

sio_check_rx_status__done:
	or ax, ax
	ret

sio_check_rx_status__ret:
	ret
	dec ax
	ret

; Rut konsol-output til udvidet AUX/netværksprinter for enhed DL.
io_conout_aux_route:
	cmp dl, byte ptr cs:[xt_nccbs]
	jb io_conout_aux_route__aux_route_wait
	ret

io_conout_aux_route__aux_route_wait:
	mov bl, dl
	sub bl, 4
	xor bh, bh
	shl bx, 1
	call word ptr cs:[bx + net_prn_jump_table]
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
	call rtm_process_svc_call
	pop cx
	pop bx
	test ax, ax
	je net_prn_init__prn_fn_wait
	mov word ptr cs:[xios_prn_state_word], offset net_prn_ret
	ret

net_prn_init__prn_fn_wait:
	mov word ptr cs:[xios_prn_state_word], offset net_prn_write_char
; Bufferér tegn CL i netværksprinter-linjebuffer; flush ved CR eller 127 tegn.
net_prn_write_char:
	mov bl, byte ptr cs:[net_prn_buf_len]
	xor bh, bh
	mov byte ptr cs:[bx + net_prn_line_buf], cl
	inc bx
	mov byte ptr cs:[net_prn_buf_len], bl
	cmp cl, 0Dh
	je printer_wait_completion
	cmp bx, 7Fh
	je printer_wait_completion
	ret

; Frigiv NetConO MX-kø og nulstil linjebufferlængde.
printer_wait_completion:
	mov dx, offset net_prn_queue_desc
	mov cl, RTM_SVC_MX_RELEASE
	call rtm_process_svc_call
	mov byte ptr cs:[net_prn_buf_len], 0
	ret

net_prn_buf_len         db 00h		; Antal tegn i netværksprinter-linjebuffer
net_prn_line_buf        db 127 dup (0)	; Linjebuffer for netværksprinter output (op til 127 tegn)

; CCP/M-86 Queue Control Block (QCB) for netværks-konsol output (NetConO)
net_prn_queue_desc      dw 0000h, 0000h, 0000h	; CCP/M-86 Queue Control Block (16 bytes) ; Q_LINK, Q_NET, Q_FLAGS
	dw net_prn_buf_len		; Q_BUF_PTR
	db "NetConO "			; Q_NAME (8 bytes)

; Send tegn CL til SIO-sendebuffer med valgfri XON/XOFF-flowkontrol og vent hvis fuld.
xios_prn_isr:
	call sio_get_channel_b_struct
	pushf
	cli
	cmp [bx].SIO_CHAN.tx_free, 0
	jne xios_prn_isr__prn_isr_eoi
	push bx
	push cx
	or [bx].SIO_CHAN.tx_flags, 4
	mov dx, [bx].SIO_CHAN.tx_flag_num
	call rtm_timer_wait
	pop cx
	pop bx

xios_prn_isr__prn_isr_eoi:
	mov si, [bx].SIO_CHAN.tx_tail
	push es
	mov es, [bx].SIO_CHAN.tx_buf_seg
	mov byte ptr es:[si], cl
	pop es
	inc [bx].SIO_CHAN.tx_tail
	mov ax, [bx].SIO_CHAN.tx_buf_size
	dec ax
	and [bx].SIO_CHAN.tx_tail, ax
	dec [bx].SIO_CHAN.tx_free
	test [bx].SIO_CHAN.tx_flags, 1
	je xios_prn_isr__prn_isr_done
	call sio_tx_byte_from_buffer

xios_prn_isr__prn_isr_done:
	popf
	ret

int28_fn_25_reserved    db 2Eh, 3Ah, 16h	; ; 0A9FE  .:.

int28_fn_25_reserved__reserved_fn_exit:
	adc cl, byte ptr [si]
	jae int28_fn_25_reserved__ret
	mov bl, dl
	sub bl, 4
	xor bh, bh
	cmp bx, 2
	jb int28_fn_25_reserved__timer_hook_check
int28_fn_25_reserved__ret:
	ret

int28_fn_25_reserved__timer_hook_check:
	call sio_get_channel_b_struct
	pushf
	cli
	mov [bx].SIO_CHAN.tx_imm_char, cl
	or [bx].SIO_CHAN.tx_flags, 8
	test [bx].SIO_CHAN.tx_flags, 1
	je int28_fn_25_reserved__timer_hook_done
	call sio_tx_byte_from_buffer

int28_fn_25_reserved__timer_hook_done:
	mov dx, [bx].SIO_CHAN.ctrl_flag_num
	call rtm_timer_wait
	popf
	ret
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_b_ctrl_block
	jmp short xios_timer_isr_poll

; SIO Tx-timer ISR (kanal A / kanal B): send næste byte fra ringbuffer.
xios_timer_isr:
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_a_ctrl_block

xios_timer_isr_poll:
	mov dx, [bx].SIO_CHAN.port_ctrl
	call pic_send_eoi_command
	call sio_tx_byte_from_buffer
	cmp [bx].SIO_CHAN.tx_free, 0
	je xios_timer_isr_poll__timer_isr_done
	test [bx].SIO_CHAN.tx_flags, 4
	je xios_timer_isr_poll__timer_isr_done
	and [bx].SIO_CHAN.tx_flags, 0FBh
	mov dx, [bx].SIO_CHAN.tx_flag_num
	call rtm_set_flag
	jmp near ptr xios_isr_exit_dispatch

xios_timer_isr_poll__timer_isr_done:
	jmp near ptr xios_isr_exit_iret

; Send næste byte fra SIO-ringbuffer eller ventende flowkontrol (XOFF/XON/single-char).
sio_tx_byte_from_buffer:
	test [bx].SIO_CHAN.tx_flags, 8
	je sio_tx_byte_from_buffer__sio_tx_check_empty
	mov al, [bx].SIO_CHAN.tx_imm_char
	call sio_write_tx_data_reg
	and [bx].SIO_CHAN.tx_flags, 0F7h
	push bx
	mov dx, [bx].SIO_CHAN.ctrl_flag_num
	call rtm_set_flag
	pop bx
	ret

sio_tx_byte_from_buffer__sio_tx_check_empty:
	test [bx].SIO_CHAN.tx_flags, 10h
	je sio_tx_byte_from_buffer__sio_tx_load_next
	mov al, 13h
	call sio_write_tx_data_reg
	and [bx].SIO_CHAN.tx_flags, 0EFh
	ret

sio_tx_byte_from_buffer__sio_tx_load_next:
	test [bx].SIO_CHAN.tx_flags, 20h
	je sio_tx_byte_from_buffer__sio_tx_update_ptrs
	mov al, 11h
	call sio_write_tx_data_reg
	and [bx].SIO_CHAN.tx_flags, 0DFh
	ret

sio_tx_byte_from_buffer__sio_tx_update_ptrs:
	test [bx].SIO_CHAN.tx_flags, 2
	je sio_tx_byte_from_buffer__sio_tx_advance_tail
	or [bx].SIO_CHAN.tx_flags, 1
	ret

sio_tx_byte_from_buffer__sio_tx_advance_tail:
	mov ax, [bx].SIO_CHAN.tx_free
	cmp ax, [bx].SIO_CHAN.tx_buf_size
	jne sio_tx_byte_from_buffer__sio_tx_done
	or [bx].SIO_CHAN.tx_flags, 1
	ret

sio_tx_byte_from_buffer__sio_tx_done:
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

; Skriv AL til SIO-dataregister (port i SIO_CHAN.port_data) og ryd Tx-ready-flag.
sio_write_tx_data_reg:
	mov dx, [bx].SIO_CHAN.port_data
	out dx, al
	and [bx].SIO_CHAN.tx_flags, 0FEh
	ret
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_b_ctrl_block
	jmp near ptr sio_write_tx_data_reg__sio_write_loop
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_a_ctrl_block

sio_write_tx_data_reg__sio_write_loop:
	mov dx, [bx].SIO_CHAN.port_status
	in al, dx
	mov [bx].SIO_CHAN.ext_status, al
	mov al, 10h
	out dx, al

sio_write_tx_done:
	call pic_send_eoi_command
	jmp near ptr xios_isr_exit_iret
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_b_ctrl_block
	jmp near ptr xios_sio_isr_rx_check

; SIO Rx ISR (kanal A / kanal B): læs modtaget byte og gem i ringbuffer.
xios_serial_isr:
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_a_ctrl_block

xios_sio_isr_rx_check:
	mov dx, [bx].SIO_CHAN.port_data
	in al, dx
	push ax
	call pic_send_eoi_command
	pop ax
	cmp [bx].SIO_CHAN.xon_xoff_mode, 1
	jne xios_sio_isr_rx_check__sio_isr_rx_signal
	push ax
	and ax, word ptr 7Fh
	cmp al, 13h
	pop ax
	jne xios_sio_isr_rx_check__sio_isr_rx_store
	or [bx].SIO_CHAN.tx_flags, 2

xios_sio_isr_rx_check__sio_isr_rx_read:
	jmp near ptr xios_isr_exit_iret

xios_sio_isr_rx_check__sio_isr_rx_store:
	cmp al, 11h
	jne xios_sio_isr_rx_check__sio_isr_rx_advance
	test [bx].SIO_CHAN.tx_flags, 2
	je xios_sio_isr_rx_check__sio_isr_rx_read
	and [bx].SIO_CHAN.tx_flags, 0FDh
	test [bx].SIO_CHAN.tx_flags, 1
	je xios_sio_isr_rx_check__sio_isr_rx_read
	call sio_tx_byte_from_buffer
	jmp short xios_sio_isr_rx_check__sio_isr_rx_read

xios_sio_isr_rx_check__sio_isr_rx_advance:
	cmp [bx].SIO_CHAN.rx_free, 21h
	jne xios_sio_isr_rx_check__sio_isr_rx_signal
	or [bx].SIO_CHAN.tx_flags, 10h
	test [bx].SIO_CHAN.tx_flags, 1
	je xios_sio_isr_rx_check__sio_isr_rx_signal
	push ax
	push dx
	mov dx, PORT_ISBX_MCS0_02

xios_sio_isr_rx_check__sio_isr_rx_poll:
	in al, dx
	and al, 1
	je xios_sio_isr_rx_check__sio_isr_rx_poll
	pop dx
	call sio_tx_byte_from_buffer
	pop ax

xios_sio_isr_rx_check__sio_isr_rx_signal:
	cmp [bx].SIO_CHAN.rx_free, 0
	ja xios_sio_isr_rx_check__sio_isr_done
	inc byte ptr cs:[crt_timer_flag]
	jmp short xios_sio_isr_rx_check__sio_isr_rx_read

xios_sio_isr_rx_check__sio_isr_done:
	mov si, [bx].SIO_CHAN.rx_tail
	push es
	mov es, [bx].SIO_CHAN.rx_buf_seg
	mov byte ptr es:[si], al
	pop es
	inc [bx].SIO_CHAN.rx_tail
	mov ax, [bx].SIO_CHAN.rx_buf_size
	dec ax
	and [bx].SIO_CHAN.rx_tail, ax
	dec [bx].SIO_CHAN.rx_free
	test [bx].SIO_CHAN.rx_flags, 4
	je xios_sio_isr_rx_check__sio_isr_rx_read
	mov dx, [bx].SIO_CHAN.rx_flag_num
	push bx
	call rtm_set_flag
	pop bx
	and [bx].SIO_CHAN.rx_flags, 0FBh
	jmp near ptr xios_isr_exit_dispatch
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_b_ctrl_block
	jmp near ptr xios_sio_isr_rx_check__sio_rx_ret_stub
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_a_ctrl_block

xios_sio_isr_rx_check__sio_rx_ret_stub:
	mov dx, [bx].SIO_CHAN.port_ctrl
	mov al, 1
	out dx, al
	in al, dx
	mov [bx].SIO_CHAN.rx_err_status, al
	mov al, 30h
	out dx, al
	jmp near ptr sio_write_tx_done

; Send non-specific EOI til 80186 PCB interrupt controller.
pic_send_eoi_command:
	mov dx, PORT_PCB_EOI
	mov ax, PCB_EOI_NONSPEC
	out dx, ax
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
sio_chan_b_ctrl_block   db 20 dup (0)	; +0x00..+0x13: Rx/Tx ringbuffer-felter (se SIO_CHAN)
	; +0x14..+0x22: RTM-flag, status og init-parametre (kanal B)
	db 0Dh				; +0x14 rx_flag_num low (0x000D)
	db 00h				; +0x15 rx_flag_num high
	db 0Eh				; +0x16 tx_flag_num low (0x000E)
	db 00h				; +0x17 tx_flag_num high
	db 11h				; +0x18 ctrl_flag_num low (0x0011)
	db 00h				; +0x19 ctrl_flag_num high
	db 01h				; +0x1A rx_flags
	db 01h				; +0x1B tx_flags (b0=ready)
	db 00h, 00h			; +0x1C tx_imm_char, xon_xoff_mode
	db 00h, 00h			; +0x1E ext_status, rx_err_status
	db 7Fh, 14h, 00h		; +0x20 pad_20
	; +0x23..+0x28: kanal B I/O-porte
	db 0FEh				; +0x23 port_data low (0x02FE)
	db 02h				; +0x24 port_data high
	db 00h				; +0x25 port_ctrl low (0x0300)
	db 03h				; +0x26 port_ctrl high
	db 00h				; +0x27 port_status low (0x0300)
	db 03h				; +0x28 port_status high
sio_chan_a_ctrl_block   dw 0000h	; +0x00 rx_buf_seg (sættes ved init)
sio_chan_a_rx_buf_size  db 6 dup (0)	; +0x02..+0x07 rx_buf_size, rx_head, rx_tail
sio_chan_a_tx_buf_size  dw 0000h	; +0x08 rx_free (sættes ved init)
sio_chan_b_rx_buf_ptr   dw 0000h	; +0x0A tx_buf_seg (sættes ved init)
sio_chan_b_rx_buf_size  db 6 dup (0)	; +0x0C..+0x11 tx_buf_size, tx_head, tx_tail
sio_chan_b_tx_buf_size  db 00h		; +0x12 tx_free low byte
	; +0x13..+0x22: tx_free high byte + RTM-flag og status (kanal A)
	db 00h				; +0x13 tx_free high byte
	db 0Dh				; +0x14 rx_flag_num low (0x000D)
	db 00h				; +0x15 rx_flag_num high
	db 0Eh				; +0x16 tx_flag_num low (0x000E)
	db 00h				; +0x17 tx_flag_num high
	db 11h				; +0x18 ctrl_flag_num low (0x0011)
	db 00h				; +0x19 ctrl_flag_num high
	db 01h				; +0x1A rx_flags
	db 01h				; +0x1B tx_flags (b0=ready)
	db 00h, 00h			; +0x1C tx_imm_char, xon_xoff_mode
	db 00h, 00h			; +0x1E ext_status, rx_err_status
	db 7Fh, 14h, 00h		; +0x20 pad_20
	; +0x23..+0x28: kanal A I/O-porte
	db 00h				; +0x23 port_data low (0x0300)
	db 03h				; +0x24 port_data high
	db 02h				; +0x25 port_ctrl low (0x0302)
	db 03h				; +0x26 port_ctrl high
	db 02h				; +0x27 port_status low (0x0302)
	db 03h				; +0x28 port_status high
; DRI XIOS fn (IO_POLL): tjek hardware-reservation for enhed DL=1 (FDC) eller DL=2 (printer).
io_poll:
	cmp dl, 2
	jne floppy_ack_done
	push dx

floppy_ack:
	mov dx, PORT_PRN_RESERVE
	mov al, 0FFh
	out dx, al
	in al, dx
	and al, 80h
	pop dx
	jne floppy_ack__floppy_ack_wait
	mov al, 0FFh
	mov bl, al
	jmp near ptr floppy_ack_ret

floppy_ack__floppy_ack_wait:
	mov al, 0
	mov bl, al
	jmp near ptr floppy_ack_ret

floppy_ack_done:
	cmp dl, 1
	jne floppy_ack_ret
	push dx
	mov dx, PORT_FDC_RESERVE
	mov al, 0FFh
	out dx, al
	in al, dx
	and al, 80h
	pop dx
	jne floppy_ack_done__floppy_ack_signal
	mov al, 0FFh
	mov bl, al
	jmp near ptr floppy_ack_ret

floppy_ack_done__floppy_ack_signal:
	mov al, 0
	mov bl, al

floppy_ack_ret:
	ret




; DRI XIOS fn (IO_LIST): send tegn CL til printer DL (0=Centronics, 1=iSBX, 2=DPC); spørg ved fejl.
io_list:
	push cx
	push dx
	call io_listst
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
	mov si, word ptr cs:[sysdat_rlr]
	mov es, [si].PROC_DESC.uda
	mov si, offset boot_msg_printer_retry
	call con_puts
	pop dx
	pop cx
	pop es
	pop ds
	cmp al, '1'
	je io_list
	cmp al, '2'
	jne io_list__list_out_poll
	push ds
	push es
	push cs
	pop ds
	mov bx, word ptr cs:[sysdat_rlr]
	mov es, [bx].PROC_DESC.uda
	mov cx, RTM_SVC_PROC_READY
	call rtm_process_svc_call
	pop es
	pop ds
	ret

io_list__list_out_poll:
	cmp al, '3'
	jne io_list
	ret

io_list__list_out_done:
	cmp dl, 0
	je prn_centronics_out
	cmp dl, 2
	jne prn_dpc_done
	cli
	cmp byte ptr cs:[xios_prn_reserve_flag], 0FFh
	mov byte ptr cs:[xios_prn_reserve_timer], 0Ah
	sti
	je prn_dpc_out
	push cx
	call dpc_reserve_printer
	pop cx

; -----------------------------------------------------------------------------
; Ekstern DPC Parallel Printer Output
; Skriver tegn i CL til PORT_DPC_PRN_DATA (0x28A) og pulser STROBE via PORT_DPC_PRN_CTRL.
; Reference: Piccoline Programmer's Guide v2, §6 Printer (p. 72+)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=82
; -----------------------------------------------------------------------------
prn_dpc_out:
	mov dx, PORT_DPC_PRN_CTRL
	mov al, 8
	out dx, al
	mov dx, 19h
	push cx
	call rtm_timer_wait
	pop cx
	mov al, cl
	mov dx, PORT_DPC_PRN_DATA
	out dx, al
	mov al, 89h
	mov dx, PORT_DPC_PRN_CTRL
	out dx, al
	mov al, 88h
	out dx, al
	cli
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.floppy_timeout
	cmp al, 5
	jae prn_dpc_out__prn_dpc_poll
	mov al, 5

prn_dpc_out__prn_dpc_poll:
	mov byte ptr cs:[xios_prn_reserve_timer], al
	pop ds
	sti
	jmp near ptr prn_centronics_poll

prn_dpc_done:
	cmp dl, 1
	jne prn_centronics_poll
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.isbx_baud_mode
	and al, 0Fh
	cmp al, 1
	jne prn_centronics_poll
	mov dl, 5
	jmp near ptr xios_prn_isr

; -----------------------------------------------------------------------------
; Lokal Centronics Parallel Printer Output
; Skriver tegn i CL til PORT_PRN_DATA (0x250) og pulser STROBE lav/høj via PORT_PRN_CTRL.
; Reference: Piccoline Programmer's Guide v2, §6 Printer (p. 72+)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=82
; -----------------------------------------------------------------------------
prn_centronics_out:
	mov dx, PORT_PRN_CTRL
	mov al, 8
	out dx, al
	mov dx, 0Ch
	push cx
	call rtm_timer_wait
	pop cx
	mov al, cl
	mov dx, PORT_PRN_DATA
	out dx, al
	mov al, 89h
	mov dx, PORT_PRN_CTRL
	out dx, al
	mov al, 88h
	out dx, al

prn_centronics_poll:
	ret

; DRI XIOS fn (IO_LISTST): returner 0FFFFh hvis printer DL er klar, ellers 0.
io_listst:
	cmp dl, 0
	je floppy_status_signal
	cmp dl, 2
	jne floppy_status_wait
	cmp byte ptr cs:[xios_prn_reserve_flag], 0FFh
	je floppy_status_check
	mov byte ptr cs:[xios_prn_pending_flag], 0FFh
	call dpc_reserve_printer
	cli
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.floppy_timeout
	cmp al, 5
	jae io_listst__listst_poll_ret
	mov al, 5

io_listst__listst_poll_ret:
	mov byte ptr cs:[xios_prn_reserve_timer], al
	pop ds
	sti

floppy_status_check:
	mov dx, PORT_DPC_PRN_CTRL
	in al, dx
	test al, 10h
	jne floppy_status_ret
	test al, 8
	je floppy_status_ret
	jmp near ptr floppy_status_done

floppy_status_wait:
	cmp dl, 1
	jne floppy_status_ret
	jmp near ptr con_status_poll

floppy_status_signal:
	mov dx, PORT_PRN_CTRL
	in al, dx
	test al, 10h
	jne floppy_status_ret
	test al, 8
	je floppy_status_ret

floppy_status_done:
	mov ax, 0FFFFh
	ret

floppy_status_ret:
	xor ax, ax
	ret

; Læs iSBX351-printerstatus (bit 7 = klar).
con_status_poll:
	mov dx, PORT_ISBX_MCS0_02
	in al, dx
	test al, 80h			; bit 7 = iSBX printer klar-status
	mov ax, 0FFFFh
	jne con_status_poll__ret
	inc ax
con_status_poll__ret:
	ret

; Lokal Centronics-printer ACK/strobe ISR: nulstil strobe og sæt RTM-flag 0Ch.
prn_strobe_isr:
	call xios_switch_to_priv_stack
	mov al, 80h
	mov dx, PORT_PRN_CTRL
	out dx, al
	call eoi_helper
	mov dx, 0Ch
	call rtm_set_flag
	jmp near ptr xios_isr_exit_dispatch

; Ekstern DPC-printer ACK/strobe ISR: nulstil strobe og sæt RTM-flag 19h.
xios_crt_isr:
	call xios_switch_to_priv_stack
	mov al, 80h
	mov dx, PORT_DPC_PRN_CTRL
	out dx, al
	call eoi_helper
	mov dx, 19h
	call rtm_set_flag
	jmp near ptr xios_isr_exit_dispatch

