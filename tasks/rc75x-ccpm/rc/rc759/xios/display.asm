; =============================================================================
; RC759 Piccoline XIOS — Modul DISPLAY: VMenu-tabeller, ESC-motor, 82730 CRT-output & Grafik
; =============================================================================

; =============================================================================
; Sektion 3B.2: Skærmtrimningsmenu Tabeller & Terminal/Konsol Output (CS:12A7..1500)
; Fælles for både XIOS1 og XIOS4 med parametriserede tabeller og symbolske instruktioner
; Reference: Piccoline Programmer's Guide v2, §4.3 Skærmtrimning (p. 50-54)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=60
; =============================================================================
; =============================================================================
; Virtuel Menu Tabeller og Element-definitioner
; Format for hvert menupunkt (7 bytes foran options-listen):
;   db <attr_color>     ; [di - 7] = Tekstfarve / skærmattribut for punktets værdi
;   dw <ccb_offset>     ; [di - 6] = Forskydning i aktuel CCB for den styrede parameter
;   dw <prompt_str>     ; [di - 4] = Pointer til menupunktets ledetekst
;   dw <action_handler> ; [di - 2] = Handler der kaldes når værdien ændres
;   dw opt1, opt2...    ; [di + 0] = Nul-termineret liste af valgmulighed-strenge
; =============================================================================
vmenu_item_table label word
	dw vmenu_item_2_options				; / 000006EE (Menupunkt-tabel)
	dw vmenu_item_1_options
	dw vmenu_item_3_options
	dw vmenu_item_5_options
	dw vmenu_item_4_options
	dw 0000h					; Nul-terminering / padding (2 bytes)

IF HAS_V31_EXT
vmenu_item_table_alt label word
	dw vmenu_item_2_alt_options
	dw vmenu_item_1_options
	dw vmenu_item_3_options
	dw vmenu_item_5_options
	dw vmenu_item_4_options
	dw 0000h
ENDIF

; Item 1: Markør blink (Ja/Nej)
vmenu_item_1:
	db 04h						; Farveattribut: Rød (4)
	dw XIOS_CCB.blink_flag				; CCB offset 0x74: Markør blink-status
	dw xios_vmenu_str_blink				; Prompt: "Blink   "
	dw vmenu_action_item_1				; Handling: opdater CCB[0x74]
vmenu_item_1_options:
	dw xios_vmenu_opt_no
	dw xios_vmenu_opt_yes
	dw 0000h					; Afslutning af optionsliste

; Item 2: Markør højde / scanlines (1..10)
vmenu_item_2:
	db 02h						; Farveattribut: Grøn (2)
	dw XIOS_CCB.cursor_height			; CCB offset 0x73: Markør scanline-højde
	dw xios_vmenu_str_height			; Prompt: "Højde   "
	dw vmenu_action_item_2				; Handling: opdater CCB[0x72..0x73]
vmenu_item_2_options:
	dw vmenu_num_str_10
	dw vmenu_num_str_9
	dw vmenu_num_str_8
	dw vmenu_num_str_7
	dw vmenu_num_str_6
	dw vmenu_num_str_5
	dw vmenu_num_str_4
	dw vmenu_num_str_3
	dw vmenu_num_str_2
	dw vmenu_num_str_1
	dw 0000h					; Afslutning af optionsliste

IF HAS_V31_EXT
; Alternativ markørhøjde (1..14 scanlines)
vmenu_item_2_alt:
	db 02h
	dw XIOS_CCB.cursor_height
	dw xios_vmenu_str_height
	dw vmenu_action_item_2
vmenu_item_2_alt_options:
	dw vmenu_num_str_14
	dw vmenu_num_str_13
	dw vmenu_num_str_12
	dw vmenu_num_str_11
	dw vmenu_num_str_10
	dw vmenu_num_str_9
	dw vmenu_num_str_8
	dw vmenu_num_str_7
	dw vmenu_num_str_6
	dw vmenu_num_str_5
	dw vmenu_num_str_4
	dw vmenu_num_str_3
	dw vmenu_num_str_2
	dw vmenu_num_str_1
	dw 0000h
ENDIF

; Item 3: Rulning / scroll (Ja/Nej)
vmenu_item_3:
	db 04h						; Farveattribut: Rød (4)
	dw XIOS_CCB.scroll_mode				; CCB offset 0x71: Rulnings-tilstand
	dw xios_vmenu_str_scroll			; Prompt: "Rulning "
	dw vmenu_action_item_3				; Handling: opdater CCB[0x71]
vmenu_item_3_options:
	dw xios_vmenu_opt_no
	dw xios_vmenu_opt_yes
	dw 0000h					; Afslutning af optionsliste

; Item 4: Baggrundsfarve (Sort..Hvid)
vmenu_item_4:
	db 07h						; Farveattribut: Hvid (7)
	dw XIOS_CCB.video_mode				; CCB offset 0x7F: Baggrundsfarve
	dw xios_vmenu_str_color				; Prompt: "Farve   "
	dw vmenu_action_item_4				; Handling: opdater CCB[CCB_VIDEO_MODE]
vmenu_item_4_options:
	dw xios_vmenu_opt_sort
	dw xios_vmenu_opt_blue
	dw xios_vmenu_opt_green
	dw xios_vmenu_opt_cyan
	dw xios_vmenu_opt_red
	dw xios_vmenu_opt_magenta
	dw xios_vmenu_opt_yellow
	dw xios_vmenu_opt_white
	dw 0000h					; Afslutning af optionsliste

; Item 5: Konsol-skærmblanking / timeout
vmenu_item_5:
	db 02h						; Farveattribut: Grøn (2)
	dw XIOS_CCB.blank_timeout			; CCB offset 0x83: Blanking timeout (minutter)
	dw xios_vmenu_str_blank				; Prompt: "Blank   "
	dw vmenu_action_item_5				; Handling: opdater CCB[CCB_BLANK_TIMEOUT]
vmenu_item_5_options:
	dw vmenu_num_str_space
	dw vmenu_num_str_1
	dw vmenu_num_str_2
	dw vmenu_num_str_3
	dw vmenu_num_str_4
	dw vmenu_num_str_5
	dw vmenu_num_str_6
	dw vmenu_num_str_7
	dw vmenu_num_str_8
	dw vmenu_num_str_9
	dw vmenu_num_str_10
	dw vmenu_num_str_11
	dw vmenu_num_str_12
	dw vmenu_num_str_13
	dw vmenu_num_str_14
	dw vmenu_num_str_15
	db 00h, 00h					; Tabel-afslutning (NUL-terminator)

; Tal-strenge (" 1".."15")
vmenu_num_str_1     db "1 "
vmenu_num_str_2     db "2 "
vmenu_num_str_3     db "3 "
vmenu_num_str_4     db "4 "
vmenu_num_str_5     db "5 "
vmenu_num_str_6     db "6 "
vmenu_num_str_7     db "7 "
vmenu_num_str_8     db "8 "
vmenu_num_str_9     db "9 "
vmenu_num_str_10    db "10"
vmenu_num_str_11    db "11"
vmenu_num_str_12    db "12"
vmenu_num_str_13    db "13"
vmenu_num_str_14    db "14"
vmenu_num_str_15    db "15"
vmenu_num_str_space db 9Bh, 20h

; Udskriv hele aktiv skærm (24/scroll-bund rækker + statuslinje) til printer ('~'-tast).
screen_dump_to_printer:
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (bx->flags & CCB_FLG_WINDOW)
	je screen_dump_to_printer__check_printer_status
	jmp near ptr conin_valid_con			;   return conin_valid_con();

screen_dump_to_printer__check_printer_status:
IF HAS_V31_EXT
	mov bx, [bx].XIOS_CCB.dri_ccb_sysdat
	mov si, [bx]
	mov dl, [si].DRI_CCB_T.c_ext_24
	push dx
	mov cl, 0A0h
	call rtm_process_svc_call
	mov si, offset boot_msg_printer_not_local
	or ax, ax
	pop dx
	jne screen_dump_to_printer__show_error_msg
	push dx
	mov cl, 0A1h
	call rtm_process_svc_call
	pop dx
	mov si, offset boot_msg_printer_reserved
	or ax, ax
	jne screen_dump_to_printer__show_error_msg
	call io_listst
	mov si, offset boot_msg_printer_not_ready
	or al, al
	je screen_dump_to_printer__show_error_msg
	mov bx, cs:[xios4_cur_window_ptr]
	mov cx, [bx].XIOS_CCB.scroll_bottom
	test cs:[xios4_window_clip_flag], 0FFh
	jne screen_dump_to_printer__print_row_loop
	mov bx, offset xios_vmenu_line_offsets
	mov cx, 18h

screen_dump_to_printer__print_row_loop:
	mov si, [bx]
	push bx
	push cx
	push ds
	mov ds, cs:[xios_sysdat_segment_ptr]
	call printer_print_line
	pop ds
	pop cx
	pop bx
	inc bx
	inc bx
	loop screen_dump_to_printer__print_row_loop
	mov bx, cs:[xios4_cur_window_ptr]
	cmp [bx].XIOS_CCB.scroll_bottom, 19h
	je screen_dump_to_printer__send_ff
	mov si, offset vmenu_line_render_buffer
	call printer_print_line

screen_dump_to_printer__send_ff:
	mov cl, 0Ch
	call printer_out_char

screen_dump_to_printer__wait_and_retry:
	mov cl, 9Fh
	call rtm_process_svc_call
	jmp near ptr conin_valid_con

screen_dump_to_printer__show_error_msg:
	call con_puts
	jmp short screen_dump_to_printer__wait_and_retry
ELSE
	mov bx, [bx].XIOS_CCB.dri_ccb_sysdat
	mov si, [bx]					; si = dri_ccb->c_owner
	mov dl, [si].DRI_CCB_T.c_ext_24			; dl = owner->printer_dev
	push dx
	mov cl, RTM_SVC_DEV_ACQUIRE
	call rtm_process_svc_call			; ax = rtm_svc(DEV_ACQUIRE, dl)
	mov cl, RTM_SVC_DEV_RELEASE
	call rtm_process_svc_call			; rtm_svc(DEV_RELEASE, dl)
	pop dx
	mov si, offset boot_msg_printer_reserved
	or ax, ax					; if (ax != 0)
	jne screen_dump_to_printer__show_error_msg	;   goto show_error(reserved_msg);
	push dx
	call io_listst					; al = io_listst(dl)
	pop dx
	mov si, offset boot_msg_printer_not_ready
	or al, al					; if (al == 0)
	je screen_dump_to_printer__show_error_msg	;   goto show_error(not_ready_msg);
	mov cl, 0Ch
	call printer_out_char				; printer_out_char('\f');
	mov bx, cs:[xios4_cur_window_ptr]
	mov cx, [bx].XIOS_CCB.scroll_bottom		; cx = cur_window->scroll_bottom
	test cs:[xios4_window_clip_flag], 0FFh		; if (!xios4_window_clip_flag) {
	jne screen_dump_to_printer__print_row_loop
	mov bx, offset xios_vmenu_line_offsets		;   bx = vmenu_line_offsets;
	mov cx, 18h					;   cx = 24; }

screen_dump_to_printer__print_row_loop:
	mov si, [bx]					; for (; cx > 0; cx--, bx += 2) {
	push bx
	push cx
	push ds
	mov ds, cs:[xios_sysdat_segment_ptr]
	call printer_print_line				;   printer_print_line(sysdat:si);
	pop ds
	pop cx
	pop bx
	inc bx
	inc bx
	loop screen_dump_to_printer__print_row_loop	; }
	mov si, offset vmenu_line_render_buffer
	call printer_print_line				; printer_print_line(status_line);

screen_dump_to_printer__wait_and_retry:
	mov cl, 9Fh
	call rtm_process_svc_call			; rtm_svc(0x9F)
	jmp near ptr conin_valid_con			; return conin_valid_con();

screen_dump_to_printer__show_error_msg:
	call con_puts					; con_puts(si);
	jmp short screen_dump_to_printer__wait_and_retry
ENDIF

; Udskriv én 80-tegns skærmlinje ved DS:SI (trimmer efterfølgende mellemrum + CR/LF).
printer_print_line:
	mov cx, 51h					; cx = 81
	mov bx, si
	add bx, 0A0h					; bx = si + 80 * 2 (slutning af linje)

printer_print_line__find_trailing_spaces:
	dec cx						; while (--cx > 0) {
IF HAS_V31_EXT
	jcxz printer_print_line__send_cr_lf
ELSE
	je printer_print_line__send_cr_lf
ENDIF
	dec bx
	dec bx
	cmp byte ptr [bx], ' '				;   if (*(bx -= 2) != ' ') break;
	je printer_print_line__find_trailing_spaces	; }

printer_print_line__output_line_chars:
	lodsw						; for (; cx > 0; cx--) {
	push cx
	push si
	mov cl, al
	call printer_out_char				;   printer_out_char(al);
	pop si
	pop cx
	loop printer_print_line__output_line_chars	; }

printer_print_line__send_cr_lf:
	mov cl, 0Dh
	call printer_out_char				; printer_out_char('\r');
	mov cl, 0Ah
	call printer_out_char				; printer_out_char('\n');
	ret

; Send ét tegn CL til printer-enhed DL (filtrerer 8-bit tegn til mellemrum efter NVRAM).
printer_out_char:
IF HAS_V31_EXT
	cmp cl, 0Dh
	je printer_out_char__do_output_char
	cmp cl, 0Ah
	je printer_out_char__do_output_char
	cmp cl, 0Ch
	je printer_out_char__do_output_char
	cmp cl, 20h
	jb printer_out_char__filter_special_char
	test cl, 80h
	je printer_out_char__do_output_char
	mov bx, offset xios_nvram_table
	test cs:[bx].NVRAM.printer_type, cl
	je printer_out_char__do_output_char

printer_out_char__filter_special_char:
	mov cl, 20h

printer_out_char__do_output_char:
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	db 86h, 0CAh					; xchg cl, dl (alt. encoding i v3.1)
	mov cx, 5
	call rtm_process_svc_call
	pop ds
	ret
ELSE
	test cl, 80h					; if (cl & 0x80) {
	je printer_out_char__do_output_char
	cmp dl, 1					;   if (dl == 1 || (nvram.printer_type & cl))
	je printer_out_char__filter_special_char
	mov bx, offset xios_nvram_table
	test cs:[bx].NVRAM.printer_type, cl
	je printer_out_char__do_output_char

printer_out_char__filter_special_char:
	mov cl, 20h					;     cl = ' '; }

printer_out_char__do_output_char:
	push dx
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	call io_list					; io_list(dl, cl);
	pop ds
	pop dx
	ret
ENDIF

; Vent på eller poll næste tastatur-/vindues-event (CL=0FEh/0FFh/0) -> AX.
ww_key:
	xor ah, ah
	mov al, cs:[kbd_event_flag]			; ax = kbd_event_flag
	cmp cl, 0FEh					; if (cl == 0xFE) return ax;
	je ww_key_ret
	jb ww_key__wait_key_event			; if (cl == 0xFF && al == 0) return 0;
	test al, al
	je ww_key_ret

ww_key__wait_key_event:
	mov dx, 18h
	call rtm_timer_wait				; rtm_timer_wait(0x18);
	mov cs:[kbd_event_flag], 0			; kbd_event_flag = 0;
	mov ax, word ptr cs:[kbd_char_buffer]		; return kbd_char_buffer;

ww_key_ret:
	ret

; DRI XIOS fn (IO_CONOUT): skriv tegn CL til virtuel konsol DL (eller AUX/net hvis >= NUM_VIR_CONS).
io_conout:
	cmp dl, NUM_VIR_CONS				; if (dl >= NUM_VIR_CONS)
	jb io_conout__valid_con
	jmp near ptr io_conout_aux_route		;   return io_conout_aux_route(cl, dl);

io_conout__valid_con:
	push es
	push ds
	pop es
	xor dh, dh
	mov bx, dx
	shl bx, 1
	mov bx, word ptr cs:[bx + xios_ccb_table]	; bx = xios_ccb_table[dl]
	call [bx].XIOS_CCB.esc_handler			; bx->esc_handler(cl);
	mov ax, cs:[crt_blank_timeout_sec]
	mov cs:[crt_blank_countdown], ax		; crt_blank_countdown = crt_blank_timeout_sec;
	pop es
	ret

; Standard tegnbehandler for CCB BX: styrer kontroltegn, ESC, linjeskift og almindelige tegn.
crt_char_handler:
	cmp cl, ' '					; if (cl >= ' ') goto printable;
	jae crt_char_handler__handle_printable_char
	cmp cl, 0					; if (cl == 0) return;
	jne crt_char_handler__handle_control_char
	ret

crt_char_handler__handle_control_char:
	cmp cl, 0Dh					; if (cl == '\r') return home_row();
	jne crt_char_handler__handle_linefeed
	jmp near ptr crt_cursor_home_row

crt_char_handler__handle_linefeed:
	cmp cl, 0Ah					; if (cl == '\n') {
	jne crt_char_handler__handle_backspace
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW
	jne crt_char_handler__linefeed_graphics
	call crt_cursor_down				;   crt_cursor_down();
	jmp near ptr crt_update_cursor			;   return update_cursor(); }

crt_char_handler__linefeed_graphics:
	call crt_hide_cursor_graphics			;   /* grafik-tilstand */
	call crt_cursor_down
	jmp near ptr crt_draw_cursor_graphics

crt_char_handler__handle_backspace:
	cmp cl, 8					; if (cl == '\b') {
	jne crt_char_handler__handle_esc_char
	dec [bx].XIOS_CCB.row				;   if (--col < 0) {
	jns crt_char_handler__cursor_home_or_update
	mov ax, [bx].XIOS_CCB.max_col
	mov [bx].XIOS_CCB.row, ax			;     col = max_col;
	dec [bx].XIOS_CCB.col				;     if (--row < 0) return home();
	jns crt_char_handler__cursor_home_or_update
	jmp near ptr crt_cursor_home			;   } }

crt_char_handler__cursor_home_or_update:
	jmp near ptr crt_update_cursor

crt_char_handler__handle_esc_char:
	cmp cl, 1Bh					; if (cl == ESC) {
	jne crt_char_handler__handle_bell_char
	mov [bx].XIOS_CCB.esc_handler, offset crt_esc_dispatch_normal	;   esc_handler = esc_normal;
	ret						;   return; }

crt_char_handler__handle_bell_char:
	cmp cl, 7					; if (cl == '\a') {
	jne crt_char_handler__handle_printable_char
IF XIOS_VER GE 230
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_INACTIVE	;   if (!INACTIVE) crt_timer_flag++;
ELSE
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	;   if (!WINDOW) crt_timer_flag++;
ENDIF
	jne crt_char_handler__ret
	inc cs:[crt_timer_flag]
crt_char_handler__ret:
	ret						; }

crt_char_handler__handle_printable_char:
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (WINDOW) goto graphics_char;
	jne short crt_char_handler__write_graphics_char
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_ATTR_DIRTY	; if (ATTR_DIRTY)
	je crt_char_handler__check_nondisp_mode
	call crt_get_char_attr				;   crt_get_char_attr();

crt_char_handler__check_nondisp_mode:
	test [bx].XIOS_CCB.flags, CCB_FLG_NONDISP	; if (NONDISP) cl = ' ';
	je crt_char_handler__write_to_buffer
	mov cl, 20h

crt_char_handler__write_to_buffer:
	mov di, [bx].XIOS_CCB.line_table
	mov ch, [bx].XIOS_CCB.attr
	push es
	mov es, cs:[xios_sysdat_segment_ptr]
	mov es:[di], cx					; *bx->line_table = (attr << 8) | cl
	test cs:[xios4_window_clip_flag], 0FFh		; if (!xios4_window_clip_flag) {
	jne crt_char_handler__advance_and_update_cursor
	call ccb_acquire_lock				;   ccb_acquire_lock();
	mov dh, byte ptr [bx].XIOS_CCB.col
	mov dl, byte ptr [bx].XIOS_CCB.row
	call crt_calc_screen_offset
	add ax, [bx].XIOS_CCB.vram_origin
	xchg si, ax					;   si = screen_offset(col, row) + vram_origin
	call window_check_point_inside			;   if (!point_inside(si)) goto unlock;
	jb crt_char_handler__release_lock
; --- Chunk 3: Virtuel konsol-opslag for skærmposition (CS:14F6, +3 B) ---
IF NUM_VIR_CONS EQ 4
	mov al, cs:[si + xios4_clip_map]		; Slå op i klippekort for skærmposition (0000093E)
ELSE
	mov al, 1					; Konsol 0 er altid synlig og fuld skærm i XIOS1
ENDIF
	call window_zorder_lookup
	cmp al, [bx].XIOS_CCB.con_idx			;   if (zorder(clip[si]) == bx->con_idx) {
	jne crt_char_handler__release_lock
	shl si, 1
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_INACTIVE
	je crt_char_handler__store_char_data
	cmp cs:[xios_is_color_display], 0FFh		;     if (INACTIVE && color_display)
	jne crt_char_handler__store_char_data
	and ch, 87h					;       ch = (ch & 0x87) | 8; /* dæmp intensitet */
	or ch, 8

crt_char_handler__store_char_data:
	mov es:[si], cx					;     vram[si] = cx; }

crt_char_handler__release_lock:
	mov [bx].XIOS_CCB.active, 0			;   bx->active = 0; }


crt_char_handler__advance_and_update_cursor:
	pop es
	call crt_cursor_advance_col			; crt_cursor_advance_col();
	jmp near ptr crt_update_hw_cursor		; return crt_update_hw_cursor();

crt_char_handler__write_graphics_char:
	mov ax, [bx].XIOS_CCB.col
	mov dx, [bx].XIOS_CCB.row
	call crt_render_char_bitmap			; crt_render_char_bitmap(col, row, cl);
	call crt_cursor_advance_col			; crt_cursor_advance_col();
	jmp near ptr crt_draw_cursor_graphics		; return crt_draw_cursor_graphics();

; Ryk markør én kolonne frem (højre) og rul/ombryd linje hvis CCB_WRAP_COL nås.
crt_cursor_advance_col:
	add [bx].XIOS_CCB.line_table, 2			; bx->line_table += 2;
	mov ax, [bx].XIOS_CCB.row
	inc ax						; col = bx->row + 1;
	cmp al, [bx].XIOS_CCB.wrap_col			; if (col >= bx->wrap_col) {
	jb crt_cursor_store_col
	sub [bx].XIOS_CCB.line_table, 2			;   bx->line_table -= 2;
	dec ax						;   col--;
	test [bx].XIOS_CCB.flags, CCB_FLG_NOWRAP	;   if (bx->flags & CCB_FLG_NOWRAP) return;
	jne crt_cursor_store_col
	call crt_cursor_down				;   crt_cursor_down();

crt_cursor_col_zero:
	mov si, [bx].XIOS_CCB.col
	shl si, 1
	mov si, [bx + si]
	mov [bx].XIOS_CCB.line_table, si		;   bx->line_table = bx->rows[bx->col];
	xor ax, ax					;   col = 0; }

crt_cursor_store_col:
	mov [bx].XIOS_CCB.row, ax			; bx->row = col;
	ret

; Genaktiver skærm efter blanking og send tegn gennem normal tegnbehandler.
crt_esc_dispatch_reset:
	call crt_unblank_screen				; crt_unblank_screen();
	mov [bx].XIOS_CCB.esc_handler, offset crt_char_handler	; bx->esc_handler = crt_char_handler;
	jmp near ptr crt_char_handler			; return crt_char_handler(cl);

; Håndter første byte efter ESC: nulstil handler og opslag i crt_esc_table.
crt_esc_dispatch_normal:
	mov [bx].XIOS_CCB.esc_handler, offset crt_char_handler	; bx->esc_handler = crt_char_handler;
	mov di, offset crt_esc_table
	mov al, cl
	call crt_dispatch_esc_char			; crt_esc_jump_table[lookup(al)]();
crt_esc_jump_table:
	; --- Escape sequence jump table ---
	dw crt_esc_default_ret, crt_esc_254_rest_fkeys, crt_esc_253_save_fkeys, crt_esc_7_fkey_exp_on, crt_esc_6_fkey_exp_off, crt_esc_247_underl_on, crt_esc_246_underl_off, crt_esc_245_line_scroll
	dw crt_esc_244_soft_scroll, crt_esc_243_cur_shape, crt_esc_242_cur_steady, crt_esc_241_cur_blink
IF HAS_V31_EXT
	dw crt_esc_239_fkey_exp_on, crt_esc_238_fkey_exp_off, crt_esc_240_fkey_term
ENDIF
	dw crt_esc_7_fkey_exp_on, crt_esc_6_fkey_exp_off, crt_esc_3_restore_attrs, crt_esc_2_save_attrs
	dw crt_esc_1_24_lines, crt_esc_0_25_lines, crt_esc_gt_scroll_dn, crt_esc_lt_scroll_up, crt_esc_colon_prog_fkeys, crt_esc_z_reset_attrs, crt_esc_x_nondisp_off, crt_esc_w_wrap_off
	dw crt_esc_v_wrap_on, crt_esc_u_intensify_off, crt_esc_r_intensify_on, crt_esc_t_blink_off, crt_esc_s_blink_on, crt_esc_q_reverse_off, crt_esc_p_reverse_on, crt_esc_o_erase_bol
	dw crt_esc_f_cur_off, crt_esc_e_cur_on, crt_esc_l_erase_line, crt_esc_k_restore_cursor, crt_esc_j_save_cursor, crt_esc_i_nondisp_on, crt_esc_h_underline_off, crt_esc_g_underline_on
	dw crt_esc_f_cur_off, crt_esc_e_cur_on, crt_esc_d_erase_bos, crt_esc_c_bg_color, crt_esc_b_fg_color, crt_esc_a_ignored, crt_esc_Y_pos_cursor, crt_esc_Q_std_cset
	dw crt_esc_P_alt_cset, crt_esc_O_ins_char, crt_esc_N_del_char, crt_esc_M_del_line, crt_esc_L_ins_line, crt_esc_K_erase_eol, crt_esc_J_erase_eos, crt_esc_I_rev_index
	dw crt_esc_E_cls, crt_esc_A_up, crt_esc_B_down, crt_esc_D_back, crt_esc_C_fwd, crt_esc_H_home
crt_esc_table:
	; --- Escape sequence character table (Pascal-længde først) ---
IF HAS_V31_EXT
	db "@HCDBAEIJKLMNOPQYabcdefghijklmnopqstruvwxz:<>012367", 0EEh, 0EFh, 0F0h, 0F1h, 0F2h, 0F3h, 0F4h, 0F5h, 0F6h, 0F7h, 0FBh, 0FCh, 0FDh, 0FEh
ELSE
	db "=HCDBAEIJKLMNOPQYabcdefghijklmnopqstruvwxz:<>012367", 0F1h, 0F2h, 0F3h, 0F4h, 0F5h, 0F6h, 0F7h, 0FBh, 0FCh, 0FDh, 0FEh
ENDIF
; ESC H - Cursor Home (s. 51 / App. F): Flyt cursor til øverste venstre hjørne
crt_esc_H_home:
	jmp near ptr crt_cursor_home			; return crt_cursor_home();

; ESC C - Cursor Forward (s. 51 / App. F): Flyt cursor en kolonne frem (højre)
crt_esc_C_fwd:
	mov dx, [bx].XIOS_CCB.row
	cmp dx, [bx].XIOS_CCB.max_col			; if (col == max_col) return update_cursor();
	je crt_esc_update_cursor
	inc dx
	mov [bx].XIOS_CCB.row, dx			; bx->row = col + 1;
	jmp near ptr crt_update_cursor			; return crt_update_cursor();

; ESC D - Cursor Backward (s. 51 / App. F): Flyt cursor en kolonne tilbage (venstre)
crt_esc_D_back:
	dec [bx].XIOS_CCB.row				; if (--bx->row >= 0)
	jns crt_esc_update_cursor			;   return crt_update_cursor();
	inc [bx].XIOS_CCB.row				; bx->row++;
	ret

; ESC B - Cursor Down (s. 51 / App. F): Flyt cursor en linje ned
crt_esc_B_down:
	jmp near ptr crt_cursor_next_row		; return crt_cursor_next_row();

; ESC A - Cursor Up (s. 50 / App. F): Flyt cursor en linje op
crt_esc_A_up:
	dec [bx].XIOS_CCB.col				; if (--bx->col >= 0)
	jns crt_esc_update_cursor			;   return crt_update_cursor();
	inc [bx].XIOS_CCB.col				; bx->col++;
	ret

; ESC I - Reverse Index (s. 51 / App. F): Cursor op; ruller skærm ned ved øverste linje
crt_esc_I_rev_index:
	mov si, [bx].XIOS_CCB.col
	test si, si					; if (bx->col != 0)
	jne crt_esc_A_up				;   return crt_esc_A_up();
	call crt_scroll_lines_down			; crt_scroll_lines_down(0);

crt_esc_update_cursor:
	jmp near ptr crt_update_cursor			; return crt_update_cursor();

; ESC E - Clear Screen, Cursor Home (s. 51 / App. F): Ryd skærm og sæt cursor til (0,0)
crt_esc_E_cls:
IF XIOS_VER GE 230
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (!(bx->flags & CCB_FLG_WINDOW)) {
	jne crt_esc_cls_home
ENDIF
IF HAS_V31_EXT
	call palette_init_default_colors
ELSE
	call palette_init_default_colors		;   palette_init_default_colors();
ENDIF
	mov al, [bx].XIOS_CCB.char_attr
	call crt_set_char_attr				;   crt_set_char_attr(bx->char_attr); }

crt_esc_cls_home:
	call crt_cursor_home				; crt_cursor_home();
; ESC J - Erase to End of Screen (s. 51 / App. F): Slet fra cursor til skærmens slutning
crt_esc_J_erase_eos:
	mov si, [bx].XIOS_CCB.col			; si = bx->col;
crt_esc_J_erase_eos__next_line:
	inc si						; if (++si != bx->scroll_bottom)
	cmp si, [bx].XIOS_CCB.scroll_bottom
	je crt_esc_J_erase_eos__done
	mov dx, [bx].XIOS_CCB.scroll_bottom
	call crt_clear_line_loop			;   crt_clear_line_loop(si, scroll_bottom); /* call 0x1ABF / 0x1B09 */
crt_esc_J_erase_eos__done:
; ESC K - Erase to End of Line (s. 51 / App. F): Slet fra cursor til linjens slutning
crt_esc_K_erase_eol:
	mov cx, [bx].XIOS_CCB.max_col
	mov dx, [bx].XIOS_CCB.row
	jmp near ptr crt_erase_to_eol_entry		; return crt_erase_to_eol(col, max_col); /* jmp 0x1A8E / 0x1AD8 */

; ESC L - Insert Line (s. 52 / App. F): Indsæt blank linje ved cursorposition
crt_esc_L_ins_line:
	call crt_hide_cursor_graphics			; crt_hide_cursor_graphics(); /* call 0x1EB4 / 0x1EFE */
	mov si, [bx].XIOS_CCB.col
	call crt_scroll_lines_down			; crt_scroll_lines_down(bx->col); /* call 0x1B4F / 0x1B99 */
	call crt_cursor_col_zero			; crt_cursor_col_zero(); /* call 0x1550 / 0x159A */
	jmp near ptr crt_update_cursor_dispatch		; return crt_update_cursor_dispatch(); /* jmp 0x1A85 / 0x1ACF */

; ESC M - Delete Line (s. 52 / App. F): Slet linjen ved cursorposition
crt_esc_M_del_line:
	call crt_hide_cursor_graphics			; crt_hide_cursor_graphics(); /* call 0x1EB4 / 0x1EFE */
	mov si, [bx].XIOS_CCB.col
	call crt_scroll_lines_up			; crt_scroll_lines_up(bx->col); /* call 0x1B26 / 0x1B70 */
	call crt_cursor_col_zero			; crt_cursor_col_zero(); /* call 0x1550 / 0x159A */
	jmp near ptr crt_update_cursor_dispatch		; return crt_update_cursor_dispatch(); /* jmp 0x1A85 / 0x1ACF */

; ESC O - Insert Character (s. 52 / App. F): Indsæt mellemrum ved cursor, skub linjen til højre
crt_esc_O_ins_char:
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (bx->flags & CCB_FLG_WINDOW) return;
	jne crt_esc_ret_stub
	mov si, [bx].XIOS_CCB.col
	shl si, 1
	mov si, [bx + si]
	mov ax, [bx].XIOS_CCB.max_col
	shl ax, 1
	add si, ax					; di = &line[max_col]; si = di - 2;
	mov di, si
	dec si
	dec si
	std						; /* baglæns kopiering (højre-forskydning) */
	jmp short crt_line_shift_and_blank

; ESC N - Delete Character (s. 52 / App. F): Slet tegn ved cursor, træk resten til venstre
crt_esc_N_del_char:
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (bx->flags & CCB_FLG_WINDOW) return;
	jne crt_esc_ret_stub
	mov si, [bx].XIOS_CCB.line_table		; di = line_table; si = di + 2;
	mov di, si
	inc si
	inc si

crt_line_shift_and_blank:
	mov cx, [bx].XIOS_CCB.max_col
	mov dx, [bx].XIOS_CCB.row
	sub cx, dx					; cx = max_col - col
	push es
	mov es, cs:[xios_sysdat_segment_ptr]
	rep movs word ptr es:[di], word ptr es:[si]	; memmove(di, si, cx * 2);
	mov al, 20h
	mov ah, [bx].XIOS_CCB.attr
	stosw						; *di = (bx->attr << 8) | ' ';
	pop es
	cld
	jmp near ptr window_repaint_contents		; return window_repaint_contents();

; ESC P - Select Alternative Character Set (s. 51 / App. F): Vælg alternativt tegnsæt
crt_esc_P_alt_cset:
	or [bx].XIOS_CCB.attr, CCB_ATTR_ALT_CHARSET	; bx->attr |= CCB_ATTR_ALT_CHARSET;

crt_esc_ret_stub:
	ret

; ESC Q - Select Standard Character Set (s. 52 / App. F): Vælg standard tegnsæt
crt_esc_Q_std_cset:
	and [bx].XIOS_CCB.attr, (NOT CCB_ATTR_ALT_CHARSET) AND 0FFh	; bx->attr &= ~CCB_ATTR_ALT_CHARSET;
	ret

; ESC a - Ignored (s. 53 / App. F): Ingen funktion (ignoreres)
crt_esc_a_ignored:
	mov [bx].XIOS_CCB.esc_handler, offset crt_esc_finish	; /* slug næste parameterbyte */
	ret

; ESC b - Set Foreground Colour (s. 53 / App. F): Opsæt handler til modtagelse af forgrundsfarve
crt_esc_b_fg_color:
	mov [bx].XIOS_CCB.esc_handler, offset crt_esc_bg_color_val	; bx->esc_handler = crt_esc_bg_color_val;
	ret

; ESC c - Set Background Colour (s. 54 / App. F): Opsæt handler til modtagelse af baggrundsfarve
crt_esc_c_bg_color:
	mov [bx].XIOS_CCB.esc_handler, offset crt_esc_fg_color_val	; bx->esc_handler = crt_esc_fg_color_val;
	ret

; ESC d - Erase Beginning of Screen (s. 54 / App. F): Slet fra skærmstart til cursor
crt_esc_d_erase_bos:
	xor si, si
	mov dx, [bx].XIOS_CCB.col
	or dx, dx					; if (bx->col != 0)
	je crt_esc_o_erase_bol
	call crt_clear_line_loop			;   crt_clear_line_loop(0, bx->col);

; ESC o - Erase Beginning of Line (s. 56 / App. F): Slet fra linjestart til cursor
crt_esc_o_erase_bol:
	xor dx, dx
	mov cx, [bx].XIOS_CCB.row
	jmp near ptr crt_erase_to_eol_entry		; return crt_erase_to_eol(0, bx->row);

; ESC e / ESC m - Enable Cursor (s. 54, 55 / App. F): Gør tekstcursoren synlig
crt_esc_e_cur_on:
	test [bx].XIOS_CCB.flags, CCB_FLG_CUR_OFF	; if (!(bx->flags & CCB_FLG_CUR_OFF)) return;
	je crt_esc_cur_ret
	and [bx].XIOS_CCB.flags, (NOT CCB_FLG_CUR_OFF) AND 0FFFFh	; bx->flags &= ~CCB_FLG_CUR_OFF;
	jmp near ptr crt_update_cursor_dispatch		; return crt_update_cursor_dispatch();

; ESC f / ESC n - Disable Cursor (s. 54, 56 / App. F): Skjul tekstcursoren
crt_esc_f_cur_off:
	test [bx].XIOS_CCB.flags, CCB_FLG_CUR_OFF	; if (bx->flags & CCB_FLG_CUR_OFF) return;
	jne crt_esc_cur_ret
	call crt_hide_cursor_graphics			; crt_hide_cursor_graphics();
	or [bx].XIOS_CCB.flags, CCB_FLG_CUR_OFF		; bx->flags |= CCB_FLG_CUR_OFF;
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_INACTIVE	; if (!(bx->flags & CCB_FLG_INACTIVE))
	jne crt_esc_cur_ret
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh	;   crt_cursor_col_cache = 0xFFFF;

crt_esc_cur_ret:
	ret

; ESC j - Save Cursor Position (s. 55 / App. F): Gem aktuel cursorposition i CCB
crt_esc_j_save_cursor:
	mov al, byte ptr [bx].XIOS_CCB.row
	mov ah, byte ptr [bx].XIOS_CCB.col
	mov [bx].XIOS_CCB.saved_col, ax			; bx->saved_pos = (col, row);
	ret

; ESC k - Restore Cursor Position (s. 55 / App. F): Gendan gemt cursorposition fra CCB
crt_esc_k_restore_cursor:
	xor ax, ax
	xchg [bx].XIOS_CCB.saved_col, ax		; ax = bx->saved_pos; bx->saved_pos = 0;
	mov byte ptr [bx].XIOS_CCB.row, al
	mov byte ptr [bx].XIOS_CCB.col, ah
	jmp near ptr crt_update_cursor			; return crt_update_cursor();

; ESC l - Erase Line (s. 55 / App. F): Slet hele den aktuelle linje
crt_esc_l_erase_line:
	mov si, [bx].XIOS_CCB.col
	jmp near ptr crt_clear_line_range		; return crt_clear_line_range(bx->col);

; ESC g - Enter Underline Mode (s. 55 / App. F): Aktiver understregning
crt_esc_g_underline_on:
	or [bx].XIOS_CCB.attr, CCB_ATTR_UNDERLINE	; bx->attr |= CCB_ATTR_UNDERLINE;
	ret

; ESC h - Exit Underline Mode (s. 55 / App. F): Deaktiver understregning
crt_esc_h_underline_off:
	and [bx].XIOS_CCB.attr, (NOT CCB_ATTR_UNDERLINE) AND 0FFh	; bx->attr &= ~CCB_ATTR_UNDERLINE;
	ret

; ESC p - Enter Reverse Video Mode (s. 56 / App. F): Aktiver invers video
crt_esc_p_reverse_on:
	or [bx].XIOS_CCB.flags, CCB_FLG_REVERSE		; bx->flags |= CCB_FLG_REVERSE;
	jmp short crt_esc_apply_reverse_attr

; ESC q - Exit Reverse Video Mode (s. 56 / App. F): Deaktiver invers video
crt_esc_q_reverse_off:
	and [bx].XIOS_CCB.flags, (NOT CCB_FLG_REVERSE) AND 0FFFFh	; bx->flags &= ~CCB_FLG_REVERSE;

crt_esc_apply_reverse_attr:
	mov al, [bx].XIOS_CCB.char_attr
	jmp near ptr crt_set_char_attr			; return crt_set_char_attr(bx->char_attr);

; ESC s - Enter Blink Mode (s. 57 / App. F): Aktiver blinkende tekst
crt_esc_s_blink_on:
	or [bx].XIOS_CCB.attr, CCB_ATTR_BLINK		; bx->attr |= CCB_ATTR_BLINK;
	ret

; ESC t - Exit Blink Mode (s. 57 / App. F): Deaktiver blinkende tekst
crt_esc_t_blink_off:
	and [bx].XIOS_CCB.attr, (NOT CCB_ATTR_BLINK) AND 0FFh	; bx->attr &= ~CCB_ATTR_BLINK;
	ret

; ESC i - Enter Non-Displayed Mode (s. 55 / App. F): Skjul output (usynlig skrift)
crt_esc_i_nondisp_on:
	or [bx].XIOS_CCB.flags, CCB_FLG_NONDISP		; bx->flags |= CCB_FLG_NONDISP;
	ret

; ESC x - Exit Non-Displayed Mode (s. 57 / App. F): Deaktiver usynlig skrift
crt_esc_x_nondisp_off:
	and [bx].XIOS_CCB.flags, (NOT CCB_FLG_NONDISP) AND 0FFFFh	; bx->flags &= ~CCB_FLG_NONDISP;
	ret

; ESC z - Reset Attributes (s. 57 / App. F): Nulstil alle visningsattributter til standard
crt_esc_z_reset_attrs:
	and [bx].XIOS_CCB.flags, (NOT (CCB_FLG_NOWRAP OR CCB_FLG_CUR_OFF OR CCB_FLG_REVERSE OR CCB_FLG_CHARCONV OR CCB_FLG_NONDISP)) AND 0FFFFh
	and [bx].XIOS_CCB.attr, (NOT (CCB_ATTR_UNDERLINE OR CCB_ATTR_ALT_CHARSET OR CCB_ATTR_BLINK)) AND 0FFh
IF HAS_V31_EXT
	mov byte ptr [bx + 94h], 0
ENDIF
	mov [bx].XIOS_CCB.scan_ctrl, 0F8h		; bx->scan_ctrl = 0xF8;
	mov al, [bx].XIOS_CCB.video_mode
	ror al, 4
	call crt_set_char_attr				; crt_set_char_attr(rol4(bx->video_mode));
	jmp near ptr crt_update_cursor_dispatch		; return crt_update_cursor_dispatch();

; ESC r - Enter Intensify Mode (s. 56 / App. F): Aktiver fremhævet / høj intensitet
crt_esc_r_intensify_on:
	mov al, [bx].XIOS_CCB.char_attr
	or al, 80h					; al = bx->char_attr | 0x80;
	jmp short crt_set_char_attr

; ESC u - Exit Intensify Mode (s. 57 / App. F): Deaktiver fremhævet / høj intensitet
crt_esc_u_intensify_off:
	mov al, [bx].XIOS_CCB.char_attr
	and al, 7Fh					; al = bx->char_attr & 0x7F;
	jmp short crt_set_char_attr

; Sæt forgrunds-/baggrundsnibble i CCB_CHAR_ATTR og markér CCB_FLG_ATTR_DIRTY.
crt_set_color_attr:
	mov al, [bx].XIOS_CCB.char_attr
	and al, 0Fh
	or al, cl					; al = (bx->char_attr & 0x0F) | cl;

crt_set_char_attr:
	mov [bx].XIOS_CCB.char_attr, al			; bx->char_attr = al;
	or byte ptr [bx].XIOS_CCB.flags, CCB_FLG_ATTR_DIRTY	; bx->flags |= CCB_FLG_ATTR_DIRTY;
	ret

; Synkroniser CCB_CHAR_ATTR mod CCB-palet (og opdatér HW-palet ved ny farve).
crt_get_char_attr:
	and byte ptr [bx].XIOS_CCB.flags, (NOT CCB_FLG_ATTR_DIRTY) AND 0FFh	; bx->flags &= ~CCB_FLG_ATTR_DIRTY;
	mov al, [bx].XIOS_CCB.char_attr
	test [bx].XIOS_CCB.flags, CCB_FLG_REVERSE	; if (bx->flags & CCB_FLG_REVERSE)
	je crt_get_char_attr__scan_palette_entries
	ror al, 4					;   al = swap_nibbles(al);

crt_get_char_attr__scan_palette_entries:
	push cx
	push di
	lea di, [bx].XIOS_CCB.palette
	mov cx, [bx].XIOS_CCB.palette_size
	mov dx, cx
	repne scasb					; søg efter al i bx->palette[0..palette_size-1]
	pushf
	inc cx
	sub dx, cx					; dx = fundet indeks (eller palette_size - 1)
	popf
	je crt_get_char_attr__update_ccb_attr_byte	; if (fundet) goto update_attr;
	cmp [bx].XIOS_CCB.palette_size, 10h		; if (palette_size == 16) { /* palet fuld */
	jne crt_get_char_attr__add_new_palette_entry
	mov al, [bx].XIOS_CCB.attr
	cbw
	shr ax, 3
	xchg si, ax
	mov al, [bx + si].XIOS_CCB.palette
	mov [bx].XIOS_CCB.char_attr, al			;   bx->char_attr = bx->palette[bx->attr >> 3];
	and [bx].XIOS_CCB.flags, (NOT CCB_FLG_REVERSE) AND 0FFFFh	;   bx->flags &= ~CCB_FLG_REVERSE;
	jmp short crt_get_char_attr__char_attr_ret	;   return; }

crt_get_char_attr__add_new_palette_entry:
	inc dx						; dx = ny paletindgang
	mov [di], al					; bx->palette[dx] = al;
	inc [bx].XIOS_CCB.palette_size			; bx->palette_size++;
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_INACTIVE	; if (!(bx->flags & CCB_FLG_INACTIVE)) {
	jne crt_get_char_attr__update_ccb_attr_byte
IF HAS_V31_EXT
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	je crt_get_char_attr__write_hw_palette
	call palette_translate_mono_color
crt_get_char_attr__write_hw_palette:
ELSE
	call palette_translate_mono_color		;   al = palette_translate_mono_color(al);
ENDIF
	mov cx, dx
	shl dx, 2
	add dx, 180h					;   port = 0x180 + (idx << 2);
	out dx, al					;   outb(port, al);
	inc dx
	inc dx
	out dx, al					;   outb(port + 2, al); }
	mov dx, cx

crt_get_char_attr__update_ccb_attr_byte:
	shl dl, 3
	mov al, [bx].XIOS_CCB.attr
	and al, 7
	or al, dl
	mov [bx].XIOS_CCB.attr, al			; bx->attr = (bx->attr & 7) | (dx << 3);

crt_get_char_attr__char_attr_ret:
	pop di
	pop cx
	ret

; ESC v - Wrap at End of Line (s. 57 / App. F): Aktiver automatisk linjeskift ved kant
crt_esc_v_wrap_on:
	and [bx].XIOS_CCB.flags, (NOT CCB_FLG_NOWRAP) AND 0FFFFh	; bx->flags &= ~CCB_FLG_NOWRAP;
	ret

; ESC w - Discard at End of Line (s. 57 / App. F): Kassér tegn ud over højre margin
crt_esc_w_wrap_off:
	or [bx].XIOS_CCB.flags, CCB_FLG_NOWRAP		; bx->flags |= CCB_FLG_NOWRAP;
	ret

; ESC < - Scroll Window Up (s. 61 / App. F): Rul angivet vinduesudsnit op
crt_esc_lt_scroll_up:
	mov word ptr [bx].XIOS_CCB.esc_param_fn, offset crt_window_scroll_up_helper	; esc_param_fn = scroll_up;
	jmp short crt_esc_set_scroll_range_handler

; ESC > - Scroll Window Down (s. 61 / App. F): Rul angivet vinduesudsnit ned
crt_esc_gt_scroll_dn:
	mov word ptr [bx].XIOS_CCB.esc_param_fn, offset crt_window_scroll_down_helper	; esc_param_fn = scroll_dn;

crt_esc_set_scroll_range_handler:
	mov [bx].XIOS_CCB.esc_handler, offset crt_esc_scroll_start_row	; bx->esc_handler = scroll_start_row;
	ret

; ESC 0 - Status Line Off / 25 Line Mode (s. 58 / App. F): 25-linjers skærmtilstand
crt_esc_0_25_lines:
IF XIOS_VER GE 230
	mov si, 18h
	call crt_clear_line_range			; crt_clear_line_range(24);
	call ccb_acquire_lock				; ccb_acquire_lock();
	call rtm_delay_1_tick
ELSE
	call ccb_acquire_lock				; ccb_acquire_lock();
	call rtm_delay_1_tick
	mov si, 18h
	call crt_clear_line_range			; crt_clear_line_range(24);
ENDIF
	mov ax, 19h
	call crt_update_scroll_bottom			; crt_update_scroll_bottom(25);
	mov [bx].XIOS_CCB.active, 0			; bx->active = 0;
	ret

; ESC 1 - Status Line On / 24 Line Mode (s. 58 / App. F): 24-linjers skærmtilstand
crt_esc_1_24_lines:
	call ccb_acquire_lock				; ccb_acquire_lock();
	call rtm_delay_1_tick
	cmp [bx].XIOS_CCB.col, 18h			; if (bx->col == 24) {
	jne crt_esc_1_24_lines__set_24_lines
	dec [bx].XIOS_CCB.col				;   bx->col--;
IF XIOS_VER GE 230
	mov [bx].XIOS_CCB.active, 0			;   bx->active = 0;
ENDIF
	call crt_update_cursor				;   crt_update_cursor(); }

crt_esc_1_24_lines__set_24_lines:
	mov ax, 18h
	call crt_update_scroll_bottom			; crt_update_scroll_bottom(24);
	mov [bx].XIOS_CCB.active, 0			; bx->active = 0;
	ret

; Skift bundlinje for rulning (24 el. 25 linjer) og genopfrisk display-buffere.
crt_update_scroll_bottom:
	mov [bx].XIOS_CCB.scroll_bottom, ax		; bx->scroll_bottom = ax;
IF XIOS_VER GE 230
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_INACTIVE OR CCB_FLG_WINDOW OR CCB_FLG_CLIPPED
ELSE
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_INACTIVE OR CCB_FLG_CLIPPED
ENDIF
	jne crt_update_scroll_bottom__ret		; if (INACTIVE | WINDOW | CLIPPED) return;
	call crt_refresh_all_lines			; crt_refresh_all_lines();
	xor byte ptr cs:[crt_line_buf_toggle], 80h	; /* skift aktiv 82730 DMA-linjebuffer */
	call rtm_delay_1_tick
crt_update_scroll_bottom__ret:
	ret

; ESC 2 - Save Current Attributes (s. 58 / App. F): Gem aktuelle attributter i CCB
crt_esc_2_save_attrs:
	mov ax, [bx].XIOS_CCB.flags
	mov al, [bx].XIOS_CCB.attr
	mov [bx].XIOS_CCB.saved_flags, ax		; bx->saved_flags = (flags & 0xFF00) | attr;
	mov al, [bx].XIOS_CCB.char_attr
	mov [bx].XIOS_CCB.saved_attr, al		; bx->saved_attr = bx->char_attr;
	ret

; ESC 3 - Restore Attributes (s. 58 / App. F): Gendan gemte attributter fra CCB
crt_esc_3_restore_attrs:
	mov ax, [bx].XIOS_CCB.saved_flags
	mov [bx].XIOS_CCB.attr, al			; bx->attr = lo(saved_flags);
	mov al, byte ptr [bx].XIOS_CCB.flags
	mov [bx].XIOS_CCB.flags, ax			; bx->flags = (saved_flags & 0xFF00) | lo(flags);
	mov al, [bx].XIOS_CCB.saved_attr
	call crt_set_char_attr				; crt_set_char_attr(bx->saved_attr);
IF HAS_V31_EXT
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_INACTIVE
	jz crt_esc_3_restore_attrs__v31_refresh
	ret
crt_esc_3_restore_attrs__v31_refresh:
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh
	jmp near ptr crt_update_cursor_dispatch
ELSE
IF XIOS_VER GE 230
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_INACTIVE	; if (INACTIVE) return;
	je crt_esc_3_restore_attrs__restore_hw_cursor
	ret

crt_esc_3_restore_attrs__restore_hw_cursor:
ENDIF
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh	; crt_cursor_col_cache = 0xFFFF;
	jmp near ptr crt_update_cursor_dispatch		; return crt_update_cursor_dispatch();
ENDIF
IF HAS_V31_EXT
crt_esc_240_fkey_term:
	mov [bx].XIOS_CCB.esc_handler, offset crt_esc_fkey_term_val
	ret

crt_esc_238_fkey_exp_off:
	or [bx].XIOS_CCB.flags, 2000h
	ret

crt_esc_239_fkey_exp_on:
	and [bx].XIOS_CCB.flags, (NOT 2000h) AND 0FFFFh
	ret
ENDIF

; ESC 241 (0xF1) - Set Blinking Cursor (s. 62 / App. F): Sæt cursoren til at blinke
crt_esc_241_cur_blink:
	mov al, 1					; return vmenu_action_item_1(1);
	jmp near ptr vmenu_action_item_1

; ESC 242 (0xF2) - Set Non-Blinking Cursor (s. 62 / App. F): Sæt cursoren til fast lys
crt_esc_242_cur_steady:
	xor al, al					; return vmenu_action_item_1(0);
	jmp near ptr vmenu_action_item_1

; ESC 243 (0xF3) - Set Cursor Representation (s. 62 / App. F): Sæt cursorens scanlinjer
crt_esc_243_cur_shape:
	mov [bx].XIOS_CCB.esc_handler, offset crt_esc_cur_shape_val	; bx->esc_handler = crt_esc_cur_shape_val;
	ret

; ESC 244 (0xF4) - Set Soft Scroll (s. 63 / App. F): Aktiver blød rulning
crt_esc_244_soft_scroll:
	mov [bx].XIOS_CCB.scroll_mode, 1		; bx->scroll_mode = 1;
	ret

; ESC 245 (0xF5) - Set Line Scroll (s. 63 / App. F): Aktiver linje-rulning
crt_esc_245_line_scroll:
	mov [bx].XIOS_CCB.scroll_mode, 0		; bx->scroll_mode = 0;
	ret

; ESC 246 (0xF6) - Disable Underline Attribute (s. 63 / App. F): Slå understregning fra
crt_esc_246_underl_off:
	mov [bx].XIOS_CCB.scan_ctrl, 0FFh		; bx->scan_ctrl = 0xFF;
	jmp near ptr crt_load_cursor_hardware_regs	; return crt_load_cursor_hardware_regs();

; ESC 247 (0xF7) - Enable Underline Attribute (s. 63 / App. F): Slå understregning til
crt_esc_247_underl_on:
	mov [bx].XIOS_CCB.scan_ctrl, 0F8h		; bx->scan_ctrl = 0xF8;
	jmp near ptr crt_load_cursor_hardware_regs	; return crt_load_cursor_hardware_regs();

; ESC 6 / ESC 0xFB (251) - Function Key Expansion Off / Cursor Left (s. 58 / App. F)
crt_esc_6_fkey_exp_off:
	or [bx].XIOS_CCB.flags, CCB_FLG_CHARCONV	; bx->flags |= CCB_FLG_CHARCONV;
	ret

; ESC 7 / ESC 0xFC (252) - Function Key Expansion On / Cursor Right (s. 58 / App. F)
crt_esc_7_fkey_exp_on:
	and [bx].XIOS_CCB.flags, (NOT CCB_FLG_CHARCONV) AND 0FFFFh	; bx->flags &= ~CCB_FLG_CHARCONV;
	ret

; ESC 253 (0xFD) - Save Function Keys (s. 63 / App. F): Gem funktionstaster i buffer (456 bytes)
crt_esc_253_save_fkeys:
	mov si, [bx].XIOS_CCB.fkey_table		; si = bx->fkey_table;
	mov di, offset xios_saved_fkeys_buf		; di = xios_saved_fkeys_buf;
	jmp short crt_esc_copy_fkeys

; ESC 254 (0xFE) - Restore Function Keys (s. 64 / App. F): Gendan funktionstaster fra buffer (456 bytes)
crt_esc_254_rest_fkeys:
	mov di, [bx].XIOS_CCB.fkey_table		; di = bx->fkey_table;
	mov si, offset xios_saved_fkeys_buf		; si = xios_saved_fkeys_buf;

crt_esc_copy_fkeys:
IF HAS_V31_EXT
	mov cx, 294h
ELSE
	mov cx, 1C8h
ENDIF
	rep movsb					; memcpy(di, si, len);
	ret

; ESC Y - Position Cursor (s. 52 / App. F): Opsæt 2-trins modtagelse af række og kolonne
crt_esc_Y_pos_cursor:
	mov [bx].XIOS_CCB.esc_handler, offset crt_esc_pos_cur_row	; bx->esc_handler = crt_esc_pos_cur_row;
	ret

; ESC : - Program Function Keys (s. 58 / App. F): Programmer funktionstast-streng
crt_esc_colon_prog_fkeys:
	mov [bx].XIOS_CCB.esc_handler, offset crt_esc_prog_fkey_id	; bx->esc_handler = crt_esc_prog_fkey_id;
	ret

; Standard-retur / ukendt escape-sekvens (App. F): Afslut uden handling (ret)
crt_esc_default_ret:
	ret

; Underhandler for ESC b (Set Foreground Colour): Modtager farveværdi (høj nibble)
crt_esc_bg_color_val:
	shl cl, 4
	call crt_set_color_attr				; crt_set_color_attr(cl << 4);
	jmp near ptr crt_esc_finish			; return crt_esc_finish();

; Underhandler for ESC c (Set Background Colour): Modtager farveværdi (lav nibble)
crt_esc_fg_color_val:
	and cl, 0Fh
	mov al, [bx].XIOS_CCB.char_attr
	and al, 0F0h
	or al, cl
	call crt_set_char_attr				; crt_set_char_attr((char_attr & 0xF0) | (cl & 0x0F));
	jmp near ptr crt_esc_finish			; return crt_esc_finish();

; Underhandler for ESC < / ESC >: Modtager startrække (row + 0x20)
crt_esc_scroll_start_row:
	mov [bx].XIOS_CCB.esc_handler, offset crt_esc_scroll_end_row	; bx->esc_handler = crt_esc_scroll_end_row;
	sub cl, 20h
	xor ch, ch
	mov [bx].XIOS_CCB.esc_param_buf, cx		; bx->esc_param_buf = cl - ' ';
	ret

; Underhandler for ESC < / ESC >: Modtager slutrække (row + 0x20) og udfører rulning
crt_esc_scroll_end_row:
	sub cl, 20h					; end_row = cl - ' ';
	cmp cl, byte ptr [bx].XIOS_CCB.scroll_bottom	; if (end_row >= bx->scroll_bottom) return;
	jae crt_esc_param_ignore
	xor ch, ch
	mov di, cx

crt_esc_scroll_end_row__check_start_row:
	mov si, [bx].XIOS_CCB.esc_param_buf
	cmp di, si					; if (end_row < start_row) return;
	jb crt_esc_param_ignore

crt_esc_scroll_end_row__exec_scroll:
	push si
	push di
	call crt_hide_cursor_graphics			; crt_hide_cursor_graphics();
	pop di
	pop si
	call word ptr [bx].XIOS_CCB.esc_param_fn	; bx->esc_param_fn(start_row, end_row);
IF HAS_V31_EXT
	call crt_hide_cursor_graphics
ELSEIF XIOS_VER GE 230
	call crt_draw_cursor_graphics			; crt_draw_cursor_graphics();
ENDIF
	call crt_update_cursor				; crt_update_cursor();
	jmp near ptr crt_esc_finish			; return crt_esc_finish();

; Underhandler for ESC 243 (Set Cursor Representation): Modtager rasterlinjer
crt_esc_cur_shape_val:
	ror cx, 4
	ror ch, 4
	call vmenu_set_cursor_lines			; vmenu_set_cursor_lines(cx);
	jmp near ptr crt_esc_finish			; return crt_esc_finish();

; Underhandler for ESC Y (Position Cursor) trin 1: Modtager række (row + 32)
crt_esc_pos_cur_row:
	mov [bx].XIOS_CCB.esc_handler, offset crt_esc_pos_cur_col	; bx->esc_handler = crt_esc_pos_cur_col;
	sub cl, 20h					; row = cl - ' ';
	cmp cl, byte ptr [bx].XIOS_CCB.scroll_bottom	; if (row < bx->scroll_bottom)
	jae crt_esc_param_ignore
	mov byte ptr [bx].XIOS_CCB.col, cl		;   bx->col = row;

crt_esc_param_ignore:
	ret

; Underhandler for ESC Y (Position Cursor) trin 2: Modtager kolonne (col + 32) og flytter cursor
crt_esc_pos_cur_col:
	mov [bx].XIOS_CCB.esc_handler, offset crt_char_handler	; bx->esc_handler = crt_char_handler;
	sub cl, 20h					; col = cl - ' ';
	cmp cl, byte ptr [bx].XIOS_CCB.max_col		; if (col <= bx->max_col) {
	ja crt_esc_finish
	mov byte ptr [bx].XIOS_CCB.row, cl		;   bx->row = col;
	call crt_update_cursor				;   crt_update_cursor(); }
	jmp short crt_esc_finish

IF HAS_V31_EXT
crt_esc_fkey_term_val:
	mov byte ptr [bx + 94h], cl
	jmp short crt_esc_finish
ENDIF

; Underhandler for ESC : (Program Function Keys) trin 1: Slå tast-id op i key_scan_code_table
crt_esc_prog_fkey_id:
IF HAS_V31_EXT
	call fkey_get_str_ptr_v31
	or cl, cl
	jz crt_esc_finish
	mov word ptr [bx].XIOS_CCB.esc_param_fn, si
	mov byte ptr [bx].XIOS_CCB.esc_param_buf, cl
	mov [bx].XIOS_CCB.esc_handler, offset crt_esc_prog_fkey_chars
	ret
ELSE
	xchg al, cl
	mov di, offset key_scan_code_table		; CS:10B5 (start af funktionstast-tabel, 66 bytes)
	mov dx, di
	mov cx, 42h
	repne scasb					; søg efter tast-id i key_scan_code_table[0..65]
	jne crt_esc_finish				; if (!fundet) return crt_esc_finish();
	dec di
	sub di, dx					; idx = di - key_scan_code_table
	xchg di, ax
	call fkey_get_str_ptr				; (si, cl) = fkey_get_str_ptr(idx);
	mov word ptr [bx].XIOS_CCB.esc_param_fn, si	; bx->esc_param_fn = si;
	mov byte ptr [bx].XIOS_CCB.esc_param_buf, cl	; bx->esc_param_buf = max_len;
	mov [bx].XIOS_CCB.esc_handler, offset crt_esc_prog_fkey_chars	; bx->esc_handler = crt_esc_prog_fkey_chars;
	ret
ENDIF

; Underhandler for funktionstast-definition: Gemmer tegn i funktionstast-buffer
crt_esc_prog_fkey_chars:
	mov si, word ptr [bx].XIOS_CCB.esc_param_fn
IF HAS_V31_EXT
	cmp cl, byte ptr [bx + 94h]
	je crt_esc_prog_fkey_chars__nul_term
	mov [si], cl
	inc si
	mov word ptr [bx].XIOS_CCB.esc_param_fn, si
	dec byte ptr [bx].XIOS_CCB.esc_param_buf
	je crt_esc_finish
	ret
crt_esc_prog_fkey_chars__nul_term:
	mov byte ptr [si], 0
ELSE
	mov [si], cl					; *bx->esc_param_fn++ = cl;
	inc si
	mov word ptr [bx].XIOS_CCB.esc_param_fn, si
	or cl, cl					; if (cl == 0) return crt_esc_finish();
	je crt_esc_finish
	dec byte ptr [bx].XIOS_CCB.esc_param_buf	; if (--bx->esc_param_buf == 0) return crt_esc_finish();
	je crt_esc_finish
	ret
ENDIF

; Afslut flertrins escape-sekvens og gendan normal tegn-handler (crt_char_handler)
crt_esc_finish:
	mov [bx].XIOS_CCB.esc_handler, offset crt_char_handler	; bx->esc_handler = crt_char_handler;
	ret

; Flyt markør én række ned (ruller skærmen op hvis bundlinjen nås).
crt_cursor_down:
	mov si, [bx].XIOS_CCB.col
	inc si						; row = bx->col + 1;
	cmp si, [bx].XIOS_CCB.scroll_bottom		; if (row == bx->scroll_bottom) {
	jne crt_cursor_down__check_tracking_mode
	mov si, 0
	call crt_scroll_lines_up			;   crt_scroll_lines_up(0);
	ret						;   return; }

crt_cursor_down__check_tracking_mode:
	mov [bx].XIOS_CCB.col, si			; bx->col = row;
	cmp [bx].XIOS_CCB.tracking_mode, 0		; if (bx->tracking_mode != 0)
	je crt_cursor_down__ret
	call window_repaint_contents			;   window_repaint_contents();
crt_cursor_down__ret:
	ret

; Flyt markør én række ned uden rulning og opdatér markørposition.
crt_cursor_next_row:
	mov dx, [bx].XIOS_CCB.col
	inc dx						; row = bx->col + 1;
	cmp dx, [bx].XIOS_CCB.scroll_bottom		; if (row == bx->scroll_bottom) return;
	je crt_cursor_next_row__ret
	mov [bx].XIOS_CCB.col, dx			; bx->col = row;
	jmp short crt_update_cursor			; return crt_update_cursor();
crt_cursor_next_row__ret:
	ret

; Sæt markør til (0,0) (crt_cursor_home) / kolonne 0 (crt_cursor_home_row) og opdatér.
crt_cursor_home:
	mov [bx].XIOS_CCB.col, 0			; bx->col = 0;

crt_cursor_home_row:
	mov [bx].XIOS_CCB.row, 0			; bx->row = 0;

; Beregn CCB_LINE_TABLE-pointer ud fra række/kolonne og opdatér tekst-/grafikmarkør.
crt_update_cursor:
	mov di, [bx].XIOS_CCB.row
	mov si, [bx].XIOS_CCB.col
	shl si, 1
	mov dx, [bx + si]
	shl di, 1
	add dx, di
	mov [bx].XIOS_CCB.line_table, dx		; bx->line_table = bx->rows[col] + row * 2;
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (!(bx->flags & CCB_FLG_WINDOW))
	je crt_update_hw_cursor				;   return crt_update_hw_cursor();
	jmp near ptr crt_update_graphics_cursor_entry	; return crt_update_graphics_cursor_entry();

; Beregn fysisk skærmkoordinat for hardware-markør (med clipping) -> crt_cursor_col_cache.
crt_update_hw_cursor:
	test [bx].XIOS_CCB.flags, CCB_FLG_SCROLL_LOCK OR CCB_FLG_INACTIVE OR CCB_FLG_CUR_OFF
	jne crt_update_hw_cursor__ret			; if (SCROLL_LOCK | INACTIVE | CUR_OFF) return;
	mov dh, byte ptr [bx].XIOS_CCB.col
	mov dl, byte ptr [bx].XIOS_CCB.row		; (dh, dl) = (row, col);
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_CLIPPED	; if (bx->flags & CCB_FLG_CLIPPED) {
	je crt_update_hw_cursor__store
	sub dh, [bx].XIOS_CCB.mask_bit			;   dh -= view_row; if (dh < 0) goto invalid;
	jb crt_update_hw_cursor__invalid
	sub dl, [bx].XIOS_CCB.view_col			;   dl -= view_col; if (dl < 0) goto invalid;
	jb crt_update_hw_cursor__invalid
	cmp dh, [bx].XIOS_CCB.rows			;   if (dh >= win_rows) goto invalid;
	jae crt_update_hw_cursor__invalid
	cmp dl, [bx].XIOS_CCB.cols			;   if (dl >= win_cols) goto invalid;
	jae crt_update_hw_cursor__invalid
	add dx, word ptr [bx].XIOS_CCB.win_left		;   (dh, dl) += (win_top, win_left); }

crt_update_hw_cursor__store:
	mov word ptr cs:[crt_cursor_col_cache], dx	; crt_cursor_col_cache = dx;
crt_update_hw_cursor__ret:
	ret

crt_update_hw_cursor__invalid:
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh	; crt_cursor_col_cache = 0xFFFF;
	ret

; Opdatér markør via crt_update_hw_cursor (tekst) eller crt_draw_cursor_graphics (grafik).
crt_update_cursor_dispatch:
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (!(bx->flags & CCB_FLG_WINDOW))
	je crt_update_hw_cursor				;   return crt_update_hw_cursor();
	jmp near ptr crt_draw_cursor_graphics		; return crt_draw_cursor_graphics();

; Slet fra kolonne DX til CX på aktuel linje (i tekstbuffer eller grafik-VRAM).
crt_erase_to_eol_entry:
	mov si, [bx].XIOS_CCB.col
	shl si, 1
	mov di, [bx + si]
	shr si, 1
	add di, dx
	add di, dx					; di = bx->rows[row] + start_col * 2;
	sub cx, dx
	inc cx						; count = end_col - start_col + 1;
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (!(bx->flags & CCB_FLG_WINDOW)) {
	jne crt_erase_to_eol_entry__clear_graphics_line
	call crt_fill_line_spaces			;   crt_fill_line_spaces(di, count);
	jmp short crt_clear_line_repaint_check		;   goto repaint_check; }

crt_erase_to_eol_entry__clear_graphics_line:
	mov ax, si

crt_erase_to_eol_entry__render_space_loop:
	push ax						; for (; count > 0; count--, col++) {
	push dx
	push cx
	mov cl, 20h
	call crt_render_char_bitmap			;   crt_render_char_bitmap(row, col, ' ');
	pop cx
	pop dx
	pop ax
	inc dx
	loop crt_erase_to_eol_entry__render_space_loop	; }
	jmp near ptr crt_draw_cursor_graphics		; return crt_draw_cursor_graphics();

; Ryd linjer fra SI til (og med) DX og gentegn vindue hvis clipping aktiv.
crt_clear_line_range:
	mov dx, si
	inc dx						; dx = si + 1; /* ryd kun linje SI */

crt_clear_line_loop:
	push si						; for (; si != dx; si++) {
	push dx
	call crt_clear_single_line			;   crt_clear_single_line(si);
	pop dx
	pop si
	inc si
	cmp dx, si
	jne crt_clear_line_loop				; }

crt_clear_line_repaint_check:
	test cs:[xios4_window_clip_flag], 0FFh		; if (!xios4_window_clip_flag)
	jne crt_clear_line_repaint_check__ret
	call window_repaint_contents			;   window_repaint_contents();
crt_clear_line_repaint_check__ret:
	ret

; Ryd én linje SI (fyld med mellemrum + attribut eller nulstil grafik-VRAM).
crt_clear_single_line:
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (bx->flags & CCB_FLG_WINDOW)
	jne crt_clear_graphics_vram_line		;   return crt_clear_graphics_vram_line(si);
	shl si, 1
	mov di, [bx + si]				; di = bx->rows[si];
	shr si, 1
	mov cx, 50h					; cx = 80;

; Fyld CX ord fra ES:DI med mellemrum + CCB_ATTR (opdaterer dirty-attribut først).
crt_fill_line_spaces:
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_ATTR_DIRTY	; if (bx->flags & CCB_FLG_ATTR_DIRTY)
	je crt_fill_line_spaces__fill_line_words
	call crt_get_char_attr				;   crt_get_char_attr();

crt_fill_line_spaces__fill_line_words:
	push es
	mov ah, [bx].XIOS_CCB.attr
IF HAS_V31_EXT
	mov al, byte ptr [bx + 95h]
ELSE
	mov al, 20h
ENDIF
	mov es, cs:[xios_sysdat_segment_ptr]
	rep stosw					; memset16(sysdat:di, (attr << 8) | ' ', cx);
	pop es
	ret

; Nulstil 10 scanlinjers grafik-VRAM for tekstlinje SI.
crt_clear_graphics_vram_line:
IF HAS_V31_EXT
	push ds
	mov ax, si
	mov ah, byte ptr cs:[crt_v31_geom_params + 01h]
	mul ah
	mov di, ax
	shl di, 1
	call vram_setup_page_segments
	push ds
	pop es
	xor ax, ax
	mov cx, word ptr cs:[crt_v31_geom_params + 03h]
crt_clear_graphics_vram_line__v31_loop:
	push cx
	xor ch, ch
	mov cl, byte ptr cs:[crt_v31_geom_params + 01h]
	rep stosw
	push ax
	push bx
	mov ax, word ptr cs:[crt_v31_geom_params + 07h]
	mov bl, byte ptr cs:[crt_v31_geom_params + 01h]
	xor bh, bh
	sub ax, bx
	shl ax, 1
	add di, ax
	pop bx
	pop ax
	pop cx
	loop crt_clear_graphics_vram_line__v31_loop
	pop ds
	mov [bx].XIOS_CCB.active, 0
	ret
ELSE
	push ds
	mov ax, si
	mov ah, 0Ah
	mul ah
	mov di, ax
	shl di, 1					; di = si * 10 * 2 (VRAM-offset for række)
	call vram_setup_page_segments			; ds = back_page, es = active_page
	push ds
	pop es						; es = back_page
	xor ax, ax
	mov cx, 23h					; for (strip = 35; strip > 0; strip--) {

crt_clear_graphics_vram_line__clear_scanline_loop:
	push cx
	mov cx, 0Ah
	rep stosw					;   memset16(es:di, 0, 10); /* 10 scanlinjer */
	add di, 1ECh					;   di += 0x200 - 20; /* næste VRAM-kolonnestrip */
	pop cx
	loop crt_clear_graphics_vram_line__clear_scanline_loop	; }
	pop ds
	mov [bx].XIOS_CCB.active, 0			; bx->active = 0;
	ret
ENDIF

; Rul vindueslinjer fra SI op (crt_scroll_lines_up) / ned (crt_scroll_lines_down) i CCB eller VRAM.
crt_scroll_lines_up:
	mov di, [bx].XIOS_CCB.scroll_bottom
	dec di						; di = bx->scroll_bottom - 1;
; Hjælperutine for vinduesrulning (ESC < og ESC >)
crt_window_scroll_up_helper:
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (bx->flags & CCB_FLG_WINDOW)
	je crt_window_scroll_up_helper__do_scroll_up
	jmp near ptr vram_scroll_window_block		;   return vram_scroll_window_block(si, di);

crt_window_scroll_up_helper__do_scroll_up:
	push si
	push di
	mov cx, di
	sub cx, si					; cx = di - si (antal linjer der flyttes)
	shl si, 1
	add si, bx
	mov di, si
	lodsw						; top_ptr = bx->rows[si];
	rep movsw					; rotér linje-pointere opad
	xchg [bx].XIOS_CCB.extra_line_ptr, ax		; byt med extra_line_ptr
	stosw						; bx->rows[di] = old_extra;
	pop dx
	pop cx
	mov si, dx					; ryd nederste linje (dx)
	mov di, 0					; retning = 0 (op)
	jmp short crt_scroll_lock_and_refresh

crt_scroll_lines_down:
	mov di, [bx].XIOS_CCB.scroll_bottom
	dec di						; di = bx->scroll_bottom - 1;
; Hjælperutine for vinduesrulning (ESC >): rul ned i tekstmodus
crt_window_scroll_down_helper:
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (bx->flags & CCB_FLG_WINDOW) return;
	je crt_window_scroll_down_helper__do_scroll_down
	ret

crt_window_scroll_down_helper__do_scroll_down:
	push si
	push di
	mov cx, di
	sub cx, si					; cx = di - si
	shl di, 1
	add di, bx
	mov si, di
	std						; /* baglæns kopiering */
	lodsw						; bot_ptr = bx->rows[di];
	rep movsw					; rotér linje-pointere nedad
	xchg [bx].XIOS_CCB.extra_line_ptr, ax
	stosw						; bx->rows[si] = old_extra;
	cld
	pop dx
	pop cx
	mov si, cx					; ryd øverste linje (cx)
IF HAS_V31_EXT
	mov di, word ptr cs:[crt_v31_geom_params + 0Ch]
ELSE
	mov di, 6					; retning = 6 (ned)
ENDIF

; Lås CCB og udfør enten direkte genopfriskning eller trinvis blød rulning via RTM-flag 4.
crt_scroll_lock_and_refresh:
	push ax
	call ccb_acquire_lock				; ccb_acquire_lock();
	pop ax
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_INACTIVE OR CCB_FLG_CLIPPED
	jne crt_scroll_lock_and_refresh__inactive_clear_lines	; if (INACTIVE | CLIPPED) goto clear_only;
	cmp [bx].XIOS_CCB.scroll_mode, 0		; if (bx->scroll_mode == 0) goto hard_scroll;
	je crt_scroll_lock_and_refresh__standard_scroll_refresh
	cmp cx, dx					; if (start == end) {
	jne crt_scroll_lock_and_refresh__start_soft_scroll
	call crt_clear_line_range			;   crt_clear_line_range(si);
	call crt_refresh_all_lines			;   crt_refresh_all_lines();
	xor byte ptr cs:[crt_line_buf_toggle], 80h	;   toggle DMA-buffer;
	mov ah, 0
	call xios_crt_trigger_ca			;   crt_trigger_ca(0);
	jmp short crt_scroll_lock_and_refresh__unlock_and_ret	;   goto unlock; }

crt_scroll_lock_and_refresh__inactive_clear_lines:
	call crt_clear_line_range			; crt_clear_line_range(si);
	jmp short crt_scroll_lock_and_refresh__unlock_and_ret

crt_scroll_lock_and_refresh__standard_scroll_refresh:
	call crt_clear_line_range			; crt_clear_line_range(si);
	call crt_refresh_all_lines			; crt_refresh_all_lines();
	xor byte ptr cs:[crt_line_buf_toggle], 80h	; toggle DMA-buffer;

crt_scroll_lock_and_refresh__unlock_and_ret:
	mov [bx].XIOS_CCB.active, 0			; bx->active = 0;
	ret

crt_scroll_lock_and_refresh__start_soft_scroll:
	push di
	or byte ptr [bx].XIOS_CCB.flags, CCB_FLG_SCROLL_LOCK	; bx->flags |= CCB_FLG_SCROLL_LOCK;
	call scroll_save_registers			; gem (ax, bx, cx, dx, si) til SCROLL.RSP
	mov cs:[xios_scroll_dir_up_flag], 0FFh
	call rtm_wait_scroll_delay
	mov cs:[xios_scroll_dir_up_flag], 0
	pop ax
	mov cs:[xios_scroll_step_counter], al		; xios_scroll_step_counter = di (0=op, 6=ned);
	mov cs:[xios_scroll_ccb_ptr], bx
	push bx
	mov dx, 4
	call rtm_set_flag				; rtm_set_flag(4); /* væk SCROLL.RSP */
	mov cl, RTM_SVC_YIELD
	call rtm_process_svc_call			; rtm_yield();
	mov dx, 9
	call rtm_timer_wait				; rtm_timer_wait(9);
	pop bx
	ret

; Trin-handlere for blød rulning (kørt af SCROLL.RSP via INT 28h fn 2).
crt_soft_scroll_step_up_start:
	call scroll_restore_registers			; gendan (bx, row_start, row_end, si, ax)
	inc cs:[xios_scroll_row_end]			; row_end++;
	push ax
	call crt_clear_line_range			; crt_clear_line_range(si);
	mov si, bx
	mov di, offset xios_scroll_line_save_buf
	mov cx, [bx].XIOS_CCB.scroll_bottom
	rep movsw					; gem CCB-linjepointers i save_buf
	call scroll_shift_line_pointers			; opbyg DMA-linjebuffer m. rulleafsnit
	pop ax
	mov di, cs:[xios_scroll_row_end]
IF HAS_V31_EXT
	db 83h, 0C7h, 03h				; add di, +3 (3 bytes i v3.1)
ELSE
	add di, 3
ENDIF
	mov cl, 1					; lpr = 1 (første scanlinje-forskydning op)
	jmp near ptr crt_scroll_dma_update_line

crt_soft_scroll_step_down_start:
	call scroll_restore_registers			; gendan (bx, row_start, row_end, si, ax)
	push ax
	call crt_clear_line_range			; crt_clear_line_range(si);
	mov si, bx
	mov di, offset xios_scroll_line_save_buf
	mov cx, [bx].XIOS_CCB.scroll_bottom
	rep movsw					; gem CCB-linjepointers i save_buf
	call scroll_shift_line_pointers			; opbyg DMA-linjebuffer m. rulleafsnit
	pop ax
	mov di, cs:[xios_scroll_row_start]
	inc di
IF HAS_V31_EXT
	mov cl, byte ptr cs:[crt_v31_geom_params + 01h]
	sub cl, 3
ELSE
	mov cl, 7					; lpr = 7 (første scanlinje-forskydning ned)
ENDIF

crt_scroll_dma_update_line:
	mov cs:[bx].XIOS_CCB.char_attr, cl		; gem LPR-værdi for næste trin
	inc cl
	mov cs:[bx].XIOS_CCB.scroll_pixel, cl		; scroll_pixel = cl + 1
	shl di, 1
	shl di, 1
	add di, bx					; di = &dma_buf[di] (4 bytes pr. linje-deskriptor)
	mov dx, cs:[xios_sysdat_segment_ptr]
	call crt_dma_store_phys_desc			; indsæt fysisk DMA-deskriptor for linje
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh	; skjul HW-cursor under blød rulning
	xor byte ptr cs:[crt_line_buf_toggle], 80h	; skift aktiv DMA-linjebuffer
	ret

; Vent 10 ticks under opsætning af blød rulning.
rtm_wait_scroll_delay:
	push bx
	mov dx, 0Ah
	call rtm_timer_wait				; rtm_timer_wait(10);
	pop bx
	ret

; Gem (ax, bx, cx, dx, si) i xios_scroll_temp_offset.. for SCROLL.RSP.
scroll_save_registers:
	mov di, offset xios_scroll_temp_offset
	stosw
	mov ax, bx
	stosw
	mov ax, cx
	stosw
	mov ax, dx
	stosw
	mov ax, si
	stosw
	ret

; Gendan CCB-pointer BX, row_start, row_end, SI og AX fra scroll-parameterblok.
scroll_restore_registers:
	mov si, offset xios_scroll_param_block
	lodsw
	mov bx, ax
	lodsw
	mov cs:[xios_scroll_row_start], ax
	lodsw
	mov cs:[xios_scroll_row_end], ax
	mov si, [si]
	mov ax, cs:[xios_scroll_temp_offset]
	ret

; Kopiér linje-deskriptorer før, i og efter rulleområdet ind i inaktiv DMA-buffer.
scroll_shift_line_pointers:
	mov cx, [bx].XIOS_CCB.scroll_bottom
	mov dx, cs:[xios_scroll_row_end]
	sub cx, dx
	shl cx, 1
	push cx						; gem antal bytes efter row_end
	mov cx, cs:[xios_scroll_row_start]
	sub dx, cx
	shl dx, 1
	push dx						; gem antal bytes i rulleområde
	shl cx, 1
	call crt_swap_active_line_buffers		; si = aktiv DMA-buf, di/bx = inaktiv DMA-buf
	rep movsw					; kopiér linjer før row_start
	lea ax, [bx].XIOS_CCB.scroll_pixel
	call crt_dma_make_phys_desc			; indsæt start-LPR-kommando i DMA-liste
	mov ax, offset crt_dma_desc_attr_ptr
	call crt_dma_make_phys_desc
	pop cx
	rep movsw					; kopiér linjer i rulleområde
	lea ax, [bx].XIOS_CCB.char_attr
	call crt_dma_make_phys_desc			; indsæt slut-LPR-kommando i DMA-liste
	mov ax, offset crt_dma_desc_attr_ptr
	call crt_dma_make_phys_desc
	pop cx
	rep movsw					; kopiér linjer efter row_end
	push bx
	mov bx, cs:[xios_scroll_ccb_ptr]
	mov cx, [bx].XIOS_CCB.scroll_bottom
	pop bx
	jmp near ptr crt_refresh_tail_lines		; tilføj statuslinje + mode-linje

crt_soft_scroll_step_up_shift:
IF HAS_V31_EXT
	mov al, byte ptr cs:[crt_v31_geom_params + 01h]
	sub al, 5
ELSE
	mov al, 5					; start-LPR = 5
ENDIF
	jmp short crt_scroll_step_shift_dma

crt_soft_scroll_step_down_shift:
	mov al, 3					; start-LPR = 3

; Forskyd DMA-linjebuffer og opdatér LPR-kommandoer for mellemtrin i blød rulning.
crt_scroll_step_shift_dma:
	call crt_swap_active_line_buffers
	mov cx, 3Eh
	rep movsw					; kopiér 62 ord fra aktiv til inaktiv DMA-buffer
	mov cs:[bx].XIOS_CCB.char_attr, al
	inc al
	mov cs:[bx].XIOS_CCB.scroll_pixel, al
	mov di, cs:[xios_scroll_row_start]
	shl di, 1
	shl di, 1
	add di, bx
	lea ax, [bx].XIOS_CCB.scroll_pixel
	call crt_dma_make_phys_desc			; opdatér start-markør
IF HAS_V31_EXT
	mov di, word ptr cs:[xios_scroll_row_end]
ELSE
	mov di, cs:[xios_scroll_row_end]
ENDIF
	inc di
	inc di
	shl di, 1
	shl di, 1
	add di, bx
	lea ax, [bx].XIOS_CCB.char_attr
	call crt_dma_make_phys_desc			; opdatér slut-markør
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	ret

; Øg scanlinje-forskydning med 4 under blød rulning op.
crt_soft_scroll_step_add_lines:
	call crt_swap_active_line_buffers
	add cs:[bx].XIOS_CCB.scroll_pixel, 4		; scroll_pixel += 4;
	add cs:[bx].XIOS_CCB.char_attr, 4		; char_attr += 4;
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	ret

; Mindsk scanlinje-forskydning med 4 under blød rulning ned.
crt_soft_scroll_step_sub_lines:
	call crt_swap_active_line_buffers
	sub cs:[bx].XIOS_CCB.scroll_pixel, 4		; scroll_pixel -= 4;
	sub cs:[bx].XIOS_CCB.char_attr, 4		; char_attr -= 4;
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	ret

; Genopbyg normal DMA-linjeliste efter sidste blød-rulningstrin og frigiv CCB-lås.
crt_soft_scroll_step_finish_repaint:
	mov bx, cs:[xios_scroll_ccb_ptr]
	mov cx, [bx].XIOS_CCB.scroll_bottom
	push bx
	mov bx, offset xios_scroll_line_save_buf
	call crt_refresh_lines_loop			; genopbyg DMA-liste fra save_buf
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	pop bx
	mov [bx].XIOS_CCB.active, 0			; bx->active = 0;
	ret

; Afslut blød rulning: ryd CCB_FLG_SCROLL_LOCK og gendan hardware-markør.
crt_soft_scroll_step_done:
	mov bx, cs:[xios_scroll_ccb_ptr]
	mov al, cs:[xios_scroll_dir_up_flag]
	or al, al					; if (xios_scroll_dir_up_flag) return;
	jne crt_soft_scroll_step_done__ret
	and byte ptr [bx].XIOS_CCB.flags, (NOT CCB_FLG_SCROLL_LOCK) AND 0FFh	; bx->flags &= ~CCB_FLG_SCROLL_LOCK;
	call crt_update_hw_cursor			; crt_update_hw_cursor();
	xor al, al
crt_soft_scroll_step_done__ret:
	ret

; INT 28h fn 2: udfør næste deltrin i blød rulning via crt_state_jump_table.
int28_fn_02_scroll_step:
	push ds
	pop es
	mov bl, cs:[xios_scroll_step_counter]
	xor bh, bh
	shl bx, 1
IF HAS_V31_EXT
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne int28_fn_02_scroll_step__std
	call word ptr cs:[bx + crt_state_jump_table_alt]
	jmp near ptr int28_fn_02_scroll_step__inc
int28_fn_02_scroll_step__std:
	call word ptr cs:[bx + crt_state_jump_table]
int28_fn_02_scroll_step__inc:
ELSE
	call word ptr cs:[bx + crt_state_jump_table]	; crt_state_jump_table[step]();
ENDIF
	inc cs:[xios_scroll_step_counter]		; xios_scroll_step_counter++;
	ret

crt_state_jump_table:
	; --- State jump table (12 word pointers) ---
	dw crt_soft_scroll_step_up_start, crt_soft_scroll_step_down_shift, crt_soft_scroll_step_add_lines, crt_soft_scroll_step_add_lines, crt_soft_scroll_step_finish_repaint, crt_soft_scroll_step_done
	dw crt_soft_scroll_step_down_start, crt_soft_scroll_step_up_shift, crt_soft_scroll_step_sub_lines, crt_soft_scroll_step_sub_lines, crt_soft_scroll_step_finish_repaint, crt_soft_scroll_step_done
IF HAS_V31_EXT
crt_state_jump_table_alt:
	dw crt_soft_scroll_step_up_start, crt_soft_scroll_step_down_shift, crt_soft_scroll_step_add_lines, crt_soft_scroll_step_add_lines, crt_soft_scroll_step_add_lines, crt_soft_scroll_step_add_lines, crt_soft_scroll_step_finish_repaint, crt_soft_scroll_step_done
	dw crt_soft_scroll_step_down_start, crt_soft_scroll_step_up_shift, crt_soft_scroll_step_sub_lines, crt_soft_scroll_step_sub_lines, crt_soft_scroll_step_sub_lines, crt_soft_scroll_step_sub_lines, crt_soft_scroll_step_finish_repaint, crt_soft_scroll_step_done
ENDIF
; Opbyg 82730 DMA-linjebuffer (crt_dma_line_buf_0/1) for alle linjer i CCB BX.
crt_refresh_all_lines:
	mov cx, [bx].XIOS_CCB.scroll_bottom		; cx = bx->scroll_bottom;

crt_refresh_lines_loop:
	push cx
	mov si, bx
	mov di, offset crt_dma_line_buf_0
	test byte ptr cs:[crt_line_buf_toggle], 80h	; vælg inaktiv DMA-linjebuffer
	jne crt_refresh_lines_loop__store_line_desc
	mov di, offset crt_dma_line_buf_1

crt_refresh_lines_loop__store_line_desc:
	push cx						; for (; cx > 0; cx--) {
	lodsw
	mov dx, cs:[xios_sysdat_segment_ptr]
	call crt_dma_store_phys_desc			;   store_phys_desc(di, sysdat:ax);
	pop cx
	loop crt_refresh_lines_loop__store_line_desc	; }
	pop cx

crt_refresh_tail_lines:
	cmp cx, 18h					; if (cx <= 24)
	ja crt_refresh_tail_lines__mode_line_entry
	mov ax, offset vmenu_line_render_buffer
	call crt_dma_make_phys_desc			;   tilføj 25. statuslinje-deskriptor

crt_refresh_tail_lines__mode_line_entry:
	mov ax, offset xios_crt_mode_line_table
	call crt_dma_make_phys_desc			; tilføj 82730 mode-linje/EOF-deskriptor
	ret

; Vælg inaktiv 82730 DMA-linjebuffer (crt_dma_line_buf_0/1) som destination DI/BX.
crt_swap_active_line_buffers:
	mov si, offset crt_dma_line_buf_0
	mov di, offset crt_dma_line_buf_1
	test byte ptr cs:[crt_line_buf_toggle], 80h	; if (crt_line_buf_toggle & 0x80)
	je crt_swap_active_line_buffers__store_dest_reg
	xchg si, di					;   swap(si, di);

crt_swap_active_line_buffers__store_dest_reg:
	mov bx, di					; bx = di (inaktiv DMA-buffer);
	ret

; Tegn én 10-scanlinjers tegn-bitmap CL i grafik-VRAM ved række AX, kolonne DX.
crt_render_char_bitmap:
	mov bp, [bx].XIOS_CCB.flags
	mov cs:[crt_state_flags], bp			; crt_state_flags = bx->flags
	push bx
	push ds
	call vram_setup_page_segments
	xor ch, ch
	mov bx, cx
	mov cl, 5
	shl bx, cl					; bx = ch * 32 (font-offset)
	call vram_calc_char_offset			; si = vram_adr, cl = bit_shift
	cmp cs:[crt_mode_ah], 2				; if (crt_mode_ah != 2) /* hi-res */
	je crt_render_char_bitmap__check_medium_res_palette
IF HAS_V31_EXT
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne crt_render_char_bitmap__hires_std
	mov bp, 7Fh
	jmp near ptr crt_render_char_bitmap__hires_ror
crt_render_char_bitmap__hires_std:
	mov bp, 1FFh
crt_render_char_bitmap__hires_ror:
	ror bp, cl
	jmp short crt_render_char_bitmap__setup_scanline_count
ELSE
	mov bp, 1FFh
	ror bp, cl					;   mask = 0x1FF >>> cl
	jmp short crt_render_char_bitmap__setup_scanline_count
ENDIF

crt_render_char_bitmap__check_medium_res_palette:
IF HAS_V31_EXT
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne crt_render_char_bitmap__medres_std
	mov bp, 3Fh
	jmp near ptr crt_render_char_bitmap__medres_ror
crt_render_char_bitmap__medres_std:
	cmp cl, 3
	jge crt_render_char_bitmap__setup_med_res_attr
	mov bp, 3
	ror bp, cl
	mov cs:[crt_screen_attr], 0FFh
	jmp short crt_render_char_bitmap__setup_scanline_count

crt_render_char_bitmap__setup_med_res_attr:
	mov bp, 3FFh
	mov cs:[crt_screen_attr], 0
crt_render_char_bitmap__medres_ror:
	ror bp, cl
	shr cl, 1
ELSE
IF XIOS_VER GE 230
	cmp cl, 3					; else if (cl < 3)
	jge crt_render_char_bitmap__setup_med_res_attr
	mov bp, 3
	ror bp, cl					;   mask = 3 >>> cl; med_attr = 0xFF
	mov cs:[crt_screen_attr], 0FFh
	jmp short crt_render_char_bitmap__setup_scanline_count

crt_render_char_bitmap__setup_med_res_attr:
	mov bp, 3FFh					; else { mask = 0x3FF >>> cl;
	mov cs:[crt_screen_attr], 0			;   med_attr = 0; cl >>= 1; }
	ror bp, cl
	shr cl, 1
ELSE
	mov bp, 0FFh
	ror bp, cl
	shr cl, 1
ENDIF
ENDIF

crt_render_char_bitmap__setup_scanline_count:
IF HAS_V31_EXT
	mov ch, byte ptr cs:[crt_v31_geom_params + 01h]
ELSE
	mov ch, 0Ah					; for (scan = 10; scan > 0; scan--) {
ENDIF

crt_render_char_bitmap__scanline_loop:
	mov ax, es:[bx]					;   px = font[scan]
	test cs:[crt_state_flags], 400h			;   if (REVERSE) px = ~px;
	je crt_render_char_bitmap__check_reverse_video
	not ax

crt_render_char_bitmap__check_reverse_video:
IF HAS_V31_EXT
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne crt_render_char_bitmap__mask_std
	and al, 80h
	jmp near ptr crt_render_char_bitmap__shift_and_mask_pixels
crt_render_char_bitmap__mask_std:
	and ax, 0FE00h
	cmp cs:[crt_mode_ah], 2
	jne crt_render_char_bitmap__shift_and_mask_pixels
	cmp cs:[crt_screen_attr], 0
	je crt_render_char_bitmap__shift_and_mask_pixels
	push cx
	mov cx, 8
	call crt_bitmap_expand_pixels
	mov ax, dx
	pop cx

crt_render_char_bitmap__shift_and_mask_pixels:
	ror ax, cl
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne crt_render_char_bitmap__check_medres_v31
	cmp cs:[crt_mode_ah], 2
	je crt_render_char_bitmap__store_pixels_medres
	jmp near ptr crt_render_char_bitmap__store_pixels_hires
crt_render_char_bitmap__check_medres_v31:
	cmp cs:[crt_mode_ah], 2
	jne crt_render_char_bitmap__store_pixels_hires
	cmp cs:[crt_screen_attr], 0
	je crt_render_char_bitmap__store_pixels_medres
ELSE
	and ax, 0FE00h					;   mask 7 pixel-bits (bits 9..15)
IF XIOS_VER GE 230
	cmp cs:[crt_mode_ah], 2				;   if (mode==2 && crt_screen_attr)
	jne crt_render_char_bitmap__shift_and_mask_pixels
	cmp cs:[crt_screen_attr], 0
	je crt_render_char_bitmap__shift_and_mask_pixels
	push cx
	mov cx, 8
	call crt_bitmap_expand_pixels			;     ax = expand_2bpp(ax);
	mov ax, dx
	pop cx

crt_render_char_bitmap__shift_and_mask_pixels:
	ror ax, cl					;   px >>>= cl;
	cmp cs:[crt_mode_ah], 2
	jne crt_render_char_bitmap__store_pixels_hires
	cmp cs:[crt_screen_attr], 0
	je crt_render_char_bitmap__store_pixels_medres
ELSE
	ror ax, cl					;   px >>>= cl;
	cmp cs:[crt_mode_ah], 2
	je crt_render_char_bitmap__store_pixels_medres
ENDIF
ENDIF

crt_render_char_bitmap__store_pixels_hires:
	mov dh, [si]					;   /* hi-res: skriv 2 byte-kolonner (si, di) */
	mov dl, [di]
	and dx, bp
	or dx, ax
	mov [si], dh
	mov [di], dl
	jmp short crt_render_char_bitmap__next_scanline

crt_render_char_bitmap__store_pixels_medres:
	mov dx, bp					;   /* med-res: masker og udvid til 2bpp over 3 planes */
	and [si], dh
IF HAS_V31_EXT
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne crt_render_char_bitmap__medres_mask_std
	and byte ptr [si + 2C0h], dl
	jmp near ptr crt_render_char_bitmap__medres_expand
crt_render_char_bitmap__medres_mask_std:
	and byte ptr [si + 200h], dl
crt_render_char_bitmap__medres_expand:
ELSE
	and byte ptr [si + 200h], dl
ENDIF
	push cx
	mov cx, 4
	call crt_bitmap_expand_pixels			;   udvid øverste 4 pixels
	push dx
	mov cx, 8
	call crt_bitmap_expand_pixels			;   udvid næste 8 pixels
	pop ax
	pop cx
	or [si], al
	mov [di], dh
IF HAS_V31_EXT
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne crt_render_char_bitmap__medres_or_std
	or byte ptr [si + 2C0h], dl
	jmp near ptr crt_render_char_bitmap__next_scanline
crt_render_char_bitmap__medres_or_std:
	or byte ptr [si + 200h], dl
ELSE
	or byte ptr [si + 200h], dl
ENDIF

crt_render_char_bitmap__next_scanline:
	inc bx						;   bx += 2; si += 2; di += 2;
	inc bx
	inc si
	inc si
	inc di
	inc di
	dec ch
	jne crt_render_char_bitmap__scanline_loop	; }
	pop ds
	pop bx
	mov [bx].XIOS_CCB.active, 0			; bx->active = 0;
	ret

; Udvid CX monochrome pixel-bits fra AX til 2-bit-pr.-pixel med-res-mønster i DX.
crt_bitmap_expand_pixels:
	xor dx, dx					; dx = 0;

crt_bitmap_expand_pixels__pixel_loop:
	shl ax, 1					; for (; cx > 0; cx--) {
	rcl dx, 1					;   dupliker MSB af ax ind i 2 bits af dx
	rol dx, 1
	loop crt_bitmap_expand_pixels__pixel_loop	; }
	ret

; Skjul (XOR væk) software-markøren i grafik-VRAM hvis grafikmodus og markør synlig.
crt_hide_cursor_graphics:
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (!(bx->flags & CCB_FLG_WINDOW)) return;
	je crt_cursor_graphics_ret
	test [bx].XIOS_CCB.flags, CCB_FLG_CUR_OFF	; if (bx->flags & CCB_FLG_CUR_OFF) return;
	jne crt_cursor_graphics_ret
	push ds
	call vram_setup_page_segments
	mov dx, cs:[crt_cursor_dx]
	mov si, cs:[crt_cursor_si]
	mov di, cs:[crt_cursor_di]
	xor [si], dh					; *si ^= hi(crt_cursor_dx);
	cmp cs:[crt_mode_ah], 2				; if (crt_mode_ah != 2)
	je crt_hide_cursor_graphics__cursor_hide_medres
	xor [di], dl					;   *di ^= lo(crt_cursor_dx);
	jmp short crt_hide_cursor_graphics__cursor_hide_done

crt_hide_cursor_graphics__cursor_hide_medres:
IF HAS_V31_EXT
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne crt_hide_cursor_graphics__medres_std
	xor byte ptr [di], 0FFh
	xor byte ptr [si + 2C0h], dl
	jmp near ptr crt_hide_cursor_graphics__cursor_hide_done
crt_hide_cursor_graphics__medres_std:
	xor [di], dl
	mov al, cs:[crt_cursor_al]
	xor byte ptr [si + 200h], al
ELSE
IF XIOS_VER GE 230
	xor [di], dl					; else { *di ^= lo(dx);
	mov al, cs:[crt_cursor_al]
	xor byte ptr [si + 200h], al			;   *(si + 0x200) ^= crt_cursor_al; }
ELSE
	xor byte ptr [di], 0FFh				; else { *di ^= 0xFF;
	xor byte ptr [si + 200h], dl			;   *(si + 0x200) ^= lo(dx); }
ENDIF
ENDIF

crt_hide_cursor_graphics__cursor_hide_done:
	pop ds
	mov [bx].XIOS_CCB.active, 0			; bx->active = 0;

crt_cursor_graphics_ret:
	ret

; Flyt og tegn software-markøren i grafik-VRAM (XOR på nederste scanlinje).
crt_update_graphics_cursor_entry:
	call crt_hide_cursor_graphics			; crt_hide_cursor_graphics();

crt_draw_cursor_graphics:
	test [bx].XIOS_CCB.flags, CCB_FLG_CUR_OFF	; if (bx->flags & CCB_FLG_CUR_OFF) return;
	jne crt_cursor_graphics_ret
	mov ax, [bx].XIOS_CCB.col
	mov dx, [bx].XIOS_CCB.row
	push ds
	call vram_setup_page_segments
	call vram_calc_char_offset			; (si, di, cl) = vram_calc_char_offset(row, col);
IF HAS_V31_EXT
	push ax
	mov al, byte ptr cs:[crt_v31_geom_params + 01h]
	xor ah, ah
	dec ax
	shl ax, 1
	add si, ax
	add di, ax
	pop ax
	cmp cs:[crt_mode_ah], 2
	je crt_draw_cursor_graphics__cursor_draw_medres
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne crt_draw_cursor_graphics__hires_std
	mov dx, 0FF80h
	jmp near ptr crt_draw_cursor_graphics__hires_ror
crt_draw_cursor_graphics__hires_std:
	mov dx, 0FE00h
crt_draw_cursor_graphics__hires_ror:
	ror dx, cl
	xor [si], dh
	xor [di], dl
	jmp short crt_draw_cursor_graphics__cursor_save_positions

crt_draw_cursor_graphics__cursor_draw_medres:
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne crt_draw_cursor_graphics__medres_std
	mov dx, 0FFC0h
	ror dx, cl
	xor [si], dh
	xor byte ptr [di], 0FFh
	xor byte ptr [si + 2C0h], dl
	jmp near ptr crt_draw_cursor_graphics__cursor_save_positions
crt_draw_cursor_graphics__medres_std:
	mov dx, 0FFFCh
	mov ah, dl
	xor al, al
	shr dx, cl
	shr ax, cl
	xor [si], dh
	xor [di], dl
	xor byte ptr [si + 200h], al
	mov cs:[crt_cursor_al], al
ELSE
	add si, 12h					; /* +18 bytes = nederste scanlinje (linje 9) */
	add di, 12h
	cmp cs:[crt_mode_ah], 2				; if (crt_mode_ah != 2) {
	je crt_draw_cursor_graphics__cursor_draw_medres
	mov dx, 0FE00h
	ror dx, cl					;   dx = 0xFE00 >>> cl;
	xor [si], dh					;   *si ^= hi(dx);
	xor [di], dl					;   *di ^= lo(dx); }
	jmp short crt_draw_cursor_graphics__cursor_save_positions

crt_draw_cursor_graphics__cursor_draw_medres:
IF XIOS_VER GE 230
	mov dx, 0FFFCh					; else {
	mov ah, dl
	xor al, al
	shr dx, cl					;   dx = 0xFFFC >> cl;
	shr ax, cl					;   ax = 0xFC00 >> cl;
	xor [si], dh
	xor [di], dl
	xor byte ptr [si + 200h], al
	mov cs:[crt_cursor_al], al			;   crt_cursor_al = al; }
ELSE
	mov dx, 0FE00h					; else {
	ror dx, cl					;   dx = 0xFE00 >>> cl;
	xor [si], dh
	xor byte ptr [di], 0FFh
	xor byte ptr [si + 200h], dl			; }
ENDIF
ENDIF

crt_draw_cursor_graphics__cursor_save_positions:
	mov cs:[crt_cursor_dx], dx			; gem markør-maske og VRAM-offsets til hide
	mov cs:[crt_cursor_si], si
	mov cs:[crt_cursor_di], di
	pop ds
	mov [bx].XIOS_CCB.active, 0			; bx->active = 0;
	ret

; Rul grafik-VRAM op mellem linje SI og DI og ryd nederste linje.
vram_scroll_window_block:
IF HAS_V31_EXT
	push di
	push ds
	mov ax, di
	sub ax, si
	mov ah, byte ptr cs:[crt_v31_geom_params + 01h]
	mul ah
	mov cx, ax
	mov ax, si
	mov ah, byte ptr cs:[crt_v31_geom_params + 01h]
	mul ah
	shl ax, 1
	mov di, ax
	mov dx, word ptr cs:[crt_v31_geom_params + 03h]
	call vram_setup_page_segments
	push ds
	pop es

vram_scroll_window_block__copy_scanline_loop:
	mov si, di
	push ax
	xor ah, ah
	mov al, byte ptr cs:[crt_v31_geom_params + 01h]
	shl ax, 1
	add si, ax
	pop ax
	push di
	push cx
	rep movsw
	pop cx
	pop di
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne vram_scroll_window_block__stride_std
	add di, 2C0h
	jmp near ptr vram_scroll_window_block__next_strip
vram_scroll_window_block__stride_std:
	add di, 200h
vram_scroll_window_block__next_strip:
	dec dx
	jne vram_scroll_window_block__copy_scanline_loop
	pop ds
	pop si
	mov [bx].XIOS_CCB.active, 0
	jmp near ptr crt_clear_line_range
ELSE
	push di
	push ds
	mov ax, di
	sub ax, si
	mov ah, 0Ah
	mul ah
	mov cx, ax					; cx = (di - si) * 10 (ord pr. strip)
	mov ax, si
	mov ah, 0Ah
	mul ah
	shl ax, 1
	mov di, ax					; di = si * 20 (start-offset i VRAM)
	mov dx, 23h					; dx = 35 (antal kolonnestrips)
	call vram_setup_page_segments
	push ds
	pop es

vram_scroll_window_block__copy_scanline_loop:
	mov si, di					; do {
	add si, 14h					;   si = di + 20 (1 tekstrække ned)
	push di
	push cx
	rep movsw					;   memcpy16(di, si, cx);
	pop cx
	pop di
	add di, 200h					;   di += 0x200 (næste strip)
	dec dx
	jne vram_scroll_window_block__copy_scanline_loop	; } while (--dx != 0);
	pop ds
	pop si
	mov [bx].XIOS_CCB.active, 0			; bx->active = 0;
	jmp near ptr crt_clear_line_range		; return crt_clear_line_range(end_row);
ENDIF

; Beregn grafik-VRAM byte-offset (SI/DI) og bit-shift (CL) for række AL, kolonne DX.
vram_calc_char_offset:
IF HAS_V31_EXT
	mov ah, byte ptr cs:[crt_v31_geom_params + 01h]
	mul ah
	mov si, ax
	mov al, byte ptr cs:[crt_v31_geom_params + 02h]
	xor ah, ah
	mul dx
ELSE
	mov ah, 0Ah
	mul ah
	mov si, ax					; si = row * 10
	mov ax, 7
	mul dx						; ax = col * 7 (pixel-kolonne)
ENDIF
	cmp cs:[crt_mode_ah], 2				; if (crt_mode_ah == 2)
	jne vram_calc_char_offset__calc_plane_offset
	shl ax, 1					;   ax *= 2; /* 2bpp med-res */

vram_calc_char_offset__calc_plane_offset:
	mov cx, ax
	and ax, word ptr 0FFF0h				; strip_idx = pixel_x & ~15
IF HAS_V31_EXT
	mov dx, word ptr cs:[crt_v31_geom_params + 05h]
ELSE
	mov dx, 10h
ENDIF
	mul dx						; ax = strip_idx * 16
	add si, ax
	shl si, 1					; si = (row * 10 + strip_idx * 16) * 2
	mov di, si
	test cx, 8					; if (!(pixel_x & 8))
	jne vram_calc_char_offset__odd_char_offset
	inc si						;   si += 1;
	jmp short vram_calc_char_offset__mask_char_column

vram_calc_char_offset__odd_char_offset:
IF HAS_V31_EXT
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne vram_calc_char_offset__odd_std
	add di, 2C0h
	jmp near ptr vram_calc_char_offset__odd_inc
vram_calc_char_offset__odd_std:
	add di, 200h
vram_calc_char_offset__odd_inc:
	inc di
ELSE
	add di, 201h					; else di += 0x201;
ENDIF

vram_calc_char_offset__mask_char_column:
	and cx, word ptr 7				; cl = pixel_x & 7 (bit-shift)
	ret

; Lås CCB og opsæt ES = aktiv VRAM-side, DS = baggrunds-VRAM-side.
vram_setup_page_segments:
	push ax
	call ccb_acquire_lock				; ccb_acquire_lock();
	pop ax
	mov es, cs:[xios_vram_active_page]
	mov ds, cs:[xios_vram_back_page]
	ret

; CRT ESC-sekvens scratch-variable (gemt/genoprettet ved ESC-dispatch):
crt_state_flags         dw 0000h			; CRT tilstandsflag (bit 0 = escape aktiv, etc.)
crt_cursor_dx           dw 0000h			; Gemt DX (kolonne/parameter) under ESC-behandling
IF XIOS_VER GE 230
crt_cursor_al           db 00h				; Gemt AL (tegnkode) under ESC-behandling
ENDIF
crt_cursor_si           dw 0000h			; Gemt SI under ESC-behandling
crt_cursor_di           dw 0000h			; Gemt DI under ESC-behandling
crt_mode_ah             db 00h				; Gemt AH (tilstandsbyte) under ESC-behandling
IF XIOS_VER GE 230
crt_screen_attr         db 00h				; Aktuel tegnattribut til næste skærmudskrift
ENDIF

; Opslagstegn AL i ESC-tabel DI (Pascal-længde først) og hop via jump-tabel SI.
crt_dispatch_esc_char:
	xor cx, cx
	mov cl, [di]					; cx = tabel-længde
	inc di
	inc cx
	repne scasb					; søg baglæns-indeks i ESC-tabel
	pop si						; si = returadresse (peg på crt_esc_jump_table)
	shl cx, 1
	add si, cx
	jmp word ptr [si]				; goto jump_table[cx];

; DRI XIOS fn (IO_SWITCH): skift aktiv virtuel konsol til DL (omstiller grafik-/vinduesmodus og gentegner).
io_switch:
	cmp dl, cs:[xios4_active_vir_con]		; if (dl == active_vir_con) return;
	jne io_switch__check_active_window
	ret

io_switch__check_active_window:
	mov bx, cs:[xios4_cur_window_ptr]
	call ccb_check_background_active		; if (ccb_check_background_active()) return;
	je io_switch__reset_crt_timer
	ret

io_switch__reset_crt_timer:
	cmp cs:[crt_timer_flag], 0			; if (crt_timer_flag != 0)
	je io_switch__acquire_locks_and_switch
	mov cs:[crt_timer_flag], 1			;   crt_timer_flag = 1;

io_switch__acquire_locks_and_switch:
	call ccb_acquire_all_locks			; ccb_acquire_all_locks();
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_SCROLL_LOCK	; if (SCROLL_LOCK)
	je io_switch__set_inactive_and_lookup
	call rtm_delay_1_tick				;   rtm_delay_1_tick();

io_switch__set_inactive_and_lookup:
	or byte ptr [bx].XIOS_CCB.flags, CCB_FLG_INACTIVE	; old_ccb->flags |= CCB_FLG_INACTIVE;
	mov cl, [bx].XIOS_CCB.disp_mode			; old_mode = old_ccb->disp_mode;
	call get_ccb_by_index				; bx = get_ccb_by_index(dl);
	mov cs:[xios4_cur_window_ptr], bx		; cur_window_ptr = bx;
	and byte ptr [bx].XIOS_CCB.flags, (NOT CCB_FLG_INACTIVE) AND 0FFh	; bx->flags &= ~CCB_FLG_INACTIVE;
IF HAS_V31_EXT
	cmp cs:[xios_is_color_display], 0FFh
	jne io_switch__check_disp_mode
	push cx
	mov dx, 188h
	mov cx, 0Eh
	xor al, al
io_switch__blank_pal:
	out dx, al
	inc dx
	inc dx
	loop io_switch__blank_pal
	pop cx
io_switch__check_disp_mode:
ENDIF
	cmp cl, [bx].XIOS_CCB.disp_mode			; if (old_mode == bx->disp_mode)
	je crt_switch_active_window			;   goto crt_switch_active_window;
	push es
	les si, dword ptr cs:[xios_graphics_gcb_offset]

io_switch__wait_gcb_semaphore:
	mov al, 0FFh
	xchg es:[si], al				; while (xchg(gcb->lock, 0xFF) != 0)
	or al, al
	je io_switch__switch_gcb_page
	call rtm_delay_1_tick				;   rtm_delay_1_tick();
	jmp short io_switch__wait_gcb_semaphore

io_switch__switch_gcb_page:
	push si
	push es
	mov ah, 3
	call xios_crt_trigger_ca			; crt_trigger_ca(3); /* stop display */
	call crt_set_display_mode_timings		; crt_set_display_mode_timings();
	pop es
	pop si
	mov dx, cs:[xios_vram_back_page]
	mov es:[si + 1], dx				; gcb->vram_seg = xios_vram_back_page;
	mov byte ptr es:[si], 0				; gcb->lock = 0;
	pop es

; Aktivér CCB BX som forgrundsvindue, opdatér Z-orden, palet, clipping og skærmindhold.
crt_switch_active_window:
	push es
	push ds
	pop es
	mov dl, [bx].XIOS_CCB.con_idx
IF HAS_V31_EXT
	push dx
	call window_zorder_promote_top
	pop dx
	mov cs:[xios4_active_vir_con], dl
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh
ELSE
	call window_zorder_promote_top			; window_zorder_promote_top(bx->con_idx);
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh	; crt_cursor_col_cache = 0xFFFF;
	call palette_load_hardware_regs			; palette_load_hardware_regs();
ENDIF
	call window_update_clipped_flag			; window_update_clipped_flag();
	mov cx, [bx].XIOS_CCB.scroll_bottom
	push bx
	mov cs:[xios4_window_clip_flag], 0FFh		; window_clip_flag = 0xFF;
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (!(WINDOW)) {
	jne crt_switch_active_window__refresh_screen_lines
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_CLIPPED	;   if (CLIPPED) {
	je crt_switch_active_window__refresh_screen_lines
	mov cs:[xios4_window_clip_flag], 0		;     window_clip_flag = 0;
	call xios_clip_repaint_windows			;     xios_clip_repaint_windows();
	mov bx, offset xios_vmenu_line_offsets
	mov cx, 18h					;     bx = vmenu_line_offsets; cx = 24; } }

crt_switch_active_window__refresh_screen_lines:
	call crt_refresh_lines_loop			; crt_refresh_lines_loop(bx, cx);
	pop bx
	xor byte ptr cs:[crt_line_buf_toggle], 80h	; toggle DMA-buffer;
	call crt_load_cursor_hardware_regs		; crt_load_cursor_hardware_regs();
	mov ah, 1
	call xios_crt_trigger_ca			; crt_trigger_ca(1); /* start display */
IF HAS_V31_EXT
	call palette_load_hardware_regs
ENDIF
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (!(WINDOW))
	jne crt_switch_active_window__release_locks_and_ret
	call crt_update_hw_cursor			;   crt_update_hw_cursor();

crt_switch_active_window__release_locks_and_ret:
IF HAS_V31_EXT
	call ccb_release_all_locks
	pop es
	ret
ELSE
	call ccb_release_all_locks			; ccb_release_all_locks();
	pop es
	ret
ENDIF

; Test om nuværende CCB BX har en baggrundsproces aktiv i SYSDAT-CCB (NZ = ja).
ccb_check_background_active:
	mov si, [bx].XIOS_CCB.dri_ccb_sysdat
	test [si].DRI_CCB_T.c_state, 8			; return dri_ccb->c_state & 8;
	ret

; DRI XIOS fn (IO_STATLINE): ryd (io_statline_clear) eller tegn 25. statuslinje i skærmram.
IF HAS_V31_EXT
io_statline_con_puts_show:
	push bp
	mov bp, 02FFh
	jmp short io_statline__set_reader

io_statline_con_puts_poll:
	push bp
	mov bp, 00FFh
	jmp short io_statline__set_reader

io_statline_clear:
	xor cx, cx
	mov dx, cx

io_statline:
	push bp
	mov bp, 00FFh
io_statline__set_reader:
	mov bx, offset vmenu_screen_buffer_b

io_statline__acquire_lock:
	db 6Ah, 00h					; push +00
	db 68h						; push offset xios_vmenu_str_console
	dw offset xios_vmenu_str_console
io_statline__wait_lock:
	mov al, 0FFh
	mov si, word ptr cs:[xios_vmenu_str_time + 02Eh]
	xchg byte ptr cs:[si + xios_vmenu_str_console], al
	cmp al, 0FFh
	jne io_statline__got_lock
	call rtm_delay_1_tick
	jmp short io_statline__wait_lock

io_statline__got_lock:
	pop bp
	pop di
	mov si, bp
	cld
	push es
	push ds
	push bx
	mov ax, cs
	mov es, ax
	mov al, 0FFh
	mov bx, cs:[xios4_cur_window_ptr]
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW
	jne io_statline__jmp_exit_pop
	jcxz io_statline__check_saved_mode
	push di
	cmp cx, 0FFFFh
	jne io_statline__set_user_line
	cmp [bx].XIOS_CCB.scroll_bottom, 19h
	jne io_statline__upd_cursor_default
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_CLIPPED
	jne io_statline__upd_cursor_default
	call ccb_acquire_lock
	call rtm_delay_1_tick
	mov di, word ptr cs:[xios_vmenu_str_time + 02Ch]
	mov word ptr cs:[di + xios_vmenu_str_console], 0FFFFh
	call crt_refresh_all_lines
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	call rtm_delay_1_tick
	mov [bx].XIOS_CCB.active, 0
io_statline__upd_cursor_default:
	call crt_update_cursor_dispatch
	pop di
io_statline__jmp_default:
	jmp near ptr io_statline__save_and_render_default

io_statline__jmp_exit_pop:
	jmp near ptr io_statline__exit_pop

io_statline__check_saved_mode:
	jmp near ptr io_statline__check_saved_mode_v31

io_statline__set_user_line:
	push dx
	push cx
	cmp [bx].XIOS_CCB.scroll_bottom, 19h
	jne io_statline__store_user_ptr
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_CLIPPED
	jne io_statline__store_user_ptr
	push cx
	call ccb_acquire_lock
	call rtm_delay_1_tick
	mov di, word ptr cs:[xios_vmenu_str_time + 02Ch]
	pop word ptr cs:[di + xios_vmenu_str_console]
	call crt_refresh_all_lines
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	call rtm_delay_1_tick
	mov [bx].XIOS_CCB.active, 0

io_statline__store_user_ptr:
	pop cx
	pop dx
	mov di, word ptr cs:[xios_vmenu_str_time + 02Ch]
	mov word ptr cs:[di + xios_vmenu_str_console], cx
	pop di
	jmp short io_statline__copy_user_line_ds

io_statline__check_saved_mode_v31:
	push di
	mov di, word ptr cs:[xios_vmenu_str_time + 02Ch]
	add di, si
	cmp word ptr [di], 0FFFFh
	pop di
	je io_statline__save_and_render_default

io_statline__copy_user_line:
	jcxz io_statline__exit_pop
io_statline__copy_user_line_ds:
	mov ds, dx
	mov si, cx
	mov dx, di
	jmp near ptr io_statline__render_to_line_buffer

io_statline__exit_pop:
	pop bx
	jmp near ptr io_statline__release_and_exit

io_statline__save_and_render_default:
	mov dx, di
	mov di, bp
	add di, word ptr cs:[xios_vmenu_str_time + 02Ch]
	mov word ptr [di], 0FFFFh

io_statline__render_default_line:
	mov di, word ptr cs:[xios_vmenu_str_time + 00Ch]
	mov al, 20h
	mov cx, word ptr cs:[xios_vmenu_str_time + 01Eh]
	sub cx, di
	add di, bp
	rep stosb
	mov di, word ptr cs:[xios_vmenu_str_time + 020h]
	mov cx, word ptr cs:[xios_vmenu_str_time + 024h]
	sub cx, di
	add di, bp
	rep stosb
	mov al, cs:[xios4_active_vir_con]
	mov bx, cs:[xios4_cur_window_ptr]
	mov bx, [bx].XIOS_CCB.dri_ccb_sysdat
	add al, 30h
	mov di, bp
	add di, word ptr cs:[xios_vmenu_str_time + 00Ch]
	mov [di], al
	mov di, bp
	add di, word ptr cs:[xios_vmenu_str_time + 020h]
	mov word ptr [di], 2030h
	mov si, [bx]
	test si, si
	je io_statline__check_status_bits
	mov al, [si].DRI_CCB_T.c_ext_24
	call vmenu_format_two_digits
	mov di, bp
	add di, word ptr cs:[xios_vmenu_str_time + 020h]
	mov [di], ax
	lea si, [si].PROC_DESC.proc_name
	mov di, bp
	add di, word ptr cs:[xios_vmenu_str_time + 010h]
	mov cx, 4
	rep movsw

io_statline__check_status_bits:
	mov cx, [bx].DRI_CCB_T.c_state
	test cx, 80h
	je io_statline__check_other_status
	mov di, bp
	add di, word ptr cs:[xios_vmenu_str_time + 016h]
	mov word ptr [di], 5392h
	jmp short io_statline__check_printer_status

io_statline__check_other_status:
	test cx, 100h
	je io_statline__check_printer_status
	mov di, bp
	add di, word ptr cs:[xios_vmenu_str_time + 016h]
	mov word ptr [di], 4F92h

io_statline__check_printer_status:
	test cx, 200h
	je io_statline__select_window_opt_str
	mov di, bp
	add di, word ptr cs:[xios_vmenu_str_time + 01Ah]
	mov word ptr [di], 5092h
	mov byte ptr [di + 2], '='
	mov al, [bx].DRI_CCB_T.c_mimic
	call vmenu_format_two_digits
	mov [di + 3], ax

io_statline__select_window_opt_str:
	mov si, offset xios_vmenu_opt_locked
	test cx, 8
	jne io_statline__render_disk_drive_letters
	mov si, offset xios_vmenu_opt_dynamic
	test cx, 1
	je io_statline__render_disk_drive_letters
	mov si, offset xios_vmenu_opt_buffered
	test cx, 4
	je io_statline__render_disk_drive_letters
	mov si, offset xios_vmenu_opt_buffer

io_statline__render_disk_drive_letters:
	mov di, bp
	add di, word ptr cs:[xios_vmenu_str_time + 00Eh]
	mov cx, 8
	rep movsb
	push dx
	mov cx, 10h
	mov ah, 'A'
	mov al, 20h
	mov dx, word ptr cs:[sysdat_nlstdev]
	mov di, bp
	add di, word ptr cs:[xios_vmenu_str_time + 014h]

io_statline__drive_letter_loop:
	shr dx, 1
	jae io_statline__skip_drive_letter
	xchg ah, al
	stosb
	xchg ah, al
	jmp short io_statline__next_drive_letter

io_statline__skip_drive_letter:
	stosb

io_statline__next_drive_letter:
	inc ah
	loop io_statline__drive_letter_loop
	pop dx
	mov si, 80h
	mov di, bp
	add di, word ptr cs:[xios_vmenu_str_time + 024h]
	mov cx, 3

io_statline__time_digits_loop:
	lodsb
	call vmenu_format_single_digit
	stosw
	inc di
	loop io_statline__time_digits_loop
	cmp dl, 0
	jne io_statline__load_console_str
	test cs:[kbd_lock_state], 20h
	je io_statline__check_window_mode_flag
	mov si, offset xios_vmenu_opt_lock
	mov di, bp
	add di, word ptr cs:[xios_vmenu_str_time + 022h]
	mov cx, 4
	rep movsb

io_statline__check_window_mode_flag:
	cmp cs:[xios4_vir_con_mode], 0
	je io_statline__check_window_titles
	mov di, bp
	add di, word ptr cs:[xios_vmenu_str_time + 012h]
	mov byte ptr [di], 7

io_statline__check_window_titles:
	test cs:[xios4_window_clip_flag], 0FFh
	jne io_statline__load_console_str
	mov cx, NUM_VIR_CONS
	mov si, offset xios_ccb_table
	push dx
	push bp

io_statline__window_title_loop:
	lodsw
	xchg bx, ax
	push cx
	push si
	push es
	call window_draw_title
	pop es
	pop si
	pop cx
	loop io_statline__window_title_loop
	pop bp
	pop dx

io_statline__load_console_str:
	mov si, bp

io_statline__render_to_line_buffer:
	mov di, offset vmenu_line_render_buffer
	mov ah, byte ptr cs:[vmenu_statline_attr]
	mov cx, 50h
	pop bx

io_statline__output_char_loop:
	call bx
	stosw
	loop io_statline__output_char_loop
	xor al, al

io_statline__release_and_exit:
	pop ds
	mov di, bp
	add di, word ptr cs:[xios_vmenu_str_time + 02Eh]
	mov byte ptr [di], 0
	pop es
	pop bp
	ret

vmenu_screen_buffer_b:
	lodsb
	ret

vmenu_screen_buffer_d:
	lodsw
	ret

ww_statline:
	mov bx, offset vmenu_screen_buffer_d
	push bp
	jmp near ptr io_statline__acquire_lock

vmenu_format_single_digit:
	mov ah, '3'
	ror ax, 4
	ror ah, 4
	ret

vmenu_format_two_digits:
	aam 10
	add ax, 3030h
	xchg al, ah
	cmp al, '0'
	jne vmenu_format_two_digits__ret
	mov al, 20h
	xchg al, ah
vmenu_format_two_digits__ret:
	ret

vmenu_active_flag       EQU 0				; placeholder til rtc.asm (5BD8h)
vmenu_statline_attr     db 08h

; INT 28h fn 62: Returner DX:CX -> statuslinje-buffer (DS:5BD8h).
int28_fn_62_get_statline_buf:
	mov dx, offset xios_vmenu_str_console
	push ds
	pop cx
	ret

vmenu_get_statline_buf_di:
	mov di, offset xios_vmenu_str_console
	ret

vmenu_dummy_ret_zero:
	xor ax, ax
	ret

; INT 28h fn 56: Tjek scroll_mode i NVRAM (returnerer AH=1 hvis line-scroll, AH=0 hvis soft-scroll).
int28_fn_56_check_scroll_mode:
	mov ax, 0
	mov bx, offset xios_autoconfig_table
	test [bx].NVRAM.scroll_mode, 1
	jne int28_fn_56__ret
	jmp short int28_fn_56__inc
int28_fn_56__inc:
	inc ah
int28_fn_56__ret:
	ret

; INT 28h fn 69: Vis besked på statuslinje og vent på tast.
int28_fn_69_statline_prompt:
	xor di, di
	mov ax, di
	call vmenu_get_statline_buf_di
	mov di, ax
	jmp short con_puts__push_wait

con_puts:
	call vmenu_get_statline_buf_di
	xor ax, ax
	push es
	mov di, ax
	shl di, 1
	mov di, offset vmenu_buf_msg_prompt
	push di
	push ax
	push di
	mov cx, ds
	mov es, cx
	mov cx, 32h
	mov al, 20h
	rep stosb
	lodsb
	mov cl, al
	pop di
	rep movsb
	pop di
	pop cx
	mov dx, cs
	pop es

con_puts__push_wait:
	push bx
con_puts__wait_input:
	push di
	push cx
	push dx
	mov ax, di
	call io_statline_con_puts_show
	pop dx
	pop cx
	pop di
	cmp al, 0FFh
	jne con_puts__signal_prompt
	call rtm_delay_1_tick
	jmp short con_puts__wait_input

con_puts__signal_prompt:
	inc cs:[crt_timer_flag]
	mov cs:[kbd_prefix_flag], 0FFh
	mov dx, 13h
	push di
	call rtm_timer_wait
	pop di
	pop bx
	mov al, cs:[kbd_prefix_char]
	mov cx, 0FFFFh
	push ax

con_puts__poll_clear:
	push cx
	push dx
	mov ax, di
	call io_statline_con_puts_poll
	pop dx
	pop cx
	cmp al, 0FFh
	je con_puts__poll_clear
	pop ax
	ret
ELSE
io_statline_clear:
	xor cx, cx

io_statline:
	mov bx, offset vmenu_screen_buffer_b

io_statline__acquire_lock:
	mov al, 0FFh					; while (xchg(vmenu_active_flag, 0xFF) == 0xFF)
	xchg cs:[vmenu_active_flag], al
	cmp al, 0FFh
	jne io_statline__setup_buffer
	call rtm_delay_1_tick				;   rtm_delay_1_tick();
	jmp short io_statline__acquire_lock

io_statline__setup_buffer:
	cld
	push es
	push ds
	push bx
	mov ax, cs
	mov es, ax
	mov al, 0FFh
	jcxz io_statline__check_saved_mode		; if (cx != 0)
	mov cs:[vmenu_saved_bx], cx			;   vmenu_saved_bx = cx;

io_statline__check_saved_mode:
	cmp cs:[vmenu_saved_bx], -1			; if (vmenu_saved_bx == -1) goto default;
	je io_statline__render_default_line
	jcxz io_statline__exit_pop			; if (cx == 0) goto release;
	mov ds, dx
	mov si, cx
	jmp near ptr io_statline__render_to_line_buffer	; kopiér dx:cx -> linjebuffer

io_statline__exit_pop:
	pop bx
	jmp near ptr io_statline__release_and_exit

io_statline__render_default_line:
	mov di, offset vmenu_buf_con_num		; blank statuslinje-felter
	mov al, 20h
	mov cx, offset xios_vmenu_str_printer
	sub cx, di
	rep stosb
	mov di, offset vmenu_buf_prn_num
	mov cx, offset xios_vmenu_str_time
	sub cx, di
	rep stosb
	mov al, cs:[xios4_active_vir_con]
	add al, 30h
	mov cs:[vmenu_buf_con_num], al			; vmenu_buf_con_num = '0' + active_con
	mov cs:[vmenu_buf_prn_num], 2030h
	mov bx, cs:[xios4_cur_window_ptr]
	mov bx, [bx].XIOS_CCB.dri_ccb_sysdat
	mov si, [bx]					; si = dri_ccb->c_owner (PROC_DESC)
	test si, si					; if (si != NULL) {
	je io_statline__check_status_bits
	mov al, [si].DRI_CCB_T.c_ext_24
	call vmenu_format_two_digits
	mov cs:[vmenu_buf_prn_num], ax			;   vis printer/ekstra-tal
	lea si, [si].PROC_DESC.proc_name
	mov di, offset vmenu_buf_process_name
	mov cx, 4
	rep movsw					;   kopiér 8-tegns procesnavn; }

io_statline__check_status_bits:
	mov cx, [bx].DRI_CCB_T.c_state			; DRI CCB+0x0E (c_ext/status felt), bit 7 = printer status
	test cx, 80h					; if (c_state & 0x80)
	je io_statline__check_other_status
	mov word ptr cs:[vmenu_buf_status_flags], 5392h	;   vis 'S' (0x92, 'S')
	jmp short io_statline__check_printer_status

io_statline__check_other_status:
	test cx, 100h					; else if (c_state & 0x100)
	je io_statline__check_printer_status
	mov word ptr cs:[vmenu_buf_status_flags], 4F92h	;   vis 'O' (0x92, 'O')

io_statline__check_printer_status:
	test cx, 200h					; if (c_state & 0x200) {
	je io_statline__select_window_opt_str
	mov di, offset vmenu_buf_prn_status
	mov word ptr [di], 5092h			;   "P=<mimic>"
	mov byte ptr [di + 2], '='
	mov al, [bx].DRI_CCB_T.c_mimic
	call vmenu_format_two_digits
	mov [di + 3], ax				; }

io_statline__select_window_opt_str:
	mov si, offset xios_vmenu_opt_locked		; vælg status-streng ud fra c_state-bits
	test cx, 8					; if (c_state & 8) "Locked"
	jne io_statline__render_disk_drive_letters
	mov si, offset xios_vmenu_opt_dynamic		; else if (!(c_state & 1)) "Dynamic"
	test cx, 1
	je io_statline__render_disk_drive_letters
	mov si, offset xios_vmenu_opt_buffered		; else if (!(c_state & 4)) "Buffered"
	test cx, 4
	je io_statline__render_disk_drive_letters
	mov si, offset xios_vmenu_opt_buffer		; else "Buffer"

io_statline__render_disk_drive_letters:
	mov di, offset vmenu_buf_mode_str
	mov cx, 8
	rep movsb					; kopiér 8-tegns mode-streng
	mov cx, 10h					; for (i = 0; i < 16; i++, ch++) {
	mov ah, 'A'
	mov al, 20h
	mov dx, word ptr cs:[sysdat_nlstdev]
	mov di, offset vmenu_buf_drive_map

io_statline__drive_letter_loop:
	shr dx, 1					;   if (sysdat_nlstdev & (1 << i))
	jae io_statline__skip_drive_letter
	xchg ah, al					;     *di++ = 'A' + i;
	stosb
	xchg ah, al
	jmp short io_statline__next_drive_letter

io_statline__skip_drive_letter:
	stosb						;   else *di++ = ' ';

io_statline__next_drive_letter:
	inc ah
	loop io_statline__drive_letter_loop		; }
	mov si, 80h					; /* SYSDAT:0x80..0x82 = BCD HH:MM:SS */
	mov di, offset xios_vmenu_str_time
	mov cx, 3

io_statline__time_digits_loop:
	lodsb						; for (i = 0; i < 3; i++, di += 3) {
	call vmenu_format_single_digit			;   formatér BCD-byte til 2 ASCII-cifre
	stosw
	inc di
	loop io_statline__time_digits_loop		; }
	mov al, cs:[kbd_lock_state]
	test al, 20h					; if (kbd_lock_state & 0x20)
	je io_statline__check_window_mode_flag
	mov si, offset xios_vmenu_opt_lock
	mov di, offset vmenu_buf_kbd_lock
	mov cx, 4
	rep movsb					;   vis "LOCK" i statuslinje;

io_statline__check_window_mode_flag:
	cmp cs:[xios4_vir_con_mode], 0			; if (xios4_vir_con_mode != 0)
	je io_statline__check_window_titles
	mov cs:[vmenu_buf_mode_flag], 7			;   vmenu_buf_mode_flag = 7;

io_statline__check_window_titles:
	test cs:[xios4_window_clip_flag], 0FFh		; if (!xios4_window_clip_flag) {
	jne io_statline__load_console_str
	mov cx, NUM_VIR_CONS
	mov si, offset xios_ccb_table

io_statline__window_title_loop:
	lodsw						;   for (i = 0; i < NUM_VIR_CONS; i++)
	xchg bx, ax
	push cx
	push si
	push es
	call window_draw_title				;     window_draw_title(xios_ccb_table[i]);
	pop es
	pop si
	pop cx
	loop io_statline__window_title_loop		; }

io_statline__load_console_str:
	mov si, offset xios_vmenu_str_console

io_statline__render_to_line_buffer:
	mov di, offset vmenu_line_render_buffer
	mov ah, 8
	mov cx, 50h
	pop bx

io_statline__output_char_loop:
	call bx						; for (i = 0; i < 80; i++)
	stosw						;   vmenu_line_render_buffer[i] = bx();
	loop io_statline__output_char_loop
	xor al, al

io_statline__release_and_exit:
	mov cs:[vmenu_active_flag], 0			; vmenu_active_flag = 0;
	pop ds
	pop es
	ret

vmenu_screen_buffer_b:
	lodsb						; return (0x08 << 8) | *si++;
	ret

vmenu_screen_buffer_d:
	lodsw						; return *si++;
	ret

; Tegn statuslinje fra DS:SI med fulde attribut-ord (char+attr).
ww_statline:
	mov bx, offset vmenu_screen_buffer_d		; reader = lodsw;
	jmp near ptr io_statline__acquire_lock

; Formatér BCD-byte AL til 2 ASCII-cifre i AX.
vmenu_format_single_digit:
	mov ah, '3'
	ror ax, 4
	ror ah, 4
	ret

; Formatér binær værdi AL (0..99) til 2 ASCII-tegn i AX (med foranstillet mellemrum).
vmenu_format_two_digits:
	aam 10						; ah = al / 10; al = al % 10;
	add ax, 3030h
	xchg al, ah					; al = tiere + '0', ah = enere + '0'
	cmp al, '0'					; if (al == '0')
	jne vmenu_format_two_digits__ret
	mov al, 20h
	xchg al, ah					;   al = enere, ah = ' ';
vmenu_format_two_digits__ret:
	ret

vmenu_active_flag       db 00h				; Vmenu aktiv: 0=inaktiv, non-zero=vmenu vist
vmenu_saved_bx          dw 0FFFFh			; Gemt BX under vmenu (0xFFFF = ugyldig/ikke sat)

; Vis længde-præfikset besked (CS:SI) på statuslinjen, vent på tast og returner den i AL.
con_puts:
	push es
	mov di, offset vmenu_buf_msg_prompt
	push di
	push di
	push ds
	pop es
	mov cx, 32h
	mov al, 20h
	rep stosb					; blank 50-tegns beskedfelt
	lodsb
	mov cl, al
	pop di
	rep movsb					; kopiér længde-præfikset beskedtekst
	mov bx, cs:[xios4_cur_window_ptr]
	call ccb_acquire_lock				; ccb_acquire_lock();
	call rtm_delay_1_tick
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh	; skjul HW-cursor
	push [bx].XIOS_CCB.scroll_bottom
	mov ax, 18h
	call crt_update_scroll_bottom			; tving 24-linjers tilstand (vis statuslinje)
	pop ax
	pop cx
	mov dx, cs
	pop es
	push ax
	push bx
	call io_statline				; io_statline(cs:vmenu_buf_msg_prompt);
	inc cs:[crt_timer_flag]				; bip/blink
	mov cs:[kbd_prefix_flag], 0FFh			; anmod om næste tastetryk
	mov dx, 13h
	call rtm_timer_wait				; rtm_timer_wait(0x13);
	mov cx, 0FFFFh
	call io_statline				; gendan normal statuslinje
	pop bx
	pop ax
	push es
	call crt_update_scroll_bottom			; gendan oprindelig scroll_bottom
	mov [bx].XIOS_CCB.active, 0			; bx->active = 0;
	call crt_update_cursor_dispatch			; gendan cursor
	pop es
	mov al, cs:[kbd_prefix_char]			; return kbd_prefix_char;
	ret
ENDIF

; INT 28h fn 0: skift aktiv konsol til grafikmodus (AH=modus) og allokér GCB ES:CX.
int28_fn_00_graphics_mode:
	mov es, dx
	xchg si, cx
	call get_cur_process_ccb			; bx = cur_ccb, dl = cur_con
	cmp cs:[xios_graphics_gcb_segment], 0		; if (gcb_seg != 0 && dl != owner_con) {
	je int28_fn_00_graphics_mode__check_window_mode
	cmp dl, cs:[xios_graphics_owner_con]
	je int28_fn_00_graphics_mode__check_window_mode
	mov si, offset boot_msg_graphics_reserved
	call con_puts					;   con_puts(reserved_msg);
	mov cl, 0
	call rtm_process_svc_call
	mov al, 0FFh					;   return 0xFF; }
	ret

int28_fn_00_graphics_mode__check_window_mode:
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (bx->flags & CCB_FLG_WINDOW) {
	je int28_fn_00_graphics_mode__init_graphics_ccb
	mov dx, cs:[xios_vram_back_page]
	mov es:[si + 1], dx				;   gcb->vram_seg = xios_vram_back_page;
	jmp near ptr int28_fn_00_graphics_mode__exit_ok	;   return 0; }

int28_fn_00_graphics_mode__init_graphics_ccb:
	mov cs:[xios_graphics_owner_con], dl		; owner_con = dl; gcb_ptr = es:si;
	mov cs:[xios_graphics_gcb_offset], si
	mov cs:[xios_graphics_gcb_segment], es
	mov dx, es:[si + 1]
	mov cs:[xios_graphics_saved_buf_seg], dx
	mov cs:[crt_mode_ah], ah
	mov dx, 4Fh					; max_col = (ah == 2) ? 39 : 79
	cmp ah, 2
	jne int28_fn_00_graphics_mode__setup_screen_cols
	mov dx, 27h

int28_fn_00_graphics_mode__setup_screen_cols:
	mov [bx].XIOS_CCB.max_col, dx
	inc dx
	mov [bx].XIOS_CCB.wrap_col, dl			; wrap_col = max_col + 1
	call ccb_acquire_all_locks
	call rtm_delay_1_tick
	or byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; bx->flags |= CCB_FLG_WINDOW
	mov [bx].XIOS_CCB.disp_mode, CCB_DISP_GFX	; bx->disp_mode = CCB_DISP_GFX
	mov dx, cs:[xios_graphics_saved_buf_seg]
	mov cs:[xios_vram_back_page], dx
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_INACTIVE	; if (!(bx->flags & CCB_FLG_INACTIVE)) {
	jne int28_fn_00_graphics_mode__setup_display_list
	mov ah, 3
	call xios_crt_trigger_ca			;   crt_trigger_ca(3);
	call crt_set_graphics_timings			;   crt_set_graphics_timings(); }

int28_fn_00_graphics_mode__setup_display_list:
	mov es, cs:[xios_sysdat_segment_ptr]
	xor si, si
	mov dx, 0					; start_addr = (mode == 1) ? 0 : 0x4000;
	cmp cs:[crt_mode_ah], 1
	je int28_fn_00_graphics_mode__fill_display_list_loop
	mov dx, 4000h

int28_fn_00_graphics_mode__fill_display_list_loop:
	mov di, [bx + si]				; for (row = 0; row < 16; row++) {
	mov ax, dx
IF HAS_V31_EXT
	mov cx, word ptr cs:[crt_v31_geom_params + 03h]
ELSE
	mov cx, 23h					;   35 ord pr. 82730 grafiklinje-deskriptor
ENDIF

int28_fn_00_graphics_mode__fill_entry_words:
	stosw						;   *di++ = ax; ax += stride;
IF HAS_V31_EXT
	add ax, word ptr cs:[crt_v31_geom_params + 05h]
ELSE
	add ax, word ptr 10h
ENDIF
	loop int28_fn_00_graphics_mode__fill_entry_words
	mov word ptr es:[di], 8200h			; 82730: cmd=0x82 (line descriptor afslutning), param=0
	inc si
	inc si
	inc dx
IF HAS_V31_EXT
	mov ax, word ptr cs:[crt_v31_geom_params + 05h]
	cmp dl, al
ELSE
	cmp dl, 10h
ENDIF
	jb int28_fn_00_graphics_mode__fill_display_list_loop	; }
	mov word ptr es:[di], 8100h			; 82730: cmd=0x81 EOF (end of frame), param=0
IF HAS_V31_EXT
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne int28_fn_00_graphics_mode__mono_std
	mov ax, 0C480h
	jmp near ptr int28_fn_00_graphics_mode__check_color
int28_fn_00_graphics_mode__mono_std:
	mov ax, 0CCC0h
int28_fn_00_graphics_mode__check_color:
ELSE
IF XIOS_VER GE 230
	mov ax, 0CCC0h					; default mono-palet (0xC0, 0xCC)
ELSE
IF NUM_VIR_CONS EQ 1
	mov ax, 0C480h					; default mono-palet i v2.2 XIOS1 (0x80, 0xC4)
ELSE
	mov ax, 00CC0h					; default mono-palet i v2.2 XIOS4 (0xC0, 0x0C)
ENDIF
ENDIF
ENDIF
	cmp cs:[xios_is_color_display], 0FFh		; if (color_display)
	jne int28_fn_00_graphics_mode__setup_palette
	mov ax, 1240h					;   farvepalet (0x40, 0x12)

int28_fn_00_graphics_mode__setup_palette:
	cmp cs:[crt_mode_ah], 2				; if (crt_mode_ah != 2)
	je int28_fn_00_graphics_mode__clear_vram_and_done
	mov al, [bx].XIOS_CCB.video_mode
	ror al, 4					;   al = swap_nibbles(bx->video_mode);

int28_fn_00_graphics_mode__clear_vram_and_done:
	lea si, [bx].XIOS_CCB.palette
	mov [si], al					; bx->palette[0] = al;
	mov [si + 8], ah				; bx->palette[8] = ah;
	mov ax, cs:[xios_vram_back_page]
	les si, dword ptr cs:[xios_graphics_gcb_offset]
	mov es:[si + 1], ax				; gcb->vram_seg = xios_vram_back_page;
	mov es, ax
	mov cx, 4000h
	xor ax, ax
	xor di, di
	rep stosw					; memset16(back_page, 0, 16384); /* ryd 32 KB VRAM */
	or [bx].XIOS_CCB.flags, CCB_FLG_CUR_OFF		; bx->flags |= CCB_FLG_CUR_OFF;
	mov bx, cs:[xios4_cur_window_ptr]
	call crt_switch_active_window			; crt_switch_active_window();

int28_fn_00_graphics_mode__exit_ok:
	lea bx, [bx].XIOS_CCB.active			; return &bx->active i DX:BX;
	mov dx, word ptr cs:[xios_sysdat_segment_val]
	ret

; INT 28h fn 1: forlad grafikmodus og gendan standard tekstmodus/palet/font.
int28_fn_01_char_mode:
	cmp cs:[xios_graphics_gcb_segment], 0		; if (gcb_seg == 0) return;
	je int28_fn_01_char_mode__ret
	call get_cur_process_ccb			; bx = cur_ccb, dl = cur_con
	cmp dl, cs:[xios_graphics_owner_con]		; if (dl != owner_con) return;
	jne int28_fn_01_char_mode__ret
	les si, dword ptr cs:[xios_graphics_gcb_offset]
	mov cs:[xios_graphics_gcb_segment], 0		; gcb_seg = 0; /* frigiv grafik-lås */
	mov ax, cs:[xios_graphics_saved_buf_seg]
	mov es:[si + 1], ax				; gcb->vram_seg = saved_buf_seg;
	mov byte ptr es:[si], 0				; gcb->lock = 0;
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (!(WINDOW)) return;
	je int28_fn_01_char_mode__ret
	and byte ptr [bx].XIOS_CCB.flags, (NOT CCB_FLG_WINDOW) AND 0FFh	; bx->flags &= ~CCB_FLG_WINDOW;
	mov [bx].XIOS_CCB.disp_mode, CCB_DISP_TEXT	; bx->disp_mode = CCB_DISP_TEXT;
	call palette_init_default_colors		; palette_init_default_colors();
	mov ax, word ptr [bx].XIOS_CCB.palette
	mov [bx].XIOS_CCB.char_attr, ah			; bx->char_attr = bx->palette[1];
	mov [bx].XIOS_CCB.attr, 8			; bx->attr = 8;
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_INACTIVE	; if (!(INACTIVE)) {
	jne int28_fn_01_char_mode__restore_screen_size
	mov ah, 3
	call xios_crt_trigger_ca			;   crt_trigger_ca(3);
	call crt_set_text_timings_and_flip		;   crt_set_text_timings_and_flip();
IF NUM_VIR_CONS EQ 1
	call crt_copy_vram_page_1con			;   crt_copy_vram_page_1con();
ENDIF

int28_fn_01_char_mode__restore_screen_size:
	mov [bx].XIOS_CCB.wrap_col, 50h			; } bx->wrap_col = 80;
	mov [bx].XIOS_CCB.max_col, 4Fh			; bx->max_col = 79;
	call crt_esc_E_cls				; crt_esc_E_cls();
	and [bx].XIOS_CCB.flags, (NOT CCB_FLG_CUR_OFF) AND 0FFFFh	; bx->flags &= ~CCB_FLG_CUR_OFF;
	call ccb_acquire_all_locks			; ccb_acquire_all_locks();
	mov bx, cs:[xios4_cur_window_ptr]
	call crt_switch_active_window			; crt_switch_active_window();

int28_fn_01_char_mode__ret:
	ret

; Slå aktuel kørende proces' CCB op i BX (DL = konsolnummer).
get_cur_process_ccb:
	mov bx, cs:[sysdat_rlr]
	mov dl, [bx].PROC_DESC.cns			; dl = rlr->cns;
	jmp near ptr get_ccb_by_index			; return get_ccb_by_index(dl);

; Skift 82730 timing-parametre (tekst vs. grafik), byt VRAM-sider og send CA.
crt_set_display_mode_timings:
	cmp cs:[bx].XIOS_CCB.disp_mode, CCB_DISP_TEXT	; if (bx->disp_mode == CCB_DISP_TEXT)
	je crt_set_text_timings_and_flip		;   goto set_text_timings;

crt_set_graphics_timings:
IF HAS_V31_EXT
	mov cs:[crt_dma_desc_count], 000Fh
	push ax
	mov ax, word ptr cs:[crt_v31_geom_params + 03h]
	mov cs:[crt_dma_desc_buf_ptr], ax
	pop ax
	add cs:[crt_dma_desc_buf_ptr], 8700h
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne crt_set_graphics_timings__std
	mov si, offset crt_82730_14line_gfx_timing
	jmp near ptr crt_set_graphics_timings__jmp
crt_set_graphics_timings__std:
	mov si, offset crt_82730_gfx_timing_block
crt_set_graphics_timings__jmp:
	jmp short crt_flip_page_and_copy

crt_set_text_timings_and_flip:
	push ax
	mov al, byte ptr cs:[crt_v31_geom_params + 01h]
	xor ah, ah
	mov cs:[crt_dma_desc_count], ax
	pop ax
	dec cs:[crt_dma_desc_count]
	mov cs:[crt_dma_desc_buf_ptr], 8750h
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne crt_set_text_timings__std
	mov si, offset crt_82730_text_timing_block
	jmp near ptr crt_flip_page_and_copy
crt_set_text_timings__std:
	mov si, offset crt_82730_10line_text_timing
ELSE
	mov cs:[crt_dma_desc_count], 000Fh		; 16 scanlinjer/tegnrække (grafiktilstand, LPR=15)
	mov cs:[crt_dma_desc_buf_ptr], 8723h		; 82730: cmd=0x87 LD_MAX_DMA_COUNT, param=0x23=35 (grafik)
	mov si, offset crt_82730_gfx_timing_block
	jmp short crt_flip_page_and_copy

crt_set_text_timings_and_flip:
	mov cs:[crt_dma_desc_count], 0009h		; 10 scanlinjer/tegnrække (tekst, LPR=9)
	mov cs:[crt_dma_desc_buf_ptr], 8750h		; 82730: cmd=0x87 LD_MAX_DMA_COUNT, param=0x50=80 (tekst)
	mov si, offset crt_82730_text_timing_block
ENDIF

crt_flip_page_and_copy:
	mov ax, cs:[xios_vram_back_page]		; byt active_page og back_page
	mov dx, cs:[xios_vram_active_page]
	mov cs:[xios_vram_active_page], ax
	mov cs:[xios_vram_back_page], dx
	push ds
	push si
	xor bp, bp
	mov cx, 4 * NUM_VIR_CONS			; kopiér/byt 2K-blokke via sysdat-scratch

crt_flip_page_and_copy__copy_page_loop:
	push cx
	mov si, bp
	xor di, di
	mov ds, ax
	mov es, cs:[xios_sysdat_segment_ptr]
	call vram_copy_1k_words				; back -> sysdat
	mov si, bp
	mov di, si
	mov ds, dx
	mov es, ax
	call vram_copy_1k_words				; active -> back
	mov di, bp
	xor si, si
	mov ds, cs:[xios_sysdat_segment_ptr]
	mov es, dx
	call vram_copy_1k_words				; sysdat -> active
	add bp, 800h
	pop cx
	loop crt_flip_page_and_copy__copy_page_loop
	pop si
	pop ds
	push bx
	mov al, [bx].XIOS_CCB.disp_mode
	mov dx, PORT_PPI_CTRL
	out dx, al					; outb(PORT_PPI_CTRL, bx->disp_mode);
	mov di, offset crt_82730_dpb_desc_table
	mov ax, si
	call crt_dma_make_phys_desc			; sæt DPB-adresse i 82730-blok
	mov ah, 4
	call xios_crt_trigger_ca			; crt_trigger_ca(4); /* load mode/DPB */
	pop bx
	ret

; Kopiér 1K ord (2 KB) fra DS:SI til ES:DI.
vram_copy_1k_words:
	mov cx, 400h
	rep movsw					; memcpy16(es:di, ds:si, 1024);
	ret

IF NUM_VIR_CONS EQ 1
; Kopiér font/VRAM-side i 1-konsol XIOS fra offset 0 til +0x2000 (24 KB).
crt_copy_vram_page_1con:
	push ds
	push es
	push si
	push di
	push cx
	mov ax, cs:[xios_vram_base_seg]
	mov ds, ax
	mov es, ax
	mov di, 2000h
	mov cx, 3000h
	xor si, si
	rep movsw					; memcpy16(vram:0x2000, vram:0, 12288);
	pop cx
	pop di
	pop si
	pop es
	pop ds
	ret
ENDIF
; INT 28H Function 35 — Write string direct to console buffer (Manual p. 207)
; Entry: AL=35, DL=kolonne, DH=række, CX=antal tegn, DS:SI=strengadresse
; Return: Undefined
int28_fn_35_write_str:
	mov bp, sp
	push ds
	push dx
	push cx
	push si
	call get_cur_process_ccb			; bx = cur_ccb
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_ATTR_DIRTY	; if (ATTR_DIRTY)
	je int28_fn_35_write_str__write_str_loop
	push ds
	pop es
	call crt_get_char_attr				;   crt_get_char_attr();

int28_fn_35_write_str__write_str_loop:
	pop si
	pop cx
	pop dx
	mov es, cs:[xios_sysdat_segment_ptr]
	mov ds, [bp].INT28_FRAME.caller_ds		; ds:si = caller's streng
	xor ax, ax
	xchg al, dh
	xchg bp, ax					; bp = row
	mov ah, cs:[bx].XIOS_CCB.attr			; ah = attr
	jmp short int28_fn_35_write_str__write_str_down

int28_fn_35_write_str__write_str_advance_line:
	inc bp						; row++; col = 0;
	xor dx, dx

int28_fn_35_write_str__write_str_down:
	mov di, bp
	shl di, 1
	mov di, cs:[bx + di]
	add di, dx
	add di, dx					; di = bx->rows[row] + col * 2;

int28_fn_35_write_str__write_str_done:
	cmp dx, 50h					; if (col == 80) goto next_line;
	je int28_fn_35_write_str__write_str_advance_line
	lodsb						; *di++ = (attr << 8) | *si++;
	stosw
	inc dx
	loop int28_fn_35_write_str__write_str_done
	pop ds
	jmp near ptr window_repaint_contents		; return window_repaint_contents();

; INT 28H Function 39 — Update physical screen (Manual p. 208)
; Entry: AL=39; Return: Undefined
int28_fn_39_update_screen:
	call get_cur_process_ccb
	jmp near ptr window_repaint_contents		; return window_repaint_contents();

; INT 28h fn 20: definér alternativt tegnsæt (bank 2, tegn CL) i font-VRAM.
int28_fn_20_def_alt_char:
	mov bp, sp
	mov bp, [bp].INT28_FRAME.caller_ds
	mov ch, 2					; bank 2 (alternativt tegnsæt)
	push cx
	push dx
	call vram_upload_font_char			; upload til bank 2
IF HAS_V31_EXT
	pop dx
	pop cx
ELSE
	pop cx
	pop dx
ENDIF
	or ch, 1					; bank 3 (samme tegn i skyggebank)
; INT 28h fn 52: definér tegn CX fra callers buffer DS:DX i font-VRAM.
int28_fn_52_def_font:
	mov bp, sp
	mov bp, [bp].INT28_FRAME.caller_ds

vram_upload_font_char:
	xchg si, dx
	xchg di, cx
	call vram_get_row_dest_ptr			; dx = xios_vram_active_page
	shl di, 5					; di = tegn_idx * 32
	call vram_copy_16_words				; memcpy16(active_page:di, caller_ds:si, 16);
	mov [bx].XIOS_CCB.active, 0			; bx->active = 0;
	ret

; INT 28h fn 51: læs tegnbillede for tegn CX fra font-VRAM til callers buffer DS:DX.
int28_fn_51_get_font:
	mov bp, sp
	mov bp, [bp].INT28_FRAME.caller_ds
	shl cx, 5					; si = tegn_idx * 32
	xchg si, cx
	xchg di, dx
	call vram_get_row_dest_ptr			; dx = xios_vram_active_page
	xchg dx, bp
	call vram_copy_16_words				; memcpy16(caller_ds:di, active_page:si, 16);
	mov [bx].XIOS_CCB.active, 0			; bx->active = 0;
	ret

; Lås aktuel proces' CCB og returner aktiv VRAM-side i DX.
vram_get_row_dest_ptr:
	call get_cur_process_ccb
	call ccb_acquire_lock
	push bx
	mov dx, cs:[xios_vram_active_page]
	pop bx
	ret

; Kopiér 16 ord (32 bytes = 1 tegnglyph) fra BP:SI til DX:DI.
vram_copy_16_words:
	mov cx, 10h
	push ds
	mov ds, bp
	mov es, dx
	push si
	push di
	rep movsw					; memcpy16(dx:di, bp:si, 16);
IF HAS_V31_EXT
	pop di
	pop si
ELSE
	pop si
	pop di
ENDIF
	pop ds
	ret

; INT 28h fn 21: returner ES:AX -> konsol-CCB og DX = skærmram-segment.
int28_fn_21_get_disp_list:
	call get_cur_process_ccb			; bx = cur_ccb
	mov si, offset crt_82730_cb_status
	jmp near ptr ww_pointer_calc_coords		; return (es=cs, ax=bx, dx=sysdat_seg, si=cb_status);

; INT 28h fn 22: returner aktuel markørposition i BX (BH=række, BL=kolonne).
int28_fn_22_set_disp_list:
	call get_cur_process_ccb
	mov dh, byte ptr [bx].XIOS_CCB.col
	mov dl, byte ptr [bx].XIOS_CCB.row
	xchg bx, dx					; return bx = (row << 8) | col;
	ret

; INT 28H Function 36 — Set cursor position (Manual p. 207)
; Entry: AL=36, BH=række, BL=kolonne; Return: Undefined
int28_fn_36_cursor_pos:
IF HAS_V31_EXT
	push dx
ELSE
	push bx
ENDIF
	call get_cur_process_ccb
	pop dx
	mov byte ptr [bx].XIOS_CCB.col, dh		; bx->col = bh (row);
	mov byte ptr [bx].XIOS_CCB.row, dl		; bx->row = bl (col);
	jmp near ptr crt_update_cursor			; return crt_update_cursor();

; INT 28H Function 37 — Returns current attributes (Manual p. 207)
; Entry: AL=37; Return: AH=attributter
int28_fn_37_get_attr:
	call get_cur_process_ccb
	mov ah, [bx].XIOS_CCB.attr			; return ah = bx->attr;
	ret

; INT 28H Function 38 — Set attributes (Manual p. 208)
; Entry: AL=38, AH=attributter; Return: Undefined
int28_fn_38_set_attr:
	call get_cur_process_ccb
	mov [bx].XIOS_CCB.attr, ah			; bx->attr = ah;
	ret

; INT 28H Function 31 — Defines palette contents (Manual p. 206)
; Entry: AL=31, DS:DX = adresse på palette-definition
; Return: Undefined
int28_fn_31_palette:
	xchg si, dx
	call get_cur_process_ccb
	lea di, [bx].XIOS_CCB.palette
	mov bp, sp
	mov cx, 8
	push ds
	pop es
	mov ds, [bp].INT28_FRAME.caller_ds
	cld
	rep movsw					; memcpy16(bx->palette, caller_ds:si, 8);
	push cs
	pop ds
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_INACTIVE	; if (INACTIVE) return;
	jne int28_fn_31_palette__ret
	cmp cs:[crt_mode_ah], 2				; if (crt_mode_ah == 2)
	jne int28_fn_31_palette__trigger_ca
	mov ah, 3
	call xios_crt_trigger_ca			;   crt_trigger_ca(3);

int28_fn_31_palette__trigger_ca:
	call palette_load_hardware_regs			; palette_load_hardware_regs();
	mov ah, 1
	call xios_crt_trigger_ca			; crt_trigger_ca(1);
int28_fn_31_palette__ret:
	ret

IF HAS_V31_EXT
; INT 28h fn 66: Læs aktiv konsols 16-byte farvepalet til callers DS:DX.
int28_fn_66_get_palette:
	db 87h, 0FAh					; xchg di, dx
	call get_cur_process_ccb
	lea si, [bx].XIOS_CCB.palette
	mov bp, sp
	mov cx, 8
	mov es, [bp].INT28_FRAME.caller_ds
	cld
	rep movsw
	ret

; INT 28h fn 59: Omskriv ESC-tegn CL til CH i crt_esc_table (returner 0 eller -1).
int28_fn_59_remap_esc_char:
	xchg ax, cx
	push cs
	pop es
	mov di, offset crt_esc_table
	mov cl, cs:[di]
	inc di
	xor ch, ch
	repne scasb
	jne int28_fn_59_remap_esc_char__not_found
	dec di
	mov cs:[di], ah
	xor ax, ax
	ret
int28_fn_59_remap_esc_char__not_found:
	mov ax, 0FFFFh
	ret

; INT 28h fn 61: Sæt CCB fill-tegn (CL -> [bx+95h]).
int28_fn_61_set_fill_char:
	call get_cur_process_ccb
	mov byte ptr [bx + 95h], cl
	ret
ENDIF

; Returner XIOS-strukturpointer i ES:AX (CCB for konsol DL, eller xios4_vir_con_mode) + DX=VRAM-seg.
ww_pointer:
	mov ax, offset xios4_vir_con_mode
	cmp dl, NUM_VIR_CONS				; if (dl >= NUM_VIR_CONS) return &xios4_vir_con_mode;
	jae ww_pointer_store_coords
	call get_ccb_by_index				; bx = get_ccb_by_index(dl);

ww_pointer_calc_coords:
	mov ax, bx					; return (es=cs, ax=bx, dx=sysdat_seg);
	push cs
	pop es
	mov dx, cs:[xios_sysdat_segment_ptr]

ww_pointer_store_coords:
	ret

