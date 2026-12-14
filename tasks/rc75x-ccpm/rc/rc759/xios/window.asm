; =============================================================================
; RC759 Piccoline XIOS — Modul WINDOW: Funktion 16..24, Konsolskift & Vinduesmanager
; =============================================================================

; =============================================================================
; Sektion 4A: Funktion 16..24, Konsolskift & Vinduesmanager
; Reference: Piccoline Programmer's Guide v2, Appendix A (p. 199-201)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=209
; IO_SWITCH / IO_STATLINE: DRI xios.a86 p. 49-50
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
; =============================================================================
io_auxist:
IF NUM_VIR_CONS EQ 4
; XIOS4 hjælpere for konsolskift / vindues-events (INT 28h / CCB-omskiftning).
xios4_fn_19_auxist:
	cmp cl, 3
	jnc xios4_fn_19_auxist__send_char_msg
	mov byte ptr cs:[xios4_vir_con_mode], cl
	cmp cl, 2
	jz xios4_fn_19_auxist__exit
	mov word ptr cs:[kbd_con_dest], 5

xios4_fn_19_auxist__send_char_msg:
	mov al, dl
	cmp al, 4
	jnc xios4_fn_19_auxist__exit
	add al, 70h
	mov ah, 0FFh
	mov word ptr cs:[kbd_char_buffer], ax
	mov dx, 5
	call rtm_set_flag
	pushf
	call dword ptr cs:[sysdat_dispatcher]

xios4_fn_19_auxist__exit:
	ret

; Opret eller flyt vindue for konsol DL til nye hjørnekoordinater (AX, CX).
ww_new_window:
	push ax
	call get_ccb_by_index		; slå vindues-CCB op for konsol
	call ccb_acquire_all_locks
	mov ax, word ptr [bx].XIOS_CCB.win_left
	mov [bx].XIOS_CCB.last_top_left, ax
	mov ax, word ptr [bx].XIOS_CCB.win_top
	mov [bx].XIOS_CCB.last_bot_right, ax
	mov word ptr [bx].XIOS_CCB.win_left, cx
	pop cx
	mov word ptr [bx].XIOS_CCB.win_top, cx
	push es
	push ds
	pop es
	call window_calc_dimensions	; beregn vinduesstørrelse
	call window_clamp_to_screen	; tjek vinduesgrænser
	call xios4_clip_setup		; genberegn klippekort
	pop es
	mov bx, word ptr cs:[xios4_cur_window_ptr]
	call crt_switch_active_window
	ret

; Sæt markør-trackingmodus DH og visnings-offset CX for konsol DL og gentegn.
ww_cursor_view:
	call get_ccb_by_index
	call ccb_acquire_lock
	mov [bx].XIOS_CCB.tracking_mode, dh
	mov [bx].XIOS_CCB.view_offset, cx
	call window_clamp_to_screen
	call window_repaint_contents
	call crt_update_cursor_dispatch
	mov [bx].XIOS_CCB.active, 0
	ret

; Sæt linjeombrydning (wrap column CL) for konsol DL.
ww_wrap_column:
	call get_ccb_by_index
	mov [bx].XIOS_CCB.wrap_col, cl
	ret

; Skift konsol DL mellem fuldskærm og forrige vinduesstørrelse.
ww_full_window:
	push dx
	call get_ccb_by_index
	mov cx, 0
	mov ah, byte ptr [bx].XIOS_CCB.scroll_bottom
	dec ah
	mov al, 4Fh
	cmp word ptr [bx].XIOS_CCB.win_left, cx
	jnz ww_full_window__apply_window
	cmp word ptr [bx].XIOS_CCB.win_top, ax
	jnz ww_full_window__apply_window
	mov cx, [bx].XIOS_CCB.last_top_left
	mov ax, [bx].XIOS_CCB.last_bot_right

ww_full_window__apply_window:
	pop dx
	jmp near ptr ww_new_window

; Stub for display-omskiftning (ubenyttet i denne revision).
ww_switch_display:
	ret
ELSE
	push ds
	push es
	push cx
	push dx
	push cs
	pop ds
	mov si, word ptr cs:[sysdat_rlr]
	mov es, [si].PROC_DESC.uda
	mov si, offset boot_msg_single_con_no_wm
	call con_puts
	mov si, word ptr cs:[sysdat_rlr]
	mov es, [si].PROC_DESC.uda
	mov [si].PROC_DESC.flag, 0
	mov cx, RTM_SVC_PROC_READY
	call rtm_process_svc_call
	pop dx
	pop cx
	pop es
	pop ds
	ret

io_auxist__ret_busy:
	ret
	ret
	ret
	jmp near ptr io_auxist__ret_busy
	ret
ENDIF

; DRI XIOS fn (IO_SETBLANK / skærmstørrelse): returner AX=5001h.
io_setblank:
	mov ax, 5001h
	ret

; Test om koordinat (DL=kolonne, DH=række) ligger inden for vindue BX (CF=1 hvis inde).
window_check_point_inside:
	mov ax, word ptr [bx].XIOS_CCB.view_col
	cmp dl, al
	jb window_check_point_inside__ret
	cmp dh, ah
	jb window_check_point_inside__ret
	add al, [bx].XIOS_CCB.cols
	add ah, [bx].XIOS_CCB.rows
	cmp dl, al
	jae window_check_point_inside__cmc
	cmp dh, ah

window_check_point_inside__cmc:
	cmc
window_check_point_inside__ret:
	ret

; Opdatér CCB_FLG_CLIPPED i CCB BX ud fra om vinduet dækker hele 80x24.
window_update_clipped_flag:
	or byte ptr [bx].XIOS_CCB.flags, CCB_FLG_CLIPPED
	cmp [bx].XIOS_CCB.rows, 18h
	jb window_update_clipped_flag__ret
	cmp [bx].XIOS_CCB.cols, 50h
	jne window_update_clipped_flag__ret
	xor byte ptr [bx].XIOS_CCB.flags, CCB_FLG_CLIPPED
window_update_clipped_flag__ret:
	ret

; Vent på aktiv-lås på CCB BX (spin med 1-tick RTM-sleep til CCB_ACTIVE er fri).
ccb_acquire_lock:
	mov al, 0FFh
	xchg [bx].XIOS_CCB.active, al
	test al, al
	je ccb_acquire_lock__ret
	call rtm_delay_1_tick
	jmp short ccb_acquire_lock
ccb_acquire_lock__ret:
	ret

; Lås alle virtuelle konsollers CCB'er i rækkefølge.
ccb_acquire_all_locks:
	push bx
	push cx
	mov bx, offset ccb_console_0	; Konsol 0 CCB
	mov cx, NUM_VIR_CONS

ccb_acquire_all_locks__lock_next:
	call ccb_acquire_lock
	add bx, CCB_SIZEOF
	loop ccb_acquire_all_locks__lock_next
	pop cx
	pop bx
	ret

; Frigiv alle virtuelle konsollers CCB-låse.
ccb_release_all_locks:
	push bx
	push cx
	mov bx, offset ccb_console_0	; Konsol 0 CCB
	mov cx, NUM_VIR_CONS

ccb_release_all_locks__unlock_next:
	mov [bx].XIOS_CCB.active, 0
	add bx, CCB_SIZEOF
	loop ccb_release_all_locks__unlock_next
	pop cx
	pop bx
	ret

; Beregn scroll-/tracking-offset for vindue BX så markøren holdes synlig.
window_calc_tracking_offset:
	cmp [bx].XIOS_CCB.tracking_mode, 0
	je window_calc_tracking_offset__store_tracking_offset
	mov ah, byte ptr [bx].XIOS_CCB.col
	mov al, [bx].XIOS_CCB.mask_bit
	cmp al, ah
	ja window_calc_tracking_offset__calc_scroll_offset
	sub ah, [bx].XIOS_CCB.rows
	js window_calc_tracking_offset__store_tracking_offset
	cmp al, ah
	ja window_calc_tracking_offset__store_tracking_offset
	inc ah

window_calc_tracking_offset__calc_scroll_offset:
	mov [bx].XIOS_CCB.mask_bit, ah

window_calc_tracking_offset__store_tracking_offset:
	mov dx, word ptr [bx].XIOS_CCB.win_left
	call crt_calc_screen_offset
	xchg dx, ax
	mov al, 50h
	mul [bx].XIOS_CCB.mask_bit
	sub dx, ax
	mov al, [bx].XIOS_CCB.view_col
	cbw
	sub dx, ax
	mov [bx].XIOS_CCB.vram_origin, dx
	ret

; Flyt konsol DL øverst i Z-orden og genopbyg opslagstabellen window_zorder_list.
window_zorder_promote_top:
	mov di, offset xios4_vir_con_mode_p2
	mov cx, NUM_VIR_CONS
	mov al, dl
	repne scasb
	jcxz window_zorder_update_table
	dec di

window_zorder_promote_top__shift_zorder_loop:
	mov al, byte ptr [di + 1]
	mov byte ptr [di], al
	inc di
	loop window_zorder_promote_top__shift_zorder_loop
	mov byte ptr [di], dl

; Genopbyg Z-order opslagstabel (16 bitmask-kombinationer -> øverste konsol).
window_zorder_update_table:
	mov di, offset window_zorder_list
	mov al, [bx].XIOS_CCB.con_mask
	mov ah, 0
	mov cx, ZORDER_LIST_SIZE	; Antal z-order kombinationer (2 i XIOS1, 16 i XIOS4)

window_zorder_update_table__test_zorder_bit:
	test ah, al
	je window_zorder_update_table__next_zorder_entry
	mov byte ptr [di], dl

window_zorder_update_table__next_zorder_entry:
	inc ah
	inc di
	loop window_zorder_update_table__test_zorder_bit
	ret

window_calc_dimensions:			; Beregn vinduesstørrelse (bredde/højde i dx)
	mov al, [bx].XIOS_CCB.win_bottom
	sub al, [bx].XIOS_CCB.win_right
	cbw
	inc ax
	mov word ptr [bx].XIOS_CCB.rows, ax
	mov al, [bx].XIOS_CCB.win_top
	sub al, [bx].XIOS_CCB.win_left
	cbw
	inc ax
	mov word ptr [bx].XIOS_CCB.cols, ax
	ret

window_clamp_to_screen:			; Tjek vinduesgrænser mod skærmstørrelse
	mov dx, [bx].XIOS_CCB.view_offset
	mov al, byte ptr [bx].XIOS_CCB.scroll_bottom
	sub al, [bx].XIOS_CCB.rows
	cmp al, dh
	jae window_clamp_to_screen__clamp_cols
	mov dh, al

window_clamp_to_screen__clamp_cols:
	mov al, 50h
	sub al, [bx].XIOS_CCB.cols
	cmp al, dl
	jae window_clamp_to_screen__store_clamped_coords
	mov dl, al

window_clamp_to_screen__store_clamped_coords:
	mov word ptr [bx].XIOS_CCB.view_col, dx
	ret
IF NUM_VIR_CONS EQ 4
; Opdatér 80x24 clipping-kort (xios4_clip_map) for vindue BX's bitmaske (incl. ramme).
xios4_clip_setup:
	mov di, offset xios4_clip_map
	mov cx, CLIP_MAP_SIZE
	mov al, [bx].XIOS_CCB.con_mask
	not al
xios4_clip_setup__clear_plane_loop:
	and byte ptr es:[di], al
	inc di
	loop xios4_clip_setup__clear_plane_loop
	mov dx, word ptr [bx].XIOS_CCB.win_left
	cmp dh, 0
	jz xios4_clip_setup__check_win_left
	dec dh
xios4_clip_setup__check_win_left:
	cmp dl, 0
	jz xios4_clip_setup__check_win_bottom
	dec dl
xios4_clip_setup__check_win_bottom:
	mov cx, word ptr [bx].XIOS_CCB.win_top
	mov al, byte ptr [bx].XIOS_CCB.scroll_bottom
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
	mov al, [bx].XIOS_CCB.con_mask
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

; Slå CCB-adresse BX op for konsolindeks DL (0..3).
get_ccb_by_index:
	mov bl, dl
	xor bh, bh
	shl bx, 1
	mov bx, word ptr cs:[bx + xios_ccb_table]
	ret

; Beregn celle-offset (AX) og ord-offset (DI = 2*AX) for (DL=kol, DH=række) ved 80 tegn/linje.
crt_calc_screen_offset:
	mov al, 0B0h
	mul dh
	neg ax
	add ax, dx
	mov di, ax
	add di, di
	ret

; Slå øverste synlige konsolindeks op i window_zorder_list for bitmaske AL.
window_zorder_lookup:
	push bx
	mov bx, offset window_zorder_list
	xlat byte ptr [bx]
	pop bx
	ret

; Sov 1 RTM-tick uden at ødelægge registre.
rtm_delay_1_tick:
	push bx
	push cx
	push dx
	push si
	push di
	push es
	mov cl, RTM_SVC_SLEEP
	mov dx, 1
	mov bx, word ptr cs:[sysdat_rlr]
	mov es, [bx].PROC_DESC.uda
	call rtm_process_svc_call
	pop es
	pop di
	pop si
	pop dx
	pop cx
	pop bx
	ret
IF NUM_VIR_CONS EQ 4
; Kompilér synlige (ikke-overlappede) tekst-spans pr. konsol ud fra xios4_clip_map.
xios4_clip_calc_visible_spans:
	push bx
	mov si, offset xios_boot_banner
	mov byte ptr cs:[xios4_clip_calc_visible_spans__xios4_clip_v2], 3
xios4_clip_calc_visible_spans__console_loop:
	mov dl, byte ptr cs:[xios4_clip_calc_visible_spans__xios4_clip_v2]
	call get_ccb_by_index
	mov [bx].XIOS_CCB.span_list_ptr, si
	mov dx, word ptr [bx].XIOS_CCB.win_left
	mov cx, word ptr [bx].XIOS_CCB.rows
xios4_clip_calc_visible_spans__row_loop:
	mov word ptr cs:[xios4_clip_calc_visible_spans__xios4_clip_v1], 0FFFFh
	push bx
	push cx
	push dx
	mov bp, dx
	call crt_calc_screen_offset
	xchg ax, di
	add di, offset xios4_clip_map
	mov cx, word ptr [bx].XIOS_CCB.cols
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
	cmp dh, [bx].XIOS_CCB.win_bottom
	jna xios4_clip_calc_visible_spans__row_loop
	mov byte ptr [si], 0
	inc si
	dec byte ptr cs:[xios4_clip_calc_visible_spans__xios4_clip_v2]
	jns xios4_clip_calc_visible_spans__console_loop
	pop bx
	ret

xios4_clip_calc_visible_spans__xios4_clip_v1 dw 0
xios4_clip_calc_visible_spans__xios4_clip_v2 db 0
; Genberegn synlige spans, blank skjulte celler og gentegn alle vinduers rammer og indhold.
xios_clip_repaint_windows:
	call near ptr xios4_clip_calc_visible_spans
	push es
	mov si, offset xios4_clip_map
	mov es, word ptr cs:[xios_sysdat_segment_ptr]
	xor di, di
	mov cx, CLIP_MAP_SIZE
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
	db 00h, 00h, 00h		; ...
; 1-konsol stub for vindues-gentegning (no-op).
xios_clip_repaint_windows:
	ret
ENDIF

; Kopiér synlige spans fra CCB BX's virtuelle skærmbuffer til fysisk skærmram.
window_repaint_contents:
	test byte ptr cs:[xios4_window_clip_flag], 0FFh
	jne window_repaint_contents__repaint_ret
	call window_calc_tracking_offset
	shl dx, 1
	mov si, [bx].XIOS_CCB.span_list_ptr
	push ds
	push es
	mov ax, word ptr cs:[xios_sysdat_segment_ptr]
	mov ds, ax
	mov es, ax

window_repaint_contents__render_scanlines_loop:
	lods byte ptr cs:[si]		; load byte [cs:si] → al
	cbw
	xchg cx, ax
	jcxz window_repaint_contents__next_line_loop
	lods word ptr cs:[si]		; load word [cs:si] → ax
	xchg dx, ax
	call crt_calc_screen_offset
	sub dx, word ptr cs:[bx].XIOS_CCB.win_left
	add dx, word ptr cs:[bx].XIOS_CCB.view_col
	mov al, dh
	cbw
	shl ax, 1
	push si
	xchg si, ax
	mov si, word ptr cs:[bx + si]
	xor dh, dh
	shl dx, 1
	add si, dx
	test byte ptr cs:[bx].XIOS_CCB.flags, 4
	je window_repaint_contents__advance_scanline_block
	mov ax, 820h
	rep stosw
	jmp short window_repaint_contents__next_row_entry

window_repaint_contents__advance_scanline_block:
	test byte ptr cs:[bx].XIOS_CCB.flags, 2
	je window_repaint_contents__line_done
	cmp byte ptr cs:[xios_is_color_display], 0FFh
	jne window_repaint_contents__line_done

window_repaint_contents__render_next_block:
	lodsw
	and ah, 87h
	or ah, 8
	stosw
	loop window_repaint_contents__render_next_block
	jmp short window_repaint_contents__next_row_entry

window_repaint_contents__line_done:
	rep movsw

window_repaint_contents__next_row_entry:
	pop si
	jmp short window_repaint_contents__render_scanlines_loop

window_repaint_contents__next_line_loop:
	pop es
	pop ds

window_repaint_contents__repaint_ret:
	ret

; Tegn top-, bund-, venstre- og højre-ramme samt vinduestitel for CCB BX.
window_draw_borders:
	mov [bx].XIOS_CCB.link, 0FFFFh
	mov dx, word ptr [bx].XIOS_CCB.win_left
	mov cx, word ptr [bx].XIOS_CCB.cols
	dec dh
	js window_draw_borders__bottom_border
	mov byte ptr cs:[xios_char_mode_byte], 0ACh
	mov ax, 0CCBCh
	call window_draw_horiz_border

window_draw_borders__bottom_border:
	mov dh, [bx].XIOS_CCB.win_bottom
	inc dh
	cmp dh, byte ptr [bx].XIOS_CCB.scroll_bottom
	je window_draw_borders__left_border
	mov byte ptr cs:[xios_char_mode_byte], 0D0h
	mov ax, 0DAD5h
	call window_draw_horiz_border

window_draw_borders__left_border:
	mov dx, word ptr [bx].XIOS_CCB.win_left
	mov cx, word ptr [bx].XIOS_CCB.rows
	dec dl
	js window_draw_borders__right_border
	mov al, 0B5h
	call window_draw_vert_border

window_draw_borders__right_border:
	mov dl, [bx].XIOS_CCB.win_top
	inc dl
	cmp dl, 50h
	je window_draw_borders__borders_done
	mov al, 0CAh
	call window_draw_vert_border

window_draw_borders__borders_done:
	call window_draw_title
	ret

; Tegn vandret vinduesramme (top med konsolnr.+titel, eller bund) med clipping.
window_draw_horiz_border:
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

window_draw_horiz_border__draw_horiz_chars_loop:
	add dl, cl
	dec dl
	cmp byte ptr cs:[xios_char_mode_byte], 0ACh
	jne window_draw_horiz_border__right_corner
	push ax
	push cx
	mov ah, 8
	mov al, 20h
	call xios_clip_draw_char
	mov al, [bx].XIOS_CCB.con_idx
	add al, 30h
	call xios_clip_draw_char
	mov al, ':'
	call xios_clip_draw_char
	mov [bx].XIOS_CCB.link, si
	call window_draw_title
	mov al, 20h
	call xios_clip_draw_char
	pop cx
	pop ax
	sub cx, 0Ch
	jbe window_draw_horiz_border__title_left_corner

window_draw_horiz_border__right_corner:
	mov al, byte ptr cs:[xios_char_mode_byte]

window_draw_horiz_border__right_corner_draw:
	call xios_clip_draw_char
	loop window_draw_horiz_border__right_corner_draw

window_draw_horiz_border__title_left_corner:
	pop cx
	xchg al, ch
	cmp dl, 4Fh
	je window_draw_horiz_border__horiz_done
	call xios_clip_draw_char

window_draw_horiz_border__horiz_done:
	pop cx
	pop dx
	ret

; Tegn lodret vinduesramme (CL rækker) med clipping.
window_draw_vert_border:
	push cx
	push ax
	call crt_calc_screen_offset
	xchg si, ax
	pop ax
	mov ah, 8

window_draw_vert_border__draw_vert_chars_loop:
	call xios_clip_draw_char
	add di, 9Eh
	add si, 4Fh
	loop window_draw_vert_border__draw_vert_chars_loop
	pop cx
	ret

xios_char_mode_byte     db 0
; Skriv tegn+attribut AX ved skærmoffset SI/ES:DI hvis celle tilhører CCB BX i Z-orden.
xios_clip_draw_char:
IF NUM_VIR_CONS EQ 4
	push ax
	mov al, byte ptr cs:[si + xios4_clip_map]
	inc si
	call window_zorder_lookup
	cmp al, [bx].XIOS_CCB.con_idx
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
; Tegn 8-tegns vinduestitel fra aktuel proces' navn i SYSDAT-XIOS_CCB.
window_draw_title:
	mov es, word ptr cs:[xios_sysdat_segment_ptr]
	mov si, [bx].XIOS_CCB.dri_ccb_sysdat
	mov si, word ptr [si]
	test si, si
	je window_draw_title__title_done
	lea bp, [si].DRI_CCB_T.c_mimic
	mov si, [bx].XIOS_CCB.link
	cmp si, -1
	je window_draw_title__title_done
	mov di, si
	add di, di
	mov cx, 8
	mov ah, 8

window_draw_title__draw_title_chars_loop:
	xchg si, bp
	lodsb
	xchg si, bp
	call xios_clip_draw_char
	loop window_draw_title__draw_title_chars_loop

window_draw_title__title_done:
	ret

