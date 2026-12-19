;=============================================================================
; TABLES.ASM -- RC759 Piccoline lookup-tabeller, system-strenge, IVT-prototype
; Assembler: DR ASM86 v1.1 (CP/M-86)
; Linkes med: LINK86 DISPLAY_INIT.OBJ, FONTDATA.OBJ, TABLES.OBJ, ...
;
; Daekning: F800:2162h-383Fh (5854 bytes)
;   2162h-21D0h  Scancode-til-ASCII konverteringstabel (111 bytes)
;   21D1h-2247h  Selftest/POST fejlbeskeder (Pascal-strenge)
;   2248h-22B7h  IVT-prototype (Interrupt Vector Table, 112 bytes)
;   22B8h-383Bh  System-strenge, tabeller, net-konfig mm.
;   383Ch-383Fh  Paragraf-justering (4 x 0FFh)
;
; CRC32 kilde-PROM: 3a777d56 (rc759-1-2.1.rom)
;
; Bemærk: ASM86 v1.1 understøtter ikke NAME/PUBLIC/EXTRN.
;=============================================================================

        DSEG    02162h
        ORG     02162h

; ============================================================================
; --- table_keyboard_scancodes: Scancode til ASCII / styretaster konverteringstabel (2162h - 21D1h) ---
table_keyboard_scancodes DB  039h, 020h  ; pos=57 (Space) -> ' ' [2162h]
    DB  04Fh, 092h  ; pos=79 (PilOp) -> 092h [2164h]
    DB  050h, 093h  ; pos=80 (PilNed) -> 093h [2166h]
    DB  04Dh, 090h  ; pos=77 (PilVenstre) -> 090h [2168h]
    DB  04Eh, 091h  ; pos=78 (PilHoejre) -> 091h [216Ah]
    DB  037h, 01Bh  ; pos=55 (Alt) -> 01Bh [216Ch]
    DB  01Ch, 00Dh  ; pos=28 (Enter) -> 00Dh [216Eh]
    DB  00Eh, 058h  ; pos=14 (Backspace) -> 'X' [2170h]
    DB  033h, 02Ch  ; pos=51 (,) -> ',' [2172h]
    DB  00Bh, 030h  ; pos=11 (0) -> '0' [2174h]
    DB  002h, 031h  ; pos= 2 (1) -> '1' [2176h]
    DB  003h, 032h  ; pos= 3 (2) -> '2' [2178h]
    DB  004h, 033h  ; pos= 4 (3) -> '3' [217Ah]
    DB  005h, 034h  ; pos= 5 (4) -> '4' [217Ch]
    DB  006h, 035h  ; pos= 6 (5) -> '5' [217Eh]
    DB  007h, 036h  ; pos= 7 (6) -> '6' [2180h]
    DB  008h, 037h  ; pos= 8 (7) -> '7' [2182h]
    DB  009h, 038h  ; pos= 9 (8) -> '8' [2184h]
    DB  00Ah, 039h  ; pos=10 (9) -> '9' [2186h]
    DB  061h, 030h  ; pos=97 (Num0) -> '0' [2188h]
    DB  05Dh, 031h  ; pos=93 (Num1) -> '1' [218Ah]
    DB  05Eh, 032h  ; pos=94 (Num2) -> '2' [218Ch]
    DB  05Fh, 033h  ; pos=95 (Num3) -> '3' [218Eh]
    DB  058h, 034h  ; pos=88 (Num4) -> '4' [2190h]
    DB  059h, 035h  ; pos=89 (Num5) -> '5' [2192h]
    DB  05Ah, 036h  ; pos=90 (Num6) -> '6' [2194h]
    DB  053h, 037h  ; pos=83 (Num7) -> '7' [2196h]
    DB  054h, 038h  ; pos=84 (Num8) -> '8' [2198h]
    DB  055h, 039h  ; pos=85 (Num9) -> '9' [219Ah]
    DB  01Eh, 041h  ; pos=30 (a) -> 'A' [219Ch]
    DB  030h, 042h  ; pos=48 (b) -> 'B' [219Eh]
    DB  02Eh, 043h  ; pos=46 (c) -> 'C' [21A0h]
    DB  020h, 044h  ; pos=32 (d) -> 'D' [21A2h]
    DB  012h, 045h  ; pos=18 (e) -> 'E' [21A4h]
    DB  021h, 046h  ; pos=33 (f) -> 'F' [21A6h]
    DB  022h, 047h  ; pos=34 (g) -> 'G' [21A8h]
    DB  023h, 048h  ; pos=35 (h) -> 'H' [21AAh]
    DB  024h, 04Ah  ; pos=36 (j) -> 'J' [21ACh]
    DB  017h, 049h  ; pos=23 (i) -> 'I' [21AEh]
    DB  025h, 04Bh  ; pos=37 (k) -> 'K' [21B0h]
    DB  026h, 04Ch  ; pos=38 (l) -> 'L' [21B2h]
    DB  032h, 04Dh  ; pos=50 (m) -> 'M' [21B4h]
    DB  031h, 04Eh  ; pos=49 (n) -> 'N' [21B6h]
    DB  018h, 04Fh  ; pos=24 (o) -> 'O' [21B8h]
    DB  019h, 050h  ; pos=25 (p) -> 'P' [21BAh]
    DB  011h, 057h  ; pos=17 (w) -> 'W' [21BCh]
    DB  02Dh, 058h  ; pos=45 (x) -> 'X' [21BEh]
    DB  015h, 059h  ; pos=21 (y) -> 'Y' [21C0h]
    DB  010h, 051h  ; pos=16 (q) -> 'Q' [21C2h]
    DB  013h, 052h  ; pos=19 (r) -> 'R' [21C4h]
    DB  01Fh, 053h  ; pos=31 (s) -> 'S' [21C6h]
    DB  014h, 054h  ; pos=20 (t) -> 'T' [21C8h]
    DB  016h, 055h  ; pos=22 (u) -> 'U' [21CAh]
    DB  02Fh, 056h  ; pos=47 (v) -> 'V' [21CCh]
    DB  02Ch, 05Ah  ; pos=44 (z) -> 'Z' [21CEh]
    DB  000h  ; terminator [21D0h]

; --- str_selftest_error_messages: Selftest og POST fejlmeddelelser (Pascal counted strings) (21D1h - 2248h) ---
str_selftest_error_messages:
; Pascal-streng kode=01h: "Prom checksum error" (21 tegn)
err_prom_checksum DB  015h  ; Laengde: 21 tegn [21D1h]
str_prom_checksum_error DB  ' Prom checksum error '  ; [21D2h]

    DB  003h  ; separatortegn [21E7h]
; Pascal-streng kode=02h: "RAM memory error" (17 tegn)
err_ram_memory DB  011h  ; Laengde: 17 tegn [21E8h]
str_ram_memory_error DB  'RAM memory error '  ; [21E9h]

    DB  006h  ; separatortegn [21FAh]
    DB  ':'  ; [21FBh]

str_memory_test_header DB  'Memory test :'  ; [21FCh]

; Pascal-streng kode=05h: "illegal interrupt" (17 tegn)
err_illegal_interrupt DB  011h  ; Laengde: 17 tegn [2209h]
    DB  'illegal interrupt'  ; [220Ah]

    DB  004h  ; separatortegn [221Bh]
; Pascal-streng kode=08h: ">> instruction exception" (24 tegn)
err_instruction_exception DB  018h  ; Laengde: 24 tegn [221Ch]
    DB  '>> instruction exception'  ; [221Dh]

    DB  0FFh  ; end-marker [2235h]
; Pascal-streng kode=10h: "crt status error" (16 tegn)
err_crt_status DB  010h  ; Laengde: 16 tegn [2236h]
    DB  'crt status error'  ; [2237h]

    DB  003h  ; separatortegn [2247h]

; --- prototype_ivt_table: Initialiseringsvektorer for Interrupt Vector Table (IVT 0000:0000) (2248h - 22B8h) ---
prototype_ivt_table DW  00AB5h, 0FB84h  ; Int 00h (0000:0000h): Divisionsfejl exception (CPU) (FB84:0AB5h)
    DW  00AB5h, 0FB84h  ; Int 01h (0000:0004h): Enkeltskridt / Debug (CPU) (FB84:0AB5h)
    DW  00AC1h, 0FB84h  ; Int 02h (0000:0008h): NMI ikke-maskerbar afbrydelse (CPU) (FB84:0AC1h)
    DW  00AB5h, 0FB84h  ; Int 03h (0000:000Ch): Brudpunkt (CPU) (FB84:0AB5h)
    DW  00AB5h, 0FB84h  ; Int 04h (0000:0010h): Overflow / INTO (CPU) (FB84:0AB5h)
    DW  00AB5h, 0FB84h  ; Int 05h (0000:0014h): BOUND arraygrænsefejl exception (CPU) (FB84:0AB5h)
    DW  00AB5h, 0FB84h  ; Int 06h (0000:0018h): Ugyldig opkode exception (CPU) (FB84:0AB5h)
    DW  00AB5h, 0FB84h  ; Int 07h (0000:001Ch): ESC opkode exception / 8087 ikke tilstede (CPU) (FB84:0AB5h)
    DW  00AD7h, 0FB84h  ; Int 08h (0000:0020h): 80186 intern Timer 0 afbrydelse (Appendix C type 8) (FB84:0AD7h)
    DW  00ABBh, 0FB84h  ; Int 09h (0000:0024h): 80186 reserveret -- ikke defineret i Appendix C; prototype: isr_82730_attention_done (FB84:0ABBh)
    DW  00AD7h, 0FB84h  ; Int 0Ah (0000:0028h): 80186 intern DMA kanal 0 afbrydelse (Appendix C type 10) (FB84:0AD7h)
    DW  00AD7h, 0FB84h  ; Int 0Bh (0000:002Ch): 80186 intern DMA kanal 1 afbrydelse (Appendix C type 11) (FB84:0AD7h)
    DW  00AD7h, 0FB84h  ; Int 0Ch (0000:0030h): 80186 INT0 ekstern pin (Appendix C type 12) (FB84:0AD7h)
    DW  00483h, 0FB84h  ; Int 0Dh (0000:0034h): 80186 INT1 ekstern pin / iSBX INTRO (Appendix C type 13) (FB84:0483h)
    DW  00AD7h, 0FB84h  ; Int 0Eh (0000:0038h): 80186 INT2 ekstern pin (Appendix C type 14) (FB84:0AD7h)
    DW  00AD7h, 0FB84h  ; Int 0Fh (0000:003Ch): 80186 INT3 ekstern pin / iSBX INTR1 (Appendix C type 15) (FB84:0AD7h)
    DW  00ABBh, 0FB84h  ; Int 10h (0000:0040h): 80186 reserveret -- ikke defineret i Appendix C (FB84:0ABBh)
    DW  00ABBh, 0FB84h  ; Int 11h (0000:0044h): 80186 reserveret -- ikke defineret i Appendix C (FB84:0ABBh)
    DW  00AD7h, 0FB84h  ; Int 12h (0000:0048h): 80186 intern Timer 1 afbrydelse (Appendix C type 18) (FB84:0AD7h)
    DW  00AD7h, 0FB84h  ; Int 13h (0000:004Ch): 80186 intern Timer 2 afbrydelse (Appendix C type 19) (FB84:0AD7h)
prototype_ivt_int14_entries DW  00AD7h, 0FB84h  ; Int 14h (0000:0050h): 80186 reserveret -- ikke defineret i Appendix C (FB84:0AD7h)  ; [2298h]
    DW  00428h, 0FB84h  ; Int 15h (0000:0054h): 80186 reserveret -- ikke defineret i Appendix C; prototype: isr_keyboard_scancode (FB84:0428h) (FB84:0428h)
    DW  00AD7h, 0FB84h  ; Int 16h (0000:0058h): 80186 reserveret -- ikke defineret i Appendix C (FB84:0AD7h)
    DW  00AD7h, 0FB84h  ; Int 17h (0000:005Ch): 80186 reserveret -- ikke defineret i Appendix C (FB84:0AD7h)
    DW  00A60h, 0FB84h  ; Int 18h (0000:0060h): 80186 reserveret -- ikke defineret i Appendix C (FB84:0A60h)
    DW  00AD7h, 0FB84h  ; Int 19h (0000:0064h): 80186 reserveret -- ikke defineret i Appendix C (FB84:0AD7h)
    DW  00AD7h, 0FB84h  ; Int 1Ah (0000:0068h): 80186 reserveret -- ikke defineret i Appendix C (FB84:0AD7h)
    DW  00AD7h, 0FB84h  ; Int 1Bh (0000:006Ch): 80186 reserveret -- ikke defineret i Appendix C (FB84:0AD7h)

; --- str_snooper_commands: Snooper monitor / memory debugger prompt-tekster (22B8h - 2379h) ---
str_snooper_commands DB  '>> Snooper', 0Dh, 0Ah
str_snooper_exit_hdr DB  '>> End of snooper', 0Dh, 0Ah  ; [22C4h]
str_snooper_command_list DB  0Dh, 0Ah  ; [22D7h]
    DB  '<O> : output to port', 0Dh, 0Ah
    DB  '<I> : input from port', 0Dh, 0Ah
    DB  '<N> : substitute word', 0Dh, 0Ah
    DB  '<M> : display memory', 0Dh, 0Ah
    DB  '<,> : continue selected', 0Dh, 0Ah
    DB  '<X> : exit from snooper', 0Dh, 0Ah
    DB  0FFh  ; RC759 display format-/slut-kode
str_snooper_mem_port_hdr DB  'port :'  ; [2366h]
str_snooper_mem_data_hdr DB  ' data :'  ; [236Ch]
str_snooper_mem_segm_hdr DB  'segm.:'  ; [2373h]

; --- str_piccoline_test_banner: Banner: *** PICCOLINE TEST, V.2.1 *** (2379h - 2396h) ---
str_piccoline_test_banner DB  '*** PICCOLINE TEST, V.2.1 ***'

; --- str_piccoline_selftest_banner: Banner: *** PICCOLINE, PC, Selftest, V.2.1 *** (2396h - 23CDh) ---
str_piccoline_selftest_banner DB  0Dh
    DB  '*** PICCOLINE, PC, Selftest, V.2.1 ***'
str_selftest_error_halt DB  0Dh, 0Ah  ; [23BDh]
str_selftest_error_indicator DB  ' error ', 0Dh, 0Ah  ; [23BFh]
str_selftest_end_text DB  'END', 0Dh, 0Ah  ; [23C8h]

; --- str_error_formatting: Register-/fejlformat-skabelon + fast-bred selftest-optioner (23CDh - 24A4h) ---
str_error_formatting:
str_err_fld_addr DB  ', addr.:'  ; [23CDh]
str_err_fld_exp DB  ' , exp.:'  ; [23D5h]
str_err_fld_rec DB  ' , rec.:'  ; [23DDh]
str_err_fld_lev DB  ' , lev.:'  ; [23E5h]
str_err_fld_reg DB  ' , reg.:'  ; [23EDh]
str_err_fld_segm DB  ', segm.:'  ; [23F5h]
str_err_fld_stat DB  ', stat :'  ; [23FDh]
str_drive_prompt_line DB  '  drive:'  ; [2405h]
str_drive_prompt_query DB  ' ? <Y/N>, '  ; [240Dh]
str_param_menu_title DB  '> Parameters <', 0Dh, 0Ah  ; [2417h]
str_selftest_opt_halt DB  'halt on error        '  ; [2427h] (21 tegn)
str_selftest_opt_loop DB  'loop in test         '  ; [243Ch] (21 tegn)
str_selftest_opt_boot DB  'boot after test      '  ; [2451h] (21 tegn)
str_selftest_opt_nostatus DB  'suppress status check'  ; [2466h] (21 tegn)
str_selftest_opt_nodata DB  'suppress data check  '  ; [247Bh] (21 tegn)
err_test_no_too_big DB  012h, 'test no.: too big!'  ; [2490h] Pascal-streng kode=07h (18 tegn)
    DB  0FFh  ; [24A3h] end-marker

; --- str_selftest_menu: Selftest menu-tekster (CRLF-afgraenset fra 24A4h til 2609h) (24A4h - 2609h) ---
str_selftest_menu DB  '--HALTED--', 0Dh, 0Ah
str_selftest_pass_line DB  '**** pass :'  ; [24B0h]
str_selftest_menu_body DB  0Dh, 0Ah  ; [24BBh]
    DB  '---- MENU ----', 0Dh, 0Ah
    DB  '<0>: proceed test', 0Dh, 0Ah
    DB  '<1>: '
str_selftest_list_title DB  'list of tests', 0Dh, 0Ah  ; [24E5h]
    DB  '<2>: enter snooper', 0Dh, 0Ah
    DB  '<3>: change parameters', 0Dh, 0Ah
    DB  '<4>: show hardware configuration', 0Dh, 0Ah
    DB  '<5>: CONFIG PROGRAM', 0Dh, 0Ah
    DB  0Dh, 0Ah
    DB  'SELECT FROM MENU :'
    DB  0FFh  ; RC759 display format-/slut-kode
str_hw_config_data_header DB  'RAM size, NET, DPA ADAPTER, iSBX controller', 0Dh, 0Ah  ; [256Ch]
str_hw_kb_yes_no DB  ' KB  YES     KB  NO     '
str_hw_status_col2 DB  '  YES          NO       '  ; [25B1h]
str_hw_remote_printer DB  ' Remote Printer NOT READY '
str_hw_no_dpa DB  ' No DPA Adapter  '
str_hw_no_floppy DB  'NO FLOPPY RESERVATION '

; --- diag_test_menu_config: Fejlformat-deskriptortabel (7 x 5 bytes: DW str_ptr, DW ram_off, DB flag) (260Ah - 262Dh) ---
diag_test_menu_config DW  023CDh
    DW  00000h  ; [260Ch] offset +00h
    DB  002h  ; [260Eh] flag 02h
    DW  023D5h
    DW  00002h  ; [2611h] offset +02h
    DB  003h  ; [2613h] flag 03h
    DW  023DDh
    DW  00004h  ; [2616h] offset +04h
    DB  0FFh  ; [2618h] flag FFh
    DW  023E5h
    DW  00000h  ; [261Bh] offset +00h
    DB  0FFh  ; [261Dh] flag FFh
    DW  023EDh
    DW  00000h  ; [2620h] offset +00h
    DB  002h  ; [2622h] flag 02h
    DW  023F5h
    DW  00006h  ; [2625h] offset +06h
    DB  001h  ; [2627h] flag 01h
    DW  023FDh
    DW  00004h  ; [262Ah] offset +04h
    DB  0FFh  ; [262Ch] flag FFh

; --- diag_test_jump_table: Tabel over de 15 POST selftest-funktioner i FB84-segmentet (CALL [ES:DI+262Dh]) (262Dh - 264Bh) ---
diag_test_jump_table DW  00524h  ; Test  0: Selftest initialisering / dummy
    DW  014D6h  ; Test  1: RAM refresh & hukommelsestest (FB84:14D6h)
    DW  01A79h  ; Test  2: Intel 8255 PPI interface test (FB84:1A79h)
    DW  01AF6h  ; Test  3: Lokal Centronics printerport test (FB84:1AF6h)
    DW  01ADAh  ; Test  4: Non-volatile memory (NVRAM) test (FB84:1ADAh)
    DW  01530h  ; Test  5: 80186 Timer 0/1/2 test (FB84:1530h)
    DW  01693h  ; Test  6: 80186 DMA kanal 0/1 test (FB84:1693h)
    DW  01752h  ; Test  7: 80186 Interne afbrydelser test (FB84:1752h)
    DW  0170Ch  ; Test  8: Intel 8259A PIC afbrydelsestest (FB84:170Ch)
    DW  017B6h  ; Test  9: Tastatur-interface test (FB84:17B6h)
    DW  01B89h  ; Test 10: Båndoptager (Cassette) interface test (FB84:1B89h)
    DW  01D88h  ; Test 11: Ekstern Centronics printerport test (FB84:1D88h)
    DW  0186Eh  ; Test 12: Intel 82586 Ethernet LAN controller test (FB84:186Eh)
    DW  01EE3h  ; Test 13: Diskette-controller (WD2797 FDC) test (FB84:1EE3h)
    DW  01C59h  ; Test 14: Intel 82730 Display tekstcontroller test (FB84:1C59h)

; --- diag_test_descriptor_table: Deskriptorer for de 14 selftest-titler (DW text_ptr, DW text_len) (264Bh - 2683h) ---
diag_test_descriptor_table DW  026E7h, 00012h
    DW  028F5h, 0000Ah
    DW  02939h, 0001Bh
    DW  02910h, 00015h
    DW  02708h, 00014h
    DW  0272Ch, 00012h
    DW  02779h, 00018h
    DW  02764h, 00015h
    DW  027E1h, 0000Ah
    DW  0297Bh, 0000Eh
    DW  029CCh, 0001Ch
    DW  0280Ch, 0000Bh
    DW  02A0Fh, 0000Fh
    DW  029A2h, 0000Eh

; --- diag_error_code_table: Selftest fejlkodetabel med pointere til fejltekster (DB kode, DW str_ptr) (2683h - 26E7h) ---
diag_error_code_table DB  007h
    DW  02490h  ; [2684h] -> 2490h
    DB  001h
    DW  021D1h  ; [2687h] -> 21D1h
    DB  002h
    DW  021E8h  ; [268Ah] -> 21E8h
    DB  003h
    DW  0273Eh  ; [268Dh] -> 273Eh
    DB  004h
    DW  0274Ah  ; [2690h] -> 274Ah
    DB  005h
    DW  02209h  ; [2693h] -> 2209h
    DB  006h
    DW  02791h  ; [2696h] -> 2791h
    DB  008h
    DW  0221Ch  ; [2699h] -> 221Ch
    DB  009h
    DW  026F9h  ; [269Ch] -> 26F9h
    DB  00Ah
    DW  0271Ch  ; [269Fh] -> 271Ch
    DB  00Bh
    DW  027A4h  ; [26A2h] -> 27A4h
    DB  00Ch
    DW  027C0h  ; [26A5h] -> 27C0h
    DB  00Dh
    DW  027C9h  ; [26A8h] -> 27C9h
    DB  010h
    DW  02236h  ; [26ABh] -> 2236h
    DB  011h
    DW  027EBh  ; [26AEh] -> 27EBh
    DB  012h
    DW  028FFh  ; [26B1h] -> 28FFh
    DB  013h
    DW  02925h  ; [26B4h] -> 2925h
    DB  018h
    DW  02954h  ; [26B7h] -> 2954h
    DB  019h
    DW  02965h  ; [26BAh] -> 2965h
    DB  01Ah
    DW  02A1Eh  ; [26BDh] -> 2A1Eh
    DB  01Bh
    DW  02A2Ah  ; [26C0h] -> 2A2Ah
    DB  01Ch
    DW  02A36h  ; [26C3h] -> 2A36h
    DB  01Dh
    DW  02A49h  ; [26C6h] -> 2A49h
    DB  01Eh
    DW  02A56h  ; [26C9h] -> 2A56h
    DB  020h
    DW  02989h  ; [26CCh] -> 2989h
    DB  021h
    DW  02995h  ; [26CFh] -> 2995h
    DB  022h
    DW  029E8h  ; [26D2h] -> 29E8h
    DB  023h
    DW  029F9h  ; [26D5h] -> 29F9h
    DB  024h
    DW  0282Eh  ; [26D8h] -> 282Eh
    DB  025h
    DW  02845h  ; [26DBh] -> 2845h
    DB  026h
    DW  0285Ch  ; [26DEh] -> 285Ch
    DB  027h
    DW  02872h  ; [26E1h] -> 2872h
    DB  028h
    DW  02885h  ; [26E4h] -> 2885h
    DB  000h  ; [26E6h] Afslutning på fejlkodetabel

; --- str_diagnostic_tests: Tekster for RAM refresh, Timer, DMA, 8259, Keyboard og LAN 82586 (26E7h - 289Bh) ---
str_diagnostic_tests:
; Testbeskrivelse: "RAM refresh test :"
str_test_ram_refresh DB  'RAM refresh test :'  ; [26E7h]

; Pascal-streng kode=09h: "not refreshed" (13 tegn)
err_ram_not_refreshed DB  00Dh  ; Laengde: 13 tegn [26F9h]
    DB  'not refreshed'  ; [26FAh]

    DB  001h  ; separatortegn [2707h]
; Testbeskrivelse: "iAPX186 Timer test :"
str_test_i186_timers DB  'iAPX186 Timer test :'  ; [2708h]

; Pascal-streng kode=0Ah: "counting error" (14 tegn)
err_timer_counting DB  00Eh  ; Laengde: 14 tegn [271Ch]
    DB  'counting error'  ; [271Dh]

    DB  005h  ; separatortegn [272Bh]
; Testbeskrivelse: "iAPX186 DMA test :"
str_test_i186_dma DB  'iAPX186 DMA test :'  ; [272Ch]

; Pascal-streng kode=03h: "data error" (10 tegn)
err_dma_data DB  00Ah  ; Laengde: 10 tegn [273Eh]
    DB  'data error'  ; [273Fh]

    DB  001h  ; separatortegn [2749h]
; Pascal-streng kode=04h: "transfer count error" (20 tegn)
err_dma_transfer_count DB  014h  ; Laengde: 20 tegn [274Ah]
    DB  'transfer count error'  ; [274Bh]

    DB  005h  ; separatortegn [275Fh]
diag_i186_int_test_entry DB  003h  ; separatortegn [2760h]
    DB  017h  ; separatortegn [2761h]
    DB  084h  ; separatortegn [2762h]
    DB  0FBh  ; separatortegn [2763h]
; Testbeskrivelse: "8259 interrupt test :"
str_test_8259_pic DB  '8259 interrupt test :'  ; [2764h]

; Testbeskrivelse: "iAPX186 interrupt test :"
str_test_i186_interrupts DB  'iAPX186 interrupt test :'  ; [2779h]

; Pascal-streng kode=06h: "interrupt timeout" (17 tegn)
err_interrupt_timeout DB  011h  ; Laengde: 17 tegn [2791h]
    DB  'interrupt timeout'  ; [2792h]

    DB  0FFh  ; end-marker [27A3h]
; Pascal-streng kode=0Bh: "illegal interrupt serviced" (26 tegn)
err_illegal_int_serviced DB  01Ah  ; Laengde: 26 tegn [27A4h]
    DB  'illegal interrupt serviced'  ; [27A5h]

    DB  004h  ; separatortegn [27BFh]
; Pascal-streng kode=0Ch: "timeout" (7 tegn)
err_pic_timeout DB  007h  ; Laengde: 7 tegn [27C0h]
    DB  'timeout'  ; [27C1h]

    DB  0FFh  ; end-marker [27C8h]
; Pascal-streng kode=0Dh: "illegal level serviced" (22 tegn)
err_illegal_level_serviced DB  016h  ; Laengde: 22 tegn [27C9h]
    DB  'illegal level serviced'  ; [27CAh]

    DB  004h  ; separatortegn [27E0h]
; Testbeskrivelse: "Keyboard :"
str_test_keyboard DB  'Keyboard :'  ; [27E1h]

; Pascal-streng kode=11h: "Test result" (11 tegn)
err_kbd_test_result DB  00Bh  ; Laengde: 11 tegn [27EBh]
    DB  'Test result'  ; [27ECh]

    DB  003h  ; separatortegn [27F7h]
    DB  'no result received, '  ; [27F8h]

; Testbeskrivelse: "LAN 82586 :"
str_test_82586_lan DB  'LAN 82586 :'  ; [280Ch]

    DB  'No Network Controller'  ; [2817h]
    DB  00Dh  ; CR [282Ch]
    DB  00Ah  ; LF [282Dh]

; Pascal-streng kode=24h: "Self Diagnostic error" (21 tegn)
err_lan_self_diag DB  015h  ; Laengde: 21 tegn [282Eh]
    DB  'Self Diagnostic error'  ; [282Fh]

    DB  007h  ; separatortegn [2844h]
; Pascal-streng kode=25h: "Transmit Status error" (21 tegn)
err_lan_tx_status DB  015h  ; Laengde: 21 tegn [2845h]
    DB  'Transmit Status error'  ; [2846h]

    DB  007h  ; separatortegn [285Bh]
; Pascal-streng kode=26h: "Loop Back Data error" (20 tegn)
err_lan_loopback_data DB  014h  ; Laengde: 20 tegn [285Ch]
    DB  'Loop Back Data error'  ; [285Dh]

    DB  002h  ; separatortegn [2871h]
; Pascal-streng kode=27h: "Missing interrupt" (17 tegn)
err_lan_missing_irq DB  011h  ; Laengde: 17 tegn [2872h]
    DB  'Missing interrupt'  ; [2873h]

    DB  0FFh  ; end-marker [2884h]
; Pascal-streng kode=28h: "Receive Status error" (20 tegn)
err_lan_rx_status DB  014h  ; Laengde: 20 tegn [2885h]
    DB  'Receive Status error'  ; [2886h]

    DB  007h  ; separatortegn [289Ah]

; --- data_lan_82586_descriptors: Intel 82586 LAN selftest kontrolblokke og deskriptorer (289Bh - 28F5h) ---
data_lan_82586_descriptors:
; 1) 82586 SCB - System Control Block (16 bytes, 289Bh -> 0000:640Ah, ref FB84:18D5)
    DB  000h, 000h  ; +00h: SCB Status = 0000h [289Bh]
    DB  000h, 000h  ; +02h: SCB Command = 0000h [289Dh]
    DB  01Ah, 064h  ; +04h: CBL Offset = 641Ah (Command Block List) [289Fh]
    DB  04Ch, 064h  ; +06h: RFA Offset = 644Ch (Receive Frame Area) [28A1h]
    DB  000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h  ; +08h: CRC/Align/Rsc/Ovrn fejltaellere = 0 [28A3h]

; 2) 82586 CONFIGURE Command Block (18 bytes, 28ABh -> 0000:641Ah, ref FB84:191C)
lan_cfg_cmd_block DB  000h, 000h  ; +00h: Status = 0000h [28ABh]
    DB  002h, 0E0h  ; +02h: Command = E002h (EL=1, S=1, I=1, Cmd=2 CONFIGURE) [28ADh]
    DB  000h, 000h  ; +04h: Link Offset = 0000h [28AFh]
    DB  00Ch, 008h  ; +06h: ByteCount=12 (0Ch), FIFO limit=8 (08h) [28B1h]
    DB  000h, 066h  ; +08h: SRDY=0/SaveBad=0 (00h); AddrLen=6, Pre=8B, IntLoopback=1 (66h) [28B3h]
    DB  000h, 060h  ; +0Ah: Priority/Backoff=802.3 (00h), Interframe Spacing=96 (60h) [28B5h]
    DB  000h, 0F2h  ; +0Ch: SlotTime=512 (0200h), MaxRetries=15 (Fh) [28B7h]
    DB  001h, 000h  ; +0Eh: Promiscuous=1/CRC-32 (01h), CRS/CDT external (00h) [28B9h]
    DB  010h, 000h  ; +10h: MinFrameLen=16 bytes (10h), reserveret (00h) [28BBh]

; 3) 82586 TRANSMIT Command Block (16 bytes, 28BDh -> 0000:641Ah, ref FB84:19C4)
    DB  000h, 000h  ; +00h: Status = 0000h [28BDh]
    DB  004h, 0E0h  ; +02h: Command = E004h (EL=1, S=1, I=1, Cmd=4 TRANSMIT) [28BFh]
    DB  000h, 000h  ; +04h: Link Offset = 0000h [28C1h]
    DB  038h, 064h  ; +06h: TBD Offset = 6438h (Transmit Buffer Descriptor) [28C3h]
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh  ; +08h: Dest MAC = FF:FF:FF:FF:FF:FF (broadcast) [28C5h]
    DB  000h, 000h  ; +0Eh: Length/Type = 0000h [28CBh]

; 4) 82586 TBD - Transmit Buffer Descriptor (8 bytes, 28CDh -> 0000:6438h, ref FB84:19CF)
lan_tbd DB  010h, 080h  ; +00h: ActCount = 8010h (EOF=1, 16 bytes) [28CDh]
    DB  038h, 064h  ; +02h: Next TBD Offset = 6438h [28CFh]
    DB  000h, 004h, 000h, 000h  ; +04h: TX Buffer 24-bit addr = 000400h (RAM 0000:0400h) [28D1h]

; 5) 82586 RFD (22 B) + RBD (10 B) (32 bytes, 28D5h -> 0000:644Ch, ref FB84:19B9)
lan_rfd_rbd DB  000h, 000h  ; RFD +00h: Status = 0000h [28D5h]
    DB  000h, 0C0h  ; RFD +02h: Command = C000h (EL=1, S=1) [28D7h]
    DB  000h, 000h  ; RFD +04h: Link Offset = 0000h [28D9h]
    DB  062h, 064h  ; RFD +06h: RBD Offset = 6462h (644Ch + 16h) [28DBh]
    DB  000h, 000h, 000h, 000h, 000h, 000h  ; RFD +08h: Dest MAC buffer (6 bytes) [28DDh]
    DB  000h, 000h, 000h, 000h, 000h, 000h  ; RFD +0Eh: Src MAC buffer (6 bytes) [28E3h]
    DB  000h, 000h  ; RFD +14h: Length Field = 0000h [28E9h]
    DB  000h, 000h  ; RBD +00h: Actual Count = 0000h [28EBh]
    DB  062h, 064h  ; RBD +02h: Next RBD Offset = 6462h [28EDh]
    DB  000h, 024h, 000h, 000h  ; RBD +04h: RX Buffer 24-bit addr = 002400h (RAM 0000:2400h) [28EFh]
    DB  010h, 080h  ; RBD +08h: Size = 8010h (EL=1, 16 bytes) [28F3h]

; --- str_diagnostic_tests_peripherals: Tekster for PPI 8255, NVRAM, Centronics, Cassette, Display og FDC (28F5h - 2A62h) ---
str_diagnostic_tests_peripherals:
; Testbeskrivelse: "PPI 8255 :"
str_test_ppi_8255 DB  'PPI 8255 :'  ; [28F5h]

; Pascal-streng kode=12h: "port, bit error" (15 tegn)
err_ppi_port_bit DB  00Fh  ; Laengde: 15 tegn [28FFh]
    DB  'port, bit error'  ; [2900h]

    DB  002h  ; separatortegn [290Fh]
; Testbeskrivelse: "Non volatile memory :"
str_test_nvram DB  'Non volatile memory :'  ; [2910h]

; Pascal-streng kode=13h: "Incorrect checksum" (18 tegn)
err_nvram_checksum DB  012h  ; Laengde: 18 tegn [2925h]
    DB  'Incorrect checksum'  ; [2926h]

    DB  003h  ; separatortegn [2938h]
; Testbeskrivelse: "Local Centronic Interface :"
str_test_centronics_local DB  'Local Centronic Interface :'  ; [2939h]

; Pascal-streng kode=18h: "control signals" (15 tegn)
err_lpt_local_ctrl_sig DB  00Fh  ; Laengde: 15 tegn [2954h]
    DB  'control signals'  ; [2955h]

    DB  002h  ; separatortegn [2964h]
; Pascal-streng kode=19h: "data signals" (12 tegn)
err_lpt_local_data_sig DB  00Ch  ; Laengde: 12 tegn [2965h]
    DB  'data signals'  ; [2966h]

    DB  002h  ; separatortegn [2972h]
str_centronics_local_test_params DB  000h  ; terminator [2973h]
    DB  000h  ; terminator [2974h]
    DB  001h  ; Laengde: 1 tegn [2975h]
    DB  ' '  ; [2976h]

    DB  005h  ; separatortegn [2977h]
    DB  060h  ; '`' [2978h]
    DB  000h  ; terminator [2979h]
    DB  000h  ; terminator [297Ah]
; Testbeskrivelse: "CASSETTE TEST:"
str_test_cassette DB  'CASSETTE TEST:'  ; [297Bh]

; Pascal-streng kode=20h: "data error" (10 tegn)
err_cassette_data DB  00Ah  ; Laengde: 10 tegn [2989h]
    DB  'data error'  ; [298Ah]

    DB  002h  ; separatortegn [2994h]
; Pascal-streng kode=21h: "shift error" (11 tegn)
err_cassette_shift DB  00Bh  ; Laengde: 11 tegn [2995h]
    DB  'shift error'  ; [2996h]

    DB  002h  ; separatortegn [29A1h]
; Testbeskrivelse: "Display test :"
str_test_display_crt DB  'Display test :'  ; [29A2h]

    DB  'type <1> : to freeze picture'  ; [29B0h]

; Testbeskrivelse: "Remote Centronic Interface :"
str_test_centronics_remote DB  'Remote Centronic Interface :'  ; [29CCh]

; Pascal-streng kode=22h: "control signals" (15 tegn)
err_lpt_remote_ctrl_sig DB  00Fh  ; Laengde: 15 tegn [29E8h]
    DB  'control signals'  ; [29E9h]

    DB  002h  ; separatortegn [29F8h]
; Pascal-streng kode=23h: "data signals" (12 tegn)
err_lpt_remote_data_sig DB  00Ch  ; Laengde: 12 tegn [29F9h]
    DB  'data signals'  ; [29FAh]

    DB  002h  ; separatortegn [2A06h]
str_flexible_disk_test_params DB  000h  ; terminator [2A07h]
    DB  000h  ; terminator [2A08h]
    DB  001h  ; Laengde: 1 tegn [2A09h]
    DB  ' '  ; [2A0Ah]

    DB  005h  ; separatortegn [2A0Bh]
    DB  060h  ; '`' [2A0Ch]
    DB  000h  ; terminator [2A0Dh]
    DB  000h  ; terminator [2A0Eh]
; Testbeskrivelse: "Flexible disk :"
str_test_flexible_disk DB  'Flexible disk :'  ; [2A0Fh]

; Pascal-streng kode=1Ah: "Data lost" (10 tegn)
err_fdc_data_lost DB  00Ah  ; Laengde: 10 tegn [2A1Eh]
    DB  'Data lost '  ; [2A1Fh]

    DB  007h  ; separatortegn [2A29h]
; Pascal-streng kode=1Bh: "CRC error" (10 tegn)
err_fdc_crc DB  00Ah  ; Laengde: 10 tegn [2A2Ah]
    DB  'CRC error '  ; [2A2Bh]

    DB  007h  ; separatortegn [2A35h]
; Pascal-streng kode=1Ch: "Record not found" (17 tegn)
err_fdc_record_not_found DB  011h  ; Laengde: 17 tegn [2A36h]
    DB  'Record not found '  ; [2A37h]

    DB  007h  ; separatortegn [2A48h]
; Pascal-streng kode=1Dh: "Seek error" (11 tegn)
err_fdc_seek DB  00Bh  ; Laengde: 11 tegn [2A49h]
    DB  'Seek error '  ; [2A4Ah]

    DB  007h  ; separatortegn [2A55h]
; Pascal-streng kode=1Eh: "NOT READY" (10 tegn)
err_fdc_not_ready DB  00Ah  ; Laengde: 10 tegn [2A56h]
    DB  'NOT READY '  ; [2A57h]

    DB  007h  ; separatortegn [2A61h]

; --- fdc_selftest_chs_table: FDC selftest track/sector/head sekvens (ref FB84:1F95h) (2A62h - 2A81h) ---
data_subsystems_and_messages:
fdc_selftest_chs_table DB  000h, 001h, 000h  ; [2A62h] Trin 0: track= 0, sector=1, head=0
    DB  046h, 007h, 001h  ; [2A65h] Trin 1: track=70, sector=7, head=1
    DB  022h, 003h, 000h  ; [2A68h] Trin 2: track=34, sector=3, head=0
    DB  04Bh, 006h, 001h  ; [2A6Bh] Trin 3: track=75, sector=6, head=1
    DB  04Ch, 005h, 000h  ; [2A6Eh] Trin 4: track=76, sector=5, head=0
    DB  014h, 002h, 001h  ; [2A71h] Trin 5: track=20, sector=2, head=1
    DB  023h, 004h, 000h  ; [2A74h] Trin 6: track=35, sector=4, head=0
    DB  000h, 002h, 001h  ; [2A77h] Trin 7: track= 0, sector=2, head=1
    DB  04Ch, 001h, 001h  ; [2A7Ah] Trin 8: track=76, sector=1, head=1
    DB  0FFh, 000h, 000h, 000h  ; [2A7Dh] Terminator + 3x 00h

; --- nvram_param_descriptor_table: Systemkonfiguration 13 NVRAM-parametre (DB nv_addr, DB mask, DW val_tbl, DB 12-char) (2A81h - 2B5Eh) ---
nvram_param_descriptor_table DB  '            '  ; [2A81h] 12 mellemrum (blank-felt til sletning)
    DB  00Dh, 00Fh  ; [2A8Dh] Param  0: NVRAM=0Dh, mask=0Fh
    DW  02D01h  ; [2A8Fh] -> 2D01h
    DB  'BAUD RATE   '
    DB  00Eh, 0F3h  ; [2A9Dh] Param  1: NVRAM=0Eh, mask=F3h
    DW  02D65h  ; [2A9Fh] -> 2D65h
    DB  'STOP BITS   '
    DB  00Eh, 0FCh  ; [2AADh] Param  2: NVRAM=0Eh, mask=FCh
    DW  02DC9h  ; [2AAFh] -> 2DC9h
    DB  'PARITY      '
    DB  011h, 03Fh  ; [2ABDh] Param  3: NVRAM=11h, mask=3Fh
    DW  02E37h  ; [2ABFh] -> 2E37h
    DB  'BITS/TEGN   '
    DB  019h, 000h  ; [2ACDh] Param  4: NVRAM=19h, mask=00h
    DW  02E69h  ; [2ACFh] -> 2E69h
    DB  'DEFAULT LOAD'
    DB  033h, 0FCh  ; [2ADDh] Param  5: NVRAM=33h, mask=FCh
    DW  02E0Fh  ; [2ADFh] -> 2E0Fh
    DB  'ISBX_TYPE   '
    DB  00Dh, 0F0h  ; [2AEDh] Param  6: NVRAM=0Dh, mask=F0h
    DW  02DF1h  ; [2AEFh] -> 2DF1h
    DB  'MODE        '
    DB  01Bh, 000h  ; [2AFDh] Param  7: NVRAM=1Bh, mask=00h
    DW  02D8Dh  ; [2AFFh] -> 2D8Dh
    DB  'M-DISK      '
    DB  014h, 000h  ; [2B0Dh] Param  8: NVRAM=14h, mask=00h
    DW  02C07h  ; [2B0Fh] -> 2C07h
    DB  'DISK STOPTID'
    DB  034h, 000h  ; [2B1Dh] Param  9: NVRAM=34h, mask=00h
    DW  02C57h  ; [2B1Fh] -> 2C57h
    DB  'SYSTEM DISK '
    DB  016h, 000h  ; [2B2Dh] Param 10: NVRAM=16h, mask=00h
    DW  02B99h  ; [2B2Fh] -> 2B99h
    DB  'COLOUR      '
    DB  00Fh, 0FDh  ; [2B3Dh] Param 11: NVRAM=0Fh, mask=FDh
    DW  02BE9h  ; [2B3Fh] -> 2BE9h
    DB  'RTS         '
    DB  007h, 000h  ; [2B4Dh] Param 12: NVRAM=07h, mask=00h
    DW  02B67h  ; [2B4Fh] -> 2B67h
    DB  'NO.OF.FLOPPY'
    DB  0FFh  ; [2B5Dh] Terminator

; --- nvram_param_value_tables: Vaerdi-opslagstabeller for de 13 NVRAM-systemparametre (2B5Eh - 2E92h) ---
nvram_param_value_tables DB  '         '  ; [2B5Eh] 9 mellemrum (blank-vaerdi for val_tbl_no_of_floppy)
val_tbl_no_of_floppy DB  000h, 'CONFIG   '
    DB  080h, '0 FLOPPY '
    DB  081h, '1 FLOPPY '
    DB  082h, '2 FLOPPY '
    DB  0FFh  ; [2B8Fh] Terminator
    DB  '         '  ; [2B90h] 9 mellemrum (blank-vaerdi for val_tbl_colour)
val_tbl_colour DB  001h, 'BLUE     '
    DB  002h, 'GREEN    '
    DB  003h, 'CYAN     '
    DB  004h, 'RED      '
    DB  005h, 'MAGENTA  '
    DB  006h, 'YELLOW   '
    DB  007h, 'WHITE    '
    DB  0FFh  ; [2BDFh] Terminator
    DB  '         '  ; [2BE0h] 9 mellemrum (blank-vaerdi for val_tbl_rts)
val_tbl_rts DB  000h, 'OFF      '
    DB  002h, 'ON       '
    DB  0FFh  ; [2BFDh] Terminator
    DB  '         '  ; [2BFEh] 9 mellemrum (blank-vaerdi for val_tbl_disk_stoptid)
val_tbl_disk_stoptid DB  005h, '  5 SEC  '
    DB  00Ah, ' 10 SEC  '
    DB  014h, ' 20 SEC  '
    DB  01Eh, ' 30 SEC  '
    DB  028h, ' 40 SEC  '
    DB  032h, ' 50 SEC  '
    DB  03Ch, ' 60 SEC  '
    DB  0FFh  ; [2C4Dh] Terminator
    DB  '         '  ; [2C4Eh] 9 mellemrum (blank-vaerdi for val_tbl_system_disk)
val_tbl_system_disk DB  000h, 'DISK A   '
    DB  001h, 'DISK B   '
    DB  002h, 'DISK C   '
    DB  003h, 'DISK D   '
    DB  004h, 'DISK E   '
    DB  005h, 'DISK F   '
    DB  006h, 'DISK G   '
    DB  007h, 'DISK H   '
    DB  008h, 'DISK I   '
    DB  009h, 'DISK J   '
    DB  00Ah, 'DISK K   '
    DB  00Bh, 'DISK L   '
    DB  00Ch, 'DISK M   '
    DB  00Dh, 'DISK N   '
    DB  00Eh, 'DISK O   '
    DB  00Fh, 'DISK P   '
    DB  0FFh  ; [2CF7h] Terminator
    DB  '         '  ; [2CF8h] 9 mellemrum (blank-vaerdi for val_tbl_baud_rate)
val_tbl_baud_rate DB  010h, '    75BPS'
    DB  020h, '   110BPS'
    DB  030h, '   150BPS'
    DB  040h, '   300BPS'
    DB  050h, '   600BPS'
    DB  060h, '  1200BPS'
    DB  070h, '  2400BPS'
    DB  080h, '  4800BPS'
    DB  090h, '  9600BPS'
    DB  0FFh  ; [2D5Bh] Terminator
    DB  '         '  ; [2D5Ch] 9 mellemrum (blank-vaerdi for val_tbl_stop_bits)
val_tbl_stop_bits DB  004h, ' 1       '
    DB  008h, ' 1 1/2   '
    DB  00Ch, ' 2       '
    DB  0FFh  ; [2D83h] Terminator
    DB  '         '  ; [2D84h] 9 mellemrum (blank-vaerdi for val_tbl_m_disk)
val_tbl_m_disk DB  000h, '0        '
    DB  001h, ' 64KBYTES'
    DB  002h, '128KBYTES'
    DB  003h, '192KBYTES'
    DB  004h, '256KBYTES'
    DB  0FFh  ; [2DBFh] Terminator
    DB  '         '  ; [2DC0h] 9 mellemrum (blank-vaerdi for val_tbl_parity)
val_tbl_parity DB  001h, ' ODD     '
    DB  003h, ' EVEN    '
    DB  000h, ' NO      '
    DB  0FFh  ; [2DE7h] Terminator
    DB  '         '  ; [2DE8h] 9 mellemrum (blank-vaerdi for val_tbl_mode)
val_tbl_mode DB  000h, 'console5 '
    DB  001h, 'PRINTER1 '
    DB  0FFh  ; [2E05h] Terminator
    DB  '         '  ; [2E06h] 9 mellemrum (blank-vaerdi for val_tbl_isbx_type)
val_tbl_isbx_type DB  000h, 'NO ISBX  '
    DB  001h, 'ISBX 351 '
    DB  002h, 'ISBX 488 '
    DB  0FFh  ; [2E2Dh] Terminator
    DB  '         '  ; [2E2Eh] 9 mellemrum (blank-vaerdi for val_tbl_bits_per_char)
val_tbl_bits_per_char DB  000h, ' 5       '
    DB  080h, ' 6       '
    DB  040h, ' 7       '
    DB  0C0h, ' 8       '
    DB  0FFh  ; [2E5Fh] Terminator
    DB  '         '  ; [2E60h] 9 mellemrum (blank-vaerdi for val_tbl_default_load)
val_tbl_default_load DB  04Eh, ' NET     '
    DB  041h, ' DRIVE: A'
    DB  042h, ' DRIVE: B'
    DB  04Dh, ' PROM    '
    DB  0FFh  ; [2E91h] Terminator

; --- str_sys_config_menu_header: Systemkonfigurationsmenu hoved- og hjaelpetekst (2E92h - 2F3Fh) ---
str_sys_config_menu_header DB  0Dh, 0Ah
    DB  'CONFIGURATION OF SYSTEM PARAMETERS:', 0Dh, 0Ah  ; [2E94h]
    DB  0Dh, 0Ah
    DB  '< ', 092h, ' >,< ', 093h, ' >:SHIFT PARAMETER TYPE', 00Dh, 00Ah  ; [2EBBh]
    DB  '< ', 090h, ' >,< ', 091h, ' >:SHIFT PARAMETER VALUE', 00Dh, 00Ah  ; [2EDDh]
    DB  '<Y>:EXIT WITH    UPDATE', 00Dh, 00Ah  ; [2F00h]
    DB  '<N>:EXIT WITHOUT UPDATE', 00Dh, 00Ah  ; [2F19h]
    DB  00Dh, 00Ah  ; [2F32h]
    DB  0FFh  ; [2F34h] end-marker
str_sys_config_undefined DB  'UNDEFINED'
kdef_sys_fcb DB  000h  ; [2F3Eh] FCB drive=0 foer str_kdef_sys_filename

; --- kdef_sys_config_table: KDEF.SYS filnavn, statusbesked og 9x3-byte NVRAM-noegletabel (2F3Fh - 2F8Dh) ---
kdef_sys_config_table:
str_kdef_sys_filename DB  'KDEF    SYS'  ; [2F3Fh] CP/M FCB filnavn (11 bytes)
str_reading_kdef_sys DB  'READING CONFIGURATION FILE = KDEF.SYS', 0Dh, 0Ah  ; [2F4Ah]
kdef_sys_key_map DB  'B', 00Dh, 00Fh  ; [2F71h] Noegle 'B' -> NVRAM 0Dh (mask 0Fh: BAUD RATE)
    DB  'S', 00Eh, 0F3h  ; [2F74h] Noegle 'S' -> NVRAM 0Eh (mask F3h: STOP BITS)
    DB  'P', 00Eh, 0FCh  ; [2F77h] Noegle 'P' -> NVRAM 0Eh (mask FCh: PARITY)
    DB  'F', 014h, 000h  ; [2F7Ah] Noegle 'F' -> NVRAM 14h (mask 00h: DISK STOPTID / FLOPPY)
    DB  'M', 01Bh, 000h  ; [2F7Dh] Noegle 'M' -> NVRAM 1Bh (mask 00h: M-DISK)
    DB  'I', 033h, 0FCh  ; [2F80h] Noegle 'I' -> NVRAM 33h (mask FCh: ISBX_TYPE)
    DB  'D', 011h, 03Fh  ; [2F83h] Noegle 'D' -> NVRAM 11h (mask 3Fh: BITS/TEGN (DATA BITS))
    DB  'C', 016h, 000h  ; [2F86h] Noegle 'C' -> NVRAM 16h (mask 00h: COLOUR)
    DB  'R', 00Fh, 0FDh  ; [2F89h] Noegle 'R' -> NVRAM 0Fh (mask FDh: RTS)
    DB  0FFh  ; [2F8Ch] Terminator

; --- rtc_config_menu_table: RTC ur/dato-konfigurationsmenu (8 x 60-byte poster + min/max-graenser, ref FB84:3EC2h) (2F8Dh - 317Ah) ---
rtc_config_menu_table DB  000h, 000h  ; [2F8Dh] Post 0: header (00h, 00h)
    DB  '<1> YEAR                        '  ; [2F8Fh]
    DB  '                      ', 0Dh, 0Ah  ; [2FAFh]
    DB  000h, '1'  ; [2FC7h] type=00h, tast='1'
    DB  001h, 000h  ; [2FC9h] Post 1: header (01h, 00h)
    DB  '<2> MONTH                       '  ; [2FCBh]
    DB  '                      ', 0Dh, 0Ah  ; [2FEBh]
    DB  000h, '2'  ; [3003h] type=00h, tast='2'
    DB  002h, 000h  ; [3005h] Post 2: header (02h, 00h)
    DB  '<3> DAY                         '  ; [3007h]
    DB  '                      ', 0Dh, 0Ah  ; [3027h]
    DB  000h, '3'  ; [303Fh] type=00h, tast='3'
    DB  003h, 000h  ; [3041h] Post 3: header (03h, 00h)
    DB  '<4> HOUR                        '  ; [3043h]
    DB  '                      ', 0Dh, 0Ah  ; [3063h]
    DB  000h, '4'  ; [307Bh] type=00h, tast='4'
    DB  004h, 000h  ; [307Dh] Post 4: header (04h, 00h)
    DB  '<5> MINUT                       '  ; [307Fh]
    DB  '                      ', 0Dh, 0Ah  ; [309Fh]
    DB  000h, '5'  ; [30B7h] type=00h, tast='5'
    DB  005h, 000h  ; [30B9h] Post 5: header (05h, 00h)
    DB  '<6> SECOND                      '  ; [30BBh]
    DB  '                      ', 0Dh, 0Ah  ; [30DBh]
    DB  000h, '6'  ; [30F3h] type=00h, tast='6'
    DB  00Fh, 00Fh  ; [30F5h] Post 6: header (0Fh, 0Fh)
    DB  '<Y> UPDATE CLOCK/DATE WITH NEW P'  ; [30F7h]
    DB  'ARAMETERS AND EXIT    ', 0Dh, 0Ah  ; [3117h]
    DB  005h, 'Y'  ; [312Fh] type=05h, tast='Y'
    DB  00Fh, 00Fh  ; [3131h] Post 7: header (0Fh, 0Fh)
    DB  '<N> EXIT WITHOUT UPDATE         '  ; [3133h]
    DB  '                      ', 0Dh, 0Ah  ; [3153h]
    DB  005h, 'N'  ; [316Bh] type=05h, tast='N'
    DB  0FFh  ; [316Dh] Menu-terminator
rtc_field_min_values DB  000h, 001h, 001h, 000h, 000h, 000h  ; [316Eh] Min-vaerdier (aar=0, md=1, dag=1, time=0, min=0, sek=0)
rtc_field_max_limits DB  064h, 00Dh, 020h, 018h, 03Ch, 03Ch  ; [3174h] Max+1-graenser (aar<100, md<13, dag<32, time<24, min<60, sek<60)

; --- str_bootloader_banner: Banner + bootloader-fejlmeddelelser (PICCOLINE BOOTLOADER + NON EXISTING MEDIUM + INSERT DISKETTE + ...) (317Ah - 31F7h) ---
str_bootloader_banner DB  'PICCOLINE BOOTLOADER version 2.1', 0Dh, 0Ah
str_error_non_existing_medium DB  'NON EXISTING MEDIUM'
str_error_insert_diskette DB  'INSERT DISKETTE'
str_error_diskette_not_formatted DB  'DISKETTE NOT FORMATTED'
str_wait_loadmedium DB  '  '  ; [31D4h]
str_loadmedium_prompt DB  'LOADMEDIUM: '
str_select_loadmedium DB  'SELECT LOADMEDIUM: '
str_crlf DB  0Dh, 0Ah  ; [31F5h]

; --- boot_media_ptr_table: Pointer-tabel til de 10 boot/konfigurations-menupunkter (31F7h - 320Bh) ---
boot_media_ptr_table DW  0320Bh  ; [31F7h] Indeks 0 ('A'): DRIVE A
    DW  03226h  ; [31F9h] Indeks 1 ('B'): DRIVE B
    DW  03241h  ; [31FBh] Indeks 2 ('C'): DRIVE C
    DW  0325Ch  ; [31FDh] Indeks 3 ('D'): DRIVE D
    DW  03277h  ; [31FFh] Indeks 4 ('N'): DOWNLINE LOAD
    DW  03292h  ; [3201h] Indeks 5 ('M'): PROM LOAD
    DW  032ADh  ; [3203h] Indeks 6 ('K'): CONFIGURATION OF NET PARAMETERS
    DW  032D1h  ; [3205h] Indeks 7 ('Q'): CONFIGURATION OF SYSTEM PARAMETERS
    DW  032D1h  ; [3207h] Indeks 8 ('L'): CONFIGURATION OF SYSTEM PARAMETERS
    DW  032F8h  ; [3209h] Indeks 9 ('W'): CONFIGURATION OF CLOCK/DATE PARAMETERS

; --- str_boot_media_menu: Boot- og konfigurationsmenu (320Bh - 3348h) ---
str_boot_media_menu:
str_boot_opt_drive_a DB  'A: DRIVE A               ', 0Dh, 0Ah  ; [320Bh]
str_boot_opt_drive_b DB  'B: DRIVE B               ', 0Dh, 0Ah  ; [3226h]
str_boot_opt_drive_c DB  'C: DRIVE C               ', 0Dh, 0Ah  ; [3241h]
str_boot_opt_drive_d DB  'D: DRIVE D               ', 0Dh, 0Ah  ; [325Ch]
str_boot_opt_net DB  'N: DOWNLINE LOAD         ', 0Dh, 0Ah  ; [3277h]
str_boot_opt_prom DB  'M: PROM LOAD             ', 0Dh, 0Ah  ; [3292h]
str_boot_opt_cfg_net DB  'K: CONFIGURATION OF NET PARAMETERS', 0Dh, 0Ah  ; [32ADh]
str_boot_opt_cfg_sys DB  'L: CONFIGURATION OF SYSTEM PARAMETERS', 0Dh, 0Ah  ; [32D1h]
str_boot_opt_cfg_clock DB  'W: CONFIGURATION OF CLOCK/DATE PARAMETERS', 0Dh, 0Ah  ; [32F8h]
str_boot_select_prompt DB  'SELECT: '  ; [3323h]
boot_select_data DB  003h  ; [332Bh]
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  002h
    DB  000h
    DB  0FFh  ; RC759 display format-/slut-kode
    DB  0FFh  ; RC759 display format-/slut-kode
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  01Eh
fcb_default_boot_os DB  000h  ; [3347h]

; --- str_default_boot_os: Standard OS filnavn: 'CCPM    SYS' (3348h - 336Bh) ---
str_default_boot_os DB  'CCPM    SYS'
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h

; --- str_network_boot_errors: Netværks-boot fejlmeddelelser og NDOS protokol (336Bh - 35E0h) ---
str_network_boot_errors DB  'error: 42    logon error   ', 0Dh, 0Ah
err_net_ndos_multisector DB  'error: 42    NDOS error (multisector)  ', 0Dh, 0Ah  ; [3388h]
err_net_openfile DB  'error: 42    openfile error  ', 0Dh, 0Ah  ; [33B1h]
err_net_readfile DB  'error: 42    readfile error  ', 0Dh, 0Ah  ; [33D0h]
err_net_closefile DB  'error: 42    closefile error ', 0Dh, 0Ah  ; [33EFh]
err_net_transmission DB  'error: 41    transmission error       ', 0Dh, 0Ah  ; [340Eh]
err_net_node_conflict DB  'error: 43    node  conflict error      ', 0Dh, 0Ah  ; [3436h]
err_net_no_connection DB  'error: 44    no connection to server  ', 0Dh, 0Ah  ; [345Fh]
err_net_no_ndos DB  'error: 45    no NDOS-answer from server ', 0Dh, 0Ah  ; [3487h]
err_net_ndos_bufsize DB  'error: 42    NDOS error (bufsize)', 0Dh, 0Ah  ; [34B1h]
err_net_ethernet_init DB  'error: 46    Ethernet controller initialization '  ; [34D4h]
    DB  'error', 0Dh, 0Ah
    DB  0FFh  ; RC759 display format-/slut-kode
ndos_factory_defaults DB  0FFh  ; RC759 display format-/slut-kode
    DB  0FFh  ; RC759 display format-/slut-kode
    DB  0FFh  ; RC759 display format-/slut-kode
    DB  0FFh  ; RC759 display format-/slut-kode
    DB  0FFh  ; RC759 display format-/slut-kode
    DB  0FFh  ; RC759 display format-/slut-kode
    DB  000h
    DB  000h
    DB  'G'
    DB  0AAh
    DB  017h
    DB  'a`G'
    DB  0AAh
    DB  017h
    DB  'a'
    DB  010h
    DB  0A1h
    DB  005h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  'A'
    DB  002h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  002h
    DB  002h
    DB  'PASSWORD'
    DB  002h
    DB  'CCPM    '
    DB  000h
    DB  000h
    DB  0FFh  ; RC759 display format-/slut-kode
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
    DB  000h
net_config_menu_entries DB  01Dh
    DB  0FFh  ; RC759 display format-/slut-kode
    DB  '<1> Local node id.                              '
    DB  '      ', 0Dh, 0Ah
    DB  000h
    DB  '1'
    DB  01Eh
    DB  0FFh  ; RC759 display format-/slut-kode
    DB  '<2> Server node id.                             '
    DB  '      ', 0Dh, 0Ah
    DB  000h
    DB  '2'
    DB  01Fh
    DB  001h
    DB  '<3> Automatic Net-logon con'

; --- str_net_params_config: Konfigurationsmenu for netværk og maskin-ID (35E0h - 383Ch) ---
str_net_params_config DB  'sole 0, (Y/N) ?            ', 0Dh, 0Ah
    DB  001h, '3'  ; laengde 1
    DB  01Fh
    DB  002h
    DB  '<4> Automatic Net-logon console 1, (Y/N) ?      '
    DB  '      ', 0Dh, 0Ah
    DB  001h, '4'  ; laengde 1
    DB  01Fh
    DB  004h
    DB  '<5> Automatic Net-logon console 2, (Y/N) ?      '
    DB  '      ', 0Dh, 0Ah
    DB  001h, '5'  ; laengde 1
    DB  01Fh
    DB  008h
    DB  '<6> Automatic Net-logon console 3, (Y/N) ?      '
    DB  '      ', 0Dh, 0Ah
    DB  001h, '6'  ; laengde 1
    DB  00Bh
    DB  0FFh  ; RC759 display format-/slut-kode
    DB  '<7> System file name <extent .SYS>              '
    DB  '      ', 0Dh, 0Ah
    DB  002h
    DB  '7'
    DB  001h
    DB  0FFh  ; RC759 display format-/slut-kode
    DB  '<8> Machine identification                      '
    DB  ' KBN: ', 0Dh, 0Ah
    DB  003h
    DB  '8'
    DB  005h
    DB  0FFh  ; RC759 display format-/slut-kode
    DB  '<9> Serial Number                               '
    DB  '      ', 0Dh, 0Ah
    DB  004h
    DB  '9'
    DB  00Fh
    DB  00Fh
    DB  '<Y> update nvm with new parameters, and exit    '
    DB  '      ', 0Dh, 0Ah
    DB  005h
    DB  'Y'
    DB  00Fh
    DB  00Fh
    DB  '<N> exit without update                         '
    DB  '      ', 0Dh, 0Ah
    DB  005h
    DB  'N'
    DB  0FFh  ; RC759 display format-/slut-kode
str_net_config_header DB  'Configuration of Net Parameters:', 0Dh, 0Ah  ; [37E0h]
str_net_yn_yes DB  'Y', 0Dh, 0Ah  ; [3802h]
str_net_yn_no DB  'N', 0Dh, 0Ah  ; [3805h]
str_net_yn_ccpm DB  ' '  ; [3808h]
str_net_ccpm_text DB  'CCPM', 0Dh, 0Ah  ; [3809h]
str_net_select_prompt DB  'Select:  ', 0Dh, 0Ah  ; [380Fh]
str_net_type_new_value DB  'Type new value or press <RETURN>', 0Dh, 0Ah  ; [381Ah]

; ----------------------------------------------------------------------------
; Datasektionens afslutning og paragraf-justering (ROM 383Ch - 383Fh, 4 bytes padding)
; Sørger for at CODE_SEGMENT_BASE / rom_code_start flugter med en 16-byte paragrafgrænse
; ----------------------------------------------------------------------------
data_section_end:
    DB  0FFh, 0FFh, 0FFh, 0FFh

; ============================================================================
        END
