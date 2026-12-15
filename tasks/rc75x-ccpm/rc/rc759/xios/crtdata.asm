; =============================================================================
; RC759 Piccoline XIOS — Modul CRTDATA: 82730 Command Block, MPTR-tabeller, Linjebuffere & GCB
; =============================================================================

; Intel 82730 Command Block / Control Structure (Fig. 5b) — Handbook Vol. 2 p. 7-44
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf#page=1154
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/docs/82730/page_1154.png
crt_82730_cb_status     db 01h, 03h			; 82730 CB: byte[0]=0x01 (START DISPLAY kommandobyte), byte[1]=0x03 (parameter)
crt_line_buf_toggle:
	dw 0000h					; Aktiv linjebuffer-selektor (0=buf0, skifter ved opdatering)
	dw 0050h					; Linjebuffer-bredde = 80 tegn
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
crt_82730_buf1_hdr      db 4 dup (0)
crt_dma_line_buf_0:
	db 125 dup (0)
	db 84h, 00h, 88h, 00h, 85h, 00h, 88h		; Sentinel (XIOS-intern): uden for max_dma_count=80
crt_82730_buf2_hdr      db 4 dup (0)
crt_dma_line_buf_1:
	db 125 dup (0)
	db 84h, 00h, 88h, 00h, 85h, 00h, 88h		; Sentinel (XIOS-intern): uden for max_dma_count=80
; Intel 82730 Datastream Commands (Table 4) — Handbook Vol. 2 p. 7-51
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf#page=1161
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/docs/82730/page_1161.png
crt_82730_buf_tail_desc:
	dw 8E00h					; 82730 display list (3 ord = 6 bytes), Handbook Vol.2 kap.7 p.7-51 ; cmd=0x8E SET_FIELD_ATTRIB, param=0x00
	dw 0000h					; tegn-data: char=0x00, attr=0x00
	dw 8301h					; cmd=0x83 FULROWDESCRPT, param=0x01
; Intel 82730 CRT Text Coprocessor DMA Descriptors
crt_dma_desc_count      dw 0009h			; Antal aktive scanlinjer pr. tegnrække (tekst: 9, grafik: 15)
crt_dma_desc_buf_ptr    dw 8750h			; Buffer-pointer til skærmattributter / tegnram
crt_dma_desc_attr_ptr   dw 8800h			; Attribut-deskriptor adresse

; 82730 General Command Block (GCB) — 8 bytes, Handbook Vol. 2 p. 7-44 (Fig. 5b)
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf#page=1154
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/docs/82730/page_1154.png
; GCB format: byte[0]=status, byte[1]=command, word[2]=flags, word[4]=max_dma_count, word[6]=link
crt_dma_desc_block:
	dw 8301h					; byte[0]=busy(0x83), byte[1]=cmd 0x01 START DISPLAY
	dw 0400h					; word[2]: flags (list_switch=bit7, auto_lf=bit6)
	dw 8A50h					; word[4]: max_dma_count=0x50=80 tegn/linje
	dw 0000h					; word[6]: link pointer (0 = kædeslut)

vmenu_line_render_buffer db 60 dup (0)			; Venstre del af skærmens linjebuffer
vmenu_line_render_buf_mid db 50 dup (0)			; Midterste del af skærmens linjebuffer
vmenu_line_render_buf_end db 50 dup (0)			; Højre del af skærmens linjebuffer
; Intel 82730 Datastream Commands (Table 4) — Handbook Vol. 2 p. 7-51
;   https://archive.org/download/bitsavers_inteldataBrocessorandPeripheralHandbookVolume2_98878032/1987_Intel_Microprocessor_and_Peripheral_Handbook_Volume_2.pdf#page=1161
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/docs/82730/page_1161.png
xios_crt_mode_line_table dw 8100h			; 82730 Line Mode Table header (2 bytes) ; cmd=0x81 EOF (end of frame), param=0x00
crt_dma_line_table_entry:
	dw 8752h					; 82730 Line Table entry (10 bytes = 5 ord) ; cmd=0x87 LD_MAX_DMA_COUNT, param=0x52=82
	dw 0CFFh					; cmd=0x0C (char data: char=0xFF, attr=0x0C)
	dw 8A50h					; cmd=0x8A REPEAT, param=0x50=80
	dw 0820h					; cmd=0x08 (char data: char=0x20=SPACE, attr=0x08)
	dw 8100h					; cmd=0x81 EOF
xios_vmenu_line_offsets:
	dw 0*160, 1*160, 2*160, 3*160, 4*160, 5*160, 6*160	; Byte-offset pr. skærmlinje (13 rækker × 80 tegn × 2 bytes)
	dw 7*160, 8*160, 9*160, 10*160, 11*160, 12*160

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
xios_crt_custom_font_ptrs dw (NUM_VIR_CONS * 2) dup (0000h)	; Custom font far pointers (2 words pr. konsol)

xios_int3_padding       db 256 dup (0CCh)		; int3 padding

