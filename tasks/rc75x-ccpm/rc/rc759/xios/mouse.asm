; =============================================================================
; RC759 Piccoline XIOS — Modul MOUSE: Optisk mus, Skærmblanking, Palet, XIOS CCB & Tastaturtabeller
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

PUBLIC ccb_console_0
PUBLIC crt_blank_countdown
PUBLIC crt_blank_timeout_sec
PUBLIC crt_calc_20bit_phys_addr
PUBLIC crt_check_screen_blank_tick
PUBLIC crt_dma_make_phys_desc
PUBLIC crt_dma_store_phys_desc
PUBLIC crt_is_blanked_flag
PUBLIC crt_load_cursor_hardware_regs
PUBLIC crt_unblank_screen
PUBLIC int28_fn_30_mouse
PUBLIC kbd_ctrl_translate_table
PUBLIC kbd_shift_translate_table
PUBLIC kbd_translate_table
PUBLIC mouse_process_packet_byte
PUBLIC palette_init_default_colors
PUBLIC palette_load_hardware_regs
PUBLIC palette_translate_mono_color
PUBLIC window_zorder_list
PUBLIC xios4_active_vir_con
PUBLIC xios4_cur_window_ptr
PUBLIC xios4_vir_con_mode
PUBLIC xios4_vir_con_mode_p2
PUBLIC xios4_window_clip_flag
PUBLIC xios_ccb_table
PUBLIC xios_crt_50hz_60hz_flag
PUBLIC xios_crt_font_alt_flag
PUBLIC xios_crt_trigger_ca
PUBLIC xios_default_bg_color
PUBLIC xios_default_fg_color
PUBLIC xios_font_height_scanlines
PUBLIC xios_graphics_gcb_offset
PUBLIC xios_graphics_gcb_segment
PUBLIC xios_graphics_owner_con
PUBLIC xios_graphics_saved_buf_seg
PUBLIC xios_is_color_display
PUBLIC xios_scroll_ccb_ptr
PUBLIC xios_scroll_dir_up_flag
PUBLIC xios_scroll_line_save_buf
PUBLIC xios_scroll_param_block
PUBLIC xios_scroll_row_end
PUBLIC xios_scroll_row_start
PUBLIC xios_scroll_step_counter
PUBLIC xios_scroll_temp_offset
PUBLIC xios_sysdat_segment_ptr
PUBLIC xios_vram_active_page
PUBLIC xios_vram_back_page
PUBLIC xios_vram_base_seg
IF NUM_VIR_CONS EQ 4
    PUBLIC ccb_console_1
    PUBLIC ccb_console_2
    PUBLIC ccb_console_3
ENDIF

XIOS SEGMENT BYTE PUBLIC 'CODE'
    ASSUME CS:XIOS_GRP, DS:XIOS_GRP
    EXTRN crt_82730_cb_status:BYTE
    EXTRN crt_82730_text_al0_params:WORD
    EXTRN crt_82730_text_drm_params:WORD
    EXTRN crt_82730_text_mode_params:WORD
    EXTRN crt_char_handler:NEAR
    EXTRN crt_cursor_col_cache:BYTE
    EXTRN crt_dma_line_table_entry:WORD
    EXTRN crt_esc_dispatch_reset:NEAR
    EXTRN crt_line_buf_toggle:WORD
    EXTRN crt_swap_active_line_buffers:NEAR
    EXTRN crt_update_cursor_dispatch:NEAR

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
	cmp cl, 4
	jb int28_fn_30_mouse__mouse_service_loop
	xor al, al
	ret

int28_fn_30_mouse__mouse_service_loop:
	mov bl, cl
	xor bh, bh
	shl bx, 1
	jmp word ptr cs:[bx + mouse_jump_table]

mouse_jump_table        dw mouse_fn_reset
	dw mouse_fn_init
	dw mouse_fn_nop
	dw mouse_fn_read
mouse_counter           db 05h		; 5-byte pakke-protokol tæller: starter ved 5, nul = pakke komplet
mouse_pos_x             dw 0000h	; Akkumuleret muspositionsforskydning X (nulstilles ved læsning)
mouse_delta_x           dw 0000h	; Delta X siden sidst (rå bevægelses-tæller)
mouse_delta_y           dw 0000h	; Delta Y siden sidst (rå bevægelses-tæller)
mouse_state             dw 0000h	; Museknap-status (bit 0=venstre, bit 1=højre)
mouse_step_x            dw 0000h	; Musetrinstørrelse X (skalering)
mouse_step_y            dw 0000h	; Musetrinstørrelse Y (skalering)
; Mus underfunktion 0 (reset): returner AL=0FFh.
mouse_fn_reset:
	mov al, 0FFh
	ret

; Mus underfunktion (no-op).
mouse_fn_nop:
	ret

; Mus underfunktion (init): nulstil 5-byte pakketæller og læs/nulstil delta.
mouse_fn_init:
	mov byte ptr cs:[mouse_counter], 5
; Læs og nulstil akkumuleret musestatus/delta atomisk (AX=knapper, BX=dX, CX=dY).
mouse_fn_read:
	pushf
	cli
	xor ax, ax
	xor bx, bx
	xor cx, cx
	xchg word ptr cs:[mouse_pos_x], ax
	xchg word ptr cs:[mouse_delta_x], bx
	xchg word ptr cs:[mouse_delta_y], cx
	popf
	ret

; Dekod én modtaget seriel musepakke-byte i AL (5-byte Microsoft/Mouse Systems-protokol).
mouse_process_packet_byte:
	mov ah, al
	cmp byte ptr cs:[mouse_counter], 5
	jne mouse_process_packet_byte__mouse_delta_loop
	and ah, 0F8h
	cmp ah, 80h
	jne mouse_process_packet_byte__ignore_mouse_packet
	not al
	and al, 7
	jne mouse_process_packet_byte__check_mouse_active
	mov word ptr cs:[mouse_state], 2
	jmp short mouse_process_packet_byte__store_mouse_state

mouse_process_packet_byte__check_mouse_active:
	cmp word ptr cs:[mouse_state], 1
	je mouse_process_packet_byte__ignore_mouse_packet
	mov ah, 20h
	test al, 4
	jne mouse_process_packet_byte__set_mouse_motion
	inc ah
	test al, 2
	jne mouse_process_packet_byte__set_mouse_motion
	inc ah

mouse_process_packet_byte__set_mouse_motion:
	mov al, 1
	mov word ptr cs:[mouse_state], ax

mouse_process_packet_byte__store_mouse_state:
	dec byte ptr cs:[mouse_counter]

mouse_process_packet_byte__ignore_mouse_packet:
	ret

mouse_process_packet_byte__mouse_delta_loop:
	mov ah, al
	and ah, 0F8h
	cmp ah, 80h
	je mouse_process_packet_byte__mouse_ret
	cbw
	mov bl, byte ptr cs:[mouse_counter]
	dec bl
	je mouse_process_packet_byte__mouse_motion_event
	dec bl
	je mouse_process_packet_byte__mouse_delta_y_accum
	dec bl
	je mouse_process_packet_byte__mouse_delta_y_calc
	mov word ptr cs:[mouse_step_x], ax
	jmp short mouse_process_packet_byte__store_mouse_state

mouse_process_packet_byte__mouse_delta_y_calc:
	mov word ptr cs:[mouse_step_y], ax
	jmp short mouse_process_packet_byte__store_mouse_state

mouse_process_packet_byte__mouse_delta_y_accum:
	add word ptr cs:[mouse_step_x], ax
	jmp short mouse_process_packet_byte__store_mouse_state

mouse_process_packet_byte__mouse_motion_event:
	add ax, word ptr cs:[mouse_step_y]
	add word ptr cs:[mouse_delta_y], ax
	mov ax, word ptr cs:[mouse_step_x]
	add word ptr cs:[mouse_delta_x], ax
	mov ax, word ptr cs:[mouse_state]
	mov word ptr cs:[mouse_pos_x], ax
	mov byte ptr cs:[mouse_counter], 5
	ret

mouse_process_packet_byte__mouse_ret:
	mov byte ptr cs:[mouse_counter], 5
	jmp near ptr mouse_process_packet_byte

; -----------------------------------------------------------------------------
; Skærmblanking (Screen Saver) Inaktivitetskontrol & Genopretning
; Reference: Piccoline Programmer's Guide v2, §4.3 Skærmtrimning (p. 50-54)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=60
; -----------------------------------------------------------------------------
crt_check_screen_blank_tick:
	mov bx, word ptr cs:[xios4_cur_window_ptr]
	cmp byte ptr [bx + CCB_BLANK_TIMEOUT], 0
	je crt_check_screen_blank_tick__ret
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	jne crt_check_screen_blank_tick__ret
	cmp byte ptr cs:[crt_is_blanked_flag], 0FFh
	je crt_check_screen_blank_tick__ret
	dec word ptr cs:[crt_blank_countdown]
	jne crt_check_screen_blank_tick__ret
	mov byte ptr cs:[crt_is_blanked_flag], 0FFh
	call crt_swap_active_line_buffers
	mov ax, offset crt_dma_line_table_entry
	call crt_dma_make_phys_desc
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh
	mov word ptr [bx + CCB_ESC_HANDLER], offset crt_esc_dispatch_reset
crt_check_screen_blank_tick__ret:
	ret

; Genopret skærm efter skærmblanking og nulstil inaktivitetsnedtæller.
crt_unblank_screen:
	push bx
	mov bx, word ptr cs:[xios4_cur_window_ptr]
	cmp byte ptr [bx + CCB_BLANK_TIMEOUT], 0
	jne crt_unblank_screen__reset_countdown
	pop bx
	ret

crt_unblank_screen__reset_countdown:
	mov bx, word ptr cs:[crt_blank_timeout_sec]
	mov word ptr cs:[crt_blank_countdown], bx
	push dx
	xor byte ptr cs:[crt_line_buf_toggle], 80h
	mov bx, word ptr cs:[xios4_cur_window_ptr]
	call crt_update_cursor_dispatch
	pop dx
	pop bx
	mov byte ptr cs:[crt_is_blanked_flag], 0
	ret

crt_blank_timeout_sec   dw 0384h	; Standard: 15 minutter (900 sekunder / 0x0384)
crt_blank_countdown     dw 0384h	; Løbende nedtæller i sekunder
crt_is_blanked_flag     db 00h		; 0xFF hvis skærmen er blanked/slukket

; Send 82730 Channel Attention (CA) med status=1 og afvent fuldført kommando.
xios_crt_trigger_ca:
	mov al, 1
	mov word ptr cs:[crt_82730_cb_status], ax

crt_post_cmd_wait:
	mov dx, PORT_CRT_CA
	out dx, al

crt_post_cmd_wait__cmd_ready:
	cmp byte ptr cs:[crt_82730_cb_status], al
	je crt_post_cmd_wait__cmd_ready
	mov word ptr cs:[crt_82730_cb_status], 900h
	ret
	mov dx, word ptr cs:[xios_sysdat_segment_ptr]
	jmp short crt_dma_store_phys_desc

; Omregn CS:AX til 20-bit fysisk DMA-adresse og gem 32-bit descriptor ved ES:DI.
crt_dma_make_phys_desc:
	mov dx, cs

crt_dma_store_phys_desc:
	cld
	call crt_calc_20bit_phys_addr
	mov dx, cs
	mov es, dx
	stosw
	mov ax, cx
	stosw
	ret

; Beregn 20-bit fysisk adresse af DX:AX -> CX (high nibble) + AX (low 16 bit).
crt_calc_20bit_phys_addr:
	mov cl, 4
	rol dx, cl
	mov cx, dx
	and cx, word ptr 0Fh
	and dl, 0F0h
	add ax, dx
	adc cx, 0
	ret

; Initialiser standardfarve-/monokrompalet i CCB BX.
palette_init_default_colors:
	cmp byte ptr cs:[xios_is_color_display], 0FFh
	je palette_init_default_colors__mono_palette_done
	push es
	push ds
	pop es
	lea di, [bx + CCB_PALETTE]
	mov si, offset mouse_cursor_char_table
	mov cx, 10h
	mov word ptr [bx + CCB_PALETTE_SIZE], cx
	rep movsb
	pop es
	ret

palette_init_default_colors__mono_palette_done:
	mov al, byte ptr cs:[xios_default_fg_color]
	mov ah, byte ptr cs:[xios_default_bg_color]
	mov word ptr [bx + CCB_PALETTE], ax
	mov word ptr [bx + CCB_PALETTE_SIZE], 2
	ret

mouse_cursor_char_table:		; 32 bytes IRGB-palet-opslagstabel til mus-cursor overlay
	; Første 16 bytes (CCB_PALETTE): 4×4 kombinations-matrix for 2-bit palet-indeks
	; Hvert byte = packed (hi_nibble | lo_nibble) IRGB-paletværdi
	db 48h, 40h, 00h, 04h, 08h, 0Ch, 44h, 4Ch, 80h, 84h, 88h, 8Ch, 0C0h, 0C4h, 0C8h, 0CCh
	; Anden 16 bytes: overlay-palet for baggrundsblanding ved cursor-display
	db 0Ch, 0C0h, 00h, 0Ch, 0Ch, 0Ch, 0CCh, 0Ch, 0C0h, 0C0h, 0CCh, 0Ch, 0C0h, 0C0h, 0C0h, 0CCh

; Oversæt farvepalet-byte i AL til monokrom gråtoneværdi hvis monokrom fuldskærm.
palette_translate_mono_color:
	cmp byte ptr cs:[xios_is_color_display], 0FFh
	je palette_translate_mono_color__ret
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_WINDOW
	jne palette_translate_mono_color__ret
	push es
	push di
	push cx
	mov di, offset mouse_cursor_char_table
	push cs
	pop es
	mov cx, 10h
	repne scasb
	add di, 0Fh
	mov al, byte ptr [di]
	pop cx
	pop di
	pop es
palette_translate_mono_color__ret:
	ret

; Skriv CCB BX's 16 paletregistre til hardware-paletten (PORT_PALETTE_BASE).
palette_load_hardware_regs:
	lea si, [bx + CCB_PALETTE]
	mov dx, PORT_PALETTE_BASE
	mov cx, 10h

palette_load_hardware_regs__load_next_reg:
	lodsb
	call palette_translate_mono_color
	out dx, al
	inc dx
	inc dx
	out dx, al
	inc dx
	inc dx
	loop palette_load_hardware_regs__load_next_reg
	ret

; Overfør scanlinje- og tekstmodus-parametre fra aktiv CCB BX til 82730 og trigger CA.
crt_load_cursor_hardware_regs:
	test byte ptr [bx + CCB_FLAGS], CCB_FLG_INACTIVE
	jne crt_load_cursor_hardware_regs__ret
	mov al, byte ptr [bx + CCB_SCAN_CTRL]
	mov byte ptr cs:[crt_82730_text_al0_params], al
	mov al, byte ptr [bx + 74h]
	mov byte ptr cs:[crt_82730_text_drm_params], al
	mov cx, word ptr [bx + 72h]
	mov word ptr cs:[crt_82730_text_mode_params], cx
	mov ah, 4
	call xios_crt_trigger_ca
crt_load_cursor_hardware_regs__ret:
	ret

; =============================================================================
; Sektion 4C: Display Lists, Konsol-deskriptorer (CCB) & CRT Output Buffere
; CS:2BD0..2D7B (XIOS1: 1 virtuel konsol) / CS:2D93..3108 (XIOS4: 4 virtuelle konsoller)
; CCB-struktur: se equates-blok øverst (DRI xios.a86 p. 8 + p. 63)
; Intel 82730 Display Lists: 1987 Intel Microprocessor and Peripheral Handbook Vol. 2, kap. 7 p. 7-34
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf
; =============================================================================
xios4_vir_con_mode      db 00h, NUM_VIR_CONS	; Virtuelt konsolmodus: [0]=tilstand (0=normal), [1]=antal konsoller
xios4_vir_con_mode_p2   db 03h, 02h, 01h	; Konsolindeks for sekundære konsoller (3, 2, 1 — faldende rækkefølge)
xios4_active_vir_con    db 00h		; Aktiv virtuel konsol (0=konsol 0)
	db 00h				; Reserveret
xios4_cur_window_ptr    dw ccb_console_0
xios4_window_clip_flag  db 0FFh		; Vindues-clipping flag: 0xFF = clipping aktiv

window_zorder_list      db ZORDER_LIST_SIZE dup (0)


ccb_console_0:
IF NUM_VIR_CONS EQ 1
	def_ccb 0, 1, 0D49h, 0008h, 4D8Ch
ELSE
	def_ccb 0, 1, 0D49h, 0008h, 58E7h
ccb_console_1:
	def_ccb 1, 2, 0D75h, 1208h, 5AAFh
ccb_console_2:
	def_ccb 2, 4, 0DA1h, 1208h, 5C77h
ccb_console_3:
	def_ccb 3, 8, 0DCDh, 1208h, 5E3Fh
ENDIF

xios_sysdat_segment_ptr dw 0000h	; SYSDAT-segmentadresse (sættes ved boot fra SYSDAT TOD-block)

xios_ccb_table:
IF NUM_VIR_CONS EQ 1
	dw ccb_console_0, ccb_console_0, ccb_console_0, ccb_console_0
ELSE
	dw ccb_console_0, ccb_console_1, ccb_console_2, ccb_console_3
ENDIF

xios_is_color_display   db 00h		; 0=monokrom/grøn skærm, 0xFF=farveskærm (sættes af hardware-detektion)
xios_font_height_scanlines db 09h	; Tegnsnitshøjde = 9 scanlinjer (0-baseret: 10 scanlinjer/tegnrække, LPR=9)
xios_crt_50hz_60hz_flag db 01h		; 1 = 50 Hz skærmtakt (PAL); 0 = 60 Hz (NTSC)
xios_default_fg_color   db 0C0h		; Standard forgrundsfarve: 0xC0 → farveindeks 24 (CCB_ATTR_COLOR_MASK: attr>>3)
xios_default_bg_color   db 0C0h		; Standard baggrundsfarve: 0xC0 → farveindeks 24
xios_scroll_ccb_ptr     dw 0000h	; Pointer til CCB under aktiv rulning (nul = ingen rulning aktiv)
xios_scroll_row_start   dw 0000h	; Øverste rulningsrække (pixels fra top)
xios_scroll_row_end     dw 0000h	; Nederste rulningsrække (pixels fra top)
xios_scroll_dir_up_flag db 00h		; Rulningsretning: 0=ned, non-zero=op
xios_scroll_step_counter db 0FFh	; Blød rulning trin-tæller (0xFF = deaktiveret/max)
xios_crt_font_alt_flag  db 01h		; 1 = alternativ skrifttype aktiv; 0 = standard EPROM skrifttype
xios_scroll_temp_offset dw 0000h	; Midlertidig rulnings-pixeloffset
xios_scroll_param_block db 8 dup (0)
xios_scroll_line_save_buf db 50 dup (0)
xios_vram_base_seg      dw 0D000h	; VRAM basis-segment = 0xD000 (fysisk adresse 0xD0000 = 832 KB)
xios_graphics_saved_buf_seg dw 0000h	; Gemt grafik-buffer segment (nul = ingen grafik aktiv)
xios_graphics_gcb_offset dw 0000h	; 82730 Graphic Command Block offset i grafik-segment
xios_graphics_gcb_segment dw 0000h	; 82730 Graphic Command Block segment
xios_graphics_owner_con db 00h		; Konsolnummer der ejer grafik-tilstanden (0 = ingen)
xios_vram_active_page   dw 0D000h	; Aktiv visningsside segment (skiftes ved side-flip)
xios_vram_back_page     dw 0000h	; Bagsideuffer segment (nul = enkelt-side tilstand)

kbd_translate_table     db KBD_KEY_NONE, 09h, '1','2','3','4','5','6','7','8','9','0','-','`', 08h, 1Bh	; Scan-kode 0..98 → ASCII (normal)
	db 'q','w','e','r','t','y','u','i','o','p','{','}', 0Dh, KBD_KEY_NONE, 'a','s'
	db 'd','f','g','h','j','k','l',';', KBD_KEY_NONE, ':', KBD_KEY_NONE, '|','z','x','c','v'
	db 'b','n','m',',','.','/', KBD_KEY_NONE, KBD_KEY_NONE, '~', ' ', KBD_KEY_CTRL_BRK, KBD_KEY_F1, KBD_KEY_F2, KBD_KEY_F3, KBD_KEY_F4, KBD_KEY_F5
	db KBD_KEY_F6, KBD_KEY_F7, KBD_KEY_F8, KBD_KEY_F9, KBD_KEY_F10, KBD_KEY_F11, KBD_KEY_F12, KBD_KEY_NUMLK, KBD_KEY_UP, KBD_KEY_DOWN, KBD_KEY_PGDN, KBD_KEY_INS, KBD_KEY_NONE, KBD_KEY_LEFT, KBD_KEY_RIGHT, KBD_KEY_END
	db KBD_KEY_DEL, KBD_KEY_HOME, KBD_KEY_NUMENT, '7','8','9','-','+','4','5','6',',', KBD_KEY_NUMDOT, '1','2','3'
	db KBD_KEY_PGUP, '0','.'

kbd_shift_translate_table db KBD_KEY_NONE, 0Ch, '!','"','#','$','%','&',"'",'(',')', '_','=','@', 08h, 1Bh	; Scan-kode 0..98 → ASCII (shift)
	db 'Q','W','E','R','T','Y','U','I','O','P','[',']', 0Dh, KBD_KEY_NONE, 'A','S'
	db 'D','F','G','H','J','K','L','+', KBD_KEY_NONE, '*', KBD_KEY_NONE, '\','Z','X','C','V'
	db 'B','N','M','<','>','?', KBD_KEY_NONE, KBD_KEY_NONE, '^', ' ', KBD_KEY_CTRL_BRK, KBD_KEY_SHF1, KBD_KEY_SHF2, KBD_KEY_SHF3, KBD_KEY_SHF4, KBD_KEY_SHF5
	db KBD_KEY_SHF6, KBD_KEY_SHF7, KBD_KEY_SHF8, KBD_KEY_SHF9, KBD_KEY_SHF10, KBD_KEY_SHF11, KBD_KEY_SHF12, KBD_KEY_NUMLK, KBD_KEY_SHUP, KBD_KEY_SHDOWN, KBD_KEY_SHPGDN, KBD_KEY_SHINS, KBD_KEY_NONE, KBD_KEY_LEFT, KBD_KEY_RIGHT, KBD_KEY_END
	db KBD_KEY_DEL, KBD_KEY_HOME, KBD_KEY_NUMENT, '7','8','9','-','+','4','5','6',',', KBD_KEY_NUMDOT, '1','2','3'
	db KBD_KEY_PGUP, '0','.'

kbd_ctrl_translate_table db KBD_KEY_NONE, 09h, KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE, 1Fh, KBD_KEY_NONE, 00h, 7Fh, 1Bh	; Scan-kode 0..98 → ASCII (ctrl)
	db 'Q' AND 1Fh, 'W' AND 1Fh, 'E' AND 1Fh, 'R' AND 1Fh, 'T' AND 1Fh, 'Y' AND 1Fh, 'U' AND 1Fh, 'I' AND 1Fh, 'O' AND 1Fh, 'P' AND 1Fh, '[' AND 1Fh, ']' AND 1Fh, 'M' AND 1Fh, KBD_KEY_NONE, 'A' AND 1Fh, 'S' AND 1Fh
	db 'D' AND 1Fh, 'F' AND 1Fh, 'G' AND 1Fh, 'H' AND 1Fh, 'J' AND 1Fh, 'K' AND 1Fh, 'L' AND 1Fh, KBD_KEY_NONE, KBD_KEY_NONE, KBD_KEY_NONE, KBD_KEY_NONE, '\' AND 1Fh, 'Z' AND 1Fh, 'X' AND 1Fh, 'C' AND 1Fh, 'V' AND 1Fh
	db 'B' AND 1Fh, 'N' AND 1Fh, 'M' AND 1Fh, KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE, '^' AND 1Fh, ' ', KBD_KEY_SF6, KBD_KEY_CTF1, KBD_KEY_CTF2, KBD_KEY_CTF3, KBD_KEY_CTF4, KBD_KEY_CTF5
	db KBD_KEY_CTF6, KBD_KEY_CTF7, KBD_KEY_CTF8, KBD_KEY_CTF9, KBD_KEY_CTF10, KBD_KEY_CTF11, KBD_KEY_CTF12, KBD_KEY_NUMLK, KBD_KEY_SF3, KBD_KEY_NONE, KBD_KEY_SF1, KBD_KEY_SF2, KBD_KEY_NONE, KBD_KEY_LEFT, KBD_KEY_RIGHT, KBD_KEY_END
	db KBD_KEY_DEL, KBD_KEY_HOME, KBD_KEY_NUMENT, KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE,KBD_KEY_NONE, KBD_KEY_NUMDOT, 0F1h, 0F2h, 0F3h
	db KBD_KEY_PGUP, 0F0h, KBD_KEY_NONE



XIOS ENDS
END
