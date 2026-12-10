; =============================================================================
; RC759 Piccoline XIOS — Modul HEADER: XIOS Header, Entry, Dispatch-tabeller & DRI CCB/LCB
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

PUBLIC rtm_process_svc_call
PUBLIC rtm_set_flag
PUBLIC rtm_timer_wait
PUBLIC sysdat_abort_vec
PUBLIC sysdat_dispatcher
PUBLIC sysdat_endseg
PUBLIC sysdat_err_intercept
PUBLIC sysdat_err_intercept_seg
PUBLIC sysdat_int_vec
PUBLIC sysdat_mdul
PUBLIC sysdat_nlstdev
PUBLIC sysdat_openvec
PUBLIC sysdat_rlr
PUBLIC sysdat_srchdisk
PUBLIC sysdat_tempdisk
PUBLIC xios_sysdat_segment_val
PUBLIC xt_alloc
PUBLIC xt_door
PUBLIC xt_nccbs
PUBLIC xt_tick

XIOS SEGMENT BYTE PUBLIC 'CODE'
    ASSUME CS:XIOS_GRP, DS:XIOS_GRP
    EXTRN dph_drive_a:WORD
    EXTRN dph_drive_b:WORD
    EXTRN dph_drive_m:WORD
    EXTRN int28_fn_00_graphics_mode:NEAR
    EXTRN int28_fn_01_char_mode:NEAR
    EXTRN int28_fn_02_scroll_step:NEAR
    EXTRN int28_fn_03_get_nvram:NEAR
    EXTRN int28_fn_04_get_autoconfig:NEAR
    EXTRN int28_fn_05_recalibrate:NEAR
    EXTRN int28_fn_06_reserved:NEAR
    EXTRN int28_fn_07_reserved:NEAR
    EXTRN int28_fn_08_step_in:NEAR
    EXTRN int28_fn_09_step_out:NEAR
    EXTRN int28_fn_10_write_track:NEAR
    EXTRN int28_fn_11_read_track:NEAR
    EXTRN int28_fn_12_sound:NEAR
    EXTRN int28_fn_13_disk_stats:NEAR
    EXTRN int28_fn_14_reserved:NEAR
    EXTRN int28_fn_15_reserved:NEAR
    EXTRN int28_fn_18_reserved:NEAR
    EXTRN int28_fn_19_timer:NEAR
    EXTRN int28_fn_20_def_alt_char:NEAR
    EXTRN int28_fn_21_get_disp_list:NEAR
    EXTRN int28_fn_22_set_disp_list:NEAR
    EXTRN int28_fn_23_isbx_status:NEAR
    EXTRN int28_fn_24_isbx_init:NEAR
    EXTRN int28_fn_25_reserved:BYTE
    EXTRN int28_fn_26_cas_read_hdr:NEAR
    EXTRN int28_fn_27_cas_write_hdr:NEAR
    EXTRN int28_fn_28_cas_read_data:NEAR
    EXTRN int28_fn_29_cas_write_data:NEAR
    EXTRN int28_fn_30_mouse:NEAR
    EXTRN int28_fn_31_palette:NEAR
    EXTRN int28_fn_32_reserved:NEAR
    EXTRN int28_fn_33_reserved:NEAR
    EXTRN int28_fn_34_reserved:NEAR
    EXTRN int28_fn_35_write_str:NEAR
    EXTRN int28_fn_36_cursor_pos:NEAR
    EXTRN int28_fn_37_get_attr:NEAR
    EXTRN int28_fn_38_set_attr:NEAR
    EXTRN int28_fn_39_update_screen:NEAR
    EXTRN int28_fn_40_cas_write_eof:NEAR
    EXTRN int28_fn_41_dpc_parallel:NEAR
    EXTRN int28_fn_42_shared_disk:NEAR
    EXTRN int28_fn_50_isbx_reset:NEAR
    EXTRN int28_fn_51_get_font:NEAR
    EXTRN int28_fn_52_def_font:NEAR
    EXTRN io_auxin:NEAR
    EXTRN io_auxist:NEAR
    EXTRN io_auxout:NEAR
    EXTRN io_conin:NEAR
    EXTRN io_conout:NEAR
    EXTRN io_const:NEAR
    EXTRN io_flushbuf:NEAR
    EXTRN io_list:NEAR
    EXTRN io_listst:NEAR
    EXTRN io_poll:NEAR
    EXTRN io_read:NEAR
    EXTRN io_seldsk:NEAR
    EXTRN io_setblank:NEAR
    EXTRN io_statline:NEAR
    EXTRN io_switch:NEAR
    EXTRN io_write:NEAR
    EXTRN xios_init_entry:NEAR
IF NUM_VIR_CONS EQ 4
    EXTRN ww_cursor_view:NEAR
    EXTRN ww_full_window:NEAR
    EXTRN ww_key:NEAR
    EXTRN ww_new_window:NEAR
    EXTRN ww_pointer:NEAR
    EXTRN ww_statline:NEAR
    EXTRN ww_switch_display:NEAR
    EXTRN ww_wrap_column:NEAR
ENDIF

; -----------------------------------------------------------------------------
; SYSDAT Reservation Prefix (3072 bytes / 0C00h)
; Ulinket template, som udfyldes af GENCCPM under systemgenerering.
; -----------------------------------------------------------------------------
; SYSDAT-præfiks (0x0000–0x0BFF): XIOS deler segment med SYSDAT ved link-tid;
; disse felter spejler de relevante DRI SYSDAT-offsets i fælles segment.
xios_code_base:
xios_prefix:
  db 38h dup (0)
sysdat_dispatcher       dw 0, 0
  db (44h - 3Ch) dup (0)
sysdat_endseg           dw 0
  db (4Bh - 46h) dup (0)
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
  db (88h - 83h) dup (0)
sysdat_nlstdev          db 0
  db (8Ch - 89h) dup (0)
sysdat_openvec          dw 0FFFFh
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
IFDEF CCPM_SYS
	dw 06FAh			; SYSDAT segment (sat af GENCCPM)
xios_sysdat_entry_val   dw 0003h	; SYSDAT entry offset (sat af GENCCPM)
xios_sup_para_base_val  dw 0048h	; Supervisor paragraph base (sat af GENCCPM)
ELSE
	dw 0000h			; SYSDAT segment (unlinked, sat af CCP/M loader ved CS:0C06)
xios_sysdat_entry_val   dw 0000h	; SYSDAT entry offset (unlinked, sat af loader ved CS:0C08)
xios_sup_para_base_val  dw 0000h	; Supervisor paragraph base (unlinked, ved CS:0C0A)
ENDIF

; ===========================================================================
; SYSDAT:0x0C0C — DRI struct xios_table (XIOS HEADER)
; Reference: DRI xios.a86 p. 13 (XIOS HEADER AND CCP/M INTERFACE)
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
; ===========================================================================
xt_tick                 db 00h		; xt_tick (system tick flag)
xt_ticks_sec            db 3Ch		; xt_ticks_sec (60 Hz VSYNC ticks/sekund)
xt_door                 db 00h		; xt_door (reserveret)
xt_rsvd                 db 00h		; xt_rsvd (reserveret)
xt_xpcns                db 01h		; xt_xpcns (antal fysiske konsoller = 1)
xt_nvcns                db NUM_VIR_CONS	; xt_nvcns (antal virtuelle konsoller: 1 eller 4)
xt_nccbs                db 09h		; xt_nccbs (antal Console Control Blocks = 9)
xt_nlcbs                db 03h		; xt_nlcbs (antal List Control Blocks = 3)
xt_ccb                  dw 0D49h	; xt_ccb (offset til CCB-array i SYSDAT)
xt_lcb                  dw 0ED5h	; xt_lcb (offset til LCB-array i SYSDAT)
	; xt_dphtab: Disk Parameter Header pointere for drev A..P
xt_dphtab               dw dph_drive_a	; Drev A (Floppy 0 DPH)
	dw dph_drive_b			; Drev B (Floppy 1 DPH)
	dw 0000h, 0000h, 0000h, 0000h	; Drev C, D, E, F
	dw 0000h, 0000h, 0000h, 0000h	; Drev G, H, I, J
	dw 0000h, 0000h			; Drev K, L
	dw dph_drive_m			; Drev M (Memory Disk / M-Disk DPH)
	dw 0000h, 0000h, 0000h		; Drev N, O, P
xt_alloc:
IFDEF CCPM_SYS
	dw 132Dh			; Allokeret bufferplads i CCPM.SYS
ELSE
	dw XT_ALLOC_PARAS		; xt_alloc (unlinked bufferplads: 500 paras i XIOS1, 1280 paras i XIOS4)
ENDIF

; Fælles indgang for alle DRI XIOS-funktioner (AL = funktionsnr., retf til caller).
xios_fn_dispatch_entry:
	cld
	cbw
	shl al, 1
	xchg bx, ax
	call word ptr cs:[bx + xios_function_table]
	mov bx, ax
	retf

; =============================================================================
; Digital Research CCP/M-86 XIOS Function Dispatch Table (CS:0C47h, 37 entries)
; Reference: DRI xios.a86 p. 14 (CCP/M Interface — ENTRY:)
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
; Indgang: AL = funktionsnummer (0..13 standard + udvidede funktioner)
; =============================================================================
xios_function_table     dw io_const	; Func  0: Console input status
	dw io_conin			; Func  1: Console input character
	dw io_conout			; Func  2: Console output character
	dw io_listst			; Func  3: List/printer status
	dw io_list			; Func  4: List/printer output
	dw io_auxin			; Func  5: AUX/serial input
	dw io_auxout			; Func  6: AUX/serial output
	dw io_switch			; Func  7: Switch virtual console
	dw io_statline			; Func  8: Update console status line
	dw io_seldsk			; Func  9: Select disk drive
	dw io_read			; Func 10: Read logical disk sector
	dw io_write			; Func 11: Write logical disk sector
	dw io_flushbuf			; Func 12: Flush disk buffers
	dw io_poll			; Func 13: Poll hardware device
	dw int28_stub_ret		; Func 14: Uimplementeret
	dw int28_stub_ret		; Func 15: Uimplementeret
IF NUM_VIR_CONS EQ 4
	dw ww_pointer			; Func 16: Hent vindues-CCB
	dw ww_key			; Func 17: Tjek konsol-hændelse
	dw ww_statline			; Func 18: Menukommando
	dw io_auxist			; Func 19: AUX/konsol status
	dw ww_new_window		; Func 20: Vinduesopsætning
	dw ww_cursor_view		; Func 21: Vindueskonfiguration
	dw ww_wrap_column		; Func 22: Vinduestilstand
	dw ww_full_window		; Func 23: Vælg vindue
	dw ww_switch_display		; Func 24: Vindue retur
ELSE
	dw 3 dup (int28_stub_ret)	; Func 16..18: Uimplementeret i XIOS1
	dw io_auxist			; Func 19: AUX input status
	dw 5 dup (int28_stub_ret)	; Func 20..24: Uimplementeret i XIOS1
ENDIF
	dw 5 dup (int28_stub_ret)	; Func 25..29: Reserveret
	dw io_setblank			; Func 30: Skærmblanking / skærmsluk
	dw 6 dup (int28_stub_ret)	; Func 31..36: Reserveret

; -----------------------------------------------------------------------------
; INT 28H Dispatcher (RC759 Udvidet Hardware/BIOS Funktioner)
; Reference: Piccoline Programmer's Guide v2, Appendix A (p. 193-209)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=203
; Indgang: AL = funktionsnummer (0..53)
; Udfører tabelopslag via [cs:bx + 0xcac] og afslutter med IRET.
; -----------------------------------------------------------------------------
int28h_dispatcher:
	push ds
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	mov bx, word ptr cs:[sysdat_rlr]
	mov es, word ptr [bx + PD_UDA]
	xor bx, bx
	mov bl, al
	shl bx, 1
	call word ptr cs:[bx + 0CACh]
	pop ds
	iret

; =============================================================================
; INT 28H Function Dispatch Table (54 Funktioner: 0..53)
; Placering: CS:0CAC (filoffset 0x0784C - 0x078B7, 108 bytes = 54 words)
; Reference: Piccoline Programmer's Guide v2, Appendix A (p. 193-209)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=203
; =============================================================================
int28h_jump_table       dw int28_fn_00_graphics_mode	; Func  0: Changes console to graphics mode (Manual p. 193)
	dw int28_fn_01_char_mode	; Func  1: Changes console to character mode (Manual p. 193)
	dw int28_fn_02_scroll_step	; Func  2: Reserved / Soft scroll step (Manual p. 193)
	dw int28_fn_03_get_nvram	; Func  3: Returns address of NVRAM copy (Manual p. 194)
	dw int28_fn_04_get_autoconfig	; Func  4: Returns address of configuration description (Manual p. 194)
	dw int28_fn_05_recalibrate	; Func  5: Recalibrate floppy disk drive (Manual p. 195)
	dw int28_fn_06_reserved		; Func  6: Reserved (Floppy seek)
	dw int28_fn_07_reserved		; Func  7: Reserved (Floppy format)
	dw int28_fn_08_step_in		; Func  8: Step floppy drive head one track in (Manual p. 195)
	dw int28_fn_09_step_out		; Func  9: Step floppy drive head one track out (Manual p. 196)
	dw int28_fn_10_write_track	; Func 10: Write a track to floppy disk (Manual p. 196)
	dw int28_fn_11_read_track	; Func 11: Read a track from floppy disk (Manual p. 197)
	dw int28_fn_12_sound		; Func 12: Write a byte to the sound generator (Manual p. 197)
	dw int28_fn_13_disk_stats	; Func 13: Get address of disk driver statistics (Manual p. 197)
	dw int28_fn_14_reserved		; Func 14: Reserved
	dw int28_fn_15_reserved		; Func 15: Reserved
	dw int28_stub_ret		; Func 16: Reserved stub
	dw int28_stub_ret		; Func 17: Reserved stub
	dw int28_fn_18_reserved		; Func 18: Reserved
	dw int28_fn_19_timer		; Func 19: Returns 16 ms counter (Manual p. 199)
	dw int28_fn_20_def_alt_char	; Func 20: Defines a character in alternative character set (Manual p. 200)
	dw int28_fn_21_get_disp_list	; Func 21: Returns pointer to console display list (Manual p. 200)
	dw int28_fn_22_set_disp_list	; Func 22: Returns current cursor position (Manual p. 200)
	dw int28_fn_23_isbx_status	; Func 23: Returns status of iSBX351 controller (Manual p. 201)
	dw int28_fn_24_isbx_init	; Func 24: Initializes iSBX351 controller (Manual p. 201)
	dw int28_fn_25_reserved		; Func 25: Reserved
	dw int28_fn_26_cas_read_hdr	; Func 26: Read file header record from cassette tape (Manual p. 202)
	dw int28_fn_27_cas_write_hdr	; Func 27: Write file header on cassette tape (Manual p. 202)
	dw int28_fn_28_cas_read_data	; Func 28: Read next data record from cassette tape (Manual p. 203)
	dw int28_fn_29_cas_write_data	; Func 29: Write next data record on cassette tape (Manual p. 204)
	dw int28_fn_30_mouse		; Func 30: Optical mouse driver interface (Manual p. 205)
	dw int28_fn_31_palette		; Func 31: Defines palette contents (Manual p. 206)
	dw int28_fn_32_reserved		; Func 32: Reserved
	dw int28_fn_33_reserved		; Func 33: Reserved
	dw int28_fn_34_reserved		; Func 34: Reserved
	dw int28_fn_35_write_str	; Func 35: Write string direct to console buffer (Manual p. 207)
	dw int28_fn_36_cursor_pos	; Func 36: Set cursor position (Manual p. 207)
	dw int28_fn_37_get_attr		; Func 37: Returns current attributes (Manual p. 207)
	dw int28_fn_38_set_attr		; Func 38: Set attributes (Manual p. 208)
	dw int28_fn_39_update_screen	; Func 39: Update physical screen (Manual p. 208)
	dw int28_fn_40_cas_write_eof	; Func 40: Write end of file record on cassette tape (Manual p. 208)
	dw int28_fn_41_dpc_parallel	; Func 41: Reserve/release DPC parallel interface (Manual p. 209)
	dw int28_fn_42_shared_disk	; Func 42: Reserve/release shared disk (Manual p. 209)
	dw int28_stub_ret		; Func 43: Reserved stub
	dw int28_stub_ret		; Func 44: Reserved stub
	dw int28_stub_ret		; Func 45: Reserved stub
	dw int28_stub_ret		; Func 46: Reserved stub
	dw int28_stub_ret		; Func 47: Reserved stub
	dw int28_stub_ret		; Func 48: Reserved stub
	dw int28_stub_ret		; Func 49: Reserved stub
	dw int28_fn_50_isbx_reset	; Func 50: Reset iSBX351 controller (Manual p. 210)
	dw int28_fn_51_get_font		; Func 51: Get font from font RAM (Manual p. 211)
	dw int28_fn_52_def_font		; Func 52: Define font in font RAM (Manual p. 211)
	dw int28_fn_53_version		; Func 53: Get XIOS version (Manual p. 212)

; Fælles tom stub for ubenyttede/reserverede INT 28h-funktioner.
int28_stub_ret:
	ret

; INT 28h fn 53: Returner XIOS-version (AX=8523h -> CCP/M-86 v2.3, BX=0206h).
int28_fn_53_version:
	mov ax, 8523h			; CCPM-86 version: 0x85xx = Concurrent flag, 0x23 = v2.3 i BCD (år 1985)
	mov bx, 206h			; BX: supplerende version/revision-information
	ret

; RTM supervisor call-numre (CL-parameter til rtm_process_svc_call):

; Sæt RTM-hændelsesflag DX (gentager hvis flaget allerede er sat, CL=2Ah).
rtm_set_flag:
	push dx
	mov cl, RTM_SVC_SET_FLAG	; sæt RTM hændelse-flag DX
	call xios_rtm_svc_call
	pop dx
	test ax, ax
	je rtm_set_flag__ret
	cmp cl, 2Ah
	je rtm_set_flag
rtm_set_flag__ret:
	ret

; Vent DX timer-ticks via RTM; falder igennem til rtm_process_svc_call.
rtm_timer_wait:
	mov cl, RTM_SVC_TIMER_WAIT	; vent DX timer-ticks

; Hent aktuel proces' UDA-segment i ES og kald RTM-service CL i SYSDAT.
rtm_process_svc_call:
	mov bx, word ptr cs:[sysdat_rlr]
	mov es, word ptr cs:[bx + PD_UDA]

; Kald RTM-service CL med DS=SYSDAT-segment.
xios_rtm_svc_call:
	xor ch, ch
	mov ds, word ptr cs:[xios_sysdat_segment_val]
	call dword ptr cs:[xios_sysdat_entry_val]
	ret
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
ccb_table:				; — xt_ccb
ccb_0:	DRI_CCB 0, 0FFFFh, 0000h,       0010h, ccb_1	; Konsol 0: forgrund, aktiv
ccb_1:	DRI_CCB 1, 0FFFFh, CSM_BACKGROUND, 0010h, ccb_2	; Konsol 1: baggrund
ccb_2:	DRI_CCB 2, 0FFFFh, CSM_BACKGROUND, 0010h, ccb_3	; Konsol 2: baggrund
ccb_3:	DRI_CCB 3, 0FFFFh, CSM_BACKGROUND, 0010h, ccb_4	; Konsol 3: baggrund
ccb_4:	DRI_CCB 0, 0000h, 0000h,       0000h, ccb_5	; Ubrugt
ccb_5:	DRI_CCB 0, 0000h, 0000h,       0000h, ccb_6	; Ubrugt
ccb_6:	DRI_CCB 0, 0000h, 0000h,       0000h, ccb_7	; Ubrugt
ccb_7:	DRI_CCB 0, 0000h, 0000h,       0000h, ccb_8	; Ubrugt
ccb_8:	DRI_CCB 0, 0000h, 0000h,       0000h, 0	; Slut på CCB-kæde

lcb_table:				; — xt_lcb
lcb_0:	DRI_LCB				; List device 0
lcb_1:	DRI_LCB				; List device 1
lcb_2:	DRI_LCB				; List device 2

XIOS ENDS
END
