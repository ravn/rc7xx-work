; =============================================================================
; RC759 Piccoline XIOS v3.1 — Modul INIT udvidelse (6BD7h..7136h)
; =============================================================================

	mov al, byte ptr cs:[fdc_active_drive_fcr]
	mov dx, 00288h
	out dx, al
	mov dx, 00280h
	in al, dx
	cmp byte ptr cs:[(L_528D + 13h)], 002h
	jz L_6BEF
	mov dx, 00294h
	out dx, al
L_6BEF:
	mov bx, offset xios_autoconfig_table
	mov cl, byte ptr [BX+013h]
	mov bx, 00000h
L_6BF8:
	cmp cl, 000h
	jz L_6C08
	mov byte ptr cs:[BX+fdc_drive_unit_map], 001h
	inc bx
	dec cl
	jmp short L_6BF8
L_6C08:
	call ldisk_init
	mov bx, offset xios_autoconfig_table
	les di, dword ptr [BX]
	mov ax, es
	mov cl, 006h
	shl ax, cl
	mov cl, 00Ah
	shr di, cl
	add ax, di
	push ax
	mov cl, 006h
	shl ax, cl
	mov cs:[xios_mx_mem_avail], ax
	pop ax
	mov di, offset boot_msg_main_memory
	call boot_format_dec
	mov si, offset xios_boot_banner
	call boot_print_str
	mov ax, word ptr cs:[xios_cpu_mhz]
	mov di, offset boot_msg_mhz_cpu
	call boot_format_dec
	mov si, offset boot_msg_mhz_cpu
	call boot_print_str
	mov bx, offset xios_autoconfig_table
	mov al, byte ptr [BX+013h]
	xor ah, ah
	or al, al
	jz L_6C65
	cmp al, 001h
	jnz L_6C59
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [BX+001h], 000h
L_6C59:
	mov di, offset boot_msg_floppy_drives
	call boot_format_dec
	mov si, offset boot_msg_floppy_drives
	call boot_print_str
L_6C65:
	mov bx, offset xios_nvram_table
	mov al, byte ptr [BX+034h]
	mov cs:[0004Bh], al
	mov cs:[00050h], al
	mov word ptr cs:[fdc_dpb_m_param], 000FFh
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [BX+00Ch], 0C0h
	mov cx, 00010h
L_6C84:
	push cx
	dec cl
	mov dl, 000h
	call io_seldsk
	or bx, bx
	jz L_6CF8
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov word ptr [BX+00Ah], ax
	push bx
	mov bx, word ptr [BX+008h]
	mov ax, word ptr [BX+00Bh]
	and ax, 07FFFh
	pop bx
	jnz L_6CAB
	mov word ptr [BX+00Ah], 00000h
	jmp short L_6CBD
L_6CAB:
	push bx
	mov bx, word ptr [BX+008h]
	mov ax, word ptr [BX+007h]
	mov cl, 002h
	shr ax, cl
	inc ax
	add word ptr cs:[xios_mx_alloc_ptr], ax
	pop bx
L_6CBD:
	push bx
	mov bx, word ptr [BX+008h]
	mov ax, word ptr [BX+007h]
	inc ax
	mov cl, 002h
	shl ax, cl
	add ax, 003FFh
	mov cl, 004h
	shr ax, cl
	sub word ptr cs:[xios_mx_mem_avail], ax
	pop bx
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov word ptr [BX+012h], ax
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov word ptr [BX+00Ch], ax
	push bx
	mov bx, word ptr [BX+008h]
	mov ax, word ptr [BX+005h]
	pop bx
	mov cl, 003h
	shr ax, cl
	inc ax
	shl ax, 1
	add word ptr cs:[xios_mx_alloc_ptr], ax
L_6CF8:
	pop cx
	dec cx
	jz L_6CFF
	jmp near ptr L_6C84
L_6CFF:
	mov bx, offset xios_nvram_table
	mov al, byte ptr [BX+033h]
	test al, 001h
	jz L_6D57
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov bx, offset xios_nvram_table
	mov cl, byte ptr [BX+041h]
	shr cl, 1
	shr cl, 1
	shr cl, 1
	shr cl, 1
	mov dx, 00001h
	shl dx, cl
	sub ax, dx
	mov word ptr cs:[serial_cb], ax
	mov cl, 004h
	shl dx, cl
	mov word ptr cs:[(serial_cb + 2)], dx
	mov word ptr cs:[(serial_cb + 8)], dx
	mov cl, byte ptr [BX+041h]
	and cl, 00Fh
	mov dx, 00001h
	shl dx, cl
	sub ax, dx
	mov word ptr cs:[serial_cb + 0Ah], ax
	mov cl, 004h
	shl dx, cl
	mov word ptr cs:[(serial_cb + 0Ch)], dx
	mov word ptr cs:[(serial_cb + 12h)], dx
	mov cs:[xios_mx_mem_avail], ax
L_6D57:
	mov bx, offset xios_autoconfig_table
	mov dl, byte ptr cs:[(rtc_time_buf_seg + 2)]
	mov word ptr cs:[(xios_cpu_mhz + 2)], 00420h
	mov bx, offset xios_nvram_table
	mov cl, byte ptr [BX+01Ah]
	mov ch, 000h
	mov bx, word ptr cs:[00044h]
	mov ax, word ptr cs:[xios_mx_mem_avail]
	sub ax, bx
	sub ax, 01000h
	push cx
	mov cl, 006h
	shr ax, cl
	pop cx
L_6D82:
	cmp cx, ax
	jc L_6D89
	dec cx
	jmp short L_6D82
L_6D89:
	cmp cl, dl
	jc L_6D8F
	jmp short L_6D91
L_6D8F:
	mov cl, dl
L_6D91:
	push cx
	mov ax, cx
	mov cl, 006h
	shl ax, cl
	sub word ptr cs:[xios_mx_mem_avail], ax
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov cs:[xios_mx_mem_free], ax
	pop cx
	mov bx, offset fdc_dtabcb_drive_a
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov word ptr [BX], ax
	mov byte ptr [BX+002h], cl
	or cl, cl
	jz L_6DD6
L_6DB6:
	push ax
	mov ax, word ptr cs:[xios_mx_free_ptr]
	sub ax, word ptr cs:[xios_mx_alloc_ptr]
	cmp ax, word ptr cs:[(xios_cpu_mhz + 2)]
	pop ax
	jc L_6DD6
	add word ptr cs:[xios_mx_alloc_ptr], +010h
	mov bx, ax
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	loop L_6DB6
L_6DD6:
	mov bx, offset fdc_dtabcb_drive_a
	sub byte ptr [BX+002h], cl
	mov al, byte ptr [BX+002h]
	xor ah, ah
	or ax, ax
	jz L_6E3E
	mov di, offset boot_msg_data_buffers
	call boot_format_dec
	mov si, offset boot_msg_data_buffers
	call boot_print_str
	mov bx, offset fdc_dirbcb_drive_a
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov word ptr [BX], ax
	mov cl, 000h
L_6DFC:
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	add ax, 00410h
	cmp ax, word ptr cs:[xios_mx_free_ptr]
	ja L_6E28
	mov bx, word ptr cs:[xios_mx_alloc_ptr]
	add word ptr cs:[xios_mx_alloc_ptr], +010h
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	add word ptr cs:[xios_mx_alloc_ptr], 00400h
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	inc cl
	jmp short L_6DFC
L_6E28:
	mov bx, offset fdc_dirbcb_drive_a
	mov byte ptr [BX+002h], cl
	mov al, cl
	xor ah, ah
	mov di, offset boot_msg_dir_buffers
	call boot_format_dec
	mov si, offset boot_msg_dir_buffers
	call boot_print_str
L_6E3E:
	mov word ptr cs:[fdc_dpb_m_param], 00000h
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [BX+00Ch], 000h
	mov bx, offset xios_nvram_table
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov bl, byte ptr [BX+01Bh]
	mov bh, 000h
	mov cl, 003h
	rol bl, cl
	mov cl, 009h
	shl bx, cl
	sub ax, bx
	mov bx, word ptr cs:[00044h]
	add bx, 01000h
	cmp ax, bx
	ja L_6E78
	mov si, offset boot_msg_mdisk_low_mem
	call boot_print_str
	jmp near ptr L_6EC0
L_6E78:
	mov cs:[xios_mx_mem_avail], ax
	push es
	mov word ptr cs:[fdc_dma_buf_seg], ax
	mov bx, offset xios_nvram_table
	mov al, byte ptr [BX+01Bh]
	or al, al
	jz L_6EBF
	xor ah, ah
	mov cl, 003h
	rol al, cl
	mov cl, 003h
	shl ax, cl
	dec ax
	mov cs:[fdc_dpb_m_param], ax
	inc ax
	mov di, offset boot_msg_mdisk_kbytes
	call boot_format_dec
	mov si, offset boot_msg_mdisk_kbytes
	call boot_print_str
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [BX+00Ch], 0C0h
	mov ax, word ptr cs:[fdc_dma_buf_seg]
	mov es, ax
	xor di, di
	mov ax, 0E5E5h
	cld
	mov cx, 01000h
	rep stosw
L_6EBF:
	pop es
L_6EC0:
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov cx, ax
	mov bx, 0005Ah
L_6EC9:
	mov si, bx
	mov bx, word ptr [BX]
	test bx, bx
	jz L_6F0C
	mov ax, word ptr [BX+002h]
	add ax, word ptr [BX+004h]
	cmp ax, cx
	jbe L_6EC9
	mov ax, word ptr [BX+002h]
	sub cx, ax
	jbe L_6EF3
	mov word ptr [BX+004h], cx
	mov si, word ptr [BX]
	test si, si
	jz L_6F0C
	mov word ptr [BX], 00000h
	mov bx, si
	jmp short L_6EF9
L_6EF3:
	mov word ptr [SI], 00000h
	mov si, bx
L_6EF9:
	mov di, bx
	mov bx, word ptr [BX]
	test bx, bx
	jnz L_6EF9
	mov ax, word ptr cs:[00058h]
	mov word ptr cs:[00058h], si
	mov word ptr [DI], ax
L_6F0C:
	mov ax, word ptr cs:[xios_mx_mem_avail]
	sub ax, word ptr cs:[00044h]
	mov cl, 006h
	shr ax, cl
	mov di, offset boot_msg_user_memory
	call boot_format_dec
	mov si, offset boot_msg_user_memory
	call boot_print_str
	call ldisk_print_status
	mov bx, offset xios_nvram_table
	mov al, byte ptr [BX+033h]
	and al, 00Fh
	cmp al, 003h
	jz L_6F37
	jmp near ptr L_7051
L_6F37:
	mov si, offset boot_msg_v31_hardware + 50h
	call boot_print_str
	mov dx, 00338h
	mov al, 000h
	out dx, al
	xor cx, cx
	mov dx, 00332h
L_6F48:
	in al, dx
	mov ah, al
	and al, 00Fh
	call L_6F7A
	call L_6FAB
	inc cx
	mov al, ah
	push cx
	mov cl, 004h
	shr al, cl
	pop cx
	call L_6F7A
	call L_6FAB
	add dx, +002h
	inc cx
	cmp cx, +006h
	jc L_6F48
	mov al, 000h
	mov dx, 00338h
	out dx, al
	mov cx, 00000h
	call rtc_v31_joy_copy_vecs
	jmp near ptr L_7096
L_6F7A:
	cmp al, 000h
	jz L_6FAA
	cmp al, 004h
	ja L_6FAA
	push ax
	push cx
	push dx
	db 081h, 0E1h, 00Fh, 000h	; and     cx, 000f
	add cx, +030h
	mov byte ptr cs:[boot_msg_v31_hardware + 72h], cl
	mov si, offset boot_msg_v31_hardware + 69h
	push ax
	call boot_print_str
	pop ax
	xor ah, ah
	shl ax, 1
	mov si, ax
	mov si, word ptr cs:[SI+boot_msg_v31_hardware + 76h]
	call boot_print_str
	pop dx
	pop cx
	pop ax
L_6FAA:
	ret
L_6FAB:
	push ax
	push bx
	push cx
	push dx
	push es
	push cx
	mov bx, cx
	mov cl, 003h
	shl bx, cl
	mov di, offset rtc_v31_joy_vecs
	add di, bx
	mov bx, cs
	mov es, bx
	mov cl, al
	cld
	cmp cl, 001h
	mov ax, offset xios_v31_serial_isr_entry
	jnz L_6FD4
	mov ax, offset L_4BF9
	mov byte ptr cs:[rtc_v31_joy_vecs + 30h], 0FFh
L_6FD4:
	stosw
	mov ax, bx
	stosw
	cmp cl, 001h
	mov ax, offset xios_v31_serial_isr_entry
	jnz L_6FE3
	mov ax, offset L_4B23
L_6FE3:
	stosw
	mov ax, bx
	stosw
	pop ax
	cmp cl, 001h
	jnz L_7007
	push ax
	mov bx, offset xios_nvram_table
	mov dl, byte ptr [BX+033h]
	call L_701D
	pop ax
	mov ah, al
	mov cl, 003h
	shl ah, cl
	or al, ah
	mov dx, 00338h
	out dx, al
	call L_700D
L_7007:
	pop es
	pop dx
	pop cx
	pop bx
	pop ax
	ret
L_700D:
	mov dl, 005h
	call int28_fn_50_isbx_reset
	mov bx, serial_cb
	mov dx, 00302h
	in al, dx
	mov byte ptr [BX+01Eh], al
	ret
L_701D:
	cmp dl, 010h
	jl L_7043
	mov cl, 004h
	shr dl, cl
	dec dl
	shl dl, 1
	mov al, dl
	add al, 030h
	mov byte ptr cs:[boot_msg_v31_hardware + 1Eh], al
	mov byte ptr cs:[00C12h], 009h
	mov byte ptr cs:[00049h], 009h
	call L_4EF0
	stc
	ret
L_7043:
	mov byte ptr cs:[00C12h], 008h
	mov byte ptr cs:[00049h], 008h
	clc
	ret
L_7051:
	mov bx, offset xios_nvram_table
	mov al, byte ptr [BX+033h]
	mov dl, al
	and al, 00Fh
	cmp al, 001h
	jnz L_7079
	call L_701D
	pushf
	call L_700D
	popf
	jnc L_7071
	mov si, offset (boot_msg_v31_hardware)
	call boot_print_str
	jmp short L_7096
L_7071:
	mov si, offset (boot_msg_v31_hardware + 22h)
	call boot_print_str
	jmp short L_7096
L_7079:
	cld
	push es
	xor ax, ax
	mov es, ax
	mov bx, cs
	mov ax, offset xios_v31_serial_isr_entry
	mov di, 00034h
	stosw
	mov ax, bx
	stosw
	mov ax, offset xios_v31_serial_isr_entry
	mov di, 0003Ch
	stosw
	mov ax, bx
	stosw
	pop es
L_7096:
	mov bx, offset xios_nvram_table
	mov byte ptr [BX+020h], 000h
	mov byte ptr [BX+021h], 000h
	mov byte ptr [BX+02Ah], 000h
	mov bx, offset xios_nvram_table
	mov al, byte ptr [BX+04Dh]
	cmp al, 001h
	mov ax, 000A0h
	jnz L_710B
	db 90h, 0DBh, 0E3h				; fninit
	xor ax, ax
	mov word ptr cs:[L_711E], ax
	wait
	db 2Eh, 0D9h, 3Eh
	dw offset L_711E				; fstcw word ptr cs:[L_711E]
	mov ax, 03FFh
	cmp ax, word ptr cs:[L_711E]
	xor ax, ax
	mov es, ax
	mov di, 00094h
	mov ax, offset xios_v31_int94_stub
	stosw
	mov ax, cs
	stosw
	mov di, 000C4h
	mov ax, offset xios_fpu_err_isr
	stosw
	mov ax, cs
	stosw
	mov word ptr cs:[0008Ch], 00000h
	mov word ptr cs:[000A2h], 00000h
	mov word ptr cs:[000A0h], 000C4h
	mov word ptr cs:[000A6h], cs
	mov word ptr cs:[000A4h], offset xios_fpu_err_isr
	mov si, offset boot_msg_crlf_fpu
	call boot_print_str
	mov ax, 00080h
L_710B:
	push ax
	mov bx, offset xios_autoconfig_table
	cmp byte ptr [BX+00Dh], 0FFh
	jnz L_711B
	mov si, offset boot_msg_crlf_lan
	call boot_print_str
L_711B:
	jmp near ptr init_v31_bcb_setup
L_711E	dw 0
L_7120	dw 0
L_7122	dw 0
boot_print_str:
	xor dl, dl
boot_print_str_loop:
	mov cl, [si]
	test cl, cl
	jz boot_print_str_done
	push dx
	push si
	call io_conout
	pop si
	pop dx
	inc si
	jmp short boot_print_str_loop
boot_print_str_done:
	ret
