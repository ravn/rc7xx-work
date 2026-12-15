; =============================================================================
; RC759 Piccoline XIOS — Modul MOUSE: Optisk mus, Skærmblanking, Palet, XIOS CCB & Tastaturtabeller
; =============================================================================

; =============================================================================
; Sektion 4B: Fælles Mus- og CRT-driver (CS:2980..2BD0 / CS:2B43..2D93)
; Optisk mus (INT 28H Func 30): Piccoline Programmer's Guide v2, Appendix A (p. 205)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=215
; Intel 82730 Text Coprocessor: 1987 Intel Microprocessor and Peripheral Handbook Vol. 2, kap. 7 p. 7-34
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf
; =============================================================================
; INT 28H Function 30 — Optical mouse driver interface (Manual p. 205)
; CL=1: Initialisér mus; CL=2: Deinitialiser; CL=3: Status
;   CL=3 retur: AL=0 intet / AL=1 knap (AH=tegn) / AL=2 bevæget (BX=Δx, CX=Δy)
int28_fn_30_mouse:
	cmp cl, 4					; if (cl >= 4)
	jb int28_fn_30_mouse__mouse_service_loop
	xor al, al					;   return 0;
	ret

int28_fn_30_mouse__mouse_service_loop:
	mov bl, cl
	xor bh, bh
	shl bx, 1
	jmp word ptr cs:[bx + mouse_jump_table]		; return mouse_jump_table[cl]();

mouse_jump_table:
	dw mouse_fn_reset
	dw mouse_fn_init
	dw mouse_fn_nop
	dw mouse_fn_read
mouse_counter           db 05h				; 5-byte pakke-protokol tæller: starter ved 5, nul = pakke komplet
mouse_pos_x             dw 0000h			; Akkumuleret muspositionsforskydning X (nulstilles ved læsning)
mouse_delta_x           dw 0000h			; Delta X siden sidst (rå bevægelses-tæller)
mouse_delta_y           dw 0000h			; Delta Y siden sidst (rå bevægelses-tæller)
mouse_state             dw 0000h			; Museknap-status (bit 0=venstre, bit 1=højre)
mouse_step_x            dw 0000h			; Musetrinstørrelse X (skalering)
mouse_step_y            dw 0000h			; Musetrinstørrelse Y (skalering)
; Mus underfunktion 0 (reset): returner AL=0FFh.
mouse_fn_reset:
	mov al, 0FFh					; return 0xFF;
	ret

; Mus underfunktion (no-op).
mouse_fn_nop:
	ret

; Mus underfunktion (init): nulstil 5-byte pakketæller og læs/nulstil delta.
mouse_fn_init:
	mov cs:[mouse_counter], 5			; mouse_counter = 5;
; Læs og nulstil akkumuleret musestatus/delta atomisk (AX=knapper, BX=dX, CX=dY).
mouse_fn_read:
	pushf
	cli						; /* atomisk læsning */
	xor ax, ax
	xor bx, bx
	xor cx, cx
	xchg cs:[mouse_pos_x], ax			; ax = swap(mouse_pos_x, 0);
	xchg cs:[mouse_delta_x], bx			; bx = swap(mouse_delta_x, 0);
	xchg cs:[mouse_delta_y], cx			; cx = swap(mouse_delta_y, 0);
	popf
	ret						; return (ax, bx, cx);

; Dekod én modtaget seriel musepakke-byte i AL (5-byte Microsoft/Mouse Systems-protokol).
mouse_process_packet_byte:
	mov ah, al
	cmp cs:[mouse_counter], 5			; if (mouse_counter == 5) { /* header-byte */
	jne mouse_process_packet_byte__mouse_delta_loop
	and ah, 0F8h
	cmp ah, 80h					;   if ((al & 0xF8) != 0x80) return;
	jne mouse_process_packet_byte__ignore_mouse_packet
	not al
	and al, 7					;   buttons = (~al) & 7;
	jne mouse_process_packet_byte__check_mouse_active
	mov cs:[mouse_state], 2				;   if (buttons == 0) mouse_state = 2;
	jmp short mouse_process_packet_byte__store_mouse_state

mouse_process_packet_byte__check_mouse_active:
	cmp cs:[mouse_state], 1				;   else if (mouse_state != 1) {
	je mouse_process_packet_byte__ignore_mouse_packet
	mov ah, 20h					;     ah = ' ' (L), '!' (M), eller '"' (R)
	test al, 4
	jne mouse_process_packet_byte__set_mouse_motion
	inc ah
	test al, 2
	jne mouse_process_packet_byte__set_mouse_motion
	inc ah

mouse_process_packet_byte__set_mouse_motion:
	mov al, 1
	mov cs:[mouse_state], ax			;     mouse_state = (1, button_char); }

mouse_process_packet_byte__store_mouse_state:
	dec cs:[mouse_counter]				;   mouse_counter--;

mouse_process_packet_byte__ignore_mouse_packet:
	ret						;   return; }

mouse_process_packet_byte__mouse_delta_loop:
	mov ah, al					; /* byte 4..1: delta-værdier */
	and ah, 0F8h
	cmp ah, 80h					; if ((al & 0xF8) == 0x80) goto resync;
	je mouse_process_packet_byte__mouse_ret
	cbw						; ax = (int16_t)(int8_t)al;
	mov bl, cs:[mouse_counter]
	dec bl						; switch (mouse_counter) {
	je mouse_process_packet_byte__mouse_motion_event	; case 1: dy2 -> flush
	dec bl
	je mouse_process_packet_byte__mouse_delta_y_accum	; case 2: dx2 -> step_x += ax
	dec bl
	je mouse_process_packet_byte__mouse_delta_y_calc	; case 3: dy1 -> step_y = ax
	mov cs:[mouse_step_x], ax			; case 4: dx1 -> step_x = ax
	jmp short mouse_process_packet_byte__store_mouse_state

mouse_process_packet_byte__mouse_delta_y_calc:
	mov cs:[mouse_step_y], ax			; mouse_step_y = ax; break;
	jmp short mouse_process_packet_byte__store_mouse_state

mouse_process_packet_byte__mouse_delta_y_accum:
	add cs:[mouse_step_x], ax			; mouse_step_x += ax; break;
	jmp short mouse_process_packet_byte__store_mouse_state

mouse_process_packet_byte__mouse_motion_event:
	add ax, cs:[mouse_step_y]			; delta_y += step_y + dy2
	add cs:[mouse_delta_y], ax
	mov ax, cs:[mouse_step_x]
	add cs:[mouse_delta_x], ax			; delta_x += step_x
	mov ax, cs:[mouse_state]
	mov cs:[mouse_pos_x], ax			; mouse_pos_x = mouse_state;
	mov cs:[mouse_counter], 5			; mouse_counter = 5; }
	ret

mouse_process_packet_byte__mouse_ret:
	mov cs:[mouse_counter], 5			; resync: mouse_counter = 5;
	jmp near ptr mouse_process_packet_byte		; goto mouse_process_packet_byte;

; -----------------------------------------------------------------------------
; Skærmblanking (Screen Saver) Inaktivitetskontrol & Genopretning
; Reference: Piccoline Programmer's Guide v2, §4.3 Skærmtrimning (p. 50-54)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=60
; -----------------------------------------------------------------------------
; Periodisk 1-sekunds tjek for skærmblanking; slukker skærm ved timeout.
crt_check_screen_blank_tick:
	mov bx, cs:[xios4_cur_window_ptr]		; ccb = xios4_cur_window_ptr;
	cmp [bx].XIOS_CCB.blank_timeout, 0		; if (ccb->blank_timeout == 0) return;
	je crt_check_screen_blank_tick__ret
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (ccb->flags & CCB_FLG_WINDOW) return;
	jne crt_check_screen_blank_tick__ret
	cmp cs:[crt_is_blanked_flag], 0FFh		; if (crt_is_blanked_flag == 0xFF) return;
	je crt_check_screen_blank_tick__ret
	dec cs:[crt_blank_countdown]			; if (--crt_blank_countdown != 0) return;
	jne crt_check_screen_blank_tick__ret
	mov cs:[crt_is_blanked_flag], 0FFh		; crt_is_blanked_flag = 0xFF;
	call crt_swap_active_line_buffers		; crt_swap_active_line_buffers();
	mov ax, offset crt_dma_line_table_entry
	call crt_dma_make_phys_desc			; crt_dma_make_phys_desc(&crt_dma_line_table_entry);
	xor byte ptr cs:[crt_line_buf_toggle], 80h	; crt_line_buf_toggle ^= 0x80;
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh	; crt_cursor_col_cache = 0xFFFF;
	mov [bx].XIOS_CCB.esc_handler, offset crt_esc_dispatch_reset	; ccb->esc_handler = crt_esc_dispatch_reset;
crt_check_screen_blank_tick__ret:
	ret

; Genopret skærm efter skærmblanking og nulstil inaktivitetsnedtæller.
crt_unblank_screen:
	push bx
	mov bx, cs:[xios4_cur_window_ptr]		; ccb = xios4_cur_window_ptr;
	cmp [bx].XIOS_CCB.blank_timeout, 0		; if (ccb->blank_timeout == 0) return;
	jne crt_unblank_screen__reset_countdown
	pop bx
	ret

crt_unblank_screen__reset_countdown:
	mov bx, cs:[crt_blank_timeout_sec]
	mov cs:[crt_blank_countdown], bx		; crt_blank_countdown = crt_blank_timeout_sec;
	push dx
	xor byte ptr cs:[crt_line_buf_toggle], 80h	; crt_line_buf_toggle ^= 0x80;
	mov bx, cs:[xios4_cur_window_ptr]
	call crt_update_cursor_dispatch			; crt_update_cursor_dispatch(xios4_cur_window_ptr);
	pop dx
	pop bx
	mov cs:[crt_is_blanked_flag], 0			; crt_is_blanked_flag = 0;
	ret

crt_blank_timeout_sec   dw 0384h			; Standard: 15 minutter (900 sekunder / 0x0384)
crt_blank_countdown     dw 0384h			; Løbende nedtæller i sekunder
crt_is_blanked_flag     db 00h				; 0xFF hvis skærmen er blanked/slukket

; Send 82730 Channel Attention (CA) med status=1 og afvent fuldført kommando.
xios_crt_trigger_ca:
	mov al, 1
	mov word ptr cs:[crt_82730_cb_status], ax	; crt_82730_cb_status = (ah, 1);

crt_post_cmd_wait:
	mov dx, PORT_CRT_CA
	out dx, al					; outb(PORT_CRT_CA, al);

crt_post_cmd_wait__cmd_ready:
	cmp cs:[crt_82730_cb_status], al		; while (crt_82730_cb_status == al) ;
	je crt_post_cmd_wait__cmd_ready
	mov word ptr cs:[crt_82730_cb_status], 900h	; crt_82730_cb_status = 0x0900;
	ret
	mov dx, cs:[xios_sysdat_segment_ptr]		; dx = xios_sysdat_segment_ptr;
	jmp short crt_dma_store_phys_desc		; goto crt_dma_store_phys_desc;

; Omregn CS:AX til 20-bit fysisk DMA-adresse og gem 32-bit descriptor ved ES:DI.
crt_dma_make_phys_desc:
	mov dx, cs					; dx = CS;

crt_dma_store_phys_desc:
	cld
	call crt_calc_20bit_phys_addr			; (cx, ax) = phys20(dx, ax);
	mov dx, cs
	mov es, dx
	stosw						; *es:di++ = ax; /* low 16 bit */
	mov ax, cx
	stosw						; *es:di++ = cx; /* high 4 bit */
	ret

; Beregn 20-bit fysisk adresse af DX:AX -> CX (high nibble) + AX (low 16 bit).
crt_calc_20bit_phys_addr:
	mov cl, 4
	rol dx, cl					; dx = rol16(dx, 4);
	mov cx, dx
	and cx, word ptr 0Fh				; cx = (seg >> 12) & 0x0F;
	and dl, 0F0h					; dx = (seg << 4) & 0xFFF0;
	add ax, dx					; ax += dx;
	adc cx, 0					; cx += carry;
	ret

; Initialiser standardfarve-/monokrompalet i CCB BX.
palette_init_default_colors:
	cmp cs:[xios_is_color_display], 0FFh		; if (xios_is_color_display == 0xFF)
	je palette_init_default_colors__mono_palette_done	; goto mono_palette_done;
	push es
	push ds
	pop es
	lea di, [bx].XIOS_CCB.palette
	mov si, offset mouse_cursor_char_table
	mov cx, 10h
	mov [bx].XIOS_CCB.palette_size, cx		; ccb->palette_size = 16;
	rep movsb					; memcpy(ccb->palette, mouse_cursor_char_table, 16);
	pop es
	ret

palette_init_default_colors__mono_palette_done:
	mov al, cs:[xios_default_fg_color]
	mov ah, cs:[xios_default_bg_color]
	mov word ptr [bx].XIOS_CCB.palette, ax		; ccb->palette[0..1] = {fg, bg};
	mov [bx].XIOS_CCB.palette_size, 2		; ccb->palette_size = 2;
	ret

mouse_cursor_char_table:				; 32 bytes IRGB-palet-opslagstabel til mus-cursor overlay
	; Første 16 bytes (CCB_PALETTE): 4×4 kombinations-matrix for 2-bit palet-indeks
	; Hvert byte = packed (hi_nibble | lo_nibble) IRGB-paletværdi
	db 48h, 40h, 00h, 04h, 08h, 0Ch, 44h, 4Ch, 80h, 84h, 88h, 8Ch, 0C0h, 0C4h, 0C8h, 0CCh
	; Anden 16 bytes: overlay-palet for baggrundsblanding ved cursor-display
IF XIOS_VER GE 230
	db 0Ch, 0C0h, 00h, 0Ch, 0Ch, 0Ch, 0CCh, 0Ch, 0C0h, 0C0h, 0CCh, 0Ch, 0C0h, 0C0h, 0C0h, 0CCh
ELSE
	db 0Ch, 0C0h, 00h, 0Ch, 0Ch, 0Ch, 0CCh, 0Ch, 0C0h, 00Ch, 0CCh, 0Ch, 0C0h, 00Ch, 00Ch, 0CCh
ENDIF

; Oversæt farvepalet-byte i AL til monokrom gråtoneværdi hvis monokrom fuldskærm.
palette_translate_mono_color:
	cmp cs:[xios_is_color_display], 0FFh		; if (xios_is_color_display == 0xFF) return;
	je palette_translate_mono_color__ret
IF HAS_V31_EXT
	cmp cs:[mono_palette_bw_flag], 0FFh
	jne palette_translate_mono_color__ret
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW
	jne palette_translate_mono_color__ret
ELSE
IF XIOS_VER GE 230
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_WINDOW	; if (ccb->flags & CCB_FLG_WINDOW) return;
	jne palette_translate_mono_color__ret
ENDIF
ENDIF
	push es
	push di
	push cx
	mov di, offset mouse_cursor_char_table
	push cs
	pop es
	mov cx, 10h
	repne scasb					; /* find al i første 16-byte tabel */
	add di, 0Fh					; /* di peger nu på modsvarende byte i +16 overlay-tabel */
	mov al, [di]					; al = mouse_cursor_char_table[idx + 16];
	pop cx
	pop di
	pop es
palette_translate_mono_color__ret:
	ret

IF HAS_V31_EXT
mono_palette_bw_flag    db 0FFh

; INT 28h fn 46: Skift monokrom palettilstand (AH==0 -> gråtone 40h, AH!=0 -> s/h 0C0h).
int28_fn_46_mono_palette_mode:
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	je int28_fn_46_mono_palette_mode__ret
	cmp ah, 0
	je int28_fn_46_mono_palette_mode__gray
	mov cs:[mono_palette_bw_flag], 0FFh
	mov cs:[xios_default_bg_color], 0C0h
	mov cs:[xios_default_fg_color], 0C0h
	jmp near ptr int28_fn_46_mono_palette_mode__apply
int28_fn_46_mono_palette_mode__gray:
	mov cs:[mono_palette_bw_flag], 0
	mov cs:[xios_default_bg_color], 40h
	mov cs:[xios_default_fg_color], 40h
int28_fn_46_mono_palette_mode__apply:
	call get_cur_process_ccb
	call palette_init_default_colors
	mov al, cs:[xios_default_bg_color]
	mov [bx].XIOS_CCB.char_attr, al
	or byte ptr [bx].XIOS_CCB.flags, CCB_FLG_ATTR_DIRTY
	shr al, 4
	mov [bx].XIOS_CCB.video_mode, al
	call palette_load_hardware_regs
int28_fn_46_mono_palette_mode__ret:
	ret
ENDIF

; Skriv CCB BX's 16 paletregistre til hardware-paletten (PORT_PALETTE_BASE).
palette_load_hardware_regs:
	lea si, [bx].XIOS_CCB.palette			; si = ccb->palette;
	mov dx, PORT_PALETTE_BASE			; dx = PORT_PALETTE_BASE;
	mov cx, 10h					; for (cx = 16; cx > 0; cx--) {

palette_load_hardware_regs__load_next_reg:
	lodsb						;   al = *si++;
IF HAS_V31_EXT
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	je palette_load_hardware_regs__out
ENDIF
	call palette_translate_mono_color		;   al = palette_translate_mono_color(al);
palette_load_hardware_regs__out:
	out dx, al					;   outb(dx, al);
	inc dx
	inc dx
	out dx, al					;   outb(dx + 2, al);
	inc dx
	inc dx						;   dx += 4;
	loop palette_load_hardware_regs__load_next_reg	; }
	ret

; Overfør scanlinje- og tekstmodus-parametre fra aktiv CCB BX til 82730 og trigger CA.
crt_load_cursor_hardware_regs:
	test byte ptr [bx].XIOS_CCB.flags, CCB_FLG_INACTIVE	; if (ccb->flags & CCB_FLG_INACTIVE) return;
	jne crt_load_cursor_hardware_regs__ret
	mov al, [bx].XIOS_CCB.scan_ctrl
IF HAS_V31_EXT
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne crt_load_cursor_hardware_regs__std
	mov byte ptr cs:[crt_82730_text_al0_params], al
	mov al, [bx].XIOS_CCB.blink_flag
	mov byte ptr cs:[crt_82730_text_drm_params], al
	mov cx, word ptr [bx].XIOS_CCB.cursor_lines
	mov word ptr cs:[crt_82730_text_mode_params], cx
	jmp near ptr crt_load_cursor_hardware_regs__ca
crt_load_cursor_hardware_regs__std:
	mov byte ptr cs:[crt_82730_10line_text_timing + 2Ch], al
	mov al, [bx].XIOS_CCB.blink_flag
	mov byte ptr cs:[crt_82730_10line_text_timing + 28h], al
	mov cx, word ptr [bx].XIOS_CCB.cursor_lines
	mov word ptr cs:[crt_82730_10line_text_timing + 12h], cx
crt_load_cursor_hardware_regs__ca:
ELSE
	mov byte ptr cs:[crt_82730_text_al0_params], al	; crt_82730_text_al0_params = ccb->scan_ctrl;
	mov al, [bx].XIOS_CCB.blink_flag
	mov byte ptr cs:[crt_82730_text_drm_params], al	; crt_82730_text_drm_params = ccb->blink_flag;
	mov cx, word ptr [bx].XIOS_CCB.cursor_lines
	mov cs:[crt_82730_text_mode_params], cx		; crt_82730_text_mode_params = ccb->cursor_lines;
ENDIF
	mov ah, 4
	call xios_crt_trigger_ca			; xios_crt_trigger_ca(4);
crt_load_cursor_hardware_regs__ret:
	ret

IF HAS_V31_EXT
; INT 28h fn 44: Flyt/justér 82730 billedposition (CL=højre, CH=venstre).
int28_fn_44_crt_pos:
	and cx, 7F7Fh
	test cl, cl
	jne int28_fn_44_crt_pos__right
	mov bx, offset crt_82730_10line_text_timing
	mov al, cs:[bx + 5]
	sub al, 3
	cmp ch, al
	jbe int28_fn_44_crt_pos__sub_apply
	mov ch, al
int28_fn_44_crt_pos__sub_apply:
	call int28_fn_44__sub_block
	mov bx, offset crt_82730_text_timing_block
	call int28_fn_44__sub_block
	mov bx, offset crt_82730_gfx_timing_block
	call int28_fn_44__sub_block
	mov bx, offset crt_82730_14line_gfx_timing
	call int28_fn_44__sub_block
	mov bx, cs:[xios4_cur_window_ptr]
	call crt_load_cursor_hardware_regs
	ret

int28_fn_44_crt_pos__right:
	mov bx, offset crt_82730_10line_text_timing
	mov al, [bx + 5]
	add al, cl
	cmp al, 0Bh
	jbe int28_fn_44_crt_pos__add_apply
	mov cl, 0Bh
	sub cl, [bx + 5]
int28_fn_44_crt_pos__add_apply:
	call int28_fn_44__add_block
	mov bx, offset crt_82730_text_timing_block
	call int28_fn_44__add_block
	mov bx, offset crt_82730_gfx_timing_block
	call int28_fn_44__add_block
	mov bx, offset crt_82730_14line_gfx_timing
	call int28_fn_44__add_block
	mov bx, cs:[xios4_cur_window_ptr]
	call crt_load_cursor_hardware_regs
	ret

int28_fn_44__sub_block:
	cli
	sub byte ptr cs:[bx + 4], ch
	sub byte ptr cs:[bx + 5], ch
	sub byte ptr cs:[bx + 6], ch
	sub byte ptr cs:[bx + 7], ch
	sti
	ret

int28_fn_44__add_block:
	cli
	add byte ptr cs:[bx + 4], cl
	add byte ptr cs:[bx + 5], cl
	add byte ptr cs:[bx + 6], cl
	add byte ptr cs:[bx + 7], cl
	sti
	ret
ENDIF

; =============================================================================
; Sektion 4C: Display Lists, Konsol-deskriptorer (CCB) & CRT Output Buffere
; CS:2BD0..2D7B (XIOS1: 1 virtuel konsol) / CS:2D93..3108 (XIOS4: 4 virtuelle konsoller)
; CCB-struktur: se equates-blok øverst (DRI xios.a86 p. 8 + p. 63)
; Intel 82730 Display Lists: 1987 Intel Microprocessor and Peripheral Handbook Vol. 2, kap. 7 p. 7-34
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf
; =============================================================================
xios4_vir_con_mode      db 00h, NUM_VIR_CONS		; Virtuelt konsolmodus: [0]=tilstand (0=normal), [1]=antal konsoller
xios4_vir_con_mode_p2   db 03h, 02h, 01h		; Konsolindeks for sekundære konsoller (3, 2, 1 — faldende rækkefølge)
xios4_active_vir_con    db 00h				; Aktiv virtuel konsol (0=konsol 0)
	db 00h						; Reserveret
xios4_cur_window_ptr    dw ccb_console_0
xios4_window_clip_flag  db 0FFh				; Vindues-clipping flag: 0xFF = clipping aktiv

window_zorder_list      db ZORDER_LIST_SIZE dup (0)


ccb_console_0:
	def_ccb 0, 1, ccb_0, 0008h, xios_saved_fkeys_buf + CON_STATE_BUF_SIZE	; DRI CCB[0]
IF NUM_VIR_CONS EQ 4
ccb_console_1:
	def_ccb 1, 2, ccb_1, 1208h, xios_saved_fkeys_buf + 2 * CON_STATE_BUF_SIZE	; DRI CCB[1]
ccb_console_2:
	def_ccb 2, 4, ccb_2, 1208h, xios_saved_fkeys_buf + 3 * CON_STATE_BUF_SIZE	; DRI CCB[2]
ccb_console_3:
	def_ccb 3, 8, ccb_3, 1208h, xios_saved_fkeys_buf + 4 * CON_STATE_BUF_SIZE	; DRI CCB[3]
ENDIF

xios_sysdat_segment_ptr dw 0000h			; SYSDAT-segmentadresse (sættes ved boot fra SYSDAT TOD-block)

xios_ccb_table:
IF NUM_VIR_CONS EQ 4
	dw ccb_console_0, ccb_console_1, ccb_console_2, ccb_console_3
ELSE
	dw ccb_console_0, ccb_console_0, ccb_console_0, ccb_console_0
ENDIF

xios_is_color_display   db 00h				; 0=monokrom/grøn skærm, 0xFF=farveskærm (sættes af hardware-detektion)
IF HAS_V31_EXT
xios_font_height_scanlines db 00h
ELSE
xios_font_height_scanlines db 09h			; Tegnsnitshøjde = 9 scanlinjer (0-baseret: 10 scanlinjer/tegnrække, LPR=9)
ENDIF
xios_crt_50hz_60hz_flag db 01h				; 1 = 50 Hz skærmtakt (PAL); 0 = 60 Hz (NTSC)
xios_default_fg_color   db 0C0h				; Standard forgrundsfarve: 0xC0 → farveindeks 24 (CCB_ATTR_COLOR_MASK: attr>>3)
IF HAS_V31_EXT
xios_default_bg_color   db 00h
ELSE
xios_default_bg_color   db 0C0h				; Standard baggrundsfarve: 0xC0 → farveindeks 24
ENDIF
xios_scroll_ccb_ptr     dw 0000h			; Pointer til CCB under aktiv rulning (nul = ingen rulning aktiv)
xios_scroll_row_start   dw 0000h			; Øverste rulningsrække (pixels fra top)
xios_scroll_row_end     dw 0000h			; Nederste rulningsrække (pixels fra top)
xios_scroll_dir_up_flag db 00h				; Rulningsretning: 0=ned, non-zero=op
xios_scroll_step_counter db 0FFh			; Blød rulning trin-tæller (0xFF = deaktiveret/max)
xios_crt_font_alt_flag  db 01h				; 1 = alternativ skrifttype aktiv; 0 = standard EPROM skrifttype
xios_scroll_temp_offset dw 0000h			; Midlertidig rulnings-pixeloffset
xios_scroll_param_block db 8 dup (0)
xios_scroll_line_save_buf db 50 dup (0)
xios_vram_base_seg      dw 0D000h			; VRAM basis-segment = 0xD000 (fysisk adresse 0xD0000 = 832 KB)
xios_graphics_saved_buf_seg dw 0000h			; Gemt grafik-buffer segment (nul = ingen grafik aktiv)
xios_graphics_gcb_offset dw 0000h			; 82730 Graphic Command Block offset i grafik-segment
xios_graphics_gcb_segment dw 0000h			; 82730 Graphic Command Block segment
xios_graphics_owner_con db 00h				; Konsolnummer der ejer grafik-tilstanden (0 = ingen)
xios_vram_active_page   dw 0D000h			; Aktiv visningsside segment (skiftes ved side-flip)
xios_vram_back_page     dw 0000h			; Bagsideuffer segment (nul = enkelt-side tilstand)

IF HAS_V31_EXT
kbd_caps_upper_limit    db '~'				; 0x7E
ENDIF

kbd_translate_table:
	db KBD_KEY_NONE, 09h, '1','2','3','4','5','6','7','8','9','0','-','`', 08h, 1Bh	; Scan-kode 0..98 → ASCII (normal)
	db 'q','w','e','r','t','y','u','i','o','p','{','}', 0Dh, KBD_KEY_NONE, 'a','s'
	db 'd','f','g','h','j','k','l',';', KBD_KEY_NONE, ':', KBD_KEY_NONE, '|','z','x','c','v'
	db 'b','n','m',',','.','/', KBD_KEY_NONE, KBD_KEY_NONE, '~', ' ', KBD_KEY_CTRL_BRK, KBD_KEY_F1, KBD_KEY_F2, KBD_KEY_F3, KBD_KEY_F4, KBD_KEY_F5
	db KBD_KEY_F6, KBD_KEY_F7, KBD_KEY_F8, KBD_KEY_F9, KBD_KEY_F10, KBD_KEY_F11, KBD_KEY_F12, KBD_KEY_NUMLK, KBD_KEY_UP, KBD_KEY_DOWN, KBD_KEY_PGDN, KBD_KEY_INS, KBD_KEY_NONE, KBD_KEY_LEFT, KBD_KEY_RIGHT, KBD_KEY_END
IF HAS_V31_EXT
	db KBD_KEY_DEL, KBD_KEY_HOME, 98h, 0C2h, 0C3h, 0C4h, 0C5h, 0C6h, 0C7h, 0C8h, 0C9h, 0CAh, KBD_KEY_NUMDOT, 0CBh, 0CCh, 0CDh
	db KBD_KEY_PGUP, 0CEh, 0CFh
ELSE
	db KBD_KEY_DEL, KBD_KEY_HOME, KBD_KEY_NUMENT, '7','8','9','-','+','4','5','6',',', KBD_KEY_NUMDOT, '1','2','3'
	db KBD_KEY_PGUP, '0','.'
ENDIF

kbd_shift_translate_table:
	db KBD_KEY_NONE, 0Ch, '!','"','#','$','%','&',"'",'(',')', '_','=','@', 08h, 1Bh	; Scan-kode 0..98 → ASCII (shift)
	db 'Q','W','E','R','T','Y','U','I','O','P','[',']', 0Dh, KBD_KEY_NONE, 'A','S'
	db 'D','F','G','H','J','K','L','+', KBD_KEY_NONE, '*', KBD_KEY_NONE, '\','Z','X','C','V'
	db 'B','N','M','<','>','?', KBD_KEY_NONE, KBD_KEY_NONE, '^', ' ', KBD_KEY_CTRL_BRK, KBD_KEY_SHF1, KBD_KEY_SHF2, KBD_KEY_SHF3, KBD_KEY_SHF4, KBD_KEY_SHF5
IF HAS_V31_EXT
	db KBD_KEY_SHF6, KBD_KEY_SHF7, KBD_KEY_SHF8, KBD_KEY_SHF9, KBD_KEY_SHF10, KBD_KEY_SHF11, KBD_KEY_SHF12, 0E6h, KBD_KEY_SHUP, KBD_KEY_SHDOWN, KBD_KEY_SHPGDN, KBD_KEY_SHINS, KBD_KEY_NONE, KBD_KEY_LEFT, KBD_KEY_RIGHT, KBD_KEY_END
ELSE
	db KBD_KEY_SHF6, KBD_KEY_SHF7, KBD_KEY_SHF8, KBD_KEY_SHF9, KBD_KEY_SHF10, KBD_KEY_SHF11, KBD_KEY_SHF12, KBD_KEY_NUMLK, KBD_KEY_SHUP, KBD_KEY_SHDOWN, KBD_KEY_SHPGDN, KBD_KEY_SHINS, KBD_KEY_NONE, KBD_KEY_LEFT, KBD_KEY_RIGHT, KBD_KEY_END
ENDIF
IF HAS_V31_EXT
	db KBD_KEY_DEL, KBD_KEY_HOME, 0E7h, 0C2h, 0C3h, 0C4h, 0C5h, 0C6h, 0C7h, 0C8h, 0C9h, 0CAh, KBD_KEY_NUMDOT, 0CBh, 0CCh, 0CDh
	db KBD_KEY_PGUP, 0CEh, 0CFh
ELSE
	db KBD_KEY_DEL, KBD_KEY_HOME, KBD_KEY_NUMENT, '7','8','9','-','+','4','5','6',',', KBD_KEY_NUMDOT, '1','2','3'
	db KBD_KEY_PGUP, '0','.'
ENDIF

kbd_ctrl_translate_table:
	db KBD_KEY_NONE, 09h, KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE, 1Fh, KBD_KEY_NONE, 00h, 7Fh, 1Bh	; Scan-kode 0..98 → ASCII (ctrl)
	db 'Q' AND 1Fh, 'W' AND 1Fh, 'E' AND 1Fh, 'R' AND 1Fh, 'T' AND 1Fh, 'Y' AND 1Fh, 'U' AND 1Fh, 'I' AND 1Fh, 'O' AND 1Fh, 'P' AND 1Fh, '[' AND 1Fh, ']' AND 1Fh, 'M' AND 1Fh, KBD_KEY_NONE, 'A' AND 1Fh, 'S' AND 1Fh
	db 'D' AND 1Fh, 'F' AND 1Fh, 'G' AND 1Fh, 'H' AND 1Fh, 'J' AND 1Fh, 'K' AND 1Fh, 'L' AND 1Fh, KBD_KEY_NONE, KBD_KEY_NONE, KBD_KEY_NONE, KBD_KEY_NONE, '\' AND 1Fh, 'Z' AND 1Fh, 'X' AND 1Fh, 'C' AND 1Fh, 'V' AND 1Fh
	db 'B' AND 1Fh, 'N' AND 1Fh, 'M' AND 1Fh, KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE, '^' AND 1Fh, ' ', KBD_KEY_SF6, KBD_KEY_CTF1, KBD_KEY_CTF2, KBD_KEY_CTF3, KBD_KEY_CTF4, KBD_KEY_CTF5
IF HAS_V31_EXT
	db KBD_KEY_CTF6, KBD_KEY_CTF7, KBD_KEY_CTF8, KBD_KEY_CTF9, KBD_KEY_CTF10, KBD_KEY_CTF11, KBD_KEY_CTF12, KBD_KEY_NUMLK, KBD_KEY_SF3, KBD_KEY_NONE, KBD_KEY_SF1, KBD_KEY_SF2, KBD_KEY_NONE, KBD_KEY_LEFT, KBD_KEY_RIGHT, KBD_KEY_END
	db 95h, 8Ch, 98h
	db 9 dup (KBD_KEY_NONE)
	db 96h, 0F6h, 0F7h, 0F8h, KBD_KEY_PGUP, 0F5h, KBD_KEY_NONE
ELSE
	db KBD_KEY_CTF6, KBD_KEY_CTF7, KBD_KEY_CTF8, KBD_KEY_CTF9, KBD_KEY_CTF10, KBD_KEY_CTF11, KBD_KEY_CTF12, KBD_KEY_NUMLK, KBD_KEY_SF3, KBD_KEY_NONE, KBD_KEY_SF1, KBD_KEY_SF2, KBD_KEY_NONE, KBD_KEY_LEFT, KBD_KEY_RIGHT, KBD_KEY_END
	db KBD_KEY_DEL, KBD_KEY_HOME, KBD_KEY_NUMENT, KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE, KBD_KEY_NUMDOT, 0F1h, 0F2h, 0F3h
	db KBD_KEY_PGUP, 0F0h, KBD_KEY_NONE
ENDIF

