; =============================================================================
; RC759 Piccoline XIOS (v1.0) — RTC (MM58167A), iSBX og fejlhåndtering (v1.0)
; =============================================================================

; -----------------------------------------------------------------------------
; INT 28h fn 3: Returnerer ES:SI -> NVRAM-konfigurationstabel i SYSDAT.
; -----------------------------------------------------------------------------
int28_fn_03_get_nvram:
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov si, offset xios_nvram_table
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 4: Returnerer ES:SI -> autokonfigurationstabel i SYSDAT.
; -----------------------------------------------------------------------------
int28_fn_04_get_autoconfig:
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov si, offset xios_autoconfig_table
	ret

; -----------------------------------------------------------------------------
; System-tick og 1-sekunds RTC ISR: opdaterer 32-bit tick-tæller, skifter til privat stak,
; udfører periodiske drev-/skærmkald, sender EOI til 8259A/80186 og sætter RTM-flag 2.
; -----------------------------------------------------------------------------
rtc_irq_handler:
	push ax
	inc word ptr cs:[xios_tick_low]
	jne rtc_1sec_isr
	inc word ptr cs:[xios_tick_high]
rtc_1sec_isr:
	mov byte ptr cs:[crt_vsync_counter], 00h
	mov word ptr cs:[xios_saved_ss], ss
	mov word ptr cs:[xios_saved_sp], sp
	mov ax, cs
	mov ss, ax
	mov sp, offset xios_saved_stack_guard
	push ds
	push bp
	push bx
	push cx
	push di
	push dx
	push es
	push si
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	call crt_blank_tick
	call fdc_motor_timeout_tick
	call fdc_check_door_all_drives
	call dpc_release_shared_devices
	mov bx, offset xios_autoconfig_table
	cmp byte ptr [bx + 0Ch], 0FFh
	je rtc_1sec_isr__notify
	mov al, 10h
	call rtc_read_reg
	jmp short rtc_1sec_isr__done
rtc_1sec_isr__notify:
	mov al, 07h
	mov ah, 0C4h
	call rtc_write_reg
rtc_1sec_isr__done:
	mov al, 20h
	out PORT_PIC_CMD, al
	mov dx, PORT_PCB_EOI
	mov ax, 8000h
	out dx, ax
	mov dx, 0002h
	call rtm_set_flag
	pop si
	pop es
	pop dx
	pop di
	pop cx
	pop bx
	pop bp
	pop ds
	mov ss, word ptr cs:[xios_saved_ss]
	mov sp, word ptr cs:[xios_saved_sp]
	pop ax
	iret
	db 96 dup (0)
xios_saved_stack_guard:
	db 00h, 00h
xios_saved_ss:
	db 00h, 00h
xios_saved_sp:
	db 00h, 00h
xios_tick_low:
	db 00h, 00h
xios_tick_high:
	db 00h, 00h

; -----------------------------------------------------------------------------
; Skriver værdi AH til MM58167A RTC-register AL (0..1Fh) med 4x NOP skrivepuls-ventetid.
; -----------------------------------------------------------------------------
rtc_write_reg:
	mov dx, 005Ch
	and al, 1Fh
	out dx, al
	sub dx, 0002h
	xchg ah, al
	out dx, al
	xchg ah, al
	add dx, 0002h
	or al, 40h
	out dx, al
	nop
	nop
	nop
	nop
	and al, 1Fh
	out dx, al
	ret

; -----------------------------------------------------------------------------
; Læser MM58167A RTC-register AL via PORT_RTC_ADDR med read-puls og returnerer data i AL.
; -----------------------------------------------------------------------------
rtc_read_reg:
	mov dx, 005Ch
	or al, 80h
	out dx, al
	or al, 0A0h
	out dx, al
	nop
	nop
	nop
	nop
	xchg ah, al
	in al, dx
	xchg ah, al
	and al, 9Fh
	out dx, al
	xchg ah, al
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 12: Sender lydbyte DL til SN76489A lydgenerator via RTC/lyd I/O-bussen.
; -----------------------------------------------------------------------------
int28_fn_12_sound:
	mov ah, dl
	in al, 56h
	call io_bus_delay
	xor al, al
	out 5Ch, al
	call io_bus_delay
	xchg ah, al
	out 5Ah, al
	call io_bus_delay
	out PORT_SOUND, al
	call io_bus_delay
	ret

; -----------------------------------------------------------------------------
; Kort bus-forsinkelsesløkke (30 iterationer) mellem langsomme RTC/SN76489A I/O-adgange.
; -----------------------------------------------------------------------------
io_bus_delay:
	mov cx, 001Eh
io_bus_delay__loop:
	loop io_bus_delay__loop
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 19: Returnerer 32-bit tick-tæller i DX:AX/BX og VSYNC-deltæller i CX.
; -----------------------------------------------------------------------------
int28_fn_19_timer:
	mov dx, word ptr cs:[xios_tick_high]
	mov ax, word ptr cs:[xios_tick_low]
	mov cl, byte ptr cs:[crt_vsync_counter]
	xor ch, ch
	mov bx, ax
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 23: Returnerer seriel kanals statusord i AX ud fra kanalindeks CL (0 eller 1).
; -----------------------------------------------------------------------------
int28_fn_23_isbx_status:
	cmp cl, 00h
	jne isbx_status_chan1
	mov bx, offset sio_chan_b_ctrl_block
	jmp short isbx_status_read
isbx_status_chan1:
	mov bx, offset sio_chan_a_ctrl_block
isbx_status_read:
	add bx, 0100h
	mov al, byte ptr [bx + 0110h]
	mov ah, byte ptr [bx + 0111h]
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 24: Initialiserer iSBX351 8253-baudrate og 8251A USART ud fra parameterblok og NVRAM.
; -----------------------------------------------------------------------------
int28_fn_24_isbx_init:
	push bp
	mov bp, sp
	add bp, 0002h
	les di, dword ptr [bp + 0Ah]
	mov bl, byte ptr es:[di + 03h]
	xor bh, bh
	shl bx, 1
	mov ax, word ptr cs:[bx + isbx_baud_divisor_table]
	push ax
	mov dx, PORT_ISBX_MCS1_06
	mov al, 0B6h
	out dx, al
	pop ax
	mov dx, PORT_ISBX_MCS1_04
	out dx, al
	xchg ah, al
	out dx, al
	mov cl, byte ptr es:[di + 05h]
	xor ch, ch
	add di, 0006h
	cmp cx, 0000h
	je isbx_init_exit
	mov bx, offset xios_nvram_table
isbx_init_reg_loop:
	mov al, byte ptr es:[di]
	inc di
	mov ah, byte ptr es:[di]
	inc di
	cmp al, 03h
	jne isbx_init_chk_wr4
	mov byte ptr [bx + 11h], ah
	jmp short isbx_init_reg_next
isbx_init_chk_wr4:
	cmp al, 04h
	jne isbx_init_chk_wr5
	mov byte ptr [bx + 0Eh], ah
	jmp short isbx_init_reg_next
isbx_init_chk_wr5:
	cmp al, 05h
	jne isbx_init_reg_next
	mov byte ptr [bx + 0Fh], ah
isbx_init_reg_next:
	loop isbx_init_reg_loop
	mov dx, PORT_ISBX_MCS0_02
	mov al, 40h
	out dx, al
	push bx
	mov al, byte ptr [bx + 0Eh]
	mov bl, byte ptr [bx + 11h]
	mov cl, 06h
	shr bl, cl
	cmp bl, 01h
	je isbx_init_7bits
	cmp bl, 02h
	jne isbx_init_write_mode
	mov bl, 01h
	jmp short isbx_init_write_mode
isbx_init_7bits:
	mov bl, 02h
isbx_init_write_mode:
	mov cl, 02h
	shl bl, cl
	or bl, 02h
	mov cl, 04h
	shl al, cl
	or al, bl
	out dx, al
	pop bx
	mov al, byte ptr [bx + 11h]
	mov cl, 02h
	shl al, cl
	mov bl, byte ptr [bx + 0Fh]
	test bl, 80h
	je isbx_init_chk_sbrk
	or al, 02h
isbx_init_chk_sbrk:
	test bl, 10h
	je isbx_init_chk_txen
	or al, 08h
isbx_init_chk_txen:
	test bl, 08h
	je isbx_init_chk_rts
	or al, 01h
isbx_init_chk_rts:
	test bl, 02h
	je isbx_init_write_cmd
	or al, 20h
isbx_init_write_cmd:
	or al, 10h
	out dx, al
isbx_init_exit:
	pop bp
	ret
	db 0A8h, 03h, 70h, 02h, 0AAh, 01h, 38h, 01h
	db 9Ch, 00h, 4Eh, 00h, 27h, 00h, 13h, 00h
	db 0Ah, 00h, 05h, 00h, 05h, 00h, 88h, 13h
	db 05h, 0Dh, 0E1h, 08h, 83h, 06h, 41h, 03h
	db 0A0h, 01h, 0D0h, 00h, 68h, 00h, 34h, 00h
	db 1Ah, 00h

; -----------------------------------------------------------------------------
; 8253 PIT baudrate-divisortabel (10 ord) til iSBX351 seriel multimodul.
; -----------------------------------------------------------------------------
isbx_baud_divisor_table:
	db 00h, 04h, 00h, 04h, 0BAh, 02h, 00h, 02h
	db 00h, 01h, 80h, 00h, 40h, 00h, 20h, 00h
	db 10h, 00h, 08h, 00h

; -----------------------------------------------------------------------------
; Hurtig blokkopiering (rep movsb + iret) kaldt via diagnose-/systemvektor.
; -----------------------------------------------------------------------------
diag_fast_movsb_iret:
	db 0F3h, 0A4h, 0CFh

; -----------------------------------------------------------------------------
; Hurtig ord-blokkopiering (rep movsw + iret) kaldt via diagnose-/systemvektor.
; -----------------------------------------------------------------------------
diag_fast_movsw_iret:
	db 0F3h, 0A5h, 0CFh

; -----------------------------------------------------------------------------
; Sætter CF=1 og hopper til CPU reset-vektor FFFF:0000.
; -----------------------------------------------------------------------------
diag_reset_jmp:
	stc
	jmp dword ptr cs:[diag_abort_hook_target]
diag_abort_hook_target:
	db 00h, 00h, 0FFh, 0FFh

; -----------------------------------------------------------------------------
; Uventet interrupt-handler: formaterer 'Interrupt=<nr> <proces> <CS:IP>', udskriver og genaktiverer proces.
; -----------------------------------------------------------------------------
isbx_irq_handler:
	cli
	mov ax, cs
	mov es, ax
	mov ds, ax
	mov si, word ptr cs:[0068h]
	mov bp, word ptr [si + 10h]
	lea si, [si + 08h]
	mov di, offset xios_diag_slot_process
	mov cx, 0004h
	rep movsw
	pop ax
	db 2Dh, 01h, 00h			; sub ax, 1
	mov di, offset xios_diag_slot_int_num
	call hex_to_ascii_word
	pop ax
	pop ax
	pop ax
	mov di, offset xios_diag_slot_ip
	call hex_to_ascii_word
	pop ax
	mov di, offset xios_diag_slot_cs
	call hex_to_ascii_word
	mov si, offset xios_diag_str_interrupt
	mov es, bp
	call io_statline_prompt_key
	mov bx, word ptr cs:[0068h]
	and word ptr [bx + 06h], 0FDFDh
	mov cx, 008Fh
	mov dx, 0FFFFh
	jmp near ptr xios_rtm_svc_call
xios_diag_str_interrupt:
	db '"Interrupt='
xios_diag_slot_int_num:
	db '      '
xios_diag_slot_process:
	db '         '
xios_diag_slot_cs:
	db '    :'
xios_diag_slot_ip:
	db 20h, 20h, 20h, 20h

; -----------------------------------------------------------------------------
; Konverterer 16-bit ord i AX (eller byte/nibble) til hex-ASCII ved ES:DI.
; -----------------------------------------------------------------------------
hex_to_ascii_word:
	cld
	push ax
	mov al, ah
	call hex_to_ascii_byte
	pop ax
hex_to_ascii_byte:
	push ax
	mov cl, 04h
	shr al, cl
	call hex_to_ascii_nibble
	pop ax
hex_to_ascii_nibble:
	and al, 0Fh
	add al, 90h
	daa
	adc al, 40h
	daa
	stosb
	ret

; -----------------------------------------------------------------------------
; RC759 Piccoline v1.0 opstartsbanner og hardware-statusstrenge.
; -----------------------------------------------------------------------------
xios_boot_banner:
	db 'PICCOLINE XIOS Version 1.0 Maj 1984'
	db 0Dh, 0Ah, 0Ah
boot_msg_main_memory:
	db '      K bytes hoved lager'
	db 0Dh, 0Ah, 00h
boot_msg_user_memory:
	db '      K bytes bruger lager'
	db 0Dh, 0Ah, 00h
boot_msg_floppy_drives:
	db '      Diskette station(er)'
	db 0Dh, 0Ah, 00h
	db '      Winchester disk station(er)'
	db 0Dh, 0Ah, 00h
	db '      Data buffer(e)'
	db 0Dh, 0Ah, 00h
	db '      Katalog buffer(e)'
	db 0Dh, 0Ah, 00h
boot_msg_mdisk_kbytes:
	db '      K bytes M-disk'
	db 0Dh, 0Ah, 00h
	db 'Winchester disk  X er ikke initialiseret'
	db 0Dh, 0Ah, 00h
	db 'Winchester disk  x har d}rlig konfigurations sektor'
	db 0Dh, 0Ah, 00h
xios_saved_fkeys_buf:
	db 1086 dup (0)
xios_statline_buf_1:
	db 256 dup (0)
xios_statline_buf_2:
	db 768 dup (0)
xios_statline_buf_3:
	db 390 dup (0)
crt_rom_font_ptr:
	db 00h, 00h, 0F8h, 0FFh

; -----------------------------------------------------------------------------
; Initialiserer Intel 82730 CRTC, DMA-deskriptorer, font-RAM og 4 konsolers skærmbuffere ved boot.
; -----------------------------------------------------------------------------
crt_init_hardware_display:
	push cs
	pop ds
	cld
	mov bx, offset xios_autoconfig_table
	mov dx, word ptr [bx + 0Ah]
	mov cl, 0Ch
	shl dx, cl
	mov es, dx
	mov di, word ptr [bx + 08h]
	mov byte ptr es:[di + 01h], 05h
	mov dx, cs
	mov ax, offset crt_82730_cb_status
	call crt_seg_off_to_20bit
	add di, 000Eh
	stosw
	mov ax, cx
	stosw
	mov dx, PORT_CRT_CA
	out dx, al
	push cs
	pop es
	mov di, offset crt_82730_line_desc_table
	mov ax, offset crt_82730_buf1_hdr
	call crt_82730_store_cs_far_ptr
	mov ax, offset crt_82730_buf2_hdr
	call crt_82730_store_cs_far_ptr
	mov di, offset crt_82730_dpb_desc_table
	mov ax, offset crt_82730_text_timing_block
	call crt_82730_store_cs_far_ptr
	mov ax, offset crt_dma_desc_block
	call crt_82730_store_cs_far_ptr
	mov ax, offset crt_82730_buf_tail_desc
	push ax
	mov di, offset crt_82730_buf1_hdr
	call crt_82730_store_cs_far_ptr
	pop ax
	mov di, offset crt_82730_buf2_hdr
	call crt_82730_store_cs_far_ptr
	mov ax, word ptr cs:[crt_vram_page0_seg]
	mov es, ax
	xor di, di
	mov cx, offset sio_tx_isr_b__stack_save
	mov al, 0FFh
	xor ah, ah
	rep stosw
	push ds
	mov ax, word ptr cs:[crt_vram_page0_seg]
	mov es, ax
	lds bx, dword ptr cs:[crt_rom_font_ptr]
	lds si, dword ptr [bx]
	lodsb
crt_init_upload_font_loop:
	mov cl, 05h
	xor ah, ah
	shl ax, cl
	mov di, ax
	mov cl, 0Ah
	xor ch, ch
	mov al, 0FFh
crt_init_upload_font_scanlines:
	mov ah, byte ptr [si]
	stosw
	inc si
	loop crt_init_upload_font_scanlines
	lodsb
	or al, al
	jne crt_init_upload_font_loop
	mov ax, es
	mov ds, ax
	xor si, si
	mov di, 2000h
	mov cx, offset fdc_stats_recal_errors_tail
	rep movsw
	pop ds
	call crt_load_text_palette
	mov dx, word ptr cs:[xt_alloc]
	mov word ptr cs:[crt_vram_text_seg], dx
	mov es, dx
	mov cx, 0004h
	mov bx, offset crt_ccb_0
	xor di, di
crt_init_con_loop:
	xor si, si
	push cx
	mov cx, 0019h
	mov word ptr [bx + 36h], di
crt_init_row_loop:
	mov word ptr [bx + si], di
	push cx
	mov cx, 0050h
	mov ax, 6020h
	cld
	rep stosw
	mov ax, 8200h
	stosw
	inc si
	inc si
	pop cx
	loop crt_init_row_loop
	add bx, 0049h
	pop cx
	loop crt_init_con_loop
	push ds
	pop es
	mov di, offset xios_saved_fkeys_buf
	xor ax, ax
	mov cx, 04E2h
	rep stosw
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + 13h]
	mov dl, al
	and al, 01h
	mov byte ptr cs:[vmenu_cur_blink], al
	mov byte ptr cs:[crt_82730_text_drm_params], al
	mov cl, 04h
	shr dl, cl
	dec dl
	cmp dl, 09h
	jbe crt_init_store_font_height
	mov dl, 09h
crt_init_store_font_height:
	mov byte ptr cs:[vmenu_cur_height], dl
	mov ah, 09h
	mov al, 0Ah
	sub ah, dl
	mov word ptr cs:[crt_82730_text_mode_params], ax
	mov al, 00h
	test byte ptr [bx + 12h], 0F0h
	je crt_init_store_scroll_mode
	mov al, 01h
crt_init_store_scroll_mode:
	mov byte ptr cs:[vmenu_soft_scroll], al
crt_init_wait_cb:
	cmp byte ptr cs:[crt_82730_cb_status], 01h
	je crt_init_wait_cb
	mov ah, 04h
	call crt_82730_send_cmd
	mov ah, 06h
	call crt_82730_send_cmd
	mov bx, offset crt_ccb_0
	call crt_switch_active_window
	call io_statline_clear
	mov dx, 0FF5Eh
	mov ax, 0200h
	sub dx, 0002h
	out dx, ax
	sub dx, 0002h
	out dx, ax
	ret
rtc_time_buf_header:
	db 00h, 00h, 00h
rtc_dec_divisors:
	db 10h, 27h, 0E8h, 03h, 64h, 00h, 0Ah, 00h
	db 01h, 00h
rtc_day_of_year:
	db 00h, 00h
rtc_is_leap_year:
	db 00h
rtc_cur_day:
	db 01h
rtc_cur_month:
	db 01h
rtc_cur_year:
	db 00h
rtc_days_in_month_norm:
	db 00h, 1Fh, 1Ch, 1Fh, 1Eh, 1Fh, 1Eh, 1Fh
	db 1Fh, 1Eh, 1Fh, 1Eh, 1Fh
rtc_days_in_month_leap:
	db 00h, 1Fh, 1Dh, 1Fh, 1Eh, 1Fh, 1Eh, 1Fh
	db 1Fh, 1Eh, 1Fh, 1Eh, 1Fh
rtc_saved_timer_params:
	db 12 dup (0)
rtc_timer_params:
	db 04h, 00h, 0Ch, 00h, 84h, 03h

; -----------------------------------------------------------------------------
; Læser klokkeslæt og dato fra MM58167A RTC til SYSDAT (tod_sec/min/hr) samt rtc_cur_month/day.
; -----------------------------------------------------------------------------
rtc_read_tod_mm58167:
	push es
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
	mov al, 07h
	call rtc_read_reg
	call rtc_bcd_to_bin
	mov byte ptr cs:[rtc_cur_month], al
	mov al, 06h
	call rtc_read_reg
	call rtc_bcd_to_bin
	mov byte ptr cs:[rtc_cur_day], al
	pop es
	ret

; -----------------------------------------------------------------------------
; Konverterer 2-cifret pakket BCD i AL til binær værdi i AX.
; -----------------------------------------------------------------------------
rtc_bcd_to_bin:
	mov ah, al
	and ah, 0F0h
	mov cl, 04h
	shr ah, cl
	and al, 0Fh
	mov bl, al
	mov cl, 0Ah
	mov al, ah
	mul cl
	add al, bl
	xor ah, ah
	ret

; -----------------------------------------------------------------------------
; Læser klokkeslæt og dato fra alternativ RTC (CDP1879) til SYSDAT og rtc_cur_month/day.
; -----------------------------------------------------------------------------
rtc_read_tod_cdp1879:
	push es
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
	and al, 7Fh
	mov byte ptr es:[bx + 80h], al
	mov al, 06h
	call rtc_read_reg
	call rtc_bcd_to_bin
	mov byte ptr cs:[rtc_cur_month], al
	mov al, 05h
	call rtc_read_reg
	call rtc_bcd_to_bin
	mov byte ptr cs:[rtc_cur_day], al
	pop es
	ret

; -----------------------------------------------------------------------------
; Skriver byte CL til NVRAM-adresse AL (bank i AH) og opdaterer NVRAM-checksum på adresse 00h.
; -----------------------------------------------------------------------------
nvram_write_byte:
	push dx
	push bx
	push cx
	push ax
	call nvram_read_byte
	mov bl, al
	mov ah, 00h
	mov al, 00h
	call nvram_read_byte
	mov bh, al
	pop ax
	push ax
	call nvram_select_bank
	pop ax
	mov dx, 0080h
	shl al, 1
	shl al, 1
	xor ah, ah
	add dx, ax
	pop cx
	push cx
	mov al, cl
	mov cl, 04h
	shr al, cl
	out dx, al
	pop cx
	mov al, cl
	and al, 0Fh
	add dx, 0002h
	out dx, al
	sub bl, cl
	add bh, bl
	mov ah, 00h
	call nvram_select_bank
	mov dx, 0080h
	mov al, bh
	mov cl, 04h
	shr al, cl
	out dx, al
	mov al, bh
	and al, 0Fh
	add dx, 0002h
	out dx, al
	pop bx
	pop dx
	ret

; -----------------------------------------------------------------------------
; Læser én byte (to nibbles på lige I/O-porte 80h+AL*4) fra NVRAM-adresse AL i bank AH.
; -----------------------------------------------------------------------------
nvram_read_byte:
	push dx
	push cx
	push ax
	call nvram_select_bank
	mov dx, 0080h
	pop ax
	shl al, 1
	shl al, 1
	xor ah, ah
	add dx, ax
	in al, dx
	add dx, 0002h
	xchg ah, al
	in al, dx
	mov cl, 04h
	shl ah, cl
	and al, 0Fh
	or al, ah
	pop cx
	pop dx
	ret

; -----------------------------------------------------------------------------
; Vælger NVRAM-bank (bits 5:4) i 8255A PPI Port C (0074h) ud fra AH.
; -----------------------------------------------------------------------------
nvram_select_bank:
	mov dx, 0074h
	in al, dx
	and al, 0CFh
	mov cl, 04h
	shl ah, cl
	or al, ah
	out dx, al
	ret
