; =============================================================================
; RC759 Piccoline XIOS — Modul RTC: AutoConfig/NVRAM, Timer-hooks, Tick/RTC, iSBX351 & Tekster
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

PUBLIC boot_msg_crlf_fpu
PUBLIC boot_msg_crlf_lan
PUBLIC boot_msg_data_buffers
PUBLIC boot_msg_dir_buffers
PUBLIC boot_msg_floppy_drives
PUBLIC boot_msg_graphics_reserved
PUBLIC boot_msg_main_memory
PUBLIC boot_msg_mdisk_kbytes
PUBLIC boot_msg_mdisk_low_mem
PUBLIC boot_msg_printer_not_ready
PUBLIC boot_msg_printer_reserved
PUBLIC boot_msg_printer_retry
PUBLIC boot_msg_user_memory
PUBLIC boot_msg_winchester_drives
PUBLIC crt_init_hardware_display
PUBLIC diag_dummy_isr_chain
PUBLIC diag_dummy_isr_timer
PUBLIC diag_err_intercept_entry
PUBLIC diag_fast_movsb_iret
PUBLIC diag_fast_movsw_iret
PUBLIC diag_timer_isr_ptr
PUBLIC eoi_helper
PUBLIC int28_fn_03_get_nvram
PUBLIC int28_fn_04_get_autoconfig
PUBLIC int28_fn_12_sound
PUBLIC int28_fn_19_timer
PUBLIC int28_fn_23_isbx_status
PUBLIC int28_fn_24_isbx_init
PUBLIC int28_fn_32_reserved
PUBLIC int28_fn_33_reserved
PUBLIC int28_fn_34_reserved
PUBLIC int28_fn_50_isbx_reset
PUBLIC rtc_cur_day
PUBLIC rtc_cur_month
PUBLIC rtc_cur_year
PUBLIC rtc_day_of_year
PUBLIC rtc_days_in_month_leap
PUBLIC rtc_days_in_month_norm
PUBLIC rtc_is_leap_year
PUBLIC rtc_read_reg
PUBLIC rtc_saved_timer_params
PUBLIC rtc_time_buf_seg
PUBLIC rtc_time_buf_val
PUBLIC rtc_timer_params
PUBLIC rtc_write_reg
PUBLIC vmenu_buf_con_num
PUBLIC vmenu_buf_drive_map
PUBLIC vmenu_buf_kbd_lock
PUBLIC vmenu_buf_mode_flag
PUBLIC vmenu_buf_mode_str
PUBLIC vmenu_buf_msg_prompt
PUBLIC vmenu_buf_prn_num
PUBLIC vmenu_buf_prn_status
PUBLIC vmenu_buf_process_name
PUBLIC vmenu_buf_status_flags
PUBLIC vmenu_line_buffer
PUBLIC xios_autoconfig_table
PUBLIC xios_boot_banner
PUBLIC xios_diag_enter_menu
PUBLIC xios_hook_sec_seg
PUBLIC xios_hook_timer_off
PUBLIC xios_hook_timer_seg
PUBLIC xios_int3_handler
PUBLIC xios_isr_exit_dispatch
PUBLIC xios_isr_exit_iret
PUBLIC xios_msg_shared_fdc
PUBLIC xios_msg_shared_prn
PUBLIC xios_nvram_table
PUBLIC xios_saved_fkeys_buf
PUBLIC xios_switch_to_priv_stack
PUBLIC xios_tick_isr
PUBLIC xios_vmenu_opt_blue
PUBLIC xios_vmenu_opt_buffer
PUBLIC xios_vmenu_opt_buffered
PUBLIC xios_vmenu_opt_cyan
PUBLIC xios_vmenu_opt_dynamic
PUBLIC xios_vmenu_opt_green
PUBLIC xios_vmenu_opt_lock
PUBLIC xios_vmenu_opt_locked
PUBLIC xios_vmenu_opt_magenta
PUBLIC xios_vmenu_opt_no
PUBLIC xios_vmenu_opt_red
PUBLIC xios_vmenu_opt_sort
PUBLIC xios_vmenu_opt_white
PUBLIC xios_vmenu_opt_yellow
PUBLIC xios_vmenu_opt_yes
PUBLIC xios_vmenu_str_blank
PUBLIC xios_vmenu_str_blink
PUBLIC xios_vmenu_str_color
PUBLIC xios_vmenu_str_console
PUBLIC xios_vmenu_str_height
PUBLIC xios_vmenu_str_printer
PUBLIC xios_vmenu_str_scroll
PUBLIC xios_vmenu_str_time
PUBLIC xios_vmenu_title
IF NUM_VIR_CONS EQ 1
    PUBLIC boot_msg_single_con_no_wm
ENDIF
IF NUM_VIR_CONS EQ 4
    PUBLIC xios4_clip_map
ENDIF

XIOS SEGMENT BYTE PUBLIC 'CODE'
    ASSUME CS:XIOS_GRP, DS:XIOS_GRP
    EXTRN ccb_console_0:NEAR
    EXTRN con_puts:NEAR
    EXTRN crt_82730_buf1_hdr:BYTE
    EXTRN crt_82730_buf2_hdr:BYTE
    EXTRN crt_82730_buf_tail_desc:WORD
    EXTRN crt_82730_cb_status:BYTE
    EXTRN crt_82730_dpb_desc_table:BYTE
    EXTRN crt_82730_line_desc_table:BYTE
    EXTRN crt_82730_text_mode_params:WORD
    EXTRN crt_82730_text_timing_block:WORD
    EXTRN crt_calc_20bit_phys_addr:NEAR
    EXTRN crt_check_screen_blank_tick:NEAR
    EXTRN crt_dma_desc_block:WORD
    EXTRN crt_dma_make_phys_desc:NEAR
    EXTRN crt_switch_active_window:NEAR
    EXTRN crt_vsync_counter:BYTE
    EXTRN dpc_release_shared_devices:NEAR
    EXTRN fdc_motor_timeout_tick:NEAR
    EXTRN fdc_recalibrate_all_drives:NEAR
    EXTRN int28_fn_18_reserved:NEAR
    EXTRN io_statline_clear:NEAR
    EXTRN palette_init_default_colors:NEAR
    EXTRN rtm_process_svc_call:NEAR
    EXTRN rtm_set_flag:NEAR
    EXTRN sysdat_dispatcher:WORD
    EXTRN sysdat_openvec:WORD
    EXTRN sysdat_rlr:WORD
    EXTRN vmenu_item_table:WORD
    EXTRN window_zorder_list:BYTE
    EXTRN window_zorder_update_table:NEAR
    EXTRN xios_ccb_table:NEAR
    EXTRN xios_crt_50hz_60hz_flag:BYTE
    EXTRN xios_crt_font_alt_flag:BYTE
    EXTRN xios_crt_font_ptr:WORD
    EXTRN xios_crt_trigger_ca:NEAR
    EXTRN xios_default_bg_color:BYTE
    EXTRN xios_default_fg_color:BYTE
    EXTRN xios_font_height_scanlines:BYTE
    EXTRN xios_is_color_display:BYTE
    EXTRN xios_sysdat_segment_ptr:WORD
    EXTRN xios_sysdat_segment_val:NEAR
    EXTRN xios_vram_base_seg:WORD
    EXTRN xt_alloc:NEAR

xios_autoconfig_table   dd 256*1024	; AUTOCONF_MAIN_MEM_SIZE:  256 KB primær RAM
	dd 256*1024 + 32*1024		; AUTOCONF_TOTAL_MEM_SIZE: 288 KB (256 KB + 32 KB CRT)
	db 10 dup (0)			; AUTOCONF_CRT_BUF (0x08), RTC/LAN/iSBX/DPA (0x0C-0x0F), reserveret
	db 00h, 01h, 01h, 00h		; autoconfig bytes 0x12-0x15
	db 27 dup (0)
xios_nvram_table        db 7 dup (0)
	db 66h, 00h, 47h, 0AAh		; 0ADFD: NVRAM bytes 0x07-0x0A
	db 17h, 61h, 60h, 47h		; 0AE01: NVRAM bytes 0x0B-0x0E (0x60=9600 baud)
	db 0AAh, 17h, 61h		; 0AE05: NVRAM bytes 0x0F-0x11
	db 10h, 0A1h, 3Ch, 00h		; 0AE08: NVRAM bytes 0x12-0x15 (NVM_SCROLL_MODE=0x10)
	db 4 dup (0)			; 0AE0C: NVRAM bytes 0x16-0x19
	db 02h, 00h			; 0AE10: NVRAM bytes 0x1A-0x1B (NVM_MDISK_SIZE=0x02)
	db 0FFh, 00h			; 0AE12: NVRAM bytes 0x1C-0x1D
	db 98 dup (0)			; 0AE14..0AE74 (98 bytes padding)
int28_fn_03_get_nvram:			; 0AE76
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov si, offset xios_nvram_table
	ret

int28_fn_04_get_autoconfig:		; 0AE7F
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov si, offset xios_autoconfig_table
	ret

int28_fn_32_reserved:			; 0AE88
	pushf
	cli
	mov word ptr cs:[xios_hook_timer_off], dx
	mov word ptr cs:[xios_hook_timer_seg], cx
	popf
	ret

int28_fn_33_reserved:			; 0AE96
	pushf
	cli
	mov ax, offset xios_hook_far_ret
	mov word ptr cs:[xios_hook_timer_off], ax
	mov word ptr cs:[xios_hook_timer_seg], cs
	popf
	ret

int28_fn_34_reserved:			; 0AEA6
	pushf
	cli
	mov word ptr cs:[xios_hook_sec_off], dx
	mov word ptr cs:[xios_hook_sec_seg], cx
	popf
	ret
	pushf
	cli
	mov ax, offset xios_hook_far_ret
	mov word ptr cs:[xios_hook_sec_off], ax
	mov word ptr cs:[xios_hook_sec_seg], cs
	popf
	ret

xios_hook_far_ret:
	retf

xios_hook_timer_off     dw xios_hook_far_ret
; xios_fixup_target_1 = xios_hook_timer_seg: FIXUP_CODE-makroen (xios.asm) patcher dette segment-ord
xios_fixup_target_1:
xios_hook_timer_seg:
	dw seg xios_hook_far_ret	; 0AEC7  Segment (fixed up at load time)
xios_hook_sec_off       dw xios_hook_far_ret
; xios_fixup_target_2 = xios_hook_sec_seg: FIXUP_CODE-makroen (xios.asm) patcher dette segment-ord
xios_fixup_target_2:
xios_hook_sec_seg:
	dw seg xios_hook_far_ret	; 0AECB  Segment (fixed up at load time)
xios_tick_isr:
	call xios_switch_to_priv_stack
	inc word ptr cs:[xios_tick_low]
	jne rtc_1sec_isr
	inc word ptr cs:[xios_tick_high]

; -----------------------------------------------------------------------------
; Realtidsur (RTC) 1-Sekunds Afbrydelsesrutine (IR3 / Vektor 0x8C)
; MM58167A: http://www.bitsavers.org/components/national/_dataBooks/1989_National_Real_Time_Clock_Handbook.pdf
; Drevet af MM58167A:
; - Tæller floppy-motor timer ned (fdc_motor_timeout_tick / fdc_motor_timeout_tick).
; - Sender EOI via eoi_helper.
; - Signalerer CCP/M-86 Flag 2 ("Second"), som opdaterer systemtid og tidsstyring.
; -----------------------------------------------------------------------------
rtc_1sec_isr:
	mov byte ptr cs:[crt_vsync_counter], 0
	call crt_check_screen_blank_tick
	call fdc_motor_timeout_tick
	call fdc_recalibrate_all_drives
	call dpc_release_shared_devices
	mov bx, offset xios_autoconfig_table
	cmp byte ptr [bx + AUTOCONF_RTC_PRESENT], 0FFh
	je rtc_1sec_isr__rtc_1sec_notify
	mov al, RTC_REG_STATUS
	call rtc_read_reg
	jmp short rtc_1sec_isr__rtc_1sec_done

rtc_1sec_isr__rtc_1sec_notify:		; 0AEFE
	; Skriver 0xC4 til RTC_REG_MONTH (0x07, måned-tæller) på hvert 1-sek. interrupt.
	; Ref.: RC759 CPU Reference Manual RCSL-99-0-00825 s.33:
	;   Bit 7 af måned-tæller = SKUDÅRS-FLAG: "set to '1' when the year is a loop year".
	;   0xC4 = 0x80 (skudårs-flag, bit 7) | 0x44 (nedre nibble: ukendt, ugyldigt BCD).
	;   Hvorfor 0x44 genskrives på hvert sek. ukendt — original kildekode er tabt.
	mov al, RTC_REG_MONTH
	mov ah, 0C4h			; bit 7 = skudårs-flag; 0x44-del RC759-specifik, orig. kilde tabt
	call rtc_write_reg

rtc_1sec_isr__rtc_1sec_done:		; 0AF05
	call eoi_helper
	mov dx, 2
	call rtm_set_flag
	jmp near ptr xios_isr_exit_iret

; -----------------------------------------------------------------------------
; Fælles End-Of-Interrupt (EOI) Hjælperutine
; Sender non-specific EOI (0x20) til ekstern Intel 8259A PIC (PORT_PIC_CMD 0x0000)
; og non-specific EOI (0x8000) til 80186 intern ICU (PORT_PCB_EOI 0xFF22).
; Intel 8259A: https://pdos.csail.mit.edu/6.828/2017/readings/hardware/8259A.pdf
; Intel 80186 ICU: http://www.bitsavers.org/components/intel/80186/270788-001_80186_80188_80C186_80C188_Hardware_Reference_Manual_1990.pdf
; -----------------------------------------------------------------------------
eoi_helper:				; 0AF11
	mov al, PIC_EOI_NONSPEC
	out PORT_PIC_CMD, al
	mov dx, PORT_PCB_EOI
	mov ax, PCB_EOI_NONSPEC
	out dx, ax
	ret

xios_switch_to_priv_stack:		; 0AF1D
	pop word ptr cs:[xios_tick_subcount]
	mov word ptr cs:[xios_saved_ss], ss
	mov word ptr cs:[xios_saved_sp], sp
	push cs
	pop ss
	mov sp, offset xios_saved_stack_guard
	push ds
	push es
	pusha				; 0AF33  60
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	jmp word ptr cs:[xios_tick_subcount]

xios_isr_exit_dispatch:			; 0AF3E
	popa				; 0AF3E  61
	pop es
	pop ds
	mov ss, word ptr cs:[xios_saved_ss]
	mov sp, word ptr cs:[xios_saved_sp]
	jmp dword ptr cs:[sysdat_dispatcher]

xios_isr_exit_iret:			; 0AF50
	popa				; 0AF50  61
	pop es
	pop ds
	mov ss, word ptr cs:[xios_saved_ss]
	mov sp, word ptr cs:[xios_saved_sp]
	iret
	db 96 dup (0)			; 0AF5E..0AFBD ISR-stakskift guard-område
xios_saved_stack_guard  dw 0000h	; ISR stakskift-markør (overskrevet ved stak-swap, kontrolleret ved retur)
xios_saved_ss           dw 0000h	; Gemt SS-register (bruger-stak segment, gemmes ved ISR-entry)
xios_saved_sp           dw 0000h	; Gemt SP-register (bruger-stakpeger, gemmes ved ISR-entry)
xios_tick_subcount      dw 0000h	; Systemtakt deltæller (nedtæller til næste sekund-tick)
xios_tick_low           dw 0000h	; Systemtakt tæller lavt ord (opdateres ved hvert sekund-tick)
xios_tick_high          dw 0000h	; Systemtakt tæller højt ord (tid siden boot i timer)

; -----------------------------------------------------------------------------
; National Semiconductor MM58167A Real Time Clock (RTC) I/O Rutiner
; Reference: 1989 National Real Time Clock Handbook (indeholder MM58167A datablad)
;   http://www.bitsavers.org/components/national/_dataBooks/1989_National_Real_Time_Clock_Handbook.pdf
; -----------------------------------------------------------------------------
rtc_write_reg:				; 0AFCA
	mov dx, PORT_RTC_ADDR
	and al, 1Fh
	out dx, al
	sub dx, 2
	xchg ah, al			; 0AFD3  86 E0
	out dx, al
	xchg ah, al			; 0AFD6  86 E0
	add dx, 2
	or al, 40h
	out dx, al
	nop
	nop
	nop
	nop
	and al, 1Fh
	out dx, al
	ret

rtc_read_reg:				; 0AFE6
	mov dx, PORT_RTC_ADDR
	or al, 80h
	out dx, al
	or al, 0A0h
	out dx, al
	nop
	nop
	nop
	nop
	xchg ah, al			; 0AFF3  86 E0
	in al, dx
	xchg ah, al			; 0AFF6  86 E0
	and al, 9Fh
	out dx, al
	xchg ah, al			; 0AFFB  86 E0
	ret

int28_fn_12_sound:			; 0AFFE
	mov ah, dl			; 0AFFE
	in al, PORT_SOUND
	call io_bus_delay
	xor al, al			; 0B005
	out PORT_RTC_ADDR, al
	call io_bus_delay
	xchg ah, al			; 0B00C  86 E0
	out PORT_RTC_DATA, al
	call io_bus_delay
	out PORT_SOUND, al
	call io_bus_delay
	ret

; -----------------------------------------------------------------------------
; Bus-Genopretningsforsinkelse for langsomme NMOS/CMOS periferikredsløb
; (MM58167A RTC og SN76489A lydgenerator kræver settling time mellem I/O-adgange).
; MM58167A: http://www.bitsavers.org/components/national/_dataBooks/1989_National_Real_Time_Clock_Handbook.pdf
; -----------------------------------------------------------------------------
io_bus_delay:				; 0B019
	mov cx, 1Eh

io_bus_delay__delay_loop:		; 0B01C
	loop io_bus_delay__delay_loop
	ret

int28_fn_19_timer:			; 0B01F
	mov dx, word ptr cs:[xios_tick_high]
	mov ax, word ptr cs:[xios_tick_low]
	mov cl, byte ptr cs:[crt_vsync_counter]
	xor ch, ch			; 0B02D
	mov bx, ax			; 0B02F
	ret

; Intel iSBX 351 Serial Multimodule Board (INT 28H Func 23/24/50)
; Reference: iSBX 351 Serial Multimodule Board Hardware Reference Manual (Oct 1980)
;   https://www.bitsavers.org/pdf/intel/iSBX/9803190B_iSBX_351_Serial_Multimodule_Board_Hardware_Reference_Manual_Oct80.pdf
; INT 28H Function 23 — Returns status of iSBX351 controller (if installed) (Manual p. 201)
; Entry: AL=23; Return: AX=status
int28_fn_23_isbx_status:		; 0B032
con_data_read:				; 0B032
	mov dx, PORT_ISBX_MCS0_02
	in al, dx
	mov bl, al			; 0B036
	xchg al, ah			; 0B038  86 C4
	xor al, al			; 0B03A
	shl ah, 1
	and ah, 70h
	test bl, 1
	je con_data_read__con_read_loop
	or al, 20h

con_data_read__con_read_loop:		; 0B048
	test bl, 2
	je con_data_read__con_read_check_status
	or al, 1

con_data_read__con_read_check_status:	; 0B04F
	test bl, 4
	je con_data_read__con_read_done
	or al, 4

con_data_read__con_read_done:		; 0B056
	test bl, 80h
	je con_data_read__ret
	or al, 8
con_data_read__ret:			; 0B05D
	ret

; INT 28H Function 50 — Reset iSBX351 controller (Manual p. 210)
; Entry: AL=50; Return: Undefined
int28_fn_50_isbx_reset:			; 0B05E
	mov al, 1
	call diag_format_error_record
	push cs
	push di
	mov ax, 18h
	int 28h
	add sp, 4
	ret

diag_format_error_record:		; 0B06E
	mov di, offset diag_err_record_buf
	mov byte ptr [di], al
	mov bx, offset xios_nvram_table
	or al, al			; 0B076
	jne diag_format_error_record__diag_format_custom
	mov byte ptr [di + 1], 0
	mov byte ptr [di + 2], 0
	mov al, byte ptr [bx + 7]
	mov ah, al			; 0B085
	and al, 0F0h
	mov cl, 4
	shr al, cl
	mov byte ptr [di + 3], al
	and ah, 0Fh
	mov byte ptr [di + 4], ah
	mov byte ptr [di + 5], 4
	mov byte ptr [di + 6], 4
	mov al, byte ptr [bx + 9]
	mov byte ptr [di + 7], al
	mov byte ptr [di + 8], 5
	mov al, byte ptr [bx + 0Ah]
	mov byte ptr [di + 9], al
	mov byte ptr [di + 0Ah], 1
	mov al, byte ptr [bx + 0Bh]
	mov byte ptr [di + 0Bh], al
	mov byte ptr [di + 0Ch], 3
	mov al, byte ptr [bx + 0Ch]
	mov byte ptr [di + 0Dh], al
	ret

diag_format_error_record__diag_format_custom:	; 0B0C3
	mov al, byte ptr [bx + 0Dh]
	mov ah, al			; 0B0C6
	and al, 0Fh
	mov byte ptr [di + 1], al
	mov byte ptr [di + 2], 0
	and ah, 0F0h
	mov cl, 4
	shr ah, cl
	mov byte ptr [di + 3], ah
	mov byte ptr [di + 4], ah
	mov byte ptr [di + 5], 5
	mov byte ptr [di + 6], 4
	mov al, byte ptr [bx + NVM_STOP_PARITY]
	mov byte ptr [di + 7], al
	mov byte ptr [di + 8], 5
	mov al, byte ptr [bx + NVM_RTS_INITIAL]
	mov byte ptr [di + 9], al
	mov byte ptr [di + 0Ah], 2
	mov byte ptr [di + 0Bh], 40h
	mov byte ptr [di + 0Ch], 1
	mov al, byte ptr [bx + 10h]
	mov byte ptr [di + 0Dh], al
	mov byte ptr [di + 0Eh], 3
	mov al, byte ptr [bx + NVM_CHAR_BITS]
	mov byte ptr [di + 0Fh], al
	ret

diag_err_record_buf     db 16 dup (0)	; 0B113  ................
; INT 28H Function 24 — Initializes iSBX351 controller (if installed) (Manual p. 201)
; Entry: AL=24, [SP+0]=parameter block offset, [SP+2]=parameter block segment
; Return: Undefined
int28_fn_24_isbx_init:			; 0B123
	push bp
	mov bp, sp			; 0B124
	add bp, 2
	les di, dword ptr [bp + 0Ah]
	mov cl, byte ptr es:[di]
	mov dl, byte ptr es:[di + 2]
	call int28_fn_18_reserved
	mov bl, byte ptr es:[di + 3]
	xor bh, bh			; 0B13A
	shl bx, 1
	mov ax, word ptr cs:[bx + diag_dummy_isr_stub]
	push ax
	mov dx, PORT_ISBX_MCS1_06
	mov al, 0B6h
	out dx, al
	pop ax
	mov dx, PORT_ISBX_MCS1_04
	out dx, al
	xchg ah, al			; 0B14F  86 E0
	out dx, al
	mov cl, byte ptr es:[di + 5]
	xor ch, ch			; 0B156
	add di, 6
	cmp cx, 0
	je isbx_init_skip_drives
	mov bx, offset xios_nvram_table

xios_jmp_init:				; 0B163
	jmp near ptr xios_init

isbx_init_skip_drives:			; 0B166
	jmp near ptr isbx_init_exit


xios_init:				; 0B169
	mov al, byte ptr es:[di]
	inc di
	mov ah, byte ptr es:[di]
	inc di
	cmp al, 3
	jne xios_init__init_fdc_drives
	mov byte ptr [bx + NVM_CHAR_BITS], ah
	jmp short xios_init__init_drive_params

xios_init__init_fdc_drives:		; 0B17A
	cmp al, 4
	jne xios_init__init_next_drive
	mov byte ptr [bx + NVM_STOP_PARITY], ah
	jmp short xios_init__init_drive_params

xios_init__init_next_drive:		; 0B183
	cmp al, 5
	jne xios_init__init_drive_params
	mov byte ptr [bx + NVM_RTS_INITIAL], ah

xios_init__init_drive_params:		; 0B18A
	loop xios_init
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
	add al, 40h
	out dx, al
	push bx
	mov al, byte ptr [bx + NVM_STOP_PARITY]
	mov bl, byte ptr [bx + NVM_CHAR_BITS]
	mov cl, 6
	shr bl, cl
	cmp bl, 1
	je xios_init__init_drive_type2
	cmp bl, 2
	jne xios_init__init_drive_fcr_store
	mov bl, 1
	jmp short xios_init__init_drive_fcr_store

xios_init__init_drive_type2:		; 0B1B5
	mov bl, 2

xios_init__init_drive_fcr_store:	; 0B1B7
	mov cl, 2
	shl bl, cl
	or bl, 2
	mov cl, 4
	shl al, cl
	or al, bl			; 0B1C2
	out dx, al
	pop bx
	mov al, byte ptr [bx + NVM_CHAR_BITS]
	mov cl, 2
	shl al, cl
	mov bl, byte ptr [bx + NVM_RTS_INITIAL]
	test bl, 80h
	je xios_init__init_drive_check_step
	or al, 2

xios_init__init_drive_check_step:	; 0B1D7
	test bl, 10h
	je xios_init__init_drive_step_rate
	or al, 8

xios_init__init_drive_step_rate:	; 0B1DE
	test bl, 8
	je xios_init__init_drive_store_step
	or al, 1

xios_init__init_drive_store_step:	; 0B1E5
	test bl, 2
	je xios_init__init_drive_done
	or al, 20h

xios_init__init_drive_done:		; 0B1EC
	or al, 10h
	out dx, al

isbx_init_exit:				; 0B1EF
	pop bp
	ret

; Diagnostik timer-periode tabeller (11 × dw, valgt ved boot baseret på PCB T0_MAXA):
; Bruges til REPT-ISR frekvenstest og lydsignal; valgt i init: T0_MAXA=0x1A → chain, ellers timer.
; Værdier er timer-genindlæsningsperioder for en eksponentiel frekvens-sweep.
diag_dummy_isr_timer    dw 03A8h, 0270h, 01AAh, 0138h, 009Ch, 004Eh	; 0B1F0 — 11 × dw, 50Hz-systemtakt variant
	dw 0027h, 0013h, 000Ah, 0005h, 0005h
diag_dummy_isr_chain    dw 04E0h, 0340h, 0238h, 01A0h, 00D0h, 0068h	; 0B206 — 11 × dw, 60Hz-systemtakt (kædet timer) variant
	dw 0034h, 001Ah, 000Dh, 0006h, 0003h
diag_timer_isr_ptr      dw diag_dummy_isr_timer	; 0B21C — pointer til aktiv tabel + 11 × timer-genindlæsning ; peger på enten timer- eller chain-tabel
	dw 1388h, 0D05h, 08E1h, 0683h, 0341h, 01A0h	; timer-reload: 5000→1000Hz, 3333→1500Hz, 2273→2200Hz, 1667→3000Hz...
	dw 00D0h, 0068h, 0034h, 001Ah, 000Dh	; ...fortsat eksponentiel sweep til ~38kHz
diag_dummy_isr_stub     dw 0400h, 0400h, 02BAh, 0200h, 0100h	; 0B234 — 10 × dw, iSBX DMA-overførselstal (1024→8, halveret)
	dw 0080h, 0040h, 0020h, 0010h, 0008h
diag_fast_movsb_iret:
	rep movsb
	iret

diag_fast_movsw_iret:
	rep movsw
	iret

xios_diag_enter_menu:			; 0B24F
	push bx
	call dword ptr cs:[xios_hook_sec_off]
	pop bx
	stc
	jmp dword ptr cs:[diag_abort_hook_target]

diag_abort_hook_target  dw 0000h, 0FFFFh	; 0B25C  80186 reset far-pointer (FFFF:0000)
diag_err_intercept_entry:
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	mov word ptr cs:[xios_saved_ss], ss
	mov word ptr cs:[xios_saved_sp], sp
	mov ss, word ptr cs:[xios_sysdat_segment_val]
	mov sp, offset xios_saved_stack_guard
	push ax
	push bx
	push si
	xor ax, ax			; 0B27B
	call eoi_helper
	mov bx, word ptr cs:[sysdat_openvec]
	test bx, bx
	je diag_err_intercept_entry__diag_hook_ret
	mov si, offset diag_err_status_buf
	mov al, byte ptr [si + 2]
	test al, 3Ah
	jne diag_err_intercept_entry__diag_hook_ret
	and word ptr [bx + 6], word ptr 0FFFDh	; 0B293  81 67 06 FD FF
	or word ptr [bx + 6], 80h

diag_err_intercept_entry__diag_hook_ret:	; 0B29D
	mov byte ptr [si + 2], 0
	pop si
	pop bx
	pop ax
	mov ss, word ptr cs:[xios_saved_ss]
	mov sp, word ptr cs:[xios_saved_sp]
	pop ds
	iret

diag_err_status_buf     db 14 dup (0)	; 0B2B0  ..............
xios_int3_handler:
	cli
	mov ax, cs
	mov es, ax
	mov ds, ax
	mov si, word ptr cs:[sysdat_rlr]
	mov bp, word ptr [si + PD_UDA]
	lea si, [si + PD_NAME]
	mov di, offset xios_diag_slot_process
	mov cx, 4
	rep movsw
	pop ax
	sub ax, word ptr 1		; 0B2D9  2D 01 00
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
	call con_puts
	mov bx, word ptr cs:[sysdat_rlr]
	and word ptr [bx + PD_FLAG], 0FDFDh
	mov cx, RTM_SVC_PROC_READY
	mov dx, 0FFFFh
	jmp near ptr rtm_process_svc_call

xios_diag_str_interrupt db (xios_diag_str_end - xios_diag_str_start)	; Pascal længdebyte (34 / 0x22)
xios_diag_str_start     db "Interrupt="
xios_diag_slot_int_num  db 6 dup (" ")
xios_diag_slot_process  db 9 dup (" ")
xios_diag_slot_cs       db "    :"
xios_diag_slot_ip       db "    "
xios_diag_str_end:

hex_to_ascii_word:			; 0B330
	cld
	push ax
	mov al, ah			; 0B332
	call hex_to_ascii_byte
	pop ax

hex_to_ascii_byte:			; 0B338
	push ax
	mov cl, 4
	shr al, cl
	call hex_to_ascii_nibble
	pop ax

hex_to_ascii_nibble:			; 0B341
	and al, 0Fh
	add al, 90h
	daa				; 0B345
	adc al, 40h
	daa				; 0B348
	stosb
	ret
; =============================================================================
; RC759 Piccoline Skærmtrimning & Diagnostic Menu (0x0B34B - 0x0B4FC)
; Reference: Piccoline Programmer's Guide v2, §4.3 Skærmtrimning (p. 50-54)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=60
; =============================================================================
xios_vmenu_title        db 14h, 20h, 0FFh	; 0B34B
	db_dk "759 SKÆRMTRIMNING "
xios_vmenu_str_blink    db 0Ch		; 0B361
	db_dk "Markør Blink"
xios_vmenu_str_height   db 0Ch		; 0B36E
	db_dk "Markør Højde"
xios_vmenu_str_scroll   db 0Ch		; 0B37B
	db_dk "Blød Rulning"
xios_vmenu_str_color    db 0Eh		; 0B388
	db_dk "Standard Farve"
xios_vmenu_str_blank    db 0Eh		; 0B397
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
vmenu_buf_con_num       db 00h, " "	; Konsolnummer-buffer: [0]=cifre (ASCII), [1]=mellemrum separator
vmenu_buf_mode_str      db 8 dup (00h)
	db " "
vmenu_buf_process_name  db 8 dup (00h)
	db " "
vmenu_buf_mode_flag     db 00h		; Procesbeskrivelse type-flag (0=normal process, non-zero=system)
vmenu_buf_drive_map     db 16 dup (00h)
	db " "
vmenu_buf_status_flags  db 3 dup (00h)
vmenu_buf_prn_status    db 5 dup (00h)
	db " "
xios_vmenu_str_printer  db "Skriver="
vmenu_buf_prn_num       db 00h, 00h, " "	; Skriver-nummer buffer: 2 ASCII-cifre + mellemrum separator
vmenu_buf_kbd_lock      db 4 dup (00h)
	db " "
xios_vmenu_str_time     db "00:00:00 "
xios_vmenu_opt_dynamic  db "Dynamisk"
xios_vmenu_opt_buffered db "Bufferet"
xios_vmenu_opt_buffer   db "Buffer  "
xios_vmenu_opt_locked:
	db_dk "Låst    "
xios_vmenu_opt_lock:
	db_dk "LÅS "
vmenu_buf_msg_prompt    db 51 dup (" ")	; 0B458
	db_dk "- Tryk på en tast            "	; 0B48C
vmenu_line_buffer       db 80 dup (0)	; 0B4A9

; =============================================================================
; RC759 Piccoline XIOS Status- og Fejlbeskeder (Pascal-strenge med længdebyte)
; =============================================================================
xios_msg_shared_fdc:
	db_pstr " ** Venter på fælles diskettestation"	; 0B4F9 (længde 36 / 0x24)

xios_msg_shared_prn:
	db_pstr " ** Venter på fælles skriver"	; 0B51E (længde 28 / 0x1C)

IF NUM_VIR_CONS EQ 1
boot_msg_single_con_no_wm:
	db_pstr "** Kun 1 konsol - Vinduesstyring ikke installeret"	; CS:499B / 0B53E (længde 49 / 0x31)
ENDIF

boot_msg_printer_not_ready:
	db_pstr " ** Skriver ikke klar"	; 0B570 (længde 21 / 0x15)

boot_msg_printer_reserved:
	db_pstr " ** Skriver Reserveret"	; 0B586 (længde 22 / 0x16)

boot_msg_graphics_reserved:
	db_pstr " ** Grafikskærm reserveret"	; 0B59D (længde 26 / 0x1A)

boot_msg_printer_retry:
	db_pstr " ** Skriver ikke klar. 1=gentag,2=afbryd,3=ignorer"	; 0B5B6 (længde 50 / 0x32)

; =============================================================================
; RC759 Piccoline Boot Banner & Hardware Rapport (0x0B5E1 - 0x0B79D)
; =============================================================================
xios_boot_banner:
	db_dk "PICCOLINE XIOS version 2.3 - Marts 1985 "	; 0B5E1
	db 0Dh, 0Ah, 0Ah		; CR, LF, LF (banner-afslutning med ekstra linjeskift)
boot_msg_main_memory:
	db_dk "      K bytes hoved lager"	; 0B613
	db 0Dh, 0Ah, 0			; CR, LF, NUL
boot_msg_user_memory:
	db_dk "      K bytes bruger lager"	; 0B62F
	db 0Dh, 0Ah, 0			; CR, LF, NUL
boot_msg_floppy_drives:
	db_dk "      Diskette station(er)"	; 0B64C
	db 0Dh, 0Ah, 0			; CR, LF, NUL
boot_msg_winchester_drives:
	db_dk "      Winchester disk station(er)"	; 0B669
	db 0Dh, 0Ah, 0			; CR, LF, NUL
boot_msg_data_buffers:
	db_dk "      Data buffer(e)"	; 0B68D
	db 0Dh, 0Ah, 0			; CR, LF, NUL
boot_msg_dir_buffers:
	db_dk "      Katalog buffer(e)"	; 0B6A4
	db 0Dh, 0Ah, 0			; CR, LF, NUL
boot_msg_mdisk_kbytes:
	db_dk "      K bytes M-disk"	; 0B6BE
	db 0Dh, 0Ah, 0			; CR, LF, NUL
boot_msg_mdisk_low_mem:
	db_dk "  *** For lidt lager til M-disk"	; 0B6DA
	db 0Dh, 0Ah, 0			; CR, LF, NUL
boot_msg_crlf_lan       db 0Dh, 0Ah	; 0B6F7 CR, LF (foranstillet linjeskift)
	db_dk "Lokalnet adaptor installeret"
	db 0Dh, 0Ah, 0			; CR, LF, NUL
boot_msg_crlf_fpu       db 0Dh, 0Ah	; 0B718 CR, LF (foranstillet linjeskift)
	db_dk "Numerisk Regneenhed installeret"
	db 0Dh, 0Ah, 0			; CR, LF, NUL
	db_dk "Winchester disk  X er ikke initialiseret"	; 0B73A
IF NUM_VIR_CONS EQ 1
xios_saved_fkeys_buf:
ENDIF
xios1_saved_fkeys_buf   db 0Dh, 0Ah, 0	; CR, LF, NUL
	db_dk "Winchester disk  x har dårlig konfigurations sektor"	; 0B765
	db 0Dh, 0Ah, 0			; CR, LF, NUL
xios1_saved_fkeys_buf__screen_state_ret:
IF NUM_VIR_CONS EQ 4
	db 71 dup (0)
xios4_clip_map          db 0780h dup (0)
xios_saved_fkeys_buf    db (3300 - 71 - 0780h) dup (0)
ELSE
	db 500 dup (0)
ENDIF

crt_init_hardware_display:		; 0B991
	push cs
	pop ds
	cld
	mov bx, offset xios_autoconfig_table
	mov dx, word ptr [bx + AUTOCONF_CRT_BUF_SEG]
	mov cl, 0Ch
	shl dx, cl
	mov es, dx
	mov di, word ptr [bx + AUTOCONF_CRT_BUF_OFFSET]
	mov byte ptr es:[di + 1], 5
	mov dx, cs
	mov ax, offset crt_82730_cb_status
	call crt_calc_20bit_phys_addr
	add di, 0Eh
	stosw
	mov ax, cx			; 0B9B4
	stosw

crt_mode_switch:			; 0B9B7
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
	mov ax, offset crt_82730_text_timing_block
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
	mov ax, word ptr cs:[xios_vram_base_seg]
	mov es, ax
	xor di, di			; 0B9F2
	mov cx, 4000h
	mov ax, 0FFh
	rep stosw
	push ds
	mov ax, word ptr cs:[xios_vram_base_seg]
	mov es, ax
	lds bx, dword ptr cs:[xios_crt_font_ptr]
	lds si, dword ptr [bx]
	lodsb

crt_mode_switch__upload_font_loop:	; 0BA0B
	mov cl, 5
	xor ah, ah			; 0BA0D
	shl ax, cl
	mov di, ax			; 0BA11
	mov cx, 0Ah
	mov al, 0FFh

crt_mode_switch__upload_font_scanlines:	; 0BA18
	mov ah, byte ptr [si]
	stosw
	inc si
	loop crt_mode_switch__upload_font_scanlines
	lodsb
	or al, al			; 0BA1F
	jne crt_mode_switch__upload_font_loop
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
	mov ax, es
	mov ds, ax
	xor si, si			; 0BA55
	mov di, 2000h
	mov cx, 3000h
	rep movsw
	pop ds
	mov bx, offset xios_autoconfig_table
	test byte ptr [bx + AUTOCONF_DISPLAY_MODE], 1
	jne crt_mode_switch__clear_vmenu_item
	mov byte ptr cs:[xios_is_color_display], 0FFh
	mov byte ptr cs:[xios_default_fg_color], 38h
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + NVM_DEFAULT_FG_COLOR]
	mov cl, 4
	rol al, cl
	and al, 0F0h
	jne crt_mode_switch__set_default_bg_color
	mov al, 60h

crt_mode_switch__set_default_bg_color:	; 0BA85
	mov byte ptr cs:[xios_default_bg_color], al
	jmp short crt_mode_switch__setup_crt_scanlines

crt_mode_switch__clear_vmenu_item:	; 0BA8B
	mov word ptr cs:[vmenu_item_table + 8], 0	; 0BA8B  mov word [cs:0x12af], 0

crt_mode_switch__setup_crt_scanlines:	; 0BA92
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + AUTOCONF_NUM_FLOPPIES]
	mov dl, al			; 0BA98
	and al, 1
	mov byte ptr cs:[xios_crt_50hz_60hz_flag], al
	mov cl, 4
	shr dl, cl
	dec dl
	cmp dl, 9
	jbe crt_mode_switch__store_font_height
	mov dl, 9

crt_mode_switch__store_font_height:	; 0BAAD
	mov byte ptr cs:[xios_font_height_scanlines], dl
	mov al, 0Ah
	mov ah, 9
	sub ah, dl			; 0BAB6
	mov word ptr cs:[crt_82730_text_mode_params], ax
	mov al, 0
	test byte ptr [bx + NVM_SCROLL_MODE], 0F0h
	je crt_mode_switch__setup_screen_width
	mov al, 1

crt_mode_switch__setup_screen_width:	; 0BAC6
	mov byte ptr cs:[xios_crt_font_alt_flag], al
	mov dx, word ptr cs:[xt_alloc]
	mov word ptr cs:[xios_sysdat_segment_ptr], dx
	mov es, dx
	mov cx, NUM_VIR_CONS
	mov bx, offset ccb_console_0	; Konsol 0 CCB
	mov di, 0F00h

crt_mode_switch__setup_screen_done:	; 0BADF
	xor si, si			; 0BADF
	push cx
	mov cx, 1Ah
	mov word ptr [bx + CCB_LINE_TABLE], di

crt_mode_switch__init_crt_controller:	; 0BAE8
	mov word ptr [bx + si], di
	push cx
	mov cx, 50h
	mov ax, 820h
	cld
	rep stosw
	inc si
	inc si
	pop cx
	loop crt_mode_switch__init_crt_controller
	push di
	call palette_init_default_colors
	mov al, byte ptr cs:[xios_default_bg_color]
	mov byte ptr [bx + CCB_CHAR_ATTR], al
	or byte ptr [bx + CCB_FLAGS], CCB_FLG_ATTR_DIRTY
	shr al, 4
	mov byte ptr [bx + CCB_VIDEO_MODE], al
	mov al, byte ptr cs:[xios_crt_font_alt_flag]
	mov byte ptr [bx + CCB_SCROLL_MODE], al
	mov al, byte ptr cs:[xios_crt_50hz_60hz_flag]
	mov byte ptr [bx + CCB_BLINK_FLAG], al
	mov ax, word ptr cs:[crt_82730_text_mode_params]
	mov word ptr [bx + 72h], ax
	pop di
	add bx, CCB_SIZEOF
	pop cx
	loop crt_mode_switch__setup_screen_done
	push ds
	pop es
IF NUM_VIR_CONS EQ 4
	mov di, offset xios4_clip_map
	mov cx, 780h
	mov al, 0Fh
	rep stosb
ENDIF
	mov di, offset window_zorder_list
	mov cx, ZORDER_LIST_SIZE
	xor al, al
	rep stosb
	mov di, offset window_zorder_list
	mov dx, NUM_VIR_CONS - 1

crt_mode_switch__init_palette_loop:	; 0BB3E
	mov bx, dx			; 0BB3E
	shl bx, 1
	mov bx, word ptr cs:[bx + xios_ccb_table]
	call window_zorder_update_table
	dec dl
	jns crt_mode_switch__init_palette_loop
	mov di, offset xios_saved_fkeys_buf
	push di
	xor ax, ax			; 0BB52
	mov cx, 1C8h
	rep stosw
	pop di
	add di, 0F0h
	mov si, offset kbd_init_seq
	mov cx, 34h
	rep movsb

crt_mode_switch__init_done:		; 0BB66
	cmp byte ptr cs:[crt_82730_cb_status], 1
	je crt_mode_switch__init_done
	mov ah, 4
	call xios_crt_trigger_ca
	mov ah, 6
	call xios_crt_trigger_ca
	mov bx, offset ccb_console_0	; Konsol 0 CCB
	call crt_switch_active_window
	call io_statline_clear
	mov dx, PORT_PCB_T1_CON
	mov ax, 200h
	sub dx, 2
	out dx, ax
	sub dx, 2
	out dx, ax
	ret

kbd_init_seq            db 1Bh, 'H', 00h, 00h	; 0BB8F — 3 × 16-byte rækker af 4-byte tastaturkoder ; ESC H (cursor home)
	db 1Bh, 'A', 00h, 00h		; ESC A (cursor op)
	db 8 dup (0)
	db 1Bh, 'D', 00h, 00h		; ESC D (cursor venstre)
	db 13, 00h, 00h, 00h		; CR (0x0D = Carriage Return)
	db 1Bh, 'C', 00h, 00h		; ESC C (cursor højre)
	db 4 dup (0)
	db 4 dup (0)
	db 1Bh, 'B', 00h, 00h		; ESC B (cursor ned)
	db 9, 00h, 00h, 00h		; TAB (0x09 = Horizontal Tab)
	db 7Fh, 'L', 00h, 00h		; DEL + 'L'
kbd_init_seq_end        db 7Fh, 00h, 00h, 00h	; terminator
int_vec_backup_97       db 32 dup (0)	; 0BBC4..0BBE2 (32 bytes padding)
int_vec_backup_98       db 32 dup (0)	; 0BBE4..0BC02 (32 bytes padding)
rtc_time_buf_seg        dw 0000h	; 0BC04 (CS:5064)
rtc_time_buf_val        db 00h		; 0BC06 (CS:5066)
rtc_day_of_year         dw 0000h	; 0BC07 (CS:5067)
rtc_is_leap_year        db 00h		; 0BC09 (CS:5069)
rtc_cur_day             db 01h		; 0BC0A (CS:506A)
rtc_cur_month           db 01h		; 0BC0B (CS:506B)
rtc_cur_year            db 00h		; 0BC0C (CS:506C)
rtc_days_in_month_norm  db 0, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31	; 0BC0D (CS:506D)
rtc_days_in_month_leap  db 0, 31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31	; 0BC1A (CS:507A)
rtc_saved_timer_params  db 12 dup (00h)	; 0BC27 (CS:5087)
rtc_timer_params        db 04h, 00h, 0Ch, 00h, 84h, 03h	; 0BC33 (CS:5093)


XIOS ENDS
END
