; =============================================================================
; RC759 Piccoline XIOS (v1.0) — Seriel I/O (SIO) og printerdriver (v1.0)
; =============================================================================

io_auxin:
	jmp near ptr sio_auxin_read_char
io_auxout:
	jmp near ptr sio_auxout_write_char

; -----------------------------------------------------------------------------
; Læs næste tegn fra SIO/iSBX Rx-ringbuffer for enhed DL; vent på RTM-flag ved tom buffer og send XON ved lav vandstand.
; -----------------------------------------------------------------------------
sio_auxin_read_char:
	cmp dl, byte ptr cs:[0C12h]
	jae sio_auxin_read_char__ret
	mov bl, dl
	sub bl, 04h
	xor bh, bh
	cmp bx, 0000h
	je sio_auxin_read_char__wait_rx
	push bx
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + 0Dh]
	and al, 0Fh
	cmp al, 00h
	pop bx
	je sio_auxin_read_char__wait_rx
sio_auxin_read_char__ret:
	ret
sio_auxin_read_char__wait_rx:
	cli
	call sio_check_rx_status
	jne sio_auxin_read_char__xon_check
	push bx
	mov byte ptr [bx + 010Ch], 02h
	mov dx, word ptr [bx + 0106h]
	call rtm_timer_wait
	pop bx
sio_auxin_read_char__xon_check:
	cmp word ptr [bx + 0104h], 00F6h
	jne sio_auxin_read_char__read_byte
	cmp byte ptr [bx + 010Fh], 01h
	jne sio_auxin_read_char__read_byte
	cmp byte ptr [bx + 010Eh], 13h
	jne sio_auxin_read_char__read_byte
	mov al, 11h
	add dx, 02FEh
	out dx, al
	mov byte ptr [bx + 010Eh], 11h
sio_auxin_read_char__read_byte:
	mov si, word ptr [bx + 0100h]
	mov al, byte ptr [bx + si]
	mov ah, 00h
	inc word ptr [bx + 0100h]
	and word ptr [bx + 0100h], 00FFh
	inc word ptr [bx + 0104h]
	sti
	ret

; -----------------------------------------------------------------------------
; Test om SIO Rx-ringbuffer indeholder ulæste tegn (NZ = tegn klar, ZF = tom).
; -----------------------------------------------------------------------------
sio_check_rx_status:
	call sio_get_channel_a_struct
	cmp word ptr [bx + 0104h], 0100h
	mov ax, 0000h
	je sio_check_rx_status__done
	mov ax, 00FFh
sio_check_rx_status__done:
	or ax, ax
	ret

; -----------------------------------------------------------------------------
; Send tegn CL til seriel enhed DL (SIO/iSBX) med Tx-mutex og XON/XOFF-flowkontrol.
; -----------------------------------------------------------------------------
sio_auxout_write_char:
	cmp dl, byte ptr cs:[0C12h]
	jae sio_auxout_write_char__ret
	mov bl, dl
	sub bl, 04h
	xor bh, bh
	cmp bx, 0000h
	push bx
	mov bx, offset xios_nvram_table
	jne sio_auxout_write_char__check_isbx
	cmp byte ptr [bx + 08h], 00h
	pop bx
	je sio_auxout_write_char__send
	jmp short sio_auxout_write_char__ret
sio_auxout_write_char__check_isbx:
	mov al, byte ptr [bx + 0Dh]
	and al, 0Fh
	cmp al, 00h
	pop bx
	je sio_auxout_write_char__send
sio_auxout_write_char__ret:
	ret
sio_auxout_write_char__send:
	call sio_get_channel_a_struct
	push dx
	call sio_tx_mutex_wait
	cmp byte ptr [bx + 010Eh], 00h
	je sio_auxout_write_char__check_xoff
	mov dx, word ptr [bx + 0108h]
	push bx
	push cx
	call rtm_timer_wait
	pop cx
	pop bx
	mov byte ptr [bx + 010Eh], 00h
sio_auxout_write_char__check_xoff:
	call sio_tx_mutex_release
	cli
	cmp byte ptr [bx + 010Dh], 01h
	jne sio_auxout_write_char__tx_byte
	mov byte ptr [bx + 010Dh], 02h
	mov dx, word ptr [bx + 010Ah]
	push bx
	push cx
	call rtm_timer_wait
	pop cx
	pop bx
	mov byte ptr [bx + 010Dh], 00h
sio_auxout_write_char__tx_byte:
	sti
	call sio_tx_mutex_wait
	pop dx
	mov al, cl
	add dx, 02FEh
	out dx, al
	mov dx, word ptr [bx + 0108h]
	push bx
	call rtm_timer_wait
	pop bx
	call sio_tx_mutex_release
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 25 (reserveret): send tegn CL til seriel enhed DL med XON/XOFF-synkronisering.
; -----------------------------------------------------------------------------
int28_fn_25_reserved:
	cmp dl, byte ptr cs:[0C12h]
	jae int28_fn_25_reserved__ret
	mov bl, dl
	sub bl, 04h
	xor bh, bh
	cmp bx, 0000h
	push bx
	mov bx, offset xios_nvram_table
	jne int28_fn_25_reserved__check_isbx
	cmp byte ptr [bx + 08h], 00h
	pop bx
	je int28_fn_25_reserved__send
	jmp short int28_fn_25_reserved__ret
int28_fn_25_reserved__check_isbx:
	mov al, byte ptr [bx + 0Dh]
	and al, 0Fh
	cmp al, 00h
	pop bx
	je int28_fn_25_reserved__send
int28_fn_25_reserved__ret:
	ret
int28_fn_25_reserved__send:
	call sio_get_channel_a_struct
	push dx
	call sio_tx_mutex_wait
	cmp byte ptr [bx + 010Eh], 00h
	je int28_fn_25_reserved__release_mutex
	mov dx, word ptr [bx + 0108h]
	push bx
	push cx
	call rtm_timer_wait
	pop cx
	pop bx
	mov byte ptr [bx + 010Eh], 00h
int28_fn_25_reserved__release_mutex:
	call sio_tx_mutex_release
	jmp near ptr sio_auxout_write_char__tx_byte

; -----------------------------------------------------------------------------
; Vent på SIO Tx-mutex RTM-flag ([bx+0113h]) for at serialisere afsendelse.
; -----------------------------------------------------------------------------
sio_tx_mutex_wait:
	pusha
	mov dx, word ptr [bx + 0113h]
	call rtm_timer_wait
	popa
	ret

; -----------------------------------------------------------------------------
; Frigiv SIO Tx-mutex RTM-flag ([bx+0113h]) efter afsluttet eller initialiseret afsendelse.
; -----------------------------------------------------------------------------
sio_tx_mutex_release:
	pusha
	mov dx, word ptr [bx + 0113h]
	call rtm_set_flag
	popa
	ret
	db 50h, 2Eh, 8Ch, 16h, 40h, 42h
sio_tx_isr_b__stack_save:
	db 2Eh, 89h, 26h, 42h, 42h, 8Ch, 0C8h, 8Eh
	db 0D0h, 0BCh, 3Eh, 42h, 1Eh
	db 'USQWR'
	db 06h, 56h, 0BBh, 48h, 42h, 0BAh, 00h, 03h
	db 0E9h, 20h, 00h

; -----------------------------------------------------------------------------
; SIO Tx-tom ISR på privat stak: sæt Tx-klar RTM-flag og kæd videre via INT 0Eh-vektor.
; -----------------------------------------------------------------------------
sio_irq_handler_a:
	push ax
	mov word ptr cs:[sio_isr_saved_ss], ss
	mov word ptr cs:[sio_isr_saved_sp], sp
	mov ax, cs
	mov ss, ax
	mov sp, offset sio_isr_priv_stack_top
	push ds
	push bp
	push bx
	push cx
	push di
	push dx
	push es
	push si
	mov bx, offset sio_chan_a_ctrl_block
	mov dx, PORT_ISBX_MCS0_02
	mov dx, word ptr [bx + 0108h]
	call rtm_set_flag
sio_isr_exit_chain:
	mov dx, PORT_PCB_EOI
	mov ax, 8000h
	out dx, ax
	pop si
	pop es
	pop dx
	pop di
	pop cx
	pop bx
	pop bp
	pop ds
	mov ss, word ptr cs:[sio_isr_saved_ss]
	mov sp, word ptr cs:[sio_isr_saved_sp]
	pop ax
	jmp dword ptr cs:[0038h]
	db 50h, 2Eh, 8Ch, 16h, 40h, 42h, 2Eh, 89h
	db 26h, 42h, 42h, 8Ch, 0C8h, 8Eh, 0D0h, 0BCh
	db 3Eh, 42h, 1Eh
	db 'USQWR'
	db 06h, 56h, 0BBh, 48h, 42h, 0BAh, 00h, 03h
	db 0E9h, 20h, 00h, 50h, 2Eh, 8Ch, 16h, 40h
	db 42h, 2Eh, 89h, 26h, 42h, 42h, 8Ch, 0C8h
	db 8Eh, 0D0h, 0BCh, 3Eh, 42h, 1Eh
	db 'USQWR'
	db 06h, 56h, 0BBh, 5Dh, 43h, 0BAh, 02h, 03h
	db 8Eh, 0D8h, 0ECh, 88h, 87h, 10h, 01h, 0B0h
	db 10h, 0EEh
sio_isr_exit_iret:
	mov dx, PORT_PCB_EOI
	mov ax, 8000h
	out dx, ax
	pop si
	pop es
	pop dx
	pop di
	pop cx
	pop bx
	pop bp
	pop ds
	mov ss, word ptr cs:[sio_isr_saved_ss]
	mov sp, word ptr cs:[sio_isr_saved_sp]
	pop ax
	iret
	db 50h, 2Eh, 8Ch, 16h, 40h, 42h, 2Eh, 89h
	db 26h, 42h, 42h, 8Ch, 0C8h, 8Eh, 0D0h, 0BCh
	db 3Eh, 42h, 1Eh
	db 'USQWR'
	db 06h, 56h, 0BBh, 48h, 42h, 0BAh, 0FEh, 02h
	db 0E9h, 20h, 00h

; -----------------------------------------------------------------------------
; SIO Rx ISR på privat stak: håndtér XON/XOFF-flowkontrol, gem byte i ringbuffer og væk ventende proces.
; -----------------------------------------------------------------------------
sio_irq_handler_b:
	push ax
	mov word ptr cs:[sio_isr_saved_ss], ss
	mov word ptr cs:[sio_isr_saved_sp], sp
	mov ax, cs
	mov ss, ax
	mov sp, offset sio_isr_priv_stack_top
	push ds
	push bp
	push bx
	push cx
	push di
	push dx
	push es
	push si
	mov bx, offset sio_chan_a_ctrl_block
	mov dx, PORT_ISBX_MCS0_BASE
	mov ds, ax
	in al, dx
	cmp byte ptr [bx + 010Fh], 01h
	jne sio_rx_isr__store_check
	push ax
	db 25h, 7Fh, 00h			; and ax, 0x7f
	cmp al, 13h
	pop ax
	jne sio_rx_isr__check_xon
	cmp byte ptr [bx + 010Dh], 00h
	jne sio_rx_isr__iret
	mov byte ptr [bx + 010Dh], 01h
sio_rx_isr__iret:
	jmp near ptr sio_isr_exit_iret
sio_rx_isr__check_xon:
	cmp al, 11h
	jne sio_rx_isr__high_watermark
	cmp byte ptr [bx + 010Dh], 02h
	jne sio_rx_isr__clear_xoff
	mov dx, word ptr [bx + 010Ah]
	call rtm_set_flag
sio_rx_isr__chain_exit:
	jmp near ptr sio_isr_exit_chain
sio_rx_isr__clear_xoff:
	mov byte ptr [bx + 010Dh], 00h
	jmp short sio_rx_isr__iret
sio_rx_isr__high_watermark:
	cmp word ptr [bx + 0104h], 0021h
	jne sio_rx_isr__store_check
	push ax
	push dx
	mov dx, PORT_ISBX_MCS0_02
sio_rx_isr__poll_txrdy:
	in al, dx
	and al, 01h
	je sio_rx_isr__poll_txrdy
	pop dx
	mov al, 13h
	out dx, al
	pop ax
	mov byte ptr [bx + 010Eh], 13h
sio_rx_isr__store_check:
	cmp word ptr [bx + 0104h], 0000h
	ja sio_rx_isr__store_byte
	inc byte ptr cs:[crt_timer_flag]
	jmp short sio_rx_isr__iret
sio_rx_isr__store_byte:
	mov si, word ptr [bx + 0102h]
	mov byte ptr [bx + si], al
	inc word ptr [bx + 0102h]
	and word ptr [bx + 0102h], 00FFh
	dec word ptr [bx + 0104h]
	cmp byte ptr [bx + 010Ch], 02h
	jne sio_rx_isr__iret
	mov dx, word ptr [bx + 0106h]
	push bx
	call rtm_set_flag
	pop bx
	mov byte ptr [bx + 010Ch], 00h
	jmp short sio_rx_isr__chain_exit
	db 50h, 2Eh, 8Ch, 16h, 40h, 42h, 2Eh, 89h
	db 26h, 42h, 42h, 8Ch, 0C8h, 8Eh, 0D0h, 0BCh
	db 3Eh, 42h, 1Eh
	db 'USQWR'
	db 06h, 56h, 0BBh, 48h, 42h, 0BAh, 00h, 03h
	db 0E9h, 20h, 00h, 50h, 2Eh, 8Ch, 16h, 40h
	db 42h, 2Eh, 89h, 26h, 42h, 42h, 8Ch, 0C8h
	db 8Eh, 0D0h, 0BCh, 3Eh, 42h, 1Eh
	db 'USQWR'
	db 06h, 56h, 0BBh, 5Dh, 43h, 0BAh, 02h, 03h
	db 8Eh, 0D8h, 0B0h, 01h, 0EEh, 0ECh, 88h, 87h
	db 11h, 01h, 0B0h, 30h, 0EEh, 0E9h, 0BDh, 0FEh

; -----------------------------------------------------------------------------
; Returner SIO kanal A/iSBX-kontrolblok i BX og kanal-ID DX=2.
; -----------------------------------------------------------------------------
sio_get_channel_a_struct:
	mov dl, 02h
	mov bx, offset sio_chan_a_ctrl_block
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 18 (reserveret): sæt XON/XOFF-tilstandsbyte ([bx+010Fh] = DL) for kanal CL (0=B, 1=A).
; -----------------------------------------------------------------------------
int28_fn_18_reserved:
	mov bx, offset sio_chan_b_ctrl_block
	cmp cl, 00h
	je int28_fn_18_reserved__set_mode
	cmp cl, 01h
	jne int28_fn_18_reserved__ret
	mov bx, offset sio_chan_a_ctrl_block
int28_fn_18_reserved__set_mode:
	mov byte ptr [bx + 010Fh], dl
int28_fn_18_reserved__ret:
	ret
	db 48 dup (0)
sio_isr_priv_stack_top:
	db 00h, 00h
sio_isr_saved_ss:
	db 00h, 00h
sio_isr_saved_sp:
	db 00h, 00h, 48h, 42h, 5Dh, 43h

; -----------------------------------------------------------------------------
; SIO kanal B kontrolblok inkl. 256-byte indlejret Rx-ringbuffer og RTM-flagnumre (0Dh/0Eh/11h).
; -----------------------------------------------------------------------------
sio_chan_b_ctrl_block:
	db 261 dup (0)
	db 01h, 0Dh, 00h, 0Eh, 00h, 11h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 7Fh, 14h, 00h

; -----------------------------------------------------------------------------
; SIO kanal A/iSBX kontrolblok inkl. 256-byte indlejret Rx-ringbuffer og RTM-flagnumre (0Fh/10h/12h).
; -----------------------------------------------------------------------------
sio_chan_a_ctrl_block:
	db 261 dup (0)
	db 01h, 0Fh, 00h, 10h, 00h, 12h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 7Fh, 15h, 00h

; -----------------------------------------------------------------------------
; DRI XIOS fn (IO_POLL): tjek hardware-reservation for enhed DL=1 (FDC 028Eh) eller DL=2 (printer 0292h).
; -----------------------------------------------------------------------------
io_poll:
	cmp dl, 02h
	jne io_poll__check_fdc
	push dx
	mov dx, PORT_PRN_RESERVE
	mov al, 0FFh
	out dx, al
	in al, dx
	and al, 80h
	pop dx
	jne io_poll__prn_busy
	mov al, 0FFh
	mov bl, al
	jmp near ptr io_poll__ret
io_poll__prn_busy:
	mov al, 00h
	mov bl, al
	jmp near ptr io_poll__ret
io_poll__check_fdc:
	cmp dl, 01h
	jne io_poll__ret
	push dx
	mov dx, PORT_FDC_RESERVE
	mov al, 0FFh
	out dx, al
	in al, dx
	and al, 80h
	pop dx
	jne io_poll__fdc_busy
	mov al, 0FFh
	mov bl, al
	jmp near ptr io_poll__ret
io_poll__fdc_busy:
	mov al, 00h
	mov bl, al
io_poll__ret:
	ret

; -----------------------------------------------------------------------------
; Printer-output for enhed DL (0=Centronics 0250h, 1=iSBX seriel, 2=DPC 028Ah) med strobe-puls og DPC-reservation.
; -----------------------------------------------------------------------------
io_listst:
	cmp dl, 00h
	je prn_v10_centronics_out
	cmp dl, 02h
	jne prn_v10_out__check_isbx
	cli
	cmp byte ptr cs:[dpc_prn_reserve_flag], 0FFh
	mov byte ptr cs:[dpc_prn_reserve_timer], 0Ah
	sti
	je prn_v10_dpc_out__check_ff
	push cx
	call dpc_reserve_printer
	pop cx
prn_v10_dpc_out__check_ff:
	cmp byte ptr cs:[dpc_prn_pending_flag], 0FFh
	jne prn_v10_dpc_out__write
	cmp cl, 0Ch
	je prn_v10_dpc_out__reload_timer
prn_v10_dpc_out__write:
	mov al, cl
	mov dx, PORT_DPC_PRN_DATA
	out dx, al
	mov al, 89h
	mov dx, PORT_DPC_PRN_CTRL
	out dx, al
	mov al, 88h
	out dx, al
	mov cx, 0003h
prn_v10_dpc_out__strobe_delay:
	loop prn_v10_dpc_out__strobe_delay
	mov al, 08h
	out dx, al
	mov dx, 0016h
	call rtm_timer_wait
prn_v10_dpc_out__reload_timer:
	mov byte ptr cs:[dpc_prn_pending_flag], 00h
	cli
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + 14h]
	mov byte ptr cs:[dpc_prn_reserve_timer], al
	pop ds
	sti
	jmp near ptr prn_v10_out__ret
prn_v10_out__check_isbx:
	cmp dl, 01h
	jne prn_v10_out__ret
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + 0Dh]
	and al, 0Fh
	cmp al, 01h
	jne prn_v10_out__ret
	mov dl, 05h
	jmp near ptr sio_auxout_write_char__send
prn_v10_centronics_out:
	mov al, cl
	mov dx, PORT_PRN_DATA
	out dx, al
	mov al, 89h
	mov dx, PORT_PRN_CTRL
	out dx, al
	mov al, 88h
	out dx, al
	mov cx, 0003h
prn_v10_centronics_out__strobe_delay:
	loop prn_v10_centronics_out__strobe_delay
	mov al, 08h
	out dx, al
	mov dx, 000Ch
	call rtm_timer_wait
prn_v10_out__ret:
	ret

; -----------------------------------------------------------------------------
; Printer-statuscheck for enhed DL (0=Centronics, 1=iSBX DSR, 2=DPC); returnerer 0FFFFh hvis klar, ellers 0.
; -----------------------------------------------------------------------------
io_list:
	cmp dl, 00h
	je prn_v10_status__centronics
	cmp dl, 02h
	jne prn_v10_status__check_isbx
	mov dx, PORT_DPC_PRN_CTRL
	in al, dx
	test al, 08h
	mov ax, 0FFFFh
	jne prn_v10_status__ret
	inc ax
	jmp near ptr prn_v10_status__ret
prn_v10_status__check_isbx:
	cmp dl, 01h
	xor ax, ax
	jne prn_v10_status__ret
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + 0Dh]
	and al, 0Fh
	cmp al, 01h
	xor ax, ax
	jne prn_v10_status__ret
	jmp near ptr prn_v10_status__isbx_dsr
prn_v10_status__centronics:
	mov dx, PORT_PRN_CTRL
	in al, dx
	test al, 08h
	mov ax, 0FFFFh
	jne prn_v10_status__ret
	inc ax
prn_v10_status__ret:
	ret
prn_v10_status__isbx_dsr:
	mov dx, PORT_ISBX_MCS0_02
	in al, dx
	test al, 80h
	mov ax, 0FFFFh
	jne prn_v10_status__isbx_ret
	inc ax
prn_v10_status__isbx_ret:
	ret

; -----------------------------------------------------------------------------
; Lokal Centronics-printer ACK ISR: nulstil strobe (0260h), send EOI og sæt RTM-flag 0Ch.
; -----------------------------------------------------------------------------
lpt_irq_handler:
	push ax
	mov word ptr cs:[lpt_isr_saved_ss], ss
	mov word ptr cs:[lpt_isr_saved_sp], sp
	mov ax, cs
	mov ss, ax
	mov sp, offset lpt_isr_priv_stack_top
	push ds
	push bp
	push bx
	push cx
	push di
	push dx
	push es
	push si
	mov al, 80h
	mov dx, PORT_PRN_CTRL
	out dx, al
	mov al, 20h
	out PORT_PIC_CMD, al
	mov dx, PORT_PCB_EOI
	mov ax, 8000h
	out dx, ax
	mov dx, 000Ch
	call rtm_set_flag
	pop si
	pop es
	pop dx
	pop di
	pop cx
	pop bx
	pop bp
	pop ds
	mov ss, word ptr cs:[lpt_isr_saved_ss]
	mov sp, word ptr cs:[lpt_isr_saved_sp]
	pop ax
	iret

; -----------------------------------------------------------------------------
; Ekstern DPC-printer ACK ISR: nulstil strobe (028Ch), send EOI og sæt RTM-flag 16h.
; -----------------------------------------------------------------------------
lpt_ack_irq_handler:
	push ax
	mov word ptr cs:[lpt_isr_saved_ss], ss
	mov word ptr cs:[lpt_isr_saved_sp], sp
	mov ax, cs
	mov ss, ax
	mov sp, offset lpt_isr_priv_stack_top
	push ds
	push bp
	push bx
	push cx
	push di
	push dx
	push es
	push si
	mov al, 80h
	mov dx, PORT_DPC_PRN_CTRL
	out dx, al
	mov al, 20h
	out PORT_PIC_CMD, al
	mov dx, PORT_PCB_EOI
	mov ax, 8000h
	out dx, ax
	mov dx, 0016h
	call rtm_set_flag
	pop si
	pop es
	pop dx
	pop di
	pop cx
	pop bx
	pop bp
	pop ds
	mov ss, word ptr cs:[lpt_isr_saved_ss]
	mov sp, word ptr cs:[lpt_isr_saved_sp]
	pop ax
	iret
	db 48 dup (0)
lpt_isr_priv_stack_top:
	db 00h, 00h
lpt_isr_saved_ss:
	db 00h, 00h
lpt_isr_saved_sp:
	db 00h, 00h

; -----------------------------------------------------------------------------
; Piccoline auto-konfigurationstabel (INT 28h fn 4): kopieres fra Boot-EPROM 0000:0050h ved opstart.
; -----------------------------------------------------------------------------
xios_autoconfig_table:
	db 00h, 00h, 04h, 00h, 00h, 80h, 04h
	db 12 dup (0)
	db 01h, 01h
	db 28 dup (0)

; -----------------------------------------------------------------------------
; Piccoline NVRAM-konfigurationstabel (INT 28h fn 3): indlæses fra CMOS RAM ved opstart og deles af alle moduler.
; -----------------------------------------------------------------------------
xios_nvram_table:
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 66h
	db 00h, 47h, 0AAh, 17h, 61h, 60h, 47h, 0AAh
	db 17h, 61h, 10h, 0E1h, 3Ch, 00h, 00h, 00h
	db 00h, 00h, 02h, 00h, 0FFh
	db 99 dup (0)
