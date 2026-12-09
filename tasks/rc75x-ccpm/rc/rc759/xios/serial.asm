; =============================================================================
; RC759 Piccoline XIOS — Modul SERIAL: Seriel I/O (SIO/AUX), Netværksprinter & Centronics/DPC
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

PUBLIC int28_fn_18_reserved
PUBLIC int28_fn_25_reserved
PUBLIC io_auxin
PUBLIC io_auxout
PUBLIC io_auxout_loop
PUBLIC io_conout_aux_route
PUBLIC io_list
PUBLIC io_listst
PUBLIC io_poll
PUBLIC prn_strobe_isr
PUBLIC sio_chan_a_ctrl_block
PUBLIC sio_chan_a_rx_buf_size
PUBLIC sio_chan_a_tx_buf_size
PUBLIC sio_chan_b_rx_buf_ptr
PUBLIC sio_chan_b_rx_buf_size
PUBLIC sio_chan_b_tx_buf_size
PUBLIC sio_check_rx_status
PUBLIC xios_crt_isr
PUBLIC xios_serial_isr
PUBLIC xios_timer_isr

XIOS SEGMENT BYTE PUBLIC 'CODE'
    ASSUME CS:XIOS_GRP, DS:XIOS_GRP
    EXTRN boot_msg_printer_retry:NEAR
    EXTRN con_puts:NEAR
    EXTRN crt_timer_flag:BYTE
    EXTRN dpc_reserve_printer:NEAR
    EXTRN eoi_helper:NEAR
    EXTRN rtm_process_svc_call:NEAR
    EXTRN rtm_set_flag:NEAR
    EXTRN rtm_timer_wait:NEAR
    EXTRN sysdat_rlr:WORD
    EXTRN xios_isr_exit_dispatch:NEAR
    EXTRN xios_isr_exit_iret:NEAR
    EXTRN xios_nvram_table:BYTE
    EXTRN xios_prn_pending_flag:BYTE
    EXTRN xios_prn_reserve_flag:BYTE
    EXTRN xios_prn_reserve_timer:BYTE
    EXTRN xios_switch_to_priv_stack:NEAR
    EXTRN xios_sysdat_segment_val:NEAR
    EXTRN xt_nccbs:BYTE

io_auxin:
	mov al, 1Ah
	ret

io_auxout:
	ret

io_auxout_loop:				; 0A7F1
	cmp dl, byte ptr cs:[xt_nccbs]
	jb io_auxout_loop__aux_output_wait
	mov al, 1Ah
	ret

io_auxout_loop__aux_output_wait:	; 0A7FB
	mov bl, dl			; 0A7FB
	sub bl, 4
	xor bh, bh			; 0A800
	shl bx, 1
	call word ptr cs:[bx + xios_aux_jump_table]
	ret

xios_aux_jump_table     dw sio_auxin_read_char
		dw sio_auxin_read_char
		dw net_auxin_ret
		dw net_auxin_ret
xios_aux_state_word     dw net_auxin_init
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

net_auxin_init__aux_fn_poll:		; 0A82C
	mov word ptr cs:[xios_aux_state_word], offset net_auxin_poll
net_auxin_poll:
	cmp byte ptr cs:[net_prn_buf_len], 0
	je net_auxin_poll__aux_fn_exit
	call printer_wait_completion

net_auxin_poll__aux_fn_exit:		; 0A83E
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

; NB: I dette og de efterfølgende SIO ISR-funktioner er BX = sio_chan_a_ctrl_block (ikke NVRAM).
; NVM_DISK_BUFFERS/NVM_MDISK_SIZE/NVM_SCROLL_MODE etc. herunder er SIO-bufferfelter
; der tilfældigvis har samme offset-værdier som NVRAM-equatene.
sio_auxin_read_char:
	cli
	call sio_check_rx_status
	jne sio_auxin_read_char__aux_ret_check
	push bx
	or byte ptr [bx + NVM_DISK_BUFFERS], 4
	mov dx, word ptr [bx + NVM_FLOPPY_TIMEOUT]
	call rtm_timer_wait
	pop bx

sio_auxin_read_char__aux_ret_check:	; 0A870
	mov ax, word ptr [bx + 2]
	sub ax, word ptr 0Ah		; 0A873  2D 0A 00
	cmp word ptr [bx + 8], ax
	jne sio_auxin_read_char__aux_ret_done
	cmp byte ptr [bx + 1Dh], 1
	jne sio_auxin_read_char__aux_ret_done
	or byte ptr [bx + NVM_MDISK_SIZE], 20h
	test byte ptr [bx + NVM_MDISK_SIZE], 1
	je sio_auxin_read_char__aux_ret_done
	call sio_tx_byte_from_buffer

sio_auxin_read_char__aux_ret_done:	; 0A88E
	mov si, word ptr [bx + 4]
	push es
	mov es, word ptr [bx]
	mov al, byte ptr es:[si]
	pop es
	mov ah, 0
	inc word ptr [bx + 4]
	mov dx, word ptr [bx + 2]
	dec dx
	and word ptr [bx + 4], dx
	inc word ptr [bx + 8]
	sti
	ret

sio_check_rx_status:			; 0A8A9
	cmp dl, 8
	je sio_check_rx_status__ret
	call sio_get_channel_b_struct
	mov ax, word ptr [bx + 2]
	cmp word ptr [bx + 8], ax
	mov ax, 0
	je sio_check_rx_status__done
	mov ax, 0FFh

sio_check_rx_status__done:
	or ax, ax			; 0A8BF
	ret

sio_check_rx_status__ret:
	ret
	dec ax
	ret

io_conout_aux_route:			; 0A8C5
	cmp dl, byte ptr cs:[xt_nccbs]
	jb io_conout_aux_route__aux_route_wait
	ret

io_conout_aux_route__aux_route_wait:	; 0A8CD
	mov bl, dl			; 0A8CD
	sub bl, 4
	xor bh, bh			; 0A8D2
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

net_prn_init__prn_fn_wait:		; 0A8FF
	mov word ptr cs:[xios_prn_state_word], offset net_prn_write_char
net_prn_write_char:
	mov bl, byte ptr cs:[net_prn_buf_len]
	xor bh, bh			; 0A90B
	mov byte ptr cs:[bx + net_prn_line_buf], cl
	inc bx
	mov byte ptr cs:[net_prn_buf_len], bl
	cmp cl, 0Dh
	je printer_wait_completion
	cmp bx, 7Fh
	je printer_wait_completion
	ret

printer_wait_completion:		; 0A923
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

xios_prn_isr:
	call sio_get_channel_b_struct
	pushf
	cli
	cmp word ptr [bx + NVM_SCROLL_MODE], 0
	jne xios_prn_isr__prn_isr_eoi
	push bx
	push cx
	or byte ptr [bx + NVM_MDISK_SIZE], 4
	mov dx, word ptr [bx + NVM_DEFAULT_FG_COLOR]
	call rtm_timer_wait
	pop cx
	pop bx

xios_prn_isr__prn_isr_eoi:		; 0A9DB
	mov si, word ptr [bx + 10h]
	push es
	mov es, word ptr [bx + 0Ah]
	mov byte ptr es:[si], cl
	pop es
	inc word ptr [bx + 10h]
	mov ax, word ptr [bx + 0Ch]
	dec ax
	and word ptr [bx + 10h], ax
	dec word ptr [bx + NVM_SCROLL_MODE]
	test byte ptr [bx + NVM_MDISK_SIZE], 1
	je xios_prn_isr__prn_isr_done
	call sio_tx_byte_from_buffer

xios_prn_isr__prn_isr_done:		; 0A9FC
	popf
	ret

int28_fn_25_reserved    db 2Eh, 3Ah, 16h	; 0A9FE ; 0A9FE  .:.

int28_fn_25_reserved__reserved_fn_exit:	; 0AA01
	adc cl, byte ptr [si]
	jae int28_fn_25_reserved__ret
	mov bl, dl			; 0AA05
	sub bl, 4
	xor bh, bh			; 0AA0A
	cmp bx, 2
	jb int28_fn_25_reserved__timer_hook_check
int28_fn_25_reserved__ret:		; 0AA11
	ret

int28_fn_25_reserved__timer_hook_check:	; 0AA12
	call sio_get_channel_b_struct
	pushf
	cli
	mov byte ptr [bx + 1Ch], cl
	or byte ptr [bx + NVM_MDISK_SIZE], 8
	test byte ptr [bx + NVM_MDISK_SIZE], 1
	je int28_fn_25_reserved__timer_hook_done
	call sio_tx_byte_from_buffer

int28_fn_25_reserved__timer_hook_done:	; 0AA27
	mov dx, word ptr [bx + NVM_CURRENT_YEAR]
	call rtm_timer_wait
	popf
	ret
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_b_ctrl_block
	jmp short xios_timer_isr_poll

xios_timer_isr:
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_a_ctrl_block

xios_timer_isr_poll:			; 0AA3D
	mov dx, word ptr [bx + 25h]
	call pic_send_eoi_command
	call sio_tx_byte_from_buffer
	cmp word ptr [bx + NVM_SCROLL_MODE], 0
	je xios_timer_isr_poll__timer_isr_done
	test byte ptr [bx + NVM_MDISK_SIZE], 4
	je xios_timer_isr_poll__timer_isr_done
	and byte ptr [bx + NVM_MDISK_SIZE], 0FBh
	mov dx, word ptr [bx + NVM_DEFAULT_FG_COLOR]
	call rtm_set_flag
	jmp near ptr xios_isr_exit_dispatch

xios_timer_isr_poll__timer_isr_done:	; 0AA5F
	jmp near ptr xios_isr_exit_iret

sio_tx_byte_from_buffer:		; 0AA62
	test byte ptr [bx + NVM_MDISK_SIZE], 8
	je sio_tx_byte_from_buffer__sio_tx_check_empty
	mov al, byte ptr [bx + 1Ch]
	call sio_write_tx_data_reg
	and byte ptr [bx + NVM_MDISK_SIZE], 0F7h
	push bx
	mov dx, word ptr [bx + NVM_CURRENT_YEAR]
	call rtm_set_flag
	pop bx
	ret

sio_tx_byte_from_buffer__sio_tx_check_empty:	; 0AA7B
	test byte ptr [bx + NVM_MDISK_SIZE], 10h
	je sio_tx_byte_from_buffer__sio_tx_load_next
	mov al, 13h
	call sio_write_tx_data_reg
	and byte ptr [bx + NVM_MDISK_SIZE], 0EFh
	ret

sio_tx_byte_from_buffer__sio_tx_load_next:	; 0AA8B
	test byte ptr [bx + NVM_MDISK_SIZE], 20h
	je sio_tx_byte_from_buffer__sio_tx_update_ptrs
	mov al, 11h
	call sio_write_tx_data_reg
	and byte ptr [bx + NVM_MDISK_SIZE], 0DFh
	ret

sio_tx_byte_from_buffer__sio_tx_update_ptrs:	; 0AA9B
	test byte ptr [bx + NVM_MDISK_SIZE], 2
	je sio_tx_byte_from_buffer__sio_tx_advance_tail
	or byte ptr [bx + NVM_MDISK_SIZE], 1
	ret

sio_tx_byte_from_buffer__sio_tx_advance_tail:	; 0AAA6
	mov ax, word ptr [bx + NVM_SCROLL_MODE]
	cmp ax, word ptr [bx + 0Ch]
	jne sio_tx_byte_from_buffer__sio_tx_done
	or byte ptr [bx + NVM_MDISK_SIZE], 1
	ret

sio_tx_byte_from_buffer__sio_tx_done:	; 0AAB3
	mov si, word ptr [bx + NVM_STOP_PARITY]
	push es
	mov es, word ptr [bx + 0Ah]
	mov al, byte ptr es:[si]
	pop es
	inc word ptr [bx + NVM_STOP_PARITY]
	mov dx, word ptr [bx + 0Ch]
	dec dx
	and word ptr [bx + NVM_STOP_PARITY], dx
	inc word ptr [bx + NVM_SCROLL_MODE]
	call sio_write_tx_data_reg
	ret

sio_write_tx_data_reg:			; 0AACF
	mov dx, word ptr [bx + 23h]
	out dx, al
	and byte ptr [bx + NVM_MDISK_SIZE], 0FEh
	ret
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_b_ctrl_block
	jmp near ptr sio_write_tx_data_reg__sio_write_loop
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_a_ctrl_block

sio_write_tx_data_reg__sio_write_loop:	; 0AAE7
	mov dx, word ptr [bx + 27h]
	in al, dx
	mov byte ptr [bx + 1Eh], al
	mov al, 10h
	out dx, al

sio_write_tx_done:			; 0AAF1
	call pic_send_eoi_command
	jmp near ptr xios_isr_exit_iret
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_b_ctrl_block
	jmp near ptr xios_sio_isr_rx_check

xios_serial_isr:
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_a_ctrl_block

xios_sio_isr_rx_check:			; 0AB06
	mov dx, word ptr [bx + 23h]
	in al, dx
	push ax
	call pic_send_eoi_command
	pop ax
	cmp byte ptr [bx + 1Dh], 1
	jne xios_sio_isr_rx_check__sio_isr_rx_signal
	push ax
	and ax, word ptr 7Fh		; 0AB16  25 7F 00
	cmp al, 13h
	pop ax
	jne xios_sio_isr_rx_check__sio_isr_rx_store
	or byte ptr [bx + NVM_MDISK_SIZE], 2

xios_sio_isr_rx_check__sio_isr_rx_read:	; 0AB22
	jmp near ptr xios_isr_exit_iret

xios_sio_isr_rx_check__sio_isr_rx_store:	; 0AB25
	cmp al, 11h
	jne xios_sio_isr_rx_check__sio_isr_rx_advance
	test byte ptr [bx + NVM_MDISK_SIZE], 2
	je xios_sio_isr_rx_check__sio_isr_rx_read
	and byte ptr [bx + NVM_MDISK_SIZE], 0FDh
	test byte ptr [bx + NVM_MDISK_SIZE], 1
	je xios_sio_isr_rx_check__sio_isr_rx_read
	call sio_tx_byte_from_buffer
	jmp short xios_sio_isr_rx_check__sio_isr_rx_read

xios_sio_isr_rx_check__sio_isr_rx_advance:	; 0AB3E
	cmp word ptr [bx + 8], 21h
	jne xios_sio_isr_rx_check__sio_isr_rx_signal
	or byte ptr [bx + NVM_MDISK_SIZE], 10h
	test byte ptr [bx + NVM_MDISK_SIZE], 1
	je xios_sio_isr_rx_check__sio_isr_rx_signal
	push ax
	push dx
	mov dx, PORT_ISBX_MCS0_02

xios_sio_isr_rx_check__sio_isr_rx_poll:	; 0AB53
	in al, dx
	and al, 1
	je xios_sio_isr_rx_check__sio_isr_rx_poll
	pop dx
	call sio_tx_byte_from_buffer
	pop ax

xios_sio_isr_rx_check__sio_isr_rx_signal:	; 0AB5D
	cmp word ptr [bx + 8], 0
	ja xios_sio_isr_rx_check__sio_isr_done
	inc byte ptr cs:[crt_timer_flag]
	jmp short xios_sio_isr_rx_check__sio_isr_rx_read

xios_sio_isr_rx_check__sio_isr_done:	; 0AB6A
	mov si, word ptr [bx + 6]
	push es
	mov es, word ptr [bx]
	mov byte ptr es:[si], al
	pop es
	inc word ptr [bx + 6]
	mov ax, word ptr [bx + 2]
	dec ax
	and word ptr [bx + 6], ax
	dec word ptr [bx + 8]
	test byte ptr [bx + NVM_DISK_BUFFERS], 4
	je xios_sio_isr_rx_check__sio_isr_rx_read
	mov dx, word ptr [bx + NVM_FLOPPY_TIMEOUT]
	push bx
	call rtm_set_flag
	pop bx
	and byte ptr [bx + NVM_DISK_BUFFERS], 0FBh
	jmp near ptr xios_isr_exit_dispatch
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_b_ctrl_block
	jmp near ptr xios_sio_isr_rx_check__sio_rx_ret_stub
	call xios_switch_to_priv_stack
	mov bx, offset sio_chan_a_ctrl_block

xios_sio_isr_rx_check__sio_rx_ret_stub:	; 0ABA5
	mov dx, word ptr [bx + 25h]
	mov al, 1
	out dx, al
	in al, dx
	mov byte ptr [bx + 1Fh], al
	mov al, 30h
	out dx, al
	jmp near ptr sio_write_tx_done

pic_send_eoi_command:			; 0ABB5
	mov dx, PORT_PCB_EOI
	mov ax, PCB_EOI_NONSPEC
	out dx, ax
	ret

sio_get_channel_b_struct:		; 0ABBD
	mov dx, 2
	mov bx, offset sio_chan_a_ctrl_block
	ret

int28_fn_18_reserved:			; 0ABC4
	mov bx, offset sio_chan_a_ctrl_block
	mov byte ptr [bx + 1Dh], dl
	ret
		dw sio_chan_b_ctrl_block
		dw sio_chan_a_ctrl_block
sio_chan_b_ctrl_block   db 20 dup (0)	; +0x00 runtime-felter (buf-ptr/-size/count)
	; +0x14 fælles SIO-konfiguration (WR3-WR5 og timing)
	db 0Dh				; WR3: Rx 8 bit/char, Rx enable
	db 00h				; WR3 high byte
	db 0Eh				; WR4: 16× clock, 1 stop bit, no parity
	db 00h				; WR4 high byte
	db 11h				; WR5: Tx 8 bit/char, Tx enable, DTR
	db 00h				; WR5 high byte
	db 01h				; Tx-timeout tæller
	db 01h				; Rx-timeout tæller
	db 00h, 00h			; reserveret
	db 00h, 00h			; +0x1E: Rx buffer pointer (uinitialiseret)
	db 7Fh, 14h, 00h		; +0x20: Rx buffer size + flags
	; +0x23 kanal B specifikke parametre
	db 0FEh				; kanal B WR0 reset
	db 02h				; kanal B adresse (port B)
	db 00h				; kanal B status
	db 03h				; kanal B WR0 register select
	db 00h				; kanal B WR0 high
	db 03h				; kanal B init sekvens tæller
sio_chan_a_ctrl_block   dw 0000h	; SIO kanal A kontrolblok-pointer (sættes ved init)
sio_chan_a_rx_buf_size  db 6 dup (0)
sio_chan_a_tx_buf_size  dw 0000h	; SIO kanal A sendbuffer størrelse i bytes (0=ikke sat)
sio_chan_b_rx_buf_ptr   dw 0000h	; SIO kanal B modtagebuffer pointer (sættes ved init)
sio_chan_b_rx_buf_size  db 6 dup (0)
sio_chan_b_tx_buf_size  db 00h		; Tx buffer størrelse (0 = ingen Tx buffer)
	; +0x13 fælles SIO-konfiguration (kanal A — samme som kanal B)
	db 00h				; WR3 low byte (Rx disabled ved init)
	db 0Dh				; WR3: Rx 8 bit/char, Rx enable
	db 00h				; WR3 high byte
	db 0Eh				; WR4: 16× clock, 1 stop bit, no parity
	db 00h				; WR4 high byte
	db 11h				; WR5: Tx 8 bit/char, Tx enable, DTR
	db 00h				; WR5 high byte
	db 01h				; Tx-timeout
	db 01h				; Rx-timeout
	db 00h, 00h			; reserveret
	db 00h, 00h			; Rx buffer pointer
	db 7Fh, 14h, 00h		; Rx buffer size + flags
	; +0x23 kanal A specifikke parametre
	db 00h				; WR0: ingen reset (kanal A)
	db 03h				; WR0 register select
	db 02h				; kanal A adresse (port A)
	db 03h				; init sekvens tæller
	db 02h				; kanal A variant
	db 03h				; init sekvens slut
io_poll:				; 0AC21
	cmp dl, 2
	jne floppy_ack_done
	push dx

floppy_ack:				; 0AC27
	mov dx, PORT_PRN_RESERVE
	mov al, 0FFh
	out dx, al
	in al, dx
	and al, 80h
	pop dx
	jne floppy_ack__floppy_ack_wait
	mov al, 0FFh
	mov bl, al			; 0AC35
	jmp near ptr floppy_ack_ret

floppy_ack__floppy_ack_wait:		; 0AC3A
	mov al, 0
	mov bl, al			; 0AC3C
	jmp near ptr floppy_ack_ret

floppy_ack_done:			; 0AC41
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
	mov bl, al			; 0AC55
	jmp near ptr floppy_ack_ret

floppy_ack_done__floppy_ack_signal:	; 0AC5A
	mov al, 0
	mov bl, al			; 0AC5C

floppy_ack_ret:				; 0AC5E
	ret




io_list:
	push cx
	push dx
	call io_listst
	pop dx
	pop cx
	or ax, ax			; 0AC66
	jne io_list__list_out_done
	push ds
	push es
	push cx
	push dx
	push cs
	pop ds
	mov si, word ptr cs:[sysdat_rlr]
	mov es, word ptr [si + PD_UDA]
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
	mov es, word ptr [bx + PD_UDA]
	mov cx, RTM_SVC_PROC_READY
	call rtm_process_svc_call
	pop es
	pop ds
	ret

io_list__list_out_poll:			; 0AC9F
	cmp al, '3'
	jne io_list
	ret

io_list__list_out_done:			; 0ACA4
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
	mov al, cl			; 0ACD1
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
	mov al, byte ptr [bx + NVM_FLOPPY_TIMEOUT]
	cmp al, 5
	jae prn_dpc_out__prn_dpc_poll
	mov al, 5

prn_dpc_out__prn_dpc_poll:		; 0ACF3
	mov byte ptr cs:[xios_prn_reserve_timer], al
	pop ds
	sti
	jmp near ptr prn_centronics_poll

prn_dpc_done:				; 0ACFC
	cmp dl, 1
	jne prn_centronics_poll
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + 0Dh]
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
	mov al, cl			; 0AD20
	mov dx, PORT_PRN_DATA
	out dx, al
	mov al, 89h
	mov dx, PORT_PRN_CTRL
	out dx, al
	mov al, 88h
	out dx, al

prn_centronics_poll:			; 0AD2F
	ret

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
	mov al, byte ptr [bx + NVM_FLOPPY_TIMEOUT]
	cmp al, 5
	jae io_listst__listst_poll_ret
	mov al, 5

io_listst__listst_poll_ret:		; 0AD5E
	mov byte ptr cs:[xios_prn_reserve_timer], al
	pop ds
	sti

floppy_status_check:			; 0AD64
	mov dx, PORT_DPC_PRN_CTRL
	in al, dx
	test al, 10h
	jne floppy_status_ret
	test al, 8
	je floppy_status_ret
	jmp near ptr floppy_status_done

floppy_status_wait:			; 0AD73
	cmp dl, 1
	jne floppy_status_ret
	jmp near ptr con_status_poll

floppy_status_signal:			; 0AD7B
	mov dx, PORT_PRN_CTRL
	in al, dx
	test al, 10h
	jne floppy_status_ret
	test al, 8
	je floppy_status_ret

floppy_status_done:			; 0AD87
	mov ax, 0FFFFh
	ret

floppy_status_ret:			; 0AD8B
	xor ax, ax			; 0AD8B
	ret

con_status_poll:			; 0AD8E
	mov dx, PORT_ISBX_MCS0_02
	in al, dx
	test al, 80h			; bit 7 = iSBX printer klar-status
	mov ax, 0FFFFh
	jne con_status_poll__ret
	inc ax
con_status_poll__ret:			; 0AD9A
	ret

prn_strobe_isr:
	call xios_switch_to_priv_stack
	mov al, 80h
	mov dx, PORT_PRN_CTRL
	out dx, al
	call eoi_helper
	mov dx, 0Ch
	call rtm_set_flag
	jmp near ptr xios_isr_exit_dispatch

xios_crt_isr:
	call xios_switch_to_priv_stack
	mov al, 80h
	mov dx, PORT_DPC_PRN_CTRL
	out dx, al
	call eoi_helper
	mov dx, 19h
	call rtm_set_flag
	jmp near ptr xios_isr_exit_dispatch


XIOS ENDS
END
