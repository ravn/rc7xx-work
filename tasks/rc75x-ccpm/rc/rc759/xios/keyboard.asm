; =============================================================================
; RC759 Piccoline XIOS — Modul KEYBOARD: Tastatur-ISR, Konsol-status/input & Skærmtrimning-menu
; =============================================================================

; -----------------------------------------------------------------------------
; Sektion 3A: Tastatur-ISR, CRT-ISR, Konsol-status og Konsol-input (CS:0EF4..118D)
; Fælles implementering for XIOS1 og XIOS4 (666 bytes kode & datatabeller)
; DRI: xios.a86 p. 17-28 (Interrupt Handlers) + p. 28-55 (Character I/O)
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
; -----------------------------------------------------------------------------

IF HAS_V31_EXT
	db 10 dup (40h), 100 dup (0)			; v3.1 tastatur-/sekvensbuffer (110 bytes)
ENDIF

kbd_handler:						; / 000002F3
	call xios_switch_to_priv_stack			; Skift til intern XIOS stak
IF NOT HAS_V31_EXT
	cmp cs:[crt_is_blanked_flag], 0FFh		; Skærm slukket / blanked pga. inaktivitet?
	jne kbd_handler__kbd_not_disabled
	call crt_unblank_screen				; Væk skærmen igen

kbd_handler__kbd_not_disabled:
ENDIF
	push ds
	pop es
	call eoi_helper					; Send EOI til 8259 PIC
	in al, PORT_KBD_DATA				; Læs scancode fra tastatur-port (0x20)
IF HAS_V31_EXT
	mov ah, 0
	xchg cs:[kbd_alt_flag], ah
	or ah, ah
	je kbd_handler__check_ext_prefix
	call mouse_process_packet_byte
	jmp near ptr kbd_handler__exit

kbd_handler__check_ext_prefix:
	xchg cs:[kbd_ext_prefix_flag], ah
	or ah, ah
	je kbd_handler__check_prefix_flag
	mov ah, 0FEh
	mov word ptr cs:[kbd_char_buffer], ax
	call kbd_signal_char
	jmp short kbd_handler__exit

kbd_handler__check_prefix_flag:
	test al, KBD_RELEASE_BIT
	jne kbd_handler__check_mouse_prefix
	cmp cs:[kbd_prefix_flag], 0FFh
	jne kbd_handler__check_mouse_prefix
	cmp byte ptr cs:[crt_unblank_screen + 35h], 0FFh
	jne kbd_handler__store_prefix_char
	call crt_unblank_screen
	inc cs:[crt_timer_flag]
	jmp short kbd_handler__exit

kbd_handler__store_prefix_char:
	mov bx, offset kbd_translate_table
	xlat byte ptr [bx]
	mov cs:[kbd_prefix_char], al
	mov dx, 13h
	call rtm_set_flag
	mov cs:[kbd_prefix_flag], 0
	jmp short kbd_handler__exit

kbd_handler__check_mouse_prefix:
	cmp al, KBD_SCAN_ALT OR KBD_RELEASE_BIT
	jne kbd_handler__check_diag_keys
	mov bx, cs:[xios4_cur_window_ptr]
	test [bx].XIOS_CCB.flags, 2000h
	jne kbd_handler__set_ext_prefix
	mov cs:[kbd_alt_flag], 0FFh
	jmp short kbd_handler__exit

kbd_handler__set_ext_prefix:
	mov cs:[kbd_ext_prefix_flag], 0FFh
	jmp short kbd_handler__exit

kbd_handler__check_diag_keys:
	cmp al, 0Eh
	jne kbd_handler__dispatch_scancode
	test cs:[kbd_shift_state], KBD_SHIFT_CTRL
	je kbd_handler__dispatch_scancode
	test cs:[kbd_shift_state], KBD_SHIFT_ALT
	je kbd_handler__dispatch_scancode
	jmp near ptr xios_diag_enter_menu
	db 0CCh
	jmp near ptr kbd_process_scancode__ret

kbd_handler__dispatch_scancode:
	call kbd_process_scancode

kbd_handler__exit:
	jmp near ptr xios_isr_exit_dispatch

kbd_process_scancode:
	mov cs:[kbd_raw_scancode], al
	cmp byte ptr cs:[crt_unblank_screen + 35h], 0FFh
	jne kbd_process_scancode__mask
	push ax
	call crt_unblank_screen
	pop ax

kbd_process_scancode__mask:
	and al, 7Fh

kbd_process_scancode__check_special:
	mov cx, 5
	mov ah, 2
	mov bx, offset kbd_special_keys_table

kbd_process_scancode__special_loop:
	cmp al, [bx]
	jne kbd_process_scancode__next_special
	jmp near ptr kbd_handler__handle_special_modifier

kbd_process_scancode__next_special:
	shl ah, 1
	inc bx
	loop kbd_process_scancode__special_loop
	mov al, cs:[kbd_raw_scancode]
	or al, al
	jns kbd_process_scancode__translate
	jmp near ptr kbd_process_scancode__ret

kbd_process_scancode__translate:
	mov bx, offset kbd_ctrl_translate_table
	test cs:[kbd_shift_state], KBD_SHIFT_CTRL
	jne kbd_process_scancode__do_translate
	mov bx, offset kbd_shift_translate_table
	test cs:[kbd_shift_state], KBD_SHIFT_SHIFTS
	jne kbd_process_scancode__do_translate
	mov bx, offset kbd_translate_table

kbd_process_scancode__do_translate:
	xlat byte ptr [bx]
	cmp al, 0FFh
	je kbd_process_scancode__ret
	cmp byte ptr cs:[xios_prn_waiting_flag], 0
	je kbd_process_scancode__no_esc_abort
	cmp al, 1Bh
	jne kbd_process_scancode__no_esc_abort
	mov byte ptr cs:[xios_prn_abort_flag], 0FFh
	mov byte ptr cs:[xios_prn_waiting_flag], 0
	jmp near ptr kbd_process_scancode__ret

kbd_process_scancode__no_esc_abort:
	cbw
	mov cs:[kbd_char_buffer_hi], ah
	test cs:[kbd_lock_state], KBD_LOCK_CAPS
	je kbd_process_scancode__check_alt
	mov bl, al
	or bl, 20h
	cmp bl, cs:[kbd_caps_upper_limit]
	ja kbd_process_scancode__check_alt
	cmp bl, 'a'
	jb kbd_process_scancode__check_alt
	xor al, 20h

kbd_process_scancode__check_alt:
	and al, 7Fh
	test cs:[kbd_shift_state], KBD_SHIFT_ALT
	je kbd_handler__store_char
	test ah, ah
	jns kbd_handler__set_alt_bit
	cmp al, 14h
	ja kbd_process_scancode__alt_ranges
	mov bx, offset kbd_alt_fkey_table
	xlat byte ptr [bx]
	jmp short kbd_handler__store_char

kbd_process_scancode__alt_ranges:
	mov bl, 31h
	cmp al, 41h
	je kbd_process_scancode__alt_add
	mov bl, 1Eh
	cmp al, 50h
	jb kbd_handler__store_char
	cmp al, 53h
	jbe kbd_process_scancode__alt_add
	mov bl, 4
	cmp al, 64h
	jb kbd_handler__store_char
	cmp al, 65h
	ja kbd_handler__store_char

kbd_process_scancode__alt_add:
	add al, bl
	jmp short kbd_handler__store_char

kbd_handler__set_alt_bit:
	or al, KBD_RELEASE_BIT

kbd_handler__store_char:
	mov cs:[kbd_char_buffer], al
	call kbd_signal_char

kbd_process_scancode__ret:
	ret

kbd_handler__handle_special_modifier:
	cmp al, 28h
	je kbd_handler__handle_caps_lock
	test cs:[kbd_raw_scancode], KBD_RELEASE_BIT
	je kbd_handler__set_shift_modifier
	not ah
	and cs:[kbd_shift_state], ah
	jmp short kbd_handler__done_modifier

kbd_handler__set_shift_modifier:
	or cs:[kbd_shift_state], ah
	jmp short kbd_handler__done_modifier

kbd_handler__handle_caps_lock:
	test cs:[kbd_raw_scancode], KBD_RELEASE_BIT
	jne kbd_handler__done_modifier
	xor cs:[kbd_lock_state], ah
	mov di, word ptr cs:[xios_vmenu_str_time + 02Eh]
	cmp byte ptr cs:[di + xios_vmenu_str_console], 0FFh
	je kbd_handler__done_modifier
	call io_statline_clear

kbd_handler__done_modifier:
	jmp short kbd_process_scancode__ret

; INT 28h fn 64: Behandl rå tastatur-scancode fra CL.
int28_fn_64_kbd_scancode:
	cli
	push ds
	pop es
	xchg al, cl
	call kbd_process_scancode
	ret

; INT 28h fn 63: Indsæt DX direkte i tastaturbuffer og væk flag.
int28_fn_63_kbd_put_char:
	cli
	mov word ptr cs:[kbd_char_buffer], dx

kbd_signal_char:
	mov dx, cs:[kbd_con_dest]
	cmp dx, 18h
	jne kbd_signal_char__set_flag
	mov cs:[kbd_event_flag], 0FFh

kbd_signal_char__set_flag:
	jmp near ptr rtm_set_flag
ELSE
	mov cs:[kbd_raw_scancode], al			; Gem rå scancode
	cmp cs:[kbd_prefix_flag], 0FFh			; if (kbd_prefix_flag) {
	jne kbd_handler__check_mouse_packet
	test al, KBD_RELEASE_BIT			;   if (key_up) goto check_scancode;
	jne kbd_handler__check_scancode_valid
	mov cs:[kbd_prefix_flag], 0			;   kbd_prefix_flag = 0;
	mov bx, offset kbd_translate_table		; kbd_translate_table
	xlat byte ptr [bx]
	mov cs:[kbd_prefix_char], al			;   kbd_prefix_char = translate[al];
	mov dx, 13h
	call rtm_set_flag				;   rtm_set_flag(0x13);
	jmp near ptr kbd_handler__exit			;   return; }

kbd_handler__check_mouse_packet:
	cmp cs:[kbd_alt_flag], 0FFh			; if (kbd_alt_flag) { /* musepakke */
	jne kbd_handler__check_mouse_prefix
	mov cs:[kbd_alt_flag], 0
	call mouse_process_packet_byte			;   mouse_process_packet_byte(al);
	jmp near ptr kbd_handler__exit			;   return; }

kbd_handler__check_mouse_prefix:
	cmp al, KBD_SCAN_ALT OR KBD_RELEASE_BIT		; if (al == 0xE3) { /* muse-præfiks */
	jne kbd_handler__check_diag_keys
	mov cs:[kbd_alt_flag], 0FFh			;   kbd_alt_flag = 0xFF; return; }
	jmp near ptr kbd_handler__exit

kbd_handler__check_diag_keys:
	cmp al, 0Eh					; if (al == BackSpace && Ctrl && Alt)
	jne kbd_handler__check_scancode_valid
	test cs:[kbd_shift_state], KBD_SHIFT_CTRL
	je kbd_handler__check_scancode_valid
	test cs:[kbd_shift_state], KBD_SHIFT_ALT
	je kbd_handler__check_scancode_valid
	mov bx, offset crt_82730_cb_status
	jmp near ptr xios_diag_enter_menu		;   enter_diag_menu();
	; Unåelig rest i originalbinæren (sandsynligvis efterladt debug-trap
	; efter jmp xios_diag_enter_menu blev indsat), bevaret for 100% byte-match.
	db 0CCh						; int 3
	jmp near ptr kbd_handler__exit

kbd_handler__check_scancode_valid:
	and al, 7Fh					; scancode = al & 0x7F;
	cmp al, KBD_SCAN_MAX				; if (scancode > KBD_SCAN_MAX) return; /* max. gyldig scancode */
	jle kbd_handler__check_special_keys
	jmp near ptr kbd_handler__exit

kbd_handler__check_special_keys:
	mov cx, 5					; for (cx = 5, ah = 2, bx = special_keys; cx > 0; cx--) {
	mov ah, 2
	mov bx, offset kbd_special_keys_table

kbd_handler__special_keys_loop:
	cmp al, [bx]					;   if (scancode == *bx) goto handle_special_modifier;
	jne kbd_handler__next_special_key
	jmp near ptr kbd_handler__handle_special_modifier

kbd_handler__next_special_key:
	shl ah, 1					;   ah <<= 1; bx++;
	inc bx
	loop kbd_handler__special_keys_loop		; }
	mov al, cs:[kbd_raw_scancode]			; if (kbd_raw_scancode & 0x80) return; /* key release */
	or al, al
	jns kbd_handler__translate_normal_key
	jmp near ptr kbd_handler__exit

kbd_handler__translate_normal_key:
	mov bx, offset kbd_ctrl_translate_table		; if (kbd_shift_state & CTRL) bx = kbd_ctrl_translate_table;
	test cs:[kbd_shift_state], KBD_SHIFT_CTRL
	jne kbd_handler__do_translate
	mov bx, offset kbd_shift_translate_table	; else if (kbd_shift_state & SHIFTS) bx = kbd_shift_translate_table;
	test cs:[kbd_shift_state], KBD_SHIFT_SHIFTS
	jne kbd_handler__do_translate
	mov bx, offset kbd_translate_table		; else bx = kbd_translate_table;

kbd_handler__do_translate:
	xlat byte ptr [bx]				; al = bx[scancode];
	cmp al, 0FFh					; if (al == 0xFF) return; /* ugyldig tast */
	je kbd_handler__exit
	cbw
	mov cs:[kbd_char_buffer_hi], ah			; kbd_char_buffer_hi = sign_ext(al);
	test cs:[kbd_lock_state], KBD_LOCK_CAPS		; if (kbd_lock_state & CAPS) {
	je kbd_handler__check_alt_modifier
	cmp al, '~'					;   if ((al >= 'a' && al <= '~') || (al >= 'A' && al <= '^'))
	ja kbd_handler__check_alt_modifier
	cmp al, 'a'
	jae kbd_handler__toggle_caps_case
	cmp al, '^'
	ja kbd_handler__check_alt_modifier
	cmp al, 'A'
	jb kbd_handler__check_alt_modifier

kbd_handler__toggle_caps_case:
	xor al, 20h					;     al ^= 0x20; } /* skift store/smaa */

kbd_handler__check_alt_modifier:
	and al, 7Fh					; al &= 0x7F;
	test cs:[kbd_shift_state], KBD_SHIFT_ALT	; if (kbd_shift_state & ALT) {
	je kbd_handler__store_char
	test ah, ah					;   if (ah >= 0) al |= 0x80;
	jns kbd_handler__set_alt_bit
	cmp al, 0Bh					;   else if (al <= 0x0B)
	ja kbd_handler__store_char
	mov bx, 104Eh					;     al = alt_table[al]; /* DS:0x104E = alt-tast oversættelses-tabel for AL=0..0x0B */
	xlat byte ptr [bx]
	jmp short kbd_handler__store_char

kbd_handler__set_alt_bit:
	or al, KBD_RELEASE_BIT				;   al |= 0x80; /* marker som key-release-tegn */ }

kbd_handler__store_char:
	mov cs:[kbd_char_buffer], al			; kbd_char_buffer = al;
	mov dx, cs:[kbd_con_dest]			; dx = kbd_con_dest;
	cmp dx, 18h					; if (dx == 0x18) kbd_event_flag = 0xFF;
	jne kbd_handler__send_char_event
	mov cs:[kbd_event_flag], 0FFh

kbd_handler__send_char_event:
	call rtm_set_flag				; rtm_set_flag(dx);

kbd_handler__exit:
	jmp near ptr xios_isr_exit_dispatch		; return; /* ISR exit */

kbd_handler__handle_special_modifier:
	cmp al, 28h					; if (scancode == 0x28) goto handle_caps_lock;
	je kbd_handler__handle_caps_lock
	test cs:[kbd_raw_scancode], KBD_RELEASE_BIT	; if (key_up)
	je kbd_handler__set_shift_modifier
	not ah						;   kbd_shift_state &= ~ah;
	and cs:[kbd_shift_state], ah
	jmp short kbd_handler__done_modifier

kbd_handler__set_shift_modifier:
	or cs:[kbd_shift_state], ah			; else kbd_shift_state |= ah;
	jmp short kbd_handler__done_modifier

kbd_handler__handle_caps_lock:
	test cs:[kbd_raw_scancode], KBD_RELEASE_BIT	; if (!key_up) {
	jne kbd_handler__done_modifier
	xor cs:[kbd_lock_state], ah			;   kbd_lock_state ^= ah;
	cmp cs:[vmenu_active_flag], 0FFh		;   if (vmenu_active_flag != 0xFF)
	je kbd_handler__done_modifier
	call io_statline_clear				;     io_statline_clear(); }

kbd_handler__done_modifier:
	jmp short kbd_handler__exit			; return;
ENDIF

; --- Tastatur- og konsoldata (CS:0x103E..0x1059) ---
kbd_char_buffer         db 00h				; 0x103E (char lo)
kbd_char_buffer_hi      db 00h				; 0x103F (char hi / translated scan code)
kbd_prefix_char         db 00h				; 0x1040 (prefix character)
kbd_con_dest            dw 0005h			; RTM-flag destination for tastaturhændelse: 5=terminal, 0x18=diagnostik
kbd_event_flag          db 00h				; RTM-event semafor: 0xFF=hændelse afventer, 0=ingen
kbd_raw_scancode        db 00h				; Rå scan-kode fra tastatur (inden oversættelse)
kbd_shift_state         db 00h				; Shift-status bitmask (bit 0=L-shift, bit 1=R-shift)
kbd_lock_state          db 00h				; Lock-taster bitmask (bit 0=CapsLock, bit 1=NumLock)
kbd_prefix_flag         db 00h				; Forlænger-tast ventestatus (non-zero = næste scan-kode er prefixed)
kbd_alt_flag            db 00h				; Alt-tast trykt flag (non-zero = Alt nede)
IF HAS_V31_EXT
kbd_ext_prefix_flag     db 00h				; Udvidet tastatur-/muse-præfiksflag
ENDIF
kbd_special_keys_table:					; RC759 special/modifier scan-kode tabel
IF HAS_V31_EXT
	db 1Dh, '6', '*', '7', '('			; 5 modifier-scancodes i v3.1 (0x1D, 0x36, 0x2A, 0x37, 0x28)
kbd_alt_fkey_table:					; ALT + F-tast oversættelsestabel (21 bytes)
ELSE
	; 0x1D = afgrænsning; mellemliggende bytes = scan-koder for specialtaster med modifier
	db 1Dh, '6', '*', '7', '(', '#', '$', '%', '&', "'", '(', ')', '*', '+', ',', 1Dh
ENDIF
IF HAS_V31_EXT
	db 23h, 24h, 25h, 26h, 27h, 28h, 29h, 2Ah
	db 2Bh, 2Ch, 1Dh, 1Eh, 0Ch, 0Dh, 'j', 'k'
	db 10h, 11h, 12h, 'l', 'm'
ENDIF

; -----------------------------------------------------------------------------
; CRT Afbrydelsesrutine (IRST, Vektor 0x88)
; Intel 82730 IRST: 1987 Intel Microprocessor and Peripheral Handbook Vol. 2, kap. 7 p. 7-34
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf
; -----------------------------------------------------------------------------
crt_irst_isr:
IF NOT HAS_V31_EXT
	push ds
ENDIF
	call xios_switch_to_priv_stack			; Skift til intern XIOS stak
	cld

; CRT VSYNC/IRST afbrydelsesrutine (vektor 0x88): nulstiller IRST, sender CA,
; opdaterer evt. timer/system-tick flag 1 og kalder brugerens timer-hook.
crt_init_irst_ca:
	mov dx, PORT_CRT_RESET				; outw(PORT_CRT_RESET, ax); /* nulstil IRST */
	out dx, ax
	mov dx, PORT_CRT_CA				; outw(PORT_CRT_CA, ax); /* Channel Attention */
	out dx, ax
	inc cs:[crt_vsync_counter]			; crt_vsync_counter++;
	cmp cs:[crt_timer_flag], 0			; if (crt_timer_flag != 0) {
	je crt_init_irst_ca__check_system_tick
	mov dx, PORT_PCB_T1_CON
	cmp cs:[crt_timer_divider], 0			;   if (crt_timer_divider == 0) {
	jne crt_init_irst_ca__dec_timer_divider
	mov cs:[crt_timer_divider], 8			;     crt_timer_divider = 8;
	mov ax, 0C003h					;     outw(PORT_PCB_T1_CON, 0xC003); }
	out dx, ax

crt_init_irst_ca__dec_timer_divider:
	dec cs:[crt_timer_divider]			;   if (--crt_timer_divider == 0) {
	jne crt_init_irst_ca__check_system_tick
	mov ax, 0C002h					;     outw(PORT_PCB_T1_CON, 0xC002);
	out dx, ax
	dec cs:[crt_timer_flag]				;     crt_timer_flag--; } }

crt_init_irst_ca__check_system_tick:
	cmp cs:[xt_tick], 0				; if (xt_tick != 0)
	je crt_init_irst_ca__call_timer_hook
	mov dx, 1
	call rtm_set_flag				;   rtm_set_flag(1);

crt_init_irst_ca__call_timer_hook:
	call dword ptr cs:[xios_hook_timer_off]		; (*xios_hook_timer)();
	call eoi_helper					; eoi_helper();
	jmp near ptr xios_isr_exit_dispatch		; return; /* ISR exit */

; --- Special- og funktionstast scanningstabel (CS:10B1..10F6, 70 bytes) ---
; Tastenummer-opslagstabel til tastatur-dekodning (scannes med repne scasb ved CS:17E2)
; Reference: Piccoline Programmer's Guide v2, §4.1 Tastatur (p. 42-45)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=52
crt_timer_flag          db 00h				; 0x10B1: CRT timer aktiv flag
crt_timer_divider       db 00h				; 0x10B2: CRT timer divider (nedtæller fra 8)
crt_vsync_counter       db 00h				; 0x10B3: VSYNC / IRST tick tæller
	db 00h						; 0x10B4: reserveret / padding
key_scan_code_table:
	db ";<=>?@ABCDEFGHIJ"				; CS:10B5: 66 ASCII-tegn til ESC-sekvenser og tegnoversættelse
	db "KLMNOPQRSUVWXYZ"
	db "[\]^"
	db "abcdefghijklmnopqrstuvwxyz"
	db "{|}~T"
IF HAS_V31_EXT
	db "789-+456,1230.", 7, 0Bh, 0Eh, 0Fh, 10h, 11h, 12h
	db 13h, 14h, 15h, 16h, 17h, 18h, 19h, " !", '"', "#$%&"
	db 27h, 1Eh, 1Fh, "()*/:_", 1Ah, 1Bh, 1Ch, 1Dh, 60h, 5, 6
ENDIF

; Hent funktionstast-strengpointer (SI) og makslængde (CL) for tast AL på CCB BX.
fkey_get_str_ptr:
	mov si, [bx].XIOS_CCB.fkey_table		; si = bx->fkey_table;
IF HAS_V31_EXT
fkey_get_str_ptr__calc_offset_only:
ENDIF
	mov cl, 14h					; cl = 20; /* standard F-tast: 20 bytes */
	cmp al, 0Ch					; if (al >= 12) {
	jb fkey_get_str_ptr__calc_str_offset
	sub al, 0Ch					;   al -= 12;
	add si, 0F0h					;   si += 12 * 20;
	mov cl, 4					;   cl = 4; } /* kort tast: 4 bytes */

fkey_get_str_ptr__calc_str_offset:
	mul cl						; si += al * cl;
	add si, ax
	ret						; return (si, cl);

; INT 28h fn 15 (reserveret): returner ES:BX -> CCB's funktionstast-tabel.
int28_fn_15_reserved:
	call get_cur_process_ccb			; bx = get_cur_process_ccb();
IF HAS_V31_EXT
	mov ax, [bx].XIOS_CCB.fkey_table
	mov bx, ax
ELSE
	mov bx, [bx].XIOS_CCB.fkey_table		; bx = bx->fkey_table;
ENDIF
	push ds
	pop es						; es = ds;
	ret						; return es:bx;

IF HAS_V31_EXT
; INT 28h fn 57: Slå funktionstast CL op i aktuel CCB's funktionstast-tabel -> ES:SI, CL=længde.
int28_fn_57_lookup_fkey:
	call get_cur_process_ccb
	push es
	push ds
	pop es
	xchg al, cl
	mov di, offset key_scan_code_table
	mov dx, di
	mov cx, 75h
	repne scasb
	pop es
	jne int28_fn_57_lookup_fkey__ret
	dec di
	sub di, dx
	mov ax, di
	push bx
	push ax
	call int28_fn_15_reserved
	mov si, bx
	pop ax
	pop bx
	call fkey_get_str_ptr__calc_offset_only
int28_fn_57_lookup_fkey__ret:
	ret

fkey_get_str_ptr_v31:
	xchg al, cl
	mov di, offset key_scan_code_table
	mov dx, di
	mov cx, 75h
	repne scasb
	jne int28_fn_57_lookup_fkey__ret
	dec di
	sub di, dx
	mov ax, di
	jmp near ptr fkey_get_str_ptr
ENDIF

; DRI XIOS fn 3 (IO_CONST): delegerer til seriel RX-status.
io_const:
	jmp near ptr sio_check_rx_status		; return sio_check_rx_status();

; DRI XIOS fn 4 (IO_CONIN): læs tegn fra konsol DL (eller AUX hvis DL >= NUM_VIR_CONS).
io_conin:
	cmp dl, NUM_VIR_CONS				; if (dl < NUM_VIR_CONS) goto conin_valid_con;
	jb conin_valid_con
	jmp near ptr io_auxout_loop			; return io_auxout_loop();

; Håndter aktiv virtuel konsol-input: venter på tast, tolker specialtaster ('{'/'}'/'~') og F-taster.
conin_valid_con:
	mov bx, cs:[xios4_cur_window_ptr]
	cmp [bx].XIOS_CCB.esc_param_cnt, 0		; if (bx->esc_param_cnt == 0) {
	jne conin_valid_con__read_fkey_char

conin_valid_con__wait_key:
	push bx						;   do {
	mov dx, 5
	call rtm_timer_wait				;     rtm_timer_wait(5);
	pop bx
	mov ax, cs:[crt_blank_timeout_sec]
	mov cs:[crt_blank_countdown], ax		; genindlæs inaktivitetsnedtæller
	mov ax, word ptr cs:[kbd_char_buffer]		;     ax = kbd_char_buffer;
	test ah, ah					;   } while (ah == 0);
	je conin_valid_con__ret
	cmp al, 'z'					;   if (al == 'z') ww_full_window();
	je xios_handle_con_switch_key
	cmp al, '{'					;   if (al == '{') vir_con_switch();
	je xios_handle_vir_con_switch			; spring til virtuel konsol omskifter
	cmp al, '}'					;   if (al == '}') vmenu();
	je vmenu_display_menu_entry			; je target_7d
	cmp al, '~'					;   if (al == '~') screen_dump();
	jne conin_valid_con__skip_7e
	jmp near ptr screen_dump_to_printer		; jmp near target_7e

conin_valid_con__skip_7e:
IF HAS_V31_EXT
	cmp al, 75h
	jb conin_valid_con__check_charconv
IF NUM_VIR_CONS EQ 4
	sub al, 75h
ELSE
	and al, 0
ENDIF
ELSE
	cmp al, 'p'					;   if (al >= 'p')
	jb conin_valid_con__check_charconv
	and al, NUM_VIR_CONS - 1			;     return al & (NUM_VIR_CONS - 1);
ENDIF

conin_valid_con__ret:
	ret

conin_valid_con__check_charconv:
	test [bx].XIOS_CCB.flags, CCB_FLG_CHARCONV	; if (CHARCONV)
	je conin_valid_con__get_fkey_def
	mov bx, offset key_scan_code_table
	xlat byte ptr [bx]				;     return key_scan_code[al] | 0x80;
	xor ah, ah
	or al, 80h
	jmp short conin_valid_con__ret

conin_valid_con__get_fkey_def:
	call fkey_get_str_ptr				;   si = fkey_str, cl = len

conin_valid_con__store_fkey_ptr:
	mov [bx].XIOS_CCB.fkey_ptr, si			;   bx->fkey_ptr = si;
	mov [bx].XIOS_CCB.esc_param_cnt, cl		;   bx->esc_param_cnt = cl; }

conin_valid_con__read_fkey_char:
	mov si, [bx].XIOS_CCB.fkey_ptr			; al = *bx->fkey_ptr++;
	lodsb
	mov [bx].XIOS_CCB.fkey_ptr, si
	dec [bx].XIOS_CCB.esc_param_cnt			; bx->esc_param_cnt--;
	xor ah, ah
	or al, al					; if (al == 0) goto wait_key;
	jne conin_valid_con__ret
	mov [bx].XIOS_CCB.esc_param_cnt, al		;   bx->esc_param_cnt = 0;
	jmp short conin_valid_con__wait_key		;   goto wait_key;

; -----------------------------------------------------------------------------
; Sektion 3B.1: Konsol-switch (Chunk 1), Skærmtrimning og Konsol-opdatering (Chunk 2)
; (CS:118D..12A6, 282 bytes i XIOS1, 353 bytes i XIOS4)
; IO_SWITCH: DRI xios.a86 p. 49 + IO_STATLINE p. 50
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
; -----------------------------------------------------------------------------

IF NUM_VIR_CONS EQ 4
; Skift aktivt vindue til fuld skærm for nuværende virtuelle konsol ('z'-tast).
xios_handle_con_switch_key:				; XIOS4 konsol switch-tast
	mov dl, cs:[xios4_active_vir_con]		; ww_full_window(xios4_active_vir_con);
	call ww_full_window
	jmp short conin_valid_con__wait_key		; goto wait_key;

; Væk virtuel konsol-omskifter via RTM-flag 18h ('{'-tast).
xios_handle_vir_con_switch:				; XIOS4 virtuel konsol omskifter
	cmp cs:[xios4_vir_con_mode], 1			; if (xios4_vir_con_mode < 1) goto skip_switch;
	jc xios_handle_vir_con_switch__skip_switch
	call ccb_check_background_active		; if (ccb_check_background_active() != 0) goto skip_switch;
	jnz xios_handle_vir_con_switch__skip_switch
	mov cs:[xios4_vir_con_mode], 2			; xios4_vir_con_mode = 2;
	mov dx, 18h					; kbd_con_dest = 0x18;
	mov cs:[kbd_con_dest], dx
	mov cs:[kbd_event_flag], 0FFh			; kbd_event_flag = 0xFF;
	call rtm_set_flag				; rtm_set_flag(0x18);
	pushf
	call dword ptr cs:[sysdat_dispatcher]		; sysdat_dispatcher();
xios_handle_vir_con_switch__skip_switch:
	jmp near ptr conin_valid_con__wait_key		; goto wait_key;
ELSE
; 1-konsol: konsol-/vinduesskift er no-op, fortsæt tasteløkke.
xios_handle_con_switch_key:
	jmp short conin_valid_con__wait_key		; goto wait_key;

xios_handle_vir_con_switch:
	jmp near ptr conin_valid_con__wait_key		; goto wait_key;
ENDIF

IF NOT HAS_V31_EXT
vmenu_retry_delay:					; Fælles retur til menu-genopfriskning
	call rtm_delay_1_tick				; rtm_delay_1_tick();
ENDIF

; -----------------------------------------------------------------------------
; Skærmtrimningsmenu (VMenu / Display Trim Menu)
; Reference: Piccoline Programmer's Guide v2, §4.3 Skærmtrimning (p. 50-54)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=60
; -----------------------------------------------------------------------------
vmenu_display_menu_entry:				; / 000005C7
IF HAS_V31_EXT
	mov cx, offset vmenu_line_render_buffer
	mov dx, ds
	mov bx, cs:[xios4_cur_window_ptr]
	or byte ptr [bx].XIOS_CCB.flags, 20h
	mov word ptr cs:[crt_cursor_col_cache], 0FFFFh
	call ww_statline
	mov bp, es
	push cx
ELSE
	mov al, 0FFh					; if (xchg(vmenu_active_flag, 0xFF) == 0xFF)
	xchg cs:[vmenu_active_flag], al
	cmp al, 0FFh
	je vmenu_retry_delay				;   { rtm_delay_1_tick(); goto retry; }
	mov cs:[vmenu_saved_bx], bx			; vmenu_saved_bx = bx;
	mov cs:[vmenu_active_flag], al			; vmenu_active_flag = al;
	mov bp, es					; bp = es; /* gem es */
	push cx
ENDIF
	push ds
	pop es
	mov di, offset vmenu_line_render_buffer
	push di
IF HAS_V31_EXT
	mov al, byte ptr cs:[vmenu_statline_attr]
	xor ah, ah
	push cx
	mov cl, 8
	shl ax, cl
	db 05h, 20h, 00h				; add ax, 0020h
	pop cx
ELSE
	mov ax, 0820h					; Tegn+attribut: char=0x20 (mellemrum), attr=0x08
ENDIF
	mov cx, 50h					; 80 tegn/linje
	rep stosw					; blank linjebuffer (80 * 0x0820)
	pop di
	mov si, offset xios_vmenu_title			; vmenu titeltekst
	lodsb
	call vmenu_render_string			; tegn menutitel

vmenu_display_menu_entry__restart_items:
IF HAS_V31_EXT
	cmp word ptr cs:[crt_v31_geom_params + 0Ah], 0FFFFh
	jne vmenu_display_menu_entry__restart_alt
	mov si, offset vmenu_item_table_alt
	jmp near ptr vmenu_display_menu_entry__next_item
vmenu_display_menu_entry__restart_alt:
	mov si, offset vmenu_item_table
ELSE
	mov si, offset vmenu_item_table			; for (item in vmenu_item_table) {
ENDIF

vmenu_display_menu_entry__next_item:
	lodsw
	or ax, ax					;   if (item == 0) goto restart_items;
	je vmenu_display_menu_entry__restart_items
	xchg di, ax
	push si
	push di
	mov si, [di - 4]				;   tegn menupunkt-label
	lodsb
	mov di, offset vmenu_line_render_buf_mid
	call vmenu_render_string
	mov cx, 14h					;   memset_w(di, 0x0820, 20); /* ryd midterfelt */
	mov al, 20h
	rep stosw
	pop di
	mov bx, cs:[xios4_cur_window_ptr]		;   bx = cur_ccb;
	mov si, [di - 6]				;   val = cur_ccb[item->ccb_offset]
	mov bl, [bx + si]
	xor bh, bh
	shl bx, 1					;   bx = val * 2;
	pop si
	jmp short vmenu_display_menu_entry__show_value

vmenu_display_menu_entry__wrap_value_zero:
	xor bx, bx					;   bx = 0; /* wrap til 1. vaerdi */

vmenu_display_menu_entry__show_value:
	mov ax, [bx + di]				;   if ((si = item->values[bx/2]) == 0)
	or ax, ax
	je vmenu_display_menu_entry__wrap_value_zero	;     goto wrap_value_zero;
	push si
	push di
	mov si, ax
	mov al, [di - 7]
	mov di, offset vmenu_line_render_buf_end
	call vmenu_render_string			;   vmenu_render_string(buf_end, si, item->val_len);
	mov cx, 8					;   memset_w(di, 0x0820, 8);
	mov al, 20h
	rep stosw
	mov dx, cs:[kbd_con_dest]
	push bx
	mov es, bp
	call rtm_timer_wait				;   rtm_timer_wait(kbd_con_dest);
	mov bp, es
	push ds
	pop es
	pop bx
	pop di
	pop si
	mov ax, word ptr cs:[kbd_char_buffer]		;   ax = kbd_char_buffer;
	cmp ax, 0FF7Dh					;   if (ax == 0xFF7D) goto apply_item_and_exit; /* '}' */
	je vmenu_display_menu_entry__apply_item_and_exit
	cmp ax, word ptr 1Bh				;   if (ax == 0x1B) continue; /* ESC: naeste punkt */
	je vmenu_display_menu_entry__next_item
	cmp ax, word ptr 0Dh				;   if (ax == 0x0D) goto apply_item_next; /* CR: gem & naeste */
	je vmenu_display_menu_entry__apply_item_next
	cmp ax, word ptr 20h				;   if (ax != ' ') goto show_value;
	jne vmenu_display_menu_entry__show_value
	inc bx						;   bx += 2; goto show_value; /* SPACE: naeste vaerdi */
	inc bx
	jmp near ptr vmenu_display_menu_entry__show_value

vmenu_display_menu_entry__apply_item_next:
	call vmenu_exec_action				;   vmenu_exec_action();
	jmp near ptr vmenu_display_menu_entry__next_item	;  continue;

vmenu_display_menu_entry__apply_item_and_exit:
	call vmenu_exec_action				; vmenu_exec_action(); }
	mov es, bp
IF HAS_V31_EXT
	mov bx, cs:[xios4_cur_window_ptr]
	and byte ptr [bx].XIOS_CCB.flags, 0DFh
ENDIF
	mov cx, 0FFFFh
	call io_statline				; io_statline(0xFFFF);
	pop cx
	jmp near ptr io_conin				; return io_conin();

; Kald valgt menupunkts handler-rutine (index = BX/2 -> AX) på aktiv XIOS_CCB.
vmenu_exec_action:
	shr bx, 1					; ax = bx >> 1;
	xchg bx, ax
	push si
	mov bx, cs:[xios4_cur_window_ptr]		; bx = xios4_cur_window_ptr;
	call word ptr [di - 2]				; item->handler(bx, ax);
	pop si
	ret						; return;

; Skriv længde-præfikset streng (AL=længde, SI=tekst) med grøn/normal attr 08h til DI.
vmenu_render_string:
	cbw
	xchg cx, ax					; cx = (int8_t)al;
IF HAS_V31_EXT
	mov ah, byte ptr cs:[vmenu_statline_attr]
ELSE
	mov ah, 8					; ah = 0x08; /* attribut */
ENDIF

vmenu_render_string__char_loop:
	lodsb						; while (cx--) { *di++ = (0x08 << 8) | *si++; }
	stosw
	loop vmenu_render_string__char_loop
	ret						; return;

; VMenu punkt 1: skift markørblink og opdatér 82730-registre.
vmenu_action_item_1:
	mov [bx].XIOS_CCB.blink_flag, al		; bx->blink_flag = al;
	jmp near ptr crt_load_cursor_hardware_regs	; return crt_load_cursor_hardware_regs(bx);

; VMenu punkt 2: sæt markørhøjde (AL = startlinje, bundlinje = 0Ah).
vmenu_action_item_2:
	mov ch, al					; cx = (al << 8) | 0x0A;
IF HAS_V31_EXT
	mov cl, byte ptr cs:[crt_v31_geom_params + 01h]
ELSE
	mov cl, 0Ah
ENDIF

vmenu_set_cursor_lines:
	mov word ptr [bx].XIOS_CCB.cursor_lines, cx	; bx->cursor_lines = cx;
	jmp near ptr crt_load_cursor_hardware_regs	; return crt_load_cursor_hardware_regs(bx);

; VMenu punkt 3: vælg rulningsmodus / alternativt tegnsæt.
vmenu_action_item_3:
	mov [bx].XIOS_CCB.scroll_mode, al		; bx->scroll_mode = al;
	mov cs:[xios_crt_font_alt_flag], al		; xios_crt_font_alt_flag = al;
	ret						; return;

; VMenu punkt 4: skift videomodus på aktiv XIOS_CCB.
vmenu_action_item_4:
	mov [bx].XIOS_CCB.video_mode, al		; bx->video_mode = al;
	ret						; return;

; -----------------------------------------------------------------------------
; Chunk 2: Opdatering af virtuel konsolindeks-mapping (CS:1288)
; -----------------------------------------------------------------------------
vmenu_action_item_5:
	push bx
	push cx
	xor ah, ah
	mov bx, offset ccb_console_0			; Konsol 0 CCB: ccb0->blank_timeout = al;
	mov [bx].XIOS_CCB.blank_timeout, al
IF NUM_VIR_CONS EQ 4
	mov bx, offset ccb_console_1			; Konsol 1 CCB: ccb1->blank_timeout = al;
	mov [bx].XIOS_CCB.blank_timeout, al
	mov bx, offset ccb_console_2			; Konsol 2 CCB: ccb2->blank_timeout = al;
	mov [bx].XIOS_CCB.blank_timeout, al
	mov bx, offset ccb_console_3			; Konsol 3 CCB: ccb3->blank_timeout = al;
	mov [bx].XIOS_CCB.blank_timeout, al
ENDIF
	mov bx, ax
	mov cl, 4
	shl bx, cl
	sub bx, ax					; bx = al * 15
	mov cl, 2
	shl bx, cl					; bx = al * 60 (sekunder i timeout)
	mov cs:[crt_blank_timeout_sec], bx		; crt_blank_timeout_sec = bx;
	mov cs:[crt_blank_countdown], bx		; crt_blank_countdown = bx;
	pop cx
	pop bx
	ret						; return;

