; =============================================================================
; RC759 Piccoline XIOS — Modul INIT: RTC/NVRAM I/O, xios_init_entry & RTM Kø-/MX-deskriptorer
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

PUBLIC xios_cas_block_num
PUBLIC xios_cas_buf_ptr
PUBLIC xios_cas_byte_count
PUBLIC xios_cas_last_bit
PUBLIC xios_cas_state
PUBLIC xios_cas_timeout_counter
PUBLIC xios_init_entry
PUBLIC xios_mx_dma0_msg
PUBLIC xios_mx_dma1_msg

XIOS SEGMENT BYTE PUBLIC 'CODE'
    ASSUME CS:XIOS_GRP, DS:XIOS_GRP
    EXTRN boot_msg_crlf_fpu:BYTE
    EXTRN boot_msg_crlf_lan:BYTE
    EXTRN boot_msg_data_buffers:NEAR
    EXTRN boot_msg_dir_buffers:NEAR
    EXTRN boot_msg_floppy_drives:NEAR
    EXTRN boot_msg_main_memory:NEAR
    EXTRN boot_msg_mdisk_kbytes:NEAR
    EXTRN boot_msg_mdisk_low_mem:NEAR
    EXTRN boot_msg_user_memory:NEAR
    EXTRN boot_msg_winchester_drives:NEAR
    EXTRN crt_init_hardware_display:NEAR
    EXTRN diag_dummy_isr_chain:WORD
    EXTRN diag_dummy_isr_timer:WORD
    EXTRN diag_err_intercept_entry:NEAR
    EXTRN diag_fast_movsb_iret:NEAR
    EXTRN diag_fast_movsw_iret:NEAR
    EXTRN diag_timer_isr_ptr:WORD
    EXTRN fdc_active_drive_fcr:BYTE
    EXTRN fdc_dirbcb_drive_a:BYTE
    EXTRN fdc_dma_buf_seg:BYTE
    EXTRN fdc_dpb_m_param:WORD
    EXTRN fdc_drive_unit_map:BYTE
    EXTRN fdc_dtabcb_drive_a:BYTE
    EXTRN fdc_int10_handler:NEAR
    EXTRN fdc_int11_handler:NEAR
    EXTRN fdc_transfer_isr:NEAR
    EXTRN int28_fn_50_isbx_reset:NEAR
    EXTRN io_conout:NEAR
    EXTRN io_seldsk:NEAR
    EXTRN prn_strobe_isr:NEAR
    EXTRN rtc_cur_day:BYTE
    EXTRN rtc_cur_month:BYTE
    EXTRN rtc_cur_year:BYTE
    EXTRN rtc_day_of_year:WORD
    EXTRN rtc_days_in_month_leap:BYTE
    EXTRN rtc_days_in_month_norm:BYTE
    EXTRN rtc_is_leap_year:BYTE
    EXTRN rtc_read_reg:NEAR
    EXTRN rtc_saved_timer_params:BYTE
    EXTRN rtc_time_buf_seg:WORD
    EXTRN rtc_time_buf_val:BYTE
    EXTRN rtc_timer_params:BYTE
    EXTRN rtc_write_reg:NEAR
    EXTRN rtm_process_svc_call:NEAR
    EXTRN sio_chan_a_ctrl_block:WORD
    EXTRN sio_chan_a_rx_buf_size:BYTE
    EXTRN sio_chan_a_tx_buf_size:WORD
    EXTRN sio_chan_b_rx_buf_ptr:WORD
    EXTRN sio_chan_b_rx_buf_size:BYTE
    EXTRN sio_chan_b_tx_buf_size:BYTE
    EXTRN sysdat_abort_vec:WORD
    EXTRN sysdat_endseg:WORD
    EXTRN sysdat_err_intercept:WORD
    EXTRN sysdat_err_intercept_seg:WORD
    EXTRN sysdat_int_vec:WORD
    EXTRN sysdat_mdul:WORD
    EXTRN sysdat_openvec:WORD
    EXTRN sysdat_srchdisk:BYTE
    EXTRN sysdat_tempdisk:BYTE
    EXTRN xios_autoconfig_table:DWORD
    EXTRN xios_boot_banner:NEAR
    EXTRN xios_crt_isr:NEAR
    EXTRN xios_hook_sec_seg:NEAR
    EXTRN xios_hook_timer_seg:NEAR
    EXTRN xios_int3_handler:NEAR
    EXTRN xios_int3_padding:BYTE
    EXTRN xios_nmi_handler:NEAR
    EXTRN xios_nvram_table:BYTE
    EXTRN xios_serial_isr:NEAR
    EXTRN xios_sysdat_segment_val:NEAR
    EXTRN xios_tick_isr:NEAR
    EXTRN xios_timer_isr:NEAR

rtc_read_current_date_time:		; 0BC39
	push es
	mov ax, word ptr cs:[xios_sysdat_segment_val]
	mov es, ax
	mov bx, 0
	mov al, RTC_REG_SEC
	call rtc_read_reg
	mov byte ptr es:[bx + SYSDAT_TOD_SEC], al
	mov al, RTC_REG_MIN
	call rtc_read_reg
	mov byte ptr es:[bx + SYSDAT_TOD_MIN], al
	mov al, RTC_REG_HOUR
	call rtc_read_reg
	mov byte ptr es:[bx + SYSDAT_TOD_HR], al
	mov al, RTC_REG_MONTH
	call rtc_read_reg
	call bcd_to_binary_byte
	mov byte ptr cs:[rtc_cur_month], al
	mov al, RTC_REG_DAY
	call rtc_read_reg
	call bcd_to_binary_byte
	mov byte ptr cs:[rtc_cur_day], al
	pop es
	ret

bcd_to_binary_byte:			; 0BC7B
	mov ah, al			; 0BC7B
	and ah, 0F0h
	mov cl, 4
	shr ah, cl
	and al, 0Fh
	aad 10				; 0BC86
	ret

rtc_set_current_date_time:		; 0BC89
	push es
	mov ax, word ptr cs:[xios_sysdat_segment_val]
	mov es, ax
	mov bx, 0
	mov al, RTC_REG_SEC
	call rtc_read_reg
	mov byte ptr es:[bx + SYSDAT_TOD_SEC], al
	mov al, RTC_REG_MIN
	call rtc_read_reg
	mov byte ptr es:[bx + SYSDAT_TOD_MIN], al
	mov al, RTC_REG_HOUR
	call rtc_read_reg
	and al, 7Fh
	mov byte ptr es:[bx + SYSDAT_TOD_HR], al
	mov al, RTC_REG_DAY
	call rtc_read_reg
	call bcd_to_binary_byte
	mov byte ptr cs:[rtc_cur_month], al
	mov al, RTC_REG_DAY_OF_WEEK
	call rtc_read_reg
	call bcd_to_binary_byte
	mov byte ptr cs:[rtc_cur_day], al
	pop es
	ret

nvram_read_byte:			; 0BCCD
	push dx
	push bx
	push cx
	push ax
	call nvram_write_byte
	mov bl, al			; 0BCD4
	mov ah, 0
	mov al, 0
	call nvram_write_byte
	mov bh, al			; 0BCDD
	pop ax
	push ax
	call ppi_set_nvram_bank
	pop ax
	mov dx, PORT_NVRAM_BASE
	shl al, 1
	shl al, 1
	xor ah, ah			; 0BCEC
	add dx, ax			; 0BCEE
	pop cx
	push cx
	mov al, cl			; 0BCF2
	mov cl, 4
	shr al, cl
	out dx, al
	pop cx
	mov al, cl			; 0BCFA
	and al, 0Fh
	add dx, 2
	out dx, al
	sub bl, cl			; 0BD02
	add bh, bl			; 0BD04
	mov ah, 0
	call ppi_set_nvram_bank
	mov dx, PORT_NVRAM_BASE
	mov al, bh			; 0BD0E
	mov cl, 4
	shr al, cl
	out dx, al
	mov al, bh			; 0BD15
	and al, 0Fh
	add dx, 2
	out dx, al
	pop bx
	pop dx
	ret

nvram_write_byte:			; 0BD20
	push dx
	push cx
	push ax
	call ppi_set_nvram_bank
	mov dx, PORT_NVRAM_BASE
	pop ax
	shl al, 1
	shl al, 1
	xor ah, ah			; 0BD2E
	add dx, ax			; 0BD30
	in al, dx
	add dx, 2
	xchg ah, al			; 0BD36  86 E0
	in al, dx
	mov cl, 4
	shl ah, cl
	and al, 0Fh
	or al, ah			; 0BD3F
	pop cx
	pop dx
	ret

ppi_set_nvram_bank:			; 0BD44
	mov dx, PORT_PPI_PORTC
	in al, dx
	and al, 0CFh
	mov cl, 4
	shl ah, cl
	or al, ah			; 0BD4E
	out dx, al
	ret

xios_init_entry:
	cli
	cld
	mov word ptr cs:[rtc_time_buf_seg], es
	mov si, 50h
	mov di, offset xios_autoconfig_table
	push ds
	pop es
	push ds
	xor ax, ax			; 0BD62
	mov ds, ax
	mov cx, 30h
	cld
	rep movsb
	pop ds
	mov ax, 0
	mov bl, 0
	mov bh, 3
	mov cx, 20h

xios_init_entry__init_check_mem_size:	; 0BD77
	push ax
	call nvram_write_byte
	add bl, al			; 0BD7B
	pop ax
	inc al
	loop xios_init_entry__init_check_mem_size
	inc ah
	mov al, 0
	mov cx, 20h
	dec bh
	jne xios_init_entry__init_check_mem_size
	cmp bl, 0AAh
	jne xios_init_entry__init_read_rtc_clock
	mov bx, offset xios_nvram_table
	mov ax, 0

xios_init_entry__init_check_nvram:	; 0BD98
	push ax
	call nvram_write_byte
	mov byte ptr [bx], al
	inc bx
	pop ax
	inc al
	cmp al, ' '
	jne xios_init_entry__init_check_nvram
	mov al, 0
	inc ah
	cmp ah, 4
	jne xios_init_entry__init_check_nvram

xios_init_entry__init_read_rtc_clock:	; 0BDAF
	mov ah, 3
	call ppi_set_nvram_bank
	mov bx, offset xios_autoconfig_table
	and byte ptr [bx + AUTOCONF_SYS_TYPE], (NOT AUTOCONF_SYS_VARIANT) AND 0FFh
	cmp byte ptr [bx + AUTOCONF_SYS_TYPE], AUTOCONF_SYS_RC759
	jne xios_init_entry__init_zero_bss_buffers
	xor ax, ax			; 0BDC1
	push ds
	pop es
	mov di, offset rtc_saved_timer_params
	mov cx, 3
	mov bx, offset rtc_timer_params

xios_init_entry__init_copy_timer_params:	; 0BDCE
	mov si, word ptr [bx]
	push ds
	mov ds, ax
	movsw
	movsw
	pop ds
	inc bx
	inc bx
	loop xios_init_entry__init_copy_timer_params

xios_init_entry__init_zero_bss_buffers:	; 0BDDA
	xor ax, ax			; 0BDDA
	mov di, ax			; 0BDDC
	mov es, ax
	mov bx, cs
	mov ax, offset xios_int3_padding	; Start af int3 padding
	mov cl, 4
	shr ax, cl
	add bx, ax			; 0BDE9
	xor ax, ax			; 0BDEB
	mov cx, 100h

xios_init_entry__init_bss_clear_loop:	; 0BDF0
	stosw
	inc ax
	xchg bx, ax
	stosw
	xchg bx, ax
	loop xios_init_entry__init_bss_clear_loop
	mov bx, offset xios_autoconfig_table
	and byte ptr [bx + AUTOCONF_SYS_TYPE], (NOT AUTOCONF_SYS_VARIANT) AND 0FFh
	cmp byte ptr [bx + AUTOCONF_SYS_TYPE], AUTOCONF_SYS_RC759
	jne xios_init_entry__init_next_ccb_ptr
	xor ax, ax			; 0BE04
	mov es, ax
	mov cx, 3
	mov bx, offset rtc_timer_params

xios_init_entry__init_setup_sysdat_ptrs:	; 0BE0E
	mov di, word ptr [bx]
	movsw
	movsw
	inc bx
	inc bx
	loop xios_init_entry__init_setup_sysdat_ptrs

xios_init_entry__init_next_ccb_ptr:	; 0BE16
	mov bx, offset xios_autoconfig_table
	and byte ptr [bx + AUTOCONF_SYS_TYPE], (NOT AUTOCONF_SYS_VARIANT) AND 0FFh
	cmp byte ptr [bx + AUTOCONF_SYS_TYPE], AUTOCONF_SYS_RC759
	je xios_init_entry__init_dph_tables
	mov bx, cs
	mov di, 0Ch
	mov ax, offset xios_int3_handler
	stosw
	mov ax, bx			; 0BE2C
	stosw

xios_init_entry__init_dph_tables:	; 0BE2F
	mov bx, cs
	mov di, 8
	mov ax, offset xios_nmi_handler
	stosw
	mov ax, bx			; 0BE38
	stosw
	mov di, IVT_IRQ2
	mov ax, offset fdc_int10_handler
	stosw
	mov ax, bx			; 0BE42
	stosw
	mov di, IVT_IRQ3
	mov ax, offset fdc_int11_handler
	stosw
	mov ax, bx			; 0BE4C
	stosw
	mov di, IVT_IRQ5
	mov ax, offset xios_serial_isr
	stosw
	mov ax, bx			; 0BE56
	stosw
	mov di, IVT_IRQ7
	mov ax, offset xios_timer_isr
	stosw
	mov ax, bx			; 0BE60
	stosw
	mov di, IVT_INT20
	mov ax, offset fdc_transfer_isr
	stosw
	mov ax, bx			; 0BE6A
	stosw
	mov di, 84h
	mov ax, 0EF3h
	stosw
	mov ax, bx			; 0BE74
	stosw
	mov di, IVT_INT23
	mov ax, offset xios_tick_isr
	stosw
	mov ax, bx			; 0BE7E
	stosw
	mov di, IVT_INT22
	mov ax, offset xios_crt_isr
	stosw
	mov ax, bx			; 0BE88
	stosw
	mov di, 90h
	mov ax, 105Ah
	stosw
	mov ax, bx			; 0BE92
	stosw
	mov di, 98h
	mov ax, offset prn_strobe_isr
	stosw
	mov ax, bx			; 0BE9C
	stosw
	mov di, 9Ch
	mov ax, offset prn_strobe_isr
	stosw
	mov ax, bx			; 0BEA6
	stosw
	mov di, 388h
	mov ax, offset diag_fast_movsb_iret
	stosw
	mov ax, bx			; 0BEB0
	stosw
	mov di, 38Ch
	mov ax, offset diag_fast_movsw_iret
	stosw
	mov ax, bx			; 0BEBA
	stosw
	mov di, 0A0h
	mov ax, 0C91h
	stosw
	mov ax, bx			; 0BEC4
	stosw
	mov word ptr cs:[xios_hook_sec_seg], cs
	mov word ptr cs:[xios_hook_timer_seg], cs
	mov bx, offset xios_autoconfig_table
	cmp byte ptr [bx + AUTOCONF_RTC_PRESENT], 0FFh
	je xios_init_entry__init_format_date_str
	mov ah, 4
	mov al, RTC_REG_CTL
	call rtc_write_reg
	call rtc_read_current_date_time
	jmp short xios_init_entry__init_date_loop

xios_init_entry__init_format_date_str:	; 0BEE6
	mov dx, PORT_RTC_ADDR
	mov al, RTC_REG_MONTH
	mov ah, 0C4h
	call rtc_write_reg
	call rtc_set_current_date_time

xios_init_entry__init_date_loop:	; 0BEF3
	mov word ptr cs:[rtc_day_of_year], 0	; 0BEF3  mov word [cs:0x5067], 0
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + NVM_CURRENT_YEAR]
	call bcd_to_binary_byte
	mov byte ptr cs:[rtc_cur_year], al
	mov al, byte ptr [bx + NVM_LAST_POWER_MONTH]
	call bcd_to_binary_byte
	cmp al, byte ptr cs:[rtc_cur_month]
	jb xios_init_entry__init_check_rtc_month
	je xios_init_entry__init_calc_leap_days
	inc byte ptr cs:[rtc_cur_year]
	mov al, byte ptr cs:[rtc_cur_year]
	call binary_to_bcd_byte
	mov byte ptr [bx + NVM_CURRENT_YEAR], al
	mov cl, al			; 0BF25
	mov ah, 0
	mov al, 18h
	call nvram_read_byte

xios_init_entry__init_check_rtc_month:	; 0BF2E
	mov al, byte ptr cs:[rtc_cur_month]
	call binary_to_bcd_byte
	mov cl, al			; 0BF35
	mov ah, 0
	mov al, 17h
	call nvram_read_byte

xios_init_entry__init_calc_leap_days:	; 0BF3E
	mov ax, 4Eh

xios_init_entry__init_leap_year_loop:	; 0BF41
	cmp al, byte ptr cs:[rtc_cur_year]
	je xios_init_entry__init_calc_month_days
	test al, 3
	je xios_init_entry__init_leap_add_day
	add word ptr cs:[rtc_day_of_year], 16Dh	; 0BF4C  add word [cs:0x5067], 0x16d
	inc ax
	jmp short xios_init_entry__init_leap_year_loop

xios_init_entry__init_leap_add_day:	; 0BF56
	add word ptr cs:[rtc_day_of_year], 16Eh	; 0BF56  add word [cs:0x5067], 0x16e
	inc ax
	jmp short xios_init_entry__init_leap_year_loop

xios_init_entry__init_calc_month_days:	; 0BF60
	test byte ptr cs:[rtc_cur_year], 3
	je xios_init_entry__init_check_february
	mov byte ptr cs:[rtc_is_leap_year], 0
	jmp short xios_init_entry__init_february_leap

xios_init_entry__init_check_february:	; 0BF70
	mov byte ptr cs:[rtc_is_leap_year], 0FFh

xios_init_entry__init_february_leap:	; 0BF76
	mov bx, 1

xios_init_entry__init_add_month_days:	; 0BF79
	cmp bl, byte ptr cs:[rtc_cur_month]
	je xios_init_entry__init_day_of_month
	cmp byte ptr cs:[rtc_is_leap_year], 0FFh
	je xios_init_entry__init_check_odd_days
	mov al, byte ptr cs:[bx + rtc_days_in_month_norm]
	jmp short xios_init_entry__init_add_odd_days

xios_init_entry__init_check_odd_days:	; 0BF8F
	mov al, byte ptr cs:[bx + rtc_days_in_month_leap]

xios_init_entry__init_add_odd_days:	; 0BF94
	xor ah, ah			; 0BF94
	add word ptr cs:[rtc_day_of_year], ax
	inc bx
	jmp short xios_init_entry__init_add_month_days

xios_init_entry__init_day_of_month:	; 0BF9E
	mov al, byte ptr cs:[rtc_cur_day]
	xor ah, ah			; 0BFA2
	add ax, word ptr cs:[rtc_day_of_year]
	push es
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov word ptr es:[7Eh], ax
	pop es
	mov dx, PORT_PCB_T0_MAXA
	in ax, dx
	mov si, offset diag_dummy_isr_chain
	cmp ax, word ptr 1Ah		; 0BFBB  3D 1A 00
	je xios_init_entry__init_check_hour_ticks
	mov si, offset diag_dummy_isr_timer

xios_init_entry__init_check_hour_ticks:	; 0BFC3
	mov word ptr cs:[diag_timer_isr_ptr], si
	call crt_init_hardware_display
	mov bx, offset xios_autoconfig_table
	and byte ptr [bx + AUTOCONF_SYS_TYPE], (NOT AUTOCONF_SYS_VARIANT) AND 0FFh
	cmp byte ptr [bx + AUTOCONF_SYS_TYPE], AUTOCONF_SYS_RC759
	jne xios_init_entry__init_check_min_ticks
	mov word ptr cs:[xios_mx_low_mem_reserve], 18h	; 0BFD8  mov word [cs:0x593d], 0x18
	jmp short xios_init_entry__init_check_min_ticks

xios_init_entry__init_check_min_ticks:	; 0BFE1
	mov bx, offset xios_nvram_table
	cmp byte ptr [bx + 33h], 1
	jne xios_init_entry__init_sec_ticks_done
	mov dl, 5
	call int28_fn_50_isbx_reset
	mov bx, offset sio_chan_a_ctrl_block
	mov dx, PORT_ISBX_MCS0_02
	in al, dx
	mov byte ptr [bx + 1Eh], al

xios_init_entry__init_sec_ticks_done:	; 0BFF9
	mov es, word ptr cs:[rtc_time_buf_seg]
	mov cl, RTM_SVC_MX_INIT
	mov dx, offset xios_mx_sound_qcb
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_ATTACH
	mov dx, offset xios_mx_sound_msg
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_RELEASE
	mov dx, offset xios_mx_sound_msg
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_INIT
	mov dx, offset xios_mx_dma0_qcb
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_ATTACH
	mov dx, offset xios_mx_dma0_msg
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_RELEASE
	mov dx, offset xios_mx_dma0_msg
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_INIT
	mov dx, offset xios_mx_dma1_qcb
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_ATTACH
	mov dx, offset xios_mx_dma1_msg
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_RELEASE
	mov dx, offset xios_mx_dma1_msg
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_INIT
	mov dx, offset xios_mx_cass_qcb
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_ATTACH
	mov dx, offset xios_mx_cass_msg
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_RELEASE
	mov dx, offset xios_mx_cass_msg
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_INIT
	mov dx, offset xios_qcb_link_req
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_INIT
	mov dx, offset xios_qcb_xmit_req
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_INIT
	mov dx, offset xios_mx_alt_qcb
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_ATTACH
	mov dx, offset xios_mx_alt_msg
	call rtm_process_svc_call
	mov cl, RTM_SVC_MX_RELEASE
	mov dx, offset xios_mx_alt_msg
	call rtm_process_svc_call
	mov al, byte ptr cs:[fdc_active_drive_fcr]

fdc_dma_scroll_cmd:			; 0C08A
	mov dx, PORT_FDC_CTRL
	out dx, al
	mov dx, PORT_FDC_CMD
	in al, dx
	mov dx, PORT_PRN_RELEASE
	out dx, al
	mov bx, offset xios_autoconfig_table
	mov cl, byte ptr [bx + AUTOCONF_NUM_FLOPPIES]
	mov bx, 0

fdc_dma_scroll_cmd__dma_scroll_cmd_poll:	; 0C09F
	cmp cl, 0
	je fdc_dma_scroll_cmd__dma_scroll_cmd_done
	mov byte ptr cs:[bx + fdc_drive_unit_map], 1
	inc bx
	dec cl
	jmp short fdc_dma_scroll_cmd__dma_scroll_cmd_poll

fdc_dma_scroll_cmd__dma_scroll_cmd_done:	; 0C0AF
	mov bx, offset xios_autoconfig_table
	les di, dword ptr [bx]
	mov ax, es
	mov cl, 6
	shl ax, cl
	mov cl, 0Ah
	shr di, cl
	add ax, di			; 0C0BE
	mov word ptr cs:[xios_mx_mem_avail], ax
	mov bx, word ptr cs:[xios_mx_low_mem_reserve]
	sub word ptr cs:[xios_mx_mem_avail], bx
	mov di, offset boot_msg_main_memory
	call boot_format_dec
	mov si, offset xios_boot_banner
	call boot_print_str
	mov bx, offset xios_autoconfig_table
	mov al, byte ptr [bx + AUTOCONF_NUM_FLOPPIES]
	xor ah, ah			; 0C0E0
	or al, al			; 0C0E2
	je fdc_dma_scroll_cmd__init_mdisk_alloc_buffers
	cmp al, 1
	jne fdc_dma_scroll_cmd__init_mdisk_check_size
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + 1], 0

fdc_dma_scroll_cmd__init_mdisk_check_size:	; 0C0F1
	mov di, offset boot_msg_floppy_drives
	call boot_format_dec
	mov si, offset boot_msg_floppy_drives
	call boot_print_str

fdc_dma_scroll_cmd__init_mdisk_alloc_buffers:	; 0C0FD
	jmp near ptr fdc_dma_scroll_cmd__init_mdisk_setup_dpb
	mov bx, offset xios_autoconfig_table
	mov al, byte ptr cs:[rtc_time_buf_val]
	sub al, byte ptr [bx + AUTOCONF_NUM_FLOPPIES]
	je fdc_dma_scroll_cmd__init_mdisk_setup_dpb
	xor ah, ah			; 0C10C
	mov di, offset boot_msg_winchester_drives
	call boot_format_dec
	mov si, offset boot_msg_winchester_drives
	call boot_print_str

fdc_dma_scroll_cmd__init_mdisk_setup_dpb:	; 0C11A
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + CCB_CON_IDX]
	mov byte ptr cs:[sysdat_srchdisk], al
	mov byte ptr cs:[sysdat_tempdisk], al
	mov bx, offset xios_nvram_table
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov bl, byte ptr [bx + NVM_MDISK_SIZE]
	mov bh, 0
	mov cl, 6
	shl bx, cl
	sub ax, bx			; 0C138
	mov bx, word ptr cs:[sysdat_endseg]
	mov cl, 6
	shr bx, cl
	add bx, 40h
	cmp ax, bx			; 0C146
	ja fdc_dma_scroll_cmd__init_mdisk_avail_mem
	mov si, offset boot_msg_mdisk_low_mem
	call boot_print_str
	jmp near ptr fdc_dma_scroll_cmd__init_mdisk_exit

fdc_dma_scroll_cmd__init_mdisk_avail_mem:	; 0C153
	mov word ptr cs:[xios_mx_mem_avail], ax
	push es
	mov cl, 6
	shl ax, cl
	mov word ptr cs:[fdc_dma_buf_seg], ax
	mov bx, offset xios_nvram_table
	mov al, byte ptr [bx + NVM_MDISK_SIZE]
	or al, al			; 0C166
	je fdc_dma_scroll_cmd__init_mdisk_done
	xor ah, ah			; 0C16A
	mov cl, 6
	shl ax, cl
	dec ax
	mov word ptr cs:[fdc_dpb_m_param], ax
	inc ax
	mov di, offset boot_msg_mdisk_kbytes
	call boot_format_dec
	mov si, offset boot_msg_mdisk_kbytes
	call boot_print_str
	mov byte ptr cs:[sysdat_tempdisk], 0Ch
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + 0Ch], FDC_UNIT_MDISK	; M-disk enhed for drev 12 (0xC)
	mov ax, word ptr cs:[fdc_dma_buf_seg]
	mov es, ax
	xor di, di			; 0C195
	mov ax, 0E5E5h
	cmp word ptr es:[di], ax
	je fdc_dma_scroll_cmd__init_mdisk_done
	mov cx, 2000h
	rep stosw

fdc_dma_scroll_cmd__init_mdisk_done:	; 0C1A4
	pop es

fdc_dma_scroll_cmd__init_mdisk_exit:	; 0C1A5
	mov cx, 10h

fdc_dma_scroll_cmd__init_calc_disk_buffers:	; 0C1A8
	push cx
	dec cl
	mov dl, 0
	call io_seldsk
	or bx, bx			; 0C1B0
	je fdc_dma_scroll_cmd__init_alloc_dtabcb_loop
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov word ptr [bx + 0Ah], ax
	push bx
	mov bx, word ptr [bx + 8]
	mov ax, word ptr [bx + 0Bh]
	and ax, 7FFFh
	pop bx
	jne fdc_dma_scroll_cmd__init_dir_buffer_loop
	mov word ptr [bx + 0Ah], 0
	jmp short fdc_dma_scroll_cmd__init_data_buffer_loop

fdc_dma_scroll_cmd__init_dir_buffer_loop:	; 0C1CF
	push bx
	mov bx, word ptr [bx + 8]
	mov ax, word ptr [bx + 7]
	mov cl, 2
	shr ax, cl
	inc ax
	add word ptr cs:[xios_mx_alloc_ptr], ax
	pop bx

fdc_dma_scroll_cmd__init_data_buffer_loop:	; 0C1E1
	push bx
	mov bx, word ptr [bx + 8]
	mov ax, word ptr [bx + 7]
	inc ax
	mov cl, 2
	shl ax, cl
	add ax, 3FFh
	mov cl, 0Ah
	shr ax, cl
	sub word ptr cs:[xios_mx_mem_avail], ax
	pop bx
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov cl, 6
	shl ax, cl
	mov word ptr [bx + NVM_SCROLL_MODE], ax
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov word ptr [bx + 0Ch], ax
	push bx
	mov bx, word ptr [bx + 8]
	mov ax, word ptr [bx + 5]
	pop bx
	mov cl, 3
	shr ax, cl
	inc ax
	shl ax, 1
	add word ptr cs:[xios_mx_alloc_ptr], ax

fdc_dma_scroll_cmd__init_alloc_dtabcb_loop:	; 0C220
	pop cx
	dec cx
	je fdc_dma_scroll_cmd__init_alloc_dtabcb_entry
	jmp near ptr fdc_dma_scroll_cmd__init_calc_disk_buffers

fdc_dma_scroll_cmd__init_alloc_dtabcb_entry:	; 0C227
	mov bx, offset xios_autoconfig_table
	mov dl, byte ptr cs:[rtc_time_buf_val]
	mov word ptr cs:[xios_mx_mem_limit], 420h	; 0C22F  mov word [cs:0x594f], 0x420
	mov bx, offset xios_nvram_table
	mov cl, byte ptr [bx + NVM_DISK_BUFFERS]
	mov ch, 0
	push cx
	mov bx, word ptr cs:[sysdat_endseg]
	mov cl, 6
	shr bx, cl
	pop cx
	mov ax, word ptr cs:[xios_mx_mem_avail]
	sub ax, bx			; 0C24D
	sub ax, word ptr 40h		; 0C24F  2D 40 00

fdc_dma_scroll_cmd__init_dtabcb_next:	; 0C252
	cmp cx, ax			; 0C252
	jb fdc_dma_scroll_cmd__init_dtabcb_check_limit
	dec cx
	jmp short fdc_dma_scroll_cmd__init_dtabcb_next

fdc_dma_scroll_cmd__init_dtabcb_check_limit:	; 0C259
	cmp cl, dl			; 0C259
	jb fdc_dma_scroll_cmd__init_dtabcb_set_limit
	jmp short fdc_dma_scroll_cmd__init_dtabcb_store_alloc

fdc_dma_scroll_cmd__init_dtabcb_set_limit:	; 0C25F
	mov cl, dl			; 0C25F

fdc_dma_scroll_cmd__init_dtabcb_store_alloc:	; 0C261
	sub word ptr cs:[xios_mx_mem_avail], cx
	mov ax, word ptr cs:[xios_mx_mem_avail]
	push cx
	mov cl, 6
	shl ax, cl
	mov word ptr cs:[xios_mx_mem_free], ax
	pop cx
	mov bx, offset fdc_dtabcb_drive_a
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov word ptr [bx], ax
	mov byte ptr [bx + 2], cl
	or cl, cl			; 0C280
	je fdc_dma_scroll_cmd__init_alloc_done

fdc_dma_scroll_cmd__init_check_free_ptr:	; 0C284
	push ax
	mov ax, word ptr cs:[xios_mx_free_ptr]
	sub ax, word ptr cs:[xios_mx_alloc_ptr]
	cmp ax, word ptr cs:[xios_mx_mem_limit]
	pop ax
	jb fdc_dma_scroll_cmd__init_alloc_error
	add word ptr cs:[xios_mx_alloc_ptr], 10h
	mov bx, ax			; 0C29C
	mov di, bx			; 0C29E
	push cx
	mov cx, 8
	xor ax, ax			; 0C2A4
	push ds
	pop es
	rep stosw
	pop cx
	mov byte ptr [bx], 0FFh
	mov ax, word ptr cs:[xios_mx_mem_free]
	mov word ptr [bx + 0Ah], ax
	add word ptr cs:[xios_mx_mem_free], 40h
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov word ptr [bx + 0Ch], ax
	loop fdc_dma_scroll_cmd__init_check_free_ptr

fdc_dma_scroll_cmd__init_alloc_error:	; 0C2C4
	mov word ptr [bx + 0Ch], 0

fdc_dma_scroll_cmd__init_alloc_done:	; 0C2C9
	mov bx, offset fdc_dtabcb_drive_a
	sub byte ptr [bx + 2], cl
	mov al, byte ptr [bx + 2]
	xor ah, ah			; 0C2D2
	or ax, ax			; 0C2D4
	je fdc_dma_scroll_cmd__init_setup_sio_buffers
	mov di, offset boot_msg_data_buffers
	call boot_format_dec
	mov si, offset boot_msg_data_buffers
	call boot_print_str
	mov bx, offset fdc_dirbcb_drive_a
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov word ptr [bx], ax
	mov cl, 0

fdc_dma_scroll_cmd__init_alloc_next_dtabcb:	; 0C2EF
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	add ax, 410h
	cmp ax, word ptr cs:[xios_mx_free_ptr]
	ja fdc_dma_scroll_cmd__init_print_buffer_stats
	mov bx, word ptr cs:[xios_mx_alloc_ptr]
	add word ptr cs:[xios_mx_alloc_ptr], 10h
	mov byte ptr [bx], 0FFh
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov word ptr [bx + 0Ah], ax
	add word ptr cs:[xios_mx_alloc_ptr], 400h	; 0C312  add word [cs:0x5941], 0x400
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov word ptr [bx + 0Ch], ax
	inc cl
	jmp short fdc_dma_scroll_cmd__init_alloc_next_dtabcb

fdc_dma_scroll_cmd__init_print_buffer_stats:	; 0C324
	mov word ptr [bx + 0Ch], 0
	mov bx, offset fdc_dirbcb_drive_a
	mov byte ptr [bx + 2], cl
	mov al, cl			; 0C32F
	xor ah, ah			; 0C331
	mov di, offset boot_msg_dir_buffers
	call boot_format_dec
	mov si, offset boot_msg_dir_buffers
	call boot_print_str

fdc_dma_scroll_cmd__init_setup_sio_buffers:	; 0C33F
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov cl, 6
	shl ax, cl
	sub ax, word ptr 10h		; 0C347  2D 10 00
	mov word ptr cs:[sio_chan_a_ctrl_block], ax
	mov word ptr cs:[sio_chan_a_rx_buf_size], 100h	; 0C34E  mov word [cs:0x405a], 0x100
	mov word ptr cs:[sio_chan_a_tx_buf_size], 100h	; 0C355  mov word [cs:0x4060], 0x100
	sub ax, word ptr 1		; 0C35C  2D 01 00
	mov word ptr cs:[sio_chan_b_rx_buf_ptr], ax
	mov word ptr cs:[sio_chan_b_rx_buf_size], 10h	; 0C363  mov word [cs:0x4064], 0x10
	mov word ptr cs:[sio_chan_b_tx_buf_size], 10h	; 0C36A  mov word [cs:0x406a], 0x10
	push ax
	mov cl, 6
	shr ax, cl
	mov word ptr cs:[xios_mx_mem_avail], ax
	pop cx
	mov bx, 5Ah

fdc_dma_scroll_cmd__init_chain_sysdat_dtabs:	; 0C37E
	mov si, bx			; 0C37E
	mov bx, word ptr [bx]
	test bx, bx
	je fdc_dma_scroll_cmd__init_finish_sysdat
	mov ax, word ptr [bx + 2]
	add ax, word ptr [bx + 4]
	cmp ax, cx			; 0C38C
	jbe fdc_dma_scroll_cmd__init_chain_sysdat_dtabs
	mov ax, word ptr [bx + 2]
	sub cx, ax			; 0C393
	jbe fdc_dma_scroll_cmd__init_dtab_check_next
	mov word ptr [bx + 4], cx
	mov si, word ptr [bx]
	test si, si
	je fdc_dma_scroll_cmd__init_finish_sysdat
	mov word ptr [bx], 0
	mov bx, si			; 0C3A4
	jmp short fdc_dma_scroll_cmd__init_dtab_chain_entry

fdc_dma_scroll_cmd__init_dtab_check_next:	; 0C3A8
	mov word ptr [si], 0
	mov si, bx			; 0C3AC

fdc_dma_scroll_cmd__init_dtab_chain_entry:	; 0C3AE
	mov di, bx			; 0C3AE
	mov bx, word ptr [bx]
	test bx, bx
	jne fdc_dma_scroll_cmd__init_dtab_chain_entry
	mov ax, word ptr cs:[sysdat_mdul]
	mov word ptr cs:[sysdat_mdul], si
	mov word ptr [di], ax

fdc_dma_scroll_cmd__init_finish_sysdat:	; 0C3C1
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov bx, word ptr cs:[sysdat_endseg]
	mov cl, 6
	shr bx, cl
	sub ax, bx			; 0C3CE
	mov di, offset boot_msg_user_memory
	call boot_format_dec
	mov si, offset boot_msg_user_memory
	call boot_print_str
	xor ax, ax			; 0C3DC
	or ax, word ptr cs:[xios_boot_fpu_lan_flag]
	mov ax, 0A0h
	je fdc_dma_scroll_cmd__init_sysdat_done
	xor ax, ax			; 0C3E8
	mov es, ax
	mov di, 94h
	mov ax, offset diag_err_intercept_entry
	stosw
	mov ax, cs
	stosw
	mov word ptr cs:[sysdat_openvec], 0	; 0C3F6
	mov word ptr cs:[sysdat_int_vec], 0	; 0C3FD
	mov word ptr cs:[sysdat_abort_vec], 94h	; 0C404
	mov word ptr cs:[sysdat_err_intercept_seg], cs
	mov word ptr cs:[sysdat_err_intercept], offset diag_err_intercept_entry	; 0C410  mov word [cs:sysdat_err_intercept], 0x46c0
	mov si, offset boot_msg_crlf_fpu
	call boot_print_str
	mov ax, 80h

fdc_dma_scroll_cmd__init_sysdat_done:	; 0C420
	push ax
	mov bx, offset xios_autoconfig_table
	cmp byte ptr [bx + AUTOCONF_LAN_INSTALLED], 0FFh
	jne fdc_dma_scroll_cmd__init_banner_exit
	mov si, offset boot_msg_crlf_lan
	call boot_print_str

fdc_dma_scroll_cmd__init_banner_exit:	; 0C430
	mov dx, PORT_PCB_IMR
	mov ax, 41h
	out dx, ax
	pop ax
	mov dx, 2
	out dx, ax
	retf

xios_boot_fpu_lan_flag  dw 0000h	; 0C43D  FPU / LAN boot-flag (CS:589D)

boot_print_str:				; 0C43F
	xor dl, dl			; 0C43F

boot_print_str__loop:			; 0C441
	mov cl, byte ptr [si]
	test cl, cl
	je boot_print_str__done
	push dx
	push si
	call io_conout
	pop si
	pop dx
	inc si
	jmp short boot_print_str__loop

boot_print_str__done:			; 0C451
	ret

binary_to_bcd_byte:			; 0C452
	push dx
	push bx
	push cx
	xor dx, dx			; 0C455
	xor ah, ah			; 0C457
	mov bx, 0Ah
	idiv bx				; 0C45C
	mov cl, 4
	shl al, cl
	or al, dl			; 0C462
	pop cx
	pop bx
	pop dx
	ret

boot_format_dec:			; 0C468
	push cx
	push bx
	push dx
	push si
	push di
	mov si, 0

boot_format_dec__div_loop:		; 0C470
	sub dx, dx			; 0C470
	idiv word ptr cs:[si + xios_mx_div_table]	; 0C472
	mov bl, 30h
	add al, bl			; 0C479
	mov byte ptr [di], al
	inc si
	inc si
	inc di
	mov ax, dx			; 0C480
	cmp si, 0Ah
	jne boot_format_dec__div_loop
	mov cx, 5
	pop di

boot_format_dec__suppress_zeros:	; 0C48B
	cmp byte ptr [di], '0'
	jne boot_format_dec__done
	mov byte ptr [di], ' '
	inc di
	loop boot_format_dec__suppress_zeros

boot_format_dec__done:			; 0C496
	pop si
	pop dx
	pop bx
	pop cx
	ret
; CCP/M-86 Queue og Mutual Exclusion (MX) Deskriptorer
; Reference: DRI xios.a86 p. 93 (Miscellaneous Routines / RTM MX init)
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)




	db 64 dup (00h)
xios_mx_mem_free        dw 0000h	; Antal ledige bytes i XIOS dynamisk hukommelses-pulje
xios_mx_low_mem_reserve dw 0000h	; Antal bytes reserveret til lav-hukommelse (sættes ved boot)
xios_mx_mem_avail       dw 0000h	; Tilgængelig hukommelse udover reserve (mem_free - low_mem_reserve)
xios_mx_alloc_ptr:			; Start på XIOS dynamisk hukommelsesallokering (efter XIOS-data)
IF NUM_VIR_CONS EQ 4
	dw 6007h			; XIOS4: 0x6007 = 24583 (offset i 29440-byte XIOS4.CON)
ELSE
	dw 4F54h			; XIOS1: 0x4F54 = 20308 (offset i 25728-byte XIOS1.CON)
ENDIF
xios_mx_free_ptr        dw xios_mx_mem_free
xios_mx_div_table       dw 10000, 1000, 100, 10, 1	; Divisorer til decimal-output (5 × word)
xios_mx_mem_limit       db 00h, 00h	; Øvre grænse for hukommelsesallokering (segment-par, 0=ingen grænse)
xios_mx_sound_qcb:	RTM_MX_QCB "MXsound "
xios_mx_sound_msg:	RTM_MX_MSG "MXsound "
xios_mx_dma0_qcb:	RTM_MX_QCB "MXdma0  "
xios_mx_dma0_msg:	RTM_MX_MSG "MXdma0  "
xios_mx_dma1_qcb:	RTM_MX_QCB "MXdma1  "
xios_mx_dma1_msg:	RTM_MX_MSG "MXdma1  "
xios_qcb_link_req:	RTM_Q_QCB "link_req", 000Fh, 0001h
			dw xios_q_link_buf
xios_qcb_xmit_req:	RTM_Q_QCB "XMIT_REQ", 000Fh, 000Ah
			dw xios_q_xmit_buf
xios_q_link_buf         db 15 dup (0)	; Link-kø databuffer (15 bytes)
xios_q_xmit_buf         db 150 dup (0)	; Transmit-kø databuffer (150 bytes)
xios_mx_alt_qcb:	RTM_MX_QCB "MXalt   "
xios_mx_alt_msg:	RTM_MX_MSG "MXalt   "
xios_mx_cass_qcb:	RTM_MX_QCB "MXcass  "
xios_mx_cass_msg:	RTM_MX_MSG "MXcass  "
xios_cas_timeout_counter db 0FFh, 0FFh	; 0xFFFF: timeout deaktiveret ved init (max nedtæller)
xios_cas_buf_ptr        db 00h, 00h	; Pointer til bånd-databuffer
xios_cas_last_bit       db 00h, 00h, 00h	; Sidst læste bit-state (3 bytes: state, prev, cur)
xios_cas_byte_count     db 00h, 00h	; Antal bytes overført i akt. blok
xios_cas_block_num      db 00h, 00h	; Aktuel bloknummer på båndet
xios_cas_state          db 01h		; Båndtilstand: 1=klar/initialiseret

XIOS ENDS
END
