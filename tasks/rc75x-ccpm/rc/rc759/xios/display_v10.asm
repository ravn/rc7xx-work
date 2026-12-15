; =============================================================================
; RC759 Piccoline XIOS (v1.0) — Skærm-, tastatur- og grafikdriver (v1.0)
; =============================================================================

; -----------------------------------------------------------------------------
; Tastatur-ISR: læser scancode fra port 20h, håndterer modifier/CapsLock/Alt-præfiks og vækker RTM-flag 5.
; -----------------------------------------------------------------------------
kbd_irq_handler:
	mov word ptr cs:[kbd_saved_ss], ss
	mov word ptr cs:[kbd_saved_sp], sp
	push cs
	pop ss
	mov sp, offset kbd_saved_sp
	push ds
	push es
	pusha
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	cmp word ptr cs:[crt_blank_countdown], 0000h
	jne kbd_irq_handler__screen_active
	call crt_unblank_screen
kbd_irq_handler__screen_active:
	push ds
	pop es
	in al, PORT_KBD_DATA
	mov byte ptr cs:[kbd_raw_scancode], al
	cmp byte ptr cs:[kbd_wait_any_key_flag], 0FFh
	jne kbd_irq_handler__check_alt_prefix
	test al, 80h
	jne kbd_irq_handler__check_scancode_valid
	mov byte ptr cs:[kbd_wait_any_key_flag], 00h
	mov dx, 0013h
	call rtm_set_flag
	jmp near ptr kbd_irq_handler__exit
kbd_irq_handler__check_alt_prefix:
	cmp byte ptr cs:[kbd_alt_release_flag], 0FFh
	jne kbd_irq_handler__check_e3
	mov byte ptr cs:[kbd_alt_release_flag], 00h
	mov byte ptr cs:[kbd_char_buffer_hi], 00h
	jmp near ptr kbd_irq_handler__store_char
kbd_irq_handler__check_e3:
	cmp al, 0E3h
	jne kbd_irq_handler__check_diag_keys
	mov byte ptr cs:[kbd_alt_release_flag], 0FFh
	mov byte ptr cs:[kbd_char_buffer_hi], 00h
	mov al, 0FFh
	jmp near ptr kbd_irq_handler__store_char
kbd_irq_handler__check_diag_keys:
	cmp al, 0Eh
	jne kbd_irq_handler__check_scancode_valid
	test byte ptr cs:[kbd_shift_state], 02h
	je kbd_irq_handler__check_scancode_valid
	test byte ptr cs:[kbd_shift_state], 10h
	je kbd_irq_handler__check_scancode_valid
	mov bx, offset crt_82730_cb_status
	jmp near ptr diag_reset_jmp
	db 0CCh, 0E9h, 80h, 00h
kbd_irq_handler__check_scancode_valid:
	and al, 7Fh
	cmp al, 62h
	jle kbd_irq_handler__check_special_keys
	jmp near ptr kbd_irq_handler__exit
kbd_irq_handler__check_special_keys:
	mov cx, 0005h
	mov ah, 02h
	mov bx, offset kbd_special_keys_table
kbd_irq_handler__special_keys_loop:
	cmp al, byte ptr [bx]
	jne kbd_irq_handler__next_special_key
	jmp near ptr kbd_irq_handler__handle_special_modifier
kbd_irq_handler__next_special_key:
	shl ah, 1
	inc bx
	loop kbd_irq_handler__special_keys_loop
	mov al, byte ptr cs:[kbd_raw_scancode]
	or al, al
	jns kbd_irq_handler__translate_normal_key
	jmp near ptr kbd_irq_handler__exit
kbd_irq_handler__translate_normal_key:
	mov bx, offset kbd_ctrl_translate_table
	test byte ptr cs:[kbd_shift_state], 02h
	jne kbd_irq_handler__do_translate
	mov bx, offset kbd_shift_translate_table
	test byte ptr cs:[kbd_shift_state], 0Ch
	jne kbd_irq_handler__do_translate
	mov bx, offset kbd_translate_table
kbd_irq_handler__do_translate:
	xlat
	cmp al, 0FFh
	je kbd_irq_handler__exit
	cbw
	mov byte ptr cs:[kbd_char_buffer_hi], ah
	and al, 7Fh
	or ah, ah
	jne kbd_irq_handler__store_char
	test byte ptr cs:[kbd_lock_state], 20h
	je kbd_irq_handler__check_alt_modifier
	cmp al, 7Eh
	ja kbd_irq_handler__check_alt_modifier
	cmp al, 61h
	jae kbd_irq_handler__toggle_caps_case
	cmp al, 5Eh
	ja kbd_irq_handler__check_alt_modifier
	cmp al, 41h
	jb kbd_irq_handler__check_alt_modifier
kbd_irq_handler__toggle_caps_case:
	xor al, 20h
kbd_irq_handler__check_alt_modifier:
	test byte ptr cs:[kbd_shift_state], 10h
	je kbd_irq_handler__store_char
	or al, 80h
kbd_irq_handler__store_char:
	mov byte ptr cs:[kbd_char_buffer], al
	mov dx, 0005h
	call rtm_set_flag
kbd_irq_handler__exit:
	mov dx, PORT_PCB_EOI
	mov ax, 8000h
	out dx, ax
	mov al, 20h
	out PORT_PIC_CMD, al
	popa
	pop es
	pop ds
	mov ss, word ptr cs:[kbd_saved_ss]
	mov sp, word ptr cs:[kbd_saved_sp]
	jmp dword ptr cs:[0038h]
kbd_irq_handler__handle_special_modifier:
	cmp al, 28h
	je kbd_irq_handler__handle_caps_lock
	test byte ptr cs:[kbd_raw_scancode], 80h
	je kbd_irq_handler__set_shift_modifier
	not ah
	and byte ptr cs:[kbd_shift_state], ah
	jmp short kbd_irq_handler__done_modifier
kbd_irq_handler__set_shift_modifier:
	or byte ptr cs:[kbd_shift_state], ah
	jmp short kbd_irq_handler__done_modifier
kbd_irq_handler__handle_caps_lock:
	test byte ptr cs:[kbd_raw_scancode], 80h
	jne kbd_irq_handler__done_modifier
	xor byte ptr cs:[kbd_lock_state], ah
	call io_statline_clear
kbd_irq_handler__done_modifier:
	jmp short kbd_irq_handler__exit
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh
kbd_irq_stack_pad:
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
kbd_saved_sp:
	db 00h, 00h
kbd_saved_ss:
	db 00h, 00h
kbd_char_buffer:
	db 00h
kbd_char_buffer_hi:
	db 00h
kbd_raw_scancode:
	db 00h
kbd_shift_state:
	db 00h
kbd_lock_state:
	db 00h
kbd_wait_any_key_flag:
	db 00h
kbd_alt_release_flag:
	db 00h
kbd_special_keys_table:
	db 1Dh, 36h, 2Ah, 37h, 28h

; -----------------------------------------------------------------------------
; Scancode-oversættelsestabeller (normal, Shift og Ctrl) til dansk RC759-tastatur.
; -----------------------------------------------------------------------------
kbd_translate_table:
	db 0FFh, 09h
	db '1234567890-`'
	db 08h, 1Bh
	db 'qwertyuiop{}'
	db 0Dh, 0FFh
	db 'asdfghjkl;'
	db 0FFh, 3Ah, 0FFh
	db '|zxcvbnm,./'
	db 0FFh, 0FFh, 7Eh, 20h, 0FFh, 80h, 81h, 82h
	db 83h, 84h, 85h, 86h, 87h, 88h, 89h, 8Ah
	db 8Bh, 97h, 8Eh, 8Fh, 93h, 94h, 0FFh, 90h
	db 92h, 8Dh, 95h, 8Ch, 98h
	db '789-+456,'
	db 09h, 31h, 32h, 33h, 0Dh, 30h, 2Eh
kbd_shift_translate_table:
	db 0FFh, 0Ch
	db '!"#$%&'
	db 27h
	db '()_=@'
	db 08h, 1Bh
	db 'QWERTYUIOP[]'
	db 0Dh, 0FFh
	db 'ASDFGHJKL+'
	db 0FFh, 2Ah, 0FFh
	db '\ZXCVBNM<>?'
	db 0FFh, 0FFh, 5Eh, 20h, 0FFh, 80h, 81h, 82h
	db 83h, 84h, 85h, 86h, 87h, 88h, 89h, 8Ah
	db 8Bh, 97h, 8Eh, 8Fh, 93h, 94h, 0FFh, 90h
	db 92h, 8Dh, 95h, 8Ch, 98h
	db '789-+456,'
	db 09h, 31h, 32h, 33h, 0Dh, 30h, 2Eh
kbd_ctrl_translate_table:
	db 0FFh, 09h, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
	db 0FFh, 0FFh, 0FFh, 1Fh, 0FFh, 00h, 7Fh, 1Bh
	db 11h, 17h, 05h, 12h, 14h, 19h, 15h, 09h
	db 0Fh, 10h, 1Bh, 1Dh, 0Dh, 0FFh, 01h, 13h
	db 04h, 06h, 07h, 08h, 0Ah, 0Bh, 0Ch, 0FFh
	db 0FFh, 0FFh, 0FFh, 1Ch, 1Ah, 18h, 03h, 16h
	db 02h, 0Eh, 0Dh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
	db 1Eh, 20h, 0FDh, 80h, 81h, 82h, 83h, 84h
	db 85h, 86h, 87h, 88h, 89h, 8Ah, 8Bh, 97h
	db 0FEh, 0FFh, 0FFh, 0FFh, 0FFh, 90h, 92h, 8Dh
	db 95h, 8Ch, 98h, 0F7h, 0F8h, 0F9h, 0FFh, 0FFh
	db 0F4h, 0F5h, 0F6h, 0FFh, 09h, 0F1h, 0F2h, 0F3h
	db 0Dh, 0F0h, 0FFh

; -----------------------------------------------------------------------------
; 82730 CRT VSYNC/IRST-afbrydelsesrutine: nulstiller IRST, sender CA, driver timer-divider og vækker system-tick flag 1.
; -----------------------------------------------------------------------------
crt_irq_handler:
	mov word ptr cs:[crt_saved_ss], ss
	mov word ptr cs:[crt_saved_sp], sp
	push cs
	pop ss
	mov sp, offset crt_saved_ss
	push ds
	push es
	pusha
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	cld
	mov dx, PORT_CRT_RESET
	out dx, ax
	mov dx, PORT_CRT_CA
	out dx, ax
	inc byte ptr cs:[crt_vsync_counter]
	cmp byte ptr cs:[crt_timer_flag], 00h
	je crt_irq_handler__check_system_tick
	mov dx, 0FF5Eh
	cmp byte ptr cs:[crt_timer_divider], 00h
	jne crt_irq_handler__dec_timer_divider
	mov byte ptr cs:[crt_timer_divider], 08h
	mov ax, 0C003h
	out dx, ax
crt_irq_handler__dec_timer_divider:
	dec byte ptr cs:[crt_timer_divider]
	jne crt_irq_handler__check_system_tick
	mov ax, 0C002h
	out dx, ax
	dec byte ptr cs:[crt_timer_flag]
crt_irq_handler__check_system_tick:
	cmp byte ptr cs:[xt_tick], 00h
	je crt_irq_handler__eoi_exit
	mov dx, 0001h
	call rtm_set_flag
crt_irq_handler__eoi_exit:
	mov al, 20h
	out PORT_PIC_CMD, al
	mov dx, PORT_PCB_EOI
	mov ax, 8000h
	out dx, ax
	popa
	pop es
	pop ds
	mov ss, word ptr cs:[crt_saved_ss]
	mov sp, word ptr cs:[crt_saved_sp]
	jmp dword ptr cs:[0038h]
crt_timer_flag:
	db 00h
crt_timer_divider:
	db 00h
crt_vsync_counter:
	db 00h, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh, 0CCh
	db 0CCh
crt_saved_ss:
	db 00h, 00h
crt_saved_sp:
	db 00h, 00h

; -----------------------------------------------------------------------------
; Beregner pointer SI til funktionstast-streng (20 bytes pr. post) i CCB's funktionstasttabel.
; -----------------------------------------------------------------------------
fkey_get_str_ptr:
	push ax
	mov si, word ptr [bx + 41h]
	mov dl, 14h
	mul dl
	add si, ax
	pop ax
	ret
int28_fn_15_reserved:
	call get_cur_process_ccb
	mov bx, word ptr [bx + 41h]
	push ds
	pop es
	ret
io_const:
	jmp near ptr sio_check_rx_status

; -----------------------------------------------------------------------------
; DRI XIOS fn 1 (IO_CONIN): læser tast fra aktiv konsol, tolker skærmtrimning ('}'), skærmdump ('~') og funktionstaster.
; -----------------------------------------------------------------------------
io_conin:
	cmp dl, 04h
	jb io_conin__valid_con
	jmp near ptr sio_auxin_read_char
io_conin__valid_con:
	mov bx, word ptr cs:[crt_cur_ccb_ptr]
	test byte ptr [bx + 3Fh], 10h
	jne io_conin__read_fkey_char
io_conin__wait_key:
	push bx
	mov dx, 0005h
	call rtm_timer_wait
	pop bx
	mov ax, word ptr cs:[kbd_char_buffer]
	test ah, ah
	je io_conin__ret
	cmp al, 7Eh
	ja io_conin
	je vmenu_display_menu_entry
	cmp al, 7Dh
	jne io_conin__check_con_switch
	jmp near ptr screen_dump_to_printer
io_conin__check_con_switch:
	cmp al, 70h
	jb io_conin__check_charconv
	and al, 0Fh
io_conin__ret:
	ret
io_conin__check_charconv:
	test byte ptr [bx + 3Fh], 40h
	je io_conin__get_fkey_def
	xor ah, ah
	add al, 0C9h
	jmp short io_conin__ret
io_conin__get_fkey_def:
	call fkey_get_str_ptr
	mov word ptr [bx + 43h], si
	or byte ptr [bx + 3Fh], 10h
io_conin__read_fkey_char:
	mov si, word ptr [bx + 43h]
	mov al, byte ptr [si]
	inc si
	mov word ptr [bx + 43h], si
	xor ah, ah
	or al, al
	jne io_conin__ret
	and byte ptr [bx + 3Fh], 0EFh
	jmp short io_conin__wait_key

; -----------------------------------------------------------------------------
; Skærmtrimningsmenu ('}'-tast): viser og redigerer markørblink, markørhøjde, blød rulning og skærmblankning på statuslinjen.
; -----------------------------------------------------------------------------
vmenu_display_menu_entry:
	mov al, 0FFh
	xchg byte ptr cs:[io_statline_lock_flag], al
	cmp al, 0FFh
	je vmenu_display_menu_entry
	mov bp, es
	push cx
	push ds
	pop es
	mov si, offset vmenu_title_and_strings
	mov cx, 0014h
	mov di, offset vmenu_line_render_buffer
	call vmenu_render_string
	mov ax, 7020h
	mov cx, 003Ch
	rep stosw
vmenu_display_menu_entry__restart_items:
	mov si, offset vmenu_item_table
vmenu_display_menu_entry__next_item:
	lodsw
	mov di, ax
	or ax, ax
	je vmenu_display_menu_entry__restart_items
	push si
	push di
	mov si, word ptr [di - 04h]
	mov di, offset vmenu_line_render_buf_mid
	mov cx, 000Eh
	call vmenu_render_string
	pop di
	pop si
	mov bx, word ptr [di - 06h]
	mov bl, byte ptr [bx]
	xor bh, bh
	shl bx, 1
	jmp short vmenu_display_menu_entry__show_value
vmenu_display_menu_entry__wrap_value_zero:
	xor bx, bx
vmenu_display_menu_entry__show_value:
	mov ax, word ptr [bx + di]
	or ax, ax
	je vmenu_display_menu_entry__wrap_value_zero
	push si
	push di
	mov si, ax
	mov di, offset vmenu_line_render_buf_end
	mov cx, 0004h
	call vmenu_render_string
	mov dx, 0005h
	push bx
	mov es, bp
	call rtm_timer_wait
	mov bp, es
	push ds
	pop es
	pop bx
	pop di
	pop si
	mov ax, word ptr cs:[kbd_char_buffer]
	cmp ax, 0FF7Eh
	je vmenu_display_menu_entry__apply_item_and_exit
	db 3Dh, 0Dh, 00h			; cmp ax, 0xd
	je vmenu_display_menu_entry__apply_item_next
	db 3Dh, 20h, 00h			; cmp ax, 0x20
	jne vmenu_display_menu_entry__show_value
	inc bx
	inc bx
	jmp near ptr vmenu_display_menu_entry__show_value
vmenu_display_menu_entry__apply_item_next:
	call vmenu_exec_action
	jmp near ptr vmenu_display_menu_entry__next_item
vmenu_display_menu_entry__apply_item_and_exit:
	call vmenu_exec_action
	mov byte ptr cs:[io_statline_lock_flag], 00h
	mov es, bp
	call io_statline_clear
	pop cx
	jmp near ptr io_conin
vmenu_exec_action:
	shr bx, 1
	mov ax, bx
	mov bx, word ptr [di - 06h]
	mov byte ptr [bx], al
	push si
	call word ptr [di - 02h]
	pop si
	ret
vmenu_render_string:
	mov ah, 70h
	lodsb
	stosw
	loop vmenu_render_string
	ret
	db 2Eh, 0A2h, 0FEh, 5Dh, 0EBh, 0Bh, 0B3h, 0Ah
	db 0B7h, 09h, 2Ah, 0F8h, 2Eh, 89h, 1Eh, 0E8h
	db 5Dh, 0B4h, 04h, 0E9h, 67h, 10h, 2Eh, 0A2h
	db 0F0h, 24h, 0C3h, 32h, 0E4h, 2Eh, 0A3h, 0CBh
	db 13h, 8Bh, 0D8h, 0B1h, 04h, 0D3h, 0E3h, 2Bh
	db 0D8h, 0B1h, 02h, 0D3h, 0E3h, 2Eh, 89h, 1Eh
	db 5Ah, 23h, 2Eh, 89h, 1Eh, 5Ch, 23h, 0C3h
vmenu_item_table:
	db 35h, 13h, 29h, 13h, 51h, 13h, 5Dh, 13h
	db 00h, 00h, 0F2h, 24h, 93h, 13h, 0E1h, 12h
	db 0CDh, 13h, 0D1h, 13h, 00h, 00h, 0F1h, 24h
	db 0A1h, 13h, 0E7h, 12h, 0D5h, 13h, 0D9h, 13h
	db 0DDh, 13h, 0E1h, 13h, 0E5h, 13h, 0E9h, 13h
	db 0EDh, 13h, 0F1h, 13h, 0F5h, 13h, 0F9h, 13h
	db 00h, 00h, 0F0h, 24h, 0AFh, 13h, 0F7h, 12h
	db 0CDh, 13h, 0D1h, 13h, 00h, 00h, 0CBh, 13h
	db 0BDh, 13h, 0FCh, 12h, 0CDh, 13h, 0D5h, 13h
	db 0D9h, 13h, 0DDh, 13h, 0E1h, 13h, 0E5h, 13h
	db 0E9h, 13h, 0EDh, 13h, 0F1h, 13h, 0F5h, 13h
	db 0F9h, 13h, 0FDh, 13h, 01h, 14h, 05h, 14h
	db 09h, 14h, 0Dh, 14h, 00h, 00h
vmenu_title_and_strings:
	db 20h, 0FFh
	db '759 SK[RMTRIMNING Mark|r Blink  Mark|r H|jde  Bl|d Rulning  Sluk Sk{rm    '
	db 0Fh, 00h
	db 'NEJ JA  1   2   3   4   5   6   7   8   9   10  11  12  13  14  15  '

; -----------------------------------------------------------------------------
; Udskriver alle 24 skærmlinjer og statuslinjen til lokal printer ('~'-tast) efter tjek af printerstatus.
; -----------------------------------------------------------------------------
screen_dump_to_printer:
	test byte ptr [bx + 3Fh], 20h
	je screen_dump_to_printer__check_printer_status
	jmp near ptr io_conin__valid_con
screen_dump_to_printer__check_printer_status:
	mov bx, word ptr cs:[crt_cur_dri_ccb_ptr]
	mov si, word ptr [bx]
	mov dl, byte ptr [si + 24h]
	push dx
	mov cl, 0A0h
	call xios_rtm_svc_call
	mov cl, 0A1h
	call xios_rtm_svc_call
	pop dx
	mov si, offset boot_msg_printer_reserved
	or ax, ax
	jne screen_dump_to_printer__show_error_msg
	push dx
	call io_list
	pop dx
	mov si, offset boot_msg_printer_not_ready
	or al, al
	je screen_dump_to_printer__show_error_msg
	mov cl, 0Ch
	call printer_out_char
	mov bx, word ptr cs:[crt_cur_ccb_ptr]
	mov cx, 0018h
screen_dump_to_printer__print_row_loop:
	mov si, word ptr [bx]
	push bx
	push cx
	push ds
	mov ds, word ptr cs:[crt_vram_text_seg]
	call printer_print_line
	pop ds
	pop cx
	pop bx
	inc bx
	inc bx
	loop screen_dump_to_printer__print_row_loop
	mov si, offset vmenu_line_render_buffer
	call printer_print_line
	mov cl, 9Fh
	call xios_rtm_svc_call
	jmp near ptr io_conin__valid_con
screen_dump_to_printer__show_error_msg:
	call io_statline_prompt_key
	mov cl, 9Fh
	call xios_rtm_svc_call
	jmp near ptr io_conin__valid_con
printer_print_line:
	mov cx, 0051h
	mov bx, si
	add bx, 00A0h
printer_print_line__find_trailing_spaces:
	dec cx
	je printer_print_line__send_cr_lf
	dec bx
	dec bx
	cmp byte ptr [bx], 20h
	je printer_print_line__find_trailing_spaces
printer_print_line__output_line_chars:
	lodsw
	push cx
	push si
	mov cl, al
	call printer_out_char
	pop si
	pop cx
	loop printer_print_line__output_line_chars
printer_print_line__send_cr_lf:
	mov cl, 0Dh
	call printer_out_char
	mov cl, 0Ah
	call printer_out_char
	ret
printer_out_char:
	test cl, 80h
	je printer_out_char__do_output_char
	cmp dl, 01h
	je printer_out_char__filter_special_char
	mov bx, offset xios_nvram_table
	test byte ptr cs:[bx + 1Ch], cl
	je printer_out_char__do_output_char
printer_out_char__filter_special_char:
	mov cl, 20h
printer_out_char__do_output_char:
	push dx
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	call io_listst
	pop ds
	pop dx
	ret

; -----------------------------------------------------------------------------
; DRI XIOS fn 2 (IO_CONOUT): sender tegn CL til virtuel konsol DL's tegn-/ESC-sekvenshandler.
; -----------------------------------------------------------------------------
io_conout:
	cmp dl, 04h
	jb io_conout__valid_con
	jmp near ptr sio_auxout_write_char
io_conout__valid_con:
	push es
	mov bp, es
	xor dh, dh
	mov bx, dx
	shl bx, 1
	mov bx, word ptr cs:[bx + crt_ccb_ptr_table]
	mov es, word ptr cs:[crt_vram_text_seg]
	call word ptr [bx + 32h]
	mov ax, word ptr cs:[crt_blank_timeout_sec]
	mov word ptr cs:[crt_blank_countdown], ax
	pop es
	ret
	db 80h, 0F9h, 20h, 73h, 59h, 80h, 0F9h, 00h
	db 75h, 01h, 0C3h, 80h, 0F9h, 0Dh, 75h, 03h
	db 0E9h, 77h, 03h, 80h, 0F9h, 0Ah, 75h, 15h
	db 0F6h, 47h, 3Fh, 20h, 75h, 06h, 0E8h, 3Fh
	db 03h, 0E9h, 6Bh, 03h, 0E8h, 50h, 07h, 0E8h
	db 36h, 03h, 0E9h, 86h, 07h, 80h, 0F9h, 08h
	db 75h, 16h, 0FFh, 4Fh, 3Ah, 79h, 0Eh, 8Bh
	db 47h, 34h, 89h, 47h, 3Ah, 0FFh, 4Fh, 38h
	db 79h, 03h, 0E9h, 40h, 03h, 0E9h, 47h, 03h
	db 80h, 0F9h, 1Bh, 75h, 06h, 0C7h, 47h, 32h
	db 0A9h, 15h, 0C3h, 80h, 0F9h, 07h, 75h, 06h
	db 2Eh, 0FEh, 06h, 5Ch, 11h, 0C3h, 0F6h, 47h
	db 3Fh, 20h, 75h, 0Fh, 8Bh, 7Fh, 36h, 8Ah
	db 6Fh, 3Eh, 26h, 89h, 0Dh, 0E8h, 12h, 00h
	db 0E9h, 36h, 03h, 8Bh, 47h, 38h, 8Bh, 57h
	db 3Ah, 0E8h, 61h, 06h, 0E8h, 03h, 00h, 0E9h
	db 31h, 07h, 83h, 47h, 36h, 02h, 8Bh
	db 'G:@;G4v'
	db 1Ah, 83h, 6Fh, 36h, 02h, 48h, 0F6h, 47h
	db 3Fh, 02h, 75h, 0Fh, 0E8h, 0C3h, 02h, 8Bh
	db 77h, 38h, 0D1h, 0E6h, 8Bh, 30h, 89h, 77h
	db 36h, 33h, 0C0h, 89h, 47h, 3Ah, 0C3h
crt_esc_dispatch_reset:
	db 0E8h, 0A0h, 0Dh, 0C7h, 47h, 32h, 0F1h, 14h
	db 0E9h, 48h, 0FFh, 0C7h, 47h, 32h, 0F1h, 14h
	db 0BFh, 12h, 16h, 8Ah, 0C1h, 0E8h, 0D6h, 07h
	db 0BDh, 17h, 9Eh, 17h, 90h, 17h, 8Bh, 17h
	db 86h, 17h, 7Bh, 17h, 74h, 17h, 0B2h, 17h
	db 0ACh, 17h, 54h, 17h, 6Fh, 17h, 6Ah, 17h
	db 5Ch, 17h, 58h, 17h, 4Bh, 17h, 46h, 17h
	db 41h, 17h, 3Ch, 17h, 0E4h, 16h, 0F9h, 16h
	db 0ECh, 16h, 2Ch, 17h, 1Eh, 17h, 14h, 17h
	db 50h, 17h, 37h, 17h, 32h, 17h, 0F9h, 16h
	db 0ECh, 16h, 0D8h, 16h, 0D2h, 16h, 0D2h, 16h
	db 0D2h, 16h, 0CDh, 16h, 0C8h, 16h, 0A3h, 16h
	db 94h, 16h, 85h, 16h, 7Ch, 16h, 6Dh, 16h
	db 6Ah, 16h, 5Eh, 16h, 5Bh, 16h, 52h, 16h
	db 43h, 16h, 40h, 16h
	db '-HCDBAEJKLMNPQabcdefghijklmnopqstruvwzY:<>'
	db 0FBh, 0FCh, 0FDh, 0FEh, 0E9h, 33h, 02h, 8Bh
	db 'W:;W4t'
	db 1Ch, 42h, 89h, 57h, 3Ah, 0E9h, 2Eh, 02h
	db 0FFh, 4Fh, 3Ah, 79h, 10h, 0FFh, 47h, 3Ah
	db 0C3h, 0E9h, 09h, 02h, 0FFh, 4Fh, 38h, 79h
	db 04h, 0FFh, 47h, 38h, 0C3h, 0E9h, 16h, 02h
crt_esc_E_cls:
	call crt_cursor_home
	mov si, word ptr [bx + 38h]
	inc si
	cmp si, 0018h
	je crt_esc_E_cls__clear_first_line
	mov dx, 0018h
	call crt_clear_line_range
crt_esc_E_cls__clear_first_line:
	mov cx, word ptr [bx + 34h]
	mov dx, word ptr [bx + 3Ah]
	jmp near ptr crt_erase_line_span
	db 0E8h, 0E0h, 05h, 8Bh, 77h, 38h, 0E8h, 0C7h
	db 02h, 0E8h, 0FDh, 0FEh, 0E9h, 18h, 02h, 0E8h
	db 0D1h, 05h, 8Bh, 77h, 38h, 0E8h, 8Eh, 02h
	db 0E8h, 0EEh, 0FEh, 0E9h, 09h, 02h, 0F6h, 47h
	db 3Fh, 20h, 74h, 01h, 0C3h, 8Bh, 77h, 36h
	db 8Bh, 0FEh, 46h, 46h, 8Bh, 4Fh, 34h, 8Bh
	db 57h, 3Ah, 2Bh, 0CAh, 8Ah, 67h, 3Eh, 1Eh
	db 8Ch, 0C2h, 8Eh, 0DAh, 0F3h, 0A5h, 0B0h, 20h
	db 0ABh, 1Fh, 0C3h, 80h, 4Fh, 3Eh, 01h, 0C3h
	db 80h, 67h, 3Eh, 0FEh, 0C3h, 0C7h, 47h, 32h
	db 0B8h, 17h, 0C3h, 33h, 0F6h, 8Bh, 57h, 38h
	db 0Bh, 0D2h, 74h, 03h, 0E8h, 3Ah, 02h, 33h
	db 0D2h, 8Bh, 4Fh, 3Ah, 0E9h, 0C9h, 01h, 0F6h
	db 47h, 3Fh, 04h, 74h, 21h, 80h, 67h, 3Fh
	db 0FBh, 0E9h, 0B3h, 01h, 0F6h, 47h, 3Fh, 04h
	db 75h, 14h, 0E8h, 66h, 05h, 80h, 4Fh, 3Fh
	db 04h, 0F6h, 47h, 3Fh, 08h, 75h, 07h, 2Eh
	db 0C7h, 06h, 0CAh, 5Dh, 0FFh, 0FFh, 0C3h, 8Ah
	db 47h, 3Ah, 8Ah, 67h, 38h, 89h, 47h, 3Ch
	db 0C3h, 33h, 0C0h, 87h, 47h, 3Ch, 88h, 47h
	db 3Ah, 88h, 67h, 38h, 0E9h, 54h, 01h, 8Bh
	db 77h, 38h, 0E9h, 0ACh, 01h, 80h, 4Fh, 3Eh
	db 02h, 0C3h, 80h, 67h, 3Eh, 0FDh, 0C3h, 80h
	db 4Fh, 3Eh, 10h, 0C3h, 80h, 67h, 3Eh, 0EFh
	db 0C3h, 80h, 4Fh, 3Eh, 04h, 0C3h, 80h, 67h
	db 3Eh, 0FBh, 0C3h, 32h, 0C0h, 0EBh, 0Ah, 0B0h
	db 20h, 0EBh, 06h, 0B0h, 60h, 0EBh, 02h, 0B0h
	db 60h, 8Ah, 4Fh, 3Eh, 80h, 0E1h, 9Fh, 0Ah
	db 0C1h, 88h, 47h, 3Eh, 0C3h, 80h, 67h, 3Fh
	db 0FDh, 0C3h, 80h, 4Fh, 3Fh, 02h, 0C3h, 0C7h
	db 47h, 45h, 2Eh, 19h, 0EBh, 05h, 0C7h, 47h
	db 45h, 58h, 19h, 0C7h, 47h, 32h, 0BEh, 17h
	db 0C3h, 80h, 4Fh, 3Fh, 40h, 0C3h, 80h, 67h
	db 3Fh, 0BFh, 0C3h, 8Bh, 77h, 41h, 0B9h, 0F4h
	db 01h, 0BFh, 54h, 4Bh, 1Eh, 07h, 0F3h, 0A4h
	db 0C3h, 8Bh, 7Fh, 41h, 0B9h, 0F4h, 01h, 0BEh
	db 54h, 4Bh, 1Eh, 07h, 0F3h, 0A4h, 0C3h, 0C7h
	db 47h, 32h, 0F4h, 17h, 0C3h, 0C7h, 47h, 32h
	db 19h, 18h, 0C3h, 0C7h, 47h, 32h, 0F1h, 14h
	db 0C3h, 0C7h, 47h, 32h, 0CCh, 17h, 80h, 0E9h
	db 20h, 32h, 0EDh, 89h, 4Fh, 47h, 0C3h, 0C7h
	db 47h, 32h, 0F1h, 14h, 80h, 0E9h, 20h, 80h
	db 0F9h, 18h, 73h, 2Bh, 32h, 0EDh, 8Bh, 0F9h
	db 8Bh, 77h, 47h, 3Bh, 0FEh, 72h, 20h, 56h
	db 57h, 0E8h, 7Fh, 04h, 5Fh, 5Eh, 0FFh, 57h
	db 45h, 0E8h, 9Dh, 0FDh, 0E9h, 0B8h, 00h, 0C7h
	db 47h, 32h, 05h, 18h, 80h, 0E9h, 20h, 80h
	db 0F9h, 18h, 73h, 03h, 88h, 4Fh, 38h, 0C3h
	db 0C7h, 47h, 32h, 0F1h, 14h, 80h, 0E9h
	db ' :O4w'
	db 06h, 88h, 4Fh, 3Ah, 0E8h, 68h, 00h, 0C3h
	db 80h, 0E9h, 3Bh, 78h, 2Dh, 80h, 0F9h, 19h
	db 73h, 28h, 8Ah, 0C1h, 0E8h, 8Bh, 0F9h, 89h
	db 77h, 45h, 0C6h, 47h, 47h, 14h, 0C7h, 47h
	db 32h, 35h, 18h, 0C3h, 0FEh, 4Fh, 47h, 74h
	db 11h, 8Bh, 77h, 45h, 88h, 0Ch, 46h, 0C6h
	db 04h, 00h, 0Ah, 0C9h, 74h, 04h, 89h, 77h
	db 45h, 0C3h, 0C7h, 47h, 32h, 0F1h, 14h, 0C3h
	db 8Bh, 77h, 38h, 46h, 83h, 0FEh, 18h, 75h
	db 09h, 0BEh, 00h, 00h, 0E8h, 0CBh, 00h, 0BEh
	db 17h, 00h, 89h, 77h, 38h, 0C3h, 8Bh, 57h
	db 38h, 42h, 83h, 0FAh, 18h, 74h, 05h, 89h
	db 57h, 38h, 0EBh, 0Bh, 0C3h

; -----------------------------------------------------------------------------
; Nulstiller markør til (0,0), genberegner VRAM-adresse og opdaterer hardware-markørposition.
; -----------------------------------------------------------------------------
crt_cursor_home:
	mov word ptr [bx + 38h], 0000h
	mov word ptr [bx + 3Ah], 0000h
	mov di, word ptr [bx + 3Ah]
	mov si, word ptr [bx + 38h]
	shl si, 1
	mov dx, word ptr [bx + si]
	shl di, 1
	add dx, di
	mov word ptr [bx + 36h], dx
	test byte ptr [bx + 3Fh], 20h
	je crt_update_hw_cursor
	jmp near ptr crt_update_graphics_cursor_entry
crt_update_hw_cursor:
	test byte ptr [bx + 3Fh], 0Dh
	jne crt_update_hw_cursor__ret
	mov dh, byte ptr [bx + 38h]
	mov dl, byte ptr [bx + 3Ah]
	mov word ptr cs:[crt_cursor_col_cache], dx
crt_update_hw_cursor__ret:
	ret
	db 0F6h, 47h, 3Fh, 20h, 74h, 0E8h, 0E9h, 0EFh
	db 03h
crt_erase_line_span:
	mov si, word ptr [bx + 38h]
	shl si, 1
	mov di, word ptr [bx + si]
	shr si, 1
	add di, dx
	add di, dx
	sub cx, dx
	inc cx
	test byte ptr [bx + 3Fh], 20h
	je crt_fill_line_spaces
	mov ax, si
crt_erase_line_span__gfx_loop:
	push ax
	push dx
	push cx
	mov cl, 20h
	call crt_render_char_bitmap
	pop cx
	pop dx
	pop ax
	inc dx
	loop crt_erase_line_span__gfx_loop
	jmp near ptr crt_draw_cursor_graphics

; -----------------------------------------------------------------------------
; Rydder én skærmlinje SI i tekst- eller grafiktilstand (35 scanlinjer i grafik-VRAM).
; -----------------------------------------------------------------------------
crt_clear_single_line:
	test byte ptr [bx + 3Fh], 20h
	jne crt_clear_graphics_vram_line
	shl si, 1
	mov di, word ptr [bx + si]
	shr si, 1
	mov cx, 0050h
crt_fill_line_spaces:
	mov es, word ptr cs:[crt_vram_text_seg]
	mov ah, byte ptr [bx + 3Eh]
	mov al, 20h
	rep stosw
	ret
crt_clear_graphics_vram_line:
	push ds
	mov ax, si
	mov ah, 0Ah
	mul ah
	mov di, ax
	shl di, 1
	call vram_setup_page_segments
	push ds
	pop es
	xor ax, ax
	mov cx, 0023h
crt_clear_graphics_vram_line__loop:
	push cx
	mov cx, 000Ah
	rep stosw
	add di, 01ECh
	pop cx
	loop crt_clear_graphics_vram_line__loop
	pop ds
	ret
crt_clear_line_range:
	push si
	push dx
	call crt_clear_single_line
	pop dx
	pop si
	inc si
	cmp dx, si
	jne crt_clear_line_range
	ret
	db 0BFh, 17h, 00h, 0F6h, 47h, 3Fh, 20h, 74h
	db 03h, 0E9h, 0BBh, 03h, 56h, 57h, 1Eh, 07h
	db 8Bh, 0CFh, 2Bh, 0CEh, 0D1h, 0E6h, 03h, 0F3h
	db 8Bh, 0FEh, 0ADh, 0F3h, 0A5h, 87h, 47h, 30h
	db 0ABh, 5Ah, 59h, 8Bh, 0F2h, 0BFh, 00h, 00h
	db 0EBh, 28h, 0BFh, 17h, 00h, 0F6h, 47h, 3Fh
	db 20h, 74h, 01h, 0C3h, 56h, 57h, 1Eh, 07h
	db 8Bh, 0CFh, 2Bh, 0CEh, 0D1h, 0E7h, 03h, 0FBh
	db 8Bh, 0F7h, 0FDh, 0ADh, 0F3h, 0A5h, 87h, 47h
	db 30h, 0ABh, 0FCh, 5Ah, 59h, 8Bh, 0F1h, 0BFh
	db 06h, 00h, 0F6h, 47h, 3Fh, 08h, 74h, 03h
	db 0E9h, 58h, 0FFh, 2Eh, 80h, 3Eh, 0F0h, 24h
	db 00h, 74h, 14h, 3Bh, 0CAh, 75h, 16h, 56h
	db 0E8h, 4Ah, 00h, 5Eh, 0E8h, 44h, 0FFh, 0E8h
	db 0A8h, 01h, 0B4h, 00h, 0E9h, 0BCh, 09h, 0E8h
	db 39h, 0FFh, 0E9h, 9Dh, 01h, 0F6h, 47h, 3Fh
	db 80h, 75h, 32h, 57h, 80h, 4Fh, 3Fh, 01h
	db 0E8h, 0B1h, 00h, 2Eh, 0C6h, 06h, 0EEh, 24h
	db 0FFh, 0E8h, 9Bh, 00h, 2Eh, 0C6h, 06h, 0EEh
	db 24h, 00h, 58h, 2Eh, 0A2h, 0EFh, 24h, 53h
	db 0BAh, 09h, 00h, 8Eh, 0C5h, 0E8h, 0F0h, 0F2h
	db 0B1h, 8Eh, 0E8h, 0F1h, 0F2h, 0BAh, 0Ah, 00h
	db 0E8h, 0E9h, 0F2h, 5Bh, 0C3h, 0E8h, 77h, 00h
	db 53h, 0BAh, 0Ah, 00h, 0E8h, 0D9h, 0F2h, 5Bh
	db 0C3h

; -----------------------------------------------------------------------------
; Blød rulning (soft scroll) op/ned via 82730 DMA-linjebuffere og trintabel i v10_video_mode_jump_table.
; -----------------------------------------------------------------------------
crt_soft_scroll_step_up_start:
	call crt_scroll_load_params
	push ax
	call crt_clear_single_line
	push ds
	pop es
	mov si, bx
	mov di, offset crt_scroll_line_ptr_buf
	mov cx, 0018h
	rep movsw
	inc word ptr cs:[crt_scroll_end_row]
	call crt_scroll_build_line_table
	pop ax
	mov di, word ptr cs:[crt_scroll_end_row]
	add di, 0003h
	mov cl, 01h
	jmp near ptr crt_scroll_step_finish_repaint
crt_soft_scroll_step_down_start:
	call crt_scroll_load_params
	push ax
	call crt_clear_single_line
	push ds
	pop es
	mov si, bx
	mov di, offset crt_scroll_line_ptr_buf
	mov cx, 0018h
	rep movsw
	call crt_scroll_build_line_table
	pop ax
	mov di, word ptr cs:[crt_scroll_start_row]
	inc di
	mov cl, 07h
crt_scroll_step_finish_repaint:
	mov byte ptr cs:[bx + 78h], cl
	inc cl
	mov byte ptr cs:[bx + 74h], cl
	shl di, 1
	shl di, 1
	add di, bx
	mov dx, word ptr cs:[crt_vram_text_seg]
	call crt_82730_store_far_ptr
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	ret
	db 53h, 8Eh, 0C5h, 0BAh, 0Ah, 00h, 0E8h, 64h
	db 0F2h, 8Ch, 0C5h, 5Bh, 0C3h, 0BFh, 0F3h, 24h
	db 0ABh, 8Bh, 0C3h, 0ABh, 8Bh, 0C1h, 0ABh, 8Bh
	db 0C2h, 0ABh, 8Bh, 0C6h, 0ABh, 0C3h
crt_scroll_load_params:
	mov si, offset crt_scroll_param_block
	lodsw
	mov bx, ax
	lodsw
	mov word ptr cs:[crt_scroll_start_row], ax
	lodsw
	mov word ptr cs:[crt_scroll_end_row], ax
	mov si, word ptr [si]
	mov ax, word ptr cs:[crt_scroll_row_tmp]
	ret
crt_scroll_build_line_table:
	push cs
	pop es
	mov cx, 0018h
	mov dx, word ptr cs:[crt_scroll_end_row]
	sub cx, dx
	shl cx, 1
	push cx
	mov cx, word ptr cs:[crt_scroll_start_row]
	sub dx, cx
	shl dx, 1
	push dx
	shl cx, 1
	call crt_swap_active_line_buffers
	rep movsw
	lea ax, [bx + 74h]
	call crt_82730_store_cs_far_ptr
	mov ax, 5F3Ah
	call crt_82730_store_cs_far_ptr
	pop cx
	rep movsw
	lea ax, [bx + 78h]
	call crt_82730_store_cs_far_ptr
	mov ax, 5F3Ah
	call crt_82730_store_cs_far_ptr
	pop cx
	rep movsw
	mov ax, offset vmenu_line_render_buffer
	call crt_82730_store_cs_far_ptr
	ret
crt_soft_scroll_step_down_shift:
	mov al, 05h
	jmp short crt_scroll_step_shift_dma
crt_soft_scroll_step_up_shift:
	mov al, 03h
crt_scroll_step_shift_dma:
	call crt_swap_active_line_buffers
	push ds
	pop es
	mov cx, 003Ah
	rep movsw
	mov byte ptr cs:[bx + 78h], al
	inc al
	mov byte ptr cs:[bx + 74h], al
	mov di, word ptr cs:[crt_scroll_start_row]
	shl di, 1
	shl di, 1
	add di, bx
	lea ax, [bx + 74h]
	call crt_82730_store_cs_far_ptr
	mov di, word ptr cs:[crt_scroll_end_row]
	add di, 0002h
	shl di, 1
	shl di, 1
	add di, bx
	lea ax, [bx + 78h]
	call crt_82730_store_cs_far_ptr
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	ret
crt_soft_scroll_step_add_lines:
	call crt_swap_active_line_buffers
	add byte ptr cs:[bx + 74h], 04h
	add byte ptr cs:[bx + 78h], 04h
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	ret
crt_soft_scroll_step_sub_lines:
	call crt_swap_active_line_buffers
	sub byte ptr cs:[bx + 74h], 04h
	sub byte ptr cs:[bx + 78h], 04h
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	ret
crt_soft_scroll_step_done:
	mov bx, offset crt_scroll_line_ptr_buf
	call crt_refresh_all_lines
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	ret
crt_soft_scroll_step_finish:
	mov al, byte ptr cs:[crt_scroll_active_flag]
	or al, al
	jne crt_soft_scroll_step_finish__ret
	mov bx, word ptr cs:[crt_cur_ccb_ptr]
	and byte ptr [bx + 3Fh], 0FEh
	call crt_update_hw_cursor
	xor al, al
crt_soft_scroll_step_finish__ret:
	ret
int28_fn_02_scroll_step:
	mov bl, byte ptr cs:[crt_scroll_step_state]
	xor bh, bh
	shl bx, 1
	call word ptr cs:[bx + v10_video_mode_jump_table]
	inc byte ptr cs:[crt_scroll_step_state]
	ret
v10_video_mode_jump_table:
	dw crt_soft_scroll_step_up_start
	dw crt_soft_scroll_step_up_shift
	dw crt_soft_scroll_step_add_lines
	dw crt_soft_scroll_step_add_lines
	dw crt_soft_scroll_step_done
	dw crt_soft_scroll_step_finish
	dw crt_soft_scroll_step_down_start
	dw crt_soft_scroll_step_down_shift
	dw crt_soft_scroll_step_sub_lines
	dw crt_soft_scroll_step_sub_lines
	dw crt_soft_scroll_step_done
	dw crt_soft_scroll_step_finish
crt_refresh_all_lines:
	push es
	mov cx, 0018h
	mov si, bx
	mov di, offset crt_dma_line_buf_0
	test byte ptr cs:[crt_line_buf_toggle], 80h
	jne crt_refresh_all_lines__loop
	mov di, offset crt_dma_line_buf_1
crt_refresh_all_lines__loop:
	push cx
	lodsw
	mov dx, word ptr cs:[crt_vram_text_seg]
	call crt_82730_store_far_ptr
	pop cx
	loop crt_refresh_all_lines__loop
	mov ax, offset vmenu_line_render_buffer
	call crt_82730_store_cs_far_ptr
	pop es
	ret
crt_swap_active_line_buffers:
	mov si, offset crt_dma_line_buf_0
	mov di, offset crt_dma_line_buf_1
	test byte ptr cs:[crt_line_buf_toggle], 80h
	je crt_swap_active_line_buffers__set_bx
	xchg si, di
crt_swap_active_line_buffers__set_bx:
	mov bx, di
	ret

; -----------------------------------------------------------------------------
; Tegner et 7x10 tegn-bitmap fra font-ROM ind i grafik-VRAM (hi-res monokrom eller med-res farve).
; -----------------------------------------------------------------------------
crt_render_char_bitmap:
	mov ch, byte ptr [bx + 3Eh]
	mov byte ptr cs:[crt_gfx_char_attr], ch
	push bx
	push bp
	push ds
	call vram_setup_page_segments
	xor ch, ch
	mov bx, cx
	mov cl, 05h
	shl bx, cl
	call vram_calc_char_offset
	cmp byte ptr cs:[crt_gfx_color_mode], 02h
	je crt_render_char_bitmap__medres_mask
	mov bp, 01FFh
	ror bp, cl
	jmp short crt_render_char_bitmap__scanline_init
crt_render_char_bitmap__medres_mask:
	mov bp, 003Fh
	ror bp, cl
	shr cl, 1
crt_render_char_bitmap__scanline_init:
	mov ch, 0Ah
	pushf
	cli
crt_render_char_bitmap__scanline_loop:
	mov ax, word ptr es:[bx]
	test byte ptr cs:[crt_gfx_char_attr], 10h
	je crt_render_char_bitmap__mask_std
	not ax
crt_render_char_bitmap__mask_std:
	and ax, 0FE00h
	ror ax, cl
	cmp byte ptr cs:[crt_gfx_color_mode], 02h
	je crt_render_char_bitmap__store_medres
	mov dh, byte ptr [si]
	mov dl, byte ptr [di]
	and dx, bp
	or dx, ax
	mov byte ptr [si], dh
	mov byte ptr [di], dl
	jmp short crt_render_char_bitmap__next_scanline
crt_render_char_bitmap__store_medres:
	mov dx, bp
	and byte ptr [si], dh
	and byte ptr [si + 0200h], dl
	push cx
	mov cx, 0004h
	call crt_bitmap_expand_pixels
	push dx
	mov cx, 0008h
	call crt_bitmap_expand_pixels
	pop ax
	pop cx
	or byte ptr [si], al
	mov byte ptr [di], dh
	or byte ptr [si + 0200h], dl
crt_render_char_bitmap__next_scanline:
	add bx, 0002h
	add si, 0002h
	add di, 0002h
	dec ch
	jne crt_render_char_bitmap__scanline_loop
	popf
	pop ds
	pop bp
	pop bx
	ret
crt_bitmap_expand_pixels:
	xor dx, dx
crt_bitmap_expand_pixels__loop:
	shl ax, 1
	pushf
	rol dx, 1
	popf
	rcl dx, 1
	loop crt_bitmap_expand_pixels__loop
	ret
crt_hide_cursor_graphics:
	test byte ptr [bx + 3Fh], 20h
	je crt_cursor_graphics_ret
	test byte ptr [bx + 3Fh], 04h
	jne crt_cursor_graphics_ret
	push ds
	call vram_setup_page_segments
	pushf
	cli
	mov dx, word ptr cs:[crt_gfx_cursor_mask]
	mov si, word ptr cs:[crt_gfx_cursor_si]
	mov di, word ptr cs:[crt_gfx_cursor_di]
	xor byte ptr [si], dh
	cmp byte ptr cs:[crt_gfx_color_mode], 02h
	je crt_hide_cursor_graphics__medres
	xor byte ptr [di], dl
	jmp short crt_hide_cursor_graphics__done
crt_hide_cursor_graphics__medres:
	xor byte ptr [di], 0FFh
	xor byte ptr [si + 0200h], dl
crt_hide_cursor_graphics__done:
	popf
	pop ds
crt_cursor_graphics_ret:
	ret
crt_update_graphics_cursor_entry:
	call crt_hide_cursor_graphics

; -----------------------------------------------------------------------------
; Tegner/skjuler understregningsmarkør direkte i grafik-VRAM via XOR.
; -----------------------------------------------------------------------------
crt_draw_cursor_graphics:
	test byte ptr [bx + 3Fh], 04h
	jne crt_cursor_graphics_ret
	mov ax, word ptr [bx + 38h]
	mov dx, word ptr [bx + 3Ah]
	push ds
	call vram_setup_page_segments
	pushf
	cli
	call vram_calc_char_offset
	add si, 0012h
	add di, 0012h
	cmp byte ptr cs:[crt_gfx_color_mode], 02h
	je crt_draw_cursor_graphics__medres
	mov dx, 0FE00h
	ror dx, cl
	xor byte ptr [si], dh
	xor byte ptr [di], dl
	jmp short crt_draw_cursor_graphics__save_pos
crt_draw_cursor_graphics__medres:
	mov dx, 0FF00h
	ror dx, cl
	xor byte ptr [si], dh
	xor byte ptr [di], 0FFh
	xor byte ptr [si + 0200h], dl
crt_draw_cursor_graphics__save_pos:
	mov word ptr cs:[crt_gfx_cursor_mask], dx
	mov word ptr cs:[crt_gfx_cursor_si], si
	mov word ptr cs:[crt_gfx_cursor_di], di
	popf
	pop ds
	ret
	db 56h, 57h, 53h, 8Eh, 0C5h, 0B1h, 90h, 0BAh
	db 00h, 00h, 0E8h, 0CAh, 0EFh, 5Bh, 5Fh, 5Eh
	db 57h, 1Eh, 8Bh, 0C7h, 2Bh, 0C6h, 0B4h, 0Ah
	db 0F6h, 0E4h, 8Bh, 0C8h, 8Bh
vram_scroll_window_block_body:
	db 0C6h, 0B4h, 0Ah, 0F6h, 0E4h, 0D1h, 0E0h, 8Bh
	db 0F8h, 0BAh, 23h, 00h, 0E8h, 50h, 00h, 1Eh
	db 07h, 8Bh, 0F7h, 83h, 0C6h, 14h, 57h, 51h
	db 0F3h, 0A5h, 59h, 5Fh, 81h, 0C7h, 00h, 02h
	db 4Ah, 75h, 0EEh, 1Fh, 5Eh, 0E9h, 0A7h, 0FBh

; -----------------------------------------------------------------------------
; Beregner VRAM-byteoffset og bitmaske-forskydning for (række AX, kolonne DX) i grafiktilstand.
; -----------------------------------------------------------------------------
vram_calc_char_offset:
	mov ah, 0Ah
	mul ah
	mov si, ax
	mov ax, 0007h
	mul dx
	cmp byte ptr cs:[crt_gfx_color_mode], 02h
	jne vram_calc_char_offset__calc_plane_offset
	shl ax, 1
vram_calc_char_offset__calc_plane_offset:
	mov cx, ax
	db 25h, 0F0h, 0FFh			; and ax, 0xfff0
	mov dx, 0010h
	mul dx
	add si, ax
	shl si, 1
	mov di, si
	test cx, 0008h
	jne vram_calc_char_offset__odd_char_offset
	inc si
	jmp short vram_calc_char_offset__mask_char_column
vram_calc_char_offset__odd_char_offset:
	add di, 0201h
vram_calc_char_offset__mask_char_column:
	db 81h, 0E1h, 07h, 00h			; and cx, 7
	ret
vram_setup_page_segments:
	mov ds, word ptr cs:[crt_vram_page0_seg]
	mov es, word ptr cs:[crt_vram_page1_seg]
	test byte ptr cs:[bx + 3Fh], 08h
	je vram_setup_page_segments__ret
	push ds
	push es
	pop ds
	pop es
vram_setup_page_segments__ret:
	ret
crt_gfx_char_attr:
	db 00h
crt_gfx_cursor_mask:
	db 00h, 00h
crt_gfx_cursor_si:
	db 00h, 00h
crt_gfx_cursor_di:
	db 00h, 00h
crt_gfx_color_mode:
	db 00h, 06h, 8Ch, 0CAh, 8Eh, 0C2h, 33h, 0C9h
	db 8Ah, 0Dh, 47h, 41h, 0F2h, 0AEh, 07h, 5Eh
	db 0D1h, 0E1h, 03h, 0F1h, 0FFh, 24h

; -----------------------------------------------------------------------------
; DRI XIOS fn 7 (IO_SWITCH): skifter aktiv virtuel konsol, venter på blød rulning og opdaterer 82730 display-liste og GCB.
; -----------------------------------------------------------------------------
io_switch:
	mov bp, es
	mov bl, byte ptr cs:[crt_active_con_idx]
	cmp bl, dl
	jne io_switch__do_switch
	ret
io_switch__do_switch:
	mov bx, word ptr cs:[crt_cur_ccb_ptr]
	cmp byte ptr cs:[crt_timer_flag], 00h
	je io_switch__check_scroll_busy
	mov byte ptr cs:[crt_timer_flag], 01h
	jmp short io_switch__check_scroll_busy
io_switch__wait_scroll_idle:
	or byte ptr [bx + 3Fh], 80h
	push bx
	push dx
	mov cl, 8Dh
	mov dx, 0000h
	call xios_rtm_svc_call
	pop dx
	pop bx
io_switch__check_scroll_busy:
	test byte ptr [bx + 3Fh], 01h
	jne io_switch__wait_scroll_idle
	and byte ptr [bx + 3Fh], 7Fh
	or byte ptr [bx + 3Fh], 08h
	mov cl, byte ptr [bx + 40h]
	xor dh, dh
	mov bx, dx
	mov ax, 002Ch
	mul dx
	add ax, offset ccb_0
	mov word ptr cs:[crt_cur_dri_ccb_ptr], ax
	mov byte ptr cs:[crt_active_con_idx], bl
	shl bx, 1
	mov bx, word ptr cs:[bx + crt_ccb_ptr_table]
	mov word ptr cs:[crt_cur_ccb_ptr], bx
	and byte ptr [bx + 3Fh], 0F7h
	cmp cl, byte ptr [bx + 40h]
	je crt_switch_active_window
	pushf
	les si, dword ptr cs:[crt_gfx_gcb_off]
	or si, si
	je io_switch__reconfig_mode
	cli
	cmp byte ptr [bx + 40h], 0Dh
	je io_switch__gcb_text_page
	mov dx, word ptr cs:[crt_vram_page0_seg]
	mov word ptr es:[si + 01h], dx
	jmp short io_switch__reconfig_mode
io_switch__gcb_text_page:
	mov dx, word ptr cs:[crt_vram_page1_seg]
	mov word ptr es:[si + 01h], dx
io_switch__reconfig_mode:
	call crt_switch_video_mode
	popf
crt_switch_active_window:
	push bx
	call crt_refresh_all_lines
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	mov ah, 01h
	call crt_82730_send_cmd
	pop bx
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh
	test byte ptr [bx + 3Fh], 20h
	jne io_switch__ret
	call crt_update_hw_cursor
io_switch__ret:
	mov es, bp
	ret
statline_template_buf:
	db 'Konsol='
statline_con_num_pos:
	db 00h, 20h
statline_mode_pos:
	db 8 dup (0)
	db 20h, 20h
statline_procname_pos:
	db 8 dup (0)
	db 20h
statline_drives_pos:
	db 16 dup (0)
	db 20h
statline_state_flags_pos:
	db 00h, 00h, 00h
statline_mimic_pos:
	db 00h, 00h
statline_mimic_eq_pos:
	db 00h, 00h, 20h
v10_xios_fn_15:
	db 'Skriver='
statline_prn_num_pos:
	db 00h, 20h, 20h
statline_caps_pos:
	db 00h, 00h, 00h, 00h, 20h, 20h, 20h
statline_time_pos:
	db '00:00:00 '
statline_str_dynamisk:
	db 'Dynamisk'
statline_str_bufferet:
	db 'Bufferet'
statline_str_buffer:
	db 'Buffer  '
statline_str_laast:
	db 'L}st    '
statline_str_caps:
	db 4Ch, 5Dh, 53h, 20h
io_statline_clear:
	xor cx, cx

; -----------------------------------------------------------------------------
; DRI XIOS fn 8 (IO_STATLINE): opdaterer statuslinjen med konsol, procesnavn, åbne drev, klokkeslæt og printer/CAPS-status.
; -----------------------------------------------------------------------------
io_statline:
	push cx
	push dx
io_statline__wait_lock:
	mov al, 0FFh
	xchg byte ptr cs:[io_statline_lock_flag], al
	cmp al, 0FFh
	jne io_statline__got_lock
	mov cl, 8Dh
	mov dx, 0001h
	call xios_rtm_svc_call
	jmp short io_statline__wait_lock
io_statline__got_lock:
	pop dx
	pop cx
	cld
	push es
	push ds
	mov dx, cs
	mov es, dx
	mov ax, 0FFFFh
	jcxz io_statline__check_saved_mode
	cmp cx, 0FFFFh
	jne io_statline__set_user_line
	mov byte ptr cs:[io_statline_user_active_flag], 00h
	jmp short io_statline__build_default
io_statline__set_user_line:
	cmp byte ptr cs:[io_statline_user_active_flag], 0FFh
	jne io_statline__copy_user_line
	jmp near ptr io_statline__unlock_ret
io_statline__copy_user_line:
	mov byte ptr cs:[io_statline_user_active_flag], 0FFh
	mov ds, dx
	mov si, cx
	jmp near ptr io_statline__render_buf
io_statline__check_saved_mode:
	cmp byte ptr cs:[io_statline_user_active_flag], 0FFh
	jne io_statline__build_default
	jmp near ptr io_statline__unlock_ret
io_statline__build_default:
	mov di, offset statline_con_num_pos
	mov al, 20h
	mov cx, 002Eh
	rep stosb
	mov di, offset statline_prn_num_pos
	mov cx, 000Ah
	rep stosb
	mov al, byte ptr cs:[crt_active_con_idx]
	add al, 30h
	mov byte ptr cs:[statline_con_num_pos], al
	mov byte ptr cs:[statline_prn_num_pos], 30h
	mov bx, word ptr cs:[crt_cur_dri_ccb_ptr]
	mov si, word ptr [bx]
	test si, si
	je io_statline__check_ccb_state
	mov al, byte ptr [si + 24h]
	add al, 30h
	mov byte ptr cs:[statline_prn_num_pos], al
	lea si, [si + 08h]
	mov di, offset statline_procname_pos
	mov cx, 0004h
	rep movsw
io_statline__check_ccb_state:
	mov ax, word ptr [bx + 0Eh]
	test ax, 0080h
	je io_statline__check_state_100
	mov word ptr cs:[statline_state_flags_pos], offset xios_statline_buf_3
	jmp short io_statline__check_mimic
io_statline__check_state_100:
	test ax, 0100h
	je io_statline__check_mimic
	mov word ptr cs:[statline_state_flags_pos], offset xios_statline_buf_1
io_statline__check_mimic:
	test ax, 0200h
	je io_statline__format_mode
	mov word ptr cs:[statline_mimic_pos], offset xios_statline_buf_2
	mov dl, 3Dh
	mov dh, byte ptr [bx + 08h]
	add dh, 30h
	mov word ptr cs:[statline_mimic_eq_pos], dx
io_statline__format_mode:
	mov di, offset statline_mode_pos
	mov cx, 0008h
	mov si, offset statline_str_laast
	test ax, 0008h
	jne io_statline__copy_mode_str
	mov si, offset statline_str_dynamisk
	test ax, 0001h
	je io_statline__copy_mode_str
	mov si, offset statline_str_bufferet
	test ax, 0004h
	je io_statline__copy_mode_str
	mov si, offset statline_str_buffer
io_statline__copy_mode_str:
	rep movsb
	mov cx, 0010h
	mov ah, 41h
	mov al, 20h
	mov dx, word ptr cs:[0088h]
	mov di, offset statline_drives_pos
io_statline__drives_loop:
	shr dx, 1
	jae io_statline__drive_open
	xchg ah, al
	stosb
	xchg ah, al
	jmp short io_statline__next_drive
io_statline__drive_open:
	stosb
io_statline__next_drive:
	inc ah
	loop io_statline__drives_loop
	mov si, 0080h
	mov di, offset statline_time_pos
	mov cx, 0003h
io_statline__time_loop:
	lodsb
	call statline_bcd_to_ascii
	stosw
	inc di
	loop io_statline__time_loop
	mov al, byte ptr cs:[kbd_lock_state]
	test al, 20h
	je io_statline__render_default
	mov si, offset statline_str_caps
	mov di, offset statline_caps_pos
	mov cx, 0004h
	rep movsb
io_statline__render_default:
	mov si, offset statline_template_buf
io_statline__render_buf:
	mov di, offset vmenu_line_render_buffer
	mov ah, byte ptr cs:[io_statline_attr]
	mov cx, 0050h
io_statline__write_vram_loop:
	lodsb
	stosw
	loop io_statline__write_vram_loop
io_statline__unlock_ret:
	mov byte ptr cs:[io_statline_lock_flag], 00h
	pop ds
	pop es
	ret
statline_bcd_to_ascii:
	mov ah, al
	shr al, 1
	shr al, 1
	shr al, 1
	shr al, 1
	and ax, 0F0Fh
	add ax, offset fdc_uninit_zero_pool
	ret
io_statline_lock_flag:
	db 00h
io_statline_user_active_flag:
	db 00h
io_statline_attr:
	db 60h

; -----------------------------------------------------------------------------
; Viser besked på statuslinjen og venter på tastetryk ('Tryk på en tast') via RTM-flag 13h.
; -----------------------------------------------------------------------------
io_statline_prompt_key:
	push es
	mov di, offset statline_prompt_buf
	push di
	push di
	push ds
	pop es
	mov cx, 0032h
	mov al, 20h
	rep stosb
	lodsb
	mov cl, al
	pop di
	rep movsb
	pop cx
	mov dx, cs
	pop es
	call io_statline
	inc byte ptr cs:[crt_timer_flag]
	mov byte ptr cs:[kbd_wait_any_key_flag], 0FFh
	mov dx, 0013h
	call rtm_timer_wait
	mov cx, 0FFFFh
	jmp near ptr io_statline
statline_prompt_buf:
	db '                                                   - Tryk p} en tast            '
boot_msg_printer_not_ready:
	db 16h
	db ' *** Skriver ikke klar'
boot_msg_printer_reserved:
	db 17h
	db ' *** Skriver Reserveret'
boot_msg_gfx_reserved:
	db 1Bh
	db ' *** Grafiksk{rm reserveret'

; -----------------------------------------------------------------------------
; INT 28h fn 0: skifter konsol til grafiktilstand, reserverer GCB og opsætter grafik-linjetabellen.
; -----------------------------------------------------------------------------
int28_fn_00_graphics_mode:
	push ax
	push cx
	push dx
	call get_cur_process_ccb
	pop dx
	pop si
	pop cx
	cmp word ptr cs:[crt_gfx_gcb_off], 0000h
	je int28_fn_00_graphics_mode__setup
	cmp al, byte ptr cs:[crt_gfx_owner_con]
	je int28_fn_00_graphics_mode__setup
	mov si, offset boot_msg_gfx_reserved
	call io_statline_prompt_key
	mov cl, 00h
	call xios_rtm_svc_call
	mov al, 0FFh
	ret
int28_fn_00_graphics_mode__setup:
	mov byte ptr cs:[crt_gfx_owner_con], al
	mov word ptr cs:[crt_gfx_gcb_off], si
	mov word ptr cs:[crt_gfx_gcb_seg], dx
	mov es, dx
	mov ax, word ptr es:[si + 01h]
	mov word ptr cs:[crt_vram_page1_seg], ax
	mov byte ptr cs:[crt_gfx_color_mode], ch
	mov word ptr [bx + 34h], 004Fh
	cmp ch, 02h
	jne int28_fn_00_graphics_mode__enter_gfx
	mov word ptr [bx + 34h], 0027h
int28_fn_00_graphics_mode__enter_gfx:
	test byte ptr [bx + 3Fh], 20h
	jne int28_fn_00_graphics_mode__clear_vram
	or byte ptr [bx + 3Fh], 20h
	mov byte ptr [bx + 40h], 0Ch
	test byte ptr [bx + 3Fh], 08h
	jne int28_fn_00_graphics_mode__init_line_table
	call crt_switch_video_mode
int28_fn_00_graphics_mode__init_line_table:
	mov es, word ptr cs:[crt_vram_text_seg]
	xor si, si
	mov dx, 0000h
	cmp byte ptr cs:[crt_gfx_color_mode], 01h
	je int28_fn_00_graphics_mode__row_loop
	mov dx, offset sio_tx_isr_b__stack_save
int28_fn_00_graphics_mode__row_loop:
	mov di, word ptr [bx + si]
	mov ax, dx
	mov cx, 0023h
int28_fn_00_graphics_mode__col_loop:
	stosw
	db 05h, 10h, 00h			; add ax, 0x10
	loop int28_fn_00_graphics_mode__col_loop
	mov word ptr es:[di], 8200h
	add si, 0002h
	inc dx
	cmp dl, 10h
	jb int28_fn_00_graphics_mode__row_loop
	mov word ptr es:[di], 8100h
int28_fn_00_graphics_mode__clear_vram:
	mov ax, word ptr cs:[crt_vram_page1_seg]
	test byte ptr [bx + 3Fh], 08h
	jne int28_fn_00_graphics_mode__do_clear
	mov ax, word ptr cs:[crt_vram_page0_seg]
int28_fn_00_graphics_mode__do_clear:
	les si, dword ptr cs:[crt_gfx_gcb_off]
	mov word ptr es:[si + 01h], ax
	mov es, word ptr es:[si + 01h]
	mov cx, offset sio_tx_isr_b__stack_save
	xor ax, ax
	xor di, di
	rep stosw
	or byte ptr [bx + 3Fh], 04h
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh
	mov ah, 01h
	call crt_82730_send_cmd
	xor al, al
	ret

; -----------------------------------------------------------------------------
; INT 28h fn 1: afslutter grafiktilstand, frigiver GCB og gendanner 80x24 tekstskærm.
; -----------------------------------------------------------------------------
int28_fn_01_char_mode:
	cmp word ptr cs:[crt_gfx_gcb_off], 0000h
	je int28_fn_01_char_mode__ret
	call get_cur_process_ccb
	cmp al, byte ptr cs:[crt_gfx_owner_con]
	jne int28_fn_01_char_mode__ret
	mov word ptr cs:[crt_gfx_gcb_off], 0000h
	test byte ptr [bx + 3Fh], 20h
	je int28_fn_01_char_mode__ret
	and byte ptr [bx + 3Fh], 0DFh
	mov byte ptr [bx + 40h], 0Dh
	test byte ptr [bx + 3Fh], 08h
	jne int28_fn_01_char_mode__restore_text
	call crt_switch_video_mode
int28_fn_01_char_mode__restore_text:
	mov es, word ptr cs:[crt_vram_text_seg]
	mov word ptr [bx + 34h], 004Fh
	call crt_esc_E_cls
	mov ah, 01h
	call crt_82730_send_cmd
	and byte ptr [bx + 3Fh], 0FBh
int28_fn_01_char_mode__ret:
	ret
get_cur_process_ccb:
	mov cl, 99h
	call xios_rtm_svc_call
	xor bh, bh
	shl bx, 1
	mov bx, word ptr cs:[bx + crt_ccb_ptr_table]
	ret

; -----------------------------------------------------------------------------
; Skifter 82730 mellem tekst- og grafiktilstand, bytter VRAM-sider, indlæser farvepalet og sender MPTR-kommando.
; -----------------------------------------------------------------------------
crt_switch_video_mode:
	mov ah, 03h
	call crt_82730_send_cmd
	push ds
	cmp byte ptr cs:[bx + 40h], 0Dh
	je crt_switch_video_mode__text_mode
	mov ax, 8FF0h
	mov si, offset xios_autoconfig_table
	test byte ptr [si + 12h], 01h
	jne crt_switch_video_mode__set_gfx_palette
	mov ax, 1240h
crt_switch_video_mode__set_gfx_palette:
	mov dx, 0180h
	out dx, al
	add dx, 0020h
	mov al, ah
	out dx, al
	mov word ptr cs:[crt_dma_desc_count], 000Fh
	mov dx, word ptr cs:[crt_vram_page0_seg]
	mov ax, word ptr cs:[crt_vram_page1_seg]
	mov si, offset crt_82730_gfx_timing_block
	jmp short crt_switch_video_mode__swap_vram
crt_switch_video_mode__text_mode:
	call crt_load_text_palette
	mov word ptr cs:[crt_dma_desc_count], 0009h
	mov ax, word ptr cs:[crt_vram_page0_seg]
	mov dx, word ptr cs:[crt_vram_page1_seg]
	mov si, offset crt_82730_text_timing_block
crt_switch_video_mode__swap_vram:
	mov ds, ax
	mov es, dx
	push si
	xor si, si
	xor di, di
	mov cx, 2000h
	rep movsw
	push ds
	push es
	pop ds
	pop es
	xor di, di
	mov cx, 2000h
	rep movsw
	push ds
	push es
	pop ds
	pop es
	mov si, di
	mov cx, 2000h
	rep movsw
	push ds
	pop es
	mov di, offset sio_tx_isr_b__stack_save
	xor si, si
	mov cx, 2000h
	rep movsw
	pop si
	pop ds
	push bx
	mov al, byte ptr [bx + 40h]
	mov dx, 0076h
	out dx, al
	mov di, offset crt_82730_dpb_desc_table
	mov ax, si
	call crt_82730_store_cs_far_ptr
	mov ah, 04h
	call crt_82730_send_cmd
	pop bx
	ret
int28_fn_20_def_alt_char:
	xor ch, ch
	push cx
	push dx
	call get_cur_process_ccb
	call vram_setup_page_segments
	push ds
	pop es
	pop si
	pop di
	mov bp, sp
	mov ds, word ptr [bp + 02h]
	mov cl, 05h
	shl di, cl
	add di, 2000h
	mov cx, 000Ah
	push si
	push di
	rep movsw
	pop di
	pop si
	mov ax, es
	add ax, 0400h
	mov es, ax
	mov cx, 000Ah
	rep movsw
	ret
int28_fn_21_get_disp_list:
	call get_cur_process_ccb
	push ds
	pop es
	mov dx, word ptr cs:[crt_vram_text_seg]
	ret
int28_fn_22_set_disp_list:
	call get_cur_process_ccb
	mov dh, byte ptr [bx + 38h]
	mov dl, byte ptr [bx + 3Ah]
	mov bx, dx
	ret

; -----------------------------------------------------------------------------
; 1-sekunds skærmblankningstæller (kaldet fra RTC/tick): blanker 82730-skærm ved udløb og genaktiveres ved tastetryk.
; -----------------------------------------------------------------------------
crt_blank_tick:
	mov bx, word ptr cs:[crt_cur_ccb_ptr]
	test byte ptr [bx + 3Fh], 20h
	jne crt_blank_tick__ret
	cmp word ptr cs:[crt_blank_countdown], 0000h
	je crt_blank_tick__ret
	dec word ptr cs:[crt_blank_countdown]
	jne crt_blank_tick__ret
	call crt_swap_active_line_buffers
	mov ax, offset crt_dma_line_table_entry
	call crt_82730_store_cs_far_ptr
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh
	mov word ptr [bx + 32h], offset crt_esc_dispatch_reset
crt_blank_tick__ret:
	ret
crt_unblank_screen:
	push bx
	mov bx, word ptr cs:[crt_blank_timeout_sec]
	mov word ptr cs:[crt_blank_countdown], bx
	push cx
	push dx
	mov bx, word ptr cs:[crt_cur_ccb_ptr]
	call crt_switch_active_window
	pop dx
	pop cx
	pop bx
	ret
crt_blank_timeout_sec:
	db 84h, 03h
crt_blank_countdown:
	db 84h, 03h

; -----------------------------------------------------------------------------
; Sender kommando AH til Intel 82730 via Command Block + Channel Attention (port 240h) og venter på kvittering.
; -----------------------------------------------------------------------------
crt_82730_send_cmd:
	mov al, 01h
	mov word ptr cs:[crt_82730_cb_status], ax
	mov dx, PORT_CRT_CA
	out dx, al
crt_82730_send_cmd__wait:
	cmp byte ptr cs:[crt_82730_cb_status], al
	je crt_82730_send_cmd__wait
	mov word ptr cs:[crt_82730_cb_status], 0900h
	ret
crt_82730_store_cs_far_ptr:
	mov dx, cs
crt_82730_store_far_ptr:
	call crt_seg_off_to_20bit
	mov dx, cs
	mov es, dx
	stosw
	mov ax, cx
	stosw
	ret
crt_seg_off_to_20bit:
	mov cl, 04h
	rol dx, cl
	mov cx, dx
	db 81h, 0E1h, 0Fh, 00h			; and cx, 0xf
	and dl, 0F0h
	add ax, dx
	adc cx, 0000h
	ret
crt_load_text_palette:
	mov si, offset crt_text_palette_table
	mov dx, 0180h
	mov cx, 0008h
crt_load_text_palette__group_loop:
	push cx
	mov cx, 0004h
	lodsb
crt_load_text_palette__port_loop:
	out dx, al
	inc dx
	inc dx
	loop crt_load_text_palette__port_loop
	pop cx
	loop crt_load_text_palette__group_loop
	ret
crt_active_con_idx:
	db 00h
crt_cur_dri_ccb_ptr:
	db 0D6h, 0Ch
crt_cur_ccb_ptr:
	db 0B4h, 23h

; -----------------------------------------------------------------------------
; 4 stk. v1.0 konsol-kontrolblokke (73 bytes pr. konsol) og pointertabel crt_ccb_ptr_table.
; -----------------------------------------------------------------------------
crt_ccb_0:
	db 50 dup (0)
	db 0F1h, 14h, 4Fh
	db 9 dup (0)
	db 60h, 00h, 0Dh, 48h, 4Dh
	db 56 dup (0)
	db 0F1h, 14h, 4Fh
	db 9 dup (0)
	db 60h, 08h, 0Dh, 3Ch, 4Fh
	db 56 dup (0)
	db 0F1h, 14h, 4Fh
	db 9 dup (0)
	db 60h, 08h, 0Dh, 30h, 51h
	db 56 dup (0)
	db 0F1h, 14h, 4Fh
	db 9 dup (0)
	db 60h, 08h, 0Dh, 24h, 53h, 00h, 00h, 00h
	db 00h, 00h, 00h
crt_vram_text_seg:
	db 00h, 00h
crt_ccb_ptr_table:
	db 0B4h, 23h, 0FDh, 23h, 46h, 24h, 8Fh, 24h
crt_text_palette_table:
	db 00h, 0FFh, 80h, 08h, 70h, 07h, 0F0h, 0Fh
crt_scroll_start_row:
	db 00h, 00h
crt_scroll_end_row:
	db 00h, 00h
crt_scroll_active_flag:
	db 00h
crt_scroll_step_state:
	db 0FFh
vmenu_soft_scroll:
	db 01h
vmenu_cur_height:
	db 09h
vmenu_cur_blink:
	db 01h
crt_scroll_row_tmp:
	db 00h, 00h
crt_scroll_param_block:
	db 8 dup (0)
crt_scroll_line_ptr_buf:
	db 48 dup (0)
crt_vram_page0_seg:
	db 00h, 0D0h
crt_vram_page1_seg:
	db 00h, 00h
crt_gfx_gcb_off:
	db 00h, 00h
crt_gfx_gcb_seg:
	db 00h, 00h
crt_gfx_owner_con:
	db 00h
