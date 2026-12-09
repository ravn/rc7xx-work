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

kbd_handler:				; 07A93 / 000002F3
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
	db 0CCh				; int3 padding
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
	or al, al			; 07B2F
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
	push ds				; 07BF9
	call xios_switch_to_priv_stack	; 07BFA
	cld				; 07BFD

crt_init_irst_ca:			; 07BFE
	mov dx, PORT_CRT_RESET		; 07BFE
	out dx, ax			; 07C01
	mov dx, PORT_CRT_CA		; 07C02
	out dx, ax			; 07C05
	inc byte ptr cs:[crt_vsync_counter]	; 07C06
	cmp byte ptr cs:[crt_timer_flag], 0	; 07C0B
	je crt_init_irst_ca__check_system_tick	; 07C11
	mov dx, PORT_PCB_T1_CON		; 07C13
	cmp byte ptr cs:[crt_timer_divider], 0	; 07C16
	jne crt_init_irst_ca__dec_timer_divider	; 07C1C
	mov byte ptr cs:[crt_timer_divider], 8	; 07C1E
	mov ax, 0C003h			; 07C24
	out dx, ax			; 07C27

crt_init_irst_ca__dec_timer_divider:
	dec byte ptr cs:[crt_timer_divider]	; 07C28
	jne crt_init_irst_ca__check_system_tick	; 07C2D
	mov ax, 0C002h			; 07C2F
	out dx, ax			; 07C32
	dec byte ptr cs:[crt_timer_flag]	; 07C33

crt_init_irst_ca__check_system_tick:
	cmp byte ptr cs:[xt_tick], 0	; 07C38
	je crt_init_irst_ca__call_timer_hook	; 07C3E
	mov dx, 1			; 07C40
	call rtm_set_flag		; 07C43

crt_init_irst_ca__call_timer_hook:
	call dword ptr cs:[xios_hook_timer_off]	; 07C46
	call eoi_helper			; 07C4B
	jmp near ptr xios_isr_exit_dispatch	; 07C4E

; --- Special- og funktionstast scanningstabel (CS:10B1..10F6, 70 bytes) ---
; Tastenummer-opslagstabel til tastatur-dekodning (scannes med repne scasb ved CS:17E2)
; Reference: Piccoline Programmer's Guide v2, §4.1 Tastatur (p. 42-45)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=52
crt_timer_flag          db 00h		; 0x10B1: CRT timer aktiv flag
crt_timer_divider       db 00h		; 0x10B2: CRT timer divider (nedtæller fra 8)
crt_vsync_counter       db 00h		; 0x10B3: VSYNC / IRST tick tæller
	db 00h				; 0x10B4: reserveret / padding
key_scan_code_table     db ";<=>?@ABCDEFGHIJ"	; 07C55 (CS:10B5: 66 ASCII-tegn til ESC-sekvenser og tegnoversættelse)
	db "KLMNOPQRSUVWXYZ"
	db "[\]^"
	db "abcdefghijklmnopqrstuvwxyz"
	db "{|}~T"

fkey_get_str_ptr:			; 07C97
	mov si, word ptr [bx + CCB_FKEY_TABLE]	; 07C97
	mov cl, 14h			; 07C9A
	cmp al, 0Ch			; 07C9C
	jb fkey_get_str_ptr__calc_str_offset	; 07C9E
	sub al, 0Ch			; 07CA0
	add si, 0F0h			; 07CA2
	mov cl, 4			; 07CA6

fkey_get_str_ptr__calc_str_offset:
	mul cl				; 07CA8  F6 E1
	add si, ax			; 07CAA
	ret				; 07CAC

int28_fn_15_reserved:			; 07CAD
	call get_cur_process_ccb	; 07CAD
	mov bx, word ptr [bx + CCB_FKEY_TABLE]	; 07CB0
	push ds				; 07CB3
	pop es				; 07CB4
	ret				; 07CB5

io_const:				; 07CB6
	jmp near ptr sio_check_rx_status	; 07CB6

io_conin:
	cmp dl, NUM_VIR_CONS		; 07CB9
	jb conin_valid_con		; 07CBC
	jmp near ptr io_auxout_loop	; 07CBE

conin_valid_con:
	mov bx, word ptr cs:[xios4_cur_window_ptr]	; 07CC1
	cmp byte ptr [bx + CCB_ESC_PARAM_CNT], 0	; 07CC6
	jne conin_valid_con__read_fkey_char	; 07CCA

conin_valid_con__wait_key:
	push bx				; 07CCC
	mov dx, 5			; 07CCD
	call rtm_timer_wait		; 07CD0
	pop bx				; 07CD3
	mov ax, word ptr cs:[crt_blank_timeout_sec]	; 07CD4
	mov word ptr cs:[crt_blank_countdown], ax	; 07CD8 (genindlæs inaktivitetsnedtæller)
	mov ax, word ptr cs:[kbd_char_buffer]	; 07CDC
	test ah, ah			; 07CE0
	je conin_valid_con__ret		; 07CE2
	cmp al, 'z'			; 07CE4
	je xios_handle_con_switch_key	; 07CE6
	cmp al, '{'			; 07CE8
	je xios_handle_vir_con_switch	; 07CEA (spring til virtuel konsol omskifter)
	cmp al, '}'			; 07CEC
	je vmenu_display_menu_entry	; 07CEE (je target_7d)
	cmp al, '~'			; 07CF0
	jne conin_valid_con__skip_7e	; 07CF2
	jmp near ptr screen_dump_to_printer	; 07CF4 (jmp near target_7e)

conin_valid_con__skip_7e:
	cmp al, 'p'			; 07CF7
	jb conin_valid_con__check_charconv	; 07CF9
	and al, NUM_VIR_CONS - 1	; 07CFB

conin_valid_con__ret:
	ret				; 07CFD

conin_valid_con__check_charconv:
	test word ptr [bx + CCB_FLAGS], CCB_FLG_CHARCONV	; 07CFE
	je conin_valid_con__get_fkey_def	; 07D03
	mov bx, offset key_scan_code_table	; 07D05
	xlat byte ptr [bx]		; 07D08
	xor ah, ah			; 07D09
	or al, 80h			; 07D0B
	jmp short conin_valid_con__ret	; 07D0D

conin_valid_con__get_fkey_def:
	call fkey_get_str_ptr		; 07D0F

conin_valid_con__store_fkey_ptr:
	mov word ptr [bx + 78h], si	; 07D12
	mov byte ptr [bx + CCB_ESC_PARAM_CNT], cl	; 07D15

conin_valid_con__read_fkey_char:
	mov si, word ptr [bx + 78h]	; 07D18
	lodsb				; 07D1B
	mov word ptr [bx + 78h], si	; 07D1C
	dec byte ptr [bx + CCB_ESC_PARAM_CNT]	; 07D1F
	xor ah, ah			; 07D22
	or al, al			; 07D24
	jne conin_valid_con__ret	; 07D26
	mov byte ptr [bx + CCB_ESC_PARAM_CNT], al	; 07D28
	jmp short conin_valid_con__wait_key	; 07D2B

; -----------------------------------------------------------------------------
; Sektion 3B.1: Konsol-switch (Chunk 1), Skærmtrimning og Konsol-opdatering (Chunk 2)
; (CS:118D..12A6, 282 bytes i XIOS1, 353 bytes i XIOS4)
; IO_SWITCH: DRI xios.a86 p. 49 + IO_STATLINE p. 50
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
; -----------------------------------------------------------------------------

IF NUM_VIR_CONS EQ 4
xios_handle_con_switch_key:		; 0000058D (XIOS4 konsol switch-tast)
	mov dl, byte ptr cs:[xios4_active_vir_con]
	call ww_full_window
	jmp short conin_valid_con__wait_key

xios_handle_vir_con_switch:		; 00000597 (XIOS4 virtuel konsol omskifter)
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
xios_handle_con_switch_key:		; 07D2D
	jmp short conin_valid_con__wait_key

xios_handle_vir_con_switch:		; 07D2F
	jmp near ptr conin_valid_con__wait_key
ENDIF

vmenu_retry_delay:			; Fælles retur til menu-genopfriskning
	call rtm_delay_1_tick

; -----------------------------------------------------------------------------
; Skærmtrimningsmenu (VMenu / Display Trim Menu)
; Reference: Piccoline Programmer's Guide v2, §4.3 Skærmtrimning (p. 50-54)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=60
; -----------------------------------------------------------------------------
vmenu_display_menu_entry:		; 07D35 / 000005C7
	mov al, 0FFh
	xchg byte ptr cs:[vmenu_active_flag], al	; 07D37
	cmp al, 0FFh
	je vmenu_retry_delay
	mov word ptr cs:[vmenu_saved_bx], bx	; 07D40
	mov byte ptr cs:[vmenu_active_flag], al	; 07D45
	mov bp, es
	push cx
	push ds
	pop es
	mov di, offset vmenu_line_render_buffer	; 07D4E
	push di
	mov ax, 0820h			; Tegn+attribut: char=0x20 (mellemrum), attr=0x08
	mov cx, 50h			; 80 tegn/linje
	rep stosw
	pop di
	mov si, offset xios_vmenu_title	; 07D5B (vmenu titeltekst)
	lodsb
	call vmenu_render_string

vmenu_display_menu_entry__restart_items:	; 07D62
	mov si, offset vmenu_item_table	; 07D62 (pointer til menupunkt-tabel)

vmenu_display_menu_entry__next_item:	; 07D65
	lodsw
	or ax, ax			; 07D66
	je vmenu_display_menu_entry__restart_items
	xchg di, ax
	push si
	push di
	mov si, word ptr [di - 4]
	lodsb
	mov di, offset vmenu_line_render_buf_mid	; 07D71
	call vmenu_render_string
	mov cx, 14h
	mov al, 20h
	rep stosw
	pop di
	mov bx, word ptr cs:[xios4_cur_window_ptr]	; 07D7F
	mov si, word ptr [di - 6]
	mov bl, byte ptr [bx + si]
	xor bh, bh			; 07D89
	shl bx, 1
	pop si
	jmp short vmenu_display_menu_entry__show_value

vmenu_display_menu_entry__wrap_value_zero:	; 07D90
	xor bx, bx			; 07D90

vmenu_display_menu_entry__show_value:	; 07D92
	mov ax, word ptr [bx + di]
	or ax, ax			; 07D94
	je vmenu_display_menu_entry__wrap_value_zero
	push si
	push di
	mov si, ax			; 07D9A
	mov al, byte ptr [di - 7]
	mov di, offset vmenu_line_render_buf_end	; 07D9F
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
	cmp ax, word ptr 1Bh		; 07DC7  3D 1B 00
	je vmenu_display_menu_entry__next_item
	cmp ax, word ptr 0Dh		; 07DCC  3D 0D 00
	je vmenu_display_menu_entry__apply_item_next
	cmp ax, word ptr 20h		; 07DD1  3D 20 00
	jne vmenu_display_menu_entry__show_value
	inc bx
	inc bx
	jmp near ptr vmenu_display_menu_entry__show_value

vmenu_display_menu_entry__apply_item_next:	; 07DDB
	call vmenu_exec_action
	jmp near ptr vmenu_display_menu_entry__next_item

vmenu_display_menu_entry__apply_item_and_exit:	; 07DE1
	call vmenu_exec_action
	mov es, bp
	mov cx, 0FFFFh
	call io_statline
	pop cx
	jmp near ptr io_conin

vmenu_exec_action:			; 07DF0
	shr bx, 1
	xchg bx, ax
	push si
	mov bx, word ptr cs:[xios4_cur_window_ptr]	; 07DF4
	call word ptr [di - 2]
	pop si
	ret

vmenu_render_string:			; 07DFE
	cbw
	xchg cx, ax
	mov ah, 8

vmenu_render_string__char_loop:		; 07E02
	lodsb
	stosw
	loop vmenu_render_string__char_loop
	ret

vmenu_action_item_1:
	mov byte ptr [bx + CCB_BLINK_FLAG], al
	jmp near ptr crt_load_cursor_hardware_regs	; 07E0A

vmenu_action_item_2:
	mov ch, al			; 07E0D
	mov cl, 0Ah

vmenu_set_cursor_lines:			; 07E11
	mov word ptr [bx + CCB_CURSOR_LINES], cx
	jmp near ptr crt_load_cursor_hardware_regs	; 07E14

vmenu_action_item_3:
	mov byte ptr [bx + CCB_SCROLL_MODE], al
	mov byte ptr cs:[xios_crt_font_alt_flag], al	; 07E1A
	ret

vmenu_action_item_4:
	mov byte ptr [bx + CCB_VIDEO_MODE], al
	ret

; -----------------------------------------------------------------------------
; Chunk 2: Opdatering af virtuel konsolindeks-mapping (CS:1288)
; -----------------------------------------------------------------------------
vmenu_action_item_5:
	push bx
	push cx
	xor ah, ah			; 07E25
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
	mov bx, ax			; 07E2E
	mov cl, 4
	shl bx, cl
	sub bx, ax			; 07E34 (bx = al * 15)
	mov cl, 2
	shl bx, cl			; bx = al * 60 (sekunder i timeout)
	mov word ptr cs:[crt_blank_timeout_sec], bx	; 07E3A
	mov word ptr cs:[crt_blank_countdown], bx	; 07E3F
	pop cx
	pop bx
	ret




XIOS ENDS
END
