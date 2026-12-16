; =============================================================================
; RC759 Piccoline XIOS — Modul CRTDATA: 82730 Command Block, MPTR-tabeller, Linjebuffere & GCB
; =============================================================================

; Intel 82730 Command Block / Control Structure (Fig. 5b) — Handbook Vol. 2 p. 7-44
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf#page=1154
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/docs/82730/page_1154.png
crt_82730_cb_status     db 01h, 03h			; 82730 CB: byte[0]=0x01 (START DISPLAY kommandobyte), byte[1]=0x03 (parameter)
crt_line_buf_toggle:
	dw 0000h					; Aktiv linjebuffer-selektor (0=buf0, skifter ved opdatering)
IF HAS_CCPM31
	dw 0050h					; Linjebuffer-bredde = 80 tegn
ELSE
	dw 0052h					; Linjebuffer-bredde = 82 tegn (v1.0)
ENDIF
crt_82730_line_desc_table:
	db 16 dup (0)					; 82730 line descriptor tabel (16 bytes DMA-deskriptorer)
	dw 0FFF7h					; Linje-ende markør (0xFFF7 = 65527 = alt sæt)
	dw 0000h					; Link pointer = nil
crt_cursor_col_cache    db 4 dup (0FFh)			; Markørkolonne-cache (0xFF = ugyldig/ikke-initialiseret)
crt_82730_dpb_desc_table db 8 dup (0)
; Intel 82730 Mode Block (Fig. 10, MPTR 0-44) — Handbook Vol. 2 p. 7-62
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf#page=1172
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/docs/82730/page_1172.png
crt_82730_text_timing_block:
IF NOT HAS_CCPM31
	; v1.0 10-linjers tekst timing-blok (5DD6h..5E03h)
	dw 1000h					; MPTR 0:  burst_length=16, burst_space=0
	dw 2F04h					; MPTR 2:  line_length=47, hsyncstp=4
	dw 0A2Dh					; MPTR 4:  hfldstrt=10, hfldstp=45
	dw 0A2Dh					; MPTR 6:  hbrdstrt=10, hbrdstp=45
	dw 0000h					; MPTR 8:  scroll_margin=0
	dw 0009h					; MPTR 10: char_row: lpr=9 (10 scanlinjer/tegnrække)
	dw 000Ah					; MPTR 12: nrmstrt=0, nrmstp=10
	dw 0005h					; MPTR 14: supstrt=0, supstp=5
	dw 0609h					; MPTR 16: substrt=6, substp=9
crt_82730_text_mode_params label word
	dw 0009h					; MPTR 18: cur1strt=0, cur1stp=9
	dw 0009h					; MPTR 20: cur2strt=0, cur2stp=9
	dw 0909h					; MPTR 22: u2_line_sel=9, u1_line_sel=9
	dw 0000h					; MPTR 24: field_attribute_mask=0
	dw 0138h					; MPTR 26: frame_length=312
	dw 0006h					; MPTR 28: vsyncstp=6
	dw 0024h					; MPTR 30: vfldstrt=36
	dw 011Eh					; MPTR 32: vfldstp=286
	dw 0000h					; MPTR 34: (RESERVED)
	dw 0000h					; MPTR 36: (RESERVED)
	dw 4701h					; MPTR 38: blink_ctrl: duty_cyc=4, cursor_blink=7, frame_int_count=1
crt_82730_text_drm_params:
	dw 4703h					; MPTR 40: duty_cyc=4, char_blink=7, flags=0x03
	dw 0FA04h					; MPTR 42: attribute_bit_selects=0xFA04
crt_82730_text_al0_params dw 0FFF9h			; MPTR 44: abs_line_count=0xFF, invisible_char/underline=0xF9
	; v1.0 10-linjers grafik timing-blok (5E04h..5E31h)
crt_82730_gfx_timing_block:
	dw 1000h					; MPTR 0:  burst_length=16, burst_space=0
	dw 2F04h					; MPTR 2:  line_length=47, hsyncstp=4
	dw 0A2Dh					; MPTR 4:  hfldstrt=10, hfldstp=45
	dw 0A2Dh					; MPTR 6:  hbrdstrt=10, hbrdstp=45
	dw 0000h					; MPTR 8:  scroll_margin=0
	dw 000Fh					; MPTR 10: char_row: lpr=15 (16 scanlinjer/tegnrække, grafik)
	dw 0010h					; MPTR 12: nrmstrt=0, nrmstp=16
	dw 0005h					; MPTR 14: supstrt=0, supstp=5
	dw 0609h					; MPTR 16: substrt=6, substp=9
	dw 0809h					; MPTR 18: cur1strt=8, cur1stp=9
	dw 0009h					; MPTR 20: cur2strt=0, cur2stp=9
	dw 0909h					; MPTR 22: u2_line_sel=9, u1_line_sel=9
	dw 0000h					; MPTR 24: field_attribute_mask=0
	dw 0138h					; MPTR 26: frame_length=312
	dw 0006h					; MPTR 28: vsyncstp=6
	dw 0021h					; MPTR 30: vfldstrt=33
	dw 011Fh					; MPTR 32: vfldstp=287
	dw 0000h					; MPTR 34: (RESERVED)
	dw 0000h					; MPTR 36: (RESERVED)
	dw 4701h					; MPTR 38: blink_ctrl: duty_cyc=4, cursor_blink=7, frame_int_count=1
	dw 4703h					; MPTR 40: duty_cyc=4, char_blink=7, flags=0x03
	dw 0FF00h					; MPTR 42: attribute_bit_selects=0xFF00
	dw 0FFFFh					; MPTR 44: abs_line_count=0xFF, invisible_char/underline=0xFF
ELSEIF HAS_V31_EXT
	; 14-linjers tekst timing-blok (791Eh..794Bh)
	dw 5000h					; MPTR 0:  burst_length=80, burst_space=0
	dw 3805h					; MPTR 2:  line_length=56, hsyncstp=5
	dw 0633h					; MPTR 4:  hfldstrt=6, hfldstp=51
	dw 0633h					; MPTR 6:  hbrdstrt=6, hbrdstp=51
	dw 0000h					; MPTR 8:  scroll_margin=0
	dw 000Dh					; MPTR 10: char_row: lpr=13 (14 scanlinjer/tegnrække)
	dw 000Eh					; MPTR 12: nrmstrt=0, nrmstp=14
	dw 0006h					; MPTR 14: supstrt=0, supstp=6
	dw 070Dh					; MPTR 16: substrt=7, substp=13
crt_82730_text_mode_params label word
	dw 000Dh					; MPTR 18: cur1strt=0, cur1stp=13
	dw 000Dh					; MPTR 20: cur2strt=0, cur2stp=13
	dw 0D0Dh					; MPTR 22: u2_line_sel=13, u1_line_sel=13
	dw 0000h					; MPTR 24: field_attribute_mask=0
	dw 0179h					; MPTR 26: frame_length=377
	dw 0004h					; MPTR 28: vsyncstp=4
	dw 0018h					; MPTR 30: vfldstrt=24
	dw 0176h					; MPTR 32: vfldstp=374
	dw 0000h					; MPTR 34: (RESERVED)
	dw 0000h					; MPTR 36: (RESERVED)
	dw 4701h					; MPTR 38: blink_ctrl: duty_cyc=4, cursor_blink=7, frame_int_count=1
crt_82730_text_drm_params:
	dw 4703h					; MPTR 40: duty_cyc=4, char_blink=7, flags=0x03
	dw 0FA04h					; MPTR 42: attribute_bit_selects=0xFA04
crt_82730_text_al0_params dw 0FFF8h			; MPTR 44: abs_line_count=0xFF, invisible_char/underline=0xF8
	; 14-linjers grafik timing-blok (794Ch..7979h)
crt_82730_14line_gfx_timing:
	dw 5000h					; MPTR 0:  burst_length=80, burst_space=0
	dw 3805h					; MPTR 2:  line_length=56, hsyncstp=5
	dw 0633h					; MPTR 4:  hfldstrt=6, hfldstp=51
	dw 0633h					; MPTR 6:  hbrdstrt=6, hbrdstp=51
	dw 0000h					; MPTR 8:  scroll_margin=0
	dw 000Fh					; MPTR 10: char_row: lpr=15 (16 scanlinjer/tegnrække, grafik)
	dw 0010h					; MPTR 12: nrmstrt=0, nrmstp=16
	dw 0006h					; MPTR 14: supstrt=0, supstp=6
	dw 070Dh					; MPTR 16: substrt=7, substp=13
	dw 0C0Dh					; MPTR 18: cur1strt=12, cur1stp=13
	dw 000Dh					; MPTR 20: cur2strt=0, cur2stp=13
	dw 0D0Dh					; MPTR 22: u2_line_sel=13, u1_line_sel=13
	dw 0000h					; MPTR 24: field_attribute_mask=0
	dw 0179h					; MPTR 26: frame_length=377
	dw 0004h					; MPTR 28: vsyncstp=4
	dw 0018h					; MPTR 30: vfldstrt=24
	dw 0176h					; MPTR 32: vfldstp=374
	dw 0000h					; MPTR 34: (RESERVED)
	dw 0000h					; MPTR 36: (RESERVED)
	dw 4701h					; MPTR 38: blink_ctrl: duty_cyc=4, cursor_blink=7, frame_int_count=1
	dw 4703h					; MPTR 40: duty_cyc=4, char_blink=7, flags=0x03
	dw 0FF00h					; MPTR 42: attribute_bit_selects=0xFF00
	dw 0FFFFh					; MPTR 44: abs_line_count=0xFF, invisible_char/underline=0xFF
	; 10-linjers tekst timing-blok (797Ah..79A7h)
crt_82730_10line_text_timing:
	dw 1000h					; MPTR 0:  burst_length=16, burst_space=0
	dw 2F03h					; MPTR 2:  line_length=47, hsyncstp=3
	dw 0629h					; MPTR 4:  hfldstrt=6, hfldstp=41
	dw 0629h					; MPTR 6:  hbrdstrt=6, hbrdstp=41
	dw 0000h					; MPTR 8:  scroll_margin=0
	dw 0009h					; MPTR 10: char_row: lpr=9 (10 scanlinjer/tegnrække)
	dw 000Ah					; MPTR 12: nrmstrt=0, nrmstp=10
	dw 0005h					; MPTR 14: supstrt=0, supstp=5
	dw 0609h					; MPTR 16: substrt=6, substp=9
	dw 0009h					; MPTR 18: cur1strt=0, cur1stp=9
	dw 0009h					; MPTR 20: cur2strt=0, cur2stp=9
	dw 0909h					; MPTR 22: u2_line_sel=9, u1_line_sel=9
	dw 0000h					; MPTR 24: field_attribute_mask=0
	dw 0138h					; MPTR 26: frame_length=312
	dw 0005h					; MPTR 28: vsyncstp=5
	dw 0024h					; MPTR 30: vfldstrt=36
	dw 011Eh					; MPTR 32: vfldstp=286
	dw 0000h					; MPTR 34: (RESERVED)
	dw 0000h					; MPTR 36: (RESERVED)
	dw 4701h					; MPTR 38: blink_ctrl: duty_cyc=4, cursor_blink=7, frame_int_count=1
	dw 4703h					; MPTR 40: duty_cyc=4, char_blink=7, flags=0x03
	dw 0FA04h					; MPTR 42: attribute_bit_selects=0xFA04
	dw 0FFF9h					; MPTR 44: abs_line_count=0xFF, invisible_char/underline=0xF9
	; 10-linjers grafik timing-blok (79A8h..79D5h)
crt_82730_gfx_timing_block:
	dw 1000h					; MPTR 0:  burst_length=16, burst_space=0
	dw 2F03h					; MPTR 2:  line_length=47, hsyncstp=3
	dw 0629h					; MPTR 4:  hfldstrt=6, hfldstp=41
	dw 0629h					; MPTR 6:  hbrdstrt=6, hbrdstp=41
	dw 001Fh					; MPTR 8:  scroll_margin=31
	dw 000Fh					; MPTR 10: char_row: lpr=15 (16 scanlinjer/tegnrække, grafik)
	dw 0010h					; MPTR 12: nrmstrt=0, nrmstp=16
	dw 0005h					; MPTR 14: supstrt=0, supstp=5
	dw 0609h					; MPTR 16: substrt=6, substp=9
	dw 0809h					; MPTR 18: cur1strt=8, cur1stp=9
	dw 0009h					; MPTR 20: cur2strt=0, cur2stp=9
	dw 0909h					; MPTR 22: u2_line_sel=9, u1_line_sel=9
	dw 0000h					; MPTR 24: field_attribute_mask=0
	dw 0138h					; MPTR 26: frame_length=312
	dw 0005h					; MPTR 28: vsyncstp=5
	dw 0020h					; MPTR 30: vfldstrt=32
	dw 0120h					; MPTR 32: vfldstp=288
	dw 0000h					; MPTR 34: (RESERVED)
	dw 0000h					; MPTR 36: (RESERVED)
	dw 4701h					; MPTR 38: blink_ctrl: duty_cyc=4, cursor_blink=7, frame_int_count=1
	dw 4703h					; MPTR 40: duty_cyc=4, char_blink=7, flags=0x03
	dw 0FF00h					; MPTR 42: attribute_bit_selects=0xFF00
	dw 0FFFFh					; MPTR 44: abs_line_count=0xFF, invisible_char/underline=0xFF
ELSE
	dw 1000h					; MB_INIT timing (tekst, 9 ord = 18 bytes) — Fig.10 MPTR 0–16 ; MPTR 0:  burst_length=16, burst_space=0
	dw 2F03h					; MPTR 2:  line_length=47, hsyncstp=3
	dw 0629h					; MPTR 4:  hfldstrt=6, hfldstp=41
	dw 0629h					; MPTR 6:  hbrdstrt=6, hbrdstp=41
	dw 0000h					; MPTR 8:  scroll_margin=0
	dw 0009h					; MPTR 10: char_row: lpr=9 (10 scanlinjer/tegnrække)
	dw 000Ah					; MPTR 12: nrmstrt=0, nrmstp=10
	dw 0005h					; MPTR 14: supstrt=0, supstp=5
	dw 0609h					; MPTR 16: substrt=6, substp=9
crt_82730_text_mode_params label word
	dw 0009h					; MB_INIT mode (11 ord = 22 bytes) — Fig.10 MPTR 18–38 ; MPTR 18: cur1strt=0, cur1stp=9
	dw 0009h					; MPTR 20: cur2strt=0, cur2stp=9
	dw 0909h					; MPTR 22: u2_line_sel=9, u1_line_sel=9
	dw 0000h					; MPTR 24: field_attribute_mask=0
	dw 0138h					; MPTR 26: frame_length=312
	dw 0005h					; MPTR 28: vsyncstp=5
	dw 0024h					; MPTR 30: vfldstrt=36
	dw 011Eh					; MPTR 32: vfldstp=286
	dw 0000h					; MPTR 34: (RESERVED)
	dw 0000h					; MPTR 36: (RESERVED)
	dw 4701h					; MPTR 38: blink_ctrl: duty_cyc=4, cursor_blink=7, frame_int_count=1
crt_82730_text_drm_params:
	dw 4703h					; MB_INIT blink/attr (2 ord = 4 bytes) — Fig.10 MPTR 40–42 ; MPTR 40: duty_cyc=4, char_blink=7, flags=0x03
	dw 0FA04h					; MPTR 42: attribute_bit_selects=0xFA04
crt_82730_text_al0_params dw 0FFF9h			; MB_INIT underline/invisible (1 ord = 2 bytes) — Fig.10 MPTR 44 ; MPTR 44: abs_line_count=0xFF, invisible_char/underline=0xF9
; Intel 82730 Mode Block (Fig. 10, MPTR 0-44, grafik) — Handbook Vol. 2 p. 7-62
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf#page=1172
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/docs/82730/page_1172.png
crt_82730_gfx_timing_block:
	dw 1000h					; MB_INIT komplet (grafik, 23 ord = 46 bytes) — Fig.10 MPTR 0–44 ; MPTR 0:  burst_length=16, burst_space=0
	dw 2F03h					; MPTR 2:  line_length=47, hsyncstp=3
	dw 0629h					; MPTR 4:  hfldstrt=6, hfldstp=41
	dw 0629h					; MPTR 6:  hbrdstrt=6, hbrdstp=41
	dw 0000h					; MPTR 8:  scroll_margin=0
	dw 000Fh					; MPTR 10: char_row: lpr=15 (16 scanlinjer/tegnrække, grafik)
	dw 0010h					; MPTR 12: nrmstrt=0, nrmstp=16
	dw 0005h					; MPTR 14: supstrt=0, supstp=5
	dw 0609h					; MPTR 16: substrt=6, substp=9
	dw 0809h					; MPTR 18: cur1strt=8, cur1stp=9
	dw 0009h					; MPTR 20: cur2strt=0, cur2stp=9
	dw 0909h					; MPTR 22: u2_line_sel=9, u1_line_sel=9
	dw 0000h					; MPTR 24: field_attribute_mask=0
	dw 0138h					; MPTR 26: frame_length=312
	dw 0005h					; MPTR 28: vsyncstp=5
	dw 0020h					; MPTR 30: vfldstrt=32
	dw 0120h					; MPTR 32: vfldstp=288
	dw 0000h					; MPTR 34: (RESERVED)
	dw 0000h					; MPTR 36: (RESERVED)
	dw 4701h					; MPTR 38: blink_ctrl: duty_cyc=4, cursor_blink=7, frame_int_count=1
	dw 4703h					; MPTR 40: duty_cyc=4, char_blink=7, flags=0x03
	dw 0FF00h					; MPTR 42: attribute_bit_selects=0xFF00
	dw 0FFFFh					; MPTR 44: abs_line_count=0xFF, invisible_char/underline=0xFF (alle sæt)
ENDIF
crt_82730_buf1_hdr      db 4 dup (0)
crt_dma_line_buf_0:
IF HAS_CCPM31
	db 125 dup (0)
ELSE
	db 117 dup (0)
ENDIF
; Scroll-template til blød scroll (Table 4 opcodes 84/85/88). Word-format: 82730
; henter LE-ord; bit15=1 => kommando med opcode i HØJ byte og parameter i LAV byte
; (MAME i82730: execute_datastream_command(data>>8, data&0xff)). Template ligger
; umiddelbart efter nulfeltet: v1.0 (117 null) => +0x75..+0x7B, param-slotter
; A=+0x74/B=+0x78; CCPM31 (125 null) => +0x7D..+0x83, slotter A=+0x7C/B=+0x80.
; Ord ved A = [param,84h] = SL SCROLL STRT(param), ved B = [param,85h] = SL SCROLL
; END(param); hver efterfulgt af 0x8800 = ENDSTRG. Scroll-koden skriver kun
; parameter-bytejne (v1.0 op: 2/1->4/3->8/7->12/11, ned: 8/7->6/5->4/3->2/1,
; A=B+1, ±4 pr. trin; CCPM31 v2.2: shift 5/3 byttet, v3.1: crt_geom_lpr styret).
	db 84h, 00h, 88h, 00h, 85h, 00h, 88h		; Template-param = 0; se kommentar over
crt_82730_buf2_hdr      db 4 dup (0)
crt_dma_line_buf_1:
IF HAS_CCPM31
	db 125 dup (0)
ELSE
	db 117 dup (0)
ENDIF
	db 84h, 00h, 88h, 00h, 85h, 00h, 88h		; Samme scroll-template som buf_0 (kommentar over)
; Intel 82730 Datastream Commands (Table 4) — Handbook Vol. 2 p. 7-51
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf#page=1161
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/docs/82730/page_1161.png
crt_82730_buf_tail_desc:
	dw 8E00h					; 82730 display list (3 ord = 6 bytes), Handbook Vol.2 kap.7 p.7-51 ; cmd=0x8E SET_FIELD_ATTRIB, param=0x00
	dw 0000h					; tegn-data: char=0x00, attr=0x00
	dw 8301h					; cmd=0x83 FULROWDESCRPT, param=0x01
; Intel 82730 CRT Text Coprocessor DMA Descriptors
IF NOT HAS_CCPM31
crt_dma_desc_count      dw 0009h			; Antal aktive scanlinjer pr. tegnrække
crt_dma_desc_attr_ptr   dw 8800h			; Attribut-deskriptor adresse
ELSEIF HAS_V31_EXT
crt_dma_desc_count      dw 0000h			; Antal aktive scanlinjer pr. tegnrække (sættes ved init)
ELSE
crt_dma_desc_count      dw 0009h			; Antal aktive scanlinjer pr. tegnrække (tekst: 9, grafik: 15)
ENDIF
IF HAS_CCPM31
crt_dma_desc_buf_ptr    dw 8750h			; Buffer-pointer til skærmattributter / tegnram
crt_dma_desc_attr_ptr   dw 8800h			; Attribut-deskriptor adresse
ENDIF

; 82730 General Command Block (GCB) — 8 bytes, Handbook Vol. 2 p. 7-44 (Fig. 5b)
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf#page=1154
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/docs/82730/page_1154.png
; GCB format: byte[0]=status, byte[1]=command, word[2]=flags, word[4]=max_dma_count, word[6]=link
crt_dma_desc_block:
	dw 8301h					; byte[0]=busy(0x83), byte[1]=cmd 0x01 START DISPLAY
	dw 0400h					; word[2]: flags (list_switch=bit7, auto_lf=bit6)
	dw 8A50h					; word[4]: max_dma_count=0x50=80 tegn/linje
	dw 0000h					; word[6]: link pointer (0 = kædeslut)
IF NOT HAS_CCPM31
	dw 8200h					; v1.0 82730 stop-kommando (5F44h)
ENDIF

vmenu_line_render_buffer db 60 dup (0)			; Venstre del af skærmens linjebuffer
vmenu_line_render_buf_mid db 50 dup (0)			; Midterste del af skærmens linjebuffer
vmenu_line_render_buf_end db 50 dup (0)			; Højre del af skærmens linjebuffer
; Intel 82730 Datastream Commands (Table 4) — Handbook Vol. 2 p. 7-51
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf#page=1161
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/docs/82730/page_1161.png
xios_crt_mode_line_table dw 8100h			; 82730 Line Mode Table header (2 bytes) ; cmd=0x81 EOF (end of frame), param=0x00
IF NOT HAS_CCPM31
crt_dma_line_table_entry:
	dw 24FFh, 8A50h, 0000h, 8100h			; v1.0 82730 line table entry (5FE8h..5FEFh)
ELSE
crt_dma_line_table_entry:
	dw 8752h					; 82730 Line Table entry (10 bytes = 5 ord) ; cmd=0x87 LD_MAX_DMA_COUNT, param=0x52=82
	dw 0CFFh					; cmd=0x0C (char data: char=0xFF, attr=0x0C)
	dw 8A50h					; cmd=0x8A REPEAT, param=0x50=80
	dw 0820h					; cmd=0x08 (char data: char=0x20=SPACE, attr=0x08)
	dw 8100h					; cmd=0x81 EOF
xios_vmenu_line_offsets:
	dw 0*160, 1*160, 2*160, 3*160, 4*160, 5*160, 6*160	; Byte-offset pr. skærmlinje (13 rækker × 80 tegn × 2 bytes)
	dw 7*160, 8*160, 9*160, 10*160, 11*160, 12*160
IF HAS_V31_EXT
	dw 13*160, 14*160, 15*160, 16*160, 17*160, 18*160
	dw 19*160, 20*160, 21*160, 22*160, 23*160
	dw vmenu_line_render_buffer			; 7BD6h
xios_crt_font_ptr_10line dd 0FFF80000h			; 7BD8h
xios_crt_font_ptr_14line dd 0FFF80004h			; 7BDCh
crt_v31_geom_params:					; 7BE0h..7BEDh (14 bytes skærmgeometri)
crt_geom_flag0          db 0			; +0x00
crt_geom_lpr            db 0			; +0x01 Scanlinjer pr. tegnrække (10 eller 14)
crt_geom_font_h         db 0			; +0x02 Tegnsnitshøjde (7 eller 9)
crt_geom_rows_w         dw 0			; +0x03 Grafik-linjepar pr. skærm (23h / 2Dh)
crt_geom_step_w         dw 0			; +0x05 DMA/grafik linje-step (10h / 16h)
crt_geom_stride_w       dw 0			; +0x07 Linje-stride i words (100h / 160h)
crt_geom_pad9           db 0			; +0x09
crt_geom_14line_flag    dw 0			; +0x0A 0FFFFh = 14-linjers skærm, 0 = 10-linjers
crt_geom_scroll_step    db 0			; +0x0C Rulnings-trin (6 / 8)
crt_geom_padD           db 0			; +0x0D
fdc_v31_spinup_ticks    dw 003Ch			; 7BEEh..7BEFh (50 eller 60 Hz ticks/sek)
ELSE

; -----------------------------------------------------------------------------
; Terminal Linje-Tabel & int3 Padding
; -----------------------------------------------------------------------------
vmenu_screen_line_table:
	; VRAM-offsets for linje 13-23 (13×160=2080=0x820, trin=160 bytes pr. linje à 80 tegn×2 bytes):
	dw 0820h, 08C0h, 0960h, 0A00h, 0AA0h, 0B40h, 0BE0h, 0C80h, 0D20h, 0DC0h, 0E60h
	dw vmenu_line_render_buffer
; Pointer til standardskrifttype i Piccoline Boot-EPROM (0xFFF8:0000)
; efterfulgt af tabel over konsollernes custom font far-pointere
xios_crt_font_ptr:
	dw 0000h					; = xios_crt_font_rom_ptr (default font far-pointer, 0xFFF8:0000) ; Offset i Boot-ROM
	dw 0FFF8h					; Segment 0xFFF8 (fysisk 0xFFF80 i EPROM)
	dw 0000h, 0000h					; 4 nul-bytes efter xios_crt_font_ptr (resten til XIOS_INT3 aligns med 00h)
ENDIF
ENDIF

