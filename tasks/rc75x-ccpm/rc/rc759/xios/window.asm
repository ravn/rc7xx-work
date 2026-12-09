; =============================================================================
; RC759 Piccoline XIOS — Modul WINDOW: Funktion 16..24, Konsolskift & Vinduesmanager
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

PUBLIC ccb_acquire_all_locks
PUBLIC ccb_acquire_lock
PUBLIC ccb_release_all_locks
PUBLIC crt_calc_screen_offset
PUBLIC get_ccb_by_index
PUBLIC io_auxist
PUBLIC io_setblank
PUBLIC rtm_delay_1_tick
PUBLIC window_check_point_inside
PUBLIC window_draw_title
PUBLIC window_repaint_contents
PUBLIC window_update_clipped_flag
PUBLIC window_zorder_lookup
PUBLIC window_zorder_promote_top
PUBLIC window_zorder_update_table
PUBLIC xios_clip_repaint_windows
IF NUM_VIR_CONS EQ 4
    PUBLIC ww_cursor_view
    PUBLIC ww_full_window
    PUBLIC ww_new_window
    PUBLIC ww_switch_display
    PUBLIC ww_wrap_column
ENDIF

XIOS SEGMENT BYTE PUBLIC 'CODE'
    ASSUME CS:XIOS_GRP, DS:XIOS_GRP
    EXTRN ccb_console_0:NEAR
    EXTRN rtm_process_svc_call:NEAR
    EXTRN sysdat_rlr:WORD
    EXTRN window_zorder_list:BYTE
    EXTRN xios4_vir_con_mode_p2:BYTE
    EXTRN xios4_window_clip_flag:BYTE
    EXTRN xios_ccb_table:NEAR
    EXTRN xios_is_color_display:BYTE
    EXTRN xios_sysdat_segment_ptr:WORD
IF NUM_VIR_CONS EQ 1
    EXTRN boot_msg_single_con_no_wm:NEAR
    EXTRN con_puts:NEAR
ENDIF
IF NUM_VIR_CONS EQ 4
    EXTRN crt_switch_active_window:NEAR
    EXTRN crt_update_cursor_dispatch:NEAR
    EXTRN kbd_char_buffer:BYTE
    EXTRN kbd_con_dest:WORD
    EXTRN rtm_set_flag:NEAR
    EXTRN sysdat_dispatcher:WORD
    EXTRN xios4_clip_map:BYTE
    EXTRN xios4_cur_window_ptr:WORD
    EXTRN xios4_vir_con_mode:BYTE
    EXTRN xios_boot_banner:NEAR
ENDIF

; =============================================================================
; Sektion 4A: Funktion 16..24, Konsolskift & Vinduesmanager
; Reference: Piccoline Programmer's Guide v2, Appendix A (p. 199-201)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=209
; IO_SWITCH / IO_STATLINE: DRI xios.a86 p. 49-50
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
; =============================================================================
io_auxist:
IF NUM_VIR_CONS EQ 1
	push ds
	push es
	push cx
	push dx
	push cs
	pop ds
	mov si, word ptr cs:[sysdat_rlr]
	mov es, word ptr [si + PD_UDA]
	mov si, offset boot_msg_single_con_no_wm
	call con_puts
	mov si, word ptr cs:[sysdat_rlr]
	mov es, word ptr [si + PD_UDA]
	mov word ptr [si + PD_FLAG], 0
	mov cx, RTM_SVC_PROC_READY
	call rtm_process_svc_call
	pop dx
	pop cx
	pop es
	pop ds
	ret

io_auxist__ret_busy:			; 091E7
	ret
	ret
	ret
	jmp near ptr io_auxist__ret_busy
	ret
ELSE
xios4_fn_19_auxist:
	cmp cl, 3			; 00001A45
	jnc xios4_fn_19_auxist__send_char_msg	; 00001A48
	mov byte ptr cs:[xios4_vir_con_mode], cl	; 00001A4A
	cmp cl, 2			; 00001A4F
	jz xios4_fn_19_auxist__exit	; 00001A52
	mov word ptr cs:[kbd_con_dest], 5	; 00001A54

xios4_fn_19_auxist__send_char_msg:
	mov al, dl			; 00001A5B
	cmp al, 4			; 00001A5D
	jnc xios4_fn_19_auxist__exit	; 00001A5F
	add al, 70h			; 00001A61
	mov ah, 0FFh			; 00001A63
	mov word ptr cs:[kbd_char_buffer], ax	; 00001A65
	mov dx, 5			; 00001A69
	call rtm_set_flag		; 00001A6C
	pushf				; 00001A6F
	call dword ptr cs:[sysdat_dispatcher]	; 00001A70

xios4_fn_19_auxist__exit:
	ret				; 00001A75

ww_new_window:
	push ax				; 00001A76
	call get_ccb_by_index		; 00001A77 (slå vindues-CCB op for konsol)
	call ccb_acquire_all_locks	; 00001A7A
	mov ax, word ptr [bx + CCB_WIN_LEFT]	; 00001A7D
	mov word ptr [bx + CCB_LAST_TOP_LEFT], ax	; 00001A80
	mov ax, word ptr [bx + CCB_WIN_TOP]	; 00001A83
	mov word ptr [bx + CCB_LAST_BOT_RIGHT], ax	; 00001A86
	mov word ptr [bx + CCB_WIN_LEFT], cx	; 00001A89
	pop cx				; 00001A8C
	mov word ptr [bx + CCB_WIN_TOP], cx	; 00001A8D
	push es				; 00001A90
	push ds				; 00001A91
	pop es				; 00001A92
	call window_calc_dimensions	; 00001A93 (beregn vinduesstørrelse)
	call window_clamp_to_screen	; 00001A96 (tjek vinduesgrænser)
	call xios4_clip_setup		; 00001A99 (genberegn klippekort)
	pop es				; 00001A9C
	mov bx, word ptr cs:[xios4_cur_window_ptr]	; 00001A9D
	call crt_switch_active_window	; 00001AA2
	ret				; 00001AA5

ww_cursor_view:
	call get_ccb_by_index		; 00001AA6
	call ccb_acquire_lock		; 00001AA9
	mov byte ptr [bx + CCB_TRACKING_MODE], dh	; 00001AAC
	mov word ptr [bx + 40h], cx	; 00001AAF
	call window_clamp_to_screen	; 00001AB2
	call window_repaint_contents	; 00001AB5
	call crt_update_cursor_dispatch	; 00001AB8
	mov byte ptr [bx + CCB_ACTIVE], 0	; 00001ABB
	ret				; 00001ABF

ww_wrap_column:
	call get_ccb_by_index		; 00001AC0
	mov byte ptr [bx + CCB_WRAP_COL], cl	; 00001AC3
	ret				; 00001AC6

ww_full_window:
	push dx				; 00001AC7
	call get_ccb_by_index		; 00001AC8
	mov cx, 0			; 00001ACB
	mov ah, byte ptr [bx + CCB_SCROLL_BOTTOM]	; 00001ACE
	dec ah				; 00001AD1
	mov al, 4Fh			; 00001AD3
	cmp word ptr [bx + CCB_WIN_LEFT], cx	; 00001AD5
	jnz ww_full_window__apply_window	; 00001AD8
	cmp word ptr [bx + CCB_WIN_TOP], ax	; 00001ADA
	jnz ww_full_window__apply_window	; 00001ADD
	mov cx, word ptr [bx + CCB_LAST_TOP_LEFT]	; 00001ADF
	mov ax, word ptr [bx + CCB_LAST_BOT_RIGHT]	; 00001AE2

ww_full_window__apply_window:
	pop dx				; 00001AE5
	jmp near ptr ww_new_window	; 00001AE6

ww_switch_display:
	ret				; 00001AE9
ENDIF

io_setblank:
	mov ax, 5001h			; 00001AEA / 091EE
	ret				; 00001AED / 091F1

window_check_point_inside:		; 091F2
	mov ax, word ptr [bx + 4Ah]
	cmp dl, al			; 091F5
	jb window_check_point_inside__ret
	cmp dh, ah			; 091F9
	jb window_check_point_inside__ret
	add al, byte ptr [bx + CCB_COLS]
	add ah, byte ptr [bx + CCB_ROWS]
	cmp dl, al			; 09203
	jae window_check_point_inside__cmc
	cmp dh, ah			; 09207

window_check_point_inside__cmc:
	cmc
window_check_point_inside__ret:
	ret

window_update_clipped_flag:		; 0920B
	or byte ptr [bx + CCB_FLAGS], CCB_FLG_CLIPPED
	cmp byte ptr [bx + CCB_ROWS], 18h
	jb window_update_clipped_flag__ret
	cmp byte ptr [bx + CCB_COLS], 50h
	jne window_update_clipped_flag__ret
	xor byte ptr [bx + CCB_FLAGS], CCB_FLG_CLIPPED
window_update_clipped_flag__ret:	; 0921F
	ret

ccb_acquire_lock:			; 09220
	mov al, 0FFh
	xchg byte ptr [bx + CCB_ACTIVE], al
	test al, al
	je ccb_acquire_lock__ret
	call rtm_delay_1_tick
	jmp short ccb_acquire_lock
ccb_acquire_lock__ret:			; 0922E
	ret

ccb_acquire_all_locks:			; 0922F
	push bx
	push cx
	mov bx, offset ccb_console_0	; Konsol 0 CCB
	mov cx, NUM_VIR_CONS

ccb_acquire_all_locks__lock_next:	; 09237
	call ccb_acquire_lock
	add bx, CCB_SIZEOF
	loop ccb_acquire_all_locks__lock_next
	pop cx
	pop bx
	ret

ccb_release_all_locks:			; 09243
	push bx
	push cx
	mov bx, offset ccb_console_0	; Konsol 0 CCB
	mov cx, NUM_VIR_CONS

ccb_release_all_locks__unlock_next:	; 0924B
	mov byte ptr [bx + CCB_ACTIVE], 0
	add bx, CCB_SIZEOF
	loop ccb_release_all_locks__unlock_next
	pop cx
	pop bx
	ret

window_calc_tracking_offset:		; 09258
	cmp byte ptr [bx + CCB_TRACKING_MODE], 0
	je window_calc_tracking_offset__store_tracking_offset
	mov ah, byte ptr [bx + CCB_COL]
	mov al, byte ptr [bx + CCB_MASK]
	cmp al, ah			; 09264
	ja window_calc_tracking_offset__calc_scroll_offset
	sub ah, byte ptr [bx + CCB_ROWS]
	js window_calc_tracking_offset__store_tracking_offset
	cmp al, ah			; 0926D
	ja window_calc_tracking_offset__store_tracking_offset
	inc ah

window_calc_tracking_offset__calc_scroll_offset:	; 09273
	mov byte ptr [bx + CCB_MASK], ah

window_calc_tracking_offset__store_tracking_offset:	; 09276
	mov dx, word ptr [bx + CCB_WIN_LEFT]
	call crt_calc_screen_offset
	xchg dx, ax
	mov al, 50h
	mul byte ptr [bx + CCB_MASK]	; 0927F
	sub dx, ax			; 09282
	mov al, byte ptr [bx + 4Ah]
	cbw				; 09287
	sub dx, ax			; 09288
	mov word ptr [bx + 46h], dx
	ret

window_zorder_promote_top:		; 0928E
	mov di, offset xios4_vir_con_mode_p2
	mov cx, NUM_VIR_CONS
	mov al, dl			; 09294
	repne scasb
	jcxz window_zorder_update_table
	dec di

window_zorder_promote_top__shift_zorder_loop:	; 0929B
	mov al, byte ptr [di + 1]
	mov byte ptr [di], al
	inc di
	loop window_zorder_promote_top__shift_zorder_loop
	mov byte ptr [di], dl

window_zorder_update_table:		; 092A5
	mov di, offset window_zorder_list
	mov al, byte ptr [bx + 4Eh]
	mov ah, 0
	mov cx, ZORDER_LIST_SIZE	; Antal z-order kombinationer (2 i XIOS1, 16 i XIOS4)

window_zorder_update_table__test_zorder_bit:	; 092B0
	test ah, al
	je window_zorder_update_table__next_zorder_entry
	mov byte ptr [di], dl

window_zorder_update_table__next_zorder_entry:	; 092B6
	inc ah
	inc di
	loop window_zorder_update_table__test_zorder_bit
	ret

window_calc_dimensions:			; Beregn vinduesstørrelse (bredde/højde i dx)
	mov al, byte ptr [bx + CCB_WIN_BOTTOM]
	sub al, byte ptr [bx + CCB_WIN_RIGHT]
	cbw				; 092C2
	inc ax
	mov word ptr [bx + CCB_ROWS], ax
	mov al, byte ptr [bx + CCB_WIN_TOP]
	sub al, byte ptr [bx + CCB_WIN_LEFT]
	cbw				; 092CD
	inc ax
	mov word ptr [bx + CCB_COLS], ax
	ret

window_clamp_to_screen:			; Tjek vinduesgrænser mod skærmstørrelse
	mov dx, word ptr [bx + 40h]
	mov al, byte ptr [bx + CCB_SCROLL_BOTTOM]
	sub al, byte ptr [bx + CCB_ROWS]
	cmp al, dh			; 092DC
	jae window_clamp_to_screen__clamp_cols
	mov dh, al			; 092E0

window_clamp_to_screen__clamp_cols:	; 092E2
	mov al, 50h
	sub al, byte ptr [bx + CCB_COLS]
	cmp al, dl			; 092E7
	jae window_clamp_to_screen__store_clamped_coords
	mov dl, al			; 092EB

window_clamp_to_screen__store_clamped_coords:	; 092ED
	mov word ptr [bx + 4Ah], dx
	ret
IF NUM_VIR_CONS EQ 4
xios4_clip_setup:
	mov di, offset xios4_clip_map
	mov cx, 780h
	mov al, byte ptr [bx + 4Eh]
	not al
xios4_clip_setup__clear_plane_loop:
	and byte ptr es:[di], al
	inc di
	loop xios4_clip_setup__clear_plane_loop
	mov dx, word ptr [bx + CCB_WIN_LEFT]
	cmp dh, 0
	jz xios4_clip_setup__check_win_left
	dec dh
xios4_clip_setup__check_win_left:
	cmp dl, 0
	jz xios4_clip_setup__check_win_bottom
	dec dl
xios4_clip_setup__check_win_bottom:
	mov cx, word ptr [bx + CCB_WIN_TOP]
	mov al, byte ptr [bx + CCB_SCROLL_BOTTOM]
	dec al
	cmp ch, al
	jz xios4_clip_setup__check_win_right
	inc ch
xios4_clip_setup__check_win_right:
	cmp cl, 4Fh
	jz xios4_clip_setup__calc_plane_rect
	inc cl
xios4_clip_setup__calc_plane_rect:
	call crt_calc_screen_offset
	xchg ax, di
	add di, offset xios4_clip_map
	sub cx, dx
	add cx, 101h
	mov al, byte ptr [bx + 4Eh]
xios4_clip_setup__rect_row_loop:
	push di
	push cx
xios4_clip_setup__rect_col_loop:
	or byte ptr [di], al
	inc di
	dec cl
	jnz xios4_clip_setup__rect_col_loop
	pop cx
	pop di
	add di, 50h
	dec ch
	jnz xios4_clip_setup__rect_row_loop
	ret
ELSE
	ret
ENDIF

get_ccb_by_index:			; 092F2
	mov bl, dl			; 092F2
	xor bh, bh			; 092F4
	shl bx, 1
	mov bx, word ptr cs:[bx + xios_ccb_table]
	ret

crt_calc_screen_offset:			; 092FE
	mov al, 0B0h
	mul dh				; 09300
	neg ax
	add ax, dx			; 09304
	mov di, ax			; 09306
	add di, di			; 09308
	ret

window_zorder_lookup:			; 0930B
	push bx
	mov bx, offset window_zorder_list
	xlat byte ptr [bx]
	pop bx
	ret

rtm_delay_1_tick:			; 09312
	push bx
	push cx
	push dx
	push si
	push di
	push es
	mov cl, RTM_SVC_SLEEP
	mov dx, 1
	mov bx, word ptr cs:[sysdat_rlr]
	mov es, word ptr [bx + PD_UDA]
	call rtm_process_svc_call
	pop es
	pop di
	pop si
	pop dx
	pop cx
	pop bx
	ret
IF NUM_VIR_CONS EQ 4
xios4_clip_calc_visible_spans:
	push bx
	mov si, offset xios_boot_banner
	mov byte ptr cs:[xios4_clip_calc_visible_spans__xios4_clip_v2], 3
xios4_clip_calc_visible_spans__console_loop:
	mov dl, byte ptr cs:[xios4_clip_calc_visible_spans__xios4_clip_v2]
	call get_ccb_by_index
	mov word ptr [bx + 58h], si
	mov dx, word ptr [bx + CCB_WIN_LEFT]
	mov cx, word ptr [bx + CCB_ROWS]
xios4_clip_calc_visible_spans__row_loop:
	mov word ptr cs:[xios4_clip_calc_visible_spans__xios4_clip_v1], 0FFFFh
	push bx
	push cx
	push dx
	mov bp, dx
	call crt_calc_screen_offset
	xchg ax, di
	add di, offset xios4_clip_map
	mov cx, word ptr [bx + CCB_COLS]
xios4_clip_calc_visible_spans__col_scan_loop:
	mov al, byte ptr es:[di]
	mov dx, di
	repe scasb
	jz xios4_clip_calc_visible_spans__check_zorder_match
	dec di
	inc cx
xios4_clip_calc_visible_spans__check_zorder_match:
	mov bx, di
	sub bx, dx
	call window_zorder_lookup
	cmp al, byte ptr cs:[xios4_clip_calc_visible_spans__xios4_clip_v2]
	jnz xios4_clip_calc_visible_spans__next_span
	cmp dx, word ptr cs:[xios4_clip_calc_visible_spans__xios4_clip_v1]
	jz xios4_clip_calc_visible_spans__accum_run_length
	mov byte ptr [si], bl
	inc si
	mov word ptr [si], bp
	inc si
	inc si
	jmp short xios4_clip_calc_visible_spans__store_run_length

xios4_clip_calc_visible_spans__accum_run_length:
	add byte ptr [si - 3], bl
xios4_clip_calc_visible_spans__store_run_length:
	add dx, bx
	mov word ptr cs:[xios4_clip_calc_visible_spans__xios4_clip_v1], dx
xios4_clip_calc_visible_spans__next_span:
	add bp, bx
	test cx, cx
	jnz xios4_clip_calc_visible_spans__col_scan_loop
	pop dx
	pop cx
	pop bx
	inc dh
	cmp dh, byte ptr [bx + CCB_WIN_BOTTOM]
	jna xios4_clip_calc_visible_spans__row_loop
	mov byte ptr [si], 0
	inc si
	dec byte ptr cs:[xios4_clip_calc_visible_spans__xios4_clip_v2]
	jns xios4_clip_calc_visible_spans__console_loop
	pop bx
	ret

xios4_clip_calc_visible_spans__xios4_clip_v1 dw 0
xios4_clip_calc_visible_spans__xios4_clip_v2 db 0
xios_clip_repaint_windows:
	call near ptr xios4_clip_calc_visible_spans
	push es
	mov si, offset xios4_clip_map
	mov es, word ptr cs:[xios_sysdat_segment_ptr]
	xor di, di
	mov cx, 780h
	mov ax, 820h
	mov dl, 0Fh
xios_clip_repaint_windows__blank_hidden_cells_loop:
	test byte ptr [si], dl
	jnz xios_clip_repaint_windows__advance_cell
	mov word ptr es:[di], ax
xios_clip_repaint_windows__advance_cell:
	inc di
	inc di
	inc si
	loop xios_clip_repaint_windows__blank_hidden_cells_loop
	mov si, offset xios4_vir_con_mode + 2
	mov cx, NUM_VIR_CONS
xios_clip_repaint_windows__redraw_consoles_loop:
	push si
	push cx
	mov dl, byte ptr [si]
	call get_ccb_by_index
	call window_draw_borders
	call window_repaint_contents
	pop cx
	pop si
	inc si
	loop xios_clip_repaint_windows__redraw_consoles_loop
	pop es
	ret
ELSE
	ret
	db 00h, 00h, 00h		; 09330  ...
xios_clip_repaint_windows:
	ret
ENDIF

window_repaint_contents:		; 09334
	test byte ptr cs:[xios4_window_clip_flag], 0FFh
	jne window_repaint_contents__repaint_ret
	call window_calc_tracking_offset
	shl dx, 1
	mov si, word ptr [bx + 58h]
	push ds
	push es
	mov ax, word ptr cs:[xios_sysdat_segment_ptr]
	mov ds, ax
	mov es, ax

window_repaint_contents__render_scanlines_loop:	; 0934E
	lods byte ptr cs:[si]		; 0934E  load byte [cs:si] → al
	cbw				; 09350
	xchg cx, ax
	jcxz window_repaint_contents__next_line_loop
	lods word ptr cs:[si]		; 09354  load word [cs:si] → ax
	xchg dx, ax
	call crt_calc_screen_offset
	sub dx, word ptr cs:[bx + 36h]
	add dx, word ptr cs:[bx + 4Ah]
	mov al, dh			; 09362
	cbw				; 09364
	shl ax, 1
	push si
	xchg si, ax
	mov si, word ptr cs:[bx + si]
	xor dh, dh			; 0936C
	shl dx, 1
	add si, dx			; 09370
	test byte ptr cs:[bx + 6Bh], 4
	je window_repaint_contents__advance_scanline_block
	mov ax, 820h
	rep stosw
	jmp short window_repaint_contents__next_row_entry

window_repaint_contents__advance_scanline_block:	; 09380
	test byte ptr cs:[bx + 6Bh], 2
	je window_repaint_contents__line_done
	cmp byte ptr cs:[xios_is_color_display], 0FFh
	jne window_repaint_contents__line_done

window_repaint_contents__render_next_block:	; 0938F
	lodsw
	and ah, 87h
	or ah, 8
	stosw
	loop window_repaint_contents__render_next_block
	jmp short window_repaint_contents__next_row_entry

window_repaint_contents__line_done:	; 0939B
	rep movsw

window_repaint_contents__next_row_entry:	; 0939D
	pop si
	jmp short window_repaint_contents__render_scanlines_loop

window_repaint_contents__next_line_loop:	; 093A0
	pop es
	pop ds

window_repaint_contents__repaint_ret:	; 093A2
	ret

window_draw_borders:
	mov word ptr [bx + CCB_LINK], 0FFFFh
	mov dx, word ptr [bx + CCB_WIN_LEFT]
	mov cx, word ptr [bx + CCB_COLS]
	dec dh
	js window_draw_borders__bottom_border
	mov byte ptr cs:[xios_char_mode_byte], 0ACh
	mov ax, 0CCBCh
	call window_draw_horiz_border

window_draw_borders__bottom_border:	; 093BE
	mov dh, byte ptr [bx + CCB_WIN_BOTTOM]
	inc dh
	cmp dh, byte ptr [bx + CCB_SCROLL_BOTTOM]
	je window_draw_borders__left_border
	mov byte ptr cs:[xios_char_mode_byte], 0D0h
	mov ax, 0DAD5h
	call window_draw_horiz_border

window_draw_borders__left_border:	; 093D4
	mov dx, word ptr [bx + CCB_WIN_LEFT]
	mov cx, word ptr [bx + CCB_ROWS]
	dec dl
	js window_draw_borders__right_border
	mov al, 0B5h
	call window_draw_vert_border

window_draw_borders__right_border:	; 093E3
	mov dl, byte ptr [bx + CCB_WIN_TOP]
	inc dl
	cmp dl, 50h
	je window_draw_borders__borders_done
	mov al, 0CAh
	call window_draw_vert_border

window_draw_borders__borders_done:	; 093F2
	call window_draw_title
	ret

window_draw_horiz_border:		; 093F6
	push dx
	push cx
	push ax
	call crt_calc_screen_offset
	xchg si, ax
	pop ax
	push ax
	mov ah, 8
	cmp dl, 0
	je window_draw_horiz_border__draw_horiz_chars_loop
	dec di
	dec di
	dec si
	call xios_clip_draw_char

window_draw_horiz_border__draw_horiz_chars_loop:	; 0940C
	add dl, cl			; 0940C
	dec dl
	cmp byte ptr cs:[xios_char_mode_byte], 0ACh
	jne window_draw_horiz_border__right_corner
	push ax
	push cx
	mov ah, 8
	mov al, 20h
	call xios_clip_draw_char
	mov al, byte ptr [bx + CCB_CON_IDX]
	add al, 30h
	call xios_clip_draw_char
	mov al, ':'
	call xios_clip_draw_char
	mov word ptr [bx + CCB_LINK], si
	call window_draw_title
	mov al, 20h
	call xios_clip_draw_char
	pop cx
	pop ax
	sub cx, 0Ch
	jbe window_draw_horiz_border__title_left_corner

window_draw_horiz_border__right_corner:	; 09440
	mov al, byte ptr cs:[xios_char_mode_byte]

window_draw_horiz_border__right_corner_draw:	; 09444
	call xios_clip_draw_char
	loop window_draw_horiz_border__right_corner_draw

window_draw_horiz_border__title_left_corner:	; 09449
	pop cx
	xchg al, ch			; 0944A  86 C5
	cmp dl, 4Fh
	je window_draw_horiz_border__horiz_done
	call xios_clip_draw_char

window_draw_horiz_border__horiz_done:	; 09454
	pop cx
	pop dx
	ret

window_draw_vert_border:		; 09457
	push cx
	push ax
	call crt_calc_screen_offset
	xchg si, ax
	pop ax
	mov ah, 8

window_draw_vert_border__draw_vert_chars_loop:	; 09460
	call xios_clip_draw_char
	add di, 9Eh
	add si, 4Fh
	loop window_draw_vert_border__draw_vert_chars_loop
	pop cx
	ret

xios_char_mode_byte     db 0
xios_clip_draw_char:
IF NUM_VIR_CONS EQ 4
	push ax
	mov al, byte ptr cs:[si + xios4_clip_map]
	inc si
	call window_zorder_lookup
	cmp al, byte ptr [bx + CCB_CON_IDX]
	pop ax
	jnz xios_clip_draw_char__skip_char
	stosw
	ret

xios_clip_draw_char__skip_char:
	inc di
	inc di
	ret
ELSE
	ret
	inc di
	inc di
	ret
ENDIF
window_draw_title:			; 09473
	mov es, word ptr cs:[xios_sysdat_segment_ptr]
	mov si, word ptr [bx + CCB_DRI_CCB_SYSDAT]
	mov si, word ptr [si]
	test si, si
	je window_draw_title__title_done
	lea bp, [si + 8]
	mov si, word ptr [bx + CCB_LINK]
	cmp si, -1
	je window_draw_title__title_done
	mov di, si			; 0948C
	add di, di			; 0948E
	mov cx, 8
	mov ah, 8

window_draw_title__draw_title_chars_loop:	; 09495
	xchg si, bp			; 09495  87 F5
	lodsb
	xchg si, bp			; 09498  87 F5
	call xios_clip_draw_char
	loop window_draw_title__draw_title_chars_loop

window_draw_title__title_done:		; 0949F
	ret


XIOS ENDS
END
