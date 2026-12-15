; =============================================================================
; RC759 Piccoline XIOS (v1.0) — XIOS opstartsinitialisering (v1.0)
; =============================================================================

; -----------------------------------------------------------------------------
; XIOS v1.0 opstartsinitialisering: kopierer autoconfig fra 0000:0050h, validerer/indlæser NVRAM og sætter IVT, RTC, skærm, iSBX, RTM-mutexer, M-disk og fri hukommelse.
; -----------------------------------------------------------------------------
xios_init_entry:
	cli
	cld
	mov word ptr cs:[rtc_time_buf_header], es
	mov si, 0050h
	mov di, offset xios_autoconfig_table
	push ds
	pop es
	push ds
	xor ax, ax
	mov ds, ax
	mov cx, 0030h
	cld
	rep movsb
	pop ds
	mov ax, 0000h
	mov bl, 00h
	mov bh, 03h
	mov cx, 0020h
xios_init__nvram_checksum_loop:
	push ax
	call nvram_read_byte
	add bl, al
	pop ax
	inc al
	loop xios_init__nvram_checksum_loop
	inc ah
	mov al, 00h
	mov cx, 0020h
	dec bh
	jne xios_init__nvram_checksum_loop
	cmp bl, 0AAh
	jne xios_init__check_sys_type
	mov bx, offset xios_nvram_table
	mov ax, 0000h
xios_init__nvram_read_loop:
	push ax
	call nvram_read_byte
	mov byte ptr [bx], al
	inc bx
	pop ax
	inc al
	cmp al, 1Fh
	jne xios_init__nvram_read_loop
	mov al, 00h
	inc ah
	cmp ah, 04h
	jne xios_init__nvram_read_loop
xios_init__check_sys_type:
	mov ah, 03h
	call nvram_select_bank
	mov bx, offset xios_autoconfig_table
	and byte ptr [bx + 17h], 0DFh
	cmp byte ptr [bx + 17h], 50h
	jne xios_init__init_ivt_default
	xor ax, ax
	push ds
	pop es
	mov di, offset rtc_saved_timer_params
	mov cx, 0003h
	mov bx, offset rtc_timer_params
xios_init__save_timer_ivt_loop:
	mov si, word ptr [bx]
	push ds
	mov ds, ax
	movsw
	movsw
	pop ds
	inc bx
	inc bx
	loop xios_init__save_timer_ivt_loop
xios_init__init_ivt_default:
	xor ax, ax
	mov di, ax
	mov es, ax
	mov bx, cs
	mov ax, 5FF0h
	mov cl, 04h
	shr ax, cl
	add bx, ax
	xor ax, ax
	mov cx, 0100h
xios_init__init_ivt_default_loop:
	stosw
	inc ax
	xchg bx, ax
	stosw
	xchg bx, ax
	loop xios_init__init_ivt_default_loop
	mov bx, offset xios_autoconfig_table
	and byte ptr [bx + 17h], 0DFh
	cmp byte ptr [bx + 17h], 50h
	jne xios_init__check_int3_vector
	xor ax, ax
	mov es, ax
	mov si, offset rtc_saved_timer_params
	mov cx, 0003h
	mov bx, offset rtc_timer_params
xios_init__restore_timer_ivt_loop:
	mov di, word ptr [bx]
	movsw
	movsw
	inc bx
	inc bx
	loop xios_init__restore_timer_ivt_loop
xios_init__check_int3_vector:
	mov bx, offset xios_autoconfig_table
	and byte ptr [bx + 17h], 0DFh
	cmp byte ptr [bx + 17h], 50h
	je xios_init__setup_ivt_vectors
	mov bx, cs
	mov di, 000Ch
	mov ax, offset isbx_irq_handler
	stosw
	mov ax, bx
	stosw

; Installerer alle hardware- og software-interruptvektorer (FDC, SIO, tastatur, RTC, CRT, LPT, INT 28h) i IVT og starter RTC.
xios_init__setup_ivt_vectors:
	mov bx, cs
	mov di, 0028h
	mov ax, offset fdc_dma_irq_handler
	stosw
	mov ax, bx
	stosw
	mov di, 002Ch
	mov ax, offset fdc_dma_irq_handler
	stosw
	mov ax, bx
	stosw
	mov di, 0034h
	mov ax, offset sio_irq_handler_b
	stosw
	mov ax, bx
	stosw
	mov di, 003Ch
	mov ax, offset sio_irq_handler_a
	stosw
	mov ax, bx
	stosw
	mov di, 0080h
	mov ax, offset fdc_irq_handler
	stosw
	mov ax, bx
	stosw
	mov di, 0084h
	mov ax, offset kbd_irq_handler
	stosw
	mov ax, bx
	stosw
	mov di, 008Ch
	mov ax, offset rtc_irq_handler
	stosw
	mov ax, bx
	stosw
	mov di, 0088h
	mov ax, offset lpt_ack_irq_handler
	stosw
	mov ax, bx
	stosw
	mov di, 0090h
	mov ax, offset crt_irq_handler
	stosw
	mov ax, bx
	stosw
	mov di, 0098h
	mov ax, offset lpt_irq_handler
	stosw
	mov ax, bx
	stosw
	mov di, 009Ch
	mov ax, offset lpt_irq_handler
	stosw
	mov ax, bx
	stosw
	mov di, 0388h
	mov ax, offset diag_fast_movsb_iret
	stosw
	mov ax, bx
	stosw
	mov di, 038Ch
	mov ax, offset diag_fast_movsw_iret
	stosw
	mov ax, bx
	stosw
	mov di, 00A0h
	mov ax, 0C65h
	stosw
	mov ax, bx
	stosw
	mov bx, offset xios_autoconfig_table
	cmp byte ptr [bx + 0Ch], 0FFh
	je xios_init__rtc_alt_init
	mov ah, 04h
	mov al, 11h
	call rtc_write_reg
	call rtc_read_tod_mm58167
	jmp short xios_init__calc_date_start
xios_init__rtc_alt_init:
	mov dx, 005Ch
	mov al, 07h
	mov ah, 0C4h
	call rtc_write_reg
	call rtc_read_tod_cdp1879

; Beregner antal dage siden 1/1/1978 (CP/M-86 epoke) ud fra RTC og NVRAM, opdaterer år/måned ved årsskifte og skriver resultatet til SYSDAT.
xios_init__calc_date_start:
	mov word ptr cs:[rtc_day_of_year], 0000h
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + 18h]
	call rtc_bcd_to_bin
	mov byte ptr cs:[rtc_cur_year], al
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + 17h]
	cmp al, byte ptr cs:[rtc_cur_month]
	jb xios_init__update_nvram_month
	je xios_init__calc_year_days
	inc byte ptr cs:[rtc_cur_year]
	mov al, byte ptr cs:[rtc_cur_year]
	call v10_binary_to_bcd_byte
	mov byte ptr [bx + 18h], al
	mov cl, al
	mov ah, 00h
	mov al, 18h
	call nvram_write_byte
xios_init__update_nvram_month:
	mov al, byte ptr cs:[rtc_cur_month]
	call v10_binary_to_bcd_byte
	mov cl, al
	mov ah, 00h
	mov al, 17h
	call nvram_write_byte
xios_init__calc_year_days:
	mov ax, 004Eh
xios_init__year_days_loop:
	cmp al, byte ptr cs:[rtc_cur_year]
	je xios_init__check_cur_leap_year
	test al, 03h
	je xios_init__year_days_leap
	add word ptr cs:[rtc_day_of_year], 016Dh
	inc ax
	jmp short xios_init__year_days_loop
xios_init__year_days_leap:
	add word ptr cs:[rtc_day_of_year], 016Eh
	inc ax
	jmp short xios_init__year_days_loop
xios_init__check_cur_leap_year:
	test byte ptr cs:[rtc_cur_year], 03h
	je xios_init__set_cur_leap_year
	mov byte ptr cs:[rtc_is_leap_year], 00h
	jmp short xios_init__calc_month_days
xios_init__set_cur_leap_year:
	mov byte ptr cs:[rtc_is_leap_year], 0FFh
xios_init__calc_month_days:
	mov bx, 0001h
xios_init__month_days_loop:
	cmp bl, byte ptr cs:[rtc_cur_month]
	je xios_init__store_tod_and_crt
	cmp byte ptr cs:[rtc_is_leap_year], 0FFh
	je xios_init__month_days_leap
	mov al, byte ptr cs:[bx + rtc_days_in_month_norm]
	jmp short xios_init__add_month_days
xios_init__month_days_leap:
	mov al, byte ptr cs:[bx + rtc_days_in_month_leap]
xios_init__add_month_days:
	xor ah, ah
	add word ptr cs:[rtc_day_of_year], ax
	inc bx
	jmp short xios_init__month_days_loop
xios_init__store_tod_and_crt:
	mov al, byte ptr cs:[rtc_cur_day]
	xor ah, ah
	add ax, word ptr cs:[rtc_day_of_year]
	push es
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov word ptr es:[007Eh], ax
	pop es
	call crt_init_hardware_display
	mov bx, offset xios_autoconfig_table
	and byte ptr [bx + 17h], 0DFh
	cmp byte ptr [bx + 17h], 50h
	jne xios_init__check_non_rc759_disk
	mov word ptr cs:[xios_mx_low_mem_reserve], 0010h
	jmp short xios_init__init_isbx_serial
xios_init__check_non_rc759_disk:
	cmp byte ptr [bx + 17h], 4Eh
	je xios_init__init_isbx_serial
	mov al, byte ptr [bx + 17h]
	sub al, 41h
	mov byte ptr cs:[004Bh], al

; Initialiserer 8253 PIT (baudrate) og 8251A USART på iSBX-serielporten ud fra NVRAM-opsætningen, hvis iSBX-flaget er sat.
xios_init__init_isbx_serial:
	mov bx, offset xios_nvram_table
	cmp byte ptr [bx + 1Dh], 01h
	jne xios_init__init_rtm_mx_and_mem
	mov dx, 0FF3Ah
	mov al, 0Fh
	out dx, al
	mov dx, 0FF3Eh
	out dx, al
	push bx
	mov bl, byte ptr [bx + 0Dh]
	and bl, 0F0h
	xor bh, bh
	mov cl, 03h
	shr bx, cl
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
	mov dx, PORT_ISBX_MCS0_02
	mov al, 40h
	out dx, al
	pop bx
	mov al, byte ptr [bx + 0Eh]
	mov bl, byte ptr [bx + 11h]
	mov cl, 06h
	shr bl, cl
	cmp bl, 01h
	je xios_init__isbx_parity_even
	cmp bl, 02h
	jne xios_init__isbx_write_mode
	mov bl, 01h
	jmp short xios_init__isbx_write_mode
xios_init__isbx_parity_even:
	mov bl, 02h
xios_init__isbx_write_mode:
	mov cl, 02h
	shl bl, cl
	or bl, 02h
	mov cl, 04h
	shl al, cl
	or al, bl
	out dx, al
	mov cx, 0014h
xios_init__isbx_delay_loop:
	loop xios_init__isbx_delay_loop
	mov al, 37h
	out dx, al
	mov bx, offset sio_chan_a_ctrl_block
	in al, dx
	mov byte ptr [bx + 0110h], al
	mov bx, offset sio_chan_a_ctrl_block
	call sio_tx_mutex_release

; Opretter og frigiver RTM-mutexer (MXsound, MXdma0, MXdma1, MXcass), nulstiller FDC/DPC og udskriver boot-banner samt RAM- og diskettedrevstørrelse.
xios_init__init_rtm_mx_and_mem:
	mov es, word ptr cs:[rtc_time_buf_header]
	mov cl, 86h
	mov dx, offset xios_mx_sound_qcb
	call xios_rtm_svc_call
	mov cl, 87h
	mov dx, offset xios_mx_sound_msg
	call xios_rtm_svc_call
	mov cl, 8Bh
	mov dx, offset xios_mx_sound_msg
	call xios_rtm_svc_call
	mov cl, 86h
	mov dx, offset xios_mx_dma0_qcb
	call xios_rtm_svc_call
	mov cl, 87h
	mov dx, offset xios_mx_dma0_msg
	call xios_rtm_svc_call
	mov cl, 8Bh
	mov dx, offset xios_mx_dma0_msg
	call xios_rtm_svc_call
	mov cl, 86h
	mov dx, offset xios_mx_dma1_qcb
	call xios_rtm_svc_call
	mov cl, 87h
	mov dx, offset xios_mx_dma1_msg
	call xios_rtm_svc_call
	mov cl, 8Bh
	mov dx, offset xios_mx_dma1_msg
	call xios_rtm_svc_call
	mov cl, 86h
	mov dx, offset xios_mx_cass_qcb
	call xios_rtm_svc_call
	mov cl, 87h
	mov dx, offset xios_mx_cass_msg
	call xios_rtm_svc_call
	mov cl, 8Bh
	mov dx, offset xios_mx_cass_msg
	call xios_rtm_svc_call
	mov dx, PORT_FDC_RESERVE
	out dx, al
	mov al, byte ptr cs:[fdc_active_drive_fcr]
	mov dx, PORT_FDC_CTRL
	out dx, al
	mov dx, PORT_FDC_CMD
	in al, dx
	mov dx, PORT_FDC_RELEASE
	out dx, al
	mov dx, PORT_PRN_RELEASE
	out dx, al
	mov bx, offset xios_autoconfig_table
	les di, dword ptr [bx]
	mov ax, es
	mov cl, 06h
	shl ax, cl
	mov cl, 0Ah
	shr di, cl
	add ax, di
	mov word ptr cs:[xios_mx_mem_avail], ax
	mov bx, word ptr cs:[xios_mx_low_mem_reserve]
	sub word ptr cs:[xios_mx_mem_avail], bx
	mov di, offset boot_msg_main_memory
	call v10_boot_format_dec
	mov si, offset xios_boot_banner
	call v10_boot_print_str
	mov bx, offset xios_autoconfig_table
	mov al, byte ptr [bx + 13h]
	xor ah, ah
	or al, al
	je xios_init__skip_winchester_msg
	cmp al, 01h
	jne xios_init__print_floppy_count
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + 01h], 00h
xios_init__print_floppy_count:
	mov di, offset boot_msg_floppy_drives
	call v10_boot_format_dec
	mov si, offset boot_msg_floppy_drives
	call v10_boot_print_str
xios_init__skip_winchester_msg:
	jmp near ptr xios_init__init_mdisk
	db 0BBh, 54h, 46h, 2Eh, 0A0h, 6Eh, 56h, 2Ah
	db 47h, 13h, 74h, 0Eh, 32h, 0E4h, 0BFh, 87h
	db 4Ah, 0E8h, 20h, 01h, 0BEh, 87h, 4Ah, 0E8h
	db 0F1h, 00h

; Reserverer øvre RAM til M-disk (RAM-disk) ud fra NVRAM-størrelsen og initialiserer M-diskens directory med 0E5E5h, hvis der er nok hukommelse.
xios_init__init_mdisk:
	mov bx, offset xios_nvram_table
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov bl, byte ptr [bx + 1Bh]
	mov bh, 00h
	mov cl, 06h
	shl bx, cl
	sub ax, bx
	mov bx, word ptr cs:[0044h]
	mov cl, 06h
	shr bx, cl
	add bx, 0030h
	cmp ax, bx
	ja xios_init__alloc_mdisk
	jmp near ptr xios_init__trim_sysdat_mfl
xios_init__alloc_mdisk:
	mov word ptr cs:[xios_mx_mem_avail], ax
	push es
	mov cl, 06h
	shl ax, cl
	mov word ptr cs:[mdisk_base_seg], ax
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + 1Bh]
	or al, al
	je xios_init__mdisk_pop_es
	xor ah, ah
	mov cl, 06h
	shl ax, cl
	dec ax
	mov word ptr cs:[fdc_dpb_drive_m_params], ax
	inc ax
	mov di, offset boot_msg_mdisk_kbytes
	call v10_boot_format_dec
	mov si, offset boot_msg_mdisk_kbytes
	call v10_boot_print_str
	mov byte ptr cs:[0050h], 0Ch
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + 0Ch], 0C0h
	mov ax, word ptr cs:[mdisk_base_seg]
	mov es, ax
	xor di, di
	mov ax, 0E5E5h
	cmp word ptr es:[di], ax
	je xios_init__mdisk_pop_es
	mov cx, 2000h
	rep stosw
xios_init__mdisk_pop_es:
	pop es

; Afkorter SYSDAT's fri hukommelseskæde (MFL) ved xios_mx_mem_avail og flytter overskydende deskriptorer til MDUL, før interrupts aktiveres.
xios_init__trim_sysdat_mfl:
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov cl, 06h
	shl ax, cl
	mov cx, ax
	mov bx, 005Ah
xios_init__mfl_walk_loop:
	mov si, bx
	mov bx, word ptr [bx]
	test bx, bx
	je xios_init__finish_and_retf
	mov ax, word ptr [bx + 02h]
	add ax, word ptr [bx + 04h]
	cmp ax, cx
	jbe xios_init__mfl_walk_loop
	mov ax, word ptr [bx + 02h]
	sub cx, ax
	jbe xios_init__mfl_unlink_tail
	mov word ptr [bx + 04h], cx
	mov si, word ptr [bx]
	test si, si
	je xios_init__finish_and_retf
	mov word ptr [bx], 0000h
	mov bx, si
	jmp short xios_init__mfl_append_mdul_loop
xios_init__mfl_unlink_tail:
	mov word ptr [si], 0000h
	mov si, bx
xios_init__mfl_append_mdul_loop:
	mov di, bx
	mov bx, word ptr [bx]
	test bx, bx
	jne xios_init__mfl_append_mdul_loop
	mov ax, word ptr cs:[0058h]
	mov word ptr cs:[0058h], si
	mov word ptr [di], ax
xios_init__finish_and_retf:
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov bx, word ptr cs:[0044h]
	mov cl, 06h
	shr bx, cl
	sub ax, bx
	mov di, offset boot_msg_user_memory
	call v10_boot_format_dec
	mov si, offset boot_msg_user_memory
	call v10_boot_print_str
	mov dx, PORT_PCB_IMR
	mov ax, 0041h
	out dx, ax
	mov dx, 0002h
	mov ax, 00A0h
	out dx, ax
	retf

; -----------------------------------------------------------------------------
; Udskriver en NUL-termineret streng ved DS:SI til konsol 0 via io_conout under boot.
; -----------------------------------------------------------------------------
v10_boot_print_str:
	xor dl, dl
v10_boot_print_str__loop:
	mov cl, byte ptr [si]
	test cl, cl
	je v10_boot_print_str__done
	push dx
	push si
	call io_conout
	pop si
	pop dx
	inc si
	jmp short v10_boot_print_str__loop
v10_boot_print_str__done:
	ret

; -----------------------------------------------------------------------------
; Konverterer en binær byte i AL (0..99) til pakket BCD i AL til brug ved NVRAM-skrivning.
; -----------------------------------------------------------------------------
v10_binary_to_bcd_byte:
	push dx
	push bx
	push cx
	xor dx, dx
	xor ah, ah
	mov bx, 000Ah
	idiv bx
	mov cl, 04h
	shl al, cl
	or al, dl
	pop cx
	pop bx
	pop dx
	ret

; -----------------------------------------------------------------------------
; Formaterer 16-bit heltallet i AX som højrestillet 5-cifret ASCII-decimaltal med foranstillede mellemrum ved [DI].
; -----------------------------------------------------------------------------
v10_boot_format_dec:
	push cx
	push bx
	push dx
	push si
	push di
	mov si, 0000h
v10_boot_format_dec__div_loop:
	sub dx, dx
	idiv word ptr cs:[si + rtc_dec_divisors]
	mov bl, 30h
	add al, bl
	mov byte ptr [di], al
	inc si
	inc si
	inc di
	mov ax, dx
	cmp si, 000Ah
	jne v10_boot_format_dec__div_loop
	mov cx, 0005h
	pop di
v10_boot_format_dec__suppress_zeros:
	cmp byte ptr [di], 30h
	jne v10_boot_format_dec__done
	mov byte ptr [di], 20h
	inc di
	loop v10_boot_format_dec__suppress_zeros
v10_boot_format_dec__done:
	pop si
	pop dx
	pop bx
	pop cx
	ret
	db 00h, 00h

; -----------------------------------------------------------------------------
; Reserveret lav-hukommelse i KB (16 KB på RC759), som fratrækkes hovedhukommelsen ved boot.
; -----------------------------------------------------------------------------
xios_mx_low_mem_reserve:
	db 00h, 00h

; -----------------------------------------------------------------------------
; Tilgængelig øvre RAM i KB efter fradrag af skærmbuffer og M-disk.
; -----------------------------------------------------------------------------
xios_mx_mem_avail:
	db 00h, 00h, 18h, 55h, 0F5h, 5Ch

; -----------------------------------------------------------------------------
; RTM mutual-exclusion kø- og beskeddeskriptorer til lyd, DMA0, DMA1 og kassettebånd.
; -----------------------------------------------------------------------------
xios_mx_sound_qcb:
	RTM_MX_QCB "MXsound "
xios_mx_sound_msg:
	RTM_MX_MSG "MXsound "
xios_mx_dma0_qcb:
	RTM_MX_QCB "MXdma0  "
xios_mx_dma0_msg:
	RTM_MX_MSG "MXdma0  "
xios_mx_dma1_qcb:
	RTM_MX_QCB "MXdma1  "
xios_mx_dma1_msg:
	RTM_MX_MSG "MXdma1  "
xios_mx_cass_qcb:
	RTM_MX_QCB "MXcass  "
xios_mx_cass_msg:
	RTM_MX_MSG "MXcass  "
