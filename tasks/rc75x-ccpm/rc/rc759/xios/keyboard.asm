; =============================================================================
; RC759 Piccoline XIOS — Modul KEYBOARD: Tastatur-ISR, Konsol-status/input & Skærmtrimning-menu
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

PUBLIC conin_valid_con
PUBLIC crt_timer_flag
PUBLIC crt_vsync_counter
PUBLIC fkey_get_str_ptr
PUBLIC int28_fn_15_reserved
PUBLIC io_conin
PUBLIC io_const
PUBLIC kbd_char_buffer
PUBLIC kbd_event_flag
PUBLIC kbd_lock_state
PUBLIC kbd_prefix_char
PUBLIC kbd_prefix_flag
PUBLIC key_scan_code_table
PUBLIC vmenu_action_item_1
PUBLIC vmenu_action_item_2
PUBLIC vmenu_action_item_3
PUBLIC vmenu_action_item_4
PUBLIC vmenu_action_item_5
PUBLIC vmenu_set_cursor_lines
IF NUM_VIR_CONS EQ 4
    PUBLIC kbd_con_dest
ENDIF

XIOS SEGMENT BYTE PUBLIC 'CODE'
    ASSUME CS:XIOS_GRP, DS:XIOS_GRP
    EXTRN ccb_console_0:NEAR
    EXTRN crt_82730_cb_status:BYTE
    EXTRN crt_blank_countdown:WORD
    EXTRN crt_blank_timeout_sec:WORD
    EXTRN crt_is_blanked_flag:BYTE
    EXTRN crt_load_cursor_hardware_regs:NEAR
    EXTRN crt_unblank_screen:NEAR
    EXTRN eoi_helper:NEAR
    EXTRN get_cur_process_ccb:NEAR
    EXTRN io_auxout_loop:NEAR
    EXTRN io_statline:NEAR
    EXTRN io_statline_clear:NEAR
    EXTRN kbd_ctrl_translate_table:BYTE
    EXTRN kbd_shift_translate_table:BYTE
    EXTRN kbd_translate_table:BYTE
    EXTRN mouse_process_packet_byte:NEAR
    EXTRN rtm_delay_1_tick:NEAR
    EXTRN rtm_set_flag:NEAR
    EXTRN rtm_timer_wait:NEAR
    EXTRN screen_dump_to_printer:NEAR
    EXTRN sio_check_rx_status:NEAR
    EXTRN vmenu_active_flag:BYTE
    EXTRN vmenu_item_table:WORD
    EXTRN vmenu_line_render_buf_end:BYTE
    EXTRN vmenu_line_render_buf_mid:BYTE
    EXTRN vmenu_line_render_buffer:BYTE
    EXTRN vmenu_saved_bx:WORD
    EXTRN xios4_cur_window_ptr:WORD
    EXTRN xios_crt_font_alt_flag:BYTE
    EXTRN xios_diag_enter_menu:NEAR
    EXTRN xios_hook_timer_off:WORD
    EXTRN xios_isr_exit_dispatch:NEAR
    EXTRN xios_switch_to_priv_stack:NEAR
    EXTRN xios_vmenu_title:BYTE
    EXTRN xt_tick:BYTE
IF NUM_VIR_CONS EQ 4
    EXTRN ccb_check_background_active:NEAR
    EXTRN ccb_console_1:NEAR
    EXTRN ccb_console_2:NEAR
    EXTRN ccb_console_3:NEAR
    EXTRN sysdat_dispatcher:WORD
    EXTRN ww_full_window:NEAR
    EXTRN xios4_active_vir_con:BYTE
    EXTRN xios4_vir_con_mode:BYTE
ENDIF

; -----------------------------------------------------------------------------
; Sektion 3A: Tastatur-ISR, CRT-ISR, Konsol-status og Konsol-input (CS:0EF4..118D)
; Fælles implementering for XIOS1 og XIOS4 (666 bytes kode & datatabeller)
; DRI: xios.a86 p. 17-28 (Interrupt Handlers) + p. 28-55 (Character I/O)
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
; -----------------------------------------------------------------------------

kbd_handler:				; / 000002F3
	call xios_switch_to_priv_stack	; Skift til intern XIOS stak
	cmp byte ptr cs:[crt_is_blanked_flag], 0FFh	; Skærm slukket / blanked pga. inaktivitet?
	jne kbd_handler__kbd_not_disabled
	call crt_unblank_screen		; Væk skærmen igen

kbd_handler__kbd_not_disabled:
	push ds
	pop es
	call eoi_helper			; Send EOI til 8259 PIC
	in al, PORT_KBD_DATA		; Læs scancode fra tastatur-port (0x20)
	mov byte ptr cs:[kbd_raw_scancode], al	; Gem rå scancode
	cmp byte ptr cs:[kbd_prefix_flag], 0FFh
	jne kbd_handler__check_mouse_packet
	test al, KBD_RELEASE_BIT
	jne kbd_handler__check_scancode_valid
	mov byte ptr cs:[kbd_prefix_flag], 0
	mov bx, offset kbd_translate_table	; kbd_translate_table
	xlat byte ptr [bx]
	mov byte ptr cs:[kbd_prefix_char], al
	mov dx, 13h
	call rtm_set_flag
	jmp near ptr kbd_handler__exit

kbd_handler__check_mouse_packet:
	cmp byte ptr cs:[kbd_alt_flag], 0FFh
	jne kbd_handler__check_mouse_prefix
	mov byte ptr cs:[kbd_alt_flag], 0
	call mouse_process_packet_byte
	jmp near ptr kbd_handler__exit

kbd_handler__check_mouse_prefix:
	cmp al, KBD_SCAN_ALT OR KBD_RELEASE_BIT	; Alt key-up scancode (0xE3)
	jne kbd_handler__check_diag_keys
	mov byte ptr cs:[kbd_alt_flag], 0FFh
	jmp near ptr kbd_handler__exit

kbd_handler__check_diag_keys:
	cmp al, 0Eh
	jne kbd_handler__check_scancode_valid
	test byte ptr cs:[kbd_shift_state], KBD_SHIFT_CTRL
	je kbd_handler__check_scancode_valid
	test byte ptr cs:[kbd_shift_state], KBD_SHIFT_ALT
	je kbd_handler__check_scancode_valid
	mov bx, offset crt_82730_cb_status
	jmp near ptr xios_diag_enter_menu
	; Unåelig rest i originalbinæren (sandsynligvis efterladt debug-trap
	; efter jmp xios_diag_enter_menu blev indsat), bevaret for 100% byte-match.
	db 0CCh				; int 3
	jmp near ptr kbd_handler__exit

kbd_handler__check_scancode_valid:
	and al, 7Fh
	cmp al, KBD_SCAN_MAX		; max. gyldig scancode
	jle kbd_handler__check_special_keys
	jmp near ptr kbd_handler__exit

kbd_handler__check_special_keys:
	mov cx, 5
	mov ah, 2
	mov bx, offset kbd_special_keys_table

kbd_handler__special_keys_loop:
	cmp al, byte ptr [bx]
	jne kbd_handler__next_special_key
	jmp near ptr kbd_handler__handle_special_modifier

kbd_handler__next_special_key:
	shl ah, 1
	inc bx
	loop kbd_handler__special_keys_loop
	mov al, byte ptr cs:[kbd_raw_scancode]
	or al, al
	jns kbd_handler__translate_normal_key
	jmp near ptr kbd_handler__exit

kbd_handler__translate_normal_key:
	mov bx, offset kbd_ctrl_translate_table	; kbd_shift_translate_table
	test byte ptr cs:[kbd_shift_state], KBD_SHIFT_CTRL
	jne kbd_handler__do_translate
	mov bx, offset kbd_shift_translate_table	; kbd_ctrl_translate_table
	test byte ptr cs:[kbd_shift_state], KBD_SHIFT_SHIFTS
	jne kbd_handler__do_translate
	mov bx, offset kbd_translate_table	; kbd_translate_table

kbd_handler__do_translate:
	xlat byte ptr [bx]
	cmp al, 0FFh
	je kbd_handler__exit
	cbw
	mov byte ptr cs:[kbd_char_buffer_hi], ah
	test byte ptr cs:[kbd_lock_state], KBD_LOCK_CAPS
	je kbd_handler__check_alt_modifier
	cmp al, '~'
	ja kbd_handler__check_alt_modifier
	cmp al, 'a'
	jae kbd_handler__toggle_caps_case
	cmp al, '^'
	ja kbd_handler__check_alt_modifier
	cmp al, 'A'
	jb kbd_handler__check_alt_modifier

kbd_handler__toggle_caps_case:
	xor al, 20h

kbd_handler__check_alt_modifier:
	and al, 7Fh
	test byte ptr cs:[kbd_shift_state], KBD_SHIFT_ALT
	je kbd_handler__store_char
	test ah, ah
	jns kbd_handler__set_alt_bit
	cmp al, 0Bh
	ja kbd_handler__store_char
	mov bx, 104Eh			; DS:0x104E = alt-tast oversættelses-tabel for AL=0..0x0B
	xlat byte ptr [bx]
	jmp short kbd_handler__store_char

kbd_handler__set_alt_bit:
	or al, KBD_RELEASE_BIT		; marker som key-release-tegn

kbd_handler__store_char:
	mov byte ptr cs:[kbd_char_buffer], al
	mov dx, word ptr cs:[kbd_con_dest]
	cmp dx, 18h
	jne kbd_handler__send_char_event
	mov byte ptr cs:[kbd_event_flag], 0FFh

kbd_handler__send_char_event:
	call rtm_set_flag

kbd_handler__exit:
	jmp near ptr xios_isr_exit_dispatch

kbd_handler__handle_special_modifier:
	cmp al, 28h
	je kbd_handler__handle_caps_lock
	test byte ptr cs:[kbd_raw_scancode], KBD_RELEASE_BIT
	je kbd_handler__set_shift_modifier
	not ah
	and byte ptr cs:[kbd_shift_state], ah
	jmp short kbd_handler__done_modifier

kbd_handler__set_shift_modifier:
	or byte ptr cs:[kbd_shift_state], ah
	jmp short kbd_handler__done_modifier

kbd_handler__handle_caps_lock:
	test byte ptr cs:[kbd_raw_scancode], KBD_RELEASE_BIT
	jne kbd_handler__done_modifier
	xor byte ptr cs:[kbd_lock_state], ah
	cmp byte ptr cs:[vmenu_active_flag], 0FFh
	je kbd_handler__done_modifier
	call io_statline_clear

kbd_handler__done_modifier:
	jmp short kbd_handler__exit

; --- Tastatur- og konsoldata (CS:0x103E..0x1059) ---
kbd_char_buffer         db 00h		; 0x103E (char lo)
kbd_char_buffer_hi      db 00h		; 0x103F (char hi / translated scan code)
kbd_prefix_char         db 00h		; 0x1040 (prefix character)
kbd_con_dest            dw 0005h	; RTM-flag destination for tastaturhændelse: 5=terminal, 0x18=diagnostik
kbd_event_flag          db 00h		; RTM-event semafor: 0xFF=hændelse afventer, 0=ingen
kbd_raw_scancode        db 00h		; Rå scan-kode fra tastatur (inden oversættelse)
kbd_shift_state         db 00h		; Shift-status bitmask (bit 0=L-shift, bit 1=R-shift)
kbd_lock_state          db 00h		; Lock-taster bitmask (bit 0=CapsLock, bit 1=NumLock)
kbd_prefix_flag         db 00h		; Forlænger-tast ventestatus (non-zero = næste scan-kode er prefixed)
kbd_alt_flag            db 00h		; Alt-tast trykt flag (non-zero = Alt nede)
kbd_special_keys_table:			; RC759 special/modifier scan-kode tabel (16 bytes)
	; 0x1D = afgrænsning; mellemliggende bytes = scan-koder for specialtaster med modifier
	db 1Dh, '6', '*', '7', '(', '#', '$', '%', '&', "'", '(', ')', '*', '+', ',', 1Dh

; -----------------------------------------------------------------------------
; CRT Afbrydelsesrutine (IRST, Vektor 0x88)
; Intel 82730 IRST: 1987 Intel Microprocessor and Peripheral Handbook Vol. 2, kap. 7 p. 7-34
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf
; -----------------------------------------------------------------------------
	push ds
	call xios_switch_to_priv_stack
	cld

; CRT VSYNC/IRST afbrydelsesrutine (vektor 0x88): nulstiller IRST, sender CA,
; opdaterer evt. timer/system-tick flag 1 og kalder brugerens timer-hook.
crt_init_irst_ca:
	mov dx, PORT_CRT_RESET
	out dx, ax
	mov dx, PORT_CRT_CA
	out dx, ax
	inc byte ptr cs:[crt_vsync_counter]
	cmp byte ptr cs:[crt_timer_flag], 0
	je crt_init_irst_ca__check_system_tick
	mov dx, PORT_PCB_T1_CON
	cmp byte ptr cs:[crt_timer_divider], 0
	jne crt_init_irst_ca__dec_timer_divider
	mov byte ptr cs:[crt_timer_divider], 8
	mov ax, 0C003h
	out dx, ax

crt_init_irst_ca__dec_timer_divider:
	dec byte ptr cs:[crt_timer_divider]
	jne crt_init_irst_ca__check_system_tick
	mov ax, 0C002h
	out dx, ax
	dec byte ptr cs:[crt_timer_flag]

crt_init_irst_ca__check_system_tick:
	cmp byte ptr cs:[xt_tick], 0
	je crt_init_irst_ca__call_timer_hook
	mov dx, 1
	call rtm_set_flag

crt_init_irst_ca__call_timer_hook:
	call dword ptr cs:[xios_hook_timer_off]
	call eoi_helper
	jmp near ptr xios_isr_exit_dispatch

; --- Special- og funktionstast scanningstabel (CS:10B1..10F6, 70 bytes) ---
; Tastenummer-opslagstabel til tastatur-dekodning (scannes med repne scasb ved CS:17E2)
; Reference: Piccoline Programmer's Guide v2, §4.1 Tastatur (p. 42-45)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=52
crt_timer_flag          db 00h		; 0x10B1: CRT timer aktiv flag
crt_timer_divider       db 00h		; 0x10B2: CRT timer divider (nedtæller fra 8)
crt_vsync_counter       db 00h		; 0x10B3: VSYNC / IRST tick tæller
	db 00h				; 0x10B4: reserveret / padding
key_scan_code_table     db ";<=>?@ABCDEFGHIJ"	; CS:10B5: 66 ASCII-tegn til ESC-sekvenser og tegnoversættelse
	db "KLMNOPQRSUVWXYZ"
	db "[\]^"
	db "abcdefghijklmnopqrstuvwxyz"
	db "{|}~T"

; Hent funktionstast-strengpointer (SI) og makslængde (CL) for tast AL på CCB BX.
fkey_get_str_ptr:
	mov si, word ptr [bx + CCB_FKEY_TABLE]
	mov cl, 14h
	cmp al, 0Ch
	jb fkey_get_str_ptr__calc_str_offset
	sub al, 0Ch
	add si, 0F0h
	mov cl, 4

fkey_get_str_ptr__calc_str_offset:
	mul cl
	add si, ax
	ret

; INT 28h fn 15 (reserveret): returner ES:BX -> CCB's funktionstast-tabel.
int28_fn_15_reserved:
	call get_cur_process_ccb
	mov bx, word ptr [bx + CCB_FKEY_TABLE]
	push ds
	pop es
	ret

; DRI XIOS fn 3 (IO_CONST): delegerer til seriel RX-status.
io_const:
	jmp near ptr sio_check_rx_status

; DRI XIOS fn 4 (IO_CONIN): læs tegn fra konsol DL (eller AUX hvis DL >= NUM_VIR_CONS).
io_conin:
	cmp dl, NUM_VIR_CONS
	jb conin_valid_con
	jmp near ptr io_auxout_loop

; Håndter aktiv virtuel konsol-input: venter på tast, tolker specialtaster ('{'/'}'/'~') og F-taster.
conin_valid_con:
	mov bx, word ptr cs:[xios4_cur_window_ptr]
	cmp byte ptr [bx + CCB_ESC_PARAM_CNT], 0
	jne conin_valid_con__read_fkey_char

conin_valid_con__wait_key:
	push bx
	mov dx, 5
	call rtm_timer_wait
	pop bx
	mov ax, word ptr cs:[crt_blank_timeout_sec]
	mov word ptr cs:[crt_blank_countdown], ax	; genindlæs inaktivitetsnedtæller
	mov ax, word ptr cs:[kbd_char_buffer]
	test ah, ah
	je conin_valid_con__ret
	cmp al, 'z'
	je xios_handle_con_switch_key
	cmp al, '{'
	je xios_handle_vir_con_switch	; spring til virtuel konsol omskifter
	cmp al, '}'
	je vmenu_display_menu_entry	; je target_7d
	cmp al, '~'
	jne conin_valid_con__skip_7e
	jmp near ptr screen_dump_to_printer	; jmp near target_7e

conin_valid_con__skip_7e:
	cmp al, 'p'
	jb conin_valid_con__check_charconv
	and al, NUM_VIR_CONS - 1

conin_valid_con__ret:
	ret

conin_valid_con__check_charconv:
	test word ptr [bx + CCB_FLAGS], CCB_FLG_CHARCONV
	je conin_valid_con__get_fkey_def
	mov bx, offset key_scan_code_table
	xlat byte ptr [bx]
	xor ah, ah
	or al, 80h
	jmp short conin_valid_con__ret

conin_valid_con__get_fkey_def:
	call fkey_get_str_ptr

conin_valid_con__store_fkey_ptr:
	mov word ptr [bx + 78h], si
	mov byte ptr [bx + CCB_ESC_PARAM_CNT], cl

conin_valid_con__read_fkey_char:
	mov si, word ptr [bx + 78h]
	lodsb
	mov word ptr [bx + 78h], si
	dec byte ptr [bx + CCB_ESC_PARAM_CNT]
	xor ah, ah
	or al, al
	jne conin_valid_con__ret
	mov byte ptr [bx + CCB_ESC_PARAM_CNT], al
	jmp short conin_valid_con__wait_key

; -----------------------------------------------------------------------------
; Sektion 3B.1: Konsol-switch (Chunk 1), Skærmtrimning og Konsol-opdatering (Chunk 2)
; (CS:118D..12A6, 282 bytes i XIOS1, 353 bytes i XIOS4)
; IO_SWITCH: DRI xios.a86 p. 49 + IO_STATLINE p. 50
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
; -----------------------------------------------------------------------------

IF NUM_VIR_CONS EQ 4
; Skift aktivt vindue til fuld skærm for nuværende virtuelle konsol ('z'-tast).
xios_handle_con_switch_key:		; XIOS4 konsol switch-tast
	mov dl, byte ptr cs:[xios4_active_vir_con]
	call ww_full_window
	jmp short conin_valid_con__wait_key

; Væk virtuel konsol-omskifter via RTM-flag 18h ('{'-tast).
xios_handle_vir_con_switch:		; XIOS4 virtuel konsol omskifter
	cmp byte ptr cs:[xios4_vir_con_mode], 1
	jc xios_handle_vir_con_switch__skip_switch
	call ccb_check_background_active
	jnz xios_handle_vir_con_switch__skip_switch
	mov byte ptr cs:[xios4_vir_con_mode], 2
	mov dx, 18h
	mov word ptr cs:[kbd_con_dest], dx
	mov byte ptr cs:[kbd_event_flag], 0FFh
	call rtm_set_flag
	pushf
	call dword ptr cs:[sysdat_dispatcher]
xios_handle_vir_con_switch__skip_switch:
	jmp near ptr conin_valid_con__wait_key
ELSE
; 1-konsol: konsol-/vinduesskift er no-op, fortsæt tasteløkke.
xios_handle_con_switch_key:
	jmp short conin_valid_con__wait_key

xios_handle_vir_con_switch:
	jmp near ptr conin_valid_con__wait_key
ENDIF

vmenu_retry_delay:			; Fælles retur til menu-genopfriskning
	call rtm_delay_1_tick

; -----------------------------------------------------------------------------
; Skærmtrimningsmenu (VMenu / Display Trim Menu)
; Reference: Piccoline Programmer's Guide v2, §4.3 Skærmtrimning (p. 50-54)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=60
; -----------------------------------------------------------------------------
vmenu_display_menu_entry:		; / 000005C7
	mov al, 0FFh
	xchg byte ptr cs:[vmenu_active_flag], al
	cmp al, 0FFh
	je vmenu_retry_delay
	mov word ptr cs:[vmenu_saved_bx], bx
	mov byte ptr cs:[vmenu_active_flag], al
	mov bp, es
	push cx
	push ds
	pop es
	mov di, offset vmenu_line_render_buffer
	push di
	mov ax, 0820h			; Tegn+attribut: char=0x20 (mellemrum), attr=0x08
	mov cx, 50h			; 80 tegn/linje
	rep stosw
	pop di
	mov si, offset xios_vmenu_title	; vmenu titeltekst
	lodsb
	call vmenu_render_string

vmenu_display_menu_entry__restart_items:
	mov si, offset vmenu_item_table	; pointer til menupunkt-tabel

vmenu_display_menu_entry__next_item:
	lodsw
	or ax, ax
	je vmenu_display_menu_entry__restart_items
	xchg di, ax
	push si
	push di
	mov si, word ptr [di - 4]
	lodsb
	mov di, offset vmenu_line_render_buf_mid
	call vmenu_render_string
	mov cx, 14h
	mov al, 20h
	rep stosw
	pop di
	mov bx, word ptr cs:[xios4_cur_window_ptr]
	mov si, word ptr [di - 6]
	mov bl, byte ptr [bx + si]
	xor bh, bh
	shl bx, 1
	pop si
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
	mov al, byte ptr [di - 7]
	mov di, offset vmenu_line_render_buf_end
	call vmenu_render_string
	mov cx, 8
	mov al, 20h
	rep stosw
	mov dx, word ptr cs:[kbd_con_dest]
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
	cmp ax, 0FF7Dh
	je vmenu_display_menu_entry__apply_item_and_exit
	cmp ax, word ptr 1Bh
	je vmenu_display_menu_entry__next_item
	cmp ax, word ptr 0Dh
	je vmenu_display_menu_entry__apply_item_next
	cmp ax, word ptr 20h
	jne vmenu_display_menu_entry__show_value
	inc bx
	inc bx
	jmp near ptr vmenu_display_menu_entry__show_value

vmenu_display_menu_entry__apply_item_next:
	call vmenu_exec_action
	jmp near ptr vmenu_display_menu_entry__next_item

vmenu_display_menu_entry__apply_item_and_exit:
	call vmenu_exec_action
	mov es, bp
	mov cx, 0FFFFh
	call io_statline
	pop cx
	jmp near ptr io_conin

; Kald valgt menupunkts handler-rutine (index = BX/2 -> AX) på aktiv CCB.
vmenu_exec_action:
	shr bx, 1
	xchg bx, ax
	push si
	mov bx, word ptr cs:[xios4_cur_window_ptr]
	call word ptr [di - 2]
	pop si
	ret

; Skriv længde-præfikset streng (AL=længde, SI=tekst) med grøn/normal attr 08h til DI.
vmenu_render_string:
	cbw
	xchg cx, ax
	mov ah, 8

vmenu_render_string__char_loop:
	lodsb
	stosw
	loop vmenu_render_string__char_loop
	ret

; VMenu punkt 1: skift markørblink og opdatér 82730-registre.
vmenu_action_item_1:
	mov byte ptr [bx + CCB_BLINK_FLAG], al
	jmp near ptr crt_load_cursor_hardware_regs

; VMenu punkt 2: sæt markørhøjde (AL = startlinje, bundlinje = 0Ah).
vmenu_action_item_2:
	mov ch, al
	mov cl, 0Ah

vmenu_set_cursor_lines:
	mov word ptr [bx + CCB_CURSOR_LINES], cx
	jmp near ptr crt_load_cursor_hardware_regs

; VMenu punkt 3: vælg rulningsmodus / alternativt tegnsæt.
vmenu_action_item_3:
	mov byte ptr [bx + CCB_SCROLL_MODE], al
	mov byte ptr cs:[xios_crt_font_alt_flag], al
	ret

; VMenu punkt 4: skift videomodus på aktiv CCB.
vmenu_action_item_4:
	mov byte ptr [bx + CCB_VIDEO_MODE], al
	ret

; -----------------------------------------------------------------------------
; Chunk 2: Opdatering af virtuel konsolindeks-mapping (CS:1288)
; -----------------------------------------------------------------------------
vmenu_action_item_5:
	push bx
	push cx
	xor ah, ah
	mov bx, offset ccb_console_0	; Konsol 0 CCB
	mov byte ptr [bx + CCB_BLANK_TIMEOUT], al
IF NUM_VIR_CONS EQ 4
	mov bx, offset ccb_console_1	; Konsol 1 CCB
	mov byte ptr [bx + CCB_BLANK_TIMEOUT], al
	mov bx, offset ccb_console_2	; Konsol 2 CCB
	mov byte ptr [bx + CCB_BLANK_TIMEOUT], al
	mov bx, offset ccb_console_3	; Konsol 3 CCB
	mov byte ptr [bx + CCB_BLANK_TIMEOUT], al
ENDIF
	mov bx, ax
	mov cl, 4
	shl bx, cl
	sub bx, ax			; bx = al * 15
	mov cl, 2
	shl bx, cl			; bx = al * 60 (sekunder i timeout)
	mov word ptr cs:[crt_blank_timeout_sec], bx
	mov word ptr cs:[crt_blank_countdown], bx
	pop cx
	pop bx
	ret




XIOS ENDS
END
