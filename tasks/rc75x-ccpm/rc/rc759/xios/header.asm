; =============================================================================
; RC759 Piccoline XIOS — Modul HEADER: XIOS Header, Entry, Dispatch-tabeller & DRI CCB/LCB
; =============================================================================

; -----------------------------------------------------------------------------
; SYSDAT Reservation Prefix (3072 bytes / 0C00h)
; Ulinket template, som udfyldes af GENCCPM under systemgenerering.
; -----------------------------------------------------------------------------
; SYSDAT-præfiks (0x0000–0x0BFF): XIOS deler segment med SYSDAT ved link-tid;
; disse felter spejler de relevante DRI SYSDAT-offsets i fælles segment.
xios_prefix:
IF HAS_CCPM31
  db 38h dup (0)
ELSE
  db 0E9h, 02h, 00h, 90h, 90h
  db (38h - 5) dup (0)
ENDIF
sysdat_dispatcher       dw 0, 0
  db (44h - 3Ch) dup (0)
sysdat_endseg           dw 0
  db (49h - 46h) dup (0)
sysdat_nccb             db 0
  db (4Bh - 4Ah) dup (0)
sysdat_srchdisk         db 0
  db (50h - 4Ch) dup (0)
sysdat_tempdisk         db 0
  db (58h - 51h) dup (0)
sysdat_mdul             dw 0
sysdat_mfl              dw 0
  db (68h - 5Ch) dup (0)
sysdat_rlr              dw 0
  db (7Eh - 6Ah) dup (0)
sysdat_tod_day          dw 0
sysdat_tod_hr           db 0
sysdat_tod_min          db 0
sysdat_tod_sec          db 0
IF HAS_CCPM31
  db (88h - 83h) dup (0)
ELSE
  db 00h, 03h, 00h, 00h, 00h
ENDIF
sysdat_nlstdev          db 0			; 0088h: DRI openvec (16-bit bitmaske over drev med åbne filer)
  db (8Ch - 89h) dup (0)
IF HAS_CCPM31
sysdat_openvec          dw 0FFFFh
ELSE
sysdat_openvec          dw 0000h
ENDIF
  db (0A0h - 8Eh) dup (0)
sysdat_abort_vec        dw 0
sysdat_int_vec          dw 0
sysdat_err_intercept    dw 0
sysdat_err_intercept_seg dw 0
  db (3072 - 0A8h) dup (0)

; -----------------------------------------------------------------------------
; =============================================================================
; RC759 Piccoline XIOS Driver (Master Source)
; Fælles driver-kode for både XIOS1.CON (1 konsol) og XIOS4.CON (4 konsoller)
; Reference: SW1400 CCP/M-86 3.1 Piccoline XIOS Release 3.0 (scratch/rc759-xios/ddhf-cache/)
;   SW1400_CCP_M86_3_1_PICCOLINE_XIOS_Release_3_0.pdf
; =============================================================================

	jmp near ptr xios_init_entry
	jmp near ptr xios_fn_dispatch_entry

xios_sysdat_segment_val:
	dw 0000h					; SYSDAT segment (unlinked, sat af CCP/M loader ved CS:0C06)
xios_sysdat_entry_val   dw 0000h			; SYSDAT entry offset (unlinked, sat af loader ved CS:0C08)
xios_sup_para_base_val  dw 0000h			; Supervisor paragraph base (unlinked, ved CS:0C0A)

; ===========================================================================
; SYSDAT:0x0C0C — DRI struct xios_table (XIOS HEADER)
; Reference: DRI xios.a86 p. 13 (XIOS HEADER AND CCP/M INTERFACE)
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
; ===========================================================================
xt_tick                 db 00h				; xt_tick (system tick flag)
xt_ticks_sec            db 3Ch				; xt_ticks_sec (60 Hz VSYNC ticks/sekund)
xt_door                 db 00h				; xt_door (reserveret)
xt_rsvd                 db 00h				; xt_rsvd (reserveret)
IF HAS_CCPM31
xt_xpcns                db 01h				; xt_xpcns (antal fysiske konsoller = 1)
xt_nvcns                db NUM_VIR_CONS			; xt_nvcns (antal virtuelle konsoller: 1 eller 4)
xt_nccbs                db 09h				; xt_nccbs (antal Console Control Blocks = 9)
ELSE
xt_xpcns                db 00h				; xt_xpcns (0 i v1.0)
xt_nvcns                db 04h				; xt_nvcns (4 virtuelle konsoller i v1.0)
xt_nccbs                db 06h				; xt_nccbs (6 Console Control Blocks i v1.0)
ENDIF
xt_nlcbs                db 03h				; xt_nlcbs (antal List Control Blocks = 3)
xt_ccb                  dw ccb_0			; xt_ccb (offset til CCB-array i SYSDAT, 0x0D49)
xt_lcb                  dw lcb_0			; xt_lcb (offset til LCB-array i SYSDAT, 0x0ED5)
	; xt_dphtab: Disk Parameter Header pointere for drev A..P
xt_dphtab:
	dw dph_drive_a					; Drev A (Floppy 0 DPH)
	dw dph_drive_b					; Drev B (Floppy 1 DPH)
	dw 0000h, 0000h, 0000h, 0000h			; Drev C, D, E, F
	dw 0000h, 0000h, 0000h, 0000h			; Drev G, H, I, J
	dw 0000h					; Drev K
IF HAS_V31_EXT
	dw dph_drive_l					; Drev L (L-Disk DPH)
ELSE
	dw 0000h					; Drev L
ENDIF
	dw dph_drive_m					; Drev M (Memory Disk / M-Disk DPH)
	dw 0000h, 0000h, 0000h				; Drev N, O, P
xt_alloc:
	dw XT_ALLOC_PARAS				; xt_alloc (unlinked bufferplads: 500 paras i XIOS1, 1280 paras i XIOS4)

; Fælles indgang for alle DRI XIOS-funktioner (AL = funktionsnr., retf til caller).
xios_fn_dispatch_entry:
	cld						; DF = 0 (fremad)
IF HAS_CCPM31
	cbw
IF HAS_V31_EXT
	push bx
	mov bx, ax
	shl bx, 1
	lea bx, [bx + xios_function_table]
	cmp bx, offset xios_function_table_end		; if (&table[fn] >= end) goto illegal_xios_fn;
	pop bx
	jnb illegal_xios_fn
ENDIF
	shl al, 1
	xchg bx, ax					; bx = fn * 2
ELSE
	xor ah, ah
	shl al, 1
	mov bx, ax					; bx = fn * 2
ENDIF
	call word ptr cs:[bx + xios_function_table]	; ax = xios_function_table[fn]()
	mov bx, ax					; bx = ax (DRI XIOS returværdi)
	retf						; return; (far)
IF HAS_V31_EXT
illegal_xios_fn:
	jmp near ptr illegal_xios_fn_handler
ENDIF

; =============================================================================
; Digital Research CCP/M-86 XIOS Function Dispatch Table (CS:0C47h, 37 entries)
; Reference: DRI xios.a86 p. 14 (CCP/M Interface — ENTRY:)
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
; Indgang: AL = funktionsnummer (0..13 standard + udvidede funktioner)
; =============================================================================
xios_function_table:
	dw io_const					; Func  0: Console input status
	dw io_conin					; Func  1: Console input character
	dw io_conout					; Func  2: Console output character
IF HAS_CCPM31
	dw io_listst					; Func  3: List/printer status
	dw io_list					; Func  4: List/printer output
ELSE
	dw io_list					; Func  3: List/printer output (v1.0)
	dw io_listst					; Func  4: List/printer status (v1.0)
ENDIF
	dw io_auxin					; Func  5: AUX/serial input
	dw io_auxout					; Func  6: AUX/serial output
	dw io_switch					; Func  7: Switch virtual console
	dw io_statline					; Func  8: Update console status line
	dw io_seldsk					; Func  9: Select disk drive
	dw io_read					; Func 10: Read logical disk sector
	dw io_write					; Func 11: Write logical disk sector
	dw io_flushbuf					; Func 12: Flush disk buffers
	dw io_poll					; Func 13: Poll hardware device
IF NOT HAS_CCPM31
	dw v10_xios_fn_14				; Func 14: Flush/disk hjælper i v1.0
	dw v10_xios_fn_15				; Func 15: Statline hjælper i v1.0
	dw xios_sysdat_segment_val			; Func 16: Ubenyttet (0C06h) i v1.0
ELSE
	dw int28_stub_ret				; Func 14: Uimplementeret
	dw int28_stub_ret				; Func 15: Uimplementeret
IF (NUM_VIR_CONS EQ 4) OR (XIOS_VER LT 230)
	dw ww_pointer					; Func 16: Hent vindues-CCB
	dw ww_key					; Func 17: Tjek konsol-hændelse
	dw ww_statline					; Func 18: Menukommando
	dw io_auxist					; Func 19: AUX/konsol status
	dw ww_new_window				; Func 20: Vinduesopsætning
	dw ww_cursor_view				; Func 21: Vindueskonfiguration
	dw ww_wrap_column				; Func 22: Vinduestilstand
	dw ww_full_window				; Func 23: Vælg vindue
	dw ww_switch_display				; Func 24: Vindue retur
ELSE
	dw 3 dup (int28_stub_ret)			; Func 16..18: Uimplementeret i XIOS1
	dw io_auxist					; Func 19: AUX input status
	dw 5 dup (int28_stub_ret)			; Func 20..24: Uimplementeret i XIOS1
ENDIF
	dw 5 dup (int28_stub_ret)			; Func 25..29: Reserveret
	dw io_setblank					; Func 30: Skærmblanking / skærmsluk
	dw 6 dup (int28_stub_ret)			; Func 31..36: Reserveret
ENDIF
xios_function_table_end:

; -----------------------------------------------------------------------------
; INT 28H Dispatcher (RC759 Udvidet Hardware/BIOS Funktioner)
; Reference: Piccoline Programmer's Guide v2, Appendix A (p. 193-209)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=203
; Indgang: AL = funktionsnummer (0..53)
; Udfører tabelopslag via [cs:bx + 0xcac] og afslutter med IRET.
; -----------------------------------------------------------------------------
int28h_dispatcher:
IF HAS_CCPM31
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_val]	; ds = SYSDAT_seg
ENDIF
	mov bx, cs:[sysdat_rlr]				; bx = sysdat.rlr (kørende proces)
	mov es, [bx].PROC_DESC.uda			; es = rlr->uda
	xor bx, bx
	mov bl, al
	shl bx, 1					; bx = fn * 2
IF HAS_V31_EXT
	push ax
	lea ax, [bx + int28h_jump_table]
	cmp ax, offset int28h_jump_table_end		; if (&table[fn] >= end) goto illegal_int28_fn;
	pop ax
	jnb illegal_int28_fn
ENDIF
	call word ptr cs:[bx + int28h_jump_table]	; int28h_jump_table[fn]()
	pop ds
	iret						; return from interrupt;
IF HAS_V31_EXT
illegal_int28_fn:
	jmp near ptr illegal_int28_fn_handler
ENDIF

; =============================================================================
; INT 28H Function Dispatch Table (54 Funktioner: 0..53)
; Placering: CS:0CAC (filoffset 0x0784C - 0x078B7, 108 bytes = 54 words)
; Reference: Piccoline Programmer's Guide v2, Appendix A (p. 193-209)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=203
; =============================================================================
int28h_jump_table:
	dw int28_fn_00_graphics_mode			; Func  0: Changes console to graphics mode (Manual p. 193)
	dw int28_fn_01_char_mode			; Func  1: Changes console to character mode (Manual p. 193)
	dw int28_fn_02_scroll_step			; Func  2: Reserved / Soft scroll step (Manual p. 193)
	dw int28_fn_03_get_nvram			; Func  3: Returns address of NVRAM copy (Manual p. 194)
	dw int28_fn_04_get_autoconfig			; Func  4: Returns address of configuration description (Manual p. 194)
	dw int28_fn_05_recalibrate			; Func  5: Recalibrate floppy disk drive (Manual p. 195)
	dw int28_fn_06_reserved				; Func  6: Reserved (Floppy seek)
	dw int28_fn_07_reserved				; Func  7: Reserved (Floppy format)
	dw int28_fn_08_step_in				; Func  8: Step floppy drive head one track in (Manual p. 195)
	dw int28_fn_09_step_out				; Func  9: Step floppy drive head one track out (Manual p. 196)
	dw int28_fn_10_write_track			; Func 10: Write a track to floppy disk (Manual p. 196)
	dw int28_fn_11_read_track			; Func 11: Read a track from floppy disk (Manual p. 197)
	dw int28_fn_12_sound				; Func 12: Write a byte to the sound generator (Manual p. 197)
	dw int28_fn_13_disk_stats			; Func 13: Get address of disk driver statistics (Manual p. 197)
	dw int28_fn_14_reserved				; Func 14: Reserved
	dw int28_fn_15_reserved				; Func 15: Reserved
IF HAS_V31_EXT
	dw illegal_int28_fn_pop_ret			; Func 16: Ulovlig INT 28h funktion
	dw illegal_int28_fn_pop_ret			; Func 17: Ulovlig INT 28h funktion
ELSEIF NOT HAS_CCPM31
	dw int28_stub_ret				; Func 16: Stub i v1.0
	dw int28_stub_ret				; Func 17: Stub i v1.0
ELSE
	dw int28_stub_ret				; Func 16: Reserved stub
	dw int28_stub_ret				; Func 17: Reserved stub
ENDIF
	dw int28_fn_18_reserved				; Func 18: Reserved
	dw int28_fn_19_timer				; Func 19: Returns 16 ms counter (Manual p. 199)
	dw int28_fn_20_def_alt_char			; Func 20: Defines a character in alternative character set (Manual p. 200)
	dw int28_fn_21_get_disp_list			; Func 21: Returns pointer to console display list (Manual p. 200)
	dw int28_fn_22_set_disp_list			; Func 22: Returns current cursor position (Manual p. 200)
	dw int28_fn_23_isbx_status			; Func 23: Returns status of iSBX351 controller (Manual p. 201)
IF HAS_V31_EXT
	dw isbx_v31_helper_58dc			; Func 24: Initializes iSBX351 controller (v3.1 wrapper)
ELSE
	dw int28_fn_24_isbx_init			; Func 24: Initializes iSBX351 controller (Manual p. 201)
ENDIF
	dw int28_fn_25_reserved				; Func 25: Reserved
	dw int28_fn_26_cas_read_hdr			; Func 26: Read file header record from cassette tape (Manual p. 202)
	dw int28_fn_27_cas_write_hdr			; Func 27: Write file header on cassette tape (Manual p. 202)
	dw int28_fn_28_cas_read_data			; Func 28: Read next data record from cassette tape (Manual p. 203)
	dw int28_fn_29_cas_write_data			; Func 29: Write next data record on cassette tape (Manual p. 204)
	dw int28_fn_30_mouse				; Func 30: Optical mouse driver interface (Manual p. 205)
	dw int28_fn_31_palette				; Func 31: Defines palette contents (Manual p. 206)
	dw int28_fn_32_reserved				; Func 32: Reserved
IF HAS_CCPM31
	dw int28_fn_33_reserved				; Func 33: Reserved
	dw int28_fn_34_reserved				; Func 34: Reserved
	dw int28_fn_35_write_str			; Func 35: Write string direct to console buffer (Manual p. 207)
	dw int28_fn_36_cursor_pos			; Func 36: Set cursor position (Manual p. 207)
	dw int28_fn_37_get_attr				; Func 37: Returns current attributes (Manual p. 207)
	dw int28_fn_38_set_attr				; Func 38: Set attributes (Manual p. 208)
	dw int28_fn_39_update_screen			; Func 39: Update physical screen (Manual p. 208)
	dw int28_fn_40_cas_write_eof			; Func 40: Write end of file record on cassette tape (Manual p. 208)
	dw int28_fn_41_dpc_parallel			; Func 41: Reserve/release DPC parallel interface (Manual p. 209)
	dw int28_fn_42_shared_disk			; Func 42: Reserve/release shared disk (Manual p. 209)
IF HAS_V31_EXT
	dw int28_fn_43_mdisk_resize		; Func 43: Dynamisk M-disk allokering
	dw int28_fn_44_crt_pos				; Func 44: Flyt/justér 82730 billedposition
	dw int28_fn_45_multi_isbx		; Func 45: Multi-iSBX kanalswitch & IRQ-vektorer
	dw int28_fn_46_mono_palette_mode		; Func 46: Skift monokrom palettilstand
ELSE
	dw int28_stub_ret				; Func 43: Reserved stub
	dw int28_stub_ret				; Func 44: Reserved stub
	dw int28_stub_ret				; Func 45: Reserved stub
	dw int28_stub_ret				; Func 46: Reserved stub
ENDIF
	dw int28_stub_ret				; Func 47: Reserved stub
	dw int28_stub_ret				; Func 48: Reserved stub
	dw int28_stub_ret				; Func 49: Reserved stub
	dw int28_fn_50_isbx_reset			; Func 50: Reset iSBX351 controller (Manual p. 210)
	dw int28_fn_51_get_font				; Func 51: Get font from font RAM (Manual p. 211)
	dw int28_fn_52_def_font				; Func 52: Define font in font RAM (Manual p. 211)
	dw int28_fn_53_version				; Func 53: Get XIOS version (Manual p. 212)
IF HAS_V31_EXT
	dw int28_fn_54					; Func 54: Konfigurér iSBX351/seriel port
	dw int28_fn_55					; Func 55: Hent seriel/iSBX portstatus
	dw int28_fn_56_check_scroll_mode		; Func 56: Tjek scroll mode i NVRAM
	dw int28_fn_57_lookup_fkey			; Func 57: Slå funktionstast op
	dw xios_diag_enter_menu				; Func 58: Skærmtrimning/diagnosemenu
	dw int28_fn_59_remap_esc_char			; Func 59: Omskriv ESC-tegn i tabel
	dw illegal_int28_fn_pop_ret			; Func 60: Ulovlig INT 28h funktion
	dw int28_fn_61_set_fill_char			; Func 61: Sæt CCB fill-tegn
	dw int28_fn_62_get_statline_buf			; Func 62: Hent statuslinje-buffer
	dw int28_fn_63_kbd_put_char			; Func 63: Indsæt tast i tastaturbuffer
	dw int28_fn_64_kbd_scancode			; Func 64: Processér rå tastatur-scancode
	dw int28_fn_65					; Func 65: Hent seriel bufferstatus
	dw int28_fn_66_get_palette			; Func 66: Læs konsol-palet
	dw int28_fn_67_get_net_buf		; Func 67: Get Net Buffer Information
	dw int28_fn_68_modem_cmd		; Func 68: Modem Control (Partner Guide p. 215)
	dw int28_fn_69_statline_prompt			; Func 69: Vis besked på statuslinje
	dw int28_fn_70					; Func 70: Sæt/nulstil seriel styresignaler
	dw 4 dup (int28_stub_ret)			; Func 71..74: Reserveret
	dw int28_fn_75_get_cpu_type		; Func 75: Return CPU type (6/8 MHz)
ENDIF
ENDIF
int28h_jump_table_end:

; Fælles tom stub for ubenyttede/reserverede INT 28h-funktioner.
int28_stub_ret:
	ret						; return; (no-op)

IF HAS_V31_EXT
; Rapporter ulovligt XIOS- eller INT 28h-funktionskald (printer procname og segm:offs).
illegal_xios_fn_handler:
	mov bx, ax
	mov si, offset boot_msg_illegal_xios
	mov di, offset boot_msg_illegal_xios + 19h
	push ax
	jmp short illegal_fn_format

illegal_int28_fn_pop_ret:
	pop bx						; fjern CALL-returadresse fra stakken (fn 16, 17, 60)
illegal_int28_fn_handler:
	mov bx, ax
	mov si, offset boot_msg_illegal_int28
	mov di, offset boot_msg_illegal_int28 + 1Bh

illegal_fn_format:
	mov ax, cs
	mov ds, ax
	mov es, ax
	cld
	mov ax, bx
	call byte_to_hex_ascii				; skriv funktionsnr. som 2 hex-cifre
	inc di
	inc di
	pop ax
	pop bx
	pop ax
	jmp near ptr xios_diag_format_proc_and_csip

; Konverter AL til to hex-ASCII tegn og skriv dem til ES:DI.
byte_to_hex_ascii:
	push ax
	mov cl, 4
	shr al, cl
	call byte_to_hex_ascii__nibble
	pop ax
byte_to_hex_ascii__nibble:
	and al, 0Fh
	add al, 90h
	daa
	adc al, 40h
	daa
	stosb
	ret
ENDIF

; INT 28h fn 53: Returner XIOS-version (v3.1: 8631h/0115h; v2.3: 8523h/0206h; v2.2: 8522h/0118h).
IF HAS_CCPM31
int28_fn_53_version:
IF XIOS_VER GE 310
	mov ax, 8631h					; CCPM-86 version: 0x8631 = 1986 v3.1 i BCD
	mov bx, 115h					; BX: revision 01/15 (15. jan. 1986)
ELSE
IF XIOS_VER GE 230
	mov ax, 8523h					; CCPM-86 version: 0x8523 = 1985 v2.3 i BCD
	mov bx, 206h					; BX: revision 02/06 (6. feb. 1985)
ELSE
	mov ax, 8522h					; CCPM-86 version: 0x8522 = 1985 v2.2 i BCD
	mov bx, 118h					; BX: revision 01/18 (18. jan. 1985)
ENDIF
ENDIF
	ret						; return (ax, bx);
ENDIF

; RTM supervisor call-numre (CL-parameter til rtm_process_svc_call):

; Sæt RTM-hændelsesflag DX (gentager hvis flaget allerede er sat, CL=2Ah).
rtm_set_flag:
IF NOT HAS_CCPM31
	mov cl, RTM_SVC_SET_FLAG
	jmp short xios_rtm_svc_call
ELSE
	push dx
	mov cl, RTM_SVC_SET_FLAG			; sæt RTM hændelse-flag DX
	call xios_rtm_svc_call				; ax = rtm_svc(RTM_SVC_SET_FLAG, dx)
	pop dx
	test ax, ax					; if (ax == 0) return;
	je rtm_set_flag__ret
	cmp cl, 2Ah					; if (cl == 0x2A) goto rtm_set_flag;
	je rtm_set_flag
rtm_set_flag__ret:
	ret						; return;
ENDIF

; Vent DX timer-ticks via RTM; falder igennem til rtm_process_svc_call.
rtm_timer_wait:
	mov cl, RTM_SVC_TIMER_WAIT			; vent DX timer-ticks /* fallthrough */

; Hent aktuel proces' UDA-segment i ES og kald RTM-service CL i SYSDAT.
rtm_process_svc_call:
IF HAS_CCPM31
	mov bx, cs:[sysdat_rlr]				; bx = sysdat.rlr (kørende proces)
	mov es, cs:[bx].PROC_DESC.uda			; es = rlr->uda /* fallthrough */
ENDIF

; Kald RTM-service CL med DS=SYSDAT-segment.
xios_rtm_svc_call:
	xor ch, ch
	mov ds, word ptr cs:[xios_sysdat_segment_val]	; ds = SYSDAT_seg
	call dword ptr cs:[xios_sysdat_entry_val]	; ax = sysdat_entry(cx, dx, es)
	ret						; return ax;
; =============================================================================
; Sektion 2B: DRI CCB-tabel (9 × 44 bytes) + LCB-tabel (3 × 10 bytes)
; Kerne-synlige DRI CCP/M-86 strukturer, peger på af XIOS-header:
;   xt_ccb = 0x0D49 (CS:0x078E9),  xt_nccbs = 9
;   xt_lcb = 0x0ED5 (CS:0x07A75),  xt_nlcbs = 3
; Reference: DRI xios.a86 p. 63 (CCBs) + p. 65 (LCBs) + kern/xioscb.def
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86, kern/xioscb.def)
; Piccoline Programmer's Guide v2, §2.2
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=22
; =============================================================================
; CCB-tabel (xt_ccb)
IF NOT HAS_CCPM31
ccb_0:
	DRI_CCB 0, 0FFFFh, 0000h,       0010h, 0
ccb_1:
	DRI_CCB 1, 0FFFFh, CSM_BACKGROUND, 0010h, 0
ccb_2:
	DRI_CCB 2, 0FFFFh, CSM_BACKGROUND, 0010h, 0
ccb_3:
	DRI_CCB 3, 0FFFFh, CSM_BACKGROUND, 0010h, 0
ccb_4:
	DRI_CCB 0, 0000h, 0000h,       0000h, 0
ccb_5:
	DRI_CCB 0, 0000h, 0000h,       0000h, 0
ELSE
ccb_0:
	DRI_CCB 0, 0FFFFh, 0000h,       0010h, ccb_1	; Konsol 0: forgrund, aktiv
ccb_1:
	DRI_CCB 1, 0FFFFh, CSM_BACKGROUND, 0010h, ccb_2	; Konsol 1: baggrund
ccb_2:
	DRI_CCB 2, 0FFFFh, CSM_BACKGROUND, 0010h, ccb_3	; Konsol 2: baggrund
ccb_3:
	DRI_CCB 3, 0FFFFh, CSM_BACKGROUND, 0010h, ccb_4	; Konsol 3: baggrund
ccb_4:
	DRI_CCB 0, 0000h, 0000h,       0000h, ccb_5	; Ubrugt
ccb_5:
	DRI_CCB 0, 0000h, 0000h,       0000h, ccb_6	; Ubrugt
ccb_6:
	DRI_CCB 0, 0000h, 0000h,       0000h, ccb_7	; Ubrugt
ccb_7:
	DRI_CCB 0, 0000h, 0000h,       0000h, ccb_8	; Ubrugt
ccb_8:
	DRI_CCB 0, 0000h, 0000h,       0000h, 0		; Slut på CCB-kæde
ENDIF

; LCB-tabel (xt_lcb)
lcb_0:
	DRI_LCB						; List device 0
lcb_1:
	DRI_LCB						; List device 1
lcb_2:
	DRI_LCB						; List device 2

