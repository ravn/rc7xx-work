; =============================================================================
; RC759 Piccoline XIOS — Modul DISPLAY: VMenu-tabeller, ESC-motor, 82730 CRT-output & Grafik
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

PUBLIC con_puts
PUBLIC crt_char_handler
PUBLIC crt_esc_dispatch_reset
PUBLIC crt_swap_active_line_buffers
PUBLIC crt_switch_active_window
PUBLIC crt_update_cursor_dispatch
PUBLIC get_cur_process_ccb
PUBLIC int28_fn_00_graphics_mode
PUBLIC int28_fn_01_char_mode
PUBLIC int28_fn_02_scroll_step
PUBLIC int28_fn_20_def_alt_char
PUBLIC int28_fn_21_get_disp_list
PUBLIC int28_fn_22_set_disp_list
PUBLIC int28_fn_31_palette
PUBLIC int28_fn_35_write_str
PUBLIC int28_fn_36_cursor_pos
PUBLIC int28_fn_37_get_attr
PUBLIC int28_fn_38_set_attr
PUBLIC int28_fn_39_update_screen
PUBLIC int28_fn_51_get_font
PUBLIC int28_fn_52_def_font
PUBLIC io_conout
PUBLIC io_statline
PUBLIC io_statline_clear
PUBLIC io_switch
PUBLIC screen_dump_to_printer
PUBLIC vmenu_active_flag
PUBLIC vmenu_item_table
PUBLIC vmenu_saved_bx
IF NUM_VIR_CONS EQ 4
    PUBLIC ccb_check_background_active
    PUBLIC ww_key
    PUBLIC ww_pointer
    PUBLIC ww_statline
ENDIF

XIOS SEGMENT BYTE PUBLIC 'CODE'
    ASSUME CS:XIOS_GRP, DS:XIOS_GRP
    EXTRN boot_msg_graphics_reserved:NEAR
    EXTRN boot_msg_printer_not_ready:NEAR
    EXTRN boot_msg_printer_reserved:NEAR
    EXTRN ccb_acquire_all_locks:NEAR
    EXTRN ccb_acquire_lock:NEAR
    EXTRN ccb_release_all_locks:NEAR
    EXTRN conin_valid_con:NEAR
    EXTRN crt_82730_cb_status:BYTE
    EXTRN crt_82730_dpb_desc_table:BYTE
    EXTRN crt_82730_gfx_timing_block:WORD
    EXTRN crt_82730_text_timing_block:WORD
    EXTRN crt_blank_countdown:WORD
    EXTRN crt_blank_timeout_sec:WORD
    EXTRN crt_calc_screen_offset:NEAR
    EXTRN crt_cursor_col_cache:BYTE
    EXTRN crt_dma_desc_attr_ptr:WORD
    EXTRN crt_dma_desc_buf_ptr:WORD
    EXTRN crt_dma_desc_count:WORD
    EXTRN crt_dma_line_buf_0:BYTE
    EXTRN crt_dma_line_buf_1:BYTE
    EXTRN crt_dma_make_phys_desc:NEAR
    EXTRN crt_dma_store_phys_desc:NEAR
    EXTRN crt_line_buf_toggle:WORD
    EXTRN crt_load_cursor_hardware_regs:NEAR
    EXTRN crt_timer_flag:BYTE
    EXTRN crt_unblank_screen:NEAR
    EXTRN fkey_get_str_ptr:NEAR
    EXTRN get_ccb_by_index:NEAR
    EXTRN io_conout_aux_route:NEAR
    EXTRN io_list:NEAR
    EXTRN io_listst:NEAR
    EXTRN kbd_char_buffer:BYTE
    EXTRN kbd_event_flag:BYTE
    EXTRN kbd_lock_state:BYTE
    EXTRN kbd_prefix_char:BYTE
    EXTRN kbd_prefix_flag:BYTE
    EXTRN key_scan_code_table:BYTE
    EXTRN palette_init_default_colors:NEAR
    EXTRN palette_load_hardware_regs:NEAR
    EXTRN palette_translate_mono_color:NEAR
    EXTRN rtm_delay_1_tick:NEAR
    EXTRN rtm_process_svc_call:NEAR
    EXTRN rtm_set_flag:NEAR
    EXTRN rtm_timer_wait:NEAR
    EXTRN sysdat_nlstdev:BYTE
    EXTRN sysdat_rlr:WORD
    EXTRN vmenu_action_item_1:NEAR
    EXTRN vmenu_action_item_2:NEAR
    EXTRN vmenu_action_item_3:NEAR
    EXTRN vmenu_action_item_4:NEAR
    EXTRN vmenu_action_item_5:NEAR
    EXTRN vmenu_buf_con_num:BYTE
    EXTRN vmenu_buf_drive_map:BYTE
    EXTRN vmenu_buf_kbd_lock:BYTE
    EXTRN vmenu_buf_mode_flag:BYTE
    EXTRN vmenu_buf_mode_str:BYTE
    EXTRN vmenu_buf_msg_prompt:BYTE
    EXTRN vmenu_buf_prn_num:BYTE
    EXTRN vmenu_buf_prn_status:BYTE
    EXTRN vmenu_buf_process_name:BYTE
    EXTRN vmenu_buf_status_flags:BYTE
    EXTRN vmenu_line_render_buffer:BYTE
    EXTRN vmenu_set_cursor_lines:NEAR
    EXTRN window_check_point_inside:NEAR
    EXTRN window_draw_title:NEAR
    EXTRN window_repaint_contents:NEAR
    EXTRN window_update_clipped_flag:NEAR
    EXTRN window_zorder_lookup:NEAR
    EXTRN window_zorder_promote_top:NEAR
    EXTRN xios4_active_vir_con:BYTE
    EXTRN xios4_cur_window_ptr:WORD
    EXTRN xios4_vir_con_mode:BYTE
    EXTRN xios4_window_clip_flag:BYTE
    EXTRN xios_ccb_table:NEAR
    EXTRN xios_clip_repaint_windows:NEAR
    EXTRN xios_crt_mode_line_table:WORD
    EXTRN xios_crt_trigger_ca:NEAR
    EXTRN xios_graphics_gcb_offset:WORD
    EXTRN xios_graphics_gcb_segment:WORD
    EXTRN xios_graphics_owner_con:BYTE
    EXTRN xios_graphics_saved_buf_seg:WORD
    EXTRN xios_is_color_display:BYTE
    EXTRN xios_nvram_table:BYTE
    EXTRN xios_saved_fkeys_buf:NEAR
    EXTRN xios_scroll_ccb_ptr:WORD
    EXTRN xios_scroll_dir_up_flag:BYTE
    EXTRN xios_scroll_line_save_buf:BYTE
    EXTRN xios_scroll_param_block:BYTE
    EXTRN xios_scroll_row_end:WORD
    EXTRN xios_scroll_row_start:WORD
    EXTRN xios_scroll_step_counter:BYTE
    EXTRN xios_scroll_temp_offset:WORD
    EXTRN xios_sysdat_segment_ptr:WORD
    EXTRN xios_sysdat_segment_val:NEAR
    EXTRN xios_vmenu_line_offsets:WORD
    EXTRN xios_vmenu_opt_blue:NEAR
    EXTRN xios_vmenu_opt_buffer:BYTE
    EXTRN xios_vmenu_opt_buffered:BYTE
    EXTRN xios_vmenu_opt_cyan:BYTE
    EXTRN xios_vmenu_opt_dynamic:BYTE
    EXTRN xios_vmenu_opt_green:NEAR
    EXTRN xios_vmenu_opt_lock:NEAR
    EXTRN xios_vmenu_opt_locked:NEAR
    EXTRN xios_vmenu_opt_magenta:BYTE
    EXTRN xios_vmenu_opt_no:BYTE
    EXTRN xios_vmenu_opt_red:NEAR
    EXTRN xios_vmenu_opt_sort:BYTE
    EXTRN xios_vmenu_opt_white:BYTE
    EXTRN xios_vmenu_opt_yellow:BYTE
    EXTRN xios_vmenu_opt_yes:BYTE
    EXTRN xios_vmenu_str_blank:BYTE
    EXTRN xios_vmenu_str_blink:BYTE
    EXTRN xios_vmenu_str_color:BYTE
    EXTRN xios_vmenu_str_console:BYTE
    EXTRN xios_vmenu_str_height:BYTE
    EXTRN xios_vmenu_str_printer:BYTE
    EXTRN xios_vmenu_str_scroll:BYTE
    EXTRN xios_vmenu_str_time:BYTE
    EXTRN xios_vram_active_page:WORD
    EXTRN xios_vram_back_page:WORD
IF NUM_VIR_CONS EQ 1
    EXTRN xios_vram_base_seg:WORD
ENDIF
IF NUM_VIR_CONS EQ 4
    EXTRN xios4_clip_map:BYTE
ENDIF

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
vmenu_item_table        dw vmenu_item_2_options	; / 000006EE (Menupunkt-tabel)
	dw vmenu_item_1_options
	dw vmenu_item_3_options
	dw vmenu_item_5_options
	dw vmenu_item_4_options
	dw 0000h			; Nul-terminering / padding (2 bytes)

; Item 1: Markør blink (Ja/Nej)
vmenu_item_1            db 04h		; Farveattribut: Rød (4)
	dw CCB_BLINK_FLAG		; CCB offset 0x74: Markør blink-status
	dw xios_vmenu_str_blink		; Prompt: "Blink   "
	dw vmenu_action_item_1		; Handling: opdater CCB[0x74]
vmenu_item_1_options    dw xios_vmenu_opt_no
	dw xios_vmenu_opt_yes
	dw 0000h			; Afslutning af optionsliste

; Item 2: Markør højde / scanlines (1..10)
vmenu_item_2            db 02h		; Farveattribut: Grøn (2)
	dw CCB_CURSOR_HEIGHT		; CCB offset 0x73: Markør scanline-højde
	dw xios_vmenu_str_height	; Prompt: "Højde   "
	dw vmenu_action_item_2		; Handling: opdater CCB[0x72..0x73]
vmenu_item_2_options    dw vmenu_num_str_10
	dw vmenu_num_str_9
	dw vmenu_num_str_8
	dw vmenu_num_str_7
	dw vmenu_num_str_6
	dw vmenu_num_str_5
	dw vmenu_num_str_4
	dw vmenu_num_str_3
	dw vmenu_num_str_2
	dw vmenu_num_str_1
	dw 0000h			; Afslutning af optionsliste

; Item 3: Rulning / scroll (Ja/Nej)
vmenu_item_3            db 04h		; Farveattribut: Rød (4)
	dw CCB_SCROLL_MODE		; CCB offset 0x71: Rulnings-tilstand
	dw xios_vmenu_str_scroll	; Prompt: "Rulning "
	dw vmenu_action_item_3		; Handling: opdater CCB[0x71]
vmenu_item_3_options    dw xios_vmenu_opt_no
	dw xios_vmenu_opt_yes
	dw 0000h			; Afslutning af optionsliste

; Item 4: Baggrundsfarve (Sort..Hvid)
vmenu_item_4            db 07h		; Farveattribut: Hvid (7)
	dw CCB_VIDEO_MODE		; CCB offset 0x7F: Baggrundsfarve
	dw xios_vmenu_str_color		; Prompt: "Farve   "
	dw vmenu_action_item_4		; Handling: opdater CCB[CCB_VIDEO_MODE]
vmenu_item_4_options    dw xios_vmenu_opt_sort
	dw xios_vmenu_opt_blue
	dw xios_vmenu_opt_green
	dw xios_vmenu_opt_cyan
	dw xios_vmenu_opt_red
	dw xios_vmenu_opt_magenta
	dw xios_vmenu_opt_yellow
	dw xios_vmenu_opt_white
	dw 0000h			; Afslutning af optionsliste

; Item 5: Konsol-skærmblanking / timeout
vmenu_item_5            db 02h		; Farveattribut: Grøn (2)
	dw CCB_BLANK_TIMEOUT		; CCB offset 0x83: Blanking timeout (minutter)
	dw xios_vmenu_str_blank		; Prompt: "Blank   "
	dw vmenu_action_item_5		; Handling: opdater CCB[CCB_BLANK_TIMEOUT]
vmenu_item_5_options    dw vmenu_num_str_space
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
	db 00h, 00h			; Tabel-afslutning (NUL-terminator)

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
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	je screen_dump_to_printer__check_printer_status
	jmp near ptr conin_valid_con

screen_dump_to_printer__check_printer_status:
	mov bx, word ptr [bx + CCB_DRI_CCB_SYSDAT]
	mov si, word ptr [bx]
	mov dl, byte ptr [si + 24h]
	push dx
	mov cl, RTM_SVC_DEV_ACQUIRE
	call rtm_process_svc_call
	mov cl, RTM_SVC_DEV_RELEASE
	call rtm_process_svc_call
	pop dx
	mov si, offset boot_msg_printer_reserved
	or ax, ax
	jne screen_dump_to_printer__show_error_msg
	push dx
	call io_listst
	pop dx
	mov si, offset boot_msg_printer_not_ready
	or al, al
	je screen_dump_to_printer__show_error_msg
	mov cl, 0Ch
	call printer_out_char
	mov bx, word ptr cs:[xios4_cur_window_ptr]
	mov cx, word ptr [bx + CCB_SCROLL_BOTTOM]
	test byte ptr cs:[xios4_window_clip_flag], 0FFh
	jne screen_dump_to_printer__print_row_loop
	mov bx, offset xios_vmenu_line_offsets
	mov cx, 18h

screen_dump_to_printer__print_row_loop:
	mov si, word ptr [bx]
	push bx
	push cx
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_ptr]
	call printer_print_line
	pop ds
	pop cx
	pop bx
	inc bx
	inc bx
	loop screen_dump_to_printer__print_row_loop
	mov si, offset vmenu_line_render_buffer
	call printer_print_line

screen_dump_to_printer__wait_and_retry:
	mov cl, 9Fh
	call rtm_process_svc_call
	jmp near ptr conin_valid_con

screen_dump_to_printer__show_error_msg:
	call con_puts
	jmp short screen_dump_to_printer__wait_and_retry

; Udskriv én 80-tegns skærmlinje ved DS:SI (trimmer efterfølgende mellemrum + CR/LF).
printer_print_line:
	mov cx, 51h
	mov bx, si
	add bx, 0A0h

printer_print_line__find_trailing_spaces:
	dec cx
	je printer_print_line__send_cr_lf
	dec bx
	dec bx
	cmp byte ptr [bx], ' '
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

; Send ét tegn CL til printer-enhed DL (filtrerer 8-bit tegn til mellemrum efter NVRAM).
printer_out_char:
	test cl, 80h
	je printer_out_char__do_output_char
	cmp dl, 1
	je printer_out_char__filter_special_char
	mov bx, offset xios_nvram_table
	test byte ptr cs:[bx + NVM_PRINTER_TYPE], cl
	je printer_out_char__do_output_char

printer_out_char__filter_special_char:
	mov cl, 20h

printer_out_char__do_output_char:
	push dx
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	call io_list
	pop ds
	pop dx
	ret

; Vent på eller poll næste tastatur-/vindues-event (CL=0FEh/0FFh/0) -> AX.
ww_key:
	xor ah, ah
	mov al, byte ptr cs:[kbd_event_flag]
	cmp cl, 0FEh
	je ww_key_ret
	jb ww_key__wait_key_event
	test al, al
	je ww_key_ret

ww_key__wait_key_event:
	mov dx, 18h
	call rtm_timer_wait
	mov byte ptr cs:[kbd_event_flag], 0
	mov ax, word ptr cs:[kbd_char_buffer]

ww_key_ret:
	ret

; DRI XIOS fn (IO_CONOUT): skriv tegn CL til virtuel konsol DL (eller AUX/net hvis >= NUM_VIR_CONS).
io_conout:
	cmp dl, NUM_VIR_CONS
	jb io_conout__valid_con
	jmp near ptr io_conout_aux_route

io_conout__valid_con:
	push es
	push ds
	pop es
	xor dh, dh
	mov bx, dx
	shl bx, 1
	mov bx, word ptr cs:[bx + xios_ccb_table]
	call word ptr [bx + CCB_ESC_HANDLER]
	mov ax, word ptr cs:[crt_blank_timeout_sec]
	mov word ptr cs:[crt_blank_countdown], ax
	pop es
	ret

; Standard tegnbehandler for CCB BX: styrer kontroltegn, ESC, linjeskift og almindelige tegn.
crt_char_handler:
	cmp cl, ' '
	jae crt_char_handler__handle_printable_char
	cmp cl, 0
	jne crt_char_handler__handle_control_char
	ret

crt_char_handler__handle_control_char:
	cmp cl, 0Dh
	jne crt_char_handler__handle_linefeed
	jmp near ptr crt_cursor_home_row

crt_char_handler__handle_linefeed:
	cmp cl, 0Ah
	jne crt_char_handler__handle_backspace
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	jne crt_char_handler__linefeed_graphics
	call crt_cursor_down
	jmp near ptr crt_update_cursor

crt_char_handler__linefeed_graphics:
	call crt_hide_cursor_graphics
	call crt_cursor_down
	jmp near ptr crt_draw_cursor_graphics

crt_char_handler__handle_backspace:
	cmp cl, 8
	jne crt_char_handler__handle_esc_char
	dec word ptr [bx + CCB_ROW]
	jns crt_char_handler__cursor_home_or_update
	mov ax, word ptr [bx + CCB_MAX_COL]
	mov word ptr [bx + CCB_ROW], ax
	dec word ptr [bx + CCB_COL]
	jns crt_char_handler__cursor_home_or_update
	jmp near ptr crt_cursor_home

crt_char_handler__cursor_home_or_update:
	jmp near ptr crt_update_cursor

crt_char_handler__handle_esc_char:
	cmp cl, 1Bh
	jne crt_char_handler__handle_bell_char
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_esc_dispatch_normal
	ret

crt_char_handler__handle_bell_char:
	cmp cl, 7
	jne crt_char_handler__handle_printable_char
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_INACTIVE
	jne crt_char_handler__ret
	inc byte ptr cs:[crt_timer_flag]
crt_char_handler__ret:
	ret

crt_char_handler__handle_printable_char:
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	jne short crt_char_handler__write_graphics_char
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_ATTR_DIRTY
	je crt_char_handler__check_nondisp_mode
	call crt_get_char_attr

crt_char_handler__check_nondisp_mode:
	test word ptr [bx + CCB_FLAGS], CCB_FLG_NONDISP
	je crt_char_handler__write_to_buffer
	mov cl, 20h

crt_char_handler__write_to_buffer:
	mov di, word ptr [bx + CCB_LINE_TABLE]
	mov ch, byte ptr [bx + CCB_ATTR]
	push es
	mov es, word ptr cs:[xios_sysdat_segment_ptr]
	mov word ptr es:[di], cx
	test byte ptr cs:[xios4_window_clip_flag], 0FFh
	jne crt_char_handler__advance_and_update_cursor
	call ccb_acquire_lock
	mov dh, byte ptr [bx + CCB_COL]
	mov dl, byte ptr [bx + CCB_ROW]
	call crt_calc_screen_offset
	add ax, word ptr [bx + 46h]
	xchg si, ax
	call window_check_point_inside
	jb crt_char_handler__release_lock
; --- Chunk 3: Virtuel konsol-opslag for skærmposition (CS:14F6, +3 B) ---
IF NUM_VIR_CONS EQ 4
	mov al, byte ptr cs:[si + xios4_clip_map]	; Slå op i klippekort for skærmposition (0000093E)
ELSE
	mov al, 1			; Konsol 0 er altid synlig og fuld skærm i XIOS1
ENDIF
	call window_zorder_lookup
	cmp al, byte ptr [bx + CCB_CON_IDX]
	jne crt_char_handler__release_lock
	shl si, 1
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_INACTIVE
	je crt_char_handler__store_char_data
	cmp byte ptr cs:[xios_is_color_display], 0FFh
	jne crt_char_handler__store_char_data
	and ch, 87h
	or ch, 8

crt_char_handler__store_char_data:
	mov word ptr es:[si], cx

crt_char_handler__release_lock:
	mov byte ptr [bx + CCB_ACTIVE], 0


crt_char_handler__advance_and_update_cursor:
	pop es
	call crt_cursor_advance_col
	jmp near ptr crt_update_hw_cursor

crt_char_handler__write_graphics_char:
	mov ax, word ptr [bx + CCB_COL]
	mov dx, word ptr [bx + CCB_ROW]
	call crt_render_char_bitmap
	call crt_cursor_advance_col
	jmp near ptr crt_draw_cursor_graphics

; Ryk markør én kolonne frem (højre) og rul/ombryd linje hvis CCB_WRAP_COL nås.
crt_cursor_advance_col:
	add word ptr [bx + CCB_LINE_TABLE], 2
	mov ax, word ptr [bx + CCB_ROW]
	inc ax
	cmp al, byte ptr [bx + CCB_WRAP_COL]
	jb crt_cursor_store_col
	sub word ptr [bx + CCB_LINE_TABLE], 2
	dec ax
	test word ptr [bx + CCB_FLAGS], CCB_FLG_NOWRAP
	jne crt_cursor_store_col
	call crt_cursor_down

crt_cursor_col_zero:
	mov si, word ptr [bx + CCB_COL]
	shl si, 1
	mov si, word ptr [bx + si]
	mov word ptr [bx + CCB_LINE_TABLE], si
	xor ax, ax

crt_cursor_store_col:
	mov word ptr [bx + CCB_ROW], ax
	ret

crt_esc_dispatch_reset:
	call crt_unblank_screen
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_char_handler
	jmp near ptr crt_char_handler

; Håndter første byte efter ESC: nulstil handler og opslag i crt_esc_table.
crt_esc_dispatch_normal:
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_char_handler
	mov di, offset crt_esc_table
	mov al, cl
	call crt_dispatch_esc_char
crt_esc_jump_table:
	; --- Escape sequence jump table (62 word pointers) ---
	dw crt_esc_default_ret, crt_esc_254_rest_fkeys, crt_esc_253_save_fkeys, crt_esc_7_fkey_exp_on, crt_esc_6_fkey_exp_off, crt_esc_247_underl_on, crt_esc_246_underl_off, crt_esc_245_line_scroll
	dw crt_esc_244_soft_scroll, crt_esc_243_cur_shape, crt_esc_242_cur_steady, crt_esc_241_cur_blink, crt_esc_7_fkey_exp_on, crt_esc_6_fkey_exp_off, crt_esc_3_restore_attrs, crt_esc_2_save_attrs
	dw crt_esc_1_24_lines, crt_esc_0_25_lines, crt_esc_gt_scroll_dn, crt_esc_lt_scroll_up, crt_esc_colon_prog_fkeys, crt_esc_z_reset_attrs, crt_esc_x_nondisp_off, crt_esc_w_wrap_off
	dw crt_esc_v_wrap_on, crt_esc_u_intensify_off, crt_esc_r_intensify_on, crt_esc_t_blink_off, crt_esc_s_blink_on, crt_esc_q_reverse_off, crt_esc_p_reverse_on, crt_esc_o_erase_bol
	dw crt_esc_f_cur_off, crt_esc_e_cur_on, crt_esc_l_erase_line, crt_esc_k_restore_cursor, crt_esc_j_save_cursor, crt_esc_i_nondisp_on, crt_esc_h_underline_off, crt_esc_g_underline_on
	dw crt_esc_f_cur_off, crt_esc_e_cur_on, crt_esc_d_erase_bos, crt_esc_c_bg_color, crt_esc_b_fg_color, crt_esc_a_ignored, crt_esc_Y_pos_cursor, crt_esc_Q_std_cset
	dw crt_esc_P_alt_cset, crt_esc_O_ins_char, crt_esc_N_del_char, crt_esc_M_del_line, crt_esc_L_ins_line, crt_esc_K_erase_eol, crt_esc_J_erase_eos, crt_esc_I_rev_index
	dw crt_esc_E_cls, crt_esc_A_up, crt_esc_B_down, crt_esc_D_back, crt_esc_C_fwd, crt_esc_H_home
crt_esc_table:
	; --- Escape sequence character table (62 bytes) ---
	db "=HCDBAEIJKLMNOPQYabcdefghijklmnopqstruvwxz:<>012367", 0F1h, 0F2h, 0F3h, 0F4h, 0F5h, 0F6h, 0F7h, 0FBh, 0FCh, 0FDh, 0FEh
; ESC H - Cursor Home (s. 51 / App. F): Flyt cursor til øverste venstre hjørne
crt_esc_H_home:
	jmp near ptr crt_cursor_home

; ESC C - Cursor Forward (s. 51 / App. F): Flyt cursor en kolonne frem (højre)
crt_esc_C_fwd:
	mov dx, word ptr [bx + CCB_ROW]
	cmp dx, word ptr [bx + CCB_MAX_COL]
	je crt_esc_update_cursor
	inc dx
	mov word ptr [bx + CCB_ROW], dx
	jmp near ptr crt_update_cursor

; ESC D - Cursor Backward (s. 51 / App. F): Flyt cursor en kolonne tilbage (venstre)
crt_esc_D_back:
	dec word ptr [bx + CCB_ROW]
	jns crt_esc_update_cursor
	inc word ptr [bx + CCB_ROW]
	ret

; ESC B - Cursor Down (s. 51 / App. F): Flyt cursor en linje ned
crt_esc_B_down:
	jmp near ptr crt_cursor_next_row

; ESC A - Cursor Up (s. 50 / App. F): Flyt cursor en linje op
crt_esc_A_up:
	dec word ptr [bx + CCB_COL]
	jns crt_esc_update_cursor
	inc word ptr [bx + CCB_COL]
	ret

; ESC I - Reverse Index (s. 51 / App. F): Cursor op; ruller skærm ned ved øverste linje
crt_esc_I_rev_index:
	mov si, word ptr [bx + CCB_COL]
	test si, si
	jne crt_esc_A_up
	call crt_scroll_lines_down

crt_esc_update_cursor:
	jmp near ptr crt_update_cursor

; ESC E - Clear Screen, Cursor Home (s. 51 / App. F): Ryd skærm og sæt cursor til (0,0)
crt_esc_E_cls:
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	jne crt_esc_cls_home
	call palette_init_default_colors
	mov al, byte ptr [bx + CCB_CHAR_ATTR]
	call crt_set_char_attr

crt_esc_cls_home:
	call crt_cursor_home
; ESC J - Erase to End of Screen (s. 51 / App. F): Slet fra cursor til skærmens slutning
crt_esc_J_erase_eos:
	mov si, word ptr [bx + CCB_COL]
crt_esc_J_erase_eos__next_line:
	inc si
	cmp si, word ptr [bx + CCB_SCROLL_BOTTOM]
	je crt_esc_J_erase_eos__done
	mov dx, word ptr [bx + CCB_SCROLL_BOTTOM]
	call crt_clear_line_loop	; call 0x1ABF / 0x1B09
crt_esc_J_erase_eos__done:
; ESC K - Erase to End of Line (s. 51 / App. F): Slet fra cursor til linjens slutning
crt_esc_K_erase_eol:
	mov cx, word ptr [bx + CCB_MAX_COL]
	mov dx, word ptr [bx + CCB_ROW]
	jmp near ptr crt_erase_to_eol_entry	; jmp 0x1A8E / 0x1AD8

; ESC L - Insert Line (s. 52 / App. F): Indsæt blank linje ved cursorposition
crt_esc_L_ins_line:
	call crt_hide_cursor_graphics	; call 0x1EB4 / 0x1EFE
	mov si, word ptr [bx + CCB_COL]
	call crt_scroll_lines_down	; call 0x1B4F / 0x1B99
	call crt_cursor_col_zero	; call 0x1550 / 0x159A
	jmp near ptr crt_update_cursor_dispatch	; jmp 0x1A85 / 0x1ACF

; ESC M - Delete Line (s. 52 / App. F): Slet linjen ved cursorposition
crt_esc_M_del_line:
	call crt_hide_cursor_graphics	; call 0x1EB4 / 0x1EFE
	mov si, word ptr [bx + CCB_COL]
	call crt_scroll_lines_up	; call 0x1B26 / 0x1B70
	call crt_cursor_col_zero	; call 0x1550 / 0x159A
	jmp near ptr crt_update_cursor_dispatch	; jmp 0x1A85 / 0x1ACF

; ESC O - Insert Character (s. 52 / App. F): Indsæt mellemrum ved cursor, skub linjen til højre
crt_esc_O_ins_char:
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	jne crt_esc_ret_stub
	mov si, word ptr [bx + CCB_COL]
	shl si, 1
	mov si, word ptr [bx + si]
	mov ax, word ptr [bx + CCB_MAX_COL]
	shl ax, 1
	add si, ax
	mov di, si
	dec si
	dec si
	std
	jmp short crt_line_shift_and_blank

; ESC N - Delete Character (s. 52 / App. F): Slet tegn ved cursor, træk resten til venstre
crt_esc_N_del_char:
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	jne crt_esc_ret_stub
	mov si, word ptr [bx + CCB_LINE_TABLE]
	mov di, si
	inc si
	inc si

crt_line_shift_and_blank:
	mov cx, word ptr [bx + CCB_MAX_COL]
	mov dx, word ptr [bx + CCB_ROW]
	sub cx, dx
	push es
	mov es, word ptr cs:[xios_sysdat_segment_ptr]
	rep movs word ptr es:[di], word ptr es:[si]
	mov al, 20h
	mov ah, byte ptr [bx + CCB_ATTR]
	stosw
	pop es
	cld
	jmp near ptr window_repaint_contents

; ESC P - Select Alternative Character Set (s. 51 / App. F): Vælg alternativt tegnsæt
crt_esc_P_alt_cset:
	or byte ptr [bx + CCB_ATTR], CCB_ATTR_ALT_CHARSET

crt_esc_ret_stub:
	ret

; ESC Q - Select Standard Character Set (s. 52 / App. F): Vælg standard tegnsæt
crt_esc_Q_std_cset:
	and byte ptr [bx + CCB_ATTR], (NOT CCB_ATTR_ALT_CHARSET) AND 0FFh
	ret

; ESC a - Ignored (s. 53 / App. F): Ingen funktion (ignoreres)
crt_esc_a_ignored:
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_esc_finish
	ret

; ESC b - Set Foreground Colour (s. 53 / App. F): Opsæt handler til modtagelse af forgrundsfarve
crt_esc_b_fg_color:
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_esc_bg_color_val
	ret

; ESC c - Set Background Colour (s. 54 / App. F): Opsæt handler til modtagelse af baggrundsfarve
crt_esc_c_bg_color:
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_esc_fg_color_val
	ret

; ESC d - Erase Beginning of Screen (s. 54 / App. F): Slet fra skærmstart til cursor
crt_esc_d_erase_bos:
	xor si, si
	mov dx, word ptr [bx + CCB_COL]
	or dx, dx
	je crt_esc_o_erase_bol
	call crt_clear_line_loop

; ESC o - Erase Beginning of Line (s. 56 / App. F): Slet fra linjestart til cursor
crt_esc_o_erase_bol:
	xor dx, dx
	mov cx, word ptr [bx + CCB_ROW]
	jmp near ptr crt_erase_to_eol_entry

; ESC e / ESC m - Enable Cursor (s. 54, 55 / App. F): Gør tekstcursoren synlig
crt_esc_e_cur_on:
	test word ptr [bx + CCB_FLAGS], CCB_FLG_CUR_OFF
	je crt_esc_cur_ret
	and word ptr [bx + CCB_FLAGS], (NOT CCB_FLG_CUR_OFF) AND 0FFFFh
	jmp near ptr crt_update_cursor_dispatch

; ESC f / ESC n - Disable Cursor (s. 54, 56 / App. F): Skjul tekstcursoren
crt_esc_f_cur_off:
	test word ptr [bx + CCB_FLAGS], CCB_FLG_CUR_OFF
	jne crt_esc_cur_ret
	call crt_hide_cursor_graphics
	or word ptr [bx + CCB_FLAGS], CCB_FLG_CUR_OFF
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_INACTIVE
	jne crt_esc_cur_ret
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh

crt_esc_cur_ret:
	ret

; ESC j - Save Cursor Position (s. 55 / App. F): Gem aktuel cursorposition i CCB
crt_esc_j_save_cursor:
	mov al, byte ptr [bx + CCB_ROW]
	mov ah, byte ptr [bx + CCB_COL]
	mov word ptr [bx + CCB_SAVED_COL], ax
	ret

; ESC k - Restore Cursor Position (s. 55 / App. F): Gendan gemt cursorposition fra CCB
crt_esc_k_restore_cursor:
	xor ax, ax
	xchg word ptr [bx + CCB_SAVED_COL], ax
	mov byte ptr [bx + CCB_ROW], al
	mov byte ptr [bx + CCB_COL], ah
	jmp near ptr crt_update_cursor

; ESC l - Erase Line (s. 55 / App. F): Slet hele den aktuelle linje
crt_esc_l_erase_line:
	mov si, word ptr [bx + CCB_COL]
	jmp near ptr crt_clear_line_range

; ESC g - Enter Underline Mode (s. 55 / App. F): Aktiver understregning
crt_esc_g_underline_on:
	or byte ptr [bx + CCB_ATTR], CCB_ATTR_UNDERLINE
	ret

; ESC h - Exit Underline Mode (s. 55 / App. F): Deaktiver understregning
crt_esc_h_underline_off:
	and byte ptr [bx + CCB_ATTR], (NOT CCB_ATTR_UNDERLINE) AND 0FFh
	ret

; ESC p - Enter Reverse Video Mode (s. 56 / App. F): Aktiver invers video
crt_esc_p_reverse_on:
	or word ptr [bx + CCB_FLAGS], CCB_FLG_REVERSE
	jmp short crt_esc_apply_reverse_attr

; ESC q - Exit Reverse Video Mode (s. 56 / App. F): Deaktiver invers video
crt_esc_q_reverse_off:
	and word ptr [bx + CCB_FLAGS], (NOT CCB_FLG_REVERSE) AND 0FFFFh

crt_esc_apply_reverse_attr:
	mov al, byte ptr [bx + CCB_CHAR_ATTR]
	jmp near ptr crt_set_char_attr

; ESC s - Enter Blink Mode (s. 57 / App. F): Aktiver blinkende tekst
crt_esc_s_blink_on:
	or byte ptr [bx + CCB_ATTR], CCB_ATTR_BLINK
	ret

; ESC t - Exit Blink Mode (s. 57 / App. F): Deaktiver blinkende tekst
crt_esc_t_blink_off:
	and byte ptr [bx + CCB_ATTR], (NOT CCB_ATTR_BLINK) AND 0FFh
	ret

; ESC i - Enter Non-Displayed Mode (s. 55 / App. F): Skjul output (usynlig skrift)
crt_esc_i_nondisp_on:
	or word ptr [bx + CCB_FLAGS], CCB_FLG_NONDISP
	ret

; ESC x - Exit Non-Displayed Mode (s. 57 / App. F): Deaktiver usynlig skrift
crt_esc_x_nondisp_off:
	and word ptr [bx + CCB_FLAGS], (NOT CCB_FLG_NONDISP) AND 0FFFFh
	ret

; ESC z - Reset Attributes (s. 57 / App. F): Nulstil alle visningsattributter til standard
crt_esc_z_reset_attrs:
	and word ptr [bx + CCB_FLAGS], (NOT (CCB_FLG_NOWRAP OR CCB_FLG_CUR_OFF OR CCB_FLG_REVERSE OR CCB_FLG_CHARCONV OR CCB_FLG_NONDISP)) AND 0FFFFh
	and byte ptr [bx + CCB_ATTR], (NOT (CCB_ATTR_UNDERLINE OR CCB_ATTR_ALT_CHARSET OR CCB_ATTR_BLINK)) AND 0FFh
	mov byte ptr [bx + CCB_SCAN_CTRL], 0F8h
	mov al, byte ptr [bx + CCB_VIDEO_MODE]
	ror al, 4
	call crt_set_char_attr
	jmp near ptr crt_update_cursor_dispatch

; ESC r - Enter Intensify Mode (s. 56 / App. F): Aktiver fremhævet / høj intensitet
crt_esc_r_intensify_on:
	mov al, byte ptr [bx + CCB_CHAR_ATTR]
	or al, 80h
	jmp short crt_set_char_attr

; ESC u - Exit Intensify Mode (s. 57 / App. F): Deaktiver fremhævet / høj intensitet
crt_esc_u_intensify_off:
	mov al, byte ptr [bx + CCB_CHAR_ATTR]
	and al, 7Fh
	jmp short crt_set_char_attr

; Sæt forgrunds-/baggrundsnibble i CCB_CHAR_ATTR og markér CCB_FLG_ATTR_DIRTY.
crt_set_color_attr:
	mov al, byte ptr [bx + CCB_CHAR_ATTR]
	and al, 0Fh
	or al, cl

crt_set_char_attr:
	mov byte ptr [bx + CCB_CHAR_ATTR], al
	or byte ptr [bx + CCB_FLAGS], CCB_FLG_ATTR_DIRTY
	ret

; Synkroniser CCB_CHAR_ATTR mod CCB-palet (og opdatér HW-palet ved ny farve).
crt_get_char_attr:
	and byte ptr [bx + CCB_FLAGS], (NOT CCB_FLG_ATTR_DIRTY) AND 0FFh
	mov al, byte ptr [bx + CCB_CHAR_ATTR]
	test word ptr [bx + CCB_FLAGS], CCB_FLG_REVERSE
	je crt_get_char_attr__scan_palette_entries
	ror al, 4

crt_get_char_attr__scan_palette_entries:
	push cx
	push di
	lea di, [bx + CCB_PALETTE]
	mov cx, word ptr [bx + CCB_PALETTE_SIZE]
	mov dx, cx
	repne scasb
	pushf
	inc cx
	sub dx, cx
	popf
	je crt_get_char_attr__update_ccb_attr_byte
	cmp word ptr [bx + CCB_PALETTE_SIZE], 10h
	jne crt_get_char_attr__add_new_palette_entry
	mov al, byte ptr [bx + CCB_ATTR]
	cbw
	shr ax, 3
	xchg si, ax
	mov al, byte ptr [bx + si + CCB_PALETTE]
	mov byte ptr [bx + CCB_CHAR_ATTR], al
	and word ptr [bx + CCB_FLAGS], (NOT CCB_FLG_REVERSE) AND 0FFFFh
	jmp short crt_get_char_attr__char_attr_ret

crt_get_char_attr__add_new_palette_entry:
	inc dx
	mov byte ptr [di], al
	inc word ptr [bx + CCB_PALETTE_SIZE]
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_INACTIVE
	jne crt_get_char_attr__update_ccb_attr_byte
	call palette_translate_mono_color
	mov cx, dx
	shl dx, 2
	add dx, 180h
	out dx, al
	inc dx
	inc dx
	out dx, al
	mov dx, cx

crt_get_char_attr__update_ccb_attr_byte:
	shl dl, 3
	mov al, byte ptr [bx + CCB_ATTR]
	and al, 7
	or al, dl
	mov byte ptr [bx + CCB_ATTR], al

crt_get_char_attr__char_attr_ret:
	pop di
	pop cx
	ret

; ESC v - Wrap at End of Line (s. 57 / App. F): Aktiver automatisk linjeskift ved kant
crt_esc_v_wrap_on:
	and word ptr [bx + CCB_FLAGS], (NOT CCB_FLG_NOWRAP) AND 0FFFFh
	ret

; ESC w - Discard at End of Line (s. 57 / App. F): Kassér tegn ud over højre margin
crt_esc_w_wrap_off:
	or word ptr [bx + CCB_FLAGS], CCB_FLG_NOWRAP
	ret

; ESC < - Scroll Window Up (s. 61 / App. F): Rul angivet vinduesudsnit op
crt_esc_lt_scroll_up:
	mov word ptr [bx + CCB_ESC_PARAM_FN], offset crt_window_scroll_up_helper
	jmp short crt_esc_set_scroll_range_handler

; ESC > - Scroll Window Down (s. 61 / App. F): Rul angivet vinduesudsnit ned
crt_esc_gt_scroll_dn:
	mov word ptr [bx + CCB_ESC_PARAM_FN], offset crt_window_scroll_down_helper

crt_esc_set_scroll_range_handler:
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_esc_scroll_start_row
	ret

; ESC 0 - Status Line Off / 25 Line Mode (s. 58 / App. F): 25-linjers skærmtilstand
crt_esc_0_25_lines:
	mov si, 18h
	call crt_clear_line_range
	call ccb_acquire_lock
	call rtm_delay_1_tick
	mov ax, 19h
	call crt_update_scroll_bottom
	mov byte ptr [bx + CCB_ACTIVE], 0
	ret

; ESC 1 - Status Line On / 24 Line Mode (s. 58 / App. F): 24-linjers skærmtilstand
crt_esc_1_24_lines:
	call ccb_acquire_lock
	call rtm_delay_1_tick
	cmp word ptr [bx + CCB_COL], 18h
	jne crt_esc_1_24_lines__set_24_lines
	dec word ptr [bx + CCB_COL]
	mov byte ptr [bx + CCB_ACTIVE], 0
	call crt_update_cursor

crt_esc_1_24_lines__set_24_lines:
	mov ax, 18h
	call crt_update_scroll_bottom
	mov byte ptr [bx + CCB_ACTIVE], 0
	ret

; Skift bundlinje for rulning (24 el. 25 linjer) og genopfrisk display-buffere.
crt_update_scroll_bottom:
	mov word ptr [bx + CCB_SCROLL_BOTTOM], ax
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_INACTIVE OR CCB_FLG_WINDOW OR CCB_FLG_CLIPPED
	jne crt_update_scroll_bottom__ret
	call crt_refresh_all_lines
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	call rtm_delay_1_tick
crt_update_scroll_bottom__ret:
	ret

; ESC 2 - Save Current Attributes (s. 58 / App. F): Gem aktuelle attributter i CCB
crt_esc_2_save_attrs:
	mov ax, word ptr [bx + CCB_FLAGS]
	mov al, byte ptr [bx + CCB_ATTR]
	mov word ptr [bx + CCB_SAVED_FLAGS], ax
	mov al, byte ptr [bx + CCB_CHAR_ATTR]
	mov byte ptr [bx + CCB_SAVED_ATTR], al
	ret

; ESC 3 - Restore Attributes (s. 58 / App. F): Gendan gemte attributter fra CCB
crt_esc_3_restore_attrs:
	mov ax, word ptr [bx + CCB_SAVED_FLAGS]
	mov byte ptr [bx + CCB_ATTR], al
	mov al, byte ptr [bx + CCB_FLAGS]
	mov word ptr [bx + CCB_FLAGS], ax
	mov al, byte ptr [bx + CCB_SAVED_ATTR]
	call crt_set_char_attr
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_INACTIVE
	je crt_esc_3_restore_attrs__restore_hw_cursor
	ret

crt_esc_3_restore_attrs__restore_hw_cursor:
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh
	jmp near ptr crt_update_cursor_dispatch

; ESC 241 (0xF1) - Set Blinking Cursor (s. 62 / App. F): Sæt cursoren til at blinke
crt_esc_241_cur_blink:
	mov al, 1
	jmp near ptr vmenu_action_item_1

; ESC 242 (0xF2) - Set Non-Blinking Cursor (s. 62 / App. F): Sæt cursoren til fast lys
crt_esc_242_cur_steady:
	xor al, al
	jmp near ptr vmenu_action_item_1

; ESC 243 (0xF3) - Set Cursor Representation (s. 62 / App. F): Sæt cursorens scanlinjer
crt_esc_243_cur_shape:
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_esc_cur_shape_val
	ret

; ESC 244 (0xF4) - Set Soft Scroll (s. 63 / App. F): Aktiver blød rulning
crt_esc_244_soft_scroll:
	mov byte ptr [bx + CCB_SCROLL_MODE], 1
	ret

; ESC 245 (0xF5) - Set Line Scroll (s. 63 / App. F): Aktiver linje-rulning
crt_esc_245_line_scroll:
	mov byte ptr [bx + CCB_SCROLL_MODE], 0
	ret

; ESC 246 (0xF6) - Disable Underline Attribute (s. 63 / App. F): Slå understregning fra
crt_esc_246_underl_off:
	mov byte ptr [bx + CCB_SCAN_CTRL], 0FFh
	jmp near ptr crt_load_cursor_hardware_regs

; ESC 247 (0xF7) - Enable Underline Attribute (s. 63 / App. F): Slå understregning til
crt_esc_247_underl_on:
	mov byte ptr [bx + CCB_SCAN_CTRL], 0F8h
	jmp near ptr crt_load_cursor_hardware_regs

; ESC 6 / ESC 0xFB (251) - Function Key Expansion Off / Cursor Left (s. 58 / App. F)
crt_esc_6_fkey_exp_off:
	or word ptr [bx + CCB_FLAGS], CCB_FLG_CHARCONV
	ret

; ESC 7 / ESC 0xFC (252) - Function Key Expansion On / Cursor Right (s. 58 / App. F)
crt_esc_7_fkey_exp_on:
	and word ptr [bx + CCB_FLAGS], (NOT CCB_FLG_CHARCONV) AND 0FFFFh
	ret

; ESC 253 (0xFD) - Save Function Keys (s. 63 / App. F): Gem funktionstaster i buffer (456 bytes)
crt_esc_253_save_fkeys:
	mov si, word ptr [bx + CCB_FKEY_TABLE]
	mov di, offset xios_saved_fkeys_buf
	jmp short crt_esc_copy_fkeys

; ESC 254 (0xFE) - Restore Function Keys (s. 64 / App. F): Gendan funktionstaster fra buffer (456 bytes)
crt_esc_254_rest_fkeys:
	mov di, word ptr [bx + CCB_FKEY_TABLE]
	mov si, offset xios_saved_fkeys_buf

crt_esc_copy_fkeys:
	mov cx, 1C8h
	rep movsb
	ret

; ESC Y - Position Cursor (s. 52 / App. F): Opsæt 2-trins modtagelse af række og kolonne
crt_esc_Y_pos_cursor:
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_esc_pos_cur_row
	ret

; ESC : - Program Function Keys (s. 58 / App. F): Programmer funktionstast-streng
crt_esc_colon_prog_fkeys:
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_esc_prog_fkey_id
	ret

; Standard-retur / ukendt escape-sekvens (App. F): Afslut uden handling (ret)
crt_esc_default_ret:
	ret

; Underhandler for ESC > (Scroll Window Down): Modtager start- og slutrække
crt_esc_bg_color_val:
	shl cl, 4
	call crt_set_color_attr
	jmp near ptr crt_esc_finish

; Underhandler for ESC < (Scroll Window Up): Modtager start- og slutrække
crt_esc_fg_color_val:
	and cl, 0Fh
	mov al, byte ptr [bx + CCB_CHAR_ATTR]
	and al, 0F0h
	or al, cl
	call crt_set_char_attr
	jmp near ptr crt_esc_finish

; Underhandler for ESC b / ESC c: Modtager farveværdi og gemmer i CCB
crt_esc_scroll_start_row:
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_esc_scroll_end_row
	sub cl, 20h
	xor ch, ch
	mov word ptr [bx + CCB_ESC_PARAM_BUF], cx
	ret

; Underhandler for ESC 243 (Set Cursor Representation): Modtager rasterlinjer
crt_esc_scroll_end_row:
	sub cl, 20h
	cmp cl, byte ptr [bx + CCB_SCROLL_BOTTOM]
	jae crt_esc_param_ignore
	xor ch, ch
	mov di, cx

crt_esc_scroll_end_row__check_start_row:
	mov si, word ptr [bx + CCB_ESC_PARAM_BUF]
	cmp di, si
	jb crt_esc_param_ignore

crt_esc_scroll_end_row__exec_scroll:
	push si
	push di
	call crt_hide_cursor_graphics
	pop di
	pop si
	call word ptr [bx + CCB_ESC_PARAM_FN]
	call crt_draw_cursor_graphics
	call crt_update_cursor
	jmp near ptr crt_esc_finish

; Underhandler for ESC : (Program Function Keys) trin 1: Modtager tast-id
crt_esc_cur_shape_val:
	ror cx, 4
	ror ch, 4
	call vmenu_set_cursor_lines
	jmp near ptr crt_esc_finish

; Underhandler for ESC Y (Position Cursor) trin 1: Modtager række (row + 32)
crt_esc_pos_cur_row:
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_esc_pos_cur_col
	sub cl, 20h
	cmp cl, byte ptr [bx + CCB_SCROLL_BOTTOM]
	jae crt_esc_param_ignore
	mov byte ptr [bx + CCB_COL], cl

crt_esc_param_ignore:
	ret

; Underhandler for ESC Y (Position Cursor) trin 2: Modtager kolonne (col + 32) og flytter cursor
crt_esc_pos_cur_col:
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_char_handler
	sub cl, 20h
	cmp cl, byte ptr [bx + CCB_MAX_COL]
	ja crt_esc_finish
	mov byte ptr [bx + CCB_ROW], cl
	call crt_update_cursor
	jmp short crt_esc_finish

; Underhandler for ESC : (Program Function Keys) trin 2: Indlæser definition indtil NULL
crt_esc_prog_fkey_id:
	xchg al, cl
	mov di, offset key_scan_code_table	; CS:10B5 (start af funktionstast-tabel, 66 bytes)
	mov dx, di
	mov cx, 42h
	repne scasb
	jne crt_esc_finish
	dec di
	sub di, dx
	xchg di, ax
	call fkey_get_str_ptr
	mov word ptr [bx + CCB_ESC_PARAM_FN], si
	mov byte ptr [bx + CCB_ESC_PARAM_BUF], cl
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_esc_prog_fkey_chars
	ret

; Underhandler for funktionstast-definition: Gemmer tegn i funktionstast-buffer
crt_esc_prog_fkey_chars:
	mov si, word ptr [bx + CCB_ESC_PARAM_FN]
	mov byte ptr [si], cl
	inc si
	mov word ptr [bx + CCB_ESC_PARAM_FN], si
	or cl, cl
	je crt_esc_finish
	dec byte ptr [bx + CCB_ESC_PARAM_BUF]
	je crt_esc_finish
	ret

; Afslut flertrins escape-sekvens og gendan normal tegn-handler (crt_char_handler)
crt_esc_finish:
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_char_handler
	ret

; Flyt markør én række ned (ruller skærmen op hvis bundlinjen nås).
crt_cursor_down:
	mov si, word ptr [bx + CCB_COL]
	inc si
	cmp si, word ptr [bx + CCB_SCROLL_BOTTOM]
	jne crt_cursor_down__check_tracking_mode
	mov si, 0
	call crt_scroll_lines_up
	ret

crt_cursor_down__check_tracking_mode:
	mov word ptr [bx + CCB_COL], si
	cmp byte ptr [bx + CCB_TRACKING_MODE], 0
	je crt_cursor_down__ret
	call window_repaint_contents
crt_cursor_down__ret:
	ret

; Flyt markør én række ned uden rulning og opdatér markørposition.
crt_cursor_next_row:
	mov dx, word ptr [bx + CCB_COL]
	inc dx
	cmp dx, word ptr [bx + CCB_SCROLL_BOTTOM]
	je crt_cursor_next_row__ret
	mov word ptr [bx + CCB_COL], dx
	jmp short crt_update_cursor
crt_cursor_next_row__ret:
	ret

; Sæt markør til (0,0) (crt_cursor_home) / kolonne 0 (crt_cursor_home_row) og opdatér.
crt_cursor_home:
	mov word ptr [bx + CCB_COL], 0

crt_cursor_home_row:
	mov word ptr [bx + CCB_ROW], 0

; Beregn CCB_LINE_TABLE-pointer ud fra række/kolonne og opdatér tekst-/grafikmarkør.
crt_update_cursor:
	mov di, word ptr [bx + CCB_ROW]
	mov si, word ptr [bx + CCB_COL]
	shl si, 1
	mov dx, word ptr [bx + si]
	shl di, 1
	add dx, di
	mov word ptr [bx + CCB_LINE_TABLE], dx
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	je crt_update_hw_cursor
	jmp near ptr crt_update_graphics_cursor_entry

; Beregn fysisk skærmkoordinat for hardware-markør (med clipping) -> crt_cursor_col_cache.
crt_update_hw_cursor:
	test word ptr [bx + CCB_FLAGS], CCB_FLG_SCROLL_LOCK OR CCB_FLG_INACTIVE OR CCB_FLG_CUR_OFF
	jne crt_update_hw_cursor__ret
	mov dh, byte ptr [bx + CCB_COL]
	mov dl, byte ptr [bx + CCB_ROW]
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_CLIPPED
	je crt_update_hw_cursor__store
	sub dh, byte ptr [bx + CCB_MASK]
	jb crt_update_hw_cursor__invalid
	sub dl, byte ptr [bx + 4Ah]
	jb crt_update_hw_cursor__invalid
	cmp dh, byte ptr [bx + CCB_ROWS]
	jae crt_update_hw_cursor__invalid
	cmp dl, byte ptr [bx + CCB_COLS]
	jae crt_update_hw_cursor__invalid
	add dx, word ptr [bx + CCB_WIN_LEFT]

crt_update_hw_cursor__store:
	mov word ptr cs:[crt_cursor_col_cache], dx
crt_update_hw_cursor__ret:
	ret

crt_update_hw_cursor__invalid:
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh
	ret

; Opdatér markør via crt_update_hw_cursor (tekst) eller crt_draw_cursor_graphics (grafik).
crt_update_cursor_dispatch:
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	je crt_update_hw_cursor
	jmp near ptr crt_draw_cursor_graphics

; Slet fra kolonne DX til CX på aktuel linje (i tekstbuffer eller grafik-VRAM).
crt_erase_to_eol_entry:
	mov si, word ptr [bx + CCB_COL]
	shl si, 1
	mov di, word ptr [bx + si]
	shr si, 1
	add di, dx
	add di, dx
	sub cx, dx
	inc cx
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	jne crt_erase_to_eol_entry__clear_graphics_line
	call crt_fill_line_spaces
	jmp short crt_clear_line_repaint_check

crt_erase_to_eol_entry__clear_graphics_line:
	mov ax, si

crt_erase_to_eol_entry__render_space_loop:
	push ax
	push dx
	push cx
	mov cl, 20h
	call crt_render_char_bitmap
	pop cx
	pop dx
	pop ax
	inc dx
	loop crt_erase_to_eol_entry__render_space_loop
	jmp near ptr crt_draw_cursor_graphics

; Ryd linjer fra SI til (og med) DX og gentegn vindue hvis clipping aktiv.
crt_clear_line_range:
	mov dx, si
	inc dx

crt_clear_line_loop:
	push si
	push dx
	call crt_clear_single_line
	pop dx
	pop si
	inc si
	cmp dx, si
	jne crt_clear_line_loop

crt_clear_line_repaint_check:
	test byte ptr cs:[xios4_window_clip_flag], 0FFh
	jne crt_clear_line_repaint_check__ret
	call window_repaint_contents
crt_clear_line_repaint_check__ret:
	ret

; Ryd én linje SI (fyld med mellemrum + attribut eller nulstil grafik-VRAM).
crt_clear_single_line:
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	jne crt_clear_graphics_vram_line
	shl si, 1
	mov di, word ptr [bx + si]
	shr si, 1
	mov cx, 50h

; Fyld CX ord fra ES:DI med mellemrum + CCB_ATTR (opdaterer dirty-attribut først).
crt_fill_line_spaces:
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_ATTR_DIRTY
	je crt_fill_line_spaces__fill_line_words
	call crt_get_char_attr

crt_fill_line_spaces__fill_line_words:
	push es
	mov ah, byte ptr [bx + CCB_ATTR]
	mov al, 20h
	mov es, word ptr cs:[xios_sysdat_segment_ptr]
	rep stosw
	pop es
	ret

; Nulstil 10 scanlinjers grafik-VRAM for tekstlinje SI.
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
	mov cx, 23h

crt_clear_graphics_vram_line__clear_scanline_loop:
	push cx
	mov cx, 0Ah
	rep stosw
	add di, 1ECh
	pop cx
	loop crt_clear_graphics_vram_line__clear_scanline_loop
	pop ds
	mov byte ptr [bx + CCB_ACTIVE], 0
	ret

; Rul vindueslinjer fra SI op (crt_scroll_lines_up) / ned (crt_scroll_lines_down) i CCB eller VRAM.
crt_scroll_lines_up:
	mov di, word ptr [bx + CCB_SCROLL_BOTTOM]
	dec di
; Hjælperutine for vinduesrulning (ESC < og ESC >)
crt_window_scroll_up_helper:
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	je crt_window_scroll_up_helper__do_scroll_up
	jmp near ptr vram_scroll_window_block

crt_window_scroll_up_helper__do_scroll_up:
	push si
	push di
	mov cx, di
	sub cx, si
	shl si, 1
	add si, bx
	mov di, si
	lodsw
	rep movsw
	xchg word ptr [bx + 32h], ax
	stosw
	pop dx
	pop cx
	mov si, dx
	mov di, 0
	jmp short crt_scroll_lock_and_refresh

crt_scroll_lines_down:
	mov di, word ptr [bx + CCB_SCROLL_BOTTOM]
	dec di
; Hjælperutine for farveberegning (ESC b forgrund / ESC c baggrund)
crt_window_scroll_down_helper:
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	je crt_window_scroll_down_helper__do_scroll_down
	ret

crt_window_scroll_down_helper__do_scroll_down:
	push si
	push di
	mov cx, di
	sub cx, si
	shl di, 1
	add di, bx
	mov si, di
	std
	lodsw
	rep movsw
	xchg word ptr [bx + 32h], ax
	stosw
	cld
	pop dx
	pop cx
	mov si, cx
	mov di, 6

; Lås CCB og udfør enten direkte genopfriskning eller trinvis blød rulning via RTM-flag 4.
crt_scroll_lock_and_refresh:
	push ax
	call ccb_acquire_lock
	pop ax
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_INACTIVE OR CCB_FLG_CLIPPED
	jne crt_scroll_lock_and_refresh__inactive_clear_lines
	cmp byte ptr [bx + CCB_SCROLL_MODE], 0
	je crt_scroll_lock_and_refresh__standard_scroll_refresh
	cmp cx, dx
	jne crt_scroll_lock_and_refresh__start_soft_scroll
	call crt_clear_line_range
	call crt_refresh_all_lines
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	mov ah, 0
	call xios_crt_trigger_ca
	jmp short crt_scroll_lock_and_refresh__unlock_and_ret

crt_scroll_lock_and_refresh__inactive_clear_lines:
	call crt_clear_line_range
	jmp short crt_scroll_lock_and_refresh__unlock_and_ret

crt_scroll_lock_and_refresh__standard_scroll_refresh:
	call crt_clear_line_range
	call crt_refresh_all_lines
	xor byte ptr cs:[crt_line_buf_toggle], 80h

crt_scroll_lock_and_refresh__unlock_and_ret:
	mov byte ptr [bx + CCB_ACTIVE], 0
	ret

crt_scroll_lock_and_refresh__start_soft_scroll:
	push di
	or byte ptr [bx + CCB_FLAGS], CCB_FLG_SCROLL_LOCK
	call scroll_save_registers
	mov byte ptr cs:[xios_scroll_dir_up_flag], 0FFh
	call rtm_wait_scroll_delay
	mov byte ptr cs:[xios_scroll_dir_up_flag], 0
	pop ax
	mov byte ptr cs:[xios_scroll_step_counter], al
	mov word ptr cs:[xios_scroll_ccb_ptr], bx
	push bx
	mov dx, 4
	call rtm_set_flag
	mov cl, RTM_SVC_YIELD
	call rtm_process_svc_call
	mov dx, 9
	call rtm_timer_wait
	pop bx
	ret

; Trin-handlere for blød rulning (kørt af SCROLL.RSP via INT 28h fn 2).
crt_soft_scroll_step_up_start:
	call scroll_restore_registers
	inc word ptr cs:[xios_scroll_row_end]
	push ax
	call crt_clear_line_range
	mov si, bx
	mov di, offset xios_scroll_line_save_buf
	mov cx, word ptr [bx + CCB_SCROLL_BOTTOM]
	rep movsw
	call scroll_shift_line_pointers
	pop ax
	mov di, word ptr cs:[xios_scroll_row_end]
	add di, 3
	mov cl, 1
	jmp near ptr crt_scroll_dma_update_line

crt_soft_scroll_step_down_start:
	call scroll_restore_registers
	push ax
	call crt_clear_line_range
	mov si, bx
	mov di, offset xios_scroll_line_save_buf
	mov cx, word ptr [bx + CCB_SCROLL_BOTTOM]
	rep movsw
	call scroll_shift_line_pointers
	pop ax
	mov di, word ptr cs:[xios_scroll_row_start]
	inc di
	mov cl, 7

crt_scroll_dma_update_line:
	mov byte ptr cs:[bx + 80h], cl
	inc cl
	mov byte ptr cs:[bx + CCB_SCROLL_PIXEL], cl
	shl di, 1
	shl di, 1
	add di, bx
	mov dx, word ptr cs:[xios_sysdat_segment_ptr]
	call crt_dma_store_phys_desc
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	ret

rtm_wait_scroll_delay:
	push bx
	mov dx, 0Ah
	call rtm_timer_wait
	pop bx
	ret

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

scroll_restore_registers:
	mov si, offset xios_scroll_param_block
	lodsw
	mov bx, ax
	lodsw
	mov word ptr cs:[xios_scroll_row_start], ax
	lodsw
	mov word ptr cs:[xios_scroll_row_end], ax
	mov si, word ptr [si]
	mov ax, word ptr cs:[xios_scroll_temp_offset]
	ret

scroll_shift_line_pointers:
	mov cx, word ptr [bx + CCB_SCROLL_BOTTOM]
	mov dx, word ptr cs:[xios_scroll_row_end]
	sub cx, dx
	shl cx, 1
	push cx
	mov cx, word ptr cs:[xios_scroll_row_start]
	sub dx, cx
	shl dx, 1
	push dx
	shl cx, 1
	call crt_swap_active_line_buffers
	rep movsw
	lea ax, [bx + CCB_SCROLL_PIXEL]
	call crt_dma_make_phys_desc
	mov ax, offset crt_dma_desc_attr_ptr
	call crt_dma_make_phys_desc
	pop cx
	rep movsw
	lea ax, [bx + CCB_CHAR_ATTR]
	call crt_dma_make_phys_desc
	mov ax, offset crt_dma_desc_attr_ptr
	call crt_dma_make_phys_desc
	pop cx
	rep movsw
	push bx
	mov bx, word ptr cs:[xios_scroll_ccb_ptr]
	mov cx, word ptr [bx + CCB_SCROLL_BOTTOM]
	pop bx
	jmp near ptr crt_refresh_tail_lines

crt_soft_scroll_step_up_shift:
	mov al, 5
	jmp short crt_scroll_step_shift_dma

crt_soft_scroll_step_down_shift:
	mov al, 3

crt_scroll_step_shift_dma:
	call crt_swap_active_line_buffers
	mov cx, 3Eh
	rep movsw
	mov byte ptr cs:[bx + 80h], al
	inc al
	mov byte ptr cs:[bx + CCB_SCROLL_PIXEL], al
	mov di, word ptr cs:[xios_scroll_row_start]
	shl di, 1
	shl di, 1
	add di, bx
	lea ax, [bx + CCB_SCROLL_PIXEL]
	call crt_dma_make_phys_desc
	mov di, word ptr cs:[xios_scroll_row_end]
	inc di
	inc di
	shl di, 1
	shl di, 1
	add di, bx
	lea ax, [bx + CCB_CHAR_ATTR]
	call crt_dma_make_phys_desc
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	ret

crt_soft_scroll_step_add_lines:
	call crt_swap_active_line_buffers
	add byte ptr cs:[bx + CCB_SCROLL_PIXEL], 4
	add byte ptr cs:[bx + 80h], 4
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	ret

crt_soft_scroll_step_sub_lines:
	call crt_swap_active_line_buffers
	sub byte ptr cs:[bx + CCB_SCROLL_PIXEL], 4
	sub byte ptr cs:[bx + 80h], 4
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	ret

crt_soft_scroll_step_finish_repaint:
	mov bx, word ptr cs:[xios_scroll_ccb_ptr]
	mov cx, word ptr [bx + CCB_SCROLL_BOTTOM]
	push bx
	mov bx, offset xios_scroll_line_save_buf
	call crt_refresh_lines_loop
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	pop bx
	mov byte ptr [bx + CCB_ACTIVE], 0
	ret

crt_soft_scroll_step_done:
	mov bx, word ptr cs:[xios_scroll_ccb_ptr]
	mov al, byte ptr cs:[xios_scroll_dir_up_flag]
	or al, al
	jne crt_soft_scroll_step_done__ret
	and byte ptr [bx + CCB_FLAGS], (NOT CCB_FLG_SCROLL_LOCK) AND 0FFh
	call crt_update_hw_cursor
	xor al, al
crt_soft_scroll_step_done__ret:
	ret

; INT 28h fn 2: udfør næste deltrin i blød rulning via crt_state_jump_table.
int28_fn_02_scroll_step:
	push ds
	pop es
	mov bl, byte ptr cs:[xios_scroll_step_counter]
	xor bh, bh
	shl bx, 1
	call word ptr cs:[bx + crt_state_jump_table]
	inc byte ptr cs:[xios_scroll_step_counter]
	ret

crt_state_jump_table:
	; --- State jump table (12 word pointers) ---
	dw crt_soft_scroll_step_up_start, crt_soft_scroll_step_down_shift, crt_soft_scroll_step_add_lines, crt_soft_scroll_step_add_lines, crt_soft_scroll_step_finish_repaint, crt_soft_scroll_step_done
	dw crt_soft_scroll_step_down_start, crt_soft_scroll_step_up_shift, crt_soft_scroll_step_sub_lines, crt_soft_scroll_step_sub_lines, crt_soft_scroll_step_finish_repaint, crt_soft_scroll_step_done
; Opbyg 82730 DMA-linjebuffer (crt_dma_line_buf_0/1) for alle linjer i CCB BX.
crt_refresh_all_lines:
	mov cx, word ptr [bx + CCB_SCROLL_BOTTOM]

crt_refresh_lines_loop:
	push cx
	mov si, bx
	mov di, offset crt_dma_line_buf_0
	test byte ptr cs:[crt_line_buf_toggle], 80h
	jne crt_refresh_lines_loop__store_line_desc
	mov di, offset crt_dma_line_buf_1

crt_refresh_lines_loop__store_line_desc:
	push cx
	lodsw
	mov dx, word ptr cs:[xios_sysdat_segment_ptr]
	call crt_dma_store_phys_desc
	pop cx
	loop crt_refresh_lines_loop__store_line_desc
	pop cx

crt_refresh_tail_lines:
	cmp cx, 18h
	ja crt_refresh_tail_lines__mode_line_entry
	mov ax, offset vmenu_line_render_buffer
	call crt_dma_make_phys_desc

crt_refresh_tail_lines__mode_line_entry:
	mov ax, offset xios_crt_mode_line_table
	call crt_dma_make_phys_desc
	ret

; Vælg inaktiv 82730 DMA-linjebuffer (crt_dma_line_buf_0/1) som destination DI/BX.
crt_swap_active_line_buffers:
	mov si, offset crt_dma_line_buf_0
	mov di, offset crt_dma_line_buf_1
	test byte ptr cs:[crt_line_buf_toggle], 80h
	je crt_swap_active_line_buffers__store_dest_reg
	xchg si, di

crt_swap_active_line_buffers__store_dest_reg:
	mov bx, di
	ret

; Tegn én 10-scanlinjers tegn-bitmap CL i grafik-VRAM ved række AX, kolonne DX.
crt_render_char_bitmap:
	mov bp, word ptr [bx + CCB_FLAGS]
	mov word ptr cs:[crt_state_flags], bp
	push bx
	push ds
	call vram_setup_page_segments
	xor ch, ch
	mov bx, cx
	mov cl, 5
	shl bx, cl
	call vram_calc_char_offset
	cmp byte ptr cs:[crt_mode_ah], 2
	je crt_render_char_bitmap__check_medium_res_palette
	mov bp, 1FFh
	ror bp, cl
	jmp short crt_render_char_bitmap__setup_scanline_count

crt_render_char_bitmap__check_medium_res_palette:
	cmp cl, 3
	jge crt_render_char_bitmap__setup_med_res_attr
	mov bp, 3
	ror bp, cl
	mov byte ptr cs:[crt_screen_attr], 0FFh
	jmp short crt_render_char_bitmap__setup_scanline_count

crt_render_char_bitmap__setup_med_res_attr:
	mov bp, 3FFh
	mov byte ptr cs:[crt_screen_attr], 0
	ror bp, cl
	shr cl, 1

crt_render_char_bitmap__setup_scanline_count:
	mov ch, 0Ah

crt_render_char_bitmap__scanline_loop:
	mov ax, word ptr es:[bx]
	test word ptr cs:[crt_state_flags], 400h	; 2E F7 06 CE 1F 00 04
	je crt_render_char_bitmap__check_reverse_video
	not ax

crt_render_char_bitmap__check_reverse_video:
	and ax, 0FE00h
	cmp byte ptr cs:[crt_mode_ah], 2
	jne crt_render_char_bitmap__shift_and_mask_pixels
	cmp byte ptr cs:[crt_screen_attr], 0
	je crt_render_char_bitmap__shift_and_mask_pixels
	push cx
	mov cx, 8
	call crt_bitmap_expand_pixels
	mov ax, dx
	pop cx

crt_render_char_bitmap__shift_and_mask_pixels:
	ror ax, cl
	cmp byte ptr cs:[crt_mode_ah], 2
	jne crt_render_char_bitmap__store_pixels_hires
	cmp byte ptr cs:[crt_screen_attr], 0
	je crt_render_char_bitmap__store_pixels_medres

crt_render_char_bitmap__store_pixels_hires:
	mov dh, byte ptr [si]
	mov dl, byte ptr [di]
	and dx, bp
	or dx, ax
	mov byte ptr [si], dh
	mov byte ptr [di], dl
	jmp short crt_render_char_bitmap__next_scanline

crt_render_char_bitmap__store_pixels_medres:
	mov dx, bp
	and byte ptr [si], dh
	and byte ptr [si + 200h], dl
	push cx
	mov cx, 4
	call crt_bitmap_expand_pixels
	push dx
	mov cx, 8
	call crt_bitmap_expand_pixels
	pop ax
	pop cx
	or byte ptr [si], al
	mov byte ptr [di], dh
	or byte ptr [si + 200h], dl

crt_render_char_bitmap__next_scanline:
	inc bx
	inc bx
	inc si
	inc si
	inc di
	inc di
	dec ch
	jne crt_render_char_bitmap__scanline_loop
	pop ds
	pop bx
	mov byte ptr [bx + CCB_ACTIVE], 0
	ret

; Udvid CX monochrome pixel-bits fra AX til 2-bit-pr.-pixel med-res-mønster i DX.
crt_bitmap_expand_pixels:
	xor dx, dx

crt_bitmap_expand_pixels__pixel_loop:
	shl ax, 1
	rcl dx, 1
	rol dx, 1
	loop crt_bitmap_expand_pixels__pixel_loop
	ret

; Skjul (XOR væk) software-markøren i grafik-VRAM hvis grafikmodus og markør synlig.
crt_hide_cursor_graphics:
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	je crt_cursor_graphics_ret
	test word ptr [bx + CCB_FLAGS], CCB_FLG_CUR_OFF
	jne crt_cursor_graphics_ret
	push ds
	call vram_setup_page_segments
	mov dx, word ptr cs:[crt_cursor_dx]
	mov si, word ptr cs:[crt_cursor_si]
	mov di, word ptr cs:[crt_cursor_di]
	xor byte ptr [si], dh
	cmp byte ptr cs:[crt_mode_ah], 2
	je crt_hide_cursor_graphics__cursor_hide_medres
	xor byte ptr [di], dl
	jmp short crt_hide_cursor_graphics__cursor_hide_done

crt_hide_cursor_graphics__cursor_hide_medres:
	xor byte ptr [di], dl
	mov al, byte ptr cs:[crt_cursor_al]
	xor byte ptr [si + 200h], al

crt_hide_cursor_graphics__cursor_hide_done:
	pop ds
	mov byte ptr [bx + CCB_ACTIVE], 0

crt_cursor_graphics_ret:
	ret

; Flyt og tegn software-markøren i grafik-VRAM (XOR på nederste scanlinje).
crt_update_graphics_cursor_entry:
	call crt_hide_cursor_graphics

crt_draw_cursor_graphics:
	test word ptr [bx + CCB_FLAGS], CCB_FLG_CUR_OFF
	jne crt_cursor_graphics_ret
	mov ax, word ptr [bx + CCB_COL]
	mov dx, word ptr [bx + CCB_ROW]
	push ds
	call vram_setup_page_segments
	call vram_calc_char_offset
	add si, 12h
	add di, 12h
	cmp byte ptr cs:[crt_mode_ah], 2
	je crt_draw_cursor_graphics__cursor_draw_medres
	mov dx, 0FE00h
	ror dx, cl
	xor byte ptr [si], dh
	xor byte ptr [di], dl
	jmp short crt_draw_cursor_graphics__cursor_save_positions

crt_draw_cursor_graphics__cursor_draw_medres:
	mov dx, 0FFFCh
	mov ah, dl
	xor al, al
	shr dx, cl
	shr ax, cl
	xor byte ptr [si], dh
	xor byte ptr [di], dl
	xor byte ptr [si + 200h], al
	mov byte ptr cs:[crt_cursor_al], al

crt_draw_cursor_graphics__cursor_save_positions:
	mov word ptr cs:[crt_cursor_dx], dx
	mov word ptr cs:[crt_cursor_si], si
	mov word ptr cs:[crt_cursor_di], di
	pop ds
	mov byte ptr [bx + CCB_ACTIVE], 0
	ret

; Rul grafik-VRAM op mellem linje SI og DI og ryd nederste linje.
vram_scroll_window_block:
	push di
	push ds
	mov ax, di
	sub ax, si
	mov ah, 0Ah
	mul ah
	mov cx, ax
	mov ax, si
	mov ah, 0Ah
	mul ah
	shl ax, 1
	mov di, ax
	mov dx, 23h
	call vram_setup_page_segments
	push ds
	pop es

vram_scroll_window_block__copy_scanline_loop:
	mov si, di
	add si, 14h
	push di
	push cx
	rep movsw
	pop cx
	pop di
	add di, 200h
	dec dx
	jne vram_scroll_window_block__copy_scanline_loop
	pop ds
	pop si
	mov byte ptr [bx + CCB_ACTIVE], 0
	jmp near ptr crt_clear_line_range

; Beregn grafik-VRAM byte-offset (SI/DI) og bit-shift (CL) for række AL, kolonne DX.
vram_calc_char_offset:
	mov ah, 0Ah
	mul ah
	mov si, ax
	mov ax, 7
	mul dx
	cmp byte ptr cs:[crt_mode_ah], 2
	jne vram_calc_char_offset__calc_plane_offset
	shl ax, 1

vram_calc_char_offset__calc_plane_offset:
	mov cx, ax
	and ax, word ptr 0FFF0h
	mov dx, 10h
	mul dx
	add si, ax
	shl si, 1
	mov di, si
	test cx, 8
	jne vram_calc_char_offset__odd_char_offset
	inc si
	jmp short vram_calc_char_offset__mask_char_column

vram_calc_char_offset__odd_char_offset:
	add di, 201h

vram_calc_char_offset__mask_char_column:
	and cx, word ptr 7
	ret

vram_setup_page_segments:
	push ax
	call ccb_acquire_lock
	pop ax
	mov es, word ptr cs:[xios_vram_active_page]
	mov ds, word ptr cs:[xios_vram_back_page]
	ret

; CRT ESC-sekvens scratch-variable (gemt/genoprettet ved ESC-dispatch):
crt_state_flags         dw 0000h	; CRT tilstandsflag (bit 0 = escape aktiv, etc.)
crt_cursor_dx           dw 0000h	; Gemt DX (kolonne/parameter) under ESC-behandling
crt_cursor_al           db 00h		; Gemt AL (tegnkode) under ESC-behandling
crt_cursor_si           dw 0000h	; Gemt SI under ESC-behandling
crt_cursor_di           dw 0000h	; Gemt DI under ESC-behandling
crt_mode_ah             db 00h		; Gemt AH (tilstandsbyte) under ESC-behandling
crt_screen_attr         db 00h		; Aktuel tegnattribut til næste skærmudskrift

; Opslagstegn AL i ESC-tabel DI (Pascal-længde først) og hop via jump-tabel SI.
crt_dispatch_esc_char:
	xor cx, cx
	mov cl, byte ptr [di]
	inc di
	inc cx
	repne scasb
	pop si
	shl cx, 1
	add si, cx
	jmp word ptr [si]

; DRI XIOS fn (IO_SWITCH): skift aktiv virtuel konsol til DL (omstiller grafik-/vinduesmodus og gentegner).
io_switch:
	cmp dl, byte ptr cs:[xios4_active_vir_con]
	jne io_switch__check_active_window
	ret

io_switch__check_active_window:
	mov bx, word ptr cs:[xios4_cur_window_ptr]
	call ccb_check_background_active
	je io_switch__reset_crt_timer
	ret

io_switch__reset_crt_timer:
	cmp byte ptr cs:[crt_timer_flag], 0
	je io_switch__acquire_locks_and_switch
	mov byte ptr cs:[crt_timer_flag], 1

io_switch__acquire_locks_and_switch:
	call ccb_acquire_all_locks
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_SCROLL_LOCK
	je io_switch__set_inactive_and_lookup
	call rtm_delay_1_tick

io_switch__set_inactive_and_lookup:
	or byte ptr [bx + CCB_FLAGS], CCB_FLG_INACTIVE
	mov cl, byte ptr [bx + CCB_DISP_MODE]
	call get_ccb_by_index
	mov word ptr cs:[xios4_cur_window_ptr], bx
	and byte ptr [bx + CCB_FLAGS], (NOT CCB_FLG_INACTIVE) AND 0FFh
	cmp cl, byte ptr [bx + CCB_DISP_MODE]
	je crt_switch_active_window
	push es
	les si, dword ptr cs:[xios_graphics_gcb_offset]

io_switch__wait_gcb_semaphore:
	mov al, 0FFh
	xchg byte ptr es:[si], al
	or al, al
	je io_switch__switch_gcb_page
	call rtm_delay_1_tick
	jmp short io_switch__wait_gcb_semaphore

io_switch__switch_gcb_page:
	push si
	push es
	mov ah, 3
	call xios_crt_trigger_ca
	call crt_set_display_mode_timings
	pop es
	pop si
	mov dx, word ptr cs:[xios_vram_back_page]
	mov word ptr es:[si + 1], dx
	mov byte ptr es:[si], 0
	pop es

; Aktivér CCB BX som forgrundsvindue, opdatér Z-orden, palet, clipping og skærmindhold.
crt_switch_active_window:
	push es
	push ds
	pop es
	mov dl, byte ptr [bx + CCB_CON_IDX]
	call window_zorder_promote_top
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh
	call palette_load_hardware_regs
	call window_update_clipped_flag
	mov cx, word ptr [bx + CCB_SCROLL_BOTTOM]
	push bx
	mov byte ptr cs:[xios4_window_clip_flag], 0FFh
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	jne crt_switch_active_window__refresh_screen_lines
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_CLIPPED
	je crt_switch_active_window__refresh_screen_lines
	mov byte ptr cs:[xios4_window_clip_flag], 0
	call xios_clip_repaint_windows
	mov bx, offset xios_vmenu_line_offsets
	mov cx, 18h

crt_switch_active_window__refresh_screen_lines:
	call crt_refresh_lines_loop
	pop bx
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	call crt_load_cursor_hardware_regs
	mov ah, 1
	call xios_crt_trigger_ca
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	jne crt_switch_active_window__release_locks_and_ret
	call crt_update_hw_cursor

crt_switch_active_window__release_locks_and_ret:
	call ccb_release_all_locks
	pop es
	ret

; Test om nuværende CCB BX har en baggrundsproces aktiv i SYSDAT-CCB (NZ = ja).
ccb_check_background_active:
	mov si, word ptr [bx + CCB_DRI_CCB_SYSDAT]
	test word ptr [si + 0Eh], 8
	ret

; DRI XIOS fn (IO_STATLINE): ryd (io_statline_clear) eller tegn 25. statuslinje i skærmram.
io_statline_clear:
	xor cx, cx

io_statline:
	mov bx, offset vmenu_screen_buffer_b

io_statline__acquire_lock:
	mov al, 0FFh
	xchg byte ptr cs:[vmenu_active_flag], al
	cmp al, 0FFh
	jne io_statline__setup_buffer
	call rtm_delay_1_tick
	jmp short io_statline__acquire_lock

io_statline__setup_buffer:
	cld
	push es
	push ds
	push bx
	mov ax, cs
	mov es, ax
	mov al, 0FFh
	jcxz io_statline__check_saved_mode
	mov word ptr cs:[vmenu_saved_bx], cx

io_statline__check_saved_mode:
	cmp word ptr cs:[vmenu_saved_bx], -1
	je io_statline__render_default_line
	jcxz io_statline__exit_pop
	mov ds, dx
	mov si, cx
	jmp near ptr io_statline__render_to_line_buffer

io_statline__exit_pop:
	pop bx
	jmp near ptr io_statline__release_and_exit

io_statline__render_default_line:
	mov di, offset vmenu_buf_con_num
	mov al, 20h
	mov cx, offset xios_vmenu_str_printer
	sub cx, di
	rep stosb
	mov di, offset vmenu_buf_prn_num
	mov cx, offset xios_vmenu_str_time
	sub cx, di
	rep stosb
	mov al, byte ptr cs:[xios4_active_vir_con]
	add al, 30h
	mov byte ptr cs:[vmenu_buf_con_num], al
	mov word ptr cs:[vmenu_buf_prn_num], 2030h
	mov bx, word ptr cs:[xios4_cur_window_ptr]
	mov bx, word ptr [bx + CCB_DRI_CCB_SYSDAT]
	mov si, word ptr [bx]
	test si, si
	je io_statline__check_status_bits
	mov al, byte ptr [si + 24h]
	call vmenu_format_two_digits
	mov word ptr cs:[vmenu_buf_prn_num], ax
	lea si, [si + PD_NAME]
	mov di, offset vmenu_buf_process_name
	mov cx, 4
	rep movsw

io_statline__check_status_bits:
	mov cx, word ptr [bx + 0Eh]	; DRI CCB+0x0E (c_ext/status felt), bit 7 = printer status
	test cx, 80h
	je io_statline__check_other_status
	mov word ptr cs:[vmenu_buf_status_flags], 5392h
	jmp short io_statline__check_printer_status

io_statline__check_other_status:
	test cx, 100h
	je io_statline__check_printer_status
	mov word ptr cs:[vmenu_buf_status_flags], 4F92h

io_statline__check_printer_status:
	test cx, 200h
	je io_statline__select_window_opt_str
	mov di, offset vmenu_buf_prn_status
	mov word ptr [di], 5092h
	mov byte ptr [di + 2], '='
	mov al, byte ptr [bx + 8]
	call vmenu_format_two_digits
	mov word ptr [di + 3], ax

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
	mov di, offset vmenu_buf_mode_str
	mov cx, 8
	rep movsb
	mov cx, 10h
	mov ah, 'A'
	mov al, 20h
	mov dx, word ptr cs:[sysdat_nlstdev]
	mov di, offset vmenu_buf_drive_map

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
	mov si, 80h
	mov di, offset xios_vmenu_str_time
	mov cx, 3

io_statline__time_digits_loop:
	lodsb
	call vmenu_format_single_digit
	stosw
	inc di
	loop io_statline__time_digits_loop
	mov al, byte ptr cs:[kbd_lock_state]
	test al, 20h
	je io_statline__check_window_mode_flag
	mov si, offset xios_vmenu_opt_lock
	mov di, offset vmenu_buf_kbd_lock
	mov cx, 4
	rep movsb

io_statline__check_window_mode_flag:
	cmp byte ptr cs:[xios4_vir_con_mode], 0
	je io_statline__check_window_titles
	mov byte ptr cs:[vmenu_buf_mode_flag], 7

io_statline__check_window_titles:
	test byte ptr cs:[xios4_window_clip_flag], 0FFh
	jne io_statline__load_console_str
	mov cx, NUM_VIR_CONS
	mov si, offset xios_ccb_table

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

io_statline__load_console_str:
	mov si, offset xios_vmenu_str_console

io_statline__render_to_line_buffer:
	mov di, offset vmenu_line_render_buffer
	mov ah, 8
	mov cx, 50h
	pop bx

io_statline__output_char_loop:
	call bx
	stosw
	loop io_statline__output_char_loop
	xor al, al

io_statline__release_and_exit:
	mov byte ptr cs:[vmenu_active_flag], 0
	pop ds
	pop es
	ret

vmenu_screen_buffer_b:
	lodsb
	ret

vmenu_screen_buffer_d:
	lodsw
	ret

ww_statline:
	mov bx, offset vmenu_screen_buffer_d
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

vmenu_active_flag       db 00h		; Vmenu aktiv: 0=inaktiv, non-zero=vmenu vist
vmenu_saved_bx          dw 0FFFFh	; Gemt BX under vmenu (0xFFFF = ugyldig/ikke sat)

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
	rep stosb
	lodsb
	mov cl, al
	pop di
	rep movsb
	mov bx, word ptr cs:[xios4_cur_window_ptr]
	call ccb_acquire_lock
	call rtm_delay_1_tick
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh
	push word ptr [bx + CCB_SCROLL_BOTTOM]
	mov ax, 18h
	call crt_update_scroll_bottom
	pop ax
	pop cx
	mov dx, cs
	pop es
	push ax
	push bx
	call io_statline
	inc byte ptr cs:[crt_timer_flag]
	mov byte ptr cs:[kbd_prefix_flag], 0FFh
	mov dx, 13h
	call rtm_timer_wait
	mov cx, 0FFFFh
	call io_statline
	pop bx
	pop ax
	push es
	call crt_update_scroll_bottom
	mov byte ptr [bx + CCB_ACTIVE], 0
	call crt_update_cursor_dispatch
	pop es
	mov al, byte ptr cs:[kbd_prefix_char]
	ret

; INT 28h fn 0: skift aktiv konsol til grafikmodus (AH=modus) og allokér GCB ES:CX.
int28_fn_00_graphics_mode:
	mov es, dx
	xchg si, cx
	call get_cur_process_ccb
	cmp word ptr cs:[xios_graphics_gcb_segment], 0
	je int28_fn_00_graphics_mode__check_window_mode
	cmp dl, byte ptr cs:[xios_graphics_owner_con]
	je int28_fn_00_graphics_mode__check_window_mode
	mov si, offset boot_msg_graphics_reserved
	call con_puts
	mov cl, 0
	call rtm_process_svc_call
	mov al, 0FFh
	ret

int28_fn_00_graphics_mode__check_window_mode:
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	je int28_fn_00_graphics_mode__init_graphics_ccb
	mov dx, word ptr cs:[xios_vram_back_page]
	mov word ptr es:[si + 1], dx
	jmp near ptr int28_fn_00_graphics_mode__exit_ok

int28_fn_00_graphics_mode__init_graphics_ccb:
	mov byte ptr cs:[xios_graphics_owner_con], dl
	mov word ptr cs:[xios_graphics_gcb_offset], si
	mov word ptr cs:[xios_graphics_gcb_segment], es
	mov dx, word ptr es:[si + 1]
	mov word ptr cs:[xios_graphics_saved_buf_seg], dx
	mov byte ptr cs:[crt_mode_ah], ah
	mov dx, 4Fh
	cmp ah, 2
	jne int28_fn_00_graphics_mode__setup_screen_cols
	mov dx, 27h

int28_fn_00_graphics_mode__setup_screen_cols:
	mov word ptr [bx + CCB_MAX_COL], dx
	inc dx
	mov byte ptr [bx + CCB_WRAP_COL], dl
	call ccb_acquire_all_locks
	call rtm_delay_1_tick
	or byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	mov byte ptr [bx + CCB_DISP_MODE], CCB_DISP_GFX
	mov dx, word ptr cs:[xios_graphics_saved_buf_seg]
	mov word ptr cs:[xios_vram_back_page], dx
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_INACTIVE
	jne int28_fn_00_graphics_mode__setup_display_list
	mov ah, 3
	call xios_crt_trigger_ca
	call crt_set_graphics_timings

int28_fn_00_graphics_mode__setup_display_list:
	mov es, word ptr cs:[xios_sysdat_segment_ptr]
	xor si, si
	mov dx, 0
	cmp byte ptr cs:[crt_mode_ah], 1
	je int28_fn_00_graphics_mode__fill_display_list_loop
	mov dx, 4000h

int28_fn_00_graphics_mode__fill_display_list_loop:
	mov di, word ptr [bx + si]
	mov ax, dx
	mov cx, 23h

int28_fn_00_graphics_mode__fill_entry_words:
	stosw
	add ax, word ptr 10h
	loop int28_fn_00_graphics_mode__fill_entry_words
	mov word ptr es:[di], 8200h	; 82730: cmd=0x82 (line descriptor afslutning), param=0
	inc si
	inc si
	inc dx
	cmp dl, 10h
	jb int28_fn_00_graphics_mode__fill_display_list_loop
	mov word ptr es:[di], 8100h	; 82730: cmd=0x81 EOF (end of frame), param=0
	mov ax, 0CCC0h
	cmp byte ptr cs:[xios_is_color_display], 0FFh
	jne int28_fn_00_graphics_mode__setup_palette
	mov ax, 1240h

int28_fn_00_graphics_mode__setup_palette:
	cmp byte ptr cs:[crt_mode_ah], 2
	je int28_fn_00_graphics_mode__clear_vram_and_done
	mov al, byte ptr [bx + CCB_VIDEO_MODE]
	ror al, 4

int28_fn_00_graphics_mode__clear_vram_and_done:
	lea si, [bx + CCB_PALETTE]
	mov byte ptr [si], al
	mov byte ptr [si + 8], ah
	mov ax, word ptr cs:[xios_vram_back_page]
	les si, dword ptr cs:[xios_graphics_gcb_offset]
	mov word ptr es:[si + 1], ax
	mov es, ax
	mov cx, 4000h
	xor ax, ax
	xor di, di
	rep stosw
	or word ptr [bx + CCB_FLAGS], CCB_FLG_CUR_OFF
	mov bx, word ptr cs:[xios4_cur_window_ptr]
	call crt_switch_active_window

int28_fn_00_graphics_mode__exit_ok:
	lea bx, [bx + CCB_ACTIVE]
	mov dx, word ptr cs:[xios_sysdat_segment_val]
	ret

; INT 28h fn 1: forlad grafikmodus og gendan standard tekstmodus/palet/font.
int28_fn_01_char_mode:
	cmp word ptr cs:[xios_graphics_gcb_segment], 0
	je int28_fn_01_char_mode__ret
	call get_cur_process_ccb
	cmp dl, byte ptr cs:[xios_graphics_owner_con]
	jne int28_fn_01_char_mode__ret
	les si, dword ptr cs:[xios_graphics_gcb_offset]
	mov word ptr cs:[xios_graphics_gcb_segment], 0
	mov ax, word ptr cs:[xios_graphics_saved_buf_seg]
	mov word ptr es:[si + 1], ax
	mov byte ptr es:[si], 0
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	je int28_fn_01_char_mode__ret
	and byte ptr [bx + CCB_FLAGS], (NOT CCB_FLG_WINDOW) AND 0FFh
	mov byte ptr [bx + CCB_DISP_MODE], CCB_DISP_TEXT
	call palette_init_default_colors
	mov ax, word ptr [bx + CCB_PALETTE]
	mov byte ptr [bx + CCB_CHAR_ATTR], ah
	mov byte ptr [bx + CCB_ATTR], 8
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_INACTIVE
	jne int28_fn_01_char_mode__restore_screen_size
	mov ah, 3
	call xios_crt_trigger_ca
	call crt_set_text_timings_and_flip
IF NUM_VIR_CONS EQ 1
	call crt_copy_vram_page_1con
ENDIF

int28_fn_01_char_mode__restore_screen_size:
	mov byte ptr [bx + CCB_WRAP_COL], 50h
	mov word ptr [bx + CCB_MAX_COL], 4Fh
	call crt_esc_E_cls
	and word ptr [bx + CCB_FLAGS], (NOT CCB_FLG_CUR_OFF) AND 0FFFFh
	call ccb_acquire_all_locks
	mov bx, word ptr cs:[xios4_cur_window_ptr]
	call crt_switch_active_window

int28_fn_01_char_mode__ret:
	ret

; Slå aktuel kørende proces' CCB op i BX (DL = konsolnummer).
get_cur_process_ccb:
	mov bx, word ptr cs:[sysdat_rlr]
	mov dl, byte ptr [bx + PD_CNS]
	jmp near ptr get_ccb_by_index

; Skift 82730 timing-parametre (tekst vs. grafik), byt VRAM-sider og send CA.
crt_set_display_mode_timings:
	cmp byte ptr cs:[bx + CCB_DISP_MODE], CCB_DISP_TEXT
	je crt_set_text_timings_and_flip

crt_set_graphics_timings:
	mov word ptr cs:[crt_dma_desc_count], 000Fh	; 16 scanlinjer/tegnrække (grafiktilstand, LPR=15)
	mov word ptr cs:[crt_dma_desc_buf_ptr], 8723h	; 82730: cmd=0x87 LD_MAX_DMA_COUNT, param=0x23=35 (grafik)
	mov si, offset crt_82730_gfx_timing_block
	jmp short crt_flip_page_and_copy

crt_set_text_timings_and_flip:
	mov word ptr cs:[crt_dma_desc_count], 0009h	; 10 scanlinjer/tegnrække (tekst, LPR=9)
	mov word ptr cs:[crt_dma_desc_buf_ptr], 8750h	; 82730: cmd=0x87 LD_MAX_DMA_COUNT, param=0x50=80 (tekst)
	mov si, offset crt_82730_text_timing_block

crt_flip_page_and_copy:
	mov ax, word ptr cs:[xios_vram_back_page]
	mov dx, word ptr cs:[xios_vram_active_page]
	mov word ptr cs:[xios_vram_active_page], ax
	mov word ptr cs:[xios_vram_back_page], dx
	push ds
	push si
	xor bp, bp
	mov cx, 4 * NUM_VIR_CONS

crt_flip_page_and_copy__copy_page_loop:
	push cx
	mov si, bp
	xor di, di
	mov ds, ax
	mov es, word ptr cs:[xios_sysdat_segment_ptr]
	call vram_copy_1k_words
	mov si, bp
	mov di, si
	mov ds, dx
	mov es, ax
	call vram_copy_1k_words
	mov di, bp
	xor si, si
	mov ds, word ptr cs:[xios_sysdat_segment_ptr]
	mov es, dx
	call vram_copy_1k_words
	add bp, 800h
	pop cx
	loop crt_flip_page_and_copy__copy_page_loop
	pop si
	pop ds
	push bx
	mov al, byte ptr [bx + CCB_DISP_MODE]
	mov dx, PORT_PPI_CTRL
	out dx, al
	mov di, offset crt_82730_dpb_desc_table
	mov ax, si
	call crt_dma_make_phys_desc
	mov ah, 4
	call xios_crt_trigger_ca
	pop bx
	ret

; Kopiér 1K ord (2 KB) fra DS:SI til ES:DI.
vram_copy_1k_words:
	mov cx, 400h
	rep movsw
	ret

IF NUM_VIR_CONS EQ 1
crt_copy_vram_page_1con:
	push ds
	push es
	push si
	push di
	push cx
	mov ax, word ptr cs:[xios_vram_base_seg]
	mov ds, ax
	mov es, ax
	mov di, 2000h
	mov cx, 3000h
	xor si, si
	rep movsw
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
	call get_cur_process_ccb
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_ATTR_DIRTY
	je int28_fn_35_write_str__write_str_loop
	push ds
	pop es
	call crt_get_char_attr

int28_fn_35_write_str__write_str_loop:
	pop si
	pop cx
	pop dx
	mov es, word ptr cs:[xios_sysdat_segment_ptr]
	mov ds, word ptr [bp + 2]
	xor ax, ax
	xchg al, dh
	xchg bp, ax
	mov ah, byte ptr cs:[bx + 6Ah]
	jmp short int28_fn_35_write_str__write_str_down

int28_fn_35_write_str__write_str_advance_line:
	inc bp
	xor dx, dx

int28_fn_35_write_str__write_str_down:
	mov di, bp
	shl di, 1
	mov di, word ptr cs:[bx + di]
	add di, dx
	add di, dx

int28_fn_35_write_str__write_str_done:
	cmp dx, 50h
	je int28_fn_35_write_str__write_str_advance_line
	lodsb
	stosw
	inc dx
	loop int28_fn_35_write_str__write_str_done
	pop ds
	jmp near ptr window_repaint_contents

; INT 28H Function 39 — Update physical screen (Manual p. 208)
; Entry: AL=39; Return: Undefined
int28_fn_39_update_screen:
	call get_cur_process_ccb
	jmp near ptr window_repaint_contents

; INT 28h fn 20: definér alternativt tegnsæt (bank 2, tegn CL) i font-VRAM.
int28_fn_20_def_alt_char:
	mov bp, sp
	mov bp, word ptr [bp + 2]
	mov ch, 2
	push cx
	push dx
	call vram_upload_font_char
	pop cx
	pop dx
	or ch, 1
; INT 28h fn 52: definér tegn CX fra callers buffer DS:DX i font-VRAM.
int28_fn_52_def_font:
	mov bp, sp
	mov bp, word ptr [bp + 2]

vram_upload_font_char:
	xchg si, dx
	xchg di, cx
	call vram_get_row_dest_ptr
	shl di, 5
	call vram_copy_16_words
	mov byte ptr [bx + CCB_ACTIVE], 0
	ret

; INT 28h fn 51: læs tegnbillede for tegn CX fra font-VRAM til callers buffer DS:DX.
int28_fn_51_get_font:
	mov bp, sp
	mov bp, word ptr [bp + 2]
	shl cx, 5
	xchg si, cx
	xchg di, dx
	call vram_get_row_dest_ptr
	xchg dx, bp
	call vram_copy_16_words
	mov byte ptr [bx + CCB_ACTIVE], 0
	ret

vram_get_row_dest_ptr:
	call get_cur_process_ccb
	call ccb_acquire_lock
	push bx
	mov dx, word ptr cs:[xios_vram_active_page]
	pop bx
	ret

vram_copy_16_words:
	mov cx, 10h
	push ds
	mov ds, bp
	mov es, dx
	push si
	push di
	rep movsw
	pop si
	pop di
	pop ds
	ret

; INT 28h fn 21: returner ES:AX -> konsol-CCB og DX = skærmram-segment.
int28_fn_21_get_disp_list:
	call get_cur_process_ccb
	mov si, offset crt_82730_cb_status
	jmp near ptr ww_pointer_calc_coords

; INT 28h fn 22: returner aktuel markørposition i BX (BH=række, BL=kolonne).
int28_fn_22_set_disp_list:
	call get_cur_process_ccb
	mov dh, byte ptr [bx + CCB_COL]
	mov dl, byte ptr [bx + CCB_ROW]
	xchg bx, dx
	ret

; INT 28H Function 36 — Set cursor position (Manual p. 207)
; Entry: AL=36, BH=række, BL=kolonne; Return: Undefined
int28_fn_36_cursor_pos:
	push bx
	call get_cur_process_ccb
	pop dx
	mov byte ptr [bx + CCB_COL], dh
	mov byte ptr [bx + CCB_ROW], dl
	jmp near ptr crt_update_cursor

; INT 28H Function 37 — Returns current attributes (Manual p. 207)
; Entry: AL=37; Return: AH=attributter
int28_fn_37_get_attr:
	call get_cur_process_ccb
	mov ah, byte ptr [bx + CCB_ATTR]
	ret

; INT 28H Function 38 — Set attributes (Manual p. 208)
; Entry: AL=38, AH=attributter; Return: Undefined
int28_fn_38_set_attr:
	call get_cur_process_ccb
	mov byte ptr [bx + CCB_ATTR], ah
	ret

; INT 28H Function 31 — Defines palette contents (Manual p. 206)
; Entry: AL=31, DS:DX = adresse på palette-definition
; Return: Undefined
int28_fn_31_palette:
	xchg si, dx
	call get_cur_process_ccb
	lea di, [bx + CCB_PALETTE]
	mov bp, sp
	mov cx, 8
	push ds
	pop es
	mov ds, word ptr [bp + 2]
	cld
	rep movsw
	push cs
	pop ds
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_INACTIVE
	jne int28_fn_31_palette__ret
	cmp byte ptr cs:[crt_mode_ah], 2
	jne int28_fn_31_palette__trigger_ca
	mov ah, 3
	call xios_crt_trigger_ca

int28_fn_31_palette__trigger_ca:
	call palette_load_hardware_regs
	mov ah, 1
	call xios_crt_trigger_ca
int28_fn_31_palette__ret:
	ret

; Returner XIOS-strukturpointer i ES:AX (CCB for konsol DL, eller xios4_vir_con_mode) + DX=VRAM-seg.
ww_pointer:
	mov ax, offset xios4_vir_con_mode
	cmp dl, NUM_VIR_CONS
	jae ww_pointer_store_coords
	call get_ccb_by_index

ww_pointer_calc_coords:
	mov ax, bx
	push cs
	pop es
	mov dx, word ptr cs:[xios_sysdat_segment_ptr]

ww_pointer_store_coords:
	ret


XIOS ENDS
END
