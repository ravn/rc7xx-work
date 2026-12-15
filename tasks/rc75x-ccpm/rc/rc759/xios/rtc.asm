; =============================================================================
; RC759 Piccoline XIOS — Modul RTC: AutoConfig/NVRAM, Timer-hooks, Tick/RTC, iSBX351 & Tekster
; =============================================================================

xios_autoconfig_table AUTOCONF <256*1024, 256*1024 + 32*1024, 0, 0, 0, 0, 0, 0, 0, 00h, 01h, 0001h>
	db 25 dup (0)					; Ekstra padding efter 24-byte AUTOCONF
IF XIOS_VER GE 230
xios_nvram_table NVRAM <0, 0, , 0, 66h, 0, 47h, 0AAh, 17h, 61h, 60h, 47h, 0AAh, 17h, 61h, 10h, 0A1h, 3Ch, 0, 0, 0, 0, 0, 02h, 0, 0FFh>
ELSE
xios_nvram_table NVRAM <0, 0, , 0, 66h, 0, 47h, 0AAh, 17h, 61h, 60h, 47h, 0AAh, 17h, 61h, 10h, 0E1h, 3Ch, 0, 0, 0, 0, 0, 02h, 0, 0FFh>
ENDIF
; INT 28h fn 3: Returner ES:SI -> NVRAM-konfigurationstabel (xios_nvram_table).
int28_fn_03_get_nvram:
	mov es, word ptr cs:[xios_sysdat_segment_val]	; ES:SI = sysdat:xios_nvram_table;
	mov si, offset xios_nvram_table
	ret						; return ES:SI;

; INT 28h fn 4: Returner ES:SI -> autokonfigurations-tabel (xios_autoconfig_table).
int28_fn_04_get_autoconfig:
	mov es, word ptr cs:[xios_sysdat_segment_val]	; ES:SI = sysdat:xios_autoconfig_table;
	mov si, offset xios_autoconfig_table
	ret						; return ES:SI;

; INT 28h fn 32 (reserveret): registrer bruger-timer-hook CX:DX (kaldes fra IRST).
int28_fn_32_reserved:
	pushf
	cli						; irq_save_disable();
	mov cs:[xios_hook_timer_off], dx		; xios_hook_timer = MK_FP(cx, dx);
	mov word ptr cs:[xios_hook_timer_seg], cx
	popf						; irq_restore();
	ret						; return;

; INT 28h fn 33 (reserveret): nulstil bruger-timer-hook til tom far-ret.
int28_fn_33_reserved:
	pushf
	cli						; irq_save_disable();
	mov ax, offset xios_hook_far_ret
	mov cs:[xios_hook_timer_off], ax		; xios_hook_timer = MK_FP(cs, xios_hook_far_ret);
	mov word ptr cs:[xios_hook_timer_seg], cs
	popf						; irq_restore();
	ret						; return;

; INT 28h fn 34 (reserveret): registrer sekund-/diagnose-hook CX:DX.
int28_fn_34_reserved:
	pushf
	cli						; irq_save_disable();
	mov cs:[xios_hook_sec_off], dx			; xios_hook_sec = MK_FP(cx, dx);
	mov word ptr cs:[xios_hook_sec_seg], cx
	popf						; irq_restore();
	ret						; return;
	pushf
	cli						; /* ubrugt/tilstødende stub: nulstil sekund-hook */
	mov ax, offset xios_hook_far_ret
	mov cs:[xios_hook_sec_off], ax			; xios_hook_sec = MK_FP(cs, xios_hook_far_ret);
	mov word ptr cs:[xios_hook_sec_seg], cs
	popf
	ret						; return;

IF HAS_V31_EXT
; INT 28h fn 67 — Get Net Buffer Information (Partner Guide v3, App. A p. 215)
; Returnerer: ES = net_buf_seg, BX = 0, CX = net_buf_cnt, AX = 94h (net-vektor)
int28_fn_67_get_net_buf:
	mov es, cs:[xios_net_buf_seg]
	mov bx, 0
	mov cx, cs:[xios_net_buf_cnt]
	mov ax, IVT_INT25
	ret

; INT 28h fn 75 — Return CPU type (Partner Guide v3, App. A p. 218)
; Returnerer: AL = 6 (6 MHz) eller 8 (8 MHz)
int28_fn_75_get_cpu_type:
	mov ax, cs:[xios_cpu_mhz]
	and al, 80h
	ret

; INT 28h fn 45 — Multi-iSBX kanalswitch og IRQ5/IRQ7 vektoropsætning
int28_fn_45_multi_isbx:
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.isbx_module_id
	and al, 0Fh
	cmp al, 3
	jne multi_isbx_fail
	cmp ah, 0FFh
	je multi_isbx_read_ctrl
	cmp ah, 0FEh
	je multi_isbx_read_ids
	mov al, ah
	and al, 7
	cmp al, 5
	ja multi_isbx_fail
	mov cl, 3
	shr ah, cl
	and ah, 7
	cmp ah, 5
	ja multi_isbx_fail
	push ax
	shl ah, cl
	or al, ah
	mov dx, PORT_MULTI_ISBX_CTRL
	out dx, al
	pop cx
	mov cl, ch
	xor ch, ch
	call multi_isbx_set_vecs
	xor ax, ax
	jmp short multi_isbx_ret_es

multi_isbx_fail:
	mov ax, 0FFFFh
	ret

multi_isbx_read_ids:
	mov dx, PORT_MULTI_ISBX_ID0 + 4
	in al, dx
	mov bl, al
	sub dx, 2
	in al, dx
	mov ah, al
	sub dx, 2
	in al, dx
	jmp short multi_isbx_ret_es

multi_isbx_read_ctrl:
	mov dx, PORT_MULTI_ISBX_CTRL
	in al, dx
	mov ah, al

multi_isbx_ret_es:
	push cs
	pop es
	mov dx, offset multi_isbx_irq_vecs
	ret

multi_isbx_set_vecs:
	cli
	call multi_isbx_copy_vecs
	sti
	ret

multi_isbx_copy_vecs:
	push ds
	push es
	push cx
	push bx
	push ax
	xor ax, ax
	mov es, ax
	push cs
	pop ds
	mov ax, cx
	mov cl, 3
	shl ax, cl
	mov si, offset multi_isbx_irq_vecs
	add si, ax
	mov di, IVT_IRQ5
	cld
	mov cx, 4
	rep movsb
	mov di, IVT_IRQ7
	mov cx, 4
	rep movsb
	pop ax
	pop bx
	pop cx
	pop es
	pop ds
	ret

multi_isbx_irq_vecs     db 48 dup (0)			; 6 x 8-byte IRQ5/IRQ7 vektorer
multi_isbx_351_present  db 0				; 0FFh hvis iSBX351 fundet på Multi-iSBX

xios_v31_serial_isr_entry:
	call xios_switch_to_priv_stack
	jmp near ptr sio_spurious_isr_eoi
ENDIF

; Tom far-return stub for uregistrerede timer-/sekund-hooks.
xios_hook_far_ret:
	retf						; return far;

xios_hook_timer_off     dw xios_hook_far_ret
xios_hook_timer_seg:
	dw seg xios_hook_far_ret			; Segment (fixed up at load time)
xios_hook_sec_off       dw xios_hook_far_ret
xios_hook_sec_seg:
	dw seg xios_hook_far_ret			; Segment (fixed up at load time)
; System-tick ISR (60 Hz / 1-sekunds tæller): opdaterer 32-bit tick-tæller og falder ind i rtc_1sec_isr.
xios_tick_isr:
	call xios_switch_to_priv_stack			; xios_switch_to_priv_stack();
	inc cs:[xios_tick_low]				; if (++xios_tick_low == 0)
	jne rtc_1sec_isr				;   goto rtc_1sec_isr;
	inc cs:[xios_tick_high]				; xios_tick_high++; /* fald ind i rtc_1sec_isr */

; -----------------------------------------------------------------------------
; Realtidsur (RTC) 1-Sekunds Afbrydelsesrutine (IR3 / Vektor 0x8C)
; MM58167A: http://www.bitsavers.org/components/national/_dataBooks/1989_National_Real_Time_Clock_Handbook.pdf
; Drevet af MM58167A:
; - Tæller floppy-motor timer ned (fdc_motor_timeout_tick / fdc_motor_timeout_tick).
; - Sender EOI via eoi_helper.
; - Signalerer CCP/M-86 Flag 2 ("Second"), som opdaterer systemtid og tidsstyring.
; -----------------------------------------------------------------------------
rtc_1sec_isr:
IF HAS_V31_EXT
	mov byte ptr cs:[crt_vsync_counter], 0
	call crt_check_screen_blank_tick
	call fdc_motor_timeout_tick
	call fdc_recalibrate_all_drives
	call modem_1sec_timeout_tick
	call dpc_release_shared_devices
	mov bx, offset xios_autoconfig_table
	cmp [bx].AUTOCONF.rtc_present, 0FFh
	je rtc_1sec_isr__rtc_1sec_notify
	mov al, RTC_REG_STATUS
	call rtc_read_reg
	jmp short rtc_1sec_isr__rtc_1sec_done

rtc_1sec_isr__rtc_1sec_notify:
	mov al, RTC_REG_MONTH
	mov ah, 0C4h
	call rtc_write_reg

rtc_1sec_isr__rtc_1sec_done:
	call eoi_helper
	mov dx, 2
	call rtm_set_flag
	mov bx, offset prn_desc_local
	cmp [bx].PRN_DESC.abort_timer, 0
	je rtc_v31_prn1_zero
	dec [bx].PRN_DESC.abort_timer
rtc_v31_prn1_zero:
	mov bx, offset prn_desc_serial
	cmp [bx].PRN_DESC.abort_timer, 0
	je rtc_v31_prn2_zero
	dec [bx].PRN_DESC.abort_timer
rtc_v31_prn2_zero:
	mov bx, offset prn_desc_dpc
	cmp [bx].PRN_DESC.abort_timer, 0
	jne rtc_v31_prn3_dec
	mov word ptr cs:[xios_prn_abort_flag], 0
	jmp short rtc_v31_prn_done
rtc_v31_prn3_dec:
	dec [bx].PRN_DESC.abort_timer
rtc_v31_prn_done:
	jmp near ptr xios_isr_exit_iret
ELSE
	mov cs:[crt_vsync_counter], 0			; crt_vsync_counter = 0
	call crt_check_screen_blank_tick		; opdatér skærmblanking-nedtæller
	call fdc_motor_timeout_tick			; tæl floppy-motortimer ned
	call fdc_recalibrate_all_drives			; rekalibrér ventende drev
	call dpc_release_shared_devices			; frigiv DPC hvis timeout udløb
	mov bx, offset xios_autoconfig_table
	cmp [bx].AUTOCONF.rtc_present, 0FFh		; if (autoconf.rtc_present == 0xFF)
	je rtc_1sec_isr__rtc_1sec_notify
	mov al, RTC_REG_STATUS
	call rtc_read_reg				;   rtc_read_reg(RTC_REG_STATUS);
	jmp short rtc_1sec_isr__rtc_1sec_done

rtc_1sec_isr__rtc_1sec_notify:
	; Skriver 0xC4 til RTC_REG_MONTH (0x07, måned-tæller) på hvert 1-sek. interrupt.
	; Ref.: RC759 CPU Reference Manual RCSL-99-0-00825 s.33:
	;   Bit 7 af måned-tæller = SKUDÅRS-FLAG: "set to '1' when the year is a loop year".
	;   0xC4 = 0x80 (skudårs-flag, bit 7) | 0x44 (nedre nibble: ukendt, ugyldigt BCD).
	;   Hvorfor 0x44 genskrives på hvert sek. ukendt — original kildekode er tabt.
	mov al, RTC_REG_MONTH
	mov ah, 0C4h					; bit 7 = skudårs-flag; 0x44-del RC759-specifik, orig. kilde tabt
	call rtc_write_reg				;   rtc_write_reg(RTC_REG_MONTH, 0xC4);

rtc_1sec_isr__rtc_1sec_done:
	call eoi_helper					; eoi_helper();
	mov dx, 2
	call rtm_set_flag				; rtm_set_flag(2); /* "Second"-flag */
	jmp near ptr xios_isr_exit_iret
ENDIF

; -----------------------------------------------------------------------------
; Fælles End-Of-Interrupt (EOI) Hjælperutine
; Sender non-specific EOI (0x20) til ekstern Intel 8259A PIC (PORT_PIC_CMD 0x0000)
; og non-specific EOI (0x8000) til 80186 intern ICU (PORT_PCB_EOI 0xFF22).
; Intel 8259A: https://pdos.csail.mit.edu/6.828/2017/readings/hardware/8259A.pdf
; Intel 80186 ICU: http://www.bitsavers.org/components/intel/80186/270788-001_80186_80188_80C186_80C188_Hardware_Reference_Manual_1990.pdf
; -----------------------------------------------------------------------------
eoi_helper:
	mov al, PIC_EOI_NONSPEC
	out PORT_PIC_CMD, al				; outb(PORT_PIC_CMD, PIC_EOI_NONSPEC);
	mov dx, PORT_PCB_EOI
	mov ax, PCB_EOI_NONSPEC
	out dx, ax					; outw(PORT_PCB_EOI, PCB_EOI_NONSPEC);
	ret						; return;

; Skift fra brugerens stak til XIOS' private ISR-stak og gem registre (DS=SYSDAT).
xios_switch_to_priv_stack:
	pop cs:[xios_tick_subcount]			; ret_addr = pop();
	mov cs:[xios_saved_ss], ss			; xios_saved_ss = SS; xios_saved_sp = SP;
	mov cs:[xios_saved_sp], sp
	push cs
	pop ss
	mov sp, offset xios_saved_stack_guard		; SS:SP = CS:xios_saved_stack_guard;
	push ds
	push es
	pusha						; /* gem DS, ES, alle GP-registre */
	mov ds, word ptr cs:[xios_sysdat_segment_val]	; DS = sysdat_segment;
	jmp word ptr cs:[xios_tick_subcount]		; goto *ret_addr;

; Afslut ISR ved at gendanne stak/registre og hoppe via SYSDAT-dispatcher.
xios_isr_exit_dispatch:
	popa
	pop es
	pop ds						; /* gendan GP-registre, ES, DS */
	mov ss, cs:[xios_saved_ss]			; SS:SP = xios_saved_ss:xios_saved_sp;
	mov sp, cs:[xios_saved_sp]
	jmp dword ptr cs:[sysdat_dispatcher]		; goto *sysdat_dispatcher;

; Afslut ISR ved at gendanne stak/registre og returnere med IRET.
xios_isr_exit_iret:
	popa
	pop es
	pop ds						; /* gendan GP-registre, ES, DS */
	mov ss, cs:[xios_saved_ss]			; SS:SP = xios_saved_ss:xios_saved_sp;
	mov sp, cs:[xios_saved_sp]
	iret						; return from interrupt;
	db 96 dup (0)					; 0AF5E..0AFBD ISR-stakskift guard-område
xios_saved_stack_guard  dw 0000h			; ISR stakskift-markør (overskrevet ved stak-swap, kontrolleret ved retur)
xios_saved_ss           dw 0000h			; Gemt SS-register (bruger-stak segment, gemmes ved ISR-entry)
xios_saved_sp           dw 0000h			; Gemt SP-register (bruger-stakpeger, gemmes ved ISR-entry)
xios_tick_subcount      dw 0000h			; Systemtakt deltæller (nedtæller til næste sekund-tick)
xios_tick_low           dw 0000h			; Systemtakt tæller lavt ord (opdateres ved hvert sekund-tick)
xios_tick_high          dw 0000h			; Systemtakt tæller højt ord (tid siden boot i timer)

; -----------------------------------------------------------------------------
; National Semiconductor MM58167A Real Time Clock (RTC) I/O Rutiner
; Reference: 1989 National Real Time Clock Handbook (indeholder MM58167A datablad)
;   http://www.bitsavers.org/components/national/_dataBooks/1989_National_Real_Time_Clock_Handbook.pdf
; -----------------------------------------------------------------------------
; Skriv værdi AH til MM58167A RTC-register AL (0..1Fh).
rtc_write_reg:
	mov dx, PORT_RTC_ADDR				; /* DX = PORT_RTC_ADDR (0x5C) */
	and al, RTC_ADDR_REG_MASK			; reg &= 0x1F; /* write-mode (bit 7=0) */
	out dx, al					; outb(PORT_RTC_ADDR, reg);
	sub dx, 2					; /* DX = PORT_RTC_DATA (0x5A) */
	xchg ah, al
	out dx, al					; outb(PORT_RTC_DATA, val);
	xchg ah, al
	add dx, 2
	or al, RTC_ADDR_WPULSE				; /* bit 6 = RTC_ADDR_WPULSE (skrivepuls ON) */
	out dx, al					; outb(PORT_RTC_ADDR, reg | WPULSE);
	nop						; /* 4x nop (~2 us @ 6 MHz): >=950 ns (tWRY+tRY; refman: 1 us) */
	nop
	nop
	nop
	and al, RTC_ADDR_REG_MASK			; /* bit 6 = 0 (skrivepuls OFF) */
	out dx, al					; outb(PORT_RTC_ADDR, reg);
	ret						; return;

; Læs MM58167A RTC-register AL -> returner værdi i AL.
rtc_read_reg:
	mov dx, PORT_RTC_ADDR				; /* DX = PORT_RTC_ADDR (0x5C) */
	or al, RTC_ADDR_READ_MODE			; ctrl = reg | READ_MODE; /* bit 7=1 (læs) */
	out dx, al					; outb(PORT_RTC_ADDR, ctrl); /* sæt adresse */
	or al, RTC_ADDR_READ_MODE OR RTC_ADDR_RPULSE	; ctrl |= RPULSE; /* bit 5=1 (læsepuls ON) */
	out dx, al					; outb(PORT_RTC_ADDR, ctrl);
	nop						; /* 4x nop (~2 us @ 6 MHz): >=950 ns (tRRY+tRYD; refman: 1 us) */
	nop
	nop
	nop
	xchg ah, al					; /* gem ctrl i AH */
	in al, dx					; val = inb(PORT_RTC_ADDR); /* læs data */
	xchg ah, al					; /* gem val i AH, hent ctrl i AL */
	and al, RTC_ADDR_READ_MODE OR RTC_ADDR_REG_MASK	; ctrl &= ~RPULSE; /* bit 5=0 (læsepuls OFF) */
	out dx, al					; outb(PORT_RTC_ADDR, ctrl);
	xchg ah, al					; /* flyt data tilbage til AL */
	ret						; return val;

; INT 28h fn 12: send byte DL til SN76489A lydchip via RTC/SOUND I/O-bus.
int28_fn_12_sound:
	mov ah, dl					; /* gem lydbyte DL i AH */
	in al, PORT_SOUND				; (void)inb(PORT_SOUND); /* aktivér lyd-latch */
	call io_bus_delay				; io_bus_delay();
	xor al, al
	out PORT_RTC_ADDR, al				; outb(PORT_RTC_ADDR, 0); /* nulstil adresse-latch */
	call io_bus_delay				; io_bus_delay();
	xchg ah, al
	out PORT_RTC_DATA, al				; outb(PORT_RTC_DATA, data); /* skriv lydbyte */
	call io_bus_delay				; io_bus_delay();
	out PORT_SOUND, al				; outb(PORT_SOUND, data); /* latch til SN76489A */
	call io_bus_delay				; io_bus_delay();
	ret						; return;

; -----------------------------------------------------------------------------
; Bus-Genopretningsforsinkelse for langsomme NMOS/CMOS periferikredsløb
; (MM58167A RTC og SN76489A lydgenerator kræver settling time mellem I/O-adgange).
; MM58167A: http://www.bitsavers.org/components/national/_dataBooks/1989_National_Real_Time_Clock_Handbook.pdf
; -----------------------------------------------------------------------------
io_bus_delay:
	mov cx, 1Eh					; for (cx = 0x1E; cx > 0; cx--)

io_bus_delay__delay_loop:
	loop io_bus_delay__delay_loop			;   ;
	ret						; return;

; INT 28h fn 19: returner 32-bit tick-tæller (DX:AX/BX) og VSYNC-deltæller (CX).
int28_fn_19_timer:
	mov dx, cs:[xios_tick_high]			; DX = xios_tick_high;
	mov ax, cs:[xios_tick_low]			; AX = xios_tick_low;
IF HAS_V31_EXT
	mov cl, byte ptr cs:[crt_vsync_counter]
ELSE
	mov cl, cs:[crt_vsync_counter]			; CX = (uint16_t)crt_vsync_counter;
ENDIF
	xor ch, ch
	mov bx, ax					; BX = xios_tick_low;
	ret						; return;

; Intel iSBX 351 Serial Multimodule Board (INT 28H Func 23/24/50)
; Reference: iSBX 351 Serial Multimodule Board Hardware Reference Manual (Oct 1980)
;   https://www.bitsavers.org/pdf/intel/iSBX/9803190B_iSBX_351_Serial_Multimodule_Board_Hardware_Reference_Manual_Oct80.pdf
; INT 28H Function 23 — Returns status of iSBX351 controller (if installed) (Manual p. 201)
; Entry: AL=23; Return: AX=status
int28_fn_23_isbx_status:
	mov dx, PORT_ISBX_MCS0_02
	in al, dx					; st = inb(PORT_ISBX_MCS0_02); /* 8251A status */
	mov bl, al
	xchg al, ah
	xor al, al					; ax = (st << 8) & 0x7000; /* PE/OE/FE -> AH bits 6:4 */
	shl ah, 1
	and ah, 70h
	test bl, 1					; if (st & USART_TXRDY)
	je con_data_read__con_read_loop
	or al, 20h					;   al |= 0x20;

con_data_read__con_read_loop:
	test bl, 2					; if (st & USART_RXRDY)
	je con_data_read__con_read_check_status
	or al, 1					;   al |= 0x01;

con_data_read__con_read_check_status:
	test bl, 4					; if (st & USART_TXE)
	je con_data_read__con_read_done
	or al, 4					;   al |= 0x04;

con_data_read__con_read_done:
	test bl, 80h					; if (st & USART_DSR)
	je con_data_read__ret
	or al, 8					;   al |= 0x08;
con_data_read__ret:
	ret						; return ax;

; INT 28H Function 50 — Reset iSBX351 controller (Manual p. 210)
; Entry: AL=50; Return: Undefined
int28_fn_50_isbx_reset:
	mov al, 1					; AL=1: kanal A / iSBX351
	call diag_format_error_record			; diag_format_error_record(1); /* DI = &diag_err_record_buf */
	push cs
	push di
	mov ax, 18h					; fn 24 = int28_fn_24_isbx_init
	int 28h						; int28(24, MK_FP(CS, DI));
	add sp, 4
	ret						; return;

; Formatér iSBX351-konfigurations-/fejlpost i diag_err_record_buf (AL=0 -> fra NVRAM).
diag_format_error_record:
	mov di, offset diag_err_record_buf

	mov [di].ISBX_INIT_PARM.chan_cfg, al		; chan_cfg = AL (0=kanal B, 1=iSBX351)

	mov bx, offset xios_nvram_table
IF HAS_V31_EXT
	mov al, [bx].NVRAM.isbx_baud_mode
	mov ah, al
	and al, 0Fh
	mov [di].ISBX_INIT_PARM.baud_mode, al
	mov al, [bx + 42h]
	and al, 0Fh
	mov [di].ISBX_INIT_PARM.xon_xoff, al
	and ah, 0F0h
	mov cl, 4
	shr ah, cl
	mov [di].ISBX_INIT_PARM.rx_baud, ah
	mov [di].ISBX_INIT_PARM.tx_baud, ah
	mov [di].ISBX_INIT_PARM.reg_count, 5
	mov [di].ISBX_INIT_PARM.wr4_reg, SIO_WR4
	mov al, [bx].NVRAM.stop_parity
	mov [di].ISBX_INIT_PARM.wr4_val, al
	mov [di].ISBX_INIT_PARM.wr5_reg, SIO_WR5
	mov al, [bx].NVRAM.rts_initial
	mov [di].ISBX_INIT_PARM.wr5_val, al
	mov [di].ISBX_INIT_PARM.ch_a.wr2_reg, SIO_WR2
	mov [di].ISBX_INIT_PARM.ch_a.wr2_val, 40h
	mov [di].ISBX_INIT_PARM.ch_a.wr1_reg, SIO_WR1
	mov al, [bx].NVRAM.chan_a_wr1
	mov [di].ISBX_INIT_PARM.ch_a.wr1_val, al
	mov [di].ISBX_INIT_PARM.ch_a.wr3_reg, SIO_WR3
	mov al, [bx].NVRAM.char_bits
	mov [di].ISBX_INIT_PARM.ch_a.wr3_val, al
	ret
ELSE
	or al, al
	jne diag_format_error_record__diag_format_custom

	mov [di].ISBX_INIT_PARM.baud_mode, 0		; 0 = virtuel konsol
	mov [di].ISBX_INIT_PARM.xon_xoff, 0		; XON/XOFF fra

	mov al, [bx].NVRAM.chan_b_baud
	mov ah, al
	and al, 0F0h
	mov cl, 4
	shr al, cl
	mov [di].ISBX_INIT_PARM.rx_baud, al		; rx_baud = øvre 4 bits af nvram.chan_b_baud (>> 4)

	and ah, 0Fh
	mov [di].ISBX_INIT_PARM.tx_baud, ah		; tx_baud = nederste 4 bits af nvram.chan_b_baud (& 0Fh)

	mov [di].ISBX_INIT_PARM.reg_count, 4		; reg_count = 4 (4 WR-par: WR4, WR5, WR1, WR3)

	mov [di].ISBX_INIT_PARM.wr4_reg, SIO_WR4	; par 0: WR4
	mov al, [bx].NVRAM.chan_b_stop_parity
	mov [di].ISBX_INIT_PARM.wr4_val, al		; par 0: WR4 = chan_b_stop_parity

	mov [di].ISBX_INIT_PARM.wr5_reg, SIO_WR5	; par 1: WR5

	mov al, [bx].NVRAM.chan_b_rts_initial
	mov [di].ISBX_INIT_PARM.wr5_val, al		; par 1: WR5 = chan_b_rts_initial

	mov [di].ISBX_INIT_PARM.ch_b.wr1_reg, SIO_WR1	; par 2: WR1

	mov al, [bx].NVRAM.chan_b_wr1
	mov [di].ISBX_INIT_PARM.ch_b.wr1_val, al	; par 2: WR1 = chan_b_wr1

	mov [di].ISBX_INIT_PARM.ch_b.wr3_reg, SIO_WR3	; par 3: WR3

	mov al, [bx].NVRAM.chan_b_char_bits
	mov [di].ISBX_INIT_PARM.ch_b.wr3_val, al	; par 3: WR3 = chan_b_char_bits
	ret

diag_format_error_record__diag_format_custom:
	mov al, [bx].NVRAM.isbx_baud_mode
	mov ah, al
	and al, 0Fh
	mov [di].ISBX_INIT_PARM.baud_mode, al		; baud_mode = nederste 4 bits af nvram.isbx_baud_mode (& 0Fh)

	mov [di].ISBX_INIT_PARM.xon_xoff, 0		; XON/XOFF fra

	and ah, 0F0h
	mov cl, 4
	shr ah, cl
	mov [di].ISBX_INIT_PARM.rx_baud, ah		; rx_baud = øvre 4 bits af nvram.isbx_baud_mode (>> 4)
	mov [di].ISBX_INIT_PARM.tx_baud, ah		; tx_baud = samme (øvre 4 bits af nvram.isbx_baud_mode)

	mov [di].ISBX_INIT_PARM.reg_count, 5		; reg_count = 5 (5 WR-par: WR4, WR5, WR2, WR1, WR3)

	mov [di].ISBX_INIT_PARM.wr4_reg, SIO_WR4	; par 0: WR4

	mov al, [bx].NVRAM.stop_parity
	mov [di].ISBX_INIT_PARM.wr4_val, al		; par 0: WR4 = stop_parity

	mov [di].ISBX_INIT_PARM.wr5_reg, SIO_WR5	; par 1: WR5

	mov al, [bx].NVRAM.rts_initial
	mov [di].ISBX_INIT_PARM.wr5_val, al		; par 1: WR5 = rts_initial

	mov [di].ISBX_INIT_PARM.ch_a.wr2_reg, SIO_WR2	; par 2: WR2

	mov [di].ISBX_INIT_PARM.ch_a.wr2_val, 40h	; par 2: WR2 = 8274 int-vektor 40h; ignoreres på Piccoline

	mov [di].ISBX_INIT_PARM.ch_a.wr1_reg, SIO_WR1	; par 3: WR1

	mov al, [bx].NVRAM.chan_a_wr1
	mov [di].ISBX_INIT_PARM.ch_a.wr1_val, al	; par 3: WR1 = chan_a_wr1

	mov [di].ISBX_INIT_PARM.ch_a.wr3_reg, SIO_WR3	; par 4: WR3

	mov al, [bx].NVRAM.char_bits
	mov [di].ISBX_INIT_PARM.ch_a.wr3_val, al	; par 4: WR3 = char_bits
	ret
ENDIF

diag_err_record_buf     db 16 dup (0)			; ................
IF HAS_V31_EXT
isbx_v31_helper_58dc:
	push ax
	push bx
	push cx
	push dx
	call modem_sync_nvram_config
	pop dx
	pop cx
	pop bx
	pop ax
ENDIF
; INT 28H Function 24 — Initializes iSBX351 controller (if installed) (Manual p. 201)
; Entry: AL=24, [SP+0]=parameter block offset, [SP+2]=parameter block segment
; Return: Undefined
int28_fn_24_isbx_init:
IF HAS_V31_EXT
	push bp
	mov bp, sp
	add bp, 2
	les di, dword ptr [bp].INT28_FRAME.buf_off
	mov cl, es:[di].ISBX_INIT_PARM.chan_cfg
	mov dl, es:[di].ISBX_INIT_PARM.xon_xoff
	call int28_fn_18_reserved
	mov bl, es:[di].ISBX_INIT_PARM.rx_baud
	xor bh, bh
	shl bx, 1
	mov ax, cs:[bx + diag_dummy_isr_stub]
	push ax
	mov dx, PORT_ISBX_MCS1_06
	mov al, 076h
	out dx, al
	pop ax
	mov dx, 0312h
	mov byte ptr cs:[diag_timer_isr_ptr], al
	out dx, al
	xchg ah, al
	mov byte ptr cs:[diag_timer_isr_ptr + 1], al
	out dx, al
	mov bl, es:[di].ISBX_INIT_PARM.tx_baud
	xor bh, bh
	shl bx, 1
	mov ax, cs:[bx + diag_dummy_isr_stub]
	push ax
	mov dx, PORT_ISBX_MCS1_06
	mov al, PIT_CW_C2_MODE3
	out dx, al
	pop ax
	mov dx, PORT_ISBX_MCS1_04
	mov byte ptr cs:[diag_timer_isr_ptr + 2], al
	out dx, al
	xchg ah, al
	mov byte ptr cs:[diag_timer_isr_ptr + 3], al
	out dx, al
	mov cl, es:[di].ISBX_INIT_PARM.reg_count
	xor ch, ch
	add di, 6
	cmp cx, 0
	je isbx_v31_skip
	mov bx, offset xios_nvram_table
	jmp near ptr isbx_v31_loop
isbx_v31_skip:
	jmp near ptr isbx_init_exit
isbx_v31_loop:
	mov al, es:[di]
	inc di
	mov ah, es:[di]
	inc di
	cmp al, SIO_WR3
	jne isbx_v31_chk_wr4
	cmp byte ptr cs:[modem_active], 0
	je isbx_v31_wr3_nv
	and ah, 0FEh
	or ah, byte ptr cs:[modem_wr3_mask]
	mov byte ptr cs:[modem_isbx_wr3_val], ah
isbx_v31_wr3_nv:
	mov [bx].NVRAM.char_bits, ah
	jmp short isbx_v31_next
isbx_v31_chk_wr4:
	cmp al, SIO_WR4
	jne isbx_v31_chk_wr5
	mov [bx].NVRAM.stop_parity, ah
	jmp short isbx_v31_next
isbx_v31_chk_wr5:
	cmp al, SIO_WR5
	jne isbx_v31_next
	cmp byte ptr cs:[modem_active], 0
	je isbx_v31_wr5_nv
	and ah, 75h
	or ah, byte ptr cs:[modem_wr5_mask]
	mov byte ptr cs:[modem_isbx_wr5_val], ah
isbx_v31_wr5_nv:
	mov [bx].NVRAM.rts_initial, ah
isbx_v31_next:
	loop isbx_v31_loop
	mov dx, PORT_ISBX_MCS0_02
	mov al, 2
	out dx, al
	nop
	nop
	nop
	out dx, al
	nop
	nop
	nop
	add al, USART8251_CMD_IR
	out dx, al
	push bx
	mov al, [bx].NVRAM.stop_parity
	mov bl, [bx].NVRAM.char_bits
	mov cl, 6
	shr bl, cl
	cmp bl, 1
	je xios_init__init_drive_type2
	cmp bl, 2
	jne xios_init__init_drive_fcr_store
	mov bl, 1
	jmp short xios_init__init_drive_fcr_store
ELSE
	push bp
	mov bp, sp
	add bp, 2
	les di, dword ptr [bp].INT28_FRAME.buf_off
	mov cl, es:[di].ISBX_INIT_PARM.chan_cfg
	mov dl, es:[di].ISBX_INIT_PARM.xon_xoff
	call int28_fn_18_reserved
	mov bl, es:[di].ISBX_INIT_PARM.rx_baud
	xor bh, bh
	shl bx, 1
	mov ax, cs:[bx + diag_dummy_isr_stub]		; hent 8253-divisor for baudrate-indeks
	push ax
	mov dx, PORT_ISBX_MCS1_06
	mov al, PIT_CW_C2_MODE3				; 8253 Counter 2: LSB+MSB, Mode 3 (baudrate-generator)
	out dx, al
	pop ax
	mov dx, PORT_ISBX_MCS1_04
	out dx, al					; skriv divisor LSB
	xchg ah, al
	out dx, al					; skriv divisor MSB
	mov cl, es:[di].ISBX_INIT_PARM.reg_count
	xor ch, ch
	add di, 6					; peg på wr4_reg (+6)
	cmp cx, 0
	je isbx_init_skip_drives
	mov bx, offset xios_nvram_table

xios_jmp_init:
	jmp near ptr xios_init

isbx_init_skip_drives:
	jmp near ptr isbx_init_exit


; Initialiser iSBX351 seriel multimodul ud fra boot-parametre (ES:DI, CX poster).
xios_init:
	mov al, es:[di]					; for (; cx > 0; cx--) {
	inc di
	mov ah, es:[di]
	inc di
	cmp al, SIO_WR3					;   if (tag == WR3) nvram.char_bits = val;
	jne xios_init__init_fdc_drives
	mov [bx].NVRAM.char_bits, ah
	jmp short xios_init__init_drive_params

xios_init__init_fdc_drives:
	cmp al, SIO_WR4					;   else if (tag == WR4) nvram.stop_parity = val;
	jne xios_init__init_next_drive
	mov [bx].NVRAM.stop_parity, ah
	jmp short xios_init__init_drive_params

xios_init__init_next_drive:
	cmp al, SIO_WR5					;   else if (tag == WR5) nvram.rts_initial = val;
	jne xios_init__init_drive_params
	mov [bx].NVRAM.rts_initial, ah

xios_init__init_drive_params:
	loop xios_init					; }
	mov dx, PORT_ISBX_MCS0_02
	mov al, 2					; reset 8251A USART på iSBX351 (02h, 02h, 42h = IR)
	out dx, al
	nop
	nop
	nop
	out dx, al
	nop
	nop
	nop
	add al, USART8251_CMD_IR			; 02h + 40h = 42h (Internal Reset -> Mode-ventetilstand)
	out dx, al
	push bx
	mov al, [bx].NVRAM.stop_parity			; byg 8251A Mode Instruction fra 8274 WR4 + WR3:
	mov bl, [bx].NVRAM.char_bits
	mov cl, 6
	shr bl, cl					; WR3 bits 7:6 -> tegnlængde (0=5, 1=7, 2=6, 3=8 bits)
	cmp bl, 1
	je xios_init__init_drive_type2
	cmp bl, 2
	jne xios_init__init_drive_fcr_store
	mov bl, 1					; 8274 WR3=2 (6 bits) -> 8251A Mode=1 (6 bits)
	jmp short xios_init__init_drive_fcr_store
ENDIF

xios_init__init_drive_type2:
	mov bl, 2					; 8274 WR3=1 (7 bits) -> 8251A Mode=2 (7 bits)

xios_init__init_drive_fcr_store:
	mov cl, 2
	shl bl, cl					; flyt tegnlængde til 8251A Mode bits 3:2
	or bl, USART8251_MODE_BAUD16X			; bits 1:0 = 10b (×16 baud-faktor)
	mov cl, 4
	shl al, cl					; flyt WR4 bits 3:0 (stopbits/paritet) til Mode bits 7:4
	or al, bl
IF HAS_V31_EXT
	mov byte ptr cs:[usart8251_mode_shadow], al
ENDIF
	out dx, al					; skriv 8251A Mode Instruction
	pop bx
	mov al, [bx].NVRAM.char_bits			; byg 8251A Command Instruction:
	mov cl, 2
	shl al, cl					; WR3 bit 0 (RxEN) -> 8251A Command bit 2 (RxE)
	mov bl, [bx].NVRAM.rts_initial
	test bl, SIO_WR5_DTR				; WR5 DTR -> 8251A Command DTR
	je xios_init__init_drive_check_step
	or al, USART8251_CMD_DTR

xios_init__init_drive_check_step:
	test bl, SIO_WR5_SBRK				; WR5 Send Break -> 8251A Command Send Break
	je xios_init__init_drive_step_rate
	or al, USART8251_CMD_SBRK

xios_init__init_drive_step_rate:
	test bl, SIO_WR5_TX_EN				; WR5 TxEN -> 8251A Command TxEN
	je xios_init__init_drive_store_step
	or al, USART8251_CMD_TX_EN

xios_init__init_drive_store_step:
	test bl, SIO_WR5_RTS				; WR5 RTS -> 8251A Command RTS
	je xios_init__init_drive_done
	or al, USART8251_CMD_RTS

xios_init__init_drive_done:
	or al, USART8251_CMD_ERR_RST			; Error Reset (nulstil PE/OE/FE)
IF HAS_V31_EXT
	mov byte ptr cs:[usart8251_cmd_shadow], al
ENDIF
	out dx, al					; skriv 8251A Command Instruction

isbx_init_exit:
	pop bp
	ret

; Diagnostik timer-periode tabeller (11 × dw, valgt ved boot baseret på PCB T0_MAXA):
; Bruges til REPT-ISR frekvenstest og lydsignal; valgt i init: T0_MAXA=0x1A → chain, ellers timer.
; Værdier er timer-genindlæsningsperioder for en eksponentiel frekvens-sweep.
diag_dummy_isr_timer:
IF HAS_V31_EXT
	mov ax, word ptr cs:[diag_timer_isr_ptr]
	mov bx, word ptr cs:[diag_timer_isr_ptr + 2]
	mov cl, byte ptr cs:[usart8251_mode_shadow]
	mov ch, byte ptr cs:[usart8251_cmd_shadow]
	ret
diag_timer_isr_ptr      dw 0, 0
diag_dummy_isr_stub label word
	dw 0400h, 0400h, 02BAh, 0200h, 0100h
	dw 0080h, 0040h, 0020h, 0010h, 0008h
diag_fast_movsb_iret:
	rep movsb
	iret
diag_fast_movsw_iret:
	rep movsw
	iret
xios_diag_enter_menu:
	cli
	call dword ptr cs:[xios_hook_sec_off]
	push ds
	pop es
	mov bx, offset crt_82730_cb_status
	stc
	jmp dword ptr cs:[diag_abort_hook_target]
diag_abort_hook_target  dw 0000h, 0FFFFh
diag_err_intercept_entry:
xios_v31_int94_stub:
	call xios_switch_to_priv_stack
	int 31h
	call eoi_helper
	jmp near ptr xios_isr_exit_iret
xios_fpu_err_isr:
	push cs
	pop ds
	nop
	db 0DBh, 0E1h					; fninit
	nop
	db 2Eh, 0D9h, 36h
	dw offset diag_err_status_buf			; fstsw word ptr cs:[diag_err_status_buf]
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	wait
	db 0DBh, 0E2h					; fnclex
	mov si, offset diag_err_status_buf
	mov bx, cs:[sysdat_openvec]
	test bx, bx
	jz xios_fpu_err_done
	mov al, [si + 2]
	test al, 3Ah
	jnz xios_fpu_err_done
	and [bx].PROC_DESC.flag, word ptr 0FFFDh
	or [bx].PROC_DESC.flag, 80h
xios_fpu_err_done:
	mov byte ptr [si + 2], 0
	wait
	db 2Eh, 0D9h, 26h
	dw offset diag_err_status_buf			; fldenv cs:[diag_err_status_buf]
	wait
	iret
diag_err_status_buf     db 14 dup (0)
ELSE
	dw 03A8h, 0270h, 01AAh, 0138h, 009Ch, 004Eh	; — 11 × dw, 50Hz-systemtakt variant
	dw 0027h, 0013h, 000Ah, 0005h, 0005h
diag_dummy_isr_chain:
	dw 04E0h, 0340h, 0238h, 01A0h, 00D0h, 0068h	; — 11 × dw, 60Hz-systemtakt (kædet timer) variant
	dw 0034h, 001Ah, 000Dh, 0006h, 0003h
diag_timer_isr_ptr label word
	dw diag_dummy_isr_timer				; — pointer til aktiv tabel + 11 × timer-genindlæsning ; peger på enten timer- eller chain-tabel
	dw 1388h, 0D05h, 08E1h, 0683h, 0341h, 01A0h	; timer-reload: 5000→1000Hz, 3333→1500Hz, 2273→2200Hz, 1667→3000Hz...
	dw 00D0h, 0068h, 0034h, 001Ah, 000Dh		; ...fortsat eksponentiel sweep til ~38kHz
diag_dummy_isr_stub label word
	dw 0400h, 0400h, 02BAh, 0200h, 0100h		; — 10 × dw, iSBX DMA-overførselstal (1024→8, halveret)
	dw 0080h, 0040h, 0020h, 0010h, 0008h
; Hurtig blokkopiering (rep movsb/movsw + iret) kaldt via diagnose-/systemvektor.
diag_fast_movsb_iret:
	rep movsb					; memcpy(es:di, ds:si, cx);
	iret						; return from interrupt;

diag_fast_movsw_iret:
	rep movsw					; memcpy_words(es:di, ds:si, cx);
	iret						; return from interrupt;

; Kald sekund-hook og reset maskinen via 80186 reset-vektor FFFF:0000 (Ctrl+Alt+0Eh).
xios_diag_enter_menu:
	push bx
	call dword ptr cs:[xios_hook_sec_off]		; (*xios_hook_sec)();
	pop bx
	stc						; CF = 1;
	jmp dword ptr cs:[diag_abort_hook_target]	; goto 0xFFFF:0000; /* CPU reset */

diag_abort_hook_target  dw 0000h, 0FFFFh		; 80186 reset far-pointer (FFFF:0000)
; Fejl-/interrupt-opfangningsvektor: sender EOI og nulstiller åbningsflag i SYSDAT.
diag_err_intercept_entry:
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_val]	; DS = sysdat_segment;
	mov cs:[xios_saved_ss], ss			; xios_saved_ss = SS; xios_saved_sp = SP;
	mov cs:[xios_saved_sp], sp
	mov ss, word ptr cs:[xios_sysdat_segment_val]	; SS:SP = sysdat:xios_saved_stack_guard;
	mov sp, offset xios_saved_stack_guard
	push ax
	push bx
	push si
	xor ax, ax
	call eoi_helper					; eoi_helper();
	mov bx, cs:[sysdat_openvec]			; bx = sysdat_openvec;
	test bx, bx					; if (bx != NULL && (diag_err_status_buf[2] & 0x3A) == 0) {
	je diag_err_intercept_entry__diag_hook_ret
	mov si, offset diag_err_status_buf
	mov al, [si + 2]
	test al, 3Ah
	jne diag_err_intercept_entry__diag_hook_ret
	and [bx].PROC_DESC.flag, word ptr 0FFFDh	;   bx->flag &= ~0x0002;
	or [bx].PROC_DESC.flag, 80h			;   bx->flag |= 0x0080;

diag_err_intercept_entry__diag_hook_ret:		; }
	mov byte ptr [si + 2], 0			; diag_err_status_buf[2] = 0;
	pop si
	pop bx
	pop ax
	mov ss, cs:[xios_saved_ss]			; SS:SP = xios_saved_ss:xios_saved_sp;
	mov sp, cs:[xios_saved_sp]
	pop ds
	iret						; return from interrupt;

diag_err_status_buf     db 14 dup (0)			; ..............
ENDIF
; Uventet interrupt-handler: formaterer "Interrupt=<nr> <proces> <CS:IP>", udskriver og genaktiverer proces.
xios_int3_handler:
IF HAS_V31_EXT
	cli
	mov ax, cs
	mov es, ax
	mov ds, ax
	pop ax
	dec ax
	mov di, offset xios_diag_slot_int_num
	call hex_to_ascii_byte
	pop ax
	pop ax
	pop bx
	pop ax
	mov di, offset xios_diag_slot_process
	mov si, offset xios_diag_str_interrupt
xios_diag_format_proc_and_csip:
	push si
	mov si, cs:[sysdat_rlr]
	mov bp, [si].PROC_DESC.uda
	lea si, [si].PROC_DESC.proc_name
	mov cx, 4
	rep movsw
	inc di
	call hex_to_ascii_word
	mov al, ':'
	stosb
	mov ax, bx
	call hex_to_ascii_word
	pop si
	mov es, bp
	call con_puts
	mov bx, cs:[sysdat_rlr]
	and [bx].PROC_DESC.flag, 0FDFDh
	mov cx, RTM_SVC_PROC_READY
	mov dx, 0FFFFh
	jmp near ptr rtm_process_svc_call
ELSE
	cli						; irq_disable();
	mov ax, cs
	mov es, ax
	mov ds, ax					; DS = ES = CS;
	mov si, cs:[sysdat_rlr]				; pd = sysdat_rlr;
	mov bp, [si].PROC_DESC.uda			; uda = pd->uda;
	lea si, [si].PROC_DESC.proc_name
	mov di, offset xios_diag_slot_process
	mov cx, 4
	rep movsw					; memcpy(slot_process, pd->proc_name, 8);
	pop ax
	sub ax, word ptr 1				; int_num = pop() - 1;
	mov di, offset xios_diag_slot_int_num
	call hex_to_ascii_word				; hex_to_ascii_word(slot_int_num, int_num);
	pop ax
	pop ax
	pop ax						; /* spring over gemte registre på stakken */
	mov di, offset xios_diag_slot_ip
	call hex_to_ascii_word				; hex_to_ascii_word(slot_ip, ret_ip);
	pop ax
	mov di, offset xios_diag_slot_cs
	call hex_to_ascii_word				; hex_to_ascii_word(slot_cs, ret_cs);
	mov si, offset xios_diag_str_interrupt
	mov es, bp
	call con_puts					; con_puts(uda, xios_diag_str_interrupt);
	mov bx, cs:[sysdat_rlr]
	and [bx].PROC_DESC.flag, 0FDFDh			; pd->flag &= ~0x0202;
	mov cx, RTM_SVC_PROC_READY
	mov dx, 0FFFFh
	jmp near ptr rtm_process_svc_call		; return rtm_process_svc_call(RTM_SVC_PROC_READY, 0xFFFF);
ENDIF

xios_diag_str_interrupt db (xios_diag_str_end - xios_diag_str_start)	; Pascal længdebyte (34 / 0x22)
IF HAS_V31_EXT
xios_diag_str_start     db "Interrupt="
xios_diag_slot_int_num  db 4 dup (" ")
xios_diag_slot_process  db "abcdefgh "
xios_diag_slot_cs       db "xxxx:"
xios_diag_slot_ip       db "xxxx"
ELSE
xios_diag_str_start     db "Interrupt="
xios_diag_slot_int_num  db 6 dup (" ")
xios_diag_slot_process  db 9 dup (" ")
xios_diag_slot_cs       db "    :"
xios_diag_slot_ip       db "    "
ENDIF
xios_diag_str_end:

; Konverter 16-bit ord AX (eller byte AL / nibble) til hex-ASCII ved ES:DI.
hex_to_ascii_word:
	cld
	push ax
	mov al, ah
	call hex_to_ascii_byte				; hex_to_ascii_byte(es:di, ax >> 8);
	pop ax						; /* fald igennem til lav byte */

hex_to_ascii_byte:
	push ax
	mov cl, 4
	shr al, cl
	call hex_to_ascii_nibble			; hex_to_ascii_nibble(es:di, al >> 4);
	pop ax						; /* fald igennem til lav nibble */

hex_to_ascii_nibble:
	and al, 0Fh					; nibble = al & 0x0F;
	add al, 90h					; /* DAA-trick: konverter 0..15 til '0'..'9','A'..'F' */
	daa
	adc al, 40h
	daa
	stosb						; *es:di++ = hex_char;
	ret						; return;
; =============================================================================
; RC759 Piccoline Skærmtrimning & Diagnostic Menu (0x0B34B - 0x0B4FC)
; Reference: Piccoline Programmer's Guide v2, §4.3 Skærmtrimning (p. 50-54)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=60
; =============================================================================
xios_vmenu_title        db 14h, 20h, 0FFh
	db_dk "759 SKÆRMTRIMNING "
xios_vmenu_str_blink    db 0Ch
	db_dk "Markør Blink"
xios_vmenu_str_height   db 0Ch
	db_dk "Markør Højde"
xios_vmenu_str_scroll   db 0Ch
	db_dk "Blød Rulning"
xios_vmenu_str_color    db 0Eh
	db_dk "Standard Farve"
xios_vmenu_str_blank    db 0Eh
	db_dk "Sluk Skærm"
	db "    "
xios_vmenu_opt_sort     db "sort   "
xios_vmenu_opt_blue:
	db_dk "blå    "
xios_vmenu_opt_green:
	db_dk "grøn   "
xios_vmenu_opt_cyan     db "cyan   "
xios_vmenu_opt_red:
	db_dk "rød    "
xios_vmenu_opt_magenta  db "magenta"
xios_vmenu_opt_yellow   db "gul    "
xios_vmenu_opt_white    db "hvid   "
xios_vmenu_opt_no       db "NEJ "
xios_vmenu_opt_yes      db "JA  "
xios_vmenu_str_console  db " Konsol="
vmenu_buf_con_num       db 00h, " "			; Konsolnummer-buffer: [0]=cifre (ASCII), [1]=mellemrum separator
vmenu_buf_mode_str:
	db 8 dup (00h)
	db " "
vmenu_buf_process_name:
	db 8 dup (00h)
	db " "
vmenu_buf_mode_flag     db 00h				; Procesbeskrivelse type-flag (0=normal process, non-zero=system)
vmenu_buf_drive_map:
	db 16 dup (00h)
	db " "
vmenu_buf_status_flags  db 2 dup (00h)
IF HAS_V31_EXT
	db " ", 0, 0, "=   "
vmenu_buf_prn_status:
xios_vmenu_str_printer  db "Skriver="
ELSE
	db 00h
vmenu_buf_prn_status:
	db 5 dup (00h)
	db " "
xios_vmenu_str_printer  db "Skriver="
ENDIF
vmenu_buf_prn_num       dw 0000h			; Skriver-nummer buffer: 2 ASCII-cifre
	db " "						; Mellemrum separator
vmenu_buf_kbd_lock:
	db 4 dup (00h)
	db " "
xios_vmenu_str_time     db "00:00:00 "
IF HAS_V31_EXT
	dw 0FFFFh
	db 00h
vmenu_statline_col_table:
	dw 0008h, 000Ah, 0013h, 001Ch, 001Dh, 002Eh, 002Eh, 0031h
	dw 0034h, 0037h, 003Fh, 0042h, 0047h, 004Ah, 004Dh, 004Fh
	dw 0050h, 0052h
ENDIF
xios_vmenu_opt_dynamic  db "Dynamisk"
xios_vmenu_opt_buffered db "Bufferet"
xios_vmenu_opt_buffer   db "Buffer  "
xios_vmenu_opt_locked:
	db_dk "Låst    "
xios_vmenu_opt_lock:
	db_dk "LÅS "
vmenu_buf_msg_prompt    db 51 dup (" ")
	db_dk "- Tryk på en tast            "
vmenu_line_buffer       db 80 dup (0)

; =============================================================================
; RC759 Piccoline XIOS Status- og Fejlbeskeder (Pascal-strenge med længdebyte)
; =============================================================================
xios_msg_shared_fdc:
	db_pstr " ** Venter på fælles diskettestation"	; længde 36 / 0x24

xios_msg_shared_prn:
IF HAS_V31_EXT
	db_pstr " ** Venter på fælles skriver. Tryk ESC for at afbryde. "
ELSE
	db_pstr " ** Venter på fælles skriver"		; længde 28 / 0x1C
ENDIF

IF NUM_VIR_CONS EQ 1
boot_msg_single_con_no_wm:
	db_pstr "** Kun 1 konsol - Vinduesstyring ikke installeret"	; CS:499B / 0B53E (længde 49 / 0x31)
ENDIF

boot_msg_printer_not_ready:
	db_pstr " ** Skriver ikke klar"			; længde 21 / 0x15

boot_msg_printer_reserved:
IF HAS_V31_EXT
	db_pstr " ** Skriver reserveret"		; længde 22 / 0x16
ELSE
	db_pstr " ** Skriver Reserveret"		; længde 22 / 0x16
ENDIF

boot_msg_graphics_reserved:
	db_pstr " ** Grafikskærm reserveret"		; længde 26 / 0x1A

boot_msg_printer_retry:
IF HAS_V31_EXT
	db_pstr " ** Skriver ikke klar. 1=gentag,2=ignorer"
boot_msg_printer_not_local:
	db_pstr " ** Skriver er ikke lokal"
boot_msg_illegal_int28:
	db_pstr "Illegal Int-28 funktion = xx  procname segm:offs"
boot_msg_illegal_xios:
	db_pstr "Illegal Xios funktion = xx  procname segm:offs"
ELSE
	db_pstr " ** Skriver ikke klar. 1=gentag,2=afbryd,3=ignorer"	; længde 50 / 0x32
ENDIF

; =============================================================================
; RC759 Piccoline Boot Banner & Hardware Rapport (0x0B5E1 - 0x0B79D)
; =============================================================================
xios_boot_banner:
IF HAS_V31_EXT
	db_dk "PICCOLINE XIOS version 3.1   Januar 1987 "
	db 0Dh, 0Ah, 0Ah
boot_msg_main_memory:
	db_dk "      K bytes hovedlager"
	db 0Dh, 0Ah, 0
boot_msg_mhz_cpu:
	db_dk "      Mhz CPU"
	db 0Dh, 0Ah, 0
boot_msg_user_memory:
	db_dk "      K bytes brugerlager"
	db 0Dh, 0Ah, 0
boot_msg_floppy_drives:
	db_dk "      Diskettestation(er)"
	db 0Dh, 0Ah, 0
boot_msg_winchester_drives:
	db_dk "      Winchesterdisk-station(er)"
	db 0Dh, 0Ah, 0
boot_msg_data_buffers:
	db_dk "      Databuffer(e)"
	db 0Dh, 0Ah, 0
boot_msg_dir_buffers:
	db_dk "      Katalogbuffer(e)"
	db 0Dh, 0Ah, 0
boot_msg_mdisk_kbytes:
	db_dk "      K bytes M-disk"
	db 0Dh, 0Ah, 0
boot_msg_crlf_lan:
	db_dk "Lokalnet-adaptor installeret"
	db 0Dh, 0Ah, 0
boot_msg_crlf_fpu:
	db_dk "Numerisk regneenhed installeret"
	db 0Dh, 0Ah, 0
boot_msg_ldisk_kbytes:
	db "    ", 0
boot_msg_ldisk_mb:
	db " M bytes lagerdisk", 0
boot_msg_mdisk_low_mem:
	db_dk "  *** For lidt lager til M-disk"
	db 0Dh, 0Ah, 0
boot_msg_v31_hardware:
boot_msg_modem_prn:
	db "Modem installeret som skriver "
boot_msg_modem_prn_num  db 0, 0Dh, 0Ah, 0
boot_msg_v24:
	db "Seriel kommunikationsport (V24) installeret", 0Dh, 0Ah, 0
boot_msg_multi_isbx:
	db "Multi iSBX installeret", 0Dh, 0Ah, 0
boot_msg_isbx_chan:
	db "   Kanal "
boot_msg_isbx_chan_num  db "0: ", 0
boot_msg_isbx_table:
	dw 0, boot_msg_isbx351, boot_msg_isbx488, boot_msg_adam, boot_msg_bbc
boot_msg_isbx351:
	db "iSBX351 (seriel kommunikationsport, V24)", 0Dh, 0Ah, 0
boot_msg_isbx488:
	db "iSBX488 (IEEE488 instrumentbus)", 0Dh, 0Ah, 0
boot_msg_adam:
	db "PICCOLINE ADAM-modul", 0Dh, 0Ah, 0
boot_msg_bbc:
	db "PICCOLINE BBC-interface", 0Dh, 0Ah, 0
boot_msg_ldisk_table:
	dw boot_msg_ldisk_cpm, boot_msg_ldisk_ram, boot_msg_ldisk_cpm, boot_msg_ldisk_cpm
boot_msg_ldisk_ram:
	db " (som lager)", 0Dh, 0Ah, 0
boot_msg_ldisk_cpm:
	db " (som CPM-disk)", 0Dh, 0Ah, 0, 0
diag_dummy_isr_chain EQU diag_dummy_isr_timer
IF NUM_VIR_CONS EQ 4
	db 41 dup (0)
xios4_clip_map          db CLIP_MAP_SIZE dup (0)
xios_saved_fkeys_buf    db (3559 - 41 - CLIP_MAP_SIZE) dup (0)
ELSE
	db 34 dup (0)
xios_saved_fkeys_buf    db 465 dup (0)
ENDIF
ELSE
IF XIOS_VER GE 230
	db_dk "PICCOLINE XIOS version 2.3 - Marts 1985 "
ELSE
	db_dk "PICCOLINE XIOS version 2.2 - Januar 1985 "
ENDIF
	db 0Dh, 0Ah, 0Ah				; CR, LF, LF (banner-afslutning med ekstra linjeskift)
boot_msg_main_memory:
	db_dk "      K bytes hoved lager"
	db 0Dh, 0Ah, 0					; CR, LF, NUL
boot_msg_user_memory:
	db_dk "      K bytes bruger lager"
	db 0Dh, 0Ah, 0					; CR, LF, NUL
boot_msg_floppy_drives:
	db_dk "      Diskette station(er)"
	db 0Dh, 0Ah, 0					; CR, LF, NUL
boot_msg_winchester_drives:
	db_dk "      Winchester disk station(er)"
	db 0Dh, 0Ah, 0					; CR, LF, NUL
boot_msg_data_buffers:
	db_dk "      Data buffer(e)"
	db 0Dh, 0Ah, 0					; CR, LF, NUL
boot_msg_dir_buffers:
	db_dk "      Katalog buffer(e)"
	db 0Dh, 0Ah, 0					; CR, LF, NUL
boot_msg_mdisk_kbytes:
	db_dk "      K bytes M-disk"
	db 0Dh, 0Ah, 0					; CR, LF, NUL
IF XIOS_VER GE 230
boot_msg_mdisk_low_mem:
	db_dk "  *** For lidt lager til M-disk"
	db 0Dh, 0Ah, 0					; CR, LF, NUL
ENDIF
boot_msg_crlf_lan       db 0Dh, 0Ah			; CR, LF (foranstillet linjeskift)
	db_dk "Lokalnet adaptor installeret"
	db 0Dh, 0Ah, 0					; CR, LF, NUL
boot_msg_crlf_fpu       db 0Dh, 0Ah			; CR, LF (foranstillet linjeskift)
	db_dk "Numerisk Regneenhed installeret"
	db 0Dh, 0Ah, 0					; CR, LF, NUL
	db_dk "Winchester disk  X er ikke initialiseret"
IF NUM_VIR_CONS EQ 1
xios_saved_fkeys_buf:
ENDIF
xios1_saved_fkeys_buf   db 0Dh, 0Ah, 0			; CR, LF, NUL
	db_dk "Winchester disk  x har dårlig konfigurations sektor"
	db 0Dh, 0Ah, 0					; CR, LF, NUL
xios1_saved_fkeys_buf__screen_state_ret:
IF NUM_VIR_CONS EQ 4
IF XIOS_VER GE 230
	db 71 dup (0)
xios4_clip_map          db CLIP_MAP_SIZE dup (0)
xios_saved_fkeys_buf    db (3300 - 71 - CLIP_MAP_SIZE) dup (0)
ELSE
	db 104 dup (0)
xios4_clip_map          db CLIP_MAP_SIZE dup (0)
xios_saved_fkeys_buf    db (3300 - 104 - CLIP_MAP_SIZE) dup (0)
ENDIF
ELSE
	db 500 dup (0)
ENDIF
ENDIF

; Initialiser Intel 82730 CRTC-hardwareblok, DMA-descriptorer og skærmbuffere ved boot.
crt_init_hardware_display:
IF HAS_V31_EXT
	push cs
	pop ds
	mov word ptr cs:[crt_geom_14line_flag], 0
	mov bx, offset xios_autoconfig_table
	test byte ptr [bx + 12h], 2
	jz crt_v31_check_14line
	mov word ptr cs:[crt_geom_14line_flag], 0FFFFh
crt_v31_check_14line:
	cmp word ptr cs:[crt_geom_14line_flag], -1
	je crt_v31_init_14line
	mov byte ptr cs:[crt_geom_lpr], 0Ah
	mov byte ptr cs:[crt_geom_font_h], 7
	mov word ptr cs:[crt_geom_rows_w], 23h
	mov word ptr cs:[crt_geom_step_w], 10h
	mov word ptr cs:[crt_geom_stride_w], 100h
	mov byte ptr cs:[crt_geom_scroll_step], 6
	mov byte ptr cs:[xios_default_bg_color], 0C0h
	mov byte ptr cs:[vmenu_statline_attr], 8
	mov byte ptr cs:[xios_default_fg_color], 0C0h
	mov byte ptr cs:[xt_ticks_sec], 32h
	mov byte ptr cs:[51h], 32h
	mov byte ptr cs:[fdc_v31_spinup_ticks], 32h
	jmp near ptr crt_v31_finish_geom
crt_v31_init_14line:
	mov byte ptr cs:[crt_geom_lpr], 0Eh
	mov byte ptr cs:[crt_geom_font_h], 9
	mov word ptr cs:[crt_geom_rows_w], 2Dh
	mov word ptr cs:[crt_geom_step_w], 16h
	mov word ptr cs:[crt_geom_stride_w], 160h
	mov byte ptr cs:[crt_geom_scroll_step], 8
	mov byte ptr cs:[xios_default_bg_color], 40h
	mov byte ptr cs:[vmenu_statline_attr], 0
	mov byte ptr cs:[xios_default_fg_color], 48h
	mov byte ptr cs:[xt_ticks_sec], 3Ch
	mov byte ptr cs:[51h], 3Ch
	mov byte ptr cs:[fdc_v31_spinup_ticks], 3Ch
crt_v31_finish_geom:
	mov cl, byte ptr cs:[crt_geom_font_h]
	sub cl, 7
	mov al, 0FFh
	shr al, cl
	mov byte ptr cs:[crt_v31_geom_params + 09h], al
	mov al, byte ptr cs:[crt_geom_lpr]
	dec al
	mov byte ptr cs:[xios_font_height_scanlines], al
	xor ah, ah
	mov word ptr cs:[crt_dma_desc_count], ax
	mov cx, 4
	mov bx, offset xios_ccb_table
	mov al, byte ptr cs:[crt_geom_lpr]
	xor ah, ah
crt_v31_set_ccb_scanlines:
	mov si, [bx]
	mov [si + 72h], ax
	inc bx
	inc bx
	loop crt_v31_set_ccb_scanlines
	cld
	mov bx, offset xios_autoconfig_table
	mov dx, [bx].AUTOCONF.crt_buf_seg
	mov cl, 0Ch
	shl dx, cl
	mov es, dx
	mov di, [bx].AUTOCONF.crt_buf_offset
	mov byte ptr es:[di + 1], 5
	mov dx, cs
	mov ax, offset crt_82730_cb_status
	call crt_calc_20bit_phys_addr
	add di, 0Eh
	stosw
	mov ax, cx
	stosw
crt_mode_switch:
	mov dx, PORT_CRT_CA
	out dx, al
	push cs
	pop es
	mov di, offset crt_82730_line_desc_table
	mov ax, offset crt_82730_buf1_hdr
	call crt_dma_make_phys_desc
	mov ax, offset crt_82730_buf2_hdr
	call crt_dma_make_phys_desc
	mov di, offset crt_82730_dpb_desc_table
	cmp word ptr cs:[crt_geom_14line_flag], -1
	jne crt_v31_dpb_10line
	mov ax, offset crt_82730_text_timing_block
	jmp near ptr crt_v31_dpb_set
crt_v31_dpb_10line:
	mov ax, offset crt_82730_10line_text_timing
crt_v31_dpb_set:
	call crt_dma_make_phys_desc
	mov ax, offset crt_dma_desc_block
	call crt_dma_make_phys_desc
	mov ax, offset crt_82730_buf_tail_desc
	push ax
	mov di, offset crt_82730_buf1_hdr
	call crt_dma_make_phys_desc
	pop ax
	mov di, offset crt_82730_buf2_hdr
	call crt_dma_make_phys_desc
	mov ax, cs:[xios_vram_base_seg]
	mov es, ax
	xor di, di
	mov cx, 4000h
	xor ah, ah
	mov al, byte ptr cs:[crt_v31_geom_params + 09h]
	rep stosw
	push ds
	mov ax, cs:[xios_vram_base_seg]
	mov es, ax
	cmp word ptr cs:[crt_geom_14line_flag], -1
	jne crt_v31_font_10line
	lds bx, dword ptr cs:[xios_crt_font_ptr_14line]
	jmp near ptr crt_v31_font_load
crt_v31_font_10line:
	lds bx, dword ptr cs:[xios_crt_font_ptr_10line]
crt_v31_font_load:
	lds si, dword ptr [bx]
	lodsb
crt_v31_font_char:
	mov cl, 5
	xor ah, ah
	shl ax, cl
	mov di, ax
	mov cl, byte ptr cs:[crt_geom_lpr]
	xor ch, ch
	mov al, byte ptr cs:[crt_v31_geom_params + 09h]
crt_v31_font_row:
	mov ah, [si]
	stosw
	inc si
	loop crt_v31_font_row
	lodsb
	or al, al
	jne crt_v31_font_char
	cmp word ptr cs:[crt_geom_14line_flag], -1
	jne crt_v31_altfont_done
crt_v31_altfont_char:
	lodsb
	mov cl, 5
	xor ah, ah
	shl ax, cl
	mov di, ax
	xor ch, ch
	mov cl, byte ptr cs:[crt_geom_lpr]
	rep movsw
	lodsb
	or al, al
	jne crt_v31_altfont_char + 1
crt_v31_altfont_done:
	cmp word ptr cs:[crt_geom_14line_flag], -1
	je crt_v31_skip_97_98
	push es
	push ds
	push cs
	pop ds
	mov al, 33h
	mov cx, 97h
	mov dx, offset int_vec_backup_97
	int 28h
	mov cx, 98h
	mov al, 33h
	mov dx, offset int_vec_backup_98
	int 28h
	mov al, 34h
	mov cx, 97h
	mov dx, offset int_vec_backup_98
	int 28h
	mov al, 34h
	mov cx, 98h
	mov dx, offset int_vec_backup_97
	int 28h
	pop ds
	pop es
crt_v31_skip_97_98:
	mov ax, es
	mov ds, ax
	xor si, si
	mov di, 2000h
	mov cx, 3000h
	rep movsw
	pop ds
	mov bx, offset xios_autoconfig_table
	test [bx].AUTOCONF.monitor_type, 1
	jne crt_v31_mono_setup
	mov cs:[xios_is_color_display], 0FFh
	mov cs:[xios_default_fg_color], 38h
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.default_fg_color
	mov cl, 4
	rol al, cl
	and al, 0F0h
	jne crt_v31_set_bg
	mov al, 60h
crt_v31_set_bg:
	mov cs:[xios_default_bg_color], al
	jmp short crt_v31_scanlines
crt_v31_mono_setup:
	mov word ptr cs:[vmenu_item_table_alt + 08h], 0
	mov word ptr cs:[vmenu_item_table + 08h], 0
crt_v31_scanlines:
	mov bx, offset xios_nvram_table
	mov al, [bx].AUTOCONF.num_floppies
	mov dl, al
	and al, 1
	mov cs:[xios_crt_50hz_60hz_flag], al
	mov cl, 4
	shr dl, cl
	dec dl
	cmp dl, byte ptr cs:[crt_geom_lpr]
	jb crt_v31_store_h
	mov dl, byte ptr cs:[crt_geom_lpr]
	dec dl
crt_v31_store_h:
	mov cs:[xios_font_height_scanlines], dl
	mov al, byte ptr cs:[crt_geom_lpr]
	mov ah, al
	dec ah
	sub ah, dl
	cmp word ptr cs:[crt_geom_14line_flag], -1
	jne crt_v31_store_10line_cur
	mov word ptr cs:[crt_82730_text_mode_params], ax
	jmp near ptr crt_v31_check_blink
crt_v31_store_10line_cur:
	mov word ptr cs:[crt_82730_10line_text_timing + 012h], ax
crt_v31_check_blink:
	mov al, 0
	test [bx].NVRAM.scroll_mode, 0F0h
	je crt_v31_store_scroll
	mov al, 1
crt_v31_store_scroll:
	mov cs:[xios_crt_font_alt_flag], al
	mov dx, word ptr cs:[xt_alloc]
	mov cs:[xios_sysdat_segment_ptr], dx
	mov es, dx
	mov cx, NUM_VIR_CONS
	mov bx, offset ccb_console_0
	mov di, 0F00h
crt_v31_setup_con_loop:
	xor si, si
	push cx
	mov cx, 1Ah
	mov [bx].XIOS_CCB.line_table, di
crt_v31_setup_row_loop:
	mov [bx + si], di
	push cx
	mov cx, 50h
	mov ax, 820h
	cld
	rep stosw
	inc si
	inc si
	pop cx
	loop crt_v31_setup_row_loop
	push di
	call palette_init_default_colors
	mov al, cs:[xios_default_bg_color]
	mov [bx].XIOS_CCB.char_attr, al
	or byte ptr [bx].XIOS_CCB.flags, CCB_FLG_ATTR_DIRTY
	shr al, 4
	mov [bx].XIOS_CCB.video_mode, al
	mov al, cs:[xios_crt_font_alt_flag]
	mov [bx].XIOS_CCB.scroll_mode, al
	mov al, cs:[xios_crt_50hz_60hz_flag]
	mov [bx].XIOS_CCB.blink_flag, al
	cmp word ptr cs:[crt_geom_14line_flag], -1
	jne crt_v31_load_10cur
	mov ax, word ptr cs:[crt_82730_text_mode_params]
	jmp near ptr crt_v31_set_cur
crt_v31_load_10cur:
	mov ax, word ptr cs:[crt_82730_10line_text_timing + 012h]
crt_v31_set_cur:
	mov word ptr [bx].XIOS_CCB.cursor_lines, ax
	pop di
	add bx, CCB_SIZEOF
	pop cx
	loop crt_v31_setup_con_loop
	push ds
	pop es
IF NUM_VIR_CONS EQ 4
	mov di, offset xios4_clip_map
	mov cx, CLIP_MAP_SIZE
	mov al, 0Fh
	rep stosb
ENDIF
	mov di, offset window_zorder_list
	mov cx, ZORDER_LIST_SIZE
	xor al, al
	rep stosb
	mov di, offset window_zorder_list
	mov dx, NUM_VIR_CONS - 1
crt_v31_palette_loop:
	mov bx, dx
	shl bx, 1
	mov bx, word ptr cs:[bx + xios_ccb_table]
	call window_zorder_update_table
	dec dl
	jns crt_v31_palette_loop
	mov di, offset xios_saved_fkeys_buf
	push di
	xor ax, ax
	mov cx, 294h
	rep stosb
	pop di
	push di
	add di, 0F0h
	mov si, offset kbd_init_seq
	mov cx, 34h
	rep movsb
	pop di
	add di, 1C8h
	mov si, offset kbd_numpad_init_seq
	mov cx, 38h
	rep movsb
crt_mode_switch__init_done:
	cmp byte ptr cs:[crt_82730_cb_status], 1
	je crt_mode_switch__init_done
	mov ah, 4
	call xios_crt_trigger_ca
	mov ah, 6
	call xios_crt_trigger_ca
	mov bx, offset ccb_console_0
	call crt_switch_active_window
	call io_statline_clear
	mov dx, PORT_PCB_T1_CON
	mov ax, 200h
	sub dx, 2
	out dx, ax
	sub dx, 2
	out dx, ax
	ret
ELSE
	push cs
	pop ds						; DS = CS;
	cld
	mov bx, offset xios_autoconfig_table
	mov dx, [bx].AUTOCONF.crt_buf_seg
	mov cl, 0Ch
	shl dx, cl					; ES = autoconf.crt_buf_seg << 12;
	mov es, dx
	mov di, [bx].AUTOCONF.crt_buf_offset		; DI = autoconf.crt_buf_offset; /* 82730 SCP */
	mov byte ptr es:[di + 1], 5			; scp->sysbus = 5;
	mov dx, cs
	mov ax, offset crt_82730_cb_status
	call crt_calc_20bit_phys_addr			; cx:ax = phys_addr(CS:crt_82730_cb_status);
	add di, 0Eh
	stosw						; scp->cbp_low = ax;
	mov ax, cx
	stosw						; scp->cbp_high = cx; /* fald ind i crt_mode_switch */

; Trigger 82730 Channel Attention og genopbyg linje-/timing-DMA-descriptorer.
crt_mode_switch:
	mov dx, PORT_CRT_CA
	out dx, al					; out(PORT_CRT_CA, al); /* Channel Attention */
	push cs
	pop es
	mov di, offset crt_82730_line_desc_table
	mov ax, offset crt_82730_buf1_hdr
	call crt_dma_make_phys_desc			; line_desc[0] -> buf1_hdr
	mov ax, offset crt_82730_buf2_hdr
	call crt_dma_make_phys_desc			; line_desc[1] -> buf2_hdr
	mov di, offset crt_82730_dpb_desc_table
	mov ax, offset crt_82730_text_timing_block
	call crt_dma_make_phys_desc			; dpb_desc[0] -> text_timing_block
	mov ax, offset crt_dma_desc_block
	call crt_dma_make_phys_desc			; dpb_desc[1] -> crt_dma_desc_block
	mov ax, offset crt_82730_buf_tail_desc
	push ax
	mov di, offset crt_82730_buf1_hdr
	call crt_dma_make_phys_desc			; buf1_hdr -> buf_tail_desc
	pop ax
	mov di, offset crt_82730_buf2_hdr
	call crt_dma_make_phys_desc			; buf2_hdr -> buf_tail_desc
	mov ax, cs:[xios_vram_base_seg]
	mov es, ax
	xor di, di
	mov cx, 4000h
	mov ax, 0FFh
	rep stosw					; clear_vram(0x00FF, 16K words)
	push ds
	mov ax, cs:[xios_vram_base_seg]
	mov es, ax					; ES = xios_vram_base_seg;
	lds bx, dword ptr cs:[xios_crt_font_ptr]
	lds si, dword ptr [bx]				; DS:SI = *(*xios_crt_font_ptr);
	lodsb						; ch = *si++;

crt_mode_switch__upload_font_loop:			; while (ch != 0) {
	mov cl, 5
	xor ah, ah
	shl ax, cl
	mov di, ax					;   di = ch << 5; /* 32 bytes/tegn i font-RAM */
	mov cx, 0Ah
	mov al, 0FFh					;   /* attribut/maske = 0xFF */

crt_mode_switch__upload_font_scanlines:			;   for (row = 10; row > 0; row--)
	mov ah, [si]
	stosw						;     *es:di++ = (*si++ << 8) | 0xFF;
	inc si
	loop crt_mode_switch__upload_font_scanlines
	lodsb						;   ch = *si++;
	or al, al
	jne crt_mode_switch__upload_font_loop		; }
IF XIOS_VER GE 230
	push es
	push ds
	push cs
	pop ds
	mov al, 33h
	mov cx, 97h
	mov dx, offset int_vec_backup_97
	int 28h						; int28_get_font(0x97, &int_vec_backup_97);
	mov cx, 98h
	mov al, 33h
	mov dx, offset int_vec_backup_98
	int 28h						; int28_get_font(0x98, &int_vec_backup_98);
	mov al, 34h
	mov cx, 97h
	mov dx, offset int_vec_backup_98
	int 28h						; int28_def_font(0x97, &int_vec_backup_98); /* byt 97h/98h */
	mov al, 34h
	mov cx, 98h
	mov dx, offset int_vec_backup_97
	int 28h						; int28_def_font(0x98, &int_vec_backup_97);
	pop ds
	pop es
ENDIF
	mov ax, es
	mov ds, ax
	xor si, si
	mov di, 2000h
	mov cx, 3000h
	rep movsw					; memcpy_words(VRAM:0x2000, VRAM:0x0000, 0x3000);
	pop ds
	mov bx, offset xios_autoconfig_table
	test [bx].AUTOCONF.monitor_type, 1		; if (!(autoconf.monitor_type & 1)) { /* farveskærm */
	jne crt_mode_switch__clear_vmenu_item
	mov cs:[xios_is_color_display], 0FFh		;   xios_is_color_display = 0xFF;
	mov cs:[xios_default_fg_color], 38h		;   xios_default_fg_color = 0x38;
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.default_fg_color
	mov cl, 4
	rol al, cl
	and al, 0F0h					;   bg = (nvram.default_fg_color << 4) & 0xF0;
	jne crt_mode_switch__set_default_bg_color
	mov al, 60h					;   if (bg == 0) bg = 0x60;

crt_mode_switch__set_default_bg_color:
	mov cs:[xios_default_bg_color], al		;   xios_default_bg_color = bg;
	jmp short crt_mode_switch__setup_crt_scanlines

crt_mode_switch__clear_vmenu_item:			; } else { /* monokrom skærm: skjul farvepunkt i menu */
	mov cs:[vmenu_item_table + 8], 0		;   vmenu_item_table[8] = 0;

crt_mode_switch__setup_crt_scanlines:			; }
	mov bx, offset xios_nvram_table
	mov al, [bx].AUTOCONF.num_floppies		; /* NVRAM-byte på offset AUTOCONF.num_floppies */
	mov dl, al
	and al, 1
	mov cs:[xios_crt_50hz_60hz_flag], al		; xios_crt_50hz_60hz_flag = val & 1;
	mov cl, 4
	shr dl, cl
	dec dl						; dl = (val >> 4) - 1;
	cmp dl, 9
	jbe crt_mode_switch__store_font_height		; if (dl > 9)
	mov dl, 9					;   dl = 9;

crt_mode_switch__store_font_height:
	mov cs:[xios_font_height_scanlines], dl		; xios_font_height_scanlines = dl;
	mov al, 0Ah
	mov ah, 9
	sub ah, dl
	mov cs:[crt_82730_text_mode_params], ax		; crt_82730_text_mode_params = { 10, 9 - dl };
	mov al, 0
	test [bx].NVRAM.scroll_mode, 0F0h
	je crt_mode_switch__setup_screen_width
	mov al, 1

crt_mode_switch__setup_screen_width:
	mov cs:[xios_crt_font_alt_flag], al		; xios_crt_font_alt_flag = (nvram.scroll_mode & 0xF0) ? 1 : 0;
	mov dx, word ptr cs:[xt_alloc]
	mov cs:[xios_sysdat_segment_ptr], dx		; xios_sysdat_segment_ptr = xt_alloc;
	mov es, dx
	mov cx, NUM_VIR_CONS
	mov bx, offset ccb_console_0			; Konsol 0 CCB
	mov di, 0F00h					; /* skærmbuffer-offset i SYSDAT */

crt_mode_switch__setup_screen_done:			; for (con = 0; con < NUM_VIR_CONS; con++) {
	xor si, si
	push cx
	mov cx, 1Ah
	mov [bx].XIOS_CCB.line_table, di		;   ccb->line_table = di;

crt_mode_switch__init_crt_controller:			;   for (row = 0; row < 26; row++) {
	mov [bx + si], di				;     ccb->line_ptrs[row] = di;
	push cx
	mov cx, 50h
	mov ax, 820h
	cld
	rep stosw					;     memset_words(es:di, 0x0820, 80); di += 160;
	inc si
	inc si
	pop cx
	loop crt_mode_switch__init_crt_controller	;   }
	push di
	call palette_init_default_colors		;   palette_init_default_colors(ccb);
	mov al, cs:[xios_default_bg_color]
	mov [bx].XIOS_CCB.char_attr, al			;   ccb->char_attr = xios_default_bg_color;
	or byte ptr [bx].XIOS_CCB.flags, CCB_FLG_ATTR_DIRTY	; ccb->flags |= CCB_FLG_ATTR_DIRTY;
	shr al, 4
	mov [bx].XIOS_CCB.video_mode, al		;   ccb->video_mode = ccb->char_attr >> 4;
	mov al, cs:[xios_crt_font_alt_flag]
	mov [bx].XIOS_CCB.scroll_mode, al		;   ccb->scroll_mode = xios_crt_font_alt_flag;
	mov al, cs:[xios_crt_50hz_60hz_flag]
	mov [bx].XIOS_CCB.blink_flag, al		;   ccb->blink_flag = xios_crt_50hz_60hz_flag;
	mov ax, cs:[crt_82730_text_mode_params]
	mov word ptr [bx].XIOS_CCB.cursor_lines, ax	;   ccb->cursor_lines = crt_82730_text_mode_params;
	pop di
	add bx, CCB_SIZEOF				;   ccb++;
	pop cx
	loop crt_mode_switch__setup_screen_done		; }
	push ds
	pop es
IF NUM_VIR_CONS EQ 4
	mov di, offset xios4_clip_map
	mov cx, CLIP_MAP_SIZE
	mov al, 0Fh
	rep stosb					; memset(xios4_clip_map, 0x0F, CLIP_MAP_SIZE);
ENDIF
	mov di, offset window_zorder_list
	mov cx, ZORDER_LIST_SIZE
	xor al, al
	rep stosb					; memset(window_zorder_list, 0, ZORDER_LIST_SIZE);
	mov di, offset window_zorder_list
	mov dx, NUM_VIR_CONS - 1

crt_mode_switch__init_palette_loop:			; for (dx = NUM_VIR_CONS - 1; dx >= 0; dx--)
	mov bx, dx
	shl bx, 1
	mov bx, word ptr cs:[bx + xios_ccb_table]
	call window_zorder_update_table			;   window_zorder_update_table(xios_ccb_table[dx]);
	dec dl
	jns crt_mode_switch__init_palette_loop
	mov di, offset xios_saved_fkeys_buf
	push di
	xor ax, ax
	mov cx, 1C8h
	rep stosw					; memset_words(xios_saved_fkeys_buf, 0, 0x1C8);
	pop di
	add di, 0F0h
	mov si, offset kbd_init_seq
IF XIOS_VER GE 230
	mov cx, 34h
ELSE
	mov cx, 24h
ENDIF
	rep movsb					; memcpy(xios_saved_fkeys_buf + 0xF0, kbd_init_seq, cx);

crt_mode_switch__init_done:
	cmp cs:[crt_82730_cb_status], 1			; while (crt_82730_cb_status == 1) ;
	je crt_mode_switch__init_done
	mov ah, 4
	call xios_crt_trigger_ca			; xios_crt_trigger_ca(4);
	mov ah, 6
	call xios_crt_trigger_ca			; xios_crt_trigger_ca(6);
	mov bx, offset ccb_console_0			; Konsol 0 CCB
	call crt_switch_active_window			; crt_switch_active_window(&ccb_console_0);
	call io_statline_clear				; io_statline_clear();
	mov dx, PORT_PCB_T1_CON
	mov ax, 200h
	sub dx, 2
	out dx, ax					; outw(PORT_PCB_T1_MAXB, 0x0200);
	sub dx, 2
	out dx, ax					; outw(PORT_PCB_T1_MAXA, 0x0200);
	ret						; return;
ENDIF

kbd_init_seq:
	db 1Bh, 'H', 00h, 00h				; — 3 × 16-byte rækker af 4-byte tastaturkoder ; ESC H (cursor home)
	db 1Bh, 'A', 00h, 00h				; ESC A (cursor op)
	db 8 dup (0)
	db 1Bh, 'D', 00h, 00h				; ESC D (cursor venstre)
	db 13, 00h, 00h, 00h				; CR (0x0D = Carriage Return)
	db 1Bh, 'C', 00h, 00h				; ESC C (cursor højre)
	db 4 dup (0)
	db 4 dup (0)
	db 1Bh, 'B', 00h, 00h				; ESC B (cursor ned)
	db 9, 00h, 00h, 00h				; TAB (0x09 = Horizontal Tab)
	db 7Fh, 'L', 00h, 00h				; DEL + 'L'
kbd_init_seq_end        db 7Fh, 00h, 00h, 00h		; terminator
IF HAS_V31_EXT
kbd_numpad_init_seq:
	db '7', 0, 0, 0,  '8', 0, 0, 0,  '9', 0, 0, 0,  '-', 0, 0, 0
	db '+', 0, 0, 0,  '4', 0, 0, 0,  '5', 0, 0, 0,  '6', 0, 0, 0
	db ',', 0, 0, 0,  '1', 0, 0, 0,  '2', 0, 0, 0,  '3', 0, 0, 0
	db '0', 0, 0, 0,  '.', 0, 0, 0
ENDIF
IF XIOS_VER GE 230
int_vec_backup_97       db 32 dup (0)			; 0BBC4..0BBE2 (32 bytes padding)
int_vec_backup_98       db 32 dup (0)			; 0BBE4..0BC02 (32 bytes padding)
ENDIF
rtc_time_buf_seg        dw 0000h
rtc_time_buf_val        db 00h
rtc_day_of_year         dw 0000h
rtc_is_leap_year        db 00h
rtc_cur_day             db 01h
rtc_cur_month           db 01h
rtc_cur_year            db 00h
rtc_days_in_month_norm  db 0, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31
rtc_days_in_month_leap  db 0, 31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31
rtc_saved_timer_params  db 12 dup (00h)
rtc_timer_params        db 04h, 00h, 0Ch, 00h, 84h, 03h

