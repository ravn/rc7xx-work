; =============================================================================
; RC759 Piccoline XIOS — Modul INIT: RTC/NVRAM I/O, xios_init_entry & RTM Kø-/MX-deskriptorer
; =============================================================================

; Læs aktuel tid og dato (sek/min/time/måned/dag) fra MM58167A RTC til SYSDAT og CS.
rtc_read_current_date_time:
	push es
	mov ax, word ptr cs:[xios_sysdat_segment_val]
	mov es, ax					; es = sysdat_seg
	mov bx, 0
	mov al, RTC_REG_SEC
	call rtc_read_reg				; sysdat->tod_sec = rtc_read(RTC_REG_SEC);
	mov es:[bx].SYSDAT.tod_sec, al
	mov al, RTC_REG_MIN
	call rtc_read_reg				; sysdat->tod_min = rtc_read(RTC_REG_MIN);
	mov es:[bx].SYSDAT.tod_min, al
	mov al, RTC_REG_HOUR
	call rtc_read_reg				; sysdat->tod_hr = rtc_read(RTC_REG_HOUR);
	mov es:[bx].SYSDAT.tod_hr, al
	mov al, RTC_REG_MONTH
	call rtc_read_reg				; rtc_cur_month = bcd2bin(rtc_read(RTC_REG_MONTH));
	call bcd_to_binary_byte
	mov cs:[rtc_cur_month], al
	mov al, RTC_REG_DAY
	call rtc_read_reg				; rtc_cur_day = bcd2bin(rtc_read(RTC_REG_DAY));
	call bcd_to_binary_byte
	mov cs:[rtc_cur_day], al
	pop es
	ret						; return;

; Konverter BCD-byte i AL til binær værdi i AL.
bcd_to_binary_byte:
	mov ah, al					; hi = (bcd & 0xF0) >> 4;
	and ah, 0F0h
	mov cl, 4
	shr ah, cl
	and al, 0Fh					; lo = bcd & 0x0F;
	aad 10						; return hi * 10 + lo;
	ret

; Læs aktuel tid, dag og ugedag fra MM58167A RTC til SYSDAT og CS.
rtc_set_current_date_time:
	push es
	mov ax, word ptr cs:[xios_sysdat_segment_val]
	mov es, ax					; es = sysdat_seg
	mov bx, 0
	mov al, RTC_REG_SEC
	call rtc_read_reg				; sysdat->tod_sec = rtc_read(RTC_REG_SEC);
	mov es:[bx].SYSDAT.tod_sec, al
	mov al, RTC_REG_MIN
	call rtc_read_reg				; sysdat->tod_min = rtc_read(RTC_REG_MIN);
	mov es:[bx].SYSDAT.tod_min, al
	mov al, RTC_REG_HOUR
	call rtc_read_reg				; sysdat->tod_hr = rtc_read(RTC_REG_HOUR) & 0x7F;
	and al, 7Fh
	mov es:[bx].SYSDAT.tod_hr, al
	mov al, RTC_REG_DAY
	call rtc_read_reg				; rtc_cur_month = bcd2bin(rtc_read(RTC_REG_DAY));
	call bcd_to_binary_byte
	mov cs:[rtc_cur_month], al
	mov al, RTC_REG_DAY_OF_WEEK
	call rtc_read_reg				; rtc_cur_day = bcd2bin(rtc_read(RTC_REG_DAY_OF_WEEK));
	call bcd_to_binary_byte
	mov cs:[rtc_cur_day], al
	pop es
	ret						; return;

; Skriv byte CL til NVRAM (bank AH, offset AL) og opdatér NVRAM-checksum i bank 0 byte 0.
nvram_read_byte:
	push dx
	push bx
	push cx
	push ax
	call nvram_write_byte				; old = nvram_read(bank, offset);
	mov bl, al
	mov ah, 0
	mov al, 0
	call nvram_write_byte				; cksum = nvram_read(0, 0);
	mov bh, al
	pop ax
	push ax
	call ppi_set_nvram_bank				; ppi_set_nvram_bank(bank);
	pop ax
	mov dx, PORT_NVRAM_BASE
	shl al, 1
	shl al, 1
	xor ah, ah
	add dx, ax					; port = PORT_NVRAM_BASE + offset * 4;
	pop cx
	push cx
	mov al, cl
	mov cl, 4
	shr al, cl
	out dx, al					; outb(port, val >> 4);
	pop cx
	mov al, cl
	and al, 0Fh
	add dx, 2
	out dx, al					; outb(port + 2, val & 0x0F);
	sub bl, cl
	add bh, bl					; cksum += (old - val);
	mov ah, 0
	call ppi_set_nvram_bank				; ppi_set_nvram_bank(0);
	mov dx, PORT_NVRAM_BASE
	mov al, bh
	mov cl, 4
	shr al, cl
	out dx, al					; outb(PORT_NVRAM_BASE, cksum >> 4);
	mov al, bh
	and al, 0Fh
	add dx, 2
	out dx, al					; outb(PORT_NVRAM_BASE + 2, cksum & 0x0F);
	pop bx
	pop dx
	ret						; return;

; Læs NVRAM-byte (bank AH, offset AL -> returværdi i AL via to 4-bit nibbles).
nvram_write_byte:
	push dx
	push cx
	push ax
	call ppi_set_nvram_bank				; ppi_set_nvram_bank(bank);
	mov dx, PORT_NVRAM_BASE
	pop ax
	shl al, 1
	shl al, 1
	xor ah, ah
	add dx, ax					; port = PORT_NVRAM_BASE + offset * 4;
	in al, dx					; hi = inb(port);
	add dx, 2
	xchg ah, al
	in al, dx					; lo = inb(port + 2);
	mov cl, 4
	shl ah, cl
	and al, 0Fh
	or al, ah					; return (hi << 4) | (lo & 0x0F);
	pop cx
	pop dx
	ret

; Vælg NVRAM-bank (2-bit banknummer i AH -> PPI Port C bit 4..5).
ppi_set_nvram_bank:
	mov dx, PORT_PPI_PORTC
	in al, dx					; val = inb(PORT_PPI_PORTC);
	and al, 0CFh					; val &= 0xCF;
	mov cl, 4
	shl ah, cl
	or al, ah					; val |= (bank << 4);
	out dx, al					; outb(PORT_PPI_PORTC, val);
	ret						; return;

; XIOS-initialisering (kaldt fra BIOS/boot ved far-jump i header): sætter hardware, ISR-vektorer,
; diske, serielle porte, skærm/82730, M-disk og udskriver boot-banner.
xios_init_entry:
	cli
	cld
	mov cs:[rtc_time_buf_seg], es			; gem SYSDAT-segment i rtc_time_buf_seg
	mov si, 50h
	mov di, offset xios_autoconfig_table
	push ds
	pop es
	push ds
	xor ax, ax
	mov ds, ax
	mov cx, 30h
	cld
	rep movsb					; memcpy(xios_autoconfig_table, 0000:0050h, 48)
	pop ds
	mov ax, 0
	mov bl, 0
	mov bh, 3
	mov cx, 20h

xios_init_entry__init_check_mem_size:
	push ax						; sum = 0; for (blk=0..2, off=0..31)
	call nvram_write_byte				;   sum += nvram_read(blk, off);
	add bl, al
	pop ax
	inc al
	loop xios_init_entry__init_check_mem_size
	inc ah
	mov al, 0
	mov cx, 20h
	dec bh
	jne xios_init_entry__init_check_mem_size
	cmp bl, 0AAh					; if (sum == 0xAA) /* gyldig NVRAM */
	jne xios_init_entry__init_read_rtc_clock
	mov bx, offset xios_nvram_table			;   læs NVRAM ind i xios_nvram_table
	mov ax, 0

xios_init_entry__init_check_nvram:
	push ax
	call nvram_write_byte				;   for (blk = 0..3, off = 0..31)
	mov [bx], al					;     *p++ = nvram_read(blk, off);
	inc bx
	pop ax
	inc al
	cmp al, ' '
	jne xios_init_entry__init_check_nvram
	mov al, 0
	inc ah
	cmp ah, 4
	jne xios_init_entry__init_check_nvram

xios_init_entry__init_read_rtc_clock:
	mov ah, 3
	call ppi_set_nvram_bank				; ppi_set_nvram_bank(3);
	mov bx, offset xios_autoconfig_table
	and [bx].AUTOCONF.sys_type, (NOT AUTOCONF_SYS_VARIANT) AND 0FFh
	cmp [bx].AUTOCONF.sys_type, AUTOCONF_SYS_RC759	; if (autoconf.sys_type == RC759)
	jne xios_init_entry__init_zero_bss_buffers
	xor ax, ax
	push ds
	pop es
	mov di, offset rtc_saved_timer_params
	mov cx, 3
	mov bx, offset rtc_timer_params

xios_init_entry__init_copy_timer_params:
	mov si, [bx]					;   for (i = 0; i < 3; i++)
	push ds
	mov ds, ax
	movsw						;     rtc_saved_timer_params[i] = ivt_ptr[i];
	movsw
	pop ds
	inc bx
	inc bx
	loop xios_init_entry__init_copy_timer_params

xios_init_entry__init_zero_bss_buffers:
	xor ax, ax
	mov di, ax
	mov es, ax
	mov bx, cs
	mov ax, offset xios_int3_padding		; Start af int3 padding
	mov cl, 4
	shr ax, cl
	add bx, ax					; seg = cs + (offset xios_int3_padding >> 4);
	xor ax, ax
	mov cx, 100h

xios_init_entry__init_bss_clear_loop:
	stosw						; for (i = 0; i < 256; i++)
	inc ax
	xchg bx, ax
	stosw						;   ivt[i] = MK_FP(seg, i);
	xchg bx, ax
	loop xios_init_entry__init_bss_clear_loop
	mov bx, offset xios_autoconfig_table
	and [bx].AUTOCONF.sys_type, (NOT AUTOCONF_SYS_VARIANT) AND 0FFh
	cmp [bx].AUTOCONF.sys_type, AUTOCONF_SYS_RC759	; if (autoconf.sys_type == RC759)
	jne xios_init_entry__init_next_ccb_ptr
	xor ax, ax
	mov es, ax
	mov cx, 3
	mov bx, offset rtc_timer_params

xios_init_entry__init_setup_sysdat_ptrs:
	mov di, [bx]					;   for (i = 0; i < 3; i++)
	movsw						;     ivt_ptr[i] = rtc_saved_timer_params[i];
	movsw
	inc bx
	inc bx
	loop xios_init_entry__init_setup_sysdat_ptrs

xios_init_entry__init_next_ccb_ptr:
	mov bx, offset xios_autoconfig_table
	and [bx].AUTOCONF.sys_type, (NOT AUTOCONF_SYS_VARIANT) AND 0FFh
	cmp [bx].AUTOCONF.sys_type, AUTOCONF_SYS_RC759	; if (autoconf.sys_type != RC759)
	je xios_init_entry__init_dph_tables
	mov bx, cs
	mov di, 0Ch
	mov ax, offset xios_int3_handler
	stosw						;   ivt[3] = MK_FP(cs, xios_int3_handler);
	mov ax, bx
	stosw

xios_init_entry__init_dph_tables:
	mov bx, cs
	mov di, 8
	mov ax, offset xios_nmi_handler
	stosw						; ivt[2] = MK_FP(cs, xios_nmi_handler);
	mov ax, bx
	stosw
	mov di, IVT_IRQ2
	mov ax, offset fdc_int10_handler
	stosw						; ivt[IRQ2] = MK_FP(cs, fdc_int10_handler);
	mov ax, bx
	stosw
	mov di, IVT_IRQ3
	mov ax, offset fdc_int11_handler
	stosw						; ivt[IRQ3] = MK_FP(cs, fdc_int11_handler);
	mov ax, bx
	stosw
	mov di, IVT_IRQ5
	mov ax, offset xios_serial_isr
	stosw						; ivt[IRQ5] = MK_FP(cs, xios_serial_isr);
	mov ax, bx
	stosw
	mov di, IVT_IRQ7
	mov ax, offset xios_timer_isr
	stosw						; ivt[IRQ7] = MK_FP(cs, xios_timer_isr);
	mov ax, bx
	stosw
	mov di, IVT_INT20
	mov ax, offset fdc_transfer_isr
	stosw						; ivt[INT20] = MK_FP(cs, fdc_transfer_isr);
	mov ax, bx
	stosw
	mov di, 84h
IF HAS_V31_EXT
	mov ax, offset kbd_handler
ELSE
	mov ax, 0EF3h
ENDIF
	stosw						; ivt[0x21] = MK_FP(cs, kbd_handler);
	mov ax, bx
	stosw
	mov di, IVT_INT23
	mov ax, offset xios_tick_isr
	stosw						; ivt[INT23] = MK_FP(cs, xios_tick_isr);
	mov ax, bx
	stosw
	mov di, IVT_INT22
	mov ax, offset xios_crt_isr
	stosw						; ivt[INT22] = MK_FP(cs, xios_crt_isr);
	mov ax, bx
	stosw
	mov di, 90h
IF HAS_V31_EXT
	mov ax, offset crt_irst_isr
ELSE
	mov ax, 105Ah
ENDIF
	stosw						; ivt[0x24] = MK_FP(cs, crt_irst_isr);
	mov ax, bx
	stosw
	mov di, 98h
	mov ax, offset prn_strobe_isr
	stosw						; ivt[0x26] = MK_FP(cs, prn_strobe_isr);
	mov ax, bx
	stosw
	mov di, 9Ch
	mov ax, offset prn_strobe_isr
	stosw						; ivt[0x27] = MK_FP(cs, prn_strobe_isr);
	mov ax, bx
	stosw
	mov di, 388h
	mov ax, offset diag_fast_movsb_iret
	stosw						; ivt[0xE2] = MK_FP(cs, diag_fast_movsb_iret);
	mov ax, bx
	stosw
	mov di, 38Ch
	mov ax, offset diag_fast_movsw_iret
	stosw						; ivt[0xE3] = MK_FP(cs, diag_fast_movsw_iret);
	mov ax, bx
	stosw
	mov di, 0A0h
IF HAS_V31_EXT
	mov ax, offset int28h_dispatcher
ELSE
	mov ax, 0C91h
ENDIF
	stosw						; ivt[0x28] = MK_FP(cs, int28h_dispatcher);
	mov ax, bx
	stosw
	mov word ptr cs:[xios_hook_sec_seg], cs		; xios_hook_sec_seg = cs;
	mov word ptr cs:[xios_hook_timer_seg], cs	; xios_hook_timer_seg = cs;
	mov bx, offset xios_autoconfig_table
	cmp [bx].AUTOCONF.rtc_present, 0FFh		; if (autoconf.rtc_present != 0xFF) {
	je xios_init_entry__init_format_date_str
	mov ah, 4
	mov al, RTC_REG_CTL
	call rtc_write_reg				;   rtc_write(RTC_REG_CTL, 4);
	call rtc_read_current_date_time			;   rtc_read_current_date_time();
	jmp short xios_init_entry__init_date_loop

xios_init_entry__init_format_date_str:
	mov dx, PORT_RTC_ADDR				; } else {
	mov al, RTC_REG_MONTH
	mov ah, 0C4h
	call rtc_write_reg				;   rtc_write(RTC_REG_MONTH, 0xC4);
	call rtc_set_current_date_time			;   rtc_set_current_date_time(); }

xios_init_entry__init_date_loop:
	mov cs:[rtc_day_of_year], 0			; rtc_day_of_year = 0;
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.current_year
	call bcd_to_binary_byte
	mov cs:[rtc_cur_year], al			; rtc_cur_year = bcd2bin(nvram.current_year);
	mov al, [bx].NVRAM.last_power_month
	call bcd_to_binary_byte				; last_mo = bcd2bin(nvram.last_power_month);
	cmp al, cs:[rtc_cur_month]
	jb xios_init_entry__init_check_rtc_month	; if (last_mo > rtc_cur_month) { /* årsskifte */
	je xios_init_entry__init_calc_leap_days
	inc cs:[rtc_cur_year]				;   rtc_cur_year++;
	mov al, cs:[rtc_cur_year]
	call binary_to_bcd_byte
	mov [bx].NVRAM.current_year, al			;   nvram.current_year = bin2bcd(rtc_cur_year);
	mov cl, al
	mov ah, 0
	mov al, 18h
	call nvram_read_byte				;   nvram_write(0, 0x18, nvram.current_year); }

xios_init_entry__init_check_rtc_month:
	mov al, cs:[rtc_cur_month]			; if (last_mo != rtc_cur_month)
	call binary_to_bcd_byte
	mov cl, al
	mov ah, 0
	mov al, 17h
	call nvram_read_byte				;   nvram_write(0, 0x17, bin2bcd(rtc_cur_month));

xios_init_entry__init_calc_leap_days:
	mov ax, 4Eh					; for (y = 78; y != rtc_cur_year; y++) /* 1978 = CP/M epoke */

xios_init_entry__init_leap_year_loop:
	cmp al, cs:[rtc_cur_year]
	je xios_init_entry__init_calc_month_days
	test al, 3					;   if (y & 3)
	je xios_init_entry__init_leap_add_day
	add cs:[rtc_day_of_year], 16Dh			;     rtc_day_of_year += 365;
	inc ax
	jmp short xios_init_entry__init_leap_year_loop

xios_init_entry__init_leap_add_day:
	add cs:[rtc_day_of_year], 16Eh			;   else rtc_day_of_year += 366;
	inc ax
	jmp short xios_init_entry__init_leap_year_loop

xios_init_entry__init_calc_month_days:
	test cs:[rtc_cur_year], 3			; rtc_is_leap_year = ((rtc_cur_year & 3) == 0) ? 0xFF : 0;
	je xios_init_entry__init_check_february
	mov cs:[rtc_is_leap_year], 0
	jmp short xios_init_entry__init_february_leap

xios_init_entry__init_check_february:
	mov cs:[rtc_is_leap_year], 0FFh

xios_init_entry__init_february_leap:
	mov bx, 1					; for (m = 1; m < rtc_cur_month; m++)

xios_init_entry__init_add_month_days:
	cmp bl, cs:[rtc_cur_month]
	je xios_init_entry__init_day_of_month
	cmp cs:[rtc_is_leap_year], 0FFh
	je xios_init_entry__init_check_odd_days
	mov al, cs:[bx + rtc_days_in_month_norm]	;   d = rtc_days_in_month_norm[m];
	jmp short xios_init_entry__init_add_odd_days

xios_init_entry__init_check_odd_days:
	mov al, cs:[bx + rtc_days_in_month_leap]	;   d = rtc_days_in_month_leap[m];

xios_init_entry__init_add_odd_days:
	xor ah, ah
	add cs:[rtc_day_of_year], ax			;   rtc_day_of_year += d;
	inc bx
	jmp short xios_init_entry__init_add_month_days

xios_init_entry__init_day_of_month:
	mov al, cs:[rtc_cur_day]
	xor ah, ah
	add ax, cs:[rtc_day_of_year]
	push es
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov es:[7Eh], ax				; sysdat->tod_day = rtc_day_of_year + rtc_cur_day;
	pop es
IF HAS_V31_EXT
	call crt_init_hardware_display
	mov bx, offset xios_autoconfig_table
	and [bx].AUTOCONF.sys_type, (NOT AUTOCONF_SYS_VARIANT) AND 0FFh
	cmp [bx].AUTOCONF.sys_type, AUTOCONF_SYS_RC759
	jne init_v31_chk_mhz
	mov cs:[xios_mx_low_mem_reserve], 18h
	jmp short init_v31_chk_mhz

init_v31_chk_mhz:
	mov bx, offset xios_nvram_table
	cmp byte ptr [bx + 35h], 0FEh
	jne init_v31_6mhz
	mov word ptr cs:[xios_cpu_mhz_const], 3E8h
	mov word ptr cs:[xios_cpu_mhz], 8
	jmp near ptr init_v31_calc_mhz

init_v31_6mhz:
	mov word ptr cs:[xios_cpu_mhz_const], 2EEh
	mov word ptr cs:[xios_cpu_mhz], 6

init_v31_calc_mhz:
	mov ax, word ptr cs:[xios_cpu_mhz_const]
	shl ax, 1
	mov word ptr cs:[xios_cpu_mhz_const + 6], ax
	add ax, word ptr cs:[xios_cpu_mhz_const]
	mov word ptr cs:[xios_cpu_mhz_const + 2], ax
	shr ax, 1
	mov word ptr cs:[xios_cpu_mhz_const + 4], ax
ELSE
	mov dx, PORT_PCB_T0_MAXA
	in ax, dx					; diag_timer_isr_ptr = (inw(PORT_PCB_T0_MAXA) == 0x1A)
	mov si, offset diag_dummy_isr_chain		;   ? diag_dummy_isr_chain : diag_dummy_isr_timer;
	cmp ax, word ptr 1Ah
	je xios_init_entry__init_check_hour_ticks
	mov si, offset diag_dummy_isr_timer

xios_init_entry__init_check_hour_ticks:
	mov cs:[diag_timer_isr_ptr], si
	call crt_init_hardware_display			; crt_init_hardware_display();
	mov bx, offset xios_autoconfig_table
	and [bx].AUTOCONF.sys_type, (NOT AUTOCONF_SYS_VARIANT) AND 0FFh
	cmp [bx].AUTOCONF.sys_type, AUTOCONF_SYS_RC759	; if (autoconf.sys_type == RC759)
	jne xios_init_entry__init_check_min_ticks
	mov cs:[xios_mx_low_mem_reserve], 18h		;   xios_mx_low_mem_reserve = 0x18;
	jmp short xios_init_entry__init_check_min_ticks

xios_init_entry__init_check_min_ticks:
	mov bx, offset xios_nvram_table
	cmp [bx].NVRAM.isbx_module_id, 1		; if (nvram.isbx_module_id == 1) {
	jne xios_init_entry__init_sec_ticks_done
	mov dl, 5
	call int28_fn_50_isbx_reset			;   int28_fn_50_isbx_reset(5);
	mov bx, offset sio_chan_a_ctrl_block
	mov dx, PORT_ISBX_MCS0_02
	in al, dx
	mov [bx].SIO_CHAN.ext_status, al		;   sio_chan_a.ext_status = inb(PORT_ISBX_MCS0_02); }
ENDIF

xios_init_entry__init_sec_ticks_done:
	mov es, cs:[rtc_time_buf_seg]			; es = sysdat_seg
	mov cl, RTM_SVC_MX_INIT
	mov dx, offset xios_mx_sound_qcb
	call rtm_process_svc_call			; rtm_mx_init(&xios_mx_sound_qcb);
	mov cl, RTM_SVC_MX_ATTACH
	mov dx, offset xios_mx_sound_msg
	call rtm_process_svc_call			; rtm_mx_attach(&xios_mx_sound_msg);
	mov cl, RTM_SVC_MX_RELEASE
	mov dx, offset xios_mx_sound_msg
	call rtm_process_svc_call			; rtm_mx_release(&xios_mx_sound_msg);
	mov cl, RTM_SVC_MX_INIT
	mov dx, offset xios_mx_dma0_qcb
	call rtm_process_svc_call			; rtm_mx_init(&xios_mx_dma0_qcb);
	mov cl, RTM_SVC_MX_ATTACH
	mov dx, offset xios_mx_dma0_msg
	call rtm_process_svc_call			; rtm_mx_attach(&xios_mx_dma0_msg);
	mov cl, RTM_SVC_MX_RELEASE
	mov dx, offset xios_mx_dma0_msg
	call rtm_process_svc_call			; rtm_mx_release(&xios_mx_dma0_msg);
	mov cl, RTM_SVC_MX_INIT
	mov dx, offset xios_mx_dma1_qcb
	call rtm_process_svc_call			; rtm_mx_init(&xios_mx_dma1_qcb);
	mov cl, RTM_SVC_MX_ATTACH
	mov dx, offset xios_mx_dma1_msg
	call rtm_process_svc_call			; rtm_mx_attach(&xios_mx_dma1_msg);
	mov cl, RTM_SVC_MX_RELEASE
	mov dx, offset xios_mx_dma1_msg
	call rtm_process_svc_call			; rtm_mx_release(&xios_mx_dma1_msg);
	mov cl, RTM_SVC_MX_INIT
	mov dx, offset xios_mx_cass_qcb
	call rtm_process_svc_call			; rtm_mx_init(&xios_mx_cass_qcb);
	mov cl, RTM_SVC_MX_ATTACH
	mov dx, offset xios_mx_cass_msg
	call rtm_process_svc_call			; rtm_mx_attach(&xios_mx_cass_msg);
	mov cl, RTM_SVC_MX_RELEASE
	mov dx, offset xios_mx_cass_msg
	call rtm_process_svc_call			; rtm_mx_release(&xios_mx_cass_msg);
	mov cl, RTM_SVC_MX_INIT
	mov dx, offset xios_qcb_link_req
	call rtm_process_svc_call			; rtm_q_init(&xios_qcb_link_req);
	mov cl, RTM_SVC_MX_INIT
	mov dx, offset xios_qcb_xmit_req
	call rtm_process_svc_call			; rtm_q_init(&xios_qcb_xmit_req);
	mov cl, RTM_SVC_MX_INIT
	mov dx, offset xios_mx_alt_qcb
	call rtm_process_svc_call			; rtm_mx_init(&xios_mx_alt_qcb);
	mov cl, RTM_SVC_MX_ATTACH
	mov dx, offset xios_mx_alt_msg
	call rtm_process_svc_call			; rtm_mx_attach(&xios_mx_alt_msg);
	mov cl, RTM_SVC_MX_RELEASE
	mov dx, offset xios_mx_alt_msg
	call rtm_process_svc_call			; rtm_mx_release(&xios_mx_alt_msg);
IF HAS_V31_EXT
	INCLUDE init_v31.asm
ELSE
	mov al, cs:[fdc_active_drive_fcr]		; al = fdc_active_drive_fcr; /* falder ind i fdc_dma_scroll_cmd */

; Skriv FDC-kontrolbyte AL, ryd evt. status/printer-lås og markér aktive diskettedrev.
fdc_dma_scroll_cmd:
	mov dx, PORT_FDC_CTRL
	out dx, al					; out(PORT_FDC_CTRL, fcr)
	mov dx, PORT_FDC_CMD
	in al, dx
	mov dx, PORT_PRN_RELEASE
	out dx, al					; frigiv evt. printer-lås
	mov bx, offset xios_autoconfig_table
	mov cl, [bx].AUTOCONF.num_floppies
	mov bx, 0

fdc_dma_scroll_cmd__dma_scroll_cmd_poll:
	cmp cl, 0					; for (i = 0; i < num_floppies; i++)
	je fdc_dma_scroll_cmd__dma_scroll_cmd_done
	mov cs:[bx + fdc_drive_unit_map], 1		;   fdc_drive_unit_map[i] = 1;
	inc bx
	dec cl
	jmp short fdc_dma_scroll_cmd__dma_scroll_cmd_poll

fdc_dma_scroll_cmd__dma_scroll_cmd_done:
	mov bx, offset xios_autoconfig_table
	les di, dword ptr [bx]
	mov ax, es
	mov cl, 6
	shl ax, cl
	mov cl, 0Ah
	shr di, cl
	add ax, di					; ax = main_mem_size / 1024 (KB)
	mov cs:[xios_mx_mem_avail], ax
	mov bx, cs:[xios_mx_low_mem_reserve]
	sub cs:[xios_mx_mem_avail], bx			; xios_mx_mem_avail -= low_mem_reserve
	mov di, offset boot_msg_main_memory
	call boot_format_dec				; formatér RAM-størrelse i boot-besked
	mov si, offset xios_boot_banner
	call boot_print_str				; udskriv boot-banner
	mov bx, offset xios_autoconfig_table
	mov al, [bx].AUTOCONF.num_floppies
	xor ah, ah
	or al, al					; if (autoconf.num_floppies != 0) {
	je fdc_dma_scroll_cmd__init_mdisk_alloc_buffers
	cmp al, 1					;   if (num_floppies == 1)
	jne fdc_dma_scroll_cmd__init_mdisk_check_size
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + 1], 0			;     fdc_drive_unit_map[1] = 0;

fdc_dma_scroll_cmd__init_mdisk_check_size:
	mov di, offset boot_msg_floppy_drives
	call boot_format_dec				;   boot_format_dec(boot_msg_floppy_drives, num_floppies);
	mov si, offset boot_msg_floppy_drives
	call boot_print_str				;   boot_print_str(boot_msg_floppy_drives); }

fdc_dma_scroll_cmd__init_mdisk_alloc_buffers:
	jmp near ptr fdc_dma_scroll_cmd__init_mdisk_setup_dpb	; goto init_mdisk_setup_dpb; /* spring over død winchester-kode */
	mov bx, offset xios_autoconfig_table
	mov al, cs:[rtc_time_buf_val]
	sub al, [bx].AUTOCONF.num_floppies
	je fdc_dma_scroll_cmd__init_mdisk_setup_dpb
	xor ah, ah
	mov di, offset boot_msg_winchester_drives
	call boot_format_dec
	mov si, offset boot_msg_winchester_drives
	call boot_print_str

fdc_dma_scroll_cmd__init_mdisk_setup_dpb:
	mov bx, offset xios_nvram_table
	mov al, [bx].XIOS_CCB.con_idx
	mov cs:[sysdat_srchdisk], al			; sysdat_srchdisk = nvram.boot_disk;
	mov cs:[sysdat_tempdisk], al			; sysdat_tempdisk = nvram.boot_disk;
	mov bx, offset xios_nvram_table
	mov ax, cs:[xios_mx_mem_avail]
	mov bl, [bx].NVRAM.mdisk_size
	mov bh, 0
	mov cl, 6
	shl bx, cl
	sub ax, bx					; rem_kb = xios_mx_mem_avail - (nvram.mdisk_size << 6);
	mov bx, cs:[sysdat_endseg]
	mov cl, 6
	shr bx, cl
	add bx, 40h					; min_kb = (sysdat_endseg >> 6) + 64;
	cmp ax, bx					; if (rem_kb <= min_kb) {
	ja fdc_dma_scroll_cmd__init_mdisk_avail_mem
IF XIOS_VER GE 230
	mov si, offset boot_msg_mdisk_low_mem
	call boot_print_str				;   boot_print_str(boot_msg_mdisk_low_mem);
ENDIF
	jmp near ptr fdc_dma_scroll_cmd__init_mdisk_exit	;  goto init_mdisk_exit; }

fdc_dma_scroll_cmd__init_mdisk_avail_mem:
	mov cs:[xios_mx_mem_avail], ax			; xios_mx_mem_avail = rem_kb;
	push es
	mov cl, 6
	shl ax, cl
	mov cs:[fdc_dma_buf_seg], ax			; fdc_dma_buf_seg = rem_kb << 6;
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.mdisk_size
	or al, al					; if (nvram.mdisk_size != 0) {
	je fdc_dma_scroll_cmd__init_mdisk_done
	xor ah, ah
	mov cl, 6
	shl ax, cl
	dec ax
	mov cs:[fdc_dpb_m_param], ax			;   fdc_dpb_m_param = (nvram.mdisk_size << 6) - 1;
	inc ax
	mov di, offset boot_msg_mdisk_kbytes
	call boot_format_dec				;   boot_format_dec(boot_msg_mdisk_kbytes, mdisk_kb);
	mov si, offset boot_msg_mdisk_kbytes
	call boot_print_str				;   boot_print_str(boot_msg_mdisk_kbytes);
	mov cs:[sysdat_tempdisk], 0Ch			;   sysdat_tempdisk = 0x0C; /* M: drev */
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + 0Ch], FDC_UNIT_MDISK		; M-disk enhed for drev 12 (0xC)
	mov ax, cs:[fdc_dma_buf_seg]
	mov es, ax
	xor di, di
	mov ax, 0E5E5h
	cmp es:[di], ax					;   if (*(uint16_t *)MK_FP(fdc_dma_buf_seg, 0) != 0xE5E5)
	je fdc_dma_scroll_cmd__init_mdisk_done
	mov cx, 2000h
	rep stosw					;     memset16(MK_FP(fdc_dma_buf_seg, 0), 0xE5E5, 0x2000); }

fdc_dma_scroll_cmd__init_mdisk_done:
	pop es

fdc_dma_scroll_cmd__init_mdisk_exit:
	mov cx, 10h					; for (drv = 15; drv >= 0; drv--) {

fdc_dma_scroll_cmd__init_calc_disk_buffers:
	push cx
	dec cl
	mov dl, 0
	call io_seldsk					;   dph = io_seldsk(drv, 0);
	or bx, bx					;   if (!dph) continue;
	je fdc_dma_scroll_cmd__init_alloc_dtabcb_loop
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov [bx].DPH.csv, ax				;   dph->csv = xios_mx_alloc_ptr;
	push bx
	mov bx, [bx].DPH.dpb
	mov ax, [bx].DPB.cks
	and ax, 7FFFh					;   if ((dph->dpb->cks & 0x7FFF) == 0)
	pop bx
	jne fdc_dma_scroll_cmd__init_dir_buffer_loop
	mov [bx].DPH.csv, 0				;     dph->csv = 0;
	jmp short fdc_dma_scroll_cmd__init_data_buffer_loop

fdc_dma_scroll_cmd__init_dir_buffer_loop:
	push bx
	mov bx, [bx].DPH.dpb
	mov ax, [bx].DPB.drm
	mov cl, 2
	shr ax, cl
	inc ax
	add word ptr cs:[xios_mx_alloc_ptr], ax		;   else xios_mx_alloc_ptr += (dph->dpb->drm >> 2) + 1;
	pop bx

fdc_dma_scroll_cmd__init_data_buffer_loop:
	push bx
	mov bx, [bx].DPH.dpb
	mov ax, [bx].DPB.drm
	inc ax
	mov cl, 2
	shl ax, cl
	add ax, 3FFh
	mov cl, 0Ah
	shr ax, cl
	sub cs:[xios_mx_mem_avail], ax			;   xios_mx_mem_avail -= ((drm + 1) * 4 + 0x3FF) >> 10;
	pop bx
	mov ax, cs:[xios_mx_mem_avail]
	mov cl, 6
	shl ax, cl
	mov [bx].DPH.hash_or_mdisk, ax			;   dph->hash_or_mdisk = xios_mx_mem_avail << 6;
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov [bx].DPH.alv, ax				;   dph->alv = xios_mx_alloc_ptr;
	push bx
	mov bx, [bx].DPH.dpb
	mov ax, [bx].DPB.dsm
	pop bx
	mov cl, 3
	shr ax, cl
	inc ax
	shl ax, 1
	add word ptr cs:[xios_mx_alloc_ptr], ax		;   xios_mx_alloc_ptr += ((dph->dpb->dsm >> 3) + 1) * 2;

fdc_dma_scroll_cmd__init_alloc_dtabcb_loop:
	pop cx						; }
	dec cx
	je fdc_dma_scroll_cmd__init_alloc_dtabcb_entry
	jmp near ptr fdc_dma_scroll_cmd__init_calc_disk_buffers

fdc_dma_scroll_cmd__init_alloc_dtabcb_entry:
	mov bx, offset xios_autoconfig_table
	mov dl, cs:[rtc_time_buf_val]
	mov cs:[xios_mx_mem_limit], 420h		; xios_mx_mem_limit = 0x420;
	mov bx, offset xios_nvram_table
	mov cl, [bx].NVRAM.disk_buffers			; nbuf = nvram.disk_buffers;
	mov ch, 0
	push cx
	mov bx, cs:[sysdat_endseg]
	mov cl, 6
	shr bx, cl
	pop cx
	mov ax, cs:[xios_mx_mem_avail]
	sub ax, bx
	sub ax, word ptr 40h				; max_kb = xios_mx_mem_avail - (sysdat_endseg >> 6) - 64;

fdc_dma_scroll_cmd__init_dtabcb_next:
	cmp cx, ax					; while (nbuf >= max_kb)
	jb fdc_dma_scroll_cmd__init_dtabcb_check_limit
	dec cx						;   nbuf--;
	jmp short fdc_dma_scroll_cmd__init_dtabcb_next

fdc_dma_scroll_cmd__init_dtabcb_check_limit:
	cmp cl, dl					; if (nbuf < min_bufs)
	jb fdc_dma_scroll_cmd__init_dtabcb_set_limit
	jmp short fdc_dma_scroll_cmd__init_dtabcb_store_alloc

fdc_dma_scroll_cmd__init_dtabcb_set_limit:
	mov cl, dl					;   nbuf = min_bufs;

fdc_dma_scroll_cmd__init_dtabcb_store_alloc:
	sub cs:[xios_mx_mem_avail], cx			; xios_mx_mem_avail -= nbuf;
	mov ax, cs:[xios_mx_mem_avail]
	push cx
	mov cl, 6
	shl ax, cl
	mov cs:[xios_mx_mem_free], ax			; xios_mx_mem_free = xios_mx_mem_avail << 6;
	pop cx
	mov bx, offset fdc_dtabcb_drive_a
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov [bx], ax					; fdc_dtabcb_drive_a.head = xios_mx_alloc_ptr;
	mov [bx].BCB_HDR.count, cl			; fdc_dtabcb_drive_a.count = nbuf;
	or cl, cl
	je fdc_dma_scroll_cmd__init_alloc_done

fdc_dma_scroll_cmd__init_check_free_ptr:
	push ax						; for (; nbuf > 0; nbuf--) {
	mov ax, cs:[xios_mx_free_ptr]
	sub ax, word ptr cs:[xios_mx_alloc_ptr]
	cmp ax, cs:[xios_mx_mem_limit]			;   if (xios_mx_free_ptr - xios_mx_alloc_ptr < xios_mx_mem_limit)
	pop ax
	jb fdc_dma_scroll_cmd__init_alloc_error		;     break;
	add word ptr cs:[xios_mx_alloc_ptr], 10h	;   xios_mx_alloc_ptr += 16;
	mov bx, ax
	mov di, bx
	push cx
	mov cx, 8
	xor ax, ax
	push ds
	pop es
	rep stosw					;   memset(bcb, 0, 16);
	pop cx
	mov byte ptr [bx], 0FFh				;   bcb->drv = 0xFF;
	mov ax, cs:[xios_mx_mem_free]
	mov [bx].BCB.buf_seg, ax			;   bcb->buf_seg = xios_mx_mem_free;
	add cs:[xios_mx_mem_free], 40h			;   xios_mx_mem_free += 0x40;
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov [bx].BCB.link, ax				;   bcb->link = xios_mx_alloc_ptr;
	loop fdc_dma_scroll_cmd__init_check_free_ptr	; }

fdc_dma_scroll_cmd__init_alloc_error:
	mov [bx].BCB.link, 0				; bcb->link = 0;

fdc_dma_scroll_cmd__init_alloc_done:
	mov bx, offset fdc_dtabcb_drive_a
	sub [bx].BCB_HDR.count, cl			; fdc_dtabcb_drive_a.count -= rem;
	mov al, [bx].BCB_HDR.count
	xor ah, ah
	or ax, ax					; if (count != 0) {
	je fdc_dma_scroll_cmd__init_setup_sio_buffers
	mov di, offset boot_msg_data_buffers
	call boot_format_dec				;   boot_format_dec(boot_msg_data_buffers, count);
	mov si, offset boot_msg_data_buffers
	call boot_print_str				;   boot_print_str(boot_msg_data_buffers);
	mov bx, offset fdc_dirbcb_drive_a
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov [bx], ax					;   fdc_dirbcb_drive_a.head = xios_mx_alloc_ptr;
	mov cl, 0					;   cnt = 0;

fdc_dma_scroll_cmd__init_alloc_next_dtabcb:
	mov ax, word ptr cs:[xios_mx_alloc_ptr]		;   while (xios_mx_alloc_ptr + 0x410 <= xios_mx_free_ptr) {
	add ax, 410h
	cmp ax, cs:[xios_mx_free_ptr]
	ja fdc_dma_scroll_cmd__init_print_buffer_stats
	mov bx, word ptr cs:[xios_mx_alloc_ptr]
	add word ptr cs:[xios_mx_alloc_ptr], 10h	;     xios_mx_alloc_ptr += 16;
	mov byte ptr [bx], 0FFh				;     bcb->drv = 0xFF;
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov [bx].BCB.buf_seg, ax			;     bcb->buf_seg = xios_mx_alloc_ptr;
	add word ptr cs:[xios_mx_alloc_ptr], 400h	;     xios_mx_alloc_ptr += 1024;
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov [bx].BCB.link, ax				;     bcb->link = xios_mx_alloc_ptr;
	inc cl						;     cnt++;
	jmp short fdc_dma_scroll_cmd__init_alloc_next_dtabcb	; }

fdc_dma_scroll_cmd__init_print_buffer_stats:
	mov [bx].BCB.link, 0				;   bcb->link = 0;
	mov bx, offset fdc_dirbcb_drive_a
	mov [bx].BCB_HDR.count, cl			;   fdc_dirbcb_drive_a.count = cnt;
	mov al, cl
	xor ah, ah
	mov di, offset boot_msg_dir_buffers
	call boot_format_dec				;   boot_format_dec(boot_msg_dir_buffers, cnt);
	mov si, offset boot_msg_dir_buffers
	call boot_print_str				;   boot_print_str(boot_msg_dir_buffers); }

fdc_dma_scroll_cmd__init_setup_sio_buffers:
	mov ax, cs:[xios_mx_mem_avail]
	mov cl, 6
	shl ax, cl
	sub ax, word ptr 10h				; seg = (xios_mx_mem_avail << 6) - 16;
	mov cs:[sio_chan_a_ctrl_block.rx_buf_seg], ax	; sio_chan_a.rx_buf_seg = seg;
	mov cs:[sio_chan_a_ctrl_block.rx_buf_size], 100h	; sio_chan_a.rx_buf_size = 256;
	mov cs:[sio_chan_a_ctrl_block.rx_free], 100h	; sio_chan_a.rx_free = 256;
	sub ax, word ptr 1				; seg -= 1;
	mov cs:[sio_chan_a_ctrl_block.tx_buf_seg], ax	; sio_chan_a.tx_buf_seg = seg;
	mov cs:[sio_chan_a_ctrl_block.tx_buf_size], 10h	; sio_chan_a.tx_buf_size = 16;
	mov cs:[sio_chan_a_ctrl_block.tx_free], 10h	; sio_chan_a.tx_free = 16;
	push ax
	mov cl, 6
	shr ax, cl
	mov cs:[xios_mx_mem_avail], ax			; xios_mx_mem_avail = seg >> 6;
	pop cx						; top_seg = seg;
	mov bx, 5Ah					; prev = &sysdat_mdt; /* 0x5A */

fdc_dma_scroll_cmd__init_chain_sysdat_dtabs:
	mov si, bx					; while ((md = *prev) != NULL) {
	mov bx, [bx]
	test bx, bx
	je fdc_dma_scroll_cmd__init_finish_sysdat
	mov ax, [bx].MEM_DESC.start_seg
	add ax, [bx].MEM_DESC.len_paras
	cmp ax, cx					;   if (md->start_seg + md->len_paras <= top_seg)
	jbe fdc_dma_scroll_cmd__init_chain_sysdat_dtabs	;     continue;
	mov ax, [bx].MEM_DESC.start_seg
	sub cx, ax					;   if (top_seg > md->start_seg) {
	jbe fdc_dma_scroll_cmd__init_dtab_check_next
	mov [bx].MEM_DESC.len_paras, cx			;     md->len_paras = top_seg - md->start_seg;
	mov si, [bx]
	test si, si					;     if (!md->next) break;
	je fdc_dma_scroll_cmd__init_finish_sysdat
	mov word ptr [bx], 0				;     tail = md->next; md->next = NULL;
	mov bx, si
	jmp short fdc_dma_scroll_cmd__init_dtab_chain_entry

fdc_dma_scroll_cmd__init_dtab_check_next:
	mov word ptr [si], 0				;   } else { *prev = NULL;
	mov si, bx					;     tail = md; }

fdc_dma_scroll_cmd__init_dtab_chain_entry:
	mov di, bx					;   while (md->next)
	mov bx, [bx]					;     md = md->next;
	test bx, bx
	jne fdc_dma_scroll_cmd__init_dtab_chain_entry
	mov ax, cs:[sysdat_mdul]			;   md->next = sysdat_mdul;
	mov cs:[sysdat_mdul], si			;   sysdat_mdul = tail;
	mov [di], ax					; }

fdc_dma_scroll_cmd__init_finish_sysdat:
	mov ax, cs:[xios_mx_mem_avail]
	mov bx, cs:[sysdat_endseg]
	mov cl, 6
	shr bx, cl
	sub ax, bx					; user_kb = xios_mx_mem_avail - (sysdat_endseg >> 6);
	mov di, offset boot_msg_user_memory
	call boot_format_dec				; boot_format_dec(boot_msg_user_memory, user_kb);
	mov si, offset boot_msg_user_memory
	call boot_print_str				; boot_print_str(boot_msg_user_memory);
	xor ax, ax
	or ax, cs:[xios_boot_fpu_lan_flag]		; if (xios_boot_fpu_lan_flag) {
	mov ax, 0A0h
	je fdc_dma_scroll_cmd__init_sysdat_done
	xor ax, ax
	mov es, ax
	mov di, 94h
	mov ax, offset diag_err_intercept_entry
	stosw						;   ivt[0x25] = MK_FP(cs, diag_err_intercept_entry);
	mov ax, cs
	stosw
	mov cs:[sysdat_openvec], 0			;   sysdat_openvec = 0;
	mov cs:[sysdat_int_vec], 0			;   sysdat_int_vec = 0;
	mov cs:[sysdat_abort_vec], 94h			;   sysdat_abort_vec = 0x94;
	mov cs:[sysdat_err_intercept_seg], cs		;   sysdat_err_intercept = diag_err_intercept_entry;
	mov cs:[sysdat_err_intercept], offset diag_err_intercept_entry
	mov si, offset boot_msg_crlf_fpu
	call boot_print_str				;   boot_print_str(boot_msg_crlf_fpu);
	mov ax, 80h					;   ax = 0x80; }

fdc_dma_scroll_cmd__init_sysdat_done:
	push ax
	mov bx, offset xios_autoconfig_table
	cmp [bx].AUTOCONF.lan_installed, 0FFh		; if (autoconf.lan_installed == 0xFF)
	jne fdc_dma_scroll_cmd__init_banner_exit
	mov si, offset boot_msg_crlf_lan
	call boot_print_str				;   boot_print_str(boot_msg_crlf_lan);

fdc_dma_scroll_cmd__init_banner_exit:
	mov dx, PORT_PCB_IMR
	mov ax, 41h
	out dx, ax					; outw(PORT_PCB_IMR, 0x41);
	pop ax
	mov dx, 2
	out dx, ax					; outw(0x0002, ax);
	retf						; return;

xios_boot_fpu_lan_flag  dw 0000h			; FPU / LAN boot-flag (CS:589D)

; Udskriv NUL-termineret streng ved DS:SI til konsol 0 via io_conout.
boot_print_str:
	xor dl, dl					; con = 0;

boot_print_str__loop:
	mov cl, [si]					; while ((ch = *si++) != '\0')
	test cl, cl
	je boot_print_str__done
	push dx
	push si
	call io_conout					;   io_conout(con, ch);
	pop si
	pop dx
	inc si
	jmp short boot_print_str__loop

boot_print_str__done:
	ret						; return;
ENDIF

; Konverter binær byte i AL (0..99) til BCD i AL.
binary_to_bcd_byte:
	push dx
	push bx
	push cx
	xor dx, dx
	xor ah, ah
	mov bx, 0Ah
	idiv bx						; quot = val / 10; rem = val % 10;
	mov cl, 4
	shl al, cl
	or al, dl					; return (quot << 4) | rem;
	pop cx
	pop bx
	pop dx
	ret

; Formatér 16-bit heltal AX som 5-cifret ASCII-decimaltal ved [DI] via 10^n-tabel.
boot_format_dec:
	push cx
	push bx
	push dx
	push si
	push di
	mov si, 0					; for (i = 0; i < 10; i += 2) {

boot_format_dec__div_loop:
	sub dx, dx
	idiv cs:[si + xios_mx_div_table]		;   q = val / div_table[i]; val %= div_table[i];
	mov bl, 30h
	add al, bl
	mov [di], al					;   *di++ = q + '0';
	inc si
	inc si
	inc di
	mov ax, dx
	cmp si, 0Ah
	jne boot_format_dec__div_loop			; }
	mov cx, 5
	pop di

boot_format_dec__suppress_zeros:
	cmp byte ptr [di], '0'				; for (i = 0; i < 5 && *di == '0'; i++)
	jne boot_format_dec__done
	mov byte ptr [di], ' '				;   *di++ = ' ';
	inc di
	loop boot_format_dec__suppress_zeros

boot_format_dec__done:
	pop si
	pop dx
	pop bx
	pop cx
	ret						; return;
; CCP/M-86 Queue og Mutual Exclusion (MX) Deskriptorer
; Reference: DRI xios.a86 p. 93 (Miscellaneous Routines / RTM MX init)
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)




	db 64 dup (00h)
IF HAS_V31_EXT
init_v31_bcb_setup:
	call init_v31_dtabcb
	call init_v31_dirbcb
	mov dx, 0FF28h
	mov ax, 41h
	out dx, ax
	pop ax
	mov dx, 2
	out dx, ax
	retf

init_v31_dtabcb:
	mov bx, offset fdc_dtabcb_drive_a
	mov ax, [bx]
	mov cl, [bx + 2]
	xor ch, ch
init_v31_dtabcb_loop:
	mov bx, ax
	db 05h, 10h, 00h				; add ax, 0010h
	push ax
	mov di, bx
	push cx
	mov cx, 8
	xor ax, ax
	push ds
	pop es
	rep stosw
	pop cx
	mov byte ptr [bx], 0FFh
	mov ax, cs:[xios_mx_mem_free]
	mov [bx + 0Ah], ax
	add cs:[xios_mx_mem_free], 40h
	pop ax
	mov [bx + 0Ch], ax
	loop init_v31_dtabcb_loop
	mov word ptr [bx + 0Ch], 0
	ret

init_v31_dirbcb:
	mov bx, offset fdc_dirbcb_drive_a
	mov ax, [bx]
	mov cl, [bx + 2]
init_v31_dirbcb_loop:
	mov bx, ax
	db 05h, 10h, 00h				; add ax, 0010h
	mov byte ptr [bx], 0FFh
	mov [bx + 0Ah], ax
	add ax, 400h
	mov [bx + 0Ch], ax
	loop init_v31_dirbcb_loop
	mov word ptr [bx + 0Ch], 0
	ret
ENDIF
xios_mx_mem_free        dw 0000h			; Antal ledige bytes i XIOS dynamisk hukommelses-pulje
xios_mx_low_mem_reserve dw 0000h			; Antal bytes reserveret til lav-hukommelse (sættes ved boot)
xios_mx_mem_avail       dw 0000h			; Tilgængelig hukommelse udover reserve (mem_free - low_mem_reserve)
xios_mx_alloc_ptr:					; Start på XIOS dynamisk hukommelsesallokering (efter XIOS-data)
IF HAS_V31_EXT
	dw xios_saved_fkeys_buf + (NUM_VIR_CONS + 1) * 294h
ELSE
	dw xios_saved_fkeys_buf + (NUM_VIR_CONS + 1) * CON_STATE_BUF_SIZE	; 4F54h (XIOS1) / 6007h (XIOS4)
ENDIF
IF HAS_V31_EXT
xios_mx_free_ptr        dw init_v31_bcb_setup
ELSE
xios_mx_free_ptr        dw xios_mx_mem_free
ENDIF
xios_mx_div_table       dw 10000, 1000, 100, 10, 1	; Divisorer til decimal-output (5 × word)
IF HAS_V31_EXT
xios_cpu_mhz            dw 0006h			; CPU-frekvens (6 eller 8 MHz; bruges af INT 28h fn 75)
xios_mx_mem_limit       dw 0000h			; DTABCB-allokeringsgrænse (0420h i v3.1)
ELSE
xios_mx_mem_limit       dw 0000h			; Øvre grænse for hukommelsesallokering (segment-par, 0=ingen grænse)
ENDIF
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
xios_qcb_link_req:
	RTM_Q_QCB "link_req", 000Fh, 0001h
			dw xios_q_link_buf
xios_qcb_xmit_req:
	RTM_Q_QCB "XMIT_REQ", 000Fh, 000Ah
			dw xios_q_xmit_buf
xios_q_link_buf         db 15 dup (0)			; Link-kø databuffer (15 bytes)
xios_q_xmit_buf         db 150 dup (0)			; Transmit-kø databuffer (150 bytes)
xios_mx_alt_qcb:
	RTM_MX_QCB "MXalt   "
xios_mx_alt_msg:
	RTM_MX_MSG "MXalt   "
xios_mx_cass_qcb:
	RTM_MX_QCB "MXcass  "
xios_mx_cass_msg:
	RTM_MX_MSG "MXcass  "
xios_cas_timeout_counter db 0FFh, 0FFh			; 0xFFFF: timeout deaktiveret ved init (max nedtæller)
xios_cas_buf_ptr        dw 0000h			; Pointer til bånd-databuffer
xios_cas_last_bit       db 00h, 00h, 00h		; Sidst læste bit-state (3 bytes: state, prev, cur)
xios_cas_byte_count     dw 0000h			; Antal bytes overført i akt. blok
xios_cas_block_num      dw 0000h			; Aktuel bloknummer på båndet
xios_cas_state          db 01h				; Båndtilstand: 1=klar/initialiseret
IF HAS_V31_EXT
xios_cpu_mhz_const      dw 4 dup (0)			; 740Ah..7411h
ENDIF

