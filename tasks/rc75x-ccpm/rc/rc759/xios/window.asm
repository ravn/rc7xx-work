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
	cmp cl, 3					; if (cl < 3) {
	jnc xios4_fn_19_auxist__send_char_msg
	mov cs:[xios4_vir_con_mode], cl			;   xios4_vir_con_mode = cl;
	cmp cl, 2					;   if (cl == 2) return;
	jz xios4_fn_19_auxist__exit
	mov cs:[kbd_con_dest], 5			;   kbd_con_dest = 5;

xios4_fn_19_auxist__send_char_msg:			; }
	mov al, dl
	cmp al, 4					; if (dl >= 4) return;
	jnc xios4_fn_19_auxist__exit
IF HAS_V31_EXT
	add al, 75h
ELSE
	add al, 70h					; al = 0x70 + dl (konsol-event)
ENDIF
	mov ah, 0FFh
	mov word ptr cs:[kbd_char_buffer], ax		; kbd_char_buffer = 0xFF00 | (0x70 + dl);
	mov dx, 5
	call rtm_set_flag				; rtm_set_flag(5);
	pushf
	call dword ptr cs:[sysdat_dispatcher]		; sysdat_dispatcher();

xios4_fn_19_auxist__exit:
	ret						; return;

; Opret eller flyt vindue for konsol DL til nye hjørnekoordinater (AX, CX).
ww_new_window:
	push ax
	call get_ccb_by_index				; slå vindues-CCB op for konsol
	call ccb_acquire_all_locks			; ccb_acquire_all_locks();
	mov ax, word ptr [bx].XIOS_CCB.win_left
	mov [bx].XIOS_CCB.last_top_left, ax		; ccb->last_top_left = ccb->(win_left, win_top);
	mov ax, word ptr [bx].XIOS_CCB.win_top
	mov [bx].XIOS_CCB.last_bot_right, ax		; ccb->last_bot_right = ccb->(win_right, win_bottom);
	mov word ptr [bx].XIOS_CCB.win_left, cx		; ccb->(win_left, win_top) = cx;
	pop cx
	mov word ptr [bx].XIOS_CCB.win_top, cx		; ccb->(win_right, win_bottom) = ax;
	push es
	push ds
	pop es
	call window_calc_dimensions			; beregn vinduesstørrelse
	call window_clamp_to_screen			; tjek vinduesgrænser
	call xios4_clip_setup				; genberegn klippekort
	pop es
	mov bx, cs:[xios4_cur_window_ptr]
	call crt_switch_active_window			; crt_switch_active_window(xios4_cur_window_ptr);
	ret						; return;

; Sæt markør-trackingmodus DH og visnings-offset CX for konsol DL og gentegn.
ww_cursor_view:
	call get_ccb_by_index				; ccb = get_ccb_by_index(dl);
	call ccb_acquire_lock				; ccb_acquire_lock(ccb);
	mov [bx].XIOS_CCB.tracking_mode, dh		; ccb->tracking_mode = dh;
	mov [bx].XIOS_CCB.view_offset, cx		; ccb->view_offset = cx;
	call window_clamp_to_screen			; window_clamp_to_screen(ccb);
	call window_repaint_contents			; window_repaint_contents(ccb);
	call crt_update_cursor_dispatch			; crt_update_cursor_dispatch(ccb);
	mov [bx].XIOS_CCB.active, 0			; ccb->active = 0; /* frigiv lås */
	ret						; return;

; Sæt linjeombrydning (wrap column CL) for konsol DL.
ww_wrap_column:
	call get_ccb_by_index				; ccb = get_ccb_by_index(dl);
	mov [bx].XIOS_CCB.wrap_col, cl			; ccb->wrap_col = cl;
	ret						; return;

; Skift konsol DL mellem fuldskærm og forrige vinduesstørrelse.
ww_full_window:
	push dx
	call get_ccb_by_index				; ccb = get_ccb_by_index(dl);
	mov cx, 0					; cx = (0, 0); /* fuldskærm top-venstre */
	mov ah, byte ptr [bx].XIOS_CCB.scroll_bottom
	dec ah
	mov al, 4Fh					; ax = (79, scroll_bottom - 1);
	cmp word ptr [bx].XIOS_CCB.win_left, cx		; if (top_left == (0,0) &&
	jnz ww_full_window__apply_window
	cmp word ptr [bx].XIOS_CCB.win_top, ax		;     bot_right == ax) {
	jnz ww_full_window__apply_window
	mov cx, [bx].XIOS_CCB.last_top_left		;   cx = ccb->last_top_left;
	mov ax, [bx].XIOS_CCB.last_bot_right		;   ax = ccb->last_bot_right; }

ww_full_window__apply_window:
	pop dx
	jmp near ptr ww_new_window			; return ww_new_window(dl, ax, cx);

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
	mov si, cs:[sysdat_rlr]
	mov es, [si].PROC_DESC.uda
	mov si, offset boot_msg_single_con_no_wm
	call con_puts					; con_puts(boot_msg_single_con_no_wm);
	mov si, cs:[sysdat_rlr]
	mov es, [si].PROC_DESC.uda
	mov [si].PROC_DESC.flag, 0			; rlr->flag = 0;
	mov cx, RTM_SVC_PROC_READY
	call rtm_process_svc_call			; rtm_process_svc_call(RTM_SVC_PROC_READY);
	pop dx
	pop cx
	pop es
	pop ds
	ret

ww_new_window:
	ret
ww_cursor_view:
	ret
ww_wrap_column:
	ret
ww_full_window:
	jmp near ptr ww_new_window
ww_switch_display:
	ret
ENDIF

; DRI XIOS fn (IO_SETBLANK / skærmstørrelse): returner AX=5001h.
io_setblank:
	mov ax, 5001h					; return 0x5001; /* 80 kol, 1 statuslinje */
	ret

; Test om koordinat (DL=kolonne, DH=række) ligger inden for vindue BX (CF=1 hvis inde).
window_check_point_inside:
	mov ax, word ptr [bx].XIOS_CCB.view_col		; al = view_col, ah = view_row
	cmp dl, al					; if (dl < view_col) return;
	jb window_check_point_inside__ret
	cmp dh, ah					; if (dh < view_row) return;
	jb window_check_point_inside__ret
	add al, [bx].XIOS_CCB.cols			; al = view_col + cols
	add ah, [bx].XIOS_CCB.rows			; ah = view_row + rows
	cmp dl, al					; if (dl >= view_col + cols) goto invert;
	jae window_check_point_inside__cmc
	cmp dh, ah					; CF = (dh < view_row + rows);

window_check_point_inside__cmc:
	cmc						; CF = !CF;
window_check_point_inside__ret:
	ret						; return;

; Opdatér CCB_FLG_CLIPPED i CCB BX ud fra om vinduet dækker hele 80x24.
window_update_clipped_flag:
	or byte ptr [bx].XIOS_CCB.flags, CCB_FLG_CLIPPED	; ccb->flags |= CCB_FLG_CLIPPED;
	cmp [bx].XIOS_CCB.rows, 18h			; if (ccb->rows < 24) return;
	jb window_update_clipped_flag__ret
	cmp [bx].XIOS_CCB.cols, 50h			; if (ccb->cols != 80) return;
	jne window_update_clipped_flag__ret
	xor byte ptr [bx].XIOS_CCB.flags, CCB_FLG_CLIPPED	; ccb->flags &= ~CCB_FLG_CLIPPED; /* fuld 80x24 */
window_update_clipped_flag__ret:
	ret						; return;

; Vent på aktiv-lås på CCB BX (spin med 1-tick RTM-sleep til CCB_ACTIVE er fri).
ccb_acquire_lock:
	mov al, 0FFh
	xchg [bx].XIOS_CCB.active, al			; while (xchg(ccb->active, 0xFF) != 0) {
	test al, al
	je ccb_acquire_lock__ret
	call rtm_delay_1_tick				;   rtm_delay_1_tick();
	jmp short ccb_acquire_lock			; }
ccb_acquire_lock__ret:
	ret						; return;

; Lås alle virtuelle konsollers CCB'er i rækkefølge.
ccb_acquire_all_locks:
	push bx
	push cx
	mov bx, offset ccb_console_0			; Konsol 0 CCB
	mov cx, NUM_VIR_CONS				; for (i = 0; i < NUM_VIR_CONS; i++) {

ccb_acquire_all_locks__lock_next:
	call ccb_acquire_lock				;   ccb_acquire_lock(ccb);
	add bx, CCB_SIZEOF				;   ccb++;
	loop ccb_acquire_all_locks__lock_next		; }
	pop cx
	pop bx
	ret						; return;

; Frigiv alle virtuelle konsollers CCB-låse.
ccb_release_all_locks:
	push bx
	push cx
	mov bx, offset ccb_console_0			; Konsol 0 CCB
	mov cx, NUM_VIR_CONS				; for (i = 0; i < NUM_VIR_CONS; i++) {

ccb_release_all_locks__unlock_next:
	mov [bx].XIOS_CCB.active, 0			;   ccb->active = 0;
	add bx, CCB_SIZEOF				;   ccb++;
	loop ccb_release_all_locks__unlock_next		; }
	pop cx
	pop bx
	ret						; return;

; Beregn scroll-/tracking-offset for vindue BX så markøren holdes synlig.
window_calc_tracking_offset:
	cmp [bx].XIOS_CCB.tracking_mode, 0		; if (ccb->tracking_mode != 0) {
	je window_calc_tracking_offset__store_tracking_offset
	mov ah, byte ptr [bx].XIOS_CCB.col		;   ah = cursor_row (col-felt i CCB)
	mov al, [bx].XIOS_CCB.mask_bit			;   al = view_row
	cmp al, ah					;   if (view_row > ah) goto update_row;
	ja window_calc_tracking_offset__calc_scroll_offset
	sub ah, [bx].XIOS_CCB.rows			;   ah -= ccb->rows;
	js window_calc_tracking_offset__store_tracking_offset	; if (ah < 0) goto calc_origin;
	cmp al, ah					;   if (view_row > ah) goto calc_origin;
	ja window_calc_tracking_offset__store_tracking_offset
	inc ah						;   ah++;

window_calc_tracking_offset__calc_scroll_offset:
	mov [bx].XIOS_CCB.mask_bit, ah			;   ccb->view_row = ah; }

window_calc_tracking_offset__store_tracking_offset:
	mov dx, word ptr [bx].XIOS_CCB.win_left
	call crt_calc_screen_offset			; ax = win_top * 80 + win_left;
	xchg dx, ax					; dx = screen_offset(win_left, win_top);
	mov al, 50h
	mul [bx].XIOS_CCB.mask_bit
	sub dx, ax					; dx -= ccb->view_row * 80;
	mov al, [bx].XIOS_CCB.view_col
	cbw
	sub dx, ax					; dx -= ccb->view_col;
	mov [bx].XIOS_CCB.vram_origin, dx		; ccb->vram_origin = dx;
	ret						; return;

; Flyt konsol DL øverst i Z-orden og genopbyg opslagstabellen window_zorder_list.
window_zorder_promote_top:
	mov di, offset xios4_vir_con_mode_p2
	mov cx, NUM_VIR_CONS
	mov al, dl
	repne scasb					; find dl i zorder[0..NUM_VIR_CONS-1]
	jcxz window_zorder_update_table			; if (!found || already_top) goto update;
	dec di

window_zorder_promote_top__shift_zorder_loop:		; while (cx--) {
	mov al, [di + 1]
	mov [di], al					;   zorder[i] = zorder[i + 1];
	inc di
	loop window_zorder_promote_top__shift_zorder_loop	; }
	mov [di], dl					; zorder[last] = dl;

; Genopbyg Z-order opslagstabel (16 bitmask-kombinationer -> øverste konsol).
window_zorder_update_table:
	mov di, offset window_zorder_list
	mov al, [bx].XIOS_CCB.con_mask			; al = ccb->con_mask;
	mov ah, 0
	mov cx, ZORDER_LIST_SIZE			; Antal z-order kombinationer (2 i XIOS1, 16 i XIOS4)

window_zorder_update_table__test_zorder_bit:		; for (ah = 0; ah < ZORDER_LIST_SIZE; ah++) {
	test ah, al					;   if (ah & al)
	je window_zorder_update_table__next_zorder_entry
	mov [di], dl					;     window_zorder_list[ah] = dl;

window_zorder_update_table__next_zorder_entry:
	inc ah
	inc di
	loop window_zorder_update_table__test_zorder_bit	; }
	ret						; return;

window_calc_dimensions:					; Beregn vinduesstørrelse (bredde/højde i dx)
	mov al, [bx].XIOS_CCB.win_bottom
	sub al, [bx].XIOS_CCB.win_right
	cbw
	inc ax
	mov word ptr [bx].XIOS_CCB.rows, ax		; ccb->rows = (win_bottom - win_top) + 1;
	mov al, [bx].XIOS_CCB.win_top
	sub al, [bx].XIOS_CCB.win_left
	cbw
	inc ax
	mov word ptr [bx].XIOS_CCB.cols, ax		; ccb->cols = (win_right - win_left) + 1;
	ret						; return;

window_clamp_to_screen:					; Tjek vinduesgrænser mod skærmstørrelse
	mov dx, [bx].XIOS_CCB.view_offset		; dx = ccb->view_offset; /* (col, row) */
	mov al, byte ptr [bx].XIOS_CCB.scroll_bottom
	sub al, [bx].XIOS_CCB.rows			; al = scroll_bottom - ccb->rows;
	cmp al, dh					; if (dh > al) dh = al;
	jae window_clamp_to_screen__clamp_cols
	mov dh, al

window_clamp_to_screen__clamp_cols:
	mov al, 50h
	sub al, [bx].XIOS_CCB.cols			; al = 80 - ccb->cols;
	cmp al, dl					; if (dl > al) dl = al;
	jae window_clamp_to_screen__store_clamped_coords
	mov dl, al

window_clamp_to_screen__store_clamped_coords:
	mov word ptr [bx].XIOS_CCB.view_col, dx		; ccb->(view_col, view_row) = dx;
	ret						; return;
IF NUM_VIR_CONS EQ 4
; Opdatér 80x24 clipping-kort (xios4_clip_map) for vindue BX's bitmaske (incl. ramme).
xios4_clip_setup:
	mov di, offset xios4_clip_map
	mov cx, CLIP_MAP_SIZE
	mov al, [bx].XIOS_CCB.con_mask
	not al
xios4_clip_setup__clear_plane_loop:
	and es:[di], al					; for (i=0..1919) clip_map[i] &= ~con_mask;
	inc di
	loop xios4_clip_setup__clear_plane_loop
	mov dx, word ptr [bx].XIOS_CCB.win_left		; dl = left, dh = top
	cmp dh, 0					; if (top > 0) top--;  /* inkl. topramme */
	jz xios4_clip_setup__check_win_left
	dec dh
xios4_clip_setup__check_win_left:
	cmp dl, 0					; if (left > 0) left--; /* inkl. venstreramme */
	jz xios4_clip_setup__check_win_bottom
	dec dl
xios4_clip_setup__check_win_bottom:
	mov cx, word ptr [bx].XIOS_CCB.win_top		; cl = right, ch = bottom
	mov al, byte ptr [bx].XIOS_CCB.scroll_bottom
	dec al
	cmp ch, al					; if (bottom < scroll_bottom-1) bottom++;
	jz xios4_clip_setup__check_win_right
	inc ch
xios4_clip_setup__check_win_right:
	cmp cl, 4Fh					; if (right < 79) right++;
	jz xios4_clip_setup__calc_plane_rect
	inc cl
xios4_clip_setup__calc_plane_rect:
	call crt_calc_screen_offset
	xchg ax, di
	add di, offset xios4_clip_map			; di = &clip_map[top*80 + left]
	sub cx, dx
	add cx, 101h					; cl = width, ch = height
	mov al, [bx].XIOS_CCB.con_mask
xios4_clip_setup__rect_row_loop:			; for (r = 0; r < height; r++) {
	push di
	push cx
xios4_clip_setup__rect_col_loop:			;   for (c = 0; c < width; c++)
	or [di], al					;     clip_map[r*80 + c] |= con_mask;
	inc di
	dec cl
	jnz xios4_clip_setup__rect_col_loop
	pop cx
	pop di
	add di, 50h					;   næste skærmlinje (+80)
	dec ch
	jnz xios4_clip_setup__rect_row_loop		; }
	ret
ELSE
	ret
ENDIF

; Slå CCB-adresse BX op for konsolindeks DL (0..3).
get_ccb_by_index:
	mov bl, dl
	xor bh, bh
	shl bx, 1
	mov bx, word ptr cs:[bx + xios_ccb_table]	; return xios_ccb_table[dl];
	ret

; Beregn celle-offset (AX) og ord-offset (DI = 2*AX) for (DL=kol, DH=række) ved 80 tegn/linje.
crt_calc_screen_offset:
	mov al, 0B0h					; 0xB0 = 176 = 256 - 80
	mul dh
	neg ax						; ax = (80 - 256) * dh
	add ax, dx					; ax = 80 * dh + dl (da dx = 256*dh + dl)
	mov di, ax
	add di, di					; di = ax * 2; /* byte-offset i VRAM */
	ret

; Slå øverste synlige konsolindeks op i window_zorder_list for bitmaske AL.
window_zorder_lookup:
	push bx
	mov bx, offset window_zorder_list
	xlat byte ptr [bx]				; al = window_zorder_list[al];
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
	mov bx, cs:[sysdat_rlr]
	mov es, [bx].PROC_DESC.uda
	call rtm_process_svc_call			; rtm_process_svc_call(RTM_SVC_SLEEP, 1);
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
IF HAS_V31_EXT
	mov si, offset xios_boot_banner + 0C8h
ELSE
	mov si, offset xios_boot_banner			; si = span-buffer (genbruges efter boot)
ENDIF
	mov cs:[xios4_clip_calc_visible_spans__xios4_clip_v2], 3	; con = 3
xios4_clip_calc_visible_spans__console_loop:		; for (con = 3; con >= 0; con--) {
	mov dl, cs:[xios4_clip_calc_visible_spans__xios4_clip_v2]
	call get_ccb_by_index
	mov [bx].XIOS_CCB.span_list_ptr, si		;   ccb[con].span_list_ptr = si
	mov dx, word ptr [bx].XIOS_CCB.win_left
	mov cx, word ptr [bx].XIOS_CCB.rows
xios4_clip_calc_visible_spans__row_loop:		;   for (dh = win_top .. win_bottom) {
	mov cs:[xios4_clip_calc_visible_spans__xios4_clip_v1], 0FFFFh	; prev_end = -1
	push bx
	push cx
	push dx
	mov bp, dx
	call crt_calc_screen_offset
	xchg ax, di
	add di, offset xios4_clip_map
	mov cx, word ptr [bx].XIOS_CCB.cols
xios4_clip_calc_visible_spans__col_scan_loop:		;     while (cx > 0) { /* find ens run */
	mov al, es:[di]
	mov dx, di
	repe scasb
	jz xios4_clip_calc_visible_spans__check_zorder_match
	dec di
	inc cx
xios4_clip_calc_visible_spans__check_zorder_match:
	mov bx, di
	sub bx, dx					;       bx = run_len
	call window_zorder_lookup
	cmp al, cs:[xios4_clip_calc_visible_spans__xios4_clip_v2]	; if (top_con(al) == con) {
	jnz xios4_clip_calc_visible_spans__next_span
	cmp dx, cs:[xios4_clip_calc_visible_spans__xios4_clip_v1]	;   if (dx == prev_end) merge;
	jz xios4_clip_calc_visible_spans__accum_run_length
	mov [si], bl					;         *si++ = run_len;
	inc si
	mov [si], bp					;         *(word*)si++ = (col, row);
	inc si
	inc si
	jmp short xios4_clip_calc_visible_spans__store_run_length

xios4_clip_calc_visible_spans__accum_run_length:
	add [si - 3], bl				;         prev_span.len += run_len;
xios4_clip_calc_visible_spans__store_run_length:
	add dx, bx
	mov cs:[xios4_clip_calc_visible_spans__xios4_clip_v1], dx	;   prev_end = dx + run_len; }
xios4_clip_calc_visible_spans__next_span:
	add bp, bx					;       col += run_len;
	test cx, cx
	jnz xios4_clip_calc_visible_spans__col_scan_loop	;     }
	pop dx
	pop cx
	pop bx
	inc dh
	cmp dh, [bx].XIOS_CCB.win_bottom
	jna xios4_clip_calc_visible_spans__row_loop	;   }
	mov byte ptr [si], 0				;   *si++ = 0; /* slutmarkør */
	inc si
	dec cs:[xios4_clip_calc_visible_spans__xios4_clip_v2]
	jns xios4_clip_calc_visible_spans__console_loop	; }
	pop bx
	ret

xios4_clip_calc_visible_spans__xios4_clip_v1 dw 0
xios4_clip_calc_visible_spans__xios4_clip_v2 db 0
; Genberegn synlige spans, blank skjulte celler og gentegn alle vinduers rammer og indhold.
xios_clip_repaint_windows:
	call near ptr xios4_clip_calc_visible_spans	; xios4_clip_calc_visible_spans();
	push es
	mov si, offset xios4_clip_map
	mov es, cs:[xios_sysdat_segment_ptr]		; es:di = fysisk VRAM
	xor di, di
	mov cx, CLIP_MAP_SIZE				; for (i = 0; i < 1920; i++) {
	mov ax, 820h					;   blank = 0x0820;
	mov dl, 0Fh					;   4-konsol bitmaske
xios_clip_repaint_windows__blank_hidden_cells_loop:
	test [si], dl					;   if ((clip_map[i] & 0x0F) == 0)
	jnz xios_clip_repaint_windows__advance_cell
	mov es:[di], ax					;     vram[i] = 0x0820;
xios_clip_repaint_windows__advance_cell:
	inc di
	inc di
	inc si
	loop xios_clip_repaint_windows__blank_hidden_cells_loop	; }
	mov si, offset xios4_vir_con_mode + 2		; Z-orden array (bund -> top)
	mov cx, NUM_VIR_CONS				; for (i = 0; i < NUM_VIR_CONS; i++) {
xios_clip_repaint_windows__redraw_consoles_loop:
	push si
	push cx
	mov dl, [si]
	call get_ccb_by_index				;   ccb = get_ccb_by_index(zorder[i]);
	call window_draw_borders			;   window_draw_borders(ccb);
	call window_repaint_contents			;   window_repaint_contents(ccb);
	pop cx
	pop si
	inc si
	loop xios_clip_repaint_windows__redraw_consoles_loop	; }
	pop es
	ret						; return;
ELSE
	ret
	db 00h, 00h, 00h				; ...
; 1-konsol stub for vindues-gentegning (no-op).
xios_clip_repaint_windows:
	ret
ENDIF

; Kopiér synlige spans fra CCB BX's virtuelle skærmbuffer til fysisk skærmram.
window_repaint_contents:
	test cs:[xios4_window_clip_flag], 0FFh		; if (xios4_window_clip_flag != 0) return;
	jne window_repaint_contents__repaint_ret
	call window_calc_tracking_offset
	shl dx, 1
	mov si, [bx].XIOS_CCB.span_list_ptr		; si = bx->span_list_ptr
	push ds
	push es
	mov ax, cs:[xios_sysdat_segment_ptr]		; ds = es = skærmbuffer-segment
	mov ds, ax
	mov es, ax

window_repaint_contents__render_scanlines_loop:
	lods byte ptr cs:[si]				; cx = *si++; if (cx == 0) break;
	cbw
	xchg cx, ax
	jcxz window_repaint_contents__next_line_loop
	lods word ptr cs:[si]				; dx = *(word*)si++; /* (col, row) */
	xchg dx, ax
	call crt_calc_screen_offset			; di = fysisk VRAM-offset
	sub dx, word ptr cs:[bx].XIOS_CCB.win_left	; dx = rel_col, dh = rel_row
	add dx, word ptr cs:[bx].XIOS_CCB.view_col
	mov al, dh
	cbw
	shl ax, 1
	push si
	xchg si, ax
	mov si, cs:[bx + si]				; si = line_table[rel_row]
	xor dh, dh
	shl dx, 1
	add si, dx					; si += (rel_col + view_col) * 2
	test byte ptr cs:[bx].XIOS_CCB.flags, 4		; if (flags & 4) /* blank */
	je window_repaint_contents__advance_scanline_block
	mov ax, 820h
	rep stosw					;   rep stosw(0x0820, cx);
	jmp short window_repaint_contents__next_row_entry

window_repaint_contents__advance_scanline_block:
	test byte ptr cs:[bx].XIOS_CCB.flags, 2		; else if ((flags & 2) && color)
	je window_repaint_contents__line_done
	cmp cs:[xios_is_color_display], 0FFh
	jne window_repaint_contents__line_done

window_repaint_contents__render_next_block:		;   while (cx--) {
	lodsw
	and ah, 87h					;     dæmp baggrundsfarve
	or ah, 8
	stosw
	loop window_repaint_contents__render_next_block	;   }
	jmp short window_repaint_contents__next_row_entry

window_repaint_contents__line_done:
	rep movsw					; else rep movsw(di, si, cx);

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
	mov [bx].XIOS_CCB.link, 0FFFFh			; bx->link = 0xFFFF
	mov dx, word ptr [bx].XIOS_CCB.win_left
	mov cx, word ptr [bx].XIOS_CCB.cols
	dec dh						; if (win_top > 0)
	js window_draw_borders__bottom_border
	mov cs:[xios_char_mode_byte], 0ACh
	mov ax, 0CCBCh
	call window_draw_horiz_border			;   tegn topramme (row = win_top - 1)

window_draw_borders__bottom_border:
	mov dh, [bx].XIOS_CCB.win_bottom
	inc dh
	cmp dh, byte ptr [bx].XIOS_CCB.scroll_bottom	; if (win_bottom + 1 != scroll_bottom)
	je window_draw_borders__left_border
	mov cs:[xios_char_mode_byte], 0D0h
	mov ax, 0DAD5h
	call window_draw_horiz_border			;   tegn bundramme (row = win_bottom + 1)

window_draw_borders__left_border:
	mov dx, word ptr [bx].XIOS_CCB.win_left
	mov cx, word ptr [bx].XIOS_CCB.rows
	dec dl						; if (win_left > 0)
	js window_draw_borders__right_border
	mov al, 0B5h
	call window_draw_vert_border			;   tegn venstreramme (col = win_left - 1)

window_draw_borders__right_border:
	mov dl, [bx].XIOS_CCB.win_top
	inc dl
	cmp dl, 50h					; if (win_right + 1 != 80)
	je window_draw_borders__borders_done
	mov al, 0CAh
	call window_draw_vert_border			;   tegn højreramme (col = win_right + 1)

window_draw_borders__borders_done:
	call window_draw_title
	ret

; Tegn vandret vinduesramme (top med konsolnr.+titel, eller bund) med clipping.
window_draw_horiz_border:
	push dx
	push cx
	push ax
	call crt_calc_screen_offset			; si = screen_offset(dl, dh); di = si*2;
	xchg si, ax
	pop ax
	push ax
	mov ah, 8
	cmp dl, 0					; if (col > 0) { /* venstre hjørne */
	je window_draw_horiz_border__draw_horiz_chars_loop
	dec di
	dec di
	dec si
	call xios_clip_draw_char			;   xios_clip_draw_char(si - 1, al); }

window_draw_horiz_border__draw_horiz_chars_loop:
	add dl, cl
	dec dl						; dl = right_col
	cmp cs:[xios_char_mode_byte], 0ACh		; if (top_border) { /* " <con>:<title> " */
	jne window_draw_horiz_border__right_corner
	push ax
	push cx
IF HAS_V31_EXT
	mov ah, byte ptr cs:[vmenu_statline_attr]
ELSE
	mov ah, 8
ENDIF
	mov al, 20h
	call xios_clip_draw_char			;   draw(' ');
	mov al, [bx].XIOS_CCB.con_idx
	add al, 30h
	call xios_clip_draw_char			;   draw('0' + ccb->con_idx);
	mov al, ':'
	call xios_clip_draw_char			;   draw(':');
	mov [bx].XIOS_CCB.link, si			;   ccb->link = si; /* titel-position */
	call window_draw_title				;   window_draw_title(ccb);
	mov al, 20h
	call xios_clip_draw_char			;   draw(' ');
	pop cx
	pop ax
	sub cx, 0Ch					;   cx -= 12; /* plads brugt af titel */
	jbe window_draw_horiz_border__title_left_corner	;   if (cx <= 0) goto right_corner; }

window_draw_horiz_border__right_corner:
	mov al, cs:[xios_char_mode_byte]		; al = border_char;

window_draw_horiz_border__right_corner_draw:
	call xios_clip_draw_char			; while (cx--) draw(border_char);
	loop window_draw_horiz_border__right_corner_draw

window_draw_horiz_border__title_left_corner:
	pop cx
	xchg al, ch					; al = right_corner_char;
	cmp dl, 4Fh					; if (right_col != 79)
	je window_draw_horiz_border__horiz_done
	call xios_clip_draw_char			;   draw(right_corner_char);

window_draw_horiz_border__horiz_done:
	pop cx
	pop dx
	ret						; return;

; Tegn lodret vinduesramme (CL rækker) med clipping.
window_draw_vert_border:
	push cx
	push ax
	call crt_calc_screen_offset			; si = screen_offset(dl, dh); di = si*2;
	xchg si, ax
	pop ax
	mov ah, 8

window_draw_vert_border__draw_vert_chars_loop:		; for (r = 0; r < cx; r++) {
	call xios_clip_draw_char			;   xios_clip_draw_char(si, al);
	add di, 9Eh					;   di += 160 - 2; /* næste række */
	add si, 4Fh					;   si += 80 - 1;
	loop window_draw_vert_border__draw_vert_chars_loop	; }
	pop cx
	ret						; return;

xios_char_mode_byte     db 0
; Skriv tegn+attribut AX ved skærmoffset SI/ES:DI hvis celle tilhører CCB BX i Z-orden.
xios_clip_draw_char:
IF NUM_VIR_CONS EQ 4
	push ax
	mov al, cs:[si + xios4_clip_map]		; al = xios4_clip_map[si++];
	inc si
	call window_zorder_lookup			; top_con = window_zorder_lookup(al);
	cmp al, [bx].XIOS_CCB.con_idx			; if (top_con == ccb->con_idx)
	pop ax
	jnz xios_clip_draw_char__skip_char
	stosw						;   *di++ = ax;
	ret						; else

xios_clip_draw_char__skip_char:
	inc di						;   di += 2;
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
	mov es, cs:[xios_sysdat_segment_ptr]
	mov si, [bx].XIOS_CCB.dri_ccb_sysdat
	mov si, [si]					; dri_ccb = *ccb->dri_ccb_sysdat;
	test si, si					; if (!dri_ccb) return;
	je window_draw_title__title_done
	lea bp, [si].DRI_CCB_T.c_mimic			; bp = dri_ccb->c_mimic; /* 8-tegns navn */
	mov si, [bx].XIOS_CCB.link
	cmp si, -1					; if (ccb->link == -1) return;
	je window_draw_title__title_done
	mov di, si
	add di, di					; di = ccb->link * 2;
	mov cx, 8					; for (i = 0; i < 8; i++) {
IF HAS_V31_EXT
	mov ah, byte ptr cs:[vmenu_statline_attr]
ELSE
	mov ah, 8
ENDIF

window_draw_title__draw_title_chars_loop:
	xchg si, bp
	lodsb						;   al = *bp++;
	xchg si, bp
	call xios_clip_draw_char			;   xios_clip_draw_char(si, al);
	loop window_draw_title__draw_title_chars_loop	; }

window_draw_title__title_done:
	ret						; return;

