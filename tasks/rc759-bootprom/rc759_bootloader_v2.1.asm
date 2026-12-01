; ============================================================================
; REGNECENTRALEN RC759 PICCOLINE BOOT PROM VERSION 2.1 (32 KB)
; Binary: mame/roms/rc759/rc759-1-2.1.rom (CRC32: 3a777d56, SHA1: a8592d61...)
;         commitet arkiv-kopi (rc700.dk's filnavn): tasks/rc759-bootprom/roms/
; EPROM: ROA955 (Low Byte) + ROA956 (High Byte) interleaved
;
; MEMORY ARCHITECTURE:
;   Physical mapping:  0xF8000 - 0xFFFFF (32 KB, mirrored at 0xE8000)
;   Data Segment:      F800h (Offset == ROM file offset 0000h - 7FFFh)
;   Code Segment:      FB84h (Physical 0xFB840, ROM file offset 3840h)
;   Reset Entry:       FFF8:0008h (Physical 0xFFF88, ROM file offset 7F88h)
;   Reset Vector:      FFFF:0000h (Physical 0xFFFF0, ROM file offset 7FF0h)
; ============================================================================

; ============================================================================
; MEMORY ARCHITECTURE & SEGMENT CALCULATION EQUATES
; ============================================================================
ROM_SIZE_BYTES          EQU 08000h                       ; 32 KB Boot PROM
ROM_BASE_PHYSICAL       EQU (0100000h - ROM_SIZE_BYTES)  ; 0F8000h (Toppen af 1 MB CPU-adresserum)
ROM_DATA_SEGMENT        EQU (ROM_BASE_PHYSICAL >> 4)     ; 0F800h (Fuld PROM dækkes fra offset 0000h)

; Datasektion (0000h - 383Bh) og beregning af kodesegment-base via 16-byte paragrafjustering (ALIGN 16)
ROM_DATA_SIZE_BYTES     EQU 0383Ch                       ; Datasektionens faktiske slutning før padding
ROM_CODE_OFFSET         EQU ((ROM_DATA_SIZE_BYTES + 15) & ~15) ; 03840h (Næste paragrafgrænse, ALIGN 16)
ROM_CODE_PHYSICAL       EQU (ROM_BASE_PHYSICAL + ROM_CODE_OFFSET) ; 0FB840h
CODE_SEGMENT_BASE       EQU (ROM_CODE_PHYSICAL >> 4)     ; 0FB84h

; 80186 Reset-stub (initial far jump target fra CPU reset-vektor)
RESET_ENTRY_ROM_OFFSET  EQU 07F88h                       ; 80186 Reset-stub filoffset i PROM
RESET_STUB_PHYSICAL     EQU (ROM_BASE_PHYSICAL + RESET_ENTRY_ROM_OFFSET) ; 0FFF88h
RESET_STUB_IP           EQU 00008h                       ; Entry offset i reset-stub segmentet
RESET_STUB_SEGMENT      EQU ((RESET_STUB_PHYSICAL - RESET_STUB_IP) >> 4) ; 0FFF8h

; 80186 CPU Power-On Reset Vektor (fysisk fastlagt af CPU-arkitekturen til CS:IP = FFFF:0000h)
CPU_RESET_PHYSICAL      EQU 0FFFF0h                      ; CPU Power-on hardware reset entry
RESET_VECTOR_ROM_OFFSET EQU (CPU_RESET_PHYSICAL - ROM_BASE_PHYSICAL) ; 07FF0h (ROM filoffset for reset-vektor)
RESET_VECTOR_SEGMENT    EQU (CPU_RESET_PHYSICAL >> 4)    ; 0FFFFh

; Eksterne hardware- og buffersegmenter
CRT_VRAM_SEGMENT        EQU 0D000h                       ; Intel 82730 VRAM & display-controller styreblok (D000:0000)
LAN_BUFFER_SEGMENT      EQU 03600h                       ; Intel 82586 Ethernet LAN controller buffersegment (3600:0000)
LAN_BUFFER_ALT_SEGMENT  EQU 03000h                       ; Intel 82586 LAN buffer / alternativt testområde (3000:0000)

; ============================================================================
; SECTION 1: INTEL 82730 DISPLAY BLOCKS & FONT TABLES (ROM 0000h - 2161h)
; ============================================================================
SEGMENT DATA_F800 AT ROM_DATA_SEGMENT
ORG 0000h

rom_header_signature:
    DB  059h, 0F4h                     ; ROM signatur ('Y', F4h) + 16-bit checksum-justering
isbx_uart_init_stream:
    ; Intel 8251A USART init-sekvens for iSBX Slot 0 (port 0302h, indlaeses ved FB84:00CE)
    DB  0FAh                           ; Mode: 2 stop-bit (11), lige paritet (11), 7-bit tegn (10), 16x baud-faktor (10)
    DB  037h                           ; Command: RTS=aktiv (20h), ErrReset (10h), RxEn (04h), DTR=aktiv (02h), TxEn (01h)
    DB  0FFh                           ; End-of-stream terminator for isbx_init_stream_loop

i82730_scb_block:
    ; Intel 82730 Intermediate Block (IB) + System Configuration Byte (SCB, 7 bytes)
    ; Kopieres ved FB84:077A til D000:6000 (fysisk 0D6000h, som SCP ved FFFF:FFFCh peger paa)
    DB  001h, 000h                      ; +00h: BUSY=01h (nulstilles af 82730 efter init), reserveret=00h
    DB  000h, 020h, 00Dh, 000h          ; +02h: CBP (Command Block Pointer) = 000D2000h (D000:2000h)
    DB  061h                           ; +06h: SCB=61h (bit6=1: 16-bit data, bit5=1: master, bit0=1: 32-bit addr, async ready)

i82730_cb_block:
    ; Intel 82730 General Command Block (CB, 38 bytes)
    ; Kopieres ved FB84:078D til D000:2000 (fysisk 0D2000h)
    DB  001h                           ; +00h: BUSY=01h (1=afventer udfoerelse, nulstilles af 82730 ved slut)
    DB  004h                           ; +01h: COMMAND=04h (04h = MODE SET, indlaeser Mode Block fra MPTR)
    DB  040h, 000h                      ; +02h: CONTROL=0040h (bit7=0: ListBase 0, bit6=1: Auto Line Feed)
    DB  050h, 000h                      ; +04h: MAX DMA COUNT=0050h (80 tegnord pr. tekstlinje)
    DB  054h, 020h, 00Dh, 000h          ; +06h: LISTBASE 0 = 000D2054h (peger paa D000:2054h -> 000D3000h)
    DB  058h, 020h, 00Dh, 000h          ; +0Ah: LISTBASE 1 = 000D2058h (peger paa D000:2058h -> 000D4000h)
    DB  000h, 020h, 00Dh, 000h          ; +0Eh: NEW CBP = 000D2000h (maaladresse ved LOAD CBP-kommando 05h)
    DB  000h, 000h                      ; +12h: STATUS = 0000h (udfyldes af 82730 ved READ STATUS 08h)
    DB  000h, 000h                      ; +14h: INT STATUS = 0000h (aktive umaskerede afbrydelsesflag)
    DB  002h, 000h                      ; +16h: INTMASK = 0002h (bit1=1: maskerer LPU/Light Pen Update)
    DB  0FFh, 0FFh                      ; +18h: LIGHT PEN POS = FFFFh (ubrugt / initialiseret til FFFFh)
    DB  0FFh, 0FFh                      ; +1Ah: CURSOR 1 POS (X=FFh, Y=FFh -> uden for felt / skjult)
    DB  0FFh, 0FFh                      ; +1Ch: CURSOR 2 POS (X=FFh, Y=FFh -> uden for felt / skjult)
    DB  026h, 020h, 00Dh, 000h          ; +1Eh: MPTR (Mode Block Pointer) = 000D2026h (D000:2026h)
    DB  000h, 050h, 00Dh, 000h          ; +22h: STATUS ROW PTR = 000D5000h (statuslinjebuffer ved D000:5000h)

i82730_mode_params_50hz:
    ; Intel 82730 Mode Block (15 kHz DK710 Piccoline / 50 Hz PAL, 54 bytes)
    ; Kopieres af bootprom (FB84:07B5) til D000:2026 i display controllerens styreblok
    DB  000h, 040h            ; +00h: DMA Burst Space=0, Burst Length=64
    DB  004h, 02Fh            ; +02h: HSync Stop=4 tegn, Linjelængde=47 tegn (47*16 clocks)
    DB  02Ah, 007h            ; +04h: H-Field Stop kolonne 42, Start kolonne 7 (35 tegn aktiv bredde)
    DB  02Ah, 007h            ; +06h: H-Border Stop 42, Start 7
    DB  001h, 000h            ; +08h: Blød scroll margin (1 scanlines)
    DB  009h, 000h            ; +0Ah: Lines Per Row (lpr)=9 (10 scanlines pr. tekstlinje)
    DB  009h, 000h            ; +0Ch: Normal tekst start scanline 0, stop 9
    DB  005h, 000h            ; +0Eh: Hævet skrift (superscript) start 0, stop 5
    DB  009h, 006h            ; +10h: Sænket skrift (subscript) start 6, stop 9
    DB  009h, 008h            ; +12h: Markør 1 (understregning): start scanline 8, stop 9
    DB  009h, 000h            ; +14h: Markør 2 (blokmarkør): start scanline 0, stop 9
    DB  009h, 009h            ; +16h: Understregning linjeplacering: U1=9, U2=9
    DB  000h, 000h            ; +18h: Feltattribut-maske (0000h = default)
    DB  038h, 001h            ; +1Ah: Billedhøjde (Frame length)=312 scanlines total
    DB  005h, 000h            ; +1Ch: VSync Stop=5 scanlines
    DB  024h, 000h            ; +1Eh: V-Field Start scanline 36
    DB  01Eh, 001h            ; +20h: V-Field Stop scanline 286 (250 aktive scanlines)
    DB  000h, 000h            ; +22h: Reserveret
    DB  000h, 000h            ; +24h: Reserveret
    DB  001h, 047h            ; +26h: Markør-blink: FrameIntCount=1, Rate=7, Duty=4
    DB  003h, 047h            ; +28h: Tegn-blink: Mode-flag=03h, Rate=7, Duty=4
    DB  000h, 0FEh            ; +2Ah: Attributkontrol / usynlige tegn / linjetæller
    DB  0F9h, 0FFh            ; +2Ch: Mode Block slutord / attributmaske (FFF9h)
    DB  000h, 030h, 00Dh, 000h ; +2Eh (D000:2054h): Display List 0 strengpointer = 000D3000h (D000:3000h)
    DB  000h, 040h, 00Dh, 000h ; +32h (D000:2058h): Display List 1 strengpointer = 000D4000h (D000:4000h)

i82730_mode_params_60hz:
    ; Intel 82730 Mode Block (22 kHz DK914 Partner / 60 Hz, 54 bytes)
    ; Kopieres af bootprom (FB84:07B5) til D000:2026 i display controllerens styreblok
    DB  000h, 040h            ; +00h: DMA Burst Space=0, Burst Length=64
    DB  005h, 038h            ; +02h: HSync Stop=5 tegn, Linjelængde=56 tegn (56*16 clocks)
    DB  033h, 006h            ; +04h: H-Field Stop kolonne 51, Start kolonne 6 (45 tegn aktiv bredde)
    DB  033h, 006h            ; +06h: H-Border Stop 51, Start 6
    DB  001h, 000h            ; +08h: Blød scroll margin (1 scanlines)
    DB  00Dh, 000h            ; +0Ah: Lines Per Row (lpr)=13 (14 scanlines pr. tekstlinje)
    DB  00Dh, 000h            ; +0Ch: Normal tekst start scanline 0, stop 13
    DB  006h, 000h            ; +0Eh: Hævet skrift (superscript) start 0, stop 6
    DB  00Dh, 007h            ; +10h: Sænket skrift (subscript) start 7, stop 13
    DB  00Dh, 00Ch            ; +12h: Markør 1 (understregning): start scanline 12, stop 13
    DB  00Dh, 000h            ; +14h: Markør 2 (blokmarkør): start scanline 0, stop 13
    DB  00Dh, 00Dh            ; +16h: Understregning linjeplacering: U1=13, U2=13
    DB  000h, 000h            ; +18h: Feltattribut-maske (0000h = default)
    DB  079h, 001h            ; +1Ah: Billedhøjde (Frame length)=377 scanlines total
    DB  004h, 000h            ; +1Ch: VSync Stop=4 scanlines
    DB  016h, 000h            ; +1Eh: V-Field Start scanline 22
    DB  05Dh, 001h            ; +20h: V-Field Stop scanline 349 (327 aktive scanlines)
    DB  000h, 000h            ; +22h: Reserveret
    DB  000h, 000h            ; +24h: Reserveret
    DB  001h, 047h            ; +26h: Markør-blink: FrameIntCount=1, Rate=7, Duty=4
    DB  003h, 047h            ; +28h: Tegn-blink: Mode-flag=03h, Rate=7, Duty=4
    DB  000h, 0FEh            ; +2Ah: Attributkontrol / usynlige tegn / linjetæller
    DB  0FDh, 0FFh            ; +2Ch: Mode Block slutord / attributmaske (FFFDh)
    DB  000h, 030h, 00Dh, 000h ; +2Eh (D000:2054h): Display List 0 strengpointer = 000D3000h (D000:3000h)
    DB  000h, 040h, 00Dh, 000h ; +32h (D000:2058h): Display List 1 strengpointer = 000D4000h (D000:4000h)

special_glyphs_01_to_1f:
; Specialtegn og grafik-ikoner (ROM 009Eh-01DCh)
; MAALT 2026-11-30 (data_shapes.py + manuel trace): stride 11 = tegnkode [0] +
; 10 scanlinjer [1-10] (8 pixel pr. linje, MSB = vinstre). 29 poster, koder
; 00h-1Fh UDEN 07h (BEL), 0Ah (LF) og 0Dh (CR). Farpointer: [7F80h] = 009Eh:F800h.
; Poster laeses via tegnkodebyteen - koder er IKKE i stigende raekkefoelge.
; --- Glyf 000h (NUL) [009Eh] ---
;   ........
;   ........
;   ........
;   ........
;   ........
;   ........
;   ........
;   ........
;   ........
;   ........
    DB  000h                  ; Tegnkode 00h (NUL) [009Eh]
    DB  000h                  ; ........ [009Fh]
    DB  000h                  ; ........ [00A0h]
    DB  000h                  ; ........ [00A1h]
    DB  000h                  ; ........ [00A2h]
    DB  000h                  ; ........ [00A3h]
    DB  000h                  ; ........ [00A4h]
    DB  000h                  ; ........ [00A5h]
    DB  000h                  ; ........ [00A6h]
    DB  000h                  ; ........ [00A7h]
    DB  000h                  ; ........ [00A8h]

; --- Glyf 001h (SOH) [00A9h] ---
;   ........
;   ...#....
;   ..#.....
;   .#####..
;   ..#.....
;   ..###...
;   ..#.....
;   .#####..
;   ........
;   ........
    DB  001h                  ; Tegnkode 01h (SOH) [00A9h]
    DB  000h                  ; ........ [00AAh]
    DB  010h                  ; ...#.... [00ABh]
    DB  020h                  ; ..#..... [00ACh]
    DB  07Ch                  ; .#####.. [00ADh]
    DB  020h                  ; ..#..... [00AEh]
    DB  038h                  ; ..###... [00AFh]
    DB  020h                  ; ..#..... [00B0h]
    DB  07Ch                  ; .#####.. [00B1h]
    DB  000h                  ; ........ [00B2h]
    DB  000h                  ; ........ [00B3h]

; --- Glyf 002h (STX) [00B4h] ---
;   ........
;   .#...#..
;   ...#....
;   ..#.#...
;   .#...#..
;   .#####..
;   .#...#..
;   .#...#..
;   ........
;   ........
    DB  002h                  ; Tegnkode 02h (STX) [00B4h]
    DB  000h                  ; ........ [00B5h]
    DB  044h                  ; .#...#.. [00B6h]
    DB  010h                  ; ...#.... [00B7h]
    DB  028h                  ; ..#.#... [00B8h]
    DB  044h                  ; .#...#.. [00B9h]
    DB  07Ch                  ; .#####.. [00BAh]
    DB  044h                  ; .#...#.. [00BBh]
    DB  044h                  ; .#...#.. [00BCh]
    DB  000h                  ; ........ [00BDh]
    DB  000h                  ; ........ [00BEh]

; --- Glyf 003h (ETX) [00BFh] ---
;   ........
;   .#...#..
;   ...#....
;   ..#.#...
;   .#...#..
;   .#...#..
;   ..#.#...
;   ...#....
;   ........
;   ........
    DB  003h                  ; Tegnkode 03h (ETX) [00BFh]
    DB  000h                  ; ........ [00C0h]
    DB  044h                  ; .#...#.. [00C1h]
    DB  010h                  ; ...#.... [00C2h]
    DB  028h                  ; ..#.#... [00C3h]
    DB  044h                  ; .#...#.. [00C4h]
    DB  044h                  ; .#...#.. [00C5h]
    DB  028h                  ; ..#.#... [00C6h]
    DB  010h                  ; ...#.... [00C7h]
    DB  000h                  ; ........ [00C8h]
    DB  000h                  ; ........ [00C9h]

; --- Glyf 004h (EOT) [00CAh] ---
;   ........
;   ...#....
;   ..#.....
;   ..###...
;   .#...#..
;   .#####..
;   .#......
;   ..####..
;   ........
;   ........
    DB  004h                  ; Tegnkode 04h (EOT) [00CAh]
    DB  000h                  ; ........ [00CBh]
    DB  010h                  ; ...#.... [00CCh]
    DB  020h                  ; ..#..... [00CDh]
    DB  038h                  ; ..###... [00CEh]
    DB  044h                  ; .#...#.. [00CFh]
    DB  07Ch                  ; .#####.. [00D0h]
    DB  040h                  ; .#...... [00D1h]
    DB  03Ch                  ; ..####.. [00D2h]
    DB  000h                  ; ........ [00D3h]
    DB  000h                  ; ........ [00D4h]

; --- Glyf 005h (ENQ) [00D5h] ---
;   ........
;   .#...#..
;   ........
;   ..###...
;   .....#..
;   ..###...
;   .#..#...
;   .#####..
;   ........
;   ........
    DB  005h                  ; Tegnkode 05h (ENQ) [00D5h]
    DB  000h                  ; ........ [00D6h]
    DB  044h                  ; .#...#.. [00D7h]
    DB  000h                  ; ........ [00D8h]
    DB  038h                  ; ..###... [00D9h]
    DB  004h                  ; .....#.. [00DAh]
    DB  038h                  ; ..###... [00DBh]
    DB  048h                  ; .#..#... [00DCh]
    DB  07Ch                  ; .#####.. [00DDh]
    DB  000h                  ; ........ [00DEh]
    DB  000h                  ; ........ [00DFh]

; --- Glyf 006h (ACK) [00E0h] ---
;   ........
;   .#...#..
;   ........
;   ..###...
;   .#...#..
;   .#...#..
;   .#...#..
;   ..###...
;   ........
;   ........
    DB  006h                  ; Tegnkode 06h (ACK) [00E0h]
    DB  000h                  ; ........ [00E1h]
    DB  044h                  ; .#...#.. [00E2h]
    DB  000h                  ; ........ [00E3h]
    DB  038h                  ; ..###... [00E4h]
    DB  044h                  ; .#...#.. [00E5h]
    DB  044h                  ; .#...#.. [00E6h]
    DB  044h                  ; .#...#.. [00E7h]
    DB  038h                  ; ..###... [00E8h]
    DB  000h                  ; ........ [00E9h]
    DB  000h                  ; ........ [00EAh]

; --- Glyf 008h (BS) [00EBh] ---
;   ........
;   .####...
;   .#...#..
;   .#...#..
;   .#..#...
;   .#...#..
;   .#...#..
;   .#..#...
;   ........
;   ........
    DB  008h                  ; Tegnkode 08h (BS) [00EBh]
    DB  000h                  ; ........ [00ECh]
    DB  078h                  ; .####... [00EDh]
    DB  044h                  ; .#...#.. [00EEh]
    DB  044h                  ; .#...#.. [00EFh]
    DB  048h                  ; .#..#... [00F0h]
    DB  044h                  ; .#...#.. [00F1h]
    DB  044h                  ; .#...#.. [00F2h]
    DB  048h                  ; .#..#... [00F3h]
    DB  000h                  ; ........ [00F4h]
    DB  000h                  ; ........ [00F5h]

; --- Glyf 009h (HT) [00F6h] ---
;   ........
;   ..###...
;   ..#.#...
;   ..#.....
;   .###....
;   ..#.....
;   ..#..#..
;   .####...
;   ........
;   ........
    DB  009h                  ; Tegnkode 09h (HT) [00F6h]
    DB  000h                  ; ........ [00F7h]
    DB  038h                  ; ..###... [00F8h]
    DB  028h                  ; ..#.#... [00F9h]
    DB  020h                  ; ..#..... [00FAh]
    DB  070h                  ; .###.... [00FBh]
    DB  020h                  ; ..#..... [00FCh]
    DB  024h                  ; ..#..#.. [00FDh]
    DB  078h                  ; .####... [00FEh]
    DB  000h                  ; ........ [00FFh]
    DB  000h                  ; ........ [0100h]

; --- Glyf 00Bh (VT) [0101h] ---
;   ........
;   .#####..
;   .#.#....
;   .#.#....
;   .####...
;   .#.#....
;   .#.#....
;   .#.###..
;   ........
;   ........
    DB  00Bh                  ; Tegnkode 0Bh (VT) [0101h]
    DB  000h                  ; ........ [0102h]
    DB  07Ch                  ; .#####.. [0103h]
    DB  050h                  ; .#.#.... [0104h]
    DB  050h                  ; .#.#.... [0105h]
    DB  078h                  ; .####... [0106h]
    DB  050h                  ; .#.#.... [0107h]
    DB  050h                  ; .#.#.... [0108h]
    DB  05Ch                  ; .#.###.. [0109h]
    DB  000h                  ; ........ [010Ah]
    DB  000h                  ; ........ [010Bh]

; --- Glyf 00Ch (FF) [010Ch] ---
;   ........
;   ..###...
;   .#...#..
;   .#..##..
;   .#.#.#..
;   .##..#..
;   .#...#..
;   ..###...
;   ........
;   ........
    DB  00Ch                  ; Tegnkode 0Ch (FF) [010Ch]
    DB  000h                  ; ........ [010Dh]
    DB  038h                  ; ..###... [010Eh]
    DB  044h                  ; .#...#.. [010Fh]
    DB  04Ch                  ; .#..##.. [0110h]
    DB  054h                  ; .#.#.#.. [0111h]
    DB  064h                  ; .##..#.. [0112h]
    DB  044h                  ; .#...#.. [0113h]
    DB  038h                  ; ..###... [0114h]
    DB  000h                  ; ........ [0115h]
    DB  000h                  ; ........ [0116h]

; --- Glyf 00Eh (SO) [0117h] ---
;   ........
;   ..###...
;   ..#.#...
;   .#####..
;   .#...#..
;   .#####..
;   .#...#..
;   .#...#..
;   ........
;   ........
    DB  00Eh                  ; Tegnkode 0Eh (SO) [0117h]
    DB  000h                  ; ........ [0118h]
    DB  038h                  ; ..###... [0119h]
    DB  028h                  ; ..#.#... [011Ah]
    DB  07Ch                  ; .#####.. [011Bh]
    DB  044h                  ; .#...#.. [011Ch]
    DB  07Ch                  ; .#####.. [011Dh]
    DB  044h                  ; .#...#.. [011Eh]
    DB  044h                  ; .#...#.. [011Fh]
    DB  000h                  ; ........ [0120h]
    DB  000h                  ; ........ [0121h]

; --- Glyf 00Fh (SI) [0122h] ---
;   ........
;   .#...#..
;   ........
;   .#...#..
;   .#...#..
;   .#...#..
;   .#...#..
;   ..###...
;   ........
;   ........
    DB  00Fh                  ; Tegnkode 0Fh (SI) [0122h]
    DB  000h                  ; ........ [0123h]
    DB  044h                  ; .#...#.. [0124h]
    DB  000h                  ; ........ [0125h]
    DB  044h                  ; .#...#.. [0126h]
    DB  044h                  ; .#...#.. [0127h]
    DB  044h                  ; .#...#.. [0128h]
    DB  044h                  ; .#...#.. [0129h]
    DB  038h                  ; ..###... [012Ah]
    DB  000h                  ; ........ [012Bh]
    DB  000h                  ; ........ [012Ch]

; --- Glyf 010h (DLE) [012Dh] ---
;   ........
;   ..###...
;   .#......
;   ..###...
;   .#...#..
;   .#...#..
;   ..###...
;   .....#..
;   ..###...
;   ........
    DB  010h                  ; Tegnkode 10h (DLE) [012Dh]
    DB  000h                  ; ........ [012Eh]
    DB  038h                  ; ..###... [012Fh]
    DB  040h                  ; .#...... [0130h]
    DB  038h                  ; ..###... [0131h]
    DB  044h                  ; .#...#.. [0132h]
    DB  044h                  ; .#...#.. [0133h]
    DB  038h                  ; ..###... [0134h]
    DB  004h                  ; .....#.. [0135h]
    DB  038h                  ; ..###... [0136h]
    DB  000h                  ; ........ [0137h]

; --- Glyf 011h (DC1) [0138h] ---
;   ........
;   ..#.#...
;   ..#.#...
;   .#####..
;   ..#.#...
;   .#####..
;   ..#.#...
;   ..#.#...
;   ........
;   ........
    DB  011h                  ; Tegnkode 11h (DC1) [0138h]
    DB  000h                  ; ........ [0139h]
    DB  028h                  ; ..#.#... [013Ah]
    DB  028h                  ; ..#.#... [013Bh]
    DB  07Ch                  ; .#####.. [013Ch]
    DB  028h                  ; ..#.#... [013Dh]
    DB  07Ch                  ; .#####.. [013Eh]
    DB  028h                  ; ..#.#... [013Fh]
    DB  028h                  ; ..#.#... [0140h]
    DB  000h                  ; ........ [0141h]
    DB  000h                  ; ........ [0142h]

; --- Glyf 012h (DC2) [0143h] ---
;   ........
;   ..###...
;   ..#.....
;   ..#.....
;   ..#.....
;   ..#.....
;   ..#.....
;   ..###...
;   ........
;   ........
    DB  012h                  ; Tegnkode 12h (DC2) [0143h]
    DB  000h                  ; ........ [0144h]
    DB  038h                  ; ..###... [0145h]
    DB  020h                  ; ..#..... [0146h]
    DB  020h                  ; ..#..... [0147h]
    DB  020h                  ; ..#..... [0148h]
    DB  020h                  ; ..#..... [0149h]
    DB  020h                  ; ..#..... [014Ah]
    DB  038h                  ; ..###... [014Bh]
    DB  000h                  ; ........ [014Ch]
    DB  000h                  ; ........ [014Dh]

; --- Glyf 013h (DC3) [014Eh] ---
;   ........
;   .#......
;   .#......
;   ..#.....
;   ...#....
;   ....#...
;   .....#..
;   .....#..
;   ........
;   ........
    DB  013h                  ; Tegnkode 13h (DC3) [014Eh]
    DB  000h                  ; ........ [014Fh]
    DB  040h                  ; .#...... [0150h]
    DB  040h                  ; .#...... [0151h]
    DB  020h                  ; ..#..... [0152h]
    DB  010h                  ; ...#.... [0153h]
    DB  008h                  ; ....#... [0154h]
    DB  004h                  ; .....#.. [0155h]
    DB  004h                  ; .....#.. [0156h]
    DB  000h                  ; ........ [0157h]
    DB  000h                  ; ........ [0158h]

; --- Glyf 014h (DC4) [0159h] ---
;   ........
;   ..###...
;   ....#...
;   ....#...
;   ....#...
;   ....#...
;   ....#...
;   ..###...
;   ........
;   ........
    DB  014h                  ; Tegnkode 14h (DC4) [0159h]
    DB  000h                  ; ........ [015Ah]
    DB  038h                  ; ..###... [015Bh]
    DB  008h                  ; ....#... [015Ch]
    DB  008h                  ; ....#... [015Dh]
    DB  008h                  ; ....#... [015Eh]
    DB  008h                  ; ....#... [015Fh]
    DB  008h                  ; ....#... [0160h]
    DB  038h                  ; ..###... [0161h]
    DB  000h                  ; ........ [0162h]
    DB  000h                  ; ........ [0163h]

; --- Glyf 015h (NAK) [0164h] ---
;   ...#....
;   ..#.#...
;   ........
;   ........
;   ........
;   ........
;   ........
;   ........
;   ........
;   ........
    DB  015h                  ; Tegnkode 15h (NAK) [0164h]
    DB  010h                  ; ...#.... [0165h]
    DB  028h                  ; ..#.#... [0166h]
    DB  000h                  ; ........ [0167h]
    DB  000h                  ; ........ [0168h]
    DB  000h                  ; ........ [0169h]
    DB  000h                  ; ........ [016Ah]
    DB  000h                  ; ........ [016Bh]
    DB  000h                  ; ........ [016Ch]
    DB  000h                  ; ........ [016Dh]
    DB  000h                  ; ........ [016Eh]

; --- Glyf 016h (SYN) [016Fh] ---
;   ........
;   ...#....
;   ....#...
;   ........
;   ........
;   ........
;   ........
;   ........
;   ........
;   ........
    DB  016h                  ; Tegnkode 16h (SYN) [016Fh]
    DB  000h                  ; ........ [0170h]
    DB  010h                  ; ...#.... [0171h]
    DB  008h                  ; ....#... [0172h]
    DB  000h                  ; ........ [0173h]
    DB  000h                  ; ........ [0174h]
    DB  000h                  ; ........ [0175h]
    DB  000h                  ; ........ [0176h]
    DB  000h                  ; ........ [0177h]
    DB  000h                  ; ........ [0178h]
    DB  000h                  ; ........ [0179h]

; --- Glyf 017h (ETB) [017Ah] ---
;   ........
;   ....##..
;   ...#....
;   ...#....
;   .##.....
;   ...#....
;   ...#....
;   ....##..
;   ........
;   ........
    DB  017h                  ; Tegnkode 17h (ETB) [017Ah]
    DB  000h                  ; ........ [017Bh]
    DB  00Ch                  ; ....##.. [017Ch]
    DB  010h                  ; ...#.... [017Dh]
    DB  010h                  ; ...#.... [017Eh]
    DB  060h                  ; .##..... [017Fh]
    DB  010h                  ; ...#.... [0180h]
    DB  010h                  ; ...#.... [0181h]
    DB  00Ch                  ; ....##.. [0182h]
    DB  000h                  ; ........ [0183h]
    DB  000h                  ; ........ [0184h]

; --- Glyf 018h (CAN) [0185h] ---
;   ........
;   ...#....
;   ...#....
;   ...#....
;   ........
;   ...#....
;   ...#....
;   ...#....
;   ........
;   ........
    DB  018h                  ; Tegnkode 18h (CAN) [0185h]
    DB  000h                  ; ........ [0186h]
    DB  010h                  ; ...#.... [0187h]
    DB  010h                  ; ...#.... [0188h]
    DB  010h                  ; ...#.... [0189h]
    DB  000h                  ; ........ [018Ah]
    DB  010h                  ; ...#.... [018Bh]
    DB  010h                  ; ...#.... [018Ch]
    DB  010h                  ; ...#.... [018Dh]
    DB  000h                  ; ........ [018Eh]
    DB  000h                  ; ........ [018Fh]

; --- Glyf 019h (EM) [0190h] ---
;   ........
;   .##.....
;   ...#....
;   ...#....
;   ....##..
;   ...#....
;   ...#....
;   .##.....
;   ........
;   ........
    DB  019h                  ; Tegnkode 19h (EM) [0190h]
    DB  000h                  ; ........ [0191h]
    DB  060h                  ; .##..... [0192h]
    DB  010h                  ; ...#.... [0193h]
    DB  010h                  ; ...#.... [0194h]
    DB  00Ch                  ; ....##.. [0195h]
    DB  010h                  ; ...#.... [0196h]
    DB  010h                  ; ...#.... [0197h]
    DB  060h                  ; .##..... [0198h]
    DB  000h                  ; ........ [0199h]
    DB  000h                  ; ........ [019Ah]

; --- Glyf 01Ah (SUB) [019Bh] ---
;   ........
;   ..##.##.
;   .#.###..
;   ........
;   ........
;   ........
;   ........
;   ........
;   ........
;   ........
    DB  01Ah                  ; Tegnkode 1Ah (SUB) [019Bh]
    DB  000h                  ; ........ [019Ch]
    DB  036h                  ; ..##.##. [019Dh]
    DB  05Ch                  ; .#.###.. [019Eh]
    DB  000h                  ; ........ [019Fh]
    DB  000h                  ; ........ [01A0h]
    DB  000h                  ; ........ [01A1h]
    DB  000h                  ; ........ [01A2h]
    DB  000h                  ; ........ [01A3h]
    DB  000h                  ; ........ [01A4h]
    DB  000h                  ; ........ [01A5h]

; --- Glyf 01Bh (ESC) [01A6h] ---
;   ........
;   ..###...
;   .#...#..
;   .#.###..
;   .#.#.#..
;   .#.##...
;   .#......
;   ..###...
;   ........
;   ........
    DB  01Bh                  ; Tegnkode 1Bh (ESC) [01A6h]
    DB  000h                  ; ........ [01A7h]
    DB  038h                  ; ..###... [01A8h]
    DB  044h                  ; .#...#.. [01A9h]
    DB  05Ch                  ; .#.###.. [01AAh]
    DB  054h                  ; .#.#.#.. [01ABh]
    DB  058h                  ; .#.##... [01ACh]
    DB  040h                  ; .#...... [01ADh]
    DB  038h                  ; ..###... [01AEh]
    DB  000h                  ; ........ [01AFh]
    DB  000h                  ; ........ [01B0h]

; --- Glyf 01Ch (FS) [01B1h] ---
;   ........
;   ........
;   ........
;   ..###...
;   .#.#.#..
;   .#.###..
;   .#.#....
;   ..#.##..
;   ........
;   ........
    DB  01Ch                  ; Tegnkode 1Ch (FS) [01B1h]
    DB  000h                  ; ........ [01B2h]
    DB  000h                  ; ........ [01B3h]
    DB  000h                  ; ........ [01B4h]
    DB  038h                  ; ..###... [01B5h]
    DB  054h                  ; .#.#.#.. [01B6h]
    DB  05Ch                  ; .#.###.. [01B7h]
    DB  050h                  ; .#.#.... [01B8h]
    DB  02Ch                  ; ..#.##.. [01B9h]
    DB  000h                  ; ........ [01BAh]
    DB  000h                  ; ........ [01BBh]

; --- Glyf 01Dh (GS) [01BCh] ---
;   ........
;   ........
;   ........
;   ..###...
;   .#..##..
;   .#.#.#..
;   .##..#..
;   ..###...
;   ........
;   ........
    DB  01Dh                  ; Tegnkode 1Dh (GS) [01BCh]
    DB  000h                  ; ........ [01BDh]
    DB  000h                  ; ........ [01BEh]
    DB  000h                  ; ........ [01BFh]
    DB  038h                  ; ..###... [01C0h]
    DB  04Ch                  ; .#..##.. [01C1h]
    DB  054h                  ; .#.#.#.. [01C2h]
    DB  064h                  ; .##..#.. [01C3h]
    DB  038h                  ; ..###... [01C4h]
    DB  000h                  ; ........ [01C5h]
    DB  000h                  ; ........ [01C6h]

; --- Glyf 01Eh (RS) [01C7h] ---
;   ........
;   ...##...
;   ...##...
;   ..####..
;   .....#..
;   ..####..
;   .#...#..
;   ..####..
;   ........
;   ........
    DB  01Eh                  ; Tegnkode 1Eh (RS) [01C7h]
    DB  000h                  ; ........ [01C8h]
    DB  018h                  ; ...##... [01C9h]
    DB  018h                  ; ...##... [01CAh]
    DB  03Ch                  ; ..####.. [01CBh]
    DB  004h                  ; .....#.. [01CCh]
    DB  03Ch                  ; ..####.. [01CDh]
    DB  044h                  ; .#...#.. [01CEh]
    DB  03Ch                  ; ..####.. [01CFh]
    DB  000h                  ; ........ [01D0h]
    DB  000h                  ; ........ [01D1h]

; --- Glyf 01Fh (US) [01D2h] ---
;   ........
;   ........
;   .#..#...
;   ........
;   .#..#...
;   .#..#...
;   .#..#...
;   ..##.#..
;   ........
;   ........
    DB  01Fh                  ; Tegnkode 1Fh (US) [01D2h]
    DB  000h                  ; ........ [01D3h]
    DB  000h                  ; ........ [01D4h]
    DB  048h                  ; .#..#... [01D5h]
    DB  000h                  ; ........ [01D6h]
    DB  048h                  ; .#..#... [01D7h]
    DB  048h                  ; .#..#... [01D8h]
    DB  048h                  ; .#..#... [01D9h]
    DB  034h                  ; ..##.#.. [01DAh]
    DB  000h                  ; ........ [01DBh]
    DB  000h                  ; ........ [01DCh]

; ----------------------------------------------------------------------------
; 15 kHz Piccoline skærmfont (DK710, 10 scanlines pr. tegn, ROM 01DDh - 0B8Ch)
; ----------------------------------------------------------------------------
%include "font_50hz_dk710.inc"

; ----------------------------------------------------------------------------
; 22 kHz Partner-skærm font (DK914, 14 scanlines pr. tegn, ROM 0B8Dh - 2161h)
; ----------------------------------------------------------------------------
%include "font_60hz_dk914.inc"

; ============================================================================
; SECTION 2: LOOKUP TABLES, SYSTEM STRINGS & IVT PROTOTYPE (2162h - 383Fh)
; ============================================================================
; --- table_keyboard_scancodes: Scancode til ASCII / styretaster konverteringstabel (2162h - 21D1h) ---
table_keyboard_scancodes:
    DB  039h, 020h  ; pos=57 (Space) -> ' ' [2162h]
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
    DB  000h                  ; terminator [21D0h]

; --- str_selftest_error_messages: Selftest og POST fejlmeddelelser (Pascal counted strings) (21D1h - 2248h) ---
str_selftest_error_messages:
; Pascal-streng kode=01h: "Prom checksum error" (21 tegn)
err_prom_checksum:
    DB  015h                  ; Laengde: 21 tegn [21D1h]
str_prom_checksum_error:
    DB  ' Prom checksum error '  ; [21D2h]

    DB  003h                  ; separatortegn [21E7h]
; Pascal-streng kode=02h: "RAM memory error" (17 tegn)
err_ram_memory:
    DB  011h                  ; Laengde: 17 tegn [21E8h]
str_ram_memory_error:
    DB  'RAM memory error '  ; [21E9h]

    DB  006h                  ; separatortegn [21FAh]
    DB  ':'  ; [21FBh]

str_memory_test_header:
    DB  'Memory test :'  ; [21FCh]

; Pascal-streng kode=05h: "illegal interrupt" (17 tegn)
err_illegal_interrupt:
    DB  011h                  ; Laengde: 17 tegn [2209h]
    DB  'illegal interrupt'  ; [220Ah]

    DB  004h                  ; separatortegn [221Bh]
; Pascal-streng kode=08h: ">> instruction exception" (24 tegn)
err_instruction_exception:
    DB  018h                  ; Laengde: 24 tegn [221Ch]
    DB  '>> instruction exception'  ; [221Dh]

    DB  0FFh                  ; end-marker [2235h]
; Pascal-streng kode=10h: "crt status error" (16 tegn)
err_crt_status:
    DB  010h                  ; Laengde: 16 tegn [2236h]
    DB  'crt status error'  ; [2237h]

    DB  003h                  ; separatortegn [2247h]

; --- prototype_ivt_table: Initialiseringsvektorer for Interrupt Vector Table (IVT 0000:0000) (2248h - 22B8h) ---
prototype_ivt_table:
    DW  isr_default_trap        , CODE_SEGMENT_BASE  ; Int 00h (0000:0000h): Divisionsfejl exception (CPU) (FB84:0AB5h)
    DW  isr_default_trap        , CODE_SEGMENT_BASE  ; Int 01h (0000:0004h): Enkeltskridt / Debug (CPU) (FB84:0AB5h)
    DW  isr_nmi                 , CODE_SEGMENT_BASE  ; Int 02h (0000:0008h): NMI ikke-maskerbar afbrydelse (CPU) (FB84:0AC1h)
    DW  isr_default_trap        , CODE_SEGMENT_BASE  ; Int 03h (0000:000Ch): Brudpunkt (CPU) (FB84:0AB5h)
    DW  isr_default_trap        , CODE_SEGMENT_BASE  ; Int 04h (0000:0010h): Overflow / INTO (CPU) (FB84:0AB5h)
    DW  isr_default_trap        , CODE_SEGMENT_BASE  ; Int 05h (0000:0014h): BOUND arraygrænsefejl exception (CPU) (FB84:0AB5h)
    DW  isr_default_trap        , CODE_SEGMENT_BASE  ; Int 06h (0000:0018h): Ugyldig opkode exception (CPU) (FB84:0AB5h)
    DW  isr_default_trap        , CODE_SEGMENT_BASE  ; Int 07h (0000:001Ch): ESC opkode exception / 8087 ikke tilstede (CPU) (FB84:0AB5h)
    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 08h (0000:0020h): 80186 intern Timer 0 afbrydelse (Appendix C type 8) (FB84:0AD7h)
    DW  isr_82730_attention_done, CODE_SEGMENT_BASE  ; Int 09h (0000:0024h): 80186 reserveret -- ikke defineret i Appendix C; prototype: isr_82730_attention_done (FB84:0ABBh)
    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 0Ah (0000:0028h): 80186 intern DMA kanal 0 afbrydelse (Appendix C type 10) (FB84:0AD7h)
    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 0Bh (0000:002Ch): 80186 intern DMA kanal 1 afbrydelse (Appendix C type 11) (FB84:0AD7h)
    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 0Ch (0000:0030h): 80186 INT0 ekstern pin (Appendix C type 12) (FB84:0AD7h)
    DW  isr_fdc_wd2797          , CODE_SEGMENT_BASE  ; Int 0Dh (0000:0034h): 80186 INT1 ekstern pin / iSBX INTRO (Appendix C type 13) (FB84:0483h)
    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 0Eh (0000:0038h): 80186 INT2 ekstern pin (Appendix C type 14) (FB84:0AD7h)
    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 0Fh (0000:003Ch): 80186 INT3 ekstern pin / iSBX INTR1 (Appendix C type 15) (FB84:0AD7h)
    DW  isr_82730_attention_done, CODE_SEGMENT_BASE  ; Int 10h (0000:0040h): 80186 reserveret -- ikke defineret i Appendix C (FB84:0ABBh)
    DW  isr_82730_attention_done, CODE_SEGMENT_BASE  ; Int 11h (0000:0044h): 80186 reserveret -- ikke defineret i Appendix C (FB84:0ABBh)
    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 12h (0000:0048h): 80186 intern Timer 1 afbrydelse (Appendix C type 18) (FB84:0AD7h)
    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 13h (0000:004Ch): 80186 intern Timer 2 afbrydelse (Appendix C type 19) (FB84:0AD7h)
prototype_ivt_int14_entries:
    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 14h (0000:0050h): 80186 reserveret -- ikke defineret i Appendix C (FB84:0AD7h)  ; [2298h]
    DW  isr_keyboard_scancode   , CODE_SEGMENT_BASE  ; Int 15h (0000:0054h): 80186 reserveret -- ikke defineret i Appendix C; prototype: isr_keyboard_scancode (FB84:0428h) (FB84:0428h)
    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 16h (0000:0058h): 80186 reserveret -- ikke defineret i Appendix C (FB84:0AD7h)
    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 17h (0000:005Ch): 80186 reserveret -- ikke defineret i Appendix C (FB84:0AD7h)
    DW  isr_82730_command_done  , CODE_SEGMENT_BASE  ; Int 18h (0000:0060h): 80186 reserveret -- ikke defineret i Appendix C (FB84:0A60h)
    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 19h (0000:0064h): 80186 reserveret -- ikke defineret i Appendix C (FB84:0AD7h)
    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 1Ah (0000:0068h): 80186 reserveret -- ikke defineret i Appendix C (FB84:0AD7h)
    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 1Bh (0000:006Ch): 80186 reserveret -- ikke defineret i Appendix C (FB84:0AD7h)

; --- str_snooper_commands: Snooper monitor / memory debugger prompt-tekster (22B8h - 2379h) ---
str_snooper_commands:
    DB  '>> Snooper' , 0Dh  , 0Ah
str_snooper_exit_hdr:
    DB  '>> End of snooper' , 0Dh  , 0Ah  ; [22C4h]
str_snooper_command_list:
    DB  0Dh  , 0Ah  ; [22D7h]
    DB  '<O> : output to port' , 0Dh  , 0Ah
    DB  '<I> : input from port' , 0Dh  , 0Ah
    DB  '<N> : substitute word' , 0Dh  , 0Ah
    DB  '<M> : display memory' , 0Dh  , 0Ah
    DB  '<,> : continue selected' , 0Dh  , 0Ah
    DB  '<X> : exit from snooper' , 0Dh  , 0Ah
    DB  0FFh                       ; RC759 display format-/slut-kode
str_snooper_mem_port_hdr:
    DB  'port :'  ; [2366h]
str_snooper_mem_data_hdr:
    DB  ' data :'  ; [236Ch]
str_snooper_mem_segm_hdr:
    DB  'segm.:'  ; [2373h]

; --- str_piccoline_test_banner: Banner: *** PICCOLINE TEST, V.2.1 *** (2379h - 2396h) ---
str_piccoline_test_banner:
    DB  '*** PICCOLINE TEST, V.2.1 ***'

; --- str_piccoline_selftest_banner: Banner: *** PICCOLINE, PC, Selftest, V.2.1 *** (2396h - 23CDh) ---
str_piccoline_selftest_banner:
    DB  0Dh
    DB  '*** PICCOLINE, PC, Selftest, V.2.1 ***'
str_selftest_error_halt:
    DB  0Dh  , 0Ah  ; [23BDh]
str_selftest_error_indicator:
    DB  ' error ' , 0Dh  , 0Ah  ; [23BFh]
str_selftest_end_text:
    DB  'END' , 0Dh  , 0Ah  ; [23C8h]

; --- str_error_formatting: Register-/fejlformat-skabelon + fast-bred selftest-optioner (23CDh - 24A4h) ---
str_error_formatting:
str_err_fld_addr:
    DB  ', addr.:'  ; [23CDh]
str_err_fld_exp:
    DB  ' , exp.:'  ; [23D5h]
str_err_fld_rec:
    DB  ' , rec.:'  ; [23DDh]
str_err_fld_lev:
    DB  ' , lev.:'  ; [23E5h]
str_err_fld_reg:
    DB  ' , reg.:'  ; [23EDh]
str_err_fld_segm:
    DB  ', segm.:'  ; [23F5h]
str_err_fld_stat:
    DB  ', stat :'  ; [23FDh]
str_drive_prompt_line:
    DB  '  drive:'  ; [2405h]
str_drive_prompt_query:
    DB  ' ? <Y/N>, '  ; [240Dh]
str_param_menu_title:
    DB  '> Parameters <' , 0Dh , 0Ah  ; [2417h]
str_selftest_opt_halt:
    DB  'halt on error        '  ; [2427h] (21 tegn)
str_selftest_opt_loop:
    DB  'loop in test         '  ; [243Ch] (21 tegn)
str_selftest_opt_boot:
    DB  'boot after test      '  ; [2451h] (21 tegn)
str_selftest_opt_nostatus:
    DB  'suppress status check'  ; [2466h] (21 tegn)
str_selftest_opt_nodata:
    DB  'suppress data check  '  ; [247Bh] (21 tegn)
err_test_no_too_big:
    DB  012h , 'test no.: too big!'  ; [2490h] Pascal-streng kode=07h (18 tegn)
    DB  0FFh                       ; [24A3h] end-marker

; --- str_selftest_menu: Selftest menu-tekster (CRLF-afgraenset fra 24A4h til 2609h) (24A4h - 2609h) ---
str_selftest_menu:
    DB  '--HALTED--' , 0Dh  , 0Ah
str_selftest_pass_line:
    DB  '**** pass :'  ; [24B0h]
str_selftest_menu_body:
    DB  0Dh  , 0Ah  ; [24BBh]
    DB  '---- MENU ----' , 0Dh  , 0Ah
    DB  '<0>: proceed test' , 0Dh  , 0Ah
    DB  '<1>: '
str_selftest_list_title:
    DB  'list of tests' , 0Dh  , 0Ah  ; [24E5h]
    DB  '<2>: enter snooper' , 0Dh  , 0Ah
    DB  '<3>: change parameters' , 0Dh  , 0Ah
    DB  '<4>: show hardware configuration' , 0Dh  , 0Ah
    DB  '<5>: CONFIG PROGRAM' , 0Dh  , 0Ah
    DB  0Dh  , 0Ah
    DB  'SELECT FROM MENU :'
    DB  0FFh                       ; RC759 display format-/slut-kode
str_hw_config_data_header:
    DB  'RAM size, NET, DPA ADAPTER, iSBX controller' , 0Dh  , 0Ah  ; [256Ch]
str_hw_kb_yes_no:
    DB  ' KB  YES     KB  NO     '
str_hw_status_col2:
    DB  '  YES          NO       '  ; [25B1h]
str_hw_remote_printer:
    DB  ' Remote Printer NOT READY '
str_hw_no_dpa:
    DB  ' No DPA Adapter  '
str_hw_no_floppy:
    DB  'NO FLOPPY RESERVATION '

; --- diag_test_menu_config: Fejlformat-deskriptortabel (7 x 5 bytes: DW str_ptr, DW ram_off, DB flag) (260Ah - 262Dh) ---
diag_test_menu_config:
    DW  str_err_fld_addr             ; [260Ah] ", addr.:"
    DW  00000h                       ; [260Ch] offset +00h
    DB  002h                         ; [260Eh] flag 02h
    DW  str_err_fld_exp              ; [260Fh] " , exp.:"
    DW  00002h                       ; [2611h] offset +02h
    DB  003h                         ; [2613h] flag 03h
    DW  str_err_fld_rec              ; [2614h] " , rec.:"
    DW  00004h                       ; [2616h] offset +04h
    DB  0FFh                         ; [2618h] flag FFh
    DW  str_err_fld_lev              ; [2619h] " , lev.:"
    DW  00000h                       ; [261Bh] offset +00h
    DB  0FFh                         ; [261Dh] flag FFh
    DW  str_err_fld_reg              ; [261Eh] " , reg.:"
    DW  00000h                       ; [2620h] offset +00h
    DB  002h                         ; [2622h] flag 02h
    DW  str_err_fld_segm             ; [2623h] ", segm.:"
    DW  00006h                       ; [2625h] offset +06h
    DB  001h                         ; [2627h] flag 01h
    DW  str_err_fld_stat             ; [2628h] ", stat :"
    DW  00004h                       ; [262Ah] offset +04h
    DB  0FFh                         ; [262Ch] flag FFh

; --- diag_test_jump_table: Tabel over de 15 POST selftest-funktioner i FB84-segmentet (CALL [ES:DI+262Dh]) (262Dh - 264Bh) ---
diag_test_jump_table:
    DW  diag_test_init_dummy         ; Test  0: Selftest initialisering / dummy
    DW  diag_test_ram_refresh        ; Test  1: RAM refresh & hukommelsestest (FB84:14D6h)
    DW  diag_test_8255_ppi           ; Test  2: Intel 8255 PPI interface test (FB84:1A79h)
    DW  diag_test_centronics_local   ; Test  3: Lokal Centronics printerport test (FB84:1AF6h)
    DW  diag_test_nvram              ; Test  4: Non-volatile memory (NVRAM) test (FB84:1ADAh)
    DW  diag_test_i186_timers        ; Test  5: 80186 Timer 0/1/2 test (FB84:1530h)
    DW  diag_test_i186_dma           ; Test  6: 80186 DMA kanal 0/1 test (FB84:1693h)
    DW  diag_test_i186_interrupts    ; Test  7: 80186 Interne afbrydelser test (FB84:1752h)
    DW  diag_test_8259_pic           ; Test  8: Intel 8259A PIC afbrydelsestest (FB84:170Ch)
    DW  diag_test_keyboard           ; Test  9: Tastatur-interface test (FB84:17B6h)
    DW  diag_test_cassette           ; Test 10: Båndoptager (Cassette) interface test (FB84:1B89h)
    DW  diag_test_centronics_remote  ; Test 11: Ekstern Centronics printerport test (FB84:1D88h)
    DW  diag_test_82586_lan          ; Test 12: Intel 82586 Ethernet LAN controller test (FB84:186Eh)
    DW  diag_test_wd2797_fdc         ; Test 13: Diskette-controller (WD2797 FDC) test (FB84:1EE3h)
    DW  diag_test_82730_crt          ; Test 14: Intel 82730 Display tekstcontroller test (FB84:1C59h)

; --- diag_test_descriptor_table: Deskriptorer for de 14 selftest-titler (DW text_ptr, DW text_len) (264Bh - 2683h) ---
diag_test_descriptor_table:
    DW  str_test_ram_refresh        , 00012h ; Test  1: "RAM refresh test :"
    DW  str_test_ppi_8255           , 0000Ah ; Test  2: "PPI 8255 :"
    DW  str_test_centronics_local   , 0001Bh ; Test  3: "Local Centronic Interface :"
    DW  str_test_nvram              , 00015h ; Test  4: "Non volatile memory :"
    DW  str_test_i186_timers        , 00014h ; Test  5: "iAPX186 Timer test :"
    DW  str_test_i186_dma           , 00012h ; Test  6: "iAPX186 DMA test :"
    DW  str_test_i186_interrupts    , 00018h ; Test  7: "iAPX186 interrupt test :"
    DW  str_test_8259_pic           , 00015h ; Test  8: "8259 interrupt test :"
    DW  str_test_keyboard           , 0000Ah ; Test  9: "Keyboard :"
    DW  str_test_cassette           , 0000Eh ; Test 10: "CASSETTE TEST:"
    DW  str_test_centronics_remote  , 0001Ch ; Test 11: "Remote Centronic Interface :"
    DW  str_test_82586_lan          , 0000Bh ; Test 12: "LAN 82586 :"
    DW  str_test_flexible_disk      , 0000Fh ; Test 13: "Flexible disk :"
    DW  str_test_display_crt        , 0000Eh ; Test 14: "Display test :"

; --- diag_error_code_table: Selftest fejlkodetabel med pointere til fejltekster (DB kode, DW str_ptr) (2683h - 26E7h) ---
diag_error_code_table:
    DB  007h                         ; [2683h] Fejlkode 07h: "test no.: too big!"
    DW  err_test_no_too_big          ; [2684h] -> 2490h
    DB  001h                         ; [2686h] Fejlkode 01h: "Prom checksum error"
    DW  err_prom_checksum            ; [2687h] -> 21D1h
    DB  002h                         ; [2689h] Fejlkode 02h: "RAM memory error"
    DW  err_ram_memory               ; [268Ah] -> 21E8h
    DB  003h                         ; [268Ch] Fejlkode 03h: "data error"
    DW  err_dma_data                 ; [268Dh] -> 273Eh
    DB  004h                         ; [268Fh] Fejlkode 04h: "transfer count error"
    DW  err_dma_transfer_count       ; [2690h] -> 274Ah
    DB  005h                         ; [2692h] Fejlkode 05h: "illegal interrupt"
    DW  err_illegal_interrupt        ; [2693h] -> 2209h
    DB  006h                         ; [2695h] Fejlkode 06h: "interrupt timeout"
    DW  err_interrupt_timeout        ; [2696h] -> 2791h
    DB  008h                         ; [2698h] Fejlkode 08h: ">> instruction exception"
    DW  err_instruction_exception    ; [2699h] -> 221Ch
    DB  009h                         ; [269Bh] Fejlkode 09h: "not refreshed"
    DW  err_ram_not_refreshed        ; [269Ch] -> 26F9h
    DB  00Ah                         ; [269Eh] Fejlkode 0Ah: "counting error"
    DW  err_timer_counting           ; [269Fh] -> 271Ch
    DB  00Bh                         ; [26A1h] Fejlkode 0Bh: "illegal interrupt serviced"
    DW  err_illegal_int_serviced     ; [26A2h] -> 27A4h
    DB  00Ch                         ; [26A4h] Fejlkode 0Ch: "timeout"
    DW  err_pic_timeout              ; [26A5h] -> 27C0h
    DB  00Dh                         ; [26A7h] Fejlkode 0Dh: "illegal level serviced"
    DW  err_illegal_level_serviced   ; [26A8h] -> 27C9h
    DB  010h                         ; [26AAh] Fejlkode 10h: "crt status error"
    DW  err_crt_status               ; [26ABh] -> 2236h
    DB  011h                         ; [26ADh] Fejlkode 11h: "Test result"
    DW  err_kbd_test_result          ; [26AEh] -> 27EBh
    DB  012h                         ; [26B0h] Fejlkode 12h: "port, bit error"
    DW  err_ppi_port_bit             ; [26B1h] -> 28FFh
    DB  013h                         ; [26B3h] Fejlkode 13h: "Incorrect checksum"
    DW  err_nvram_checksum           ; [26B4h] -> 2925h
    DB  018h                         ; [26B6h] Fejlkode 18h: "control signals"
    DW  err_lpt_local_ctrl_sig       ; [26B7h] -> 2954h
    DB  019h                         ; [26B9h] Fejlkode 19h: "data signals"
    DW  err_lpt_local_data_sig       ; [26BAh] -> 2965h
    DB  01Ah                         ; [26BCh] Fejlkode 1Ah: "Data lost"
    DW  err_fdc_data_lost            ; [26BDh] -> 2A1Eh
    DB  01Bh                         ; [26BFh] Fejlkode 1Bh: "CRC error"
    DW  err_fdc_crc                  ; [26C0h] -> 2A2Ah
    DB  01Ch                         ; [26C2h] Fejlkode 1Ch: "Record not found"
    DW  err_fdc_record_not_found     ; [26C3h] -> 2A36h
    DB  01Dh                         ; [26C5h] Fejlkode 1Dh: "Seek error"
    DW  err_fdc_seek                 ; [26C6h] -> 2A49h
    DB  01Eh                         ; [26C8h] Fejlkode 1Eh: "NOT READY"
    DW  err_fdc_not_ready            ; [26C9h] -> 2A56h
    DB  020h                         ; [26CBh] Fejlkode 20h: "data error"
    DW  err_cassette_data            ; [26CCh] -> 2989h
    DB  021h                         ; [26CEh] Fejlkode 21h: "shift error"
    DW  err_cassette_shift           ; [26CFh] -> 2995h
    DB  022h                         ; [26D1h] Fejlkode 22h: "control signals"
    DW  err_lpt_remote_ctrl_sig      ; [26D2h] -> 29E8h
    DB  023h                         ; [26D4h] Fejlkode 23h: "data signals"
    DW  err_lpt_remote_data_sig      ; [26D5h] -> 29F9h
    DB  024h                         ; [26D7h] Fejlkode 24h: "Self Diagnostic error"
    DW  err_lan_self_diag            ; [26D8h] -> 282Eh
    DB  025h                         ; [26DAh] Fejlkode 25h: "Transmit Status error"
    DW  err_lan_tx_status            ; [26DBh] -> 2845h
    DB  026h                         ; [26DDh] Fejlkode 26h: "Loop Back Data error"
    DW  err_lan_loopback_data        ; [26DEh] -> 285Ch
    DB  027h                         ; [26E0h] Fejlkode 27h: "Missing interrupt"
    DW  err_lan_missing_irq          ; [26E1h] -> 2872h
    DB  028h                         ; [26E3h] Fejlkode 28h: "Receive Status error"
    DW  err_lan_rx_status            ; [26E4h] -> 2885h
    DB  000h                         ; [26E6h] Afslutning på fejlkodetabel

; --- str_diagnostic_tests: Tekster for RAM refresh, Timer, DMA, 8259, Keyboard og LAN 82586 (26E7h - 289Bh) ---
str_diagnostic_tests:
; Testbeskrivelse: "RAM refresh test :"
str_test_ram_refresh:
    DB  'RAM refresh test :'  ; [26E7h]

; Pascal-streng kode=09h: "not refreshed" (13 tegn)
err_ram_not_refreshed:
    DB  00Dh                  ; Laengde: 13 tegn [26F9h]
    DB  'not refreshed'  ; [26FAh]

    DB  001h                  ; separatortegn [2707h]
; Testbeskrivelse: "iAPX186 Timer test :"
str_test_i186_timers:
    DB  'iAPX186 Timer test :'  ; [2708h]

; Pascal-streng kode=0Ah: "counting error" (14 tegn)
err_timer_counting:
    DB  00Eh                  ; Laengde: 14 tegn [271Ch]
    DB  'counting error'  ; [271Dh]

    DB  005h                  ; separatortegn [272Bh]
; Testbeskrivelse: "iAPX186 DMA test :"
str_test_i186_dma:
    DB  'iAPX186 DMA test :'  ; [272Ch]

; Pascal-streng kode=03h: "data error" (10 tegn)
err_dma_data:
    DB  00Ah                  ; Laengde: 10 tegn [273Eh]
    DB  'data error'  ; [273Fh]

    DB  001h                  ; separatortegn [2749h]
; Pascal-streng kode=04h: "transfer count error" (20 tegn)
err_dma_transfer_count:
    DB  014h                  ; Laengde: 20 tegn [274Ah]
    DB  'transfer count error'  ; [274Bh]

    DB  005h                  ; separatortegn [275Fh]
diag_i186_int_test_entry:
    DB  003h                  ; separatortegn [2760h]
    DB  017h                  ; separatortegn [2761h]
    DB  084h                  ; separatortegn [2762h]
    DB  0FBh                  ; separatortegn [2763h]
; Testbeskrivelse: "8259 interrupt test :"
str_test_8259_pic:
    DB  '8259 interrupt test :'  ; [2764h]

; Testbeskrivelse: "iAPX186 interrupt test :"
str_test_i186_interrupts:
    DB  'iAPX186 interrupt test :'  ; [2779h]

; Pascal-streng kode=06h: "interrupt timeout" (17 tegn)
err_interrupt_timeout:
    DB  011h                  ; Laengde: 17 tegn [2791h]
    DB  'interrupt timeout'  ; [2792h]

    DB  0FFh                  ; end-marker [27A3h]
; Pascal-streng kode=0Bh: "illegal interrupt serviced" (26 tegn)
err_illegal_int_serviced:
    DB  01Ah                  ; Laengde: 26 tegn [27A4h]
    DB  'illegal interrupt serviced'  ; [27A5h]

    DB  004h                  ; separatortegn [27BFh]
; Pascal-streng kode=0Ch: "timeout" (7 tegn)
err_pic_timeout:
    DB  007h                  ; Laengde: 7 tegn [27C0h]
    DB  'timeout'  ; [27C1h]

    DB  0FFh                  ; end-marker [27C8h]
; Pascal-streng kode=0Dh: "illegal level serviced" (22 tegn)
err_illegal_level_serviced:
    DB  016h                  ; Laengde: 22 tegn [27C9h]
    DB  'illegal level serviced'  ; [27CAh]

    DB  004h                  ; separatortegn [27E0h]
; Testbeskrivelse: "Keyboard :"
str_test_keyboard:
    DB  'Keyboard :'  ; [27E1h]

; Pascal-streng kode=11h: "Test result" (11 tegn)
err_kbd_test_result:
    DB  00Bh                  ; Laengde: 11 tegn [27EBh]
    DB  'Test result'  ; [27ECh]

    DB  003h                  ; separatortegn [27F7h]
    DB  'no result received, '  ; [27F8h]

; Testbeskrivelse: "LAN 82586 :"
str_test_82586_lan:
    DB  'LAN 82586 :'  ; [280Ch]

    DB  'No Network Controller'  ; [2817h]
    DB  00Dh                  ; CR [282Ch]
    DB  00Ah                  ; LF [282Dh]

; Pascal-streng kode=24h: "Self Diagnostic error" (21 tegn)
err_lan_self_diag:
    DB  015h                  ; Laengde: 21 tegn [282Eh]
    DB  'Self Diagnostic error'  ; [282Fh]

    DB  007h                  ; separatortegn [2844h]
; Pascal-streng kode=25h: "Transmit Status error" (21 tegn)
err_lan_tx_status:
    DB  015h                  ; Laengde: 21 tegn [2845h]
    DB  'Transmit Status error'  ; [2846h]

    DB  007h                  ; separatortegn [285Bh]
; Pascal-streng kode=26h: "Loop Back Data error" (20 tegn)
err_lan_loopback_data:
    DB  014h                  ; Laengde: 20 tegn [285Ch]
    DB  'Loop Back Data error'  ; [285Dh]

    DB  002h                  ; separatortegn [2871h]
; Pascal-streng kode=27h: "Missing interrupt" (17 tegn)
err_lan_missing_irq:
    DB  011h                  ; Laengde: 17 tegn [2872h]
    DB  'Missing interrupt'  ; [2873h]

    DB  0FFh                  ; end-marker [2884h]
; Pascal-streng kode=28h: "Receive Status error" (20 tegn)
err_lan_rx_status:
    DB  014h                  ; Laengde: 20 tegn [2885h]
    DB  'Receive Status error'  ; [2886h]

    DB  007h                  ; separatortegn [289Ah]

; --- data_lan_82586_descriptors: Intel 82586 LAN selftest kontrolblokke og deskriptorer (289Bh - 28F5h) ---
data_lan_82586_descriptors:
    ; 1) 82586 SCB - System Control Block (16 bytes, 289Bh -> 0000:640Ah, ref FB84:18D5)
    DB  000h, 000h             ; +00h: SCB Status = 0000h [289Bh]
    DB  000h, 000h             ; +02h: SCB Command = 0000h [289Dh]
    DB  01Ah, 064h             ; +04h: CBL Offset = 641Ah (Command Block List) [289Fh]
    DB  04Ch, 064h             ; +06h: RFA Offset = 644Ch (Receive Frame Area) [28A1h]
    DB  000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h ; +08h: CRC/Align/Rsc/Ovrn fejltaellere = 0 [28A3h]

    ; 2) 82586 CONFIGURE Command Block (18 bytes, 28ABh -> 0000:641Ah, ref FB84:191C)
lan_cfg_cmd_block:
    DB  000h, 000h             ; +00h: Status = 0000h [28ABh]
    DB  002h, 0E0h             ; +02h: Command = E002h (EL=1, S=1, I=1, Cmd=2 CONFIGURE) [28ADh]
    DB  000h, 000h             ; +04h: Link Offset = 0000h [28AFh]
    DB  00Ch, 008h             ; +06h: ByteCount=12 (0Ch), FIFO limit=8 (08h) [28B1h]
    DB  000h, 066h             ; +08h: SRDY=0/SaveBad=0 (00h); AddrLen=6, Pre=8B, IntLoopback=1 (66h) [28B3h]
    DB  000h, 060h             ; +0Ah: Priority/Backoff=802.3 (00h), Interframe Spacing=96 (60h) [28B5h]
    DB  000h, 0F2h             ; +0Ch: SlotTime=512 (0200h), MaxRetries=15 (Fh) [28B7h]
    DB  001h, 000h             ; +0Eh: Promiscuous=1/CRC-32 (01h), CRS/CDT external (00h) [28B9h]
    DB  010h, 000h             ; +10h: MinFrameLen=16 bytes (10h), reserveret (00h) [28BBh]

    ; 3) 82586 TRANSMIT Command Block (16 bytes, 28BDh -> 0000:641Ah, ref FB84:19C4)
    DB  000h, 000h             ; +00h: Status = 0000h [28BDh]
    DB  004h, 0E0h             ; +02h: Command = E004h (EL=1, S=1, I=1, Cmd=4 TRANSMIT) [28BFh]
    DB  000h, 000h             ; +04h: Link Offset = 0000h [28C1h]
    DB  038h, 064h             ; +06h: TBD Offset = 6438h (Transmit Buffer Descriptor) [28C3h]
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh ; +08h: Dest MAC = FF:FF:FF:FF:FF:FF (broadcast) [28C5h]
    DB  000h, 000h             ; +0Eh: Length/Type = 0000h [28CBh]

    ; 4) 82586 TBD - Transmit Buffer Descriptor (8 bytes, 28CDh -> 0000:6438h, ref FB84:19CF)
lan_tbd:
    DB  010h, 080h             ; +00h: ActCount = 8010h (EOF=1, 16 bytes) [28CDh]
    DB  038h, 064h             ; +02h: Next TBD Offset = 6438h [28CFh]
    DB  000h, 004h, 000h, 000h ; +04h: TX Buffer 24-bit addr = 000400h (RAM 0000:0400h) [28D1h]

    ; 5) 82586 RFD (22 B) + RBD (10 B) (32 bytes, 28D5h -> 0000:644Ch, ref FB84:19B9)
lan_rfd_rbd:
    DB  000h, 000h             ; RFD +00h: Status = 0000h [28D5h]
    DB  000h, 0C0h             ; RFD +02h: Command = C000h (EL=1, S=1) [28D7h]
    DB  000h, 000h             ; RFD +04h: Link Offset = 0000h [28D9h]
    DB  062h, 064h             ; RFD +06h: RBD Offset = 6462h (644Ch + 16h) [28DBh]
    DB  000h, 000h, 000h, 000h, 000h, 000h ; RFD +08h: Dest MAC buffer (6 bytes) [28DDh]
    DB  000h, 000h, 000h, 000h, 000h, 000h ; RFD +0Eh: Src MAC buffer (6 bytes) [28E3h]
    DB  000h, 000h             ; RFD +14h: Length Field = 0000h [28E9h]
    DB  000h, 000h             ; RBD +00h: Actual Count = 0000h [28EBh]
    DB  062h, 064h             ; RBD +02h: Next RBD Offset = 6462h [28EDh]
    DB  000h, 024h, 000h, 000h ; RBD +04h: RX Buffer 24-bit addr = 002400h (RAM 0000:2400h) [28EFh]
    DB  010h, 080h             ; RBD +08h: Size = 8010h (EL=1, 16 bytes) [28F3h]

; --- str_diagnostic_tests_peripherals: Tekster for PPI 8255, NVRAM, Centronics, Cassette, Display og FDC (28F5h - 2A62h) ---
str_diagnostic_tests_peripherals:
; Testbeskrivelse: "PPI 8255 :"
str_test_ppi_8255:
    DB  'PPI 8255 :'  ; [28F5h]

; Pascal-streng kode=12h: "port, bit error" (15 tegn)
err_ppi_port_bit:
    DB  00Fh                  ; Laengde: 15 tegn [28FFh]
    DB  'port, bit error'  ; [2900h]

    DB  002h                  ; separatortegn [290Fh]
; Testbeskrivelse: "Non volatile memory :"
str_test_nvram:
    DB  'Non volatile memory :'  ; [2910h]

; Pascal-streng kode=13h: "Incorrect checksum" (18 tegn)
err_nvram_checksum:
    DB  012h                  ; Laengde: 18 tegn [2925h]
    DB  'Incorrect checksum'  ; [2926h]

    DB  003h                  ; separatortegn [2938h]
; Testbeskrivelse: "Local Centronic Interface :"
str_test_centronics_local:
    DB  'Local Centronic Interface :'  ; [2939h]

; Pascal-streng kode=18h: "control signals" (15 tegn)
err_lpt_local_ctrl_sig:
    DB  00Fh                  ; Laengde: 15 tegn [2954h]
    DB  'control signals'  ; [2955h]

    DB  002h                  ; separatortegn [2964h]
; Pascal-streng kode=19h: "data signals" (12 tegn)
err_lpt_local_data_sig:
    DB  00Ch                  ; Laengde: 12 tegn [2965h]
    DB  'data signals'  ; [2966h]

    DB  002h                  ; separatortegn [2972h]
str_centronics_local_test_params:
    DB  000h                  ; terminator [2973h]
    DB  000h                  ; terminator [2974h]
    DB  001h                  ; Laengde: 1 tegn [2975h]
    DB  ' '  ; [2976h]

    DB  005h                  ; separatortegn [2977h]
    DB  060h                  ; '`' [2978h]
    DB  000h                  ; terminator [2979h]
    DB  000h                  ; terminator [297Ah]
; Testbeskrivelse: "CASSETTE TEST:"
str_test_cassette:
    DB  'CASSETTE TEST:'  ; [297Bh]

; Pascal-streng kode=20h: "data error" (10 tegn)
err_cassette_data:
    DB  00Ah                  ; Laengde: 10 tegn [2989h]
    DB  'data error'  ; [298Ah]

    DB  002h                  ; separatortegn [2994h]
; Pascal-streng kode=21h: "shift error" (11 tegn)
err_cassette_shift:
    DB  00Bh                  ; Laengde: 11 tegn [2995h]
    DB  'shift error'  ; [2996h]

    DB  002h                  ; separatortegn [29A1h]
; Testbeskrivelse: "Display test :"
str_test_display_crt:
    DB  'Display test :'  ; [29A2h]

    DB  'type <1> : to freeze picture'  ; [29B0h]

; Testbeskrivelse: "Remote Centronic Interface :"
str_test_centronics_remote:
    DB  'Remote Centronic Interface :'  ; [29CCh]

; Pascal-streng kode=22h: "control signals" (15 tegn)
err_lpt_remote_ctrl_sig:
    DB  00Fh                  ; Laengde: 15 tegn [29E8h]
    DB  'control signals'  ; [29E9h]

    DB  002h                  ; separatortegn [29F8h]
; Pascal-streng kode=23h: "data signals" (12 tegn)
err_lpt_remote_data_sig:
    DB  00Ch                  ; Laengde: 12 tegn [29F9h]
    DB  'data signals'  ; [29FAh]

    DB  002h                  ; separatortegn [2A06h]
str_flexible_disk_test_params:
    DB  000h                  ; terminator [2A07h]
    DB  000h                  ; terminator [2A08h]
    DB  001h                  ; Laengde: 1 tegn [2A09h]
    DB  ' '  ; [2A0Ah]

    DB  005h                  ; separatortegn [2A0Bh]
    DB  060h                  ; '`' [2A0Ch]
    DB  000h                  ; terminator [2A0Dh]
    DB  000h                  ; terminator [2A0Eh]
; Testbeskrivelse: "Flexible disk :"
str_test_flexible_disk:
    DB  'Flexible disk :'  ; [2A0Fh]

; Pascal-streng kode=1Ah: "Data lost" (10 tegn)
err_fdc_data_lost:
    DB  00Ah                  ; Laengde: 10 tegn [2A1Eh]
    DB  'Data lost '  ; [2A1Fh]

    DB  007h                  ; separatortegn [2A29h]
; Pascal-streng kode=1Bh: "CRC error" (10 tegn)
err_fdc_crc:
    DB  00Ah                  ; Laengde: 10 tegn [2A2Ah]
    DB  'CRC error '  ; [2A2Bh]

    DB  007h                  ; separatortegn [2A35h]
; Pascal-streng kode=1Ch: "Record not found" (17 tegn)
err_fdc_record_not_found:
    DB  011h                  ; Laengde: 17 tegn [2A36h]
    DB  'Record not found '  ; [2A37h]

    DB  007h                  ; separatortegn [2A48h]
; Pascal-streng kode=1Dh: "Seek error" (11 tegn)
err_fdc_seek:
    DB  00Bh                  ; Laengde: 11 tegn [2A49h]
    DB  'Seek error '  ; [2A4Ah]

    DB  007h                  ; separatortegn [2A55h]
; Pascal-streng kode=1Eh: "NOT READY" (10 tegn)
err_fdc_not_ready:
    DB  00Ah                  ; Laengde: 10 tegn [2A56h]
    DB  'NOT READY '  ; [2A57h]

    DB  007h                  ; separatortegn [2A61h]

; --- fdc_selftest_chs_table: FDC selftest track/sector/head sekvens (ref FB84:1F95h) (2A62h - 2A81h) ---
data_subsystems_and_messages:
fdc_selftest_chs_table:
    DB  000h, 001h, 000h             ; [2A62h] Trin 0: track= 0, sector=1, head=0
    DB  046h, 007h, 001h             ; [2A65h] Trin 1: track=70, sector=7, head=1
    DB  022h, 003h, 000h             ; [2A68h] Trin 2: track=34, sector=3, head=0
    DB  04Bh, 006h, 001h             ; [2A6Bh] Trin 3: track=75, sector=6, head=1
    DB  04Ch, 005h, 000h             ; [2A6Eh] Trin 4: track=76, sector=5, head=0
    DB  014h, 002h, 001h             ; [2A71h] Trin 5: track=20, sector=2, head=1
    DB  023h, 004h, 000h             ; [2A74h] Trin 6: track=35, sector=4, head=0
    DB  000h, 002h, 001h             ; [2A77h] Trin 7: track= 0, sector=2, head=1
    DB  04Ch, 001h, 001h             ; [2A7Ah] Trin 8: track=76, sector=1, head=1
    DB  0FFh, 000h, 000h, 000h       ; [2A7Dh] Terminator + 3x 00h

; --- nvram_param_descriptor_table: Systemkonfiguration 13 NVRAM-parametre (DB nv_addr, DB mask, DW val_tbl, DB 12-char) (2A81h - 2B5Eh) ---
nvram_param_descriptor_table:
    DB  '            '               ; [2A81h] 12 mellemrum (blank-felt til sletning)
    DB  00Dh, 00Fh                   ; [2A8Dh] Param  0: NVRAM=0Dh, mask=0Fh
    DW  val_tbl_baud_rate            ; [2A8Fh] -> 2D01h
    DB  'BAUD RATE   '             
    DB  00Eh, 0F3h                   ; [2A9Dh] Param  1: NVRAM=0Eh, mask=F3h
    DW  val_tbl_stop_bits            ; [2A9Fh] -> 2D65h
    DB  'STOP BITS   '             
    DB  00Eh, 0FCh                   ; [2AADh] Param  2: NVRAM=0Eh, mask=FCh
    DW  val_tbl_parity               ; [2AAFh] -> 2DC9h
    DB  'PARITY      '             
    DB  011h, 03Fh                   ; [2ABDh] Param  3: NVRAM=11h, mask=3Fh
    DW  val_tbl_bits_per_char        ; [2ABFh] -> 2E37h
    DB  'BITS/TEGN   '             
    DB  019h, 000h                   ; [2ACDh] Param  4: NVRAM=19h, mask=00h
    DW  val_tbl_default_load         ; [2ACFh] -> 2E69h
    DB  'DEFAULT LOAD'             
    DB  033h, 0FCh                   ; [2ADDh] Param  5: NVRAM=33h, mask=FCh
    DW  val_tbl_isbx_type            ; [2ADFh] -> 2E0Fh
    DB  'ISBX_TYPE   '             
    DB  00Dh, 0F0h                   ; [2AEDh] Param  6: NVRAM=0Dh, mask=F0h
    DW  val_tbl_mode                 ; [2AEFh] -> 2DF1h
    DB  'MODE        '             
    DB  01Bh, 000h                   ; [2AFDh] Param  7: NVRAM=1Bh, mask=00h
    DW  val_tbl_m_disk               ; [2AFFh] -> 2D8Dh
    DB  'M-DISK      '             
    DB  014h, 000h                   ; [2B0Dh] Param  8: NVRAM=14h, mask=00h
    DW  val_tbl_disk_stoptid         ; [2B0Fh] -> 2C07h
    DB  'DISK STOPTID'             
    DB  034h, 000h                   ; [2B1Dh] Param  9: NVRAM=34h, mask=00h
    DW  val_tbl_system_disk          ; [2B1Fh] -> 2C57h
    DB  'SYSTEM DISK '             
    DB  016h, 000h                   ; [2B2Dh] Param 10: NVRAM=16h, mask=00h
    DW  val_tbl_colour               ; [2B2Fh] -> 2B99h
    DB  'COLOUR      '             
    DB  00Fh, 0FDh                   ; [2B3Dh] Param 11: NVRAM=0Fh, mask=FDh
    DW  val_tbl_rts                  ; [2B3Fh] -> 2BE9h
    DB  'RTS         '             
    DB  007h, 000h                   ; [2B4Dh] Param 12: NVRAM=07h, mask=00h
    DW  val_tbl_no_of_floppy         ; [2B4Fh] -> 2B67h
    DB  'NO.OF.FLOPPY'             
    DB  0FFh                         ; [2B5Dh] Terminator

; --- nvram_param_value_tables: Vaerdi-opslagstabeller for de 13 NVRAM-systemparametre (2B5Eh - 2E92h) ---
nvram_param_value_tables:
    DB  '         '                  ; [2B5Eh] 9 mellemrum (blank-vaerdi for val_tbl_no_of_floppy)
val_tbl_no_of_floppy:
    DB  000h, 'CONFIG   '        
    DB  080h, '0 FLOPPY '        
    DB  081h, '1 FLOPPY '        
    DB  082h, '2 FLOPPY '        
    DB  0FFh                         ; [2B8Fh] Terminator
    DB  '         '                  ; [2B90h] 9 mellemrum (blank-vaerdi for val_tbl_colour)
val_tbl_colour:
    DB  001h, 'BLUE     '        
    DB  002h, 'GREEN    '        
    DB  003h, 'CYAN     '        
    DB  004h, 'RED      '        
    DB  005h, 'MAGENTA  '        
    DB  006h, 'YELLOW   '        
    DB  007h, 'WHITE    '        
    DB  0FFh                         ; [2BDFh] Terminator
    DB  '         '                  ; [2BE0h] 9 mellemrum (blank-vaerdi for val_tbl_rts)
val_tbl_rts:
    DB  000h, 'OFF      '        
    DB  002h, 'ON       '        
    DB  0FFh                         ; [2BFDh] Terminator
    DB  '         '                  ; [2BFEh] 9 mellemrum (blank-vaerdi for val_tbl_disk_stoptid)
val_tbl_disk_stoptid:
    DB  005h, '  5 SEC  '        
    DB  00Ah, ' 10 SEC  '        
    DB  014h, ' 20 SEC  '        
    DB  01Eh, ' 30 SEC  '        
    DB  028h, ' 40 SEC  '        
    DB  032h, ' 50 SEC  '        
    DB  03Ch, ' 60 SEC  '        
    DB  0FFh                         ; [2C4Dh] Terminator
    DB  '         '                  ; [2C4Eh] 9 mellemrum (blank-vaerdi for val_tbl_system_disk)
val_tbl_system_disk:
    DB  000h, 'DISK A   '        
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
    DB  0FFh                         ; [2CF7h] Terminator
    DB  '         '                  ; [2CF8h] 9 mellemrum (blank-vaerdi for val_tbl_baud_rate)
val_tbl_baud_rate:
    DB  010h, '    75BPS'        
    DB  020h, '   110BPS'        
    DB  030h, '   150BPS'        
    DB  040h, '   300BPS'        
    DB  050h, '   600BPS'        
    DB  060h, '  1200BPS'        
    DB  070h, '  2400BPS'        
    DB  080h, '  4800BPS'        
    DB  090h, '  9600BPS'        
    DB  0FFh                         ; [2D5Bh] Terminator
    DB  '         '                  ; [2D5Ch] 9 mellemrum (blank-vaerdi for val_tbl_stop_bits)
val_tbl_stop_bits:
    DB  004h, ' 1       '        
    DB  008h, ' 1 1/2   '        
    DB  00Ch, ' 2       '        
    DB  0FFh                         ; [2D83h] Terminator
    DB  '         '                  ; [2D84h] 9 mellemrum (blank-vaerdi for val_tbl_m_disk)
val_tbl_m_disk:
    DB  000h, '0        '        
    DB  001h, ' 64KBYTES'        
    DB  002h, '128KBYTES'        
    DB  003h, '192KBYTES'        
    DB  004h, '256KBYTES'        
    DB  0FFh                         ; [2DBFh] Terminator
    DB  '         '                  ; [2DC0h] 9 mellemrum (blank-vaerdi for val_tbl_parity)
val_tbl_parity:
    DB  001h, ' ODD     '        
    DB  003h, ' EVEN    '        
    DB  000h, ' NO      '        
    DB  0FFh                         ; [2DE7h] Terminator
    DB  '         '                  ; [2DE8h] 9 mellemrum (blank-vaerdi for val_tbl_mode)
val_tbl_mode:
    DB  000h, 'console5 '        
    DB  001h, 'PRINTER1 '        
    DB  0FFh                         ; [2E05h] Terminator
    DB  '         '                  ; [2E06h] 9 mellemrum (blank-vaerdi for val_tbl_isbx_type)
val_tbl_isbx_type:
    DB  000h, 'NO ISBX  '        
    DB  001h, 'ISBX 351 '        
    DB  002h, 'ISBX 488 '        
    DB  0FFh                         ; [2E2Dh] Terminator
    DB  '         '                  ; [2E2Eh] 9 mellemrum (blank-vaerdi for val_tbl_bits_per_char)
val_tbl_bits_per_char:
    DB  000h, ' 5       '        
    DB  080h, ' 6       '        
    DB  040h, ' 7       '        
    DB  0C0h, ' 8       '        
    DB  0FFh                         ; [2E5Fh] Terminator
    DB  '         '                  ; [2E60h] 9 mellemrum (blank-vaerdi for val_tbl_default_load)
val_tbl_default_load:
    DB  04Eh, ' NET     '        
    DB  041h, ' DRIVE: A'        
    DB  042h, ' DRIVE: B'        
    DB  04Dh, ' PROM    '        
    DB  0FFh                         ; [2E91h] Terminator

; --- str_sys_config_menu_header: Systemkonfigurationsmenu hoved- og hjaelpetekst (2E92h - 2F3Fh) ---
str_sys_config_menu_header:
    DB  0Dh , 0Ah                  
    DB  'CONFIGURATION OF SYSTEM PARAMETERS:' , 0Dh , 0Ah  ; [2E94h]
    DB  0Dh , 0Ah                  
    DB  '< ' , 092h , ' >,< ' , 093h , ' >:SHIFT PARAMETER TYPE' , 00Dh , 00Ah  ; [2EBBh]
    DB  '< ' , 090h , ' >,< ' , 091h , ' >:SHIFT PARAMETER VALUE' , 00Dh , 00Ah  ; [2EDDh]
    DB  '<Y>:EXIT WITH    UPDATE' , 00Dh , 00Ah  ; [2F00h]
    DB  '<N>:EXIT WITHOUT UPDATE' , 00Dh , 00Ah  ; [2F19h]
    DB  00Dh , 00Ah  ; [2F32h]
    DB  0FFh                         ; [2F34h] end-marker
str_sys_config_undefined:
    DB  'UNDEFINED'
kdef_sys_fcb:
    DB  000h                         ; [2F3Eh] FCB drive=0 foer str_kdef_sys_filename

; --- kdef_sys_config_table: KDEF.SYS filnavn, statusbesked og 9x3-byte NVRAM-noegletabel (2F3Fh - 2F8Dh) ---
kdef_sys_config_table:
str_kdef_sys_filename:
    DB  'KDEF    SYS'                ; [2F3Fh] CP/M FCB filnavn (11 bytes)
str_reading_kdef_sys:
    DB  'READING CONFIGURATION FILE = KDEF.SYS' , 0Dh , 0Ah  ; [2F4Ah]
kdef_sys_key_map:
    DB  'B' , 00Dh , 00Fh             ; [2F71h] Noegle 'B' -> NVRAM 0Dh (mask 0Fh: BAUD RATE)
    DB  'S' , 00Eh , 0F3h             ; [2F74h] Noegle 'S' -> NVRAM 0Eh (mask F3h: STOP BITS)
    DB  'P' , 00Eh , 0FCh             ; [2F77h] Noegle 'P' -> NVRAM 0Eh (mask FCh: PARITY)
    DB  'F' , 014h , 000h             ; [2F7Ah] Noegle 'F' -> NVRAM 14h (mask 00h: DISK STOPTID / FLOPPY)
    DB  'M' , 01Bh , 000h             ; [2F7Dh] Noegle 'M' -> NVRAM 1Bh (mask 00h: M-DISK)
    DB  'I' , 033h , 0FCh             ; [2F80h] Noegle 'I' -> NVRAM 33h (mask FCh: ISBX_TYPE)
    DB  'D' , 011h , 03Fh             ; [2F83h] Noegle 'D' -> NVRAM 11h (mask 3Fh: BITS/TEGN (DATA BITS))
    DB  'C' , 016h , 000h             ; [2F86h] Noegle 'C' -> NVRAM 16h (mask 00h: COLOUR)
    DB  'R' , 00Fh , 0FDh             ; [2F89h] Noegle 'R' -> NVRAM 0Fh (mask FDh: RTS)
    DB  0FFh                         ; [2F8Ch] Terminator

; --- rtc_config_menu_table: RTC ur/dato-konfigurationsmenu (8 x 60-byte poster + min/max-graenser, ref FB84:3EC2h) (2F8Dh - 317Ah) ---
rtc_config_menu_table:
    DB  000h, 000h                   ; [2F8Dh] Post 0: header (00h, 00h)
    DB  '<1> YEAR                        '  ; [2F8Fh]
    DB  '                      ' , 0Dh , 0Ah  ; [2FAFh]
    DB  000h, '1'                    ; [2FC7h] type=00h, tast='1'
    DB  001h, 000h                   ; [2FC9h] Post 1: header (01h, 00h)
    DB  '<2> MONTH                       '  ; [2FCBh]
    DB  '                      ' , 0Dh , 0Ah  ; [2FEBh]
    DB  000h, '2'                    ; [3003h] type=00h, tast='2'
    DB  002h, 000h                   ; [3005h] Post 2: header (02h, 00h)
    DB  '<3> DAY                         '  ; [3007h]
    DB  '                      ' , 0Dh , 0Ah  ; [3027h]
    DB  000h, '3'                    ; [303Fh] type=00h, tast='3'
    DB  003h, 000h                   ; [3041h] Post 3: header (03h, 00h)
    DB  '<4> HOUR                        '  ; [3043h]
    DB  '                      ' , 0Dh , 0Ah  ; [3063h]
    DB  000h, '4'                    ; [307Bh] type=00h, tast='4'
    DB  004h, 000h                   ; [307Dh] Post 4: header (04h, 00h)
    DB  '<5> MINUT                       '  ; [307Fh]
    DB  '                      ' , 0Dh , 0Ah  ; [309Fh]
    DB  000h, '5'                    ; [30B7h] type=00h, tast='5'
    DB  005h, 000h                   ; [30B9h] Post 5: header (05h, 00h)
    DB  '<6> SECOND                      '  ; [30BBh]
    DB  '                      ' , 0Dh , 0Ah  ; [30DBh]
    DB  000h, '6'                    ; [30F3h] type=00h, tast='6'
    DB  00Fh, 00Fh                   ; [30F5h] Post 6: header (0Fh, 0Fh)
    DB  '<Y> UPDATE CLOCK/DATE WITH NEW P'  ; [30F7h]
    DB  'ARAMETERS AND EXIT    ' , 0Dh , 0Ah  ; [3117h]
    DB  005h, 'Y'                    ; [312Fh] type=05h, tast='Y'
    DB  00Fh, 00Fh                   ; [3131h] Post 7: header (0Fh, 0Fh)
    DB  '<N> EXIT WITHOUT UPDATE         '  ; [3133h]
    DB  '                      ' , 0Dh , 0Ah  ; [3153h]
    DB  005h, 'N'                    ; [316Bh] type=05h, tast='N'
    DB  0FFh                         ; [316Dh] Menu-terminator
rtc_field_min_values:
    DB  000h, 001h, 001h, 000h, 000h, 000h ; [316Eh] Min-vaerdier (aar=0, md=1, dag=1, time=0, min=0, sek=0)
rtc_field_max_limits:
    DB  064h, 00Dh, 020h, 018h, 03Ch, 03Ch ; [3174h] Max+1-graenser (aar<100, md<13, dag<32, time<24, min<60, sek<60)

; --- str_bootloader_banner: Banner + bootloader-fejlmeddelelser (PICCOLINE BOOTLOADER + NON EXISTING MEDIUM + INSERT DISKETTE + ...) (317Ah - 31F7h) ---
str_bootloader_banner:
    DB  'PICCOLINE BOOTLOADER version 2.1' , 0Dh  , 0Ah
str_error_non_existing_medium:
    DB  'NON EXISTING MEDIUM'
str_error_insert_diskette:
    DB  'INSERT DISKETTE'
str_error_diskette_not_formatted:
    DB  'DISKETTE NOT FORMATTED'
str_wait_loadmedium:
    DB  '  '  ; [31D4h]
str_loadmedium_prompt:
    DB  'LOADMEDIUM: '
str_select_loadmedium:
    DB  'SELECT LOADMEDIUM: '
str_crlf:
    DB  0Dh  , 0Ah  ; [31F5h]

; --- boot_media_ptr_table: Pointer-tabel til de 10 boot/konfigurations-menupunkter (31F7h - 320Bh) ---
boot_media_ptr_table:
    DW  str_boot_opt_drive_a         ; [31F7h] Indeks 0 ('A'): DRIVE A
    DW  str_boot_opt_drive_b         ; [31F9h] Indeks 1 ('B'): DRIVE B
    DW  str_boot_opt_drive_c         ; [31FBh] Indeks 2 ('C'): DRIVE C
    DW  str_boot_opt_drive_d         ; [31FDh] Indeks 3 ('D'): DRIVE D
    DW  str_boot_opt_net             ; [31FFh] Indeks 4 ('N'): DOWNLINE LOAD
    DW  str_boot_opt_prom            ; [3201h] Indeks 5 ('M'): PROM LOAD
    DW  str_boot_opt_cfg_net         ; [3203h] Indeks 6 ('K'): CONFIGURATION OF NET PARAMETERS
    DW  str_boot_opt_cfg_sys         ; [3205h] Indeks 7 ('Q'): CONFIGURATION OF SYSTEM PARAMETERS
    DW  str_boot_opt_cfg_sys         ; [3207h] Indeks 8 ('L'): CONFIGURATION OF SYSTEM PARAMETERS
    DW  str_boot_opt_cfg_clock       ; [3209h] Indeks 9 ('W'): CONFIGURATION OF CLOCK/DATE PARAMETERS

; --- str_boot_media_menu: Boot- og konfigurationsmenu (320Bh - 3348h) ---
str_boot_media_menu:
str_boot_opt_drive_a:
    DB  'A: DRIVE A               ' , 0Dh  , 0Ah  ; [320Bh]
str_boot_opt_drive_b:
    DB  'B: DRIVE B               ' , 0Dh  , 0Ah  ; [3226h]
str_boot_opt_drive_c:
    DB  'C: DRIVE C               ' , 0Dh  , 0Ah  ; [3241h]
str_boot_opt_drive_d:
    DB  'D: DRIVE D               ' , 0Dh  , 0Ah  ; [325Ch]
str_boot_opt_net:
    DB  'N: DOWNLINE LOAD         ' , 0Dh  , 0Ah  ; [3277h]
str_boot_opt_prom:
    DB  'M: PROM LOAD             ' , 0Dh  , 0Ah  ; [3292h]
str_boot_opt_cfg_net:
    DB  'K: CONFIGURATION OF NET PARAMETERS' , 0Dh  , 0Ah  ; [32ADh]
str_boot_opt_cfg_sys:
    DB  'L: CONFIGURATION OF SYSTEM PARAMETERS' , 0Dh  , 0Ah  ; [32D1h]
str_boot_opt_cfg_clock:
    DB  'W: CONFIGURATION OF CLOCK/DATE PARAMETERS' , 0Dh  , 0Ah  ; [32F8h]
str_boot_select_prompt:
    DB  'SELECT: '  ; [3323h]
boot_select_data:
    DB  003h  ; [332Bh]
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
    DB  0FFh                       ; RC759 display format-/slut-kode
    DB  0FFh                       ; RC759 display format-/slut-kode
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
fcb_default_boot_os:
    DB  000h  ; [3347h]

; --- str_default_boot_os: Standard OS filnavn: 'CCPM    SYS' (3348h - 336Bh) ---
str_default_boot_os:
    DB  'CCPM    SYS'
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
str_network_boot_errors:
    DB  'error: 42    logon error   ' , 0Dh  , 0Ah
err_net_ndos_multisector:
    DB  'error: 42    NDOS error (multisector)  ' , 0Dh  , 0Ah  ; [3388h]
err_net_openfile:
    DB  'error: 42    openfile error  ' , 0Dh  , 0Ah  ; [33B1h]
err_net_readfile:
    DB  'error: 42    readfile error  ' , 0Dh  , 0Ah  ; [33D0h]
err_net_closefile:
    DB  'error: 42    closefile error ' , 0Dh  , 0Ah  ; [33EFh]
err_net_transmission:
    DB  'error: 41    transmission error       ' , 0Dh  , 0Ah  ; [340Eh]
err_net_node_conflict:
    DB  'error: 43    node  conflict error      ' , 0Dh  , 0Ah  ; [3436h]
err_net_no_connection:
    DB  'error: 44    no connection to server  ' , 0Dh  , 0Ah  ; [345Fh]
err_net_no_ndos:
    DB  'error: 45    no NDOS-answer from server ' , 0Dh  , 0Ah  ; [3487h]
err_net_ndos_bufsize:
    DB  'error: 42    NDOS error (bufsize)' , 0Dh  , 0Ah  ; [34B1h]
err_net_ethernet_init:
    DB  'error: 46    Ethernet controller initialization '  ; [34D4h]
    DB  'error' , 0Dh  , 0Ah
    DB  0FFh                       ; RC759 display format-/slut-kode
ndos_factory_defaults:
    DB  0FFh                       ; RC759 display format-/slut-kode
    DB  0FFh                       ; RC759 display format-/slut-kode
    DB  0FFh                       ; RC759 display format-/slut-kode
    DB  0FFh                       ; RC759 display format-/slut-kode
    DB  0FFh                       ; RC759 display format-/slut-kode
    DB  0FFh                       ; RC759 display format-/slut-kode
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
    DB  0FFh                       ; RC759 display format-/slut-kode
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
net_config_menu_entries:
    DB  01Dh
    DB  0FFh                       ; RC759 display format-/slut-kode
    DB  '<1> Local node id.                              '
    DB  '      ' , 0Dh  , 0Ah
    DB  000h
    DB  '1'
    DB  01Eh
    DB  0FFh                       ; RC759 display format-/slut-kode
    DB  '<2> Server node id.                             '
    DB  '      ' , 0Dh  , 0Ah
    DB  000h
    DB  '2'
    DB  01Fh
    DB  001h
    DB  '<3> Automatic Net-logon con'

; --- str_net_params_config: Konfigurationsmenu for netværk og maskin-ID (35E0h - 383Ch) ---
str_net_params_config:
    DB  'sole 0, (Y/N) ?            ' , 0Dh  , 0Ah
    DB  001h , '3'  ; laengde 1
    DB  01Fh
    DB  002h
    DB  '<4> Automatic Net-logon console 1, (Y/N) ?      '
    DB  '      ' , 0Dh  , 0Ah
    DB  001h , '4'  ; laengde 1
    DB  01Fh
    DB  004h
    DB  '<5> Automatic Net-logon console 2, (Y/N) ?      '
    DB  '      ' , 0Dh  , 0Ah
    DB  001h , '5'  ; laengde 1
    DB  01Fh
    DB  008h
    DB  '<6> Automatic Net-logon console 3, (Y/N) ?      '
    DB  '      ' , 0Dh  , 0Ah
    DB  001h , '6'  ; laengde 1
    DB  00Bh
    DB  0FFh                       ; RC759 display format-/slut-kode
    DB  '<7> System file name <extent .SYS>              '
    DB  '      ' , 0Dh  , 0Ah
    DB  002h
    DB  '7'
    DB  001h
    DB  0FFh                       ; RC759 display format-/slut-kode
    DB  '<8> Machine identification                      '
    DB  ' KBN: ' , 0Dh  , 0Ah
    DB  003h
    DB  '8'
    DB  005h
    DB  0FFh                       ; RC759 display format-/slut-kode
    DB  '<9> Serial Number                               '
    DB  '      ' , 0Dh  , 0Ah
    DB  004h
    DB  '9'
    DB  00Fh
    DB  00Fh
    DB  '<Y> update nvm with new parameters, and exit    '
    DB  '      ' , 0Dh  , 0Ah
    DB  005h
    DB  'Y'
    DB  00Fh
    DB  00Fh
    DB  '<N> exit without update                         '
    DB  '      ' , 0Dh  , 0Ah
    DB  005h
    DB  'N'
    DB  0FFh                       ; RC759 display format-/slut-kode
str_net_config_header:
    DB  'Configuration of Net Parameters:' , 0Dh  , 0Ah  ; [37E0h]
str_net_yn_yes:
    DB  'Y' , 0Dh  , 0Ah  ; [3802h]
str_net_yn_no:
    DB  'N' , 0Dh  , 0Ah  ; [3805h]
str_net_yn_ccpm:
    DB  ' '  ; [3808h]
str_net_ccpm_text:
    DB  'CCPM' , 0Dh  , 0Ah  ; [3809h]
str_net_select_prompt:
    DB  'Select:  ' , 0Dh  , 0Ah  ; [380Fh]
str_net_type_new_value:
    DB  'Type new value or press <RETURN>' , 0Dh  , 0Ah  ; [381Ah]

; ----------------------------------------------------------------------------
; Datasektionens afslutning og paragraf-justering (ROM 383Ch - 383Fh, 4 bytes padding)
; Sørger for at CODE_SEGMENT_BASE / rom_code_start flugter med en 16-byte paragrafgrænse
; ----------------------------------------------------------------------------
data_section_end:
    ALIGN   16, DB 0FFh                          ; 4 bytes padding (0383Ch - 0383Fh) til 16-byte paragrafgrænse

; ============================================================================
; SECTION 3: PRIMARY CODE SEGMENT (ROM offset 3840h - 7F87h)
; Segment FB84h (CS:0000h = Physical 0xFB840 = ROM offset 3840h)
; Indeholder koldstarts-initialisering, POST, RAM-test, skærmopsætning og bootloader
; ============================================================================

; ============================================================================
; RAM SCRATCHPAD & HARDWARE VARIABLES (Segment 0000h)
; Kun faktisk refererede adresser i segment 0000h (POST, tastatur, timer,
; hardware-detektion, beregnede disk-parametre, LAN-selftest og menustatus).
; ============================================================================
SEGMENT RAM_0000 AT 0000h

ORG 005Dh
var_hw_net_present:          DB   0                           ; [005Dh] Hardware-flag: FFh = 82586 LAN-controller tilstede (NET)
var_hw_isbx_present:         DB   0                           ; [005Eh] Hardware-flag: FFh = iSBX-controller tilstede
var_hw_dpa_present:          DB   0                           ; [005Fh] Hardware-flag: FFh = DPA-adapter tilstede (FDC + ekstern Centronics)
ORG 0062h
var_floppy_motor_timer:      DB   0                           ; [0062h] Diskette motor-timeout / status
var_floppy_target_drive:     DB   0                           ; [0063h] Valgt diskettedrev / drevtaeller (0=A, 1=B, ...)
ORG 0065h
var_kbd_selftest_result:     DB   0                           ; [0065h] Tastatur selftest-svar (AAh = intet svar; fra ISR ved scancode >= F5h)
var_kbd_ext_scancode:        DB   0                           ; [0066h] Tastatur udvidet statuskode (fra ISR ved scancode E4h..F4h)
var_boot_drive_preselect:    DB   0                           ; [0067h] Forvalgt bootdrev fra tastatur under countdown
ORG 006Ah
var_floppy_drive_type:       DB   0                           ; [006Ah] Beregnet DPB: logiske sektorer pr. spor (lav byte)
var_floppy_sector_num:       DW   0                           ; [006Bh] Beregnet DPB: fysisk sektorstoerrelse i bytes (128 << PSH)
var_floppy_buffer_ptr:       DW   0                           ; [006Dh] Beregnet DPB: bytes pr. spor (SPT * fysisk sektorstoerrelse)
var_floppy_head_num:         DW   0                           ; [006Fh] Beregnet DPB: antal directory-poster (DRM + 1)
var_floppy_media_density:    DW   0                           ; [0071h] Beregnet DPB: antal fysiske directory-sektorer
var_floppy_track_num:        DW   0                           ; [0073h] Beregnet DPB: directory-stoerrelse i bytes ((DRM + 1) * 32)
var_floppy_last_seek:        DW   0                           ; [0075h] Diskette arbejdsfelt (0075h)
ORG 0079h
var_floppy_bytes_per_sec:    DB   0                           ; [0079h] Beregnet DPB: reserverede system-spor (OFF)
var_floppy_sectors_per_trk:  DW   0                           ; [007Ah] Beregnet DPB: allokerings-blokstoerrelse i bytes (128 << BSH)
var_floppy_gap_length:       DW   0                           ; [007Ch] Diskette arbejdsfelt (007Ch)
var_floppy_data_length:      DW   0                           ; [007Eh] Beregnet DPB: fysiske sektorer pr. allokeringsblok
; Dual-use 0080h-00AAh: Boot PROM bruger 0080h som arbejdsord under FDC-boot.
; CCPM installerer ved boot-tid INT 20H-27H (8259A IR0-IR7: Floppy, Kbd, DPC,
; RTC, CRT 82730, LAN, Parallel, ubrugt) samt INT 28H (XIOS), INT 29H (Net) og
; INT 30H (IMC) i 0000:0080h-00AAh (kilde: Piccoline/Partner Prog. Guide App. C).
var_nvram_boot_default:      DW   0                           ; [0080h] Boot PROM arbejdsord / CCPM INT 20H IP (Floppy IR0)
ORG 0120h
var_selftest_error_flags:    DB   0                           ; [0120h] Diagnostisk fejlstatus (00h = alt OK, ellers fejlkode)
var_selftest_error_subcode:  DB   0                           ; [0121h] Detaljeret fejlkode / forventet vaerdi for hardwaretest
ORG 0123h
var_selftest_error_count:    DW   0                           ; [0123h] Fejldata / modtaget vaerdi under selftest
var_selftest_failing_dev:    DB   0                           ; [0125h] Fejladresse / enheds-ID under selftest
ORG 0127h
var_selftest_loop_count:     DW   0                           ; [0127h] Fejlet RAM-segment ved POST hukommelsestest
ORG 012Dh
var_boot_status_flags:       DW   0                           ; [012Dh] Boot-status & warm-boot flag word (bit 9=skip memtest, bit 11=fortsaet)
var_kbd_ctrl_alt_state:      DB   0                           ; [012Fh] Tastatur modifier status (Ctrl + Alt detektering)
var_kbd_shift_state:         DB   0                           ; [0130h] Selftest / tastatur tilstand
ORG 0132h
var_kbd_key_ready:           DB   0                           ; [0132h] Tastatur event-flag (FFh = tastetryk klar i buffer)
var_kbd_ascii_char:          DB   0                           ; [0133h] Modtaget ASCII-tegn fra tastaturet
var_kbd_raw_scancode:        DB   0                           ; [0134h] Raa scancode fra tastatur-controller
var_timer0_tick_count:       DW   0                           ; [0135h] Timer / 82730 frame-tick taeller
ORG 0139h
var_boot_countdown_sec:      DB   0                           ; [0139h] Afbrydelses-/selftest statusflag
ORG 0400h
var_dram_refresh_test_buffer: TIMES 8192 DB 0                 ; [0400h] DRAM refresh test buffer (0400h - 23FFh, 8 KB)
ORG 6476h
var_lan_test_scb_status:     DW   0                           ; [6476h] 82586 LAN selftest SCB-status (gemt af isr_lan_selftest)
var_lan_test_irq_flag:       DB   0                           ; [6478h] 82586 LAN selftest IRQ-flag (01h=afventer, 00h=modtaget)
ORG 6488h
var_menu_cursor_pos:         DW   0                           ; [6488h] Aktuel markoerposition i netvaerks-/RTC-konfigurationsmenu
var_cfg_menu_state:          DB   0                           ; [648Ah] Konfigurationsmenu tilstand/afslutningsflag
var_menu_field_idx:          DB   0                           ; [648Bh] Aktuelt feltindeks i konfigurationsmenu (cfg_field_byte_dec)
var_cfg_menu_mode:           DB   0                           ; [648Ch] Konfigurationsmenu-type (00h = Net 354Bh, 01h = RTC ur/dato 2F8Dh)

; ============================================================================
; BOOTLOADER, FDC & 82586 LAN WORK SEGMENT (Segment 3600h = LAN_BUFFER_SEGMENT)
; Sat i DS af bootloader_main_entry (FB84:2700h) og af FDC-selftest (FB84:1F99h).
; ============================================================================
SEGMENT WORK_3600 AT LAN_BUFFER_SEGMENT

ORG 0000h
var_fdc_req_track:           DB   0                           ; [0000h] FDC CHS-request: spor/cylinder (0..79)
var_fdc_req_head:            DB   0                           ; [0001h] FDC CHS-request: hoved/side (0 eller 1)
var_fdc_req_sector:          DB   0                           ; [0002h] FDC CHS-request: sektornummer (1..)
var_dma0_channel_id:         DB   0                           ; [0003h] FDC/DMA kanal-ID / arbejdsbyte
var_dma0_byte_count:         DW   0                           ; [0004h] DMA overfoersels-akkumulator / adresse
var_dma0_mode_flags:         DB   0                           ; [0006h] DMA mode kontrolflag
var_dma0_reg_dest_hi:        DW   0                           ; [0007h] Cached I/O port: FFC6h (DMA 0 Dest Hi)
var_dma0_reg_dest_lo:        DW   0                           ; [0009h] Cached I/O port: FFC4h (DMA 0 Dest Lo)
var_dma0_reg_src_hi:         DW   0                           ; [000Bh] Cached I/O port: FFC2h (DMA 0 Src Hi)
var_dma0_reg_src_lo:         DW   0                           ; [000Dh] Cached I/O port: FFC0h (DMA 0 Src Lo)
var_dma0_reg_count:          DW   0                           ; [000Fh] Cached I/O port: FFC8h (DMA 0 Transfer Count)
var_dma0_reg_control:        DW   0                           ; [0011h] Cached I/O port: FFCAh (DMA 0 Control Word)
ORG 0014h
var_boot_status:             DB   0                           ; [0014h] Resultat af boot-indlaesning (FFh = gyldig OS-entry klar)
var_boot_drive_table:        TIMES 4 DB 0                     ; [0015h] Drev-tabel / status (4 bytes, 0015h-0018h)
var_boot_device_char:        DB   0                           ; [0019h] Valgt boot-enhed / FDC drevindeks (0=A, 1=B, ...)
var_boot_entry_addr:         DD   0                           ; [001Ah] 32-bit far pointer (IP, CS) til indlaest OS-entry
ORG 00C7h
; Diskette bootsektor DPB + OS-bootheader (indlaest til 3600:0000h ved sektor 1)
var_boot_dpb_spt:            DW   0                           ; [00C7h] Bootsektor DPB: SPT (logiske sektorer pr. spor)
var_boot_dpb_bsh:            DB   0                           ; [00C9h] Bootsektor DPB: BSH (allokerings-block shift)
ORG 00CBh
var_boot_dpb_off:            DB   0                           ; [00CBh] Bootsektor DPB: OFF (reserverede systemspor)
ORG 00CEh
var_boot_dpb_drm:            DW   0                           ; [00CEh] Bootsektor DPB: DRM (max directory-indgange - 1)
ORG 00D4h
var_boot_hdr_param_d4:       DW   0                           ; [00D4h] Bootsektor parameterord (+D4h)
var_boot_dpb_psh:            DB   0                           ; [00D6h] Bootsektor DPB: PSH (physical sector shift: 128 << PSH)
ORG 00D9h
var_boot_os_load_seg:        DW   0                           ; [00D9h] Bootsektor header: OS load-segment / CS
var_boot_os_load_size:       DW   0                           ; [00DBh] Bootsektor header: OS load-stoerrelse / offset
var_boot_os_entry_ip:        DW   0                           ; [00DDh] Bootsektor header: OS start-IP
ORG 00E0h
; Intel 82586 Ethernet LAN SCB, ISCP og Command Block i 3600:00E0h..0103h
var_lan_scb_status_w:        DW   0                           ; [00E0h] 82586 SCB Status Word
var_lan_scb_cmd_w:           DW   0                           ; [00E2h] 82586 SCB Command Word (skrevet foer CA-puls paa port 0100h)
var_lan_scb_cbl_off:         DW   0                           ; [00E4h] 82586 SCB CBL Offset (Command Block List)
var_lan_scb_rfa_off:         DW   0                           ; [00E6h] 82586 SCB RFA Offset (Receive Frame Area)
var_lan_scb_crc_errs:        DW   0                           ; [00E8h] 82586 SCB CRC error counter
var_lan_scb_aln_errs:        DW   0                           ; [00EAh] 82586 SCB Alignment error counter
var_lan_scb_rsc_errs:        DW   0                           ; [00ECh] 82586 SCB Resource error counter
var_lan_scb_ovrn_errs:       DW   0                           ; [00EEh] 82586 SCB Overrun error counter
var_lan_iscp_busy:           DW   0                           ; [00F0h] 82586 ISCP / RFD kontrolord 0
var_lan_iscp_scb_off:        DW   0                           ; [00F2h] 82586 ISCP / RFD kontrolord 1
var_lan_iscp_base_lo:        DW   0                           ; [00F4h] 82586 ISCP base lo
var_lan_iscp_base_hi:        DW   0                           ; [00F6h] 82586 ISCP base hi
ORG 00FEh
var_lan_cb_status_w:         DW   0                           ; [00FEh] 82586 Command Block Status Word
var_lan_cb_cmd_w:            DW   0                           ; [0100h] 82586 Command Block Command Word
var_lan_cb_link_off:         DW   0                           ; [0102h] 82586 Command Block Link Offset
ORG 4B1Eh
; LAN / NDOS netboot protokoltilstand og datablokke (3600:4B1Eh..4BB6h)
var_lan_station_id:          DW   0                           ; [4B1Eh] LAN lokal station / buffer-felt
var_lan_server_id:           DB   0                           ; [4B20h] LAN boot-server / modtage-felt
var_lan_client_ip_lo:        DW   0                           ; [4B21h] LAN adresse/pointer lav
var_lan_client_ip_hi:        DW   0                           ; [4B23h] LAN adresse/pointer hoej
var_lan_subnet_mask:         DW   0                           ; [4B25h] LAN RX-segment (ES)
var_lan_gateway_id:          DW   0                           ; [4B27h] LAN RX-offset (DI)
var_lan_retry_limit:         DW   0                           ; [4B29h] LAN retry-/timeout-felt
var_lan_packet_len:          DW   0                           ; [4B2Bh] LAN pakkelaengde / status
var_lan_rx_status:           DW   0                           ; [4B2Dh] LAN modtage-statusflag (FFh = afventer, 00h = klar)
ORG 4B34h
var_lan_tx_timeout:          DB   0                           ; [4B34h] LAN sende-timeout taeller
var_lan_protocol_type:       DB   0                           ; [4B35h] LAN protokoltype
var_lan_buffer_offset:       DB   0                           ; [4B36h] LAN buffer-felt
var_lan_command_code:        DB   0                           ; [4B37h] LAN kommando / NDOS kode
var_lan_sub_command:         DB   0                           ; [4B38h] LAN underkommando
ORG 4B41h
var_lan_window_size:         DB   0                           ; [4B41h] LAN vinduesstoerrelse
var_lan_ack_expected:        DB   0                           ; [4B42h] LAN forventet kvittering
var_lan_last_ack:            DB   0                           ; [4B43h] LAN sidst modtagne kvittering
var_lan_sequence_num:        DB   0                           ; [4B44h] LAN pakkesekvensnummer
var_lan_tx_packets:          DB   0                           ; [4B45h] LAN sendte pakker taeller
var_lan_rx_packets:          DB   0                           ; [4B46h] LAN modtagne pakker taeller
ORG 4B49h
var_lan_collision_count:     DB   0                           ; [4B49h] LAN fejl-/kollisionstaeller
ORG 4B50h
var_lan_multicast_flag:      DB   0                           ; [4B50h] LAN flag
ORG 4B75h
var_lan_scb_status:          DW   0                           ; [4B75h] LAN statusord
var_lan_scb_command:         DB   0                           ; [4B77h] LAN kommandobyte
var_lan_timeout_counter:     DB   0                           ; [4B78h] LAN timeout-taeller
var_lan_boot_entry:          DW   0                           ; [4B79h] LAN boot-entry felt
var_lan_dma_channel:         DW   0                           ; [4B7Bh] LAN arbejdsord (4B7Bh)
var_lan_irq_vector:          DW   0                           ; [4B7Dh] LAN arbejdsord (4B7Dh)
var_lan_tx_buffer_ptr:       DW   0                           ; [4B7Fh] LAN bufferpointer A
var_lan_rx_buffer_ptr:       DW   0                           ; [4B81h] LAN bufferpointer B
ORG 4B91h
var_lan_frame_error_count:   DB   0                           ; [4B91h] LAN rammefejl-taeller
var_lan_activity_flag:       DB   0                           ; [4B92h] LAN aktivitetsflag
var_lan_link_status:         DB   0                           ; [4B93h] LAN link-/tilstandsflag
var_lan_last_error:          DB   0                           ; [4B94h] LAN seneste fejlkode
var_lan_connection_state:    DB   0                           ; [4B95h] LAN forbindelsestilstand
var_lan_remote_port:         DB   0                           ; [4B96h] LAN fjernport / indeks
ORG 4B9Dh
var_lan_local_port:          DB   0                           ; [4B9Dh] LAN lokal port / indeks
ORG 4B9Fh
var_lan_rx_ready_flag:       DB   0                           ; [4B9Fh] LAN pakke klar flag
var_lan_rx_retries:          DW   0                           ; [4BA0h] Arbejdsord (4BA0h)
var_lan_transfer_len:        DW   0                           ; [4BA2h] Overfoerselslaengde / buffer (4BA2h)
ORG 4BB0h
var_lan_block_index:         DB   0                           ; [4BB0h] Blokindeks (4BB0h)
var_lan_file_eof_flag:       DW   0                           ; [4BB1h] EOF / statusord (4BB1h)
var_lan_data_byte_count:     DW   0                           ; [4BB3h] Databyte-taeller (4BB3h)
var_lan_buf_pointer:         DW   0                           ; [4BB5h] Aktiv bufferpointer (4BB5h)

; ============================================================================
; I/O PORT EQUATES & HARDWARE REGISTERS
; ============================================================================
io_pic_icw1                EQU  0000h    ; 8259A PIC ICW1 (Base port 00h)
io_pic_icw2_ocw            EQU  0002h    ; 8259A PIC ICW2/OCW (Base vector 20h)
io_kbd_data                EQU  0020h    ; Keyboard Data / Status register
io_sn76494_sound           EQU  0056h    ; SN76494 Sound Generator (Volume / Frequency)
io_rtc_data                EQU  005Ah    ; MM58167 RTC Data register
io_rtc_addr                EQU  005Ch    ; MM58167 RTC Address / Control register
io_i82730_ca               EQU  0060h    ; 82730 Channel Attention (CA) trigger
io_ppi_porta               EQU  0070h    ; 8255 PPI Port A (Memory size, Cassette, iSBX)
io_ppi_portb               EQU  0072h    ; 8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1)
io_ppi_portc               EQU  0074h    ; 8255 PPI Port C (Kbd enable, Gfx mode, NVRAM bank)
io_ppi_ctrl                EQU  0076h    ; 8255 PPI Control word (Mode setup)
io_nvram_base              EQU  0080h    ; NVRAM start (128 bytes bank-switched, 80h-FFh)
io_lan_ca_pulse            EQU  0100h    ; Intel 82586 Ethernet Channel Attention / Trigger pulse
io_palette_base            EQU  0180h    ; Palette RAM base (180h - 19Fh)
io_i82730_reset            EQU  0230h    ; Intel 82730 CRT Text Coprocessor Reset (IRST)
io_i82730_ca_pulse         EQU  0240h    ; Intel 82730 Channel Attention (CA pulse)
io_centronics_data         EQU  0250h    ; Centronics Printer Data register
io_centronics_ctrl         EQU  0260h    ; Centronics Printer Control register
io_wd2797_status_cmd       EQU  0280h    ; WD2797 FDC Status / Command register
io_wd2797_track            EQU  0282h    ; WD2797 FDC Track register
io_wd2797_sector           EQU  0284h    ; WD2797 FDC Sector register
io_wd2797_data             EQU  0286h    ; WD2797 FDC Data register
io_floppy_ctrl             EQU  0288h    ; Floppy Control register (Motor 0/1, Drive sel, DDEN)
io_floppy_test_ctrl        EQU  028Ah    ; WD2797 Floppy Test / Motor control register
io_floppy_ext              EQU  028Ch    ; Floppy Extended register
io_floppy_reserve_ack      EQU  028Eh    ; Floppy Reserve / Acknowledge register
io_floppy_release          EQU  0290h    ; Floppy Release register
io_floppy_status_aux       EQU  0292h    ; Floppy Auxiliary Status register
io_floppy_param            EQU  0294h    ; Floppy Parameter register
io_isbx0_data              EQU  0300h    ; iSBX Multimodule Slot 0 Data (8274 / 8251 serial)
io_isbx0_ctrl              EQU  0302h    ; iSBX Multimodule Slot 0 Control / Status
io_isbx1_data              EQU  0314h    ; iSBX Multimodule Slot 1 Data
io_isbx1_ctrl              EQU  0316h    ; iSBX Multimodule Slot 1 Control / Status
io_i186_eoi                EQU  0FF22h    ; 80186 INTC End-Of-Interrupt (EOI) register
io_i186_int_mask           EQU  0FF28h    ; 80186 INTC Interrupt Mask register
io_i186_int_in_service     EQU  0FF2Ch    ; 80186 INTC In-Service register
io_i186_timer_int_ctrl     EQU  0FF30h    ; 80186 INTC Timer Interrupt Control register
io_i186_dma0_int_ctrl      EQU  0FF32h    ; 80186 INTC DMA 0 Interrupt Control register
io_i186_dma1_int_ctrl      EQU  0FF34h    ; 80186 INTC DMA 1 Interrupt Control register
io_i186_int1_ctrl          EQU  0FF38h    ; 80186 INTC INT 1 Control register
io_i186_int2_ctrl          EQU  0FF3Ah    ; 80186 INTC INT 2 Control register
io_i186_int_poll           EQU  0FF3Eh    ; 80186 INTC Interrupt Poll register
io_i186_timer0_count       EQU  0FF50h    ; 80186 Timer 0 Count register (T0CNT)
io_i186_timer0_max_a       EQU  0FF52h    ; 80186 Timer 0 Max Count A register (T0CMPA)
io_i186_timer0_max_b       EQU  0FF54h    ; 80186 Timer 0 Max Count B register (T0CMPB)
io_i186_timer0_ctrl        EQU  0FF56h    ; 80186 Timer 0 Mode / Control register (T0CON)
io_i186_timer1_count       EQU  0FF58h    ; 80186 Timer 1 Count register (T1CNT)
io_i186_timer1_max_a       EQU  0FF5Ah    ; 80186 Timer 1 Max Count A register (T1CMPA)
io_i186_timer1_max_b       EQU  0FF5Ch    ; 80186 Timer 1 Max Count B register (T1CMPB)
io_i186_timer1_ctrl        EQU  0FF5Eh    ; 80186 Timer 1 Mode / Control register (T1CON)
io_i186_timer2_count       EQU  0FF60h    ; 80186 Timer 2 Count register (T2CNT)
io_i186_timer2_max_a       EQU  0FF62h    ; 80186 Timer 2 Max Count A register (T2CMPA)
io_i186_timer2_ctrl        EQU  0FF66h    ; 80186 Timer 2 Mode / Control register (T2CON)
io_i186_umcs               EQU  0FFA0h    ; 80186 UMCS (Upper Memory Chip Select: Boot ROM 32KB)
io_i186_pacs               EQU  0FFA2h    ; 80186 PACS (Peripheral Chip Select: Base 0000h)
io_i186_lmcs               EQU  0FFA4h    ; 80186 LMCS (Lower Memory Chip Select: Base RAM)
io_i186_mpcs               EQU  0FFA6h    ; 80186 MPCS (Mid-Range Memory / Peripheral Chip Select)
io_i186_mmcs               EQU  0FFA8h    ; 80186 MMCS (Mid-Range Memory Chip Select: CRT-RAM D0000h)
io_i186_dma0_src_lo        EQU  0FFC0h    ; 80186 DMA 0 Lower Source Address
io_i186_dma0_src_hi        EQU  0FFC2h    ; 80186 DMA 0 Upper Source Address
io_i186_dma0_dst_lo        EQU  0FFC4h    ; 80186 DMA 0 Lower Destination Address
io_i186_dma0_dst_hi        EQU  0FFC6h    ; 80186 DMA 0 Upper Destination Address
io_i186_dma0_count         EQU  0FFC8h    ; 80186 DMA 0 Transfer Count
io_i186_dma0_ctrl          EQU  0FFCAh    ; 80186 DMA 0 Control register
io_i186_dma1_src_lo        EQU  0FFD0h    ; 80186 DMA 1 Lower Source Address
io_i186_dma1_src_hi        EQU  0FFD2h    ; 80186 DMA 1 Upper Source Address
io_i186_dma1_dst_lo        EQU  0FFD4h    ; 80186 DMA 1 Lower Destination Address
io_i186_dma1_dst_hi        EQU  0FFD6h    ; 80186 DMA 1 Upper Destination Address
io_i186_dma1_count         EQU  0FFD8h    ; 80186 DMA 1 Transfer Count
io_i186_dma1_ctrl          EQU  0FFDAh    ; 80186 DMA 1 Control register
io_i186_pcb_reloc          EQU  0FFFEh    ; 80186 PCB Relocation Register

; Skaermplade-cursorpositioner (set_cursor_pos AX: AH=raekke, AL=kolonne)
CURSOR_ROW48_COL01      EQU  3001h    ; set_cursor_pos: raekke 48, kolonne 1
CURSOR_ROW48_COL02      EQU  3002h    ; set_cursor_pos: raekke 48, kolonne 2
CURSOR_ROW48_COL04      EQU  3004h    ; set_cursor_pos: raekke 48, kolonne 4
CURSOR_ROW48_COL39      EQU  3039h    ; set_cursor_pos: raekke 48, kolonne 57
; VRAM-offsets inden for segment LAN_BUFFER_ALT_SEGMENT (3000h)
VRAM_PLANE0_ROW0        EQU  30A4h    ; 82730 display plane 0, raekke 0 offset
VRAM_PLANE0_ROW1        EQU  3144h    ; 82730 display plane 0, raekke 1 offset
; Hardwarekonst.
TIMER_10MS_COUNT        EQU  2710h    ; Timer-sammenligner 10 ms (10000 decimal)
RAM_DMA_TEST_ADDR       EQU  2400h    ; DMA-testbuffer i RAM (0000:2400h)
; Skaermplade-cursorpositioner (set_cursor_pos AX: AH=raekke, AL=kolonne)
CURSOR_ROW48_COL01      EQU  3001h    ; set_cursor_pos: raekke 48, kolonne 1
CURSOR_ROW48_COL02      EQU  3002h    ; set_cursor_pos: raekke 48, kolonne 2
CURSOR_ROW48_COL04      EQU  3004h    ; set_cursor_pos: raekke 48, kolonne 4
CURSOR_ROW48_COL39      EQU  3039h    ; set_cursor_pos: raekke 48, kolonne 57
; VRAM-offsets inden for segment LAN_BUFFER_ALT_SEGMENT (3000h)
VRAM_PLANE0_ROW0        EQU  30A4h    ; 82730 display plane 0, raekke 0 offset
VRAM_PLANE0_ROW1        EQU  3144h    ; 82730 display plane 0, raekke 1 offset
; Hardwarekonst.
TIMER_10MS_COUNT        EQU  2710h    ; Timer-sammenligner 10 ms (10000 decimal)
RAM_DMA_TEST_ADDR       EQU  2400h    ; DMA-testbuffer i RAM (0000:2400h)
SEGMENT CODE_FB84 AT CODE_SEGMENT_BASE
ORG 0000h

rom_segment_base:
    DW  ROM_DATA_SEGMENT       ; [CS:0000] = Base segment for ROM data (F800h)
ram_segment_base:
    DW  0000h                  ; [CS:0002] = Base segment for RAM (0000h)

; ----------------------------------------------------------------------------
; cold_boot_entry (ROM: 3844h, FB84:0004h)
; Koldstart (Power-On Reset):
; Initialiserer 8255 PPI og dæmper de 4 lydkanaler på SN76494 lydgeneratoren.
; SN76494 har ingen hardware-reset og starter i tilfældig tilstand ved power-on.
; Uden øjeblikkelig dæmpning vil chippen støje eller hyle med udefinerede toner.
; Da CPU-stacken (SS:SP) endnu ikke er oprettet, bruges DI som link-register for retur.
; ----------------------------------------------------------------------------
cold_boot_entry:
    MOV     DX, io_ppi_ctrl              ; 8255 PPI Control word (Mode setup) ; [0004: BA 76 00]
    MOV     AL, 92                       ; 8255 PPI Kontrolord: Mode 0, Port A/B input, Port C output (1001 0010b) ; [0007: B0 92]
    OUT     DX, AL                                           ; [0009: EE]
    MOV     DX, io_ppi_portc             ; 8255 PPI Port C (Kbd enable, Gfx mode, NVRAM bank) ; [000A: BA 74 00]
    MOV     AL, 08                       ; 8255 Port C: Sæt bit 3 (08h = NVRAM skrivebeskyttelse off) ; [000D: B0 08]
    OUT     DX, AL                                           ; [000F: EE]
    MOV     DX, io_ppi_ctrl              ; 8255 PPI Control word (Mode setup) ; [0010: BA 76 00]
    MOV     AL, 03                       ; 8255 BSR: Sæt Port C bit 1 (03h = Båndoptager motor off) ; [0013: B0 03]
    OUT     DX, AL                                           ; [0015: EE]
    MOV     AL, 00                       ; 8255 BSR: Nulstil Port C bit 0 (00h = Båndoptager interface disable) ; [0016: B0 00]
    OUT     DX, AL                                           ; [0018: EE]
    MOV     AL, 0D                       ; 8255 BSR: Sæt Port C bit 6 (0Dh = Skærm 15/22 kHz format kontrol) ; [0019: B0 0D]
    OUT     DX, AL                                           ; [001B: EE]
    MOV     AL, 0F                       ; 8255 BSR: Sæt Port C bit 7 (0Fh = Tastatur interface enable) ; [001C: B0 0F]
    OUT     DX, AL                                           ; [001E: EE]
    MOV     AL, 9F                       ; SN76494 Kanal 0 dæmpning (1001 1111b = kanal 0, max attenuation / mute) ; [001F: B0 9F]
    MOV     DI, mute_sound_channel_1                         ; [0021: BF 26 00]
    JMPS    mute_sn76494_channel                             ; [0024: EB 15]

mute_sound_channel_1:
    MOV     AL, BF                       ; SN76494 Kanal 1 dæmpning (1011 1111b = kanal 1, max attenuation / mute) ; [0026: B0 BF]
    MOV     DI, mute_sound_channel_2                         ; [0028: BF 2D 00]
    JMPS    mute_sn76494_channel                             ; [002B: EB 0E]

mute_sound_channel_2:
    MOV     AL, DF                       ; SN76494 Kanal 2 dæmpning (1101 1111b = kanal 2, max attenuation / mute) ; [002D: B0 DF]
    MOV     DI, mute_sound_channel_3                         ; [002F: BF 34 00]
    JMPS    mute_sn76494_channel                             ; [0032: EB 07]

mute_sound_channel_3:
    MOV     AL, FF                       ; SN76494 Kanal 3 dæmpning (1111 1111b = støjkanal, max attenuation / mute) ; [0034: B0 FF]
    MOV     DI, init_interrupt_controllers                   ; [0036: BF 5F 00]
    JMPS    mute_sn76494_channel                             ; [0039: EB 00]

; ----------------------------------------------------------------------------
; mute_sn76494_channel (ROM: 387Bh, FB84:003Bh)
; SN76494 Lydgenerator Mute / Write Helper:
; Skriver dæmpningsværdi i AL til port 0056h (SN76494) med indskudte delay-loops.
; SN76494 afspiller toner autonomt i hardwaren; programmeret musik og dynamiske lyde
; styres i baggrunden via timer-interrupts (f.eks. 80186 Timer 0/2 eller XIOS tick).
; Afslutter med JMP DI (coroutine-retur til kalderens registrerede returadresse).
; ----------------------------------------------------------------------------
mute_sn76494_channel:
    XCHG    AL, AH                                           ; [003B: 86 E0]
    IN      AL, io_sn76494_sound         ; SN76494 Sound Generator (Volume / Frequency) ; [003D: E4 56]
    MOV     CX, 001E                                         ; [003F: B9 1E 00]
    LOOP    $                            ; Busy-wait delay: 30 loops (180 CPU-cykler = 30.0 µs ved 6 MHz) ; [0042: E2 FE]
    MOV     AL, 00                       ; MM58167 RTC register-pointer 00h (Millisekunder / status) ; [0044: B0 00]
    OUT     io_rtc_addr, AL              ; MM58167 RTC Address / Control register ; [0046: E6 5C]
    MOV     CX, 001E                                         ; [0048: B9 1E 00]
    LOOP    $                            ; Busy-wait delay: 30 loops (180 CPU-cykler = 30.0 µs ved 6 MHz) ; [004B: E2 FE]
    XCHG    AL, AH                                           ; [004D: 86 E0]
    OUT     io_rtc_data, AL              ; MM58167 RTC Data register ; [004F: E6 5A]
    MOV     CX, 001E                                         ; [0051: B9 1E 00]
    LOOP    $                            ; Busy-wait delay: 30 loops (180 CPU-cykler = 30.0 µs ved 6 MHz) ; [0054: E2 FE]
    OUT     io_sn76494_sound, AL         ; SN76494 Sound Generator (Volume / Frequency) ; [0056: E6 56]
    MOV     CX, 001E                                         ; [0058: B9 1E 00]
    LOOP    $                            ; Busy-wait delay: 30 loops (180 CPU-cykler = 30.0 µs ved 6 MHz) ; [005B: E2 FE]
    JMP     DI                                               ; [005D: FF E7]

; ----------------------------------------------------------------------------
; init_interrupt_controllers (ROM: 389Fh, FB84:005Fh)
; Initialisering af afbrydelsescontrollere:
; Konfigurerer 80186 integrerede INTC (INT 1/2 kontrol, poll og maske)
; samt ekstern 8259A Master PIC (ICW1 = 19h, ICW2 = 20h base vektor).
; ----------------------------------------------------------------------------
init_interrupt_controllers:
    MOV     DX, io_i186_int1_ctrl        ; 80186 INTC INT 1 Control register ; [005F: BA 38 FF]
    MOV     AX, 003F                     ; 80186 INTC INT1 kontrol: Level-triggered, maskeret, prioritet 7 ; [0062: B8 3F 00]
    OUT     DX, AX                                           ; [0065: EF]
    MOV     DX, io_i186_int2_ctrl        ; 80186 INTC INT 2 Control register ; [0066: BA 3A FF]
    MOV     AX, 000F                     ; 80186 INTC INT2 kontrol: Maskeret, prioritet 7 ; [0069: B8 0F 00]
    OUT     DX, AX                                           ; [006C: EF]
    MOV     DX, io_i186_int_poll         ; 80186 INTC Interrupt Poll register ; [006D: BA 3E FF]
    OUT     DX, AX                                           ; [0070: EF]
    MOV     DX, io_i186_int_mask         ; 80186 INTC Interrupt Mask register ; [0071: BA 28 FF]
    MOV     AX, 00CD                     ; 80186 INTC Maskeregister: Maskér Timer, DMA 0/1, INT 2/3 (00CDh) ; [0074: B8 CD 00]
    OUT     DX, AX                                           ; [0077: EF]
    MOV     AL, 19                       ; 8259A ICW1: Edge-triggered, interval 8, cascade mode, ICW4 kræves (19h) ; [0078: B0 19]
    MOV     DX, io_pic_icw1              ; 8259A PIC ICW1 (Base port 00h) ; [007A: BA 00 00]
    OUT     DX, AL                                           ; [007D: EE]
    MOV     AL, 20                       ; 8259A ICW2: Base afbrydelsesvektor 20h for IR0-IR7 ; [007E: B0 20]
    MOV     DX, io_pic_icw2_ocw          ; 8259A PIC ICW2/OCW (Base vector 20h) ; [0080: BA 02 00]
    OUT     DX, AL                                           ; [0083: EE]

; ----------------------------------------------------------------------------
; init_pic_8259 (ROM: 38C4h, FB84:0084h)
; ----------------------------------------------------------------------------
init_pic_8259:
    MOV     AL, 00                       ; 8259A ICW3: Master uden slave-PICs på IR-indgange (00h) ; [0084: B0 00]
    OUT     DX, AL                                           ; [0086: EE]
    MOV     AL, 1D                       ; 8259A ICW4: 8086 mode, Special Fully Nested, Buffered Master (1Dh) ; [0087: B0 1D]
    OUT     DX, AL                                           ; [0089: EE]
    MOV     AL, ED                       ; 8259A OCW1: Maskér alle IRQs undtagen IR1 tastatur og IR4 CRT (EDh) ; [008A: B0 ED]
    OUT     DX, AL                                           ; [008C: EE]

; ----------------------------------------------------------------------------
; check_isbx_baud_rate_timer (ROM: 38CDh, FB84:008Dh)
; iSBX Slot 1 Baud-rate Generator Check:
; Læser 8255 PPI Port B bit 7. Hvis et iSBX multimodul er monteret (bit 7 = 0),
; konfigureres 8253 timeren på Slot 1 med divisor 32 for at levere baud-rate
; clock til den serielle kommunikationskanal.
; ----------------------------------------------------------------------------
check_isbx_baud_rate_timer:
    IN      AL, io_ppi_portb             ; 8255 Port B bit 7: Test for iSBX modul / remote debug (0 = tilstede); 8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1) ; [008D: E4 72]
    TEST    AL, 80                                           ; [008F: A8 80]
    JNZ     init_i186_timer0                                 ; [0091: 75 10]
    MOV     AL, B6                       ; iSBX Slot 1 8253: Counter 2, Mode 3 firkantbølge, LSB/MSB (B6h) ; [0093: B0 B6]
    MOV     DX, io_isbx1_ctrl            ; iSBX Multimodule Slot 1 Control / Status ; [0095: BA 16 03]
    OUT     DX, AL                                           ; [0098: EE]
    MOV     DX, io_isbx1_data            ; iSBX Multimodule Slot 1 Data ; [0099: BA 14 03]
    MOV     AX, 0020                     ; iSBX Slot 1 8253: Baud-rate divisor = 32 decimal (0020h) ; [009C: B8 20 00]
    OUT     DX, AL                                           ; [009F: EE]
    XCHG    AH, AL                                           ; [00A0: 86 C4]
    OUT     DX, AL                                           ; [00A2: EE]

; ----------------------------------------------------------------------------
; init_i186_timer0 (ROM: 38E3h, FB84:00A3h)
; ----------------------------------------------------------------------------
init_i186_timer0:
    MOV     DX, io_i186_timer1_count     ; 80186 Timer 1 Count register (T1CNT) ; [00A3: BA 58 FF]
    MOV     AX, 0000                     ; 80186 Timer 1 start-tæller T1CNT (0000h) ; [00A6: B8 00 00]
    OUT     DX, AX                                           ; [00A9: EF]
    ADD     DX, +02                                          ; [00AA: 83 C2 02]
    MOV     AX, 03E8                     ; 80186 Timer 1 komparator T1CMPA (1000 decimal ticks / 1 ms) ; [00AD: B8 E8 03]
    OUT     DX, AX                                           ; [00B0: EF]
    ADD     DX, +02                                          ; [00B1: 83 C2 02]
    OUT     DX, AX                                           ; [00B4: EF]
    ADD     DX, +02                                          ; [00B5: 83 C2 02]
    MOV     AX, C002                     ; 80186 Timer 1 kontrol T1CON: Enable, continuous run, intern prescaler (C002h) ; [00B8: B8 02 C0]
    OUT     DX, AX                                           ; [00BB: EF]

; ----------------------------------------------------------------------------
; check_isbx_module_present (ROM: 38FCh, FB84:00BCh)
; iSBX Multimodule Detektering og Initialisering:
; Læser 8255 PPI Port B bit 7. Hvis bit 7 = 0 (aktiv lav), er et iSBX serielt modul
; (f.eks. Intel iSBX 351) tilsluttet. Koden sender initialiseringssekvensen i ROM
; (isbx_uart_init_stream: FAh, 37h) til UART kontrolporten på iSBX Slot 0 (port 0302h)
; for at opsætte 8251A USART (8 databits, 2 stopbits, Tx/Rx enable).
; Hvis modulet ikke er monteret (bit 7 = 1), springes direkte til init_palette.
; ----------------------------------------------------------------------------
check_isbx_module_present:
    IN      AL, io_ppi_portb             ; 8255 Port B bit 7: Test for iSBX modul / remote debug (0 = tilstede); 8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1) ; [00BC: E4 72]
    TEST    AL, 80                                           ; [00BE: A8 80]
    JNZ     init_palette                                     ; [00C0: 75 17]
    MOV     AX, [CS:rom_segment_base]                        ; [00C2: 2E A1 00 00]
    MOV     ES, AX                                           ; [00C6: 8E C0]
    MOV     DI, isbx_uart_init_stream    ; isbx_uart_init_stream: 8251A UART init-sekvens i ROM (FAh, 37h, FFh) ; [00C8: BF 02 00]
    MOV     DX, io_isbx0_ctrl            ; iSBX Multimodule Slot 0 Control / Status ; [00CB: BA 02 03]
isbx_init_stream_loop:
    MOV     AL, BYTE [ES:DI]                                 ; [00CE: 26 8A 05]
    CMP     AL, FF                                           ; [00D1: 3C FF]
    JZ      init_palette                                     ; [00D3: 74 04]
    OUT     DX, AL                                           ; [00D5: EE]
    INC     DI                                               ; [00D6: 47]
    JMPS    isbx_init_stream_loop                            ; [00D7: EB F5]

; ----------------------------------------------------------------------------
; init_palette (ROM: 3919h, FB84:00D9h)
; ----------------------------------------------------------------------------
init_palette:
    MOV     BX, 0000                                         ; [00D9: BB 00 00]
    MOV     CX, 0010                                         ; [00DC: B9 10 00]
    MOV     AL, F0                       ; Palette RAM init-mønster (F0h / 0Fh invertering) ; [00DF: B0 F0]
init_palette_loop:
    MOV     DX, io_palette_base          ; Palette RAM base (180h - 19Fh) ; [00E1: BA 80 01]
    ADD     DX, BX                                           ; [00E4: 03 D3]
    OUT     DX, AL                                           ; [00E6: EE]
    NOT     AL                                               ; [00E7: F6 D0]
    INC     BX                                               ; [00E9: 43]
    INC     BX                                               ; [00EA: 43]
    LOOP    init_palette_loop                                ; [00EB: E2 F4]
    TEST    BP, 0200                                         ; [00ED: F7 C5 00 02]
    JNZ     post_send_selftest_banner                        ; [00F1: 75 17]
    MOV     AX, 0000                                         ; [00F3: B8 00 00]
    MOV     BX, AX                                           ; [00F6: 8B D8]
clear_bank_headers_loop:
    MOV     CX, 0008                                         ; [00F8: B9 08 00]
    MOV     ES, AX                                           ; [00FB: 8E C0]
clear_bank_header_word:
    MOV     WORD [ES:BX], AX                                 ; [00FD: 26 89 07]
    LOOP    clear_bank_header_word                           ; [0100: E2 FB]
    ADD     AX, 1000                                         ; [0102: 05 00 10]
    CMP     AX, 0000                                         ; [0105: 3D 00 00]
    JC      clear_bank_headers_loop                          ; [0108: 72 EE]
post_send_selftest_banner:
    MOV     AX, [CS:rom_segment_base]                        ; [010A: 2E A1 00 00]
    MOV     DS, AX                                           ; [010E: 8E D8]
    MOV     BX, str_piccoline_selftest_banner               ; [0110: BB 96 23]
    MOV     CX, FFFF                                         ; [0113: B9 FF FF]
    MOV     DI, test_prom_checksum                           ; [0116: BF D1 04]
    JMPN    serial_tx_banner_loop                            ; [0119: E9 00 00]

; ----------------------------------------------------------------------------
; serial_tx_banner_loop (ROM: 395Ch, FB84:011Ch)
; ----------------------------------------------------------------------------
serial_tx_banner_loop:
    IN      AL, io_ppi_portb             ; 8255 Port B bit 7: Send kun banner hvis iSBX modul er tilstede; 8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1) ; [011C: E4 72]
    TEST    AL, 80                                           ; [011E: A8 80]
    JNZ     serial_tx_banner_done                            ; [0120: 75 1B]
    MOV     DX, io_isbx0_ctrl            ; iSBX Multimodule Slot 0 Control / Status ; [0122: BA 02 03]
isbx_tx_poll_loop:
    IN      AL, DX                                           ; [0125: EC]
    TEST    AL, 80                                           ; [0126: A8 80]
    JZ      serial_tx_banner_done                            ; [0128: 74 13]
    AND     AL, 01                                           ; [012A: 24 01]
    CMP     AL, 01                                           ; [012C: 3C 01]
    JNZ     isbx_tx_poll_loop                                ; [012E: 75 F5]
    MOV     DX, io_isbx0_data            ; iSBX Multimodule Slot 0 Data (8274 / 8251 serial) ; [0130: BA 00 03]
    MOV     AL, BYTE [BX]                                    ; [0133: 8A 07]
    OUT     DX, AL                                           ; [0135: EE]
    CMP     AL, 0A                                           ; [0136: 3C 0A]
    JZ      serial_tx_banner_done                            ; [0138: 74 03]
    INC     BX                                               ; [013A: 43]
    LOOP    serial_tx_banner_loop                            ; [013B: E2 DF]
serial_tx_banner_done:
    JMP     DI                                               ; [013D: FF E7]

; ----------------------------------------------------------------------------
; serial_tx_hex_word (ROM: 397Fh, FB84:013Fh)
; Seriel Hex Word Transmit (iSBX Slot 0 Debug):
; Tester PPI Port B bit 7 (remote debug enable). Hvis aktiv, konverteres 16-bit
; ordet i CX til 4 ASCII hexcifre ('0'-'9', 'A'-'F') og sendes via iSBX serielporten.
; Afslutter med JMP DI for coroutine-retur.
; ----------------------------------------------------------------------------
serial_tx_hex_word:
    IN      AL, io_ppi_portb             ; 8255 Port B bit 7: Send kun diagnostik hvis iSBX modul er tilstede; 8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1) ; [013F: E4 72]
    TEST    AL, 80                                           ; [0141: A8 80]
    JNZ     serial_tx_hex_done                               ; [0143: 75 40]
    MOV     AH, 02                                           ; [0145: B4 02]
loc_0147:
    MOV     BH, 03                                           ; [0147: B7 03]
    MOV     BL, CH                                           ; [0149: 8A DD]
    ROL     CH, 1                                            ; [014B: D0 C5]
    ROL     CH, 1                                            ; [014D: D0 C5]
    ROL     CH, 1                                            ; [014F: D0 C5]
    ROL     CH, 1                                            ; [0151: D0 C5]
loc_0153:
    DEC     BH                                               ; [0153: FE CF]
    JZ      loc_017f                                         ; [0155: 74 28]
    AND     CH, 0F                                           ; [0157: 80 E5 0F]
    CMP     CH, 0A                                           ; [015A: 80 FD 0A]
    JNC     loc_0164                                         ; [015D: 73 05]
    ADD     CH, 30                                           ; [015F: 80 C5 30]
    JMPS    loc_0167                                         ; [0162: EB 03]

loc_0164:
    ADD     CH, 37                                           ; [0164: 80 C5 37]
loc_0167:
    MOV     DX, io_isbx0_ctrl            ; iSBX Multimodule Slot 0 Control / Status ; [0167: BA 02 03]
    IN      AL, DX                                           ; [016A: EC]
    TEST    AL, 80                                           ; [016B: A8 80]
    JZ      serial_tx_hex_done                               ; [016D: 74 16]
    AND     AL, 01                                           ; [016F: 24 01]
    CMP     AL, 01                                           ; [0171: 3C 01]
    JNZ     loc_0167                                         ; [0173: 75 F2]
    MOV     AL, CH                                           ; [0175: 8A C5]
    MOV     DX, io_isbx0_data            ; iSBX Multimodule Slot 0 Data (8274 / 8251 serial) ; [0177: BA 00 03]
    OUT     DX, AL                                           ; [017A: EE]
    MOV     CH, BL                                           ; [017B: 8A EB]
    JMPS    loc_0153                                         ; [017D: EB D4]

loc_017f:
    MOV     CH, CL                                           ; [017F: 8A E9]
    DEC     AH                                               ; [0181: FE CC]
    JNZ     loc_0147                                         ; [0183: 75 C2]
serial_tx_hex_done:
    JMP     DI                                               ; [0185: FF E7]

; ----------------------------------------------------------------------------
; char_out_helper (ROM: 39C7h, FB84:0187h)
; ----------------------------------------------------------------------------
char_out_helper:
    PUSH    AX                                               ; [0187: 50]
    PUSH    DX                                               ; [0188: 52]
    XCHG    AH, AL                                           ; [0189: 86 C4]
    IN      AL, io_ppi_portb             ; 8255 Port B bit 7: Send kun tegn hvis iSBX modul er tilstede; 8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1) ; [018B: E4 72]
    TEST    AL, 80                                           ; [018D: A8 80]
    JNZ     loc_01a5                                         ; [018F: 75 14]
loc_0191:
    MOV     DX, io_isbx0_ctrl            ; iSBX Multimodule Slot 0 Control / Status ; [0191: BA 02 03]
    IN      AL, DX                                           ; [0194: EC]
    TEST    AL, 80                                           ; [0195: A8 80]
    JZ      loc_01a5                                         ; [0197: 74 0C]
    AND     AL, 01                                           ; [0199: 24 01]
    CMP     AL, 01                                           ; [019B: 3C 01]
    JNZ     loc_0191                                         ; [019D: 75 F2]
    XCHG    AH, AL                                           ; [019F: 86 C4]
    MOV     DX, io_isbx0_data            ; iSBX Multimodule Slot 0 Data (8274 / 8251 serial) ; [01A1: BA 00 03]
    OUT     DX, AL                                           ; [01A4: EE]
loc_01a5:
    POP     DX                                               ; [01A5: 5A]
    POP     AX                                               ; [01A6: 58]
    RETN                                                     ; [01A7: C3]

; ----------------------------------------------------------------------------
; isbx_uart_read_char_upper (ROM: 39E8h, FB84:01A8h)
; Laeser 7-bit tegn fra iSBX Slot 0 UART og konverterer a-z til A-Z
; ----------------------------------------------------------------------------
isbx_uart_read_char_upper:
    PUSH    DX                                               ; [01A8: 52]
    MOV     DX, io_isbx0_ctrl            ; iSBX Multimodule Slot 0 Control / Status ; [01A9: BA 02 03]
loc_01ac:
    IN      AL, DX                                           ; [01AC: EC]
    TEST    AL, 02                                           ; [01AD: A8 02]
    JZ      loc_01ac                                         ; [01AF: 74 FB]
    MOV     DX, io_isbx0_data            ; iSBX Multimodule Slot 0 Data (8274 / 8251 serial) ; [01B1: BA 00 03]
    IN      AL, DX                                           ; [01B4: EC]
    AND     AL, 7F                                           ; [01B5: 24 7F]
    CMP     AL, 61                                           ; [01B7: 3C 61]
    JC      loc_01bd                                         ; [01B9: 72 02]
    SUB     AL, 20                                           ; [01BB: 2C 20]
loc_01bd:
    POP     DX                                               ; [01BD: 5A]
    RETN                                                     ; [01BE: C3]

; ----------------------------------------------------------------------------
; clear_screen_or_cursor (ROM: 39FFh, FB84:01BFh)
; ----------------------------------------------------------------------------
clear_screen_or_cursor:
    PUSH    AX                                               ; [01BF: 50]
    PUSH    BX                                               ; [01C0: 53]
    PUSH    DX                                               ; [01C1: 52]
    PUSH    ES                                               ; [01C2: 06]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [01C3: B8 00 30]
    MOV     ES, AX                                           ; [01C6: 8E C0]
    MOV     BX, 2000                                         ; [01C8: BB 00 20]
loc_01cb:
    MOV     AL, 01                                           ; [01CB: B0 01]
    LOCK XCHG BYTE [ES:BX], AL                               ; [01CD: F0 26 86 07]
    CMP     AL, 01                                           ; [01D1: 3C 01]
    JZ      loc_01cb                                         ; [01D3: 74 F6]
    INC     BX                                               ; [01D5: 43]
    MOV     BYTE [ES:BX], 01                                 ; [01D6: 26 C6 07 01]
    INC     BX                                               ; [01DA: 43]
    MOV     AL, 40                                           ; [01DB: B0 40]
    TEST    WORD [var_boot_status_flags], 2000 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [01DD: F7 06 2D 01 00 20]
    JZ      loc_01e7                                         ; [01E3: 74 02]
    MOV     AL, C0                       ; 80186 Timer kontrol nulstilling (C0h) ; [01E5: B0 C0]
loc_01e7:
    MOV     BYTE [ES:BX], AL                                 ; [01E7: 26 88 07]
    MOV     DX, io_i82730_ca_pulse       ; Intel 82730 Channel Attention (CA pulse) ; [01EA: BA 40 02]
    OUT     DX, AX                                           ; [01ED: EF]
    POP     ES                                               ; [01EE: 07]
    POP     DX                                               ; [01EF: 5A]
    POP     BX                                               ; [01F0: 5B]
    POP     AX                                               ; [01F1: 58]
    RETN                                                     ; [01F2: C3]

; ----------------------------------------------------------------------------
; console_scroll_up_one_row (ROM: 3A33h, FB84:01F3h)
; Scroller skaermbufferen 1 linje op naar markoeren naar bundlinjen
; ----------------------------------------------------------------------------
console_scroll_up_one_row:
    PUSH    AX                                               ; [01F3: 50]
    PUSH    CX                                               ; [01F4: 51]
    PUSH    SI                                               ; [01F5: 56]
    PUSH    DI                                               ; [01F6: 57]
    PUSH    ES                                               ; [01F7: 06]
    PUSH    DS                                               ; [01F8: 1E]
    PUSH    BP                                               ; [01F9: 55]
    MOV     AX, [CS:ram_segment_base]                        ; [01FA: 2E A1 02 00]
    MOV     DS, AX                                           ; [01FE: 8E D8]
    MOV     BP, 0137                                         ; [0200: BD 37 01]
    MOV     AX, WORD [DS:BP+00]                              ; [0203: 3E 8B 46 00]
    CMP     AH, 18                                           ; [0207: 80 FC 18]
    JNC     loc_0234                                         ; [020A: 73 28]
    CMP     AH, 17                                           ; [020C: 80 FC 17]
    JC      loc_025f                                         ; [020F: 72 4E]
    DEC     AH                                               ; [0211: FE CC]
    MOV     WORD [DS:BP+00], AX                              ; [0213: 3E 89 46 00]
    MOV     SI, VRAM_PLANE0_ROW1                                         ; [0217: BE 44 31]
    MOV     DI, VRAM_PLANE0_ROW0                                         ; [021A: BF A4 30]
    MOV     CX, 06DF                                         ; [021D: B9 DF 06]
    CLD                                                      ; [0220: FC]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [0221: B8 00 30]
    MOV     ES, AX                                           ; [0224: 8E C0]
    MOV     DS, AX                                           ; [0226: 8E D8]
    JMPS    loc_022a                                         ; [0228: EB 00]

loc_022a:
    REP MOVSW                                                ; [022A: F3 A5]
    MOV     AL, 20                                           ; [022C: B0 20]
    MOV     BYTE [ES:BX+04], AL                              ; [022E: 26 88 47 04]
    JMPS    loc_025f                                         ; [0232: EB 2B]

loc_0234:
    CMP     AH, 2F                                           ; [0234: 80 FC 2F]
    JC      loc_025f                                         ; [0237: 72 26]
    CMP     AH, 30                                           ; [0239: 80 FC 30]
    JNC     loc_025f                                         ; [023C: 73 21]
    DEC     AH                                               ; [023E: FE CC]
    MOV     WORD [DS:BP+00], AX                              ; [0240: 3E 89 46 00]
    MOV     SI, 4144                                         ; [0244: BE 44 41]
    MOV     DI, 40A4                                         ; [0247: BF A4 40]
    MOV     CX, 06DF                                         ; [024A: B9 DF 06]
    CLD                                                      ; [024D: FC]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [024E: B8 00 30]
    MOV     ES, AX                                           ; [0251: 8E C0]
    MOV     DS, AX                                           ; [0253: 8E D8]
    JMPS    loc_0257                                         ; [0255: EB 00]

loc_0257:
    REP MOVSW                                                ; [0257: F3 A5]
    MOV     AL, 20                                           ; [0259: B0 20]
    MOV     BYTE [ES:BX+04], AL                              ; [025B: 26 88 47 04]
loc_025f:
    POP     BP                                               ; [025F: 5D]
    POP     DS                                               ; [0260: 1F]
    POP     ES                                               ; [0261: 07]
    POP     DI                                               ; [0262: 5F]
    POP     SI                                               ; [0263: 5E]
    POP     CX                                               ; [0264: 59]
    POP     AX                                               ; [0265: 58]
    RETN                                                     ; [0266: C3]

; ----------------------------------------------------------------------------
; get_cursor_pos (ROM: 3AA7h, FB84:0267h)
; Returnerer aktuel markoerposition fra 0000:0137h i AX (AH=raekke, AL=kolonne)
; ----------------------------------------------------------------------------
get_cursor_pos:
    PUSH    DS                                               ; [0267: 1E]
    PUSH    BP                                               ; [0268: 55]
    MOV     AX, [CS:ram_segment_base]                        ; [0269: 2E A1 02 00]
    MOV     DS, AX                                           ; [026D: 8E D8]
    MOV     BP, 0137                                         ; [026F: BD 37 01]
    MOV     AX, WORD [DS:BP+00]                              ; [0272: 3E 8B 46 00]
    POP     BP                                               ; [0276: 5D]
    POP     DS                                               ; [0277: 1F]
    RETN                                                     ; [0278: C3]

; ----------------------------------------------------------------------------
; set_cursor_pos (ROM: 3AB9h, FB84:0279h)
; ----------------------------------------------------------------------------
set_cursor_pos:
    PUSH    BX                                               ; [0279: 53]
    PUSH    DS                                               ; [027A: 1E]
    PUSH    BP                                               ; [027B: 55]
loc_027c:
    CMP     AL, 50                                           ; [027C: 3C 50]
    JC      loc_0286                                         ; [027E: 72 06]
    SUB     AL, 50                                           ; [0280: 2C 50]
    INC     AH                                               ; [0282: FE C4]
    JMPS    loc_027c                                         ; [0284: EB F6]

loc_0286:
    MOV     BX, WORD [CS:ram_segment_base]                   ; [0286: 2E 8B 1E 02 00]
    MOV     DS, BX                                           ; [028B: 8E DB]
    MOV     BP, 0137                                         ; [028D: BD 37 01]
    MOV     WORD [DS:BP+00], AX                              ; [0290: 3E 89 46 00]
    POP     BP                                               ; [0294: 5D]
    POP     DS                                               ; [0295: 1F]
    POP     BX                                               ; [0296: 5B]
    RETN                                                     ; [0297: C3]

; ----------------------------------------------------------------------------
; conout_char (ROM: 3AD8h, FB84:0298h)
; ----------------------------------------------------------------------------
conout_char:
    PUSH    AX                                               ; [0298: 50]
    PUSH    BX                                               ; [0299: 53]
    PUSH    DX                                               ; [029A: 52]
    PUSH    DS                                               ; [029B: 1E]
    PUSH    ES                                               ; [029C: 06]
    PUSH    BP                                               ; [029D: 55]
    MOV     BX, WORD [CS:ram_segment_base]                   ; [029E: 2E 8B 1E 02 00]
    MOV     DS, BX                                           ; [02A3: 8E DB]
    MOV     BX, LAN_BUFFER_ALT_SEGMENT                       ; [02A5: BB 00 30]
    MOV     ES, BX                                           ; [02A8: 8E C3]
    MOV     BP, 0137                                         ; [02AA: BD 37 01]
    MOV     BX, LAN_BUFFER_ALT_SEGMENT                       ; [02AD: BB 00 30]
    MOV     DX, WORD [DS:BP+00]                              ; [02B0: 3E 8B 56 00]
    CMP     DH, 30                                           ; [02B4: 80 FE 30]
    JNZ     loc_02c0                                         ; [02B7: 75 07]
    MOV     BX, 5000                                         ; [02B9: BB 00 50]
    MOV     DH, 00                                           ; [02BC: B6 00]
    JMPS    loc_02cb                                         ; [02BE: EB 0B]

loc_02c0:
    CMP     DH, 18                                           ; [02C0: 80 FE 18]
    JC      loc_02cb                                         ; [02C3: 72 06]
    MOV     BX, 4000                                         ; [02C5: BB 00 40]
    SUB     DH, 18                                           ; [02C8: 80 EE 18]
loc_02cb:
    TEST    WORD [var_boot_status_flags], 0100 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [02CB: F7 06 2D 01 00 01]
    JNZ     loc_02e5                                         ; [02D1: 75 12]
    TEST    WORD [var_boot_status_flags], 8000 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [02D3: F7 06 2D 01 00 80]
    JNZ     loc_02e2                                         ; [02D9: 75 07]
    CMP     BYTE [var_selftest_error_flags], 00 ; Selftest error flags buffer ; [02DB: 80 3E 20 01 00]
    JZ      loc_02e5                                         ; [02E0: 74 03]
loc_02e2:
    CALL    char_out_helper                                  ; [02E2: E8 A2 FE]
loc_02e5:
    CMP     AL, 0A                                           ; [02E5: 3C 0A]
    JNZ     loc_02f5                                         ; [02E7: 75 0C]
    CALL    get_cursor_pos                                         ; [02E9: E8 7B FF]
    XOR     AL, AL                                           ; [02EC: 32 C0]
    INC     AH                                               ; [02EE: FE C4]
    CALL    set_cursor_pos                                   ; [02F0: E8 86 FF]
    JMPS    loc_033e                                         ; [02F3: EB 49]

loc_02f5:
    ADD     BL, DL                                           ; [02F5: 02 DA]
    ADD     BL, DL                                           ; [02F7: 02 DA]
loc_02f9:
    ADD     BX, 00A0                                         ; [02F9: 81 C3 A0 00]
    DEC     DH                                               ; [02FD: FE CE]
    CMP     DH, 00                                           ; [02FF: 80 FE 00]
    JGE     loc_02f9                                         ; [0302: 7D F5]
    SUB     BX, 00A0                                         ; [0304: 81 EB A0 00]
    MOV     AH, AL                                           ; [0308: 8A E0]
    CMP     AH, FF                                           ; [030A: 80 FC FF]
    JZ      loc_0330                                         ; [030D: 74 21]
    CMP     AH, 90                                           ; [030F: 80 FC 90]
    JZ      loc_0330                                         ; [0312: 74 1C]
    CMP     AH, 91                                           ; [0314: 80 FC 91]
    JZ      loc_0330                                         ; [0317: 74 17]
    CMP     AH, 92                                           ; [0319: 80 FC 92]
    JZ      loc_0330                                         ; [031C: 74 12]
    CMP     AH, 93                                           ; [031E: 80 FC 93]
    JZ      loc_0330                                         ; [0321: 74 0D]
    AND     AH, 7F                                           ; [0323: 80 E4 7F]
    CMP     AH, 61                                           ; [0326: 80 FC 61]
    JC      loc_0330                                         ; [0329: 72 05]
    SUB     AH, 20                                           ; [032B: 80 EC 20]
    MOV     AL, AH                                           ; [032E: 8A C4]
loc_0330:
    MOV     BYTE [ES:BX+04], AL                              ; [0330: 26 88 47 04]
    CALL    get_cursor_pos                                         ; [0334: E8 30 FF]
    INC     AX                                               ; [0337: 40]
    CALL    set_cursor_pos                                   ; [0338: E8 3E FF]
    CALL    console_scroll_up_one_row                                         ; [033B: E8 B5 FE]
loc_033e:
    POP     BP                                               ; [033E: 5D]
    POP     ES                                               ; [033F: 07]
    POP     DS                                               ; [0340: 1F]
    POP     DX                                               ; [0341: 5A]
    POP     BX                                               ; [0342: 5B]
    POP     AX                                               ; [0343: 58]
    RETN                                                     ; [0344: C3]

; ----------------------------------------------------------------------------
; conout_hex_word (ROM: 3B85h, FB84:0345h)
; ----------------------------------------------------------------------------
conout_hex_word:
    PUSH    AX                                               ; [0345: 50]
    PUSH    BX                                               ; [0346: 53]
    PUSH    CX                                               ; [0347: 51]
    MOV     CX, AX                                           ; [0348: 8B C8]
    MOV     AH, 02                                           ; [034A: B4 02]
loc_034c:
    MOV     BH, 03                                           ; [034C: B7 03]
    MOV     BL, CH                                           ; [034E: 8A DD]
    ROL     CH, 1                                            ; [0350: D0 C5]
    ROL     CH, 1                                            ; [0352: D0 C5]
    ROL     CH, 1                                            ; [0354: D0 C5]
    ROL     CH, 1                                            ; [0356: D0 C5]
loc_0358:
    DEC     BH                                               ; [0358: FE CF]
    JZ      loc_0375                                         ; [035A: 74 19]
    AND     CH, 0F                                           ; [035C: 80 E5 0F]
    CMP     CH, 0A                                           ; [035F: 80 FD 0A]
    JNC     loc_0369                                         ; [0362: 73 05]
    ADD     CH, 30                                           ; [0364: 80 C5 30]
    JMPS    loc_036c                                         ; [0367: EB 03]

loc_0369:
    ADD     CH, 37                                           ; [0369: 80 C5 37]
loc_036c:
    MOV     AL, CH                                           ; [036C: 8A C5]
    CALL    conout_char                                      ; [036E: E8 27 FF]
    MOV     CH, BL                                           ; [0371: 8A EB]
    JMPS    loc_0358                                         ; [0373: EB E3]

loc_0375:
    MOV     CH, CL                                           ; [0375: 8A E9]
    DEC     AH                                               ; [0377: FE CC]
    JNZ     loc_034c                                         ; [0379: 75 D1]
    POP     CX                                               ; [037B: 59]
    POP     BX                                               ; [037C: 5B]
    POP     AX                                               ; [037D: 58]
    RETN                                                     ; [037E: C3]

; ----------------------------------------------------------------------------
; decimal_divisor_table (ROM: 3BBFh, FB84:037Fh)
; 16-bit divisortabel for binær-til-decimal ASCII rutine (FB84:0393)
; ----------------------------------------------------------------------------
decimal_divisor_table:
    DW  02710h                       ; [037Fh] 10000 decimal
    DW  003E8h                       ; [0381h] 1000 decimal
    DW  00064h                       ; [0383h] 100 decimal
    DW  0000Ah                       ; [0385h] 10 decimal
    DW  00001h                       ; [0387h] 1 decimal
    ADD     BYTE [BX+SI], AL                                 ; [0389: 00 00]
; ----------------------------------------------------------------------------
; conout_dec_word (ROM: 3BCBh, FB84:038Bh)
; Udskriver 16-bit heltal i AX som 5-cifret decimaltal via decimal_divisor_table
; ----------------------------------------------------------------------------
conout_dec_word:
    PUSH    BX                                               ; [038B: 53]
    PUSH    DX                                               ; [038C: 52]
    PUSH    SI                                               ; [038D: 56]
    MOV     SI, 0000                                         ; [038E: BE 00 00]
loc_0391:
    SUB     DX, DX                                           ; [0391: 2B D2]
    IDIV    WORD [CS:SI+decimal_divisor_table]               ; [0393: 2E F7 BC 7F 03]
    MOV     BL, 30                                           ; [0398: B3 30]
    ADD     AL, BL                                           ; [039A: 02 C3]
    CALL    conout_char                                      ; [039C: E8 F9 FE]
    INC     SI                                               ; [039F: 46]
    INC     SI                                               ; [03A0: 46]
    MOV     AX, DX                                           ; [03A1: 8B C2]
    CMP     SI, +0A                                          ; [03A3: 83 FE 0A]
    JNZ     loc_0391                                         ; [03A6: 75 E9]
    POP     SI                                               ; [03A8: 5E]
    POP     DX                                               ; [03A9: 5A]
    POP     BX                                               ; [03AA: 5B]
    RETN                                                     ; [03AB: C3]

; ----------------------------------------------------------------------------
; print_string_es_ax (ROM: 3BECh, FB84:03ACh)
; ----------------------------------------------------------------------------
print_string_es_ax:
    PUSH    AX                                               ; [03AC: 50]
    PUSH    BX                                               ; [03AD: 53]
    PUSH    CX                                               ; [03AE: 51]
    PUSH    DS                                               ; [03AF: 1E]
    MOV     BX, AX                                           ; [03B0: 8B D8]
    MOV     AX, [CS:rom_segment_base]                        ; [03B2: 2E A1 00 00]
    MOV     DS, AX                                           ; [03B6: 8E D8]
loc_03b8:
    MOV     AL, BYTE [BX]                                    ; [03B8: 8A 07]
    CALL    conout_char                                      ; [03BA: E8 DB FE]
    CMP     AL, 0A                                           ; [03BD: 3C 0A]
    JZ      loc_03c4                                         ; [03BF: 74 03]
    INC     BX                                               ; [03C1: 43]
    LOOP    loc_03b8                                         ; [03C2: E2 F4]
loc_03c4:
    POP     DS                                               ; [03C4: 1F]
    POP     CX                                               ; [03C5: 59]
    POP     BX                                               ; [03C6: 5B]
    POP     AX                                               ; [03C7: 58]
    RETN                                                     ; [03C8: C3]

; ----------------------------------------------------------------------------
; wait_key_press (ROM: 3C09h, FB84:03C9h)
; ----------------------------------------------------------------------------
wait_key_press:
    MOV     AX, str_selftest_error_halt                                         ; [03C9: B8 BD 23]
    MOV     CX, FFFF                                         ; [03CC: B9 FF FF]
    CALL    print_string_es_ax                               ; [03CF: E8 DA FF]
    RETN                                                     ; [03D2: C3]

; ----------------------------------------------------------------------------
; read_key_poll (ROM: 3C13h, FB84:03D3h)
; ----------------------------------------------------------------------------
read_key_poll:
    PUSH    DS                                               ; [03D3: 1E]
    PUSH    ES                                               ; [03D4: 06]
    MOV     DS, WORD [CS:ram_segment_base]                   ; [03D5: 2E 8E 1E 02 00]
    MOV     ES, WORD [CS:rom_segment_base]                   ; [03DA: 2E 8E 06 00 00]
loc_03df:
    CMP     BYTE [var_kbd_key_ready], FF ; Keyboard event flag (FFh = key pressed) ; [03DF: 80 3E 32 01 FF]
    JZ      loc_03eb                                         ; [03E4: 74 05]
    STI                                                      ; [03E6: FB]
    HLT                                                      ; [03E7: F4]
    CLI                                                      ; [03E8: FA]
    JMPS    loc_03df                                         ; [03E9: EB F4]

loc_03eb:
    MOV     BYTE [var_kbd_key_ready], 00 ; Keyboard event flag (FFh = key pressed) ; [03EB: C6 06 32 01 00]
    MOV     AL, [var_kbd_ascii_char]     ; Keyboard ASCII char buffer ; [03F0: A0 33 01]
    POP     ES                                               ; [03F3: 07]
    POP     DS                                               ; [03F4: 1F]
    RETN                                                     ; [03F5: C3]

; ----------------------------------------------------------------------------
; check_hotkey_ctrl_alt_del (ROM: 3C36h, FB84:03F6h)
; ----------------------------------------------------------------------------
check_hotkey_ctrl_alt_del:
    CMP     AL, 0E                                           ; [03F6: 3C 0E]
    JNZ     loc_0407                                         ; [03F8: 75 0D]
    CMP     BYTE [var_kbd_ctrl_alt_state], 02 ; Keyboard modifier counter (Ctrl + Alt) ; [03FA: 80 3E 2F 01 02]
    JC      loc_0407                                         ; [03FF: 72 06]
    CALL    issue_82730_channel_attention                    ; [0401: E8 E1 06]
    JMPN    start_bootloader_sequence                        ; [0404: E9 21 09]

loc_0407:
    CMP     AL, 1D                                           ; [0407: 3C 1D]
    JNZ     loc_040f                                         ; [0409: 75 04]
    INC     BYTE [var_kbd_ctrl_alt_state] ; Keyboard modifier counter (Ctrl + Alt) ; [040B: FE 06 2F 01]
loc_040f:
    CMP     AL, 9D                                           ; [040F: 3C 9D]
    JNZ     loc_0417                                         ; [0411: 75 04]
    DEC     BYTE [var_kbd_ctrl_alt_state] ; Keyboard modifier counter (Ctrl + Alt) ; [0413: FE 0E 2F 01]
loc_0417:
    CMP     AL, 37                                           ; [0417: 3C 37]
    JNZ     loc_041f                                         ; [0419: 75 04]
    INC     BYTE [var_kbd_ctrl_alt_state] ; Keyboard modifier counter (Ctrl + Alt) ; [041B: FE 06 2F 01]
loc_041f:
    CMP     AL, B7                                           ; [041F: 3C B7]
    JNZ     loc_0427                                         ; [0421: 75 04]
    DEC     BYTE [var_kbd_ctrl_alt_state] ; Keyboard modifier counter (Ctrl + Alt) ; [0423: FE 0E 2F 01]
loc_0427:
    RETN                                                     ; [0427: C3]

; ----------------------------------------------------------------------------
; isr_keyboard_scancode (ROM: 3C68h, FB84:0428h)
; ----------------------------------------------------------------------------
isr_keyboard_scancode:
    PUSH    AX                                               ; [0428: 50]
    PUSH    BX                                               ; [0429: 53]
    PUSH    DX                                               ; [042A: 52]
    MOV     DX, io_kbd_data              ; Keyboard Data / Status register ; [042B: BA 20 00]
    IN      AL, DX                                           ; [042E: EC]
    MOV     [var_kbd_raw_scancode], AL   ; Keyboard raw scancode buffer ; [042F: A2 34 01]
    CALL    check_hotkey_ctrl_alt_del                        ; [0432: E8 C1 FF]
    CMP     AL, F5                                           ; [0435: 3C F5]
    JC      loc_0440                                         ; [0437: 72 07]
    NOT     AL                                               ; [0439: F6 D0]
    MOV     [var_kbd_selftest_result], AL  ; Tastatur selftest-svar (AAh = intet svar) ; [043B: A2 65 00]
    JMPS    loc_0447                                         ; [043E: EB 07]

loc_0440:
    CMP     AL, E4                                           ; [0440: 3C E4]
    JC      loc_044e                                         ; [0442: 72 0A]
    MOV     [var_kbd_ext_scancode], AL                         ; [0444: A2 66 00]
loc_0447:
    MOV     BYTE [var_kbd_key_ready], 00 ; Keyboard event flag (FFh = key pressed) ; [0447: C6 06 32 01 00]
    JMPS    loc_047c                                         ; [044C: EB 2E]

loc_044e:
    MOV     BX, table_keyboard_scancodes                    ; [044E: BB 62 21]
loc_0451:
    MOV     AH, BYTE [ES:BX]                                 ; [0451: 26 8A 27]
    CMP     AH, 00                                           ; [0454: 80 FC 00]
    JZ      loc_047c                                         ; [0457: 74 23]
    CMP     AL, AH                                           ; [0459: 3A C4]
    JZ      loc_0461                                         ; [045B: 74 04]
    INC     BX                                               ; [045D: 43]
    INC     BX                                               ; [045E: 43]
    JMPS    loc_0451                                         ; [045F: EB F0]

loc_0461:
    INC     BX                                               ; [0461: 43]
    MOV     AL, BYTE [ES:BX]                                 ; [0462: 26 8A 07]
    MOV     [var_kbd_ascii_char], AL     ; Keyboard ASCII char buffer ; [0465: A2 33 01]
    TEST    WORD [var_boot_status_flags], 2000 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [0468: F7 06 2D 01 00 20]
    JNZ     loc_0477                                         ; [046E: 75 07]
    CMP     AL, 20                                           ; [0470: 3C 20]
    JZ      loc_0477                                         ; [0472: 74 03]
    MOV     [var_boot_drive_preselect], AL ; Boot drive preselection buffer ('A', 'B', etc.) ; [0474: A2 67 00]
loc_0477:
    MOV     BYTE [var_kbd_key_ready], FF ; Keyboard event flag (FFh = key pressed) ; [0477: C6 06 32 01 FF]
loc_047c:
    CALL    issue_82730_channel_attention                    ; [047C: E8 66 06]
    POP     DX                                               ; [047F: 5A]
    POP     BX                                               ; [0480: 5B]
    POP     AX                                               ; [0481: 58]
    IRET                                                     ; [0482: CF]

isr_fdc_wd2797:
    PUSH    AX                                               ; [0483: 50]
    IN      AL, io_ppi_portb             ; 8255 Port B bit 7: Modtag seriel data fra iSBX modul som tastaturtegn; 8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1) ; [0484: E4 72]
    TEST    AL, 80                                           ; [0486: A8 80]
    JNZ     loc_0495                                         ; [0488: 75 0B]
    CALL    isbx_uart_read_char_upper                                         ; [048A: E8 1B FD]
    MOV     BYTE [var_kbd_key_ready], FF ; Keyboard event flag (FFh = key pressed) ; [048D: C6 06 32 01 FF]
    MOV     [var_kbd_ascii_char], AL     ; Keyboard ASCII char buffer ; [0492: A2 33 01]
loc_0495:
    CALL    issue_82730_channel_attention                    ; [0495: E8 4D 06]
    POP     AX                                               ; [0498: 58]
    IRET                                                     ; [0499: CF]

; ----------------------------------------------------------------------------
; beep_speaker_tone_ax (ROM: 3CDAh, FB84:049Ah)
; Genererer lydtone via 80186 Timer 1 med periode i AX
; ----------------------------------------------------------------------------
beep_speaker_tone_ax:
    PUSH    AX                                               ; [049A: 50]
    PUSH    DX                                               ; [049B: 52]
    PUSH    AX                                               ; [049C: 50]
    MOV     DX, io_i186_timer1_count     ; 80186 Timer 1 Count register (T1CNT) ; [049D: BA 58 FF]
    MOV     AX, 0000                     ; 80186 Timer 2 start-tæller T2CNT (0000h) ; [04A0: B8 00 00]
    OUT     DX, AX                                           ; [04A3: EF]
    ADD     DX, +02                                          ; [04A4: 83 C2 02]
    POP     AX                                               ; [04A7: 58]
    OUT     DX, AX                                           ; [04A8: EF]
    ADD     DX, +02                                          ; [04A9: 83 C2 02]
    OUT     DX, AX                                           ; [04AC: EF]
    ADD     DX, +02                                          ; [04AD: 83 C2 02]
    MOV     AX, C003                     ; 80186 Timer 2 kontrol T2CON: Enable, prescaled clock (C003h) ; [04B0: B8 03 C0]
    OUT     DX, AX                                           ; [04B3: EF]
    MOV     AX, TIMER_10MS_COUNT                                         ; [04B4: B8 10 27]
    CALL    busy_loop_delay_ax                               ; [04B7: E8 04 07]
    MOV     AX, C002                     ; 80186 Timer 2 kontrol T2CON: Enable, continuous run (C002h) ; [04BA: B8 02 C0]
    OUT     DX, AX                                           ; [04BD: EF]
    POP     DX                                               ; [04BE: 5A]
    POP     AX                                               ; [04BF: 58]
    RETN                                                     ; [04C0: C3]

; ----------------------------------------------------------------------------
; ram_top_segment_table (ROM: 3D01h, FB84:04C1h)
; RAM top-segmenter ud fra Port 70h DIP-switches (FB84:0884)
; ----------------------------------------------------------------------------
ram_top_segment_table:
    DW  09000h                       ; [04C1h] 0000h (Reserved/Invalid)
    DW  05000h                       ; [04C3h] 1000h (64 KB)
    DW  0B000h                       ; [04C5h] 2000h (128 KB)
    DW  03000h                       ; [04C7h] 3000h (192 KB)
    DW  0000Ah                       ; [04C9h] 4000h (256 KB)
    DW  00006h                       ; [04CBh] 5000h (320 KB)
    DW  0000Ch                       ; [04CDh] 6000h (384 KB)
    DW  cold_boot_entry              ; [04CFh] 7000h (448 KB)

; ----------------------------------------------------------------------------
; test_prom_checksum (ROM: 3D11h, FB84:04D1h)
; ----------------------------------------------------------------------------
test_prom_checksum:
    CLI                                                      ; [04D1: FA]
    MOV     AX, F000                                         ; [04D2: B8 00 F0]
    MOV     ES, AX                                           ; [04D5: 8E C0]
    MOV     BX, FFFF                                         ; [04D7: BB FF FF]
    MOV     AX, 4000                                         ; [04DA: B8 00 40]
    SHL     AX, 1                                            ; [04DD: D1 E0]
    DEC     AX                                               ; [04DF: 48]
    MOV     DX, BX                                           ; [04E0: 8B D3]
    SUB     DX, AX                                           ; [04E2: 2B D0]
    DEC     BX                                               ; [04E4: 4B]
    XOR     AX, AX                                           ; [04E5: 33 C0]
    MOV     CX, AX                                           ; [04E7: 8B C8]
loc_04e9:
    MOV     CX, WORD [ES:BX]                                 ; [04E9: 26 8B 0F]
    ADD     AH, CH                                           ; [04EC: 02 E5]
    ADD     AL, CL                                           ; [04EE: 02 C1]
    DEC     BX                                               ; [04F0: 4B]
    DEC     BX                                               ; [04F1: 4B]
    CMP     BX, DX                                           ; [04F2: 3B DA]
    JNC     loc_04e9                                         ; [04F4: 73 F3]
    CMP     AX, 0000                                         ; [04F6: 3D 00 00]
    JZ      test_crt_vram_start                              ; [04F9: 74 4D]
    MOV     CX, AX                                           ; [04FB: 8B C8]
    MOV     AX, [CS:ram_segment_base]                        ; [04FD: 2E A1 02 00]
    MOV     DS, AX                                           ; [0501: 8E D8]
    MOV     WORD [var_selftest_failing_dev], CX              ; [0503: 89 0E 25 01]
    MOV     BYTE [var_selftest_error_flags], 01 ; Selftest error flags buffer ; [0507: C6 06 20 01 01]
    MOV     AX, [CS:rom_segment_base]                        ; [050C: 2E A1 00 00]
    MOV     DS, AX                                           ; [0510: 8E D8]
    MOV     DI, post_report_crt_vram_error                   ; [0512: BF 18 05]
    JMPN    serial_tx_hex_word                               ; [0515: E9 27 FC]

post_report_crt_vram_error:
    MOV     BX, str_prom_checksum_error                     ; [0518: BB D2 21]
    MOV     CX, FFFF                                         ; [051B: B9 FF FF]
    MOV     DI, init_vram_clear_and_fonts                    ; [051E: BF 77 06]
    JMPN    serial_tx_banner_loop                            ; [0521: E9 F8 FB]

; ----------------------------------------------------------------------------
; diag_test_init_dummy (ROM: 3D64h, FB84:0524h)
; ----------------------------------------------------------------------------
diag_test_init_dummy:
    CLI                                                      ; [0524: FA]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [0525: B8 00 30]
    MOV     ES, AX                                           ; [0528: 8E C0]
    MOV     BX, 2000                                         ; [052A: BB 00 20]
loc_052d:
    MOV     AL, 01                                           ; [052D: B0 01]
    LOCK XCHG BYTE [ES:BX], AL                               ; [052F: F0 26 86 07]
    CMP     AL, 01                                           ; [0533: 3C 01]
    JZ      loc_052d                                         ; [0535: 74 F6]
    MOV     BYTE [ES:BX+01], 03                              ; [0537: 26 C6 47 01 03]
    MOV     DX, io_i82730_ca_pulse       ; Intel 82730 Channel Attention (CA pulse) ; [053C: BA 40 02]
    OUT     DX, AX                                           ; [053F: EF]
    MOV     BP, WORD [var_boot_status_flags] ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [0540: 8B 2E 2D 01]
    MOV     SP, WORD [var_kbd_shift_state]                   ; [0544: 8B 26 30 01]

; ----------------------------------------------------------------------------
; test_crt_vram_start (ROM: 3D88h, FB84:0548h)
; ----------------------------------------------------------------------------
test_crt_vram_start:
    STD                                                      ; [0548: FD]
    MOV     AX, 55AA                                         ; [0549: B8 AA 55]
    MOV     CL, 02                                           ; [054C: B1 02]
loc_054e:
    MOV     DX, CRT_VRAM_SEGMENT                             ; [054E: BA 00 D0]
    MOV     ES, DX                                           ; [0551: 8E C2]
    MOV     DI, 7FFE                                         ; [0553: BF FE 7F]
    NOT     AX                                               ; [0556: F7 D0]
loc_0558:
    NOT     AX                                               ; [0558: F7 D0]
    STOSW                                                    ; [055A: AB]
    CMP     DI, -02                                          ; [055B: 83 FF FE]
    JNC     test_crt_vram_verify                             ; [055E: 73 0E]
    STOSW                                                    ; [0560: AB]
    CMP     DI, -02                                          ; [0561: 83 FF FE]
    JNC     test_crt_vram_verify                             ; [0564: 73 08]
    STOSW                                                    ; [0566: AB]
    CMP     DI, -02                                          ; [0567: 83 FF FE]
    JNC     test_crt_vram_verify                             ; [056A: 73 02]
    JMPS    loc_0558                                         ; [056C: EB EA]

; ----------------------------------------------------------------------------
; test_crt_vram_verify (ROM: 3DAEh, FB84:056Eh)
; ----------------------------------------------------------------------------
test_crt_vram_verify:
    MOV     DS, DX                                           ; [056E: 8E DA]
    MOV     SI, 7FFE                                         ; [0570: BE FE 7F]
    MOV     AX, 55AA                                         ; [0573: B8 AA 55]
    CMP     CL, 02                                           ; [0576: 80 F9 02]
    JZ      loc_057d                                         ; [0579: 74 02]
    NOT     AX                                               ; [057B: F7 D0]
loc_057d:
    MOV     DX, AX                                           ; [057D: 8B D0]
loc_057f:
    LODSW                                                    ; [057F: AD]
    CMP     AX, DX                                           ; [0580: 3B C2]
    JNZ     error_crt_vram                                   ; [0582: 75 2E]
    CMP     SI, -02                                          ; [0584: 83 FE FE]
    JNC     loc_05a1                                         ; [0587: 73 18]
    LODSW                                                    ; [0589: AD]
    CMP     AX, DX                                           ; [058A: 3B C2]
    JNZ     error_crt_vram                                   ; [058C: 75 24]
    CMP     SI, -02                                          ; [058E: 83 FE FE]
    JNC     loc_05a1                                         ; [0591: 73 0E]
    LODSW                                                    ; [0593: AD]
    CMP     AX, DX                                           ; [0594: 3B C2]
    JNZ     error_crt_vram                                   ; [0596: 75 1A]
    CMP     SI, -02                                          ; [0598: 83 FE FE]
    JNC     loc_05a1                                         ; [059B: 73 04]
    NOT     DX                                               ; [059D: F7 D2]
    JMPS    loc_057f                                         ; [059F: EB DE]

loc_05a1:
    DEC     CL                                               ; [05A1: FE C9]
    CMP     CL, 00                                           ; [05A3: 80 F9 00]
    JZ      loc_05af                                         ; [05A6: 74 07]
    MOV     AX, 55AA                                         ; [05A8: B8 AA 55]
    NOT     AX                                               ; [05AB: F7 D0]
    JMPS    loc_054e                                         ; [05AD: EB 9F]

loc_05af:
    JMPN    init_video_and_fonts                             ; [05AF: E9 BA 00]

; ----------------------------------------------------------------------------
; error_crt_vram (ROM: 3DF2h, FB84:05B2h)
; ----------------------------------------------------------------------------
error_crt_vram:
    INC     SI                                               ; [05B2: 46]
    INC     SI                                               ; [05B3: 46]
    MOV     SS, DX                                           ; [05B4: 8E D2]
    MOV     ES, AX                                           ; [05B6: 8E C0]
    MOV     AX, [CS:rom_segment_base]                        ; [05B8: 2E A1 00 00]
    MOV     DS, AX                                           ; [05BC: 8E D8]
    MOV     BX, str_ram_memory_error                        ; [05BE: BB E9 21]
    MOV     CX, 0011                                         ; [05C1: B9 11 00]
    MOV     DI, post_report_vram_err_segment                 ; [05C4: BF CA 05]
    JMPN    serial_tx_banner_loop                            ; [05C7: E9 52 FB]

post_report_vram_err_segment:
    MOV     BX, str_err_fld_addr                            ; [05CA: BB CD 23]
    MOV     CX, 0008                                         ; [05CD: B9 08 00]
    MOV     DI, post_report_vram_err_print_seg               ; [05D0: BF D6 05]
    JMPN    serial_tx_banner_loop                            ; [05D3: E9 46 FB]

post_report_vram_err_print_seg:
    MOV     CX, CRT_VRAM_SEGMENT                             ; [05D6: B9 00 D0]
    MOV     AX, [CS:ram_segment_base]                        ; [05D9: 2E A1 02 00]
    MOV     DS, AX                                           ; [05DD: 8E D8]
    MOV     WORD [var_selftest_loop_count], CX               ; [05DF: 89 0E 27 01]
    MOV     BYTE [var_selftest_error_flags], 02 ; Selftest error flags buffer ; [05E3: C6 06 20 01 02]
    MOV     AX, [CS:rom_segment_base]                        ; [05E8: 2E A1 00 00]
    MOV     DS, AX                                           ; [05EC: 8E D8]
    MOV     DI, post_report_vram_err_subcode                 ; [05EE: BF F4 05]
    JMPN    serial_tx_hex_word                               ; [05F1: E9 4B FB]

post_report_vram_err_subcode:
    MOV     BX, 21FB                                         ; [05F4: BB FB 21]
    MOV     CX, 0001                                         ; [05F7: B9 01 00]
    MOV     DI, post_report_vram_err_print_subcode           ; [05FA: BF 00 06]
    JMPN    serial_tx_banner_loop                            ; [05FD: E9 1C FB]

post_report_vram_err_print_subcode:
    MOV     CX, SI                                           ; [0600: 8B CE]
    MOV     AX, [CS:ram_segment_base]                        ; [0602: 2E A1 02 00]
    MOV     DS, AX                                           ; [0606: 8E D8]
    MOV     WORD [var_selftest_error_subcode], CX            ; [0608: 89 0E 21 01]
    MOV     AX, [CS:rom_segment_base]                        ; [060C: 2E A1 00 00]
    MOV     DS, AX                                           ; [0610: 8E D8]
    MOV     DI, post_report_vram_err_count                   ; [0612: BF 18 06]
    JMPN    serial_tx_hex_word                               ; [0615: E9 27 FB]

post_report_vram_err_count:
    MOV     BX, str_err_fld_exp                             ; [0618: BB D5 23]
    MOV     CX, 0008                                         ; [061B: B9 08 00]
    MOV     DI, post_report_vram_err_print_count             ; [061E: BF 24 06]
    JMPN    serial_tx_banner_loop                            ; [0621: E9 F8 FA]

post_report_vram_err_print_count:
    MOV     CX, SS                                           ; [0624: 8C D1]
    MOV     AX, [CS:ram_segment_base]                        ; [0626: 2E A1 02 00]
    MOV     DS, AX                                           ; [062A: 8E D8]
    MOV     WORD [var_selftest_error_count], CX              ; [062C: 89 0E 23 01]
    MOV     AX, [CS:rom_segment_base]                        ; [0630: 2E A1 00 00]
    MOV     DS, AX                                           ; [0634: 8E D8]
    MOV     DI, post_report_vram_err_device                  ; [0636: BF 3C 06]
    JMPN    serial_tx_hex_word                               ; [0639: E9 03 FB]

post_report_vram_err_device:
    MOV     BX, str_err_fld_rec                             ; [063C: BB DD 23]
    MOV     CX, 0008                                         ; [063F: B9 08 00]
    MOV     DI, post_report_vram_err_print_dev               ; [0642: BF 48 06]
    JMPN    serial_tx_banner_loop                            ; [0645: E9 D4 FA]

post_report_vram_err_print_dev:
    MOV     CX, ES                                           ; [0648: 8C C1]
    MOV     AX, [CS:ram_segment_base]                        ; [064A: 2E A1 02 00]
    MOV     DS, AX                                           ; [064E: 8E D8]
    MOV     WORD [var_selftest_failing_dev], CX              ; [0650: 89 0E 25 01]
    MOV     AX, [CS:rom_segment_base]                        ; [0654: 2E A1 00 00]
    MOV     DS, AX                                           ; [0658: 8E D8]
    MOV     DI, post_report_vram_err_crlf                    ; [065A: BF 60 06]
    JMPN    serial_tx_hex_word                               ; [065D: E9 DF FA]

post_report_vram_err_crlf:
    MOV     BX, str_selftest_error_halt                                         ; [0660: BB BD 23]
    MOV     CX, FFFF                                         ; [0663: B9 FF FF]
    MOV     DI, init_vram_clear_and_fonts                    ; [0666: BF 77 06]
    JMPN    serial_tx_banner_loop                            ; [0669: E9 B0 FA]

; ----------------------------------------------------------------------------
; init_video_and_fonts (ROM: 3EACh, FB84:066Ch)
; ----------------------------------------------------------------------------
init_video_and_fonts:
    MOV     AX, [CS:ram_segment_base]                        ; [066C: 2E A1 02 00]
    MOV     DS, AX                                           ; [0670: 8E D8]
    MOV     BYTE [var_selftest_error_flags], 00 ; Selftest error flags buffer ; [0672: C6 06 20 01 00]

; ----------------------------------------------------------------------------
; init_vram_clear_and_fonts (ROM: 3EB7h, FB84:0677h)
; ----------------------------------------------------------------------------
init_vram_clear_and_fonts:
    MOV     AX, CRT_VRAM_SEGMENT                             ; [0677: B8 00 D0]
    MOV     ES, AX                                           ; [067A: 8E C0]
    MOV     DI, 0000                                         ; [067C: BF 00 00]
    MOV     CX, 4000                                         ; [067F: B9 00 40]
    MOV     AX, 0000                                         ; [0682: B8 00 00]
    CLD                                                      ; [0685: FC]
    REP STOSW                                                ; [0686: F3 AB]
    MOV     BX, SP                                           ; [0688: 8B DC]
    MOV     DX, BP                                           ; [068A: 8B D5]
    MOV     AX, CRT_VRAM_SEGMENT                             ; [068C: B8 00 D0]
    MOV     SS, AX                                           ; [068F: 8E D0]
    MOV     SP, 8000                                         ; [0691: BC 00 80]
    MOV     BP, SP                                           ; [0694: 8B EC]
    PUSH    DX                                               ; [0696: 52]
    PUSH    BX                                               ; [0697: 53]
    CALL    setup_interrupt_vectors                          ; [0698: E8 90 04]
    MOV     AX, [CS:rom_segment_base]                        ; [069B: 2E A1 00 00]
    MOV     DS, AX                                           ; [069F: 8E D8]
    MOV     DX, io_ppi_portb             ; 8255 Port B bit 6: Skærmfrekvens (0 = 50 Hz DK710 Piccoline, 40h = 60 Hz DK914 Partner); 8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1) ; [06A1: BA 72 00]
    IN      AL, DX                                           ; [06A4: EC]
    AND     AL, 40                                           ; [06A5: 24 40]
    JNZ     load_fonts_60hz                                  ; [06A7: 75 32]

; ----------------------------------------------------------------------------
; load_fonts_50hz (ROM: 3EE9h, FB84:06A9h)
; ----------------------------------------------------------------------------
load_fonts_50hz:
    MOV     BX, 01DD                                         ; [06A9: BB DD 01]
loc_06ac:
    MOV     CL, 05                                           ; [06AC: B1 05]
    XOR     AH, AH                                           ; [06AE: 32 E4]
    MOV     AL, BYTE [BX]                                    ; [06B0: 8A 07]
    SHL     AX, CL                                           ; [06B2: D3 E0]
    MOV     DI, AX                                           ; [06B4: 8B F8]
    MOV     CX, 000A                                         ; [06B6: B9 0A 00]
loc_06b9:
    INC     BX                                               ; [06B9: 43]
    MOV     AH, BYTE [BX]                                    ; [06BA: 8A 27]
    MOV     AL, 00                                           ; [06BC: B0 00]
    MOV     WORD [ES:DI], AX                                 ; [06BE: 26 89 05]
    INC     DI                                               ; [06C1: 47]
    INC     DI                                               ; [06C2: 47]
    LOOP    loc_06b9                                         ; [06C3: E2 F4]
    INC     BX                                               ; [06C5: 43]
    MOV     AX, 0000                                         ; [06C6: B8 00 00]
    MOV     CX, 0006                                         ; [06C9: B9 06 00]
loc_06cc:
    MOV     WORD [ES:DI], AX                                 ; [06CC: 26 89 05]
    INC     DI                                               ; [06CF: 47]
    INC     DI                                               ; [06D0: 47]
    LOOP    loc_06cc                                         ; [06D1: E2 F9]
    CMP     BYTE [BX], 00                                    ; [06D3: 80 3F 00]
    JNZ     loc_06ac                                         ; [06D6: 75 D4]
    JMPN    init_82730_buffers                               ; [06D8: E9 5B 00]

; ----------------------------------------------------------------------------
; load_fonts_60hz (ROM: 3F1Bh, FB84:06DBh)
; ----------------------------------------------------------------------------
load_fonts_60hz:
    MOV     BX, 0D40                                         ; [06DB: BB 40 0D]
loc_06de:
    MOV     CL, 05                                           ; [06DE: B1 05]
    XOR     AH, AH                                           ; [06E0: 32 E4]
    MOV     AL, BYTE [BX]                                    ; [06E2: 8A 07]
    SHL     AX, CL                                           ; [06E4: D3 E0]
    MOV     DI, AX                                           ; [06E6: 8B F8]
    MOV     CX, 000E                                         ; [06E8: B9 0E 00]
loc_06eb:
    INC     BX                                               ; [06EB: 43]
    MOV     AH, BYTE [BX]                                    ; [06EC: 8A 27]
    MOV     AL, 00                                           ; [06EE: B0 00]
    MOV     WORD [ES:DI], AX                                 ; [06F0: 26 89 05]
    INC     DI                                               ; [06F3: 47]
    INC     DI                                               ; [06F4: 47]
    LOOP    loc_06eb                                         ; [06F5: E2 F4]
    INC     BX                                               ; [06F7: 43]
    MOV     AX, 0000                                         ; [06F8: B8 00 00]
    MOV     CX, 0002                                         ; [06FB: B9 02 00]
loc_06fe:
    MOV     WORD [ES:DI], AX                                 ; [06FE: 26 89 05]
    INC     DI                                               ; [0701: 47]
    INC     DI                                               ; [0702: 47]
    LOOP    loc_06fe                                         ; [0703: E2 F9]
    CMP     BYTE [BX], 00                                    ; [0705: 80 3F 00]
    JNZ     loc_06de                                         ; [0708: 75 D4]
    INC     BX                                               ; [070A: 43]
loc_070b:
    MOV     CL, 05                                           ; [070B: B1 05]
    XOR     AH, AH                                           ; [070D: 32 E4]
    MOV     AL, BYTE [BX]                                    ; [070F: 8A 07]
    SHL     AX, CL                                           ; [0711: D3 E0]
    MOV     DI, AX                                           ; [0713: 8B F8]
    MOV     CX, 000E                                         ; [0715: B9 0E 00]
    INC     BX                                               ; [0718: 43]
loc_0719:
    MOV     AX, WORD [BX]                                    ; [0719: 8B 07]
    MOV     WORD [ES:DI], AX                                 ; [071B: 26 89 05]
    INC     DI                                               ; [071E: 47]
    INC     DI                                               ; [071F: 47]
    INC     BX                                               ; [0720: 43]
    INC     BX                                               ; [0721: 43]
    LOOP    loc_0719                                         ; [0722: E2 F5]
    MOV     AX, 0000                                         ; [0724: B8 00 00]
    MOV     CX, 0002                                         ; [0727: B9 02 00]
loc_072a:
    MOV     WORD [ES:DI], AX                                 ; [072A: 26 89 05]
    INC     DI                                               ; [072D: 47]
    INC     DI                                               ; [072E: 47]
    LOOP    loc_072a                                         ; [072F: E2 F9]
    CMP     WORD [BX], +00                                   ; [0731: 83 3F 00]
    JNZ     loc_070b                                         ; [0734: 75 D5]

; ----------------------------------------------------------------------------
; init_82730_buffers (ROM: 3F76h, FB84:0736h)
; ----------------------------------------------------------------------------
init_82730_buffers:
    MOV     DI, LAN_BUFFER_ALT_SEGMENT                       ; [0736: BF 00 30]
    MOV     AX, 8E00                                         ; [0739: B8 00 8E]
    STOSW                                                    ; [073C: AB]
    XOR     AX, AX                                           ; [073D: 33 C0]
    MOV     CX, 07D0                                         ; [073F: B9 D0 07]
    REP STOSW                                                ; [0742: F3 AB]
    MOV     DI, 4000                                         ; [0744: BF 00 40]
    MOV     AX, 8E00                                         ; [0747: B8 00 8E]
    STOSW                                                    ; [074A: AB]
    XOR     AX, AX                                           ; [074B: 33 C0]
    MOV     CX, 07D0                                         ; [074D: B9 D0 07]
    REP STOSW                                                ; [0750: F3 AB]
    XOR     AX, AX                                           ; [0752: 33 C0]
    MOV     DI, 5000                                         ; [0754: BF 00 50]
    MOV     CX, 0050                                         ; [0757: B9 50 00]
    REP STOSW                                                ; [075A: F3 AB]
    MOV     BX, 0FFF                                         ; [075C: BB FF 0F]
    MOV     ES, BX                                           ; [075F: 8E C3]
    MOV     BX, 000E                                         ; [0761: BB 0E 00]
    MOV     WORD [ES:BX], 6000                               ; [0764: 26 C7 07 00 60]
    MOV     WORD [ES:BX+02], 000D                            ; [0769: 26 C7 47 02 0D 00]

; ----------------------------------------------------------------------------
; setup_82730_cb_scb (ROM: 3FAFh, FB84:076Fh)
; ----------------------------------------------------------------------------
setup_82730_cb_scb:
    MOV     AX, CRT_VRAM_SEGMENT                             ; [076F: B8 00 D0]
    MOV     ES, AX                                           ; [0772: 8E C0]
    MOV     AX, [CS:rom_segment_base]                        ; [0774: 2E A1 00 00]
    MOV     DS, AX                                           ; [0778: 8E D8]
    MOV     DI, 6000                                         ; [077A: BF 00 60]
    MOV     SI, i82730_scb_block                            ; [077D: BE 05 00]
    MOV     CX, 0007                                         ; [0780: B9 07 00]
    CLD                                                      ; [0783: FC]
    JMPS    loc_0786                                         ; [0784: EB 00]

loc_0786:
    REP MOVSB                                                ; [0786: F3 A4]
    MOV     AX, CRT_VRAM_SEGMENT                             ; [0788: B8 00 D0]
    MOV     ES, AX                                           ; [078B: 8E C0]
    MOV     DI, 2000                                         ; [078D: BF 00 20]
    MOV     SI, i82730_cb_block                             ; [0790: BE 0C 00]
    MOV     CX, 0026                                         ; [0793: B9 26 00]
    CLD                                                      ; [0796: FC]
    JMPS    loc_0799                                         ; [0797: EB 00]

loc_0799:
    REP MOVSB                                                ; [0799: F3 A4]
    MOV     DX, io_ppi_portb             ; 8255 Port B bit 6: Vælg 82730 displayparametre (0 = 50 Hz, 40h = 60 Hz); 8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1) ; [079B: BA 72 00]
    IN      AL, DX                                           ; [079E: EC]
    AND     AL, 40                                           ; [079F: 24 40]
    JNZ     loc_07ac                                         ; [07A1: 75 09]
    MOV     SI, i82730_mode_params_50hz                     ; [07A3: BE 32 00]
    MOV     CX, 0036                                         ; [07A6: B9 36 00]
    JMPN    loc_07b2                                         ; [07A9: E9 06 00]

loc_07ac:
    MOV     SI, i82730_mode_params_60hz                     ; [07AC: BE 68 00]
    MOV     CX, 0036                                         ; [07AF: B9 36 00]
loc_07b2:
    CLD                                                      ; [07B2: FC]
    JMPS    loc_07b5                                         ; [07B3: EB 00]

loc_07b5:
    REP MOVSB                                                ; [07B5: F3 A4]
    MOV     CX, 0002                                         ; [07B7: B9 02 00]
    MOV     BP, SP                                           ; [07BA: 8B EC]
    MOV     AX, WORD [BP+02]                                 ; [07BC: 8B 46 02]
    TEST    AX, 0200                                         ; [07BF: A9 00 02]
    JZ      loc_07e7                                         ; [07C2: 74 23]
    MOV     AX, [CS:ram_segment_base]                        ; [07C4: 2E A1 02 00]
    MOV     ES, AX                                           ; [07C8: 8E C0]
    MOV     DI, 0058                                         ; [07CA: BF 58 00]
    MOV     BX, WORD [ES:DI]                                 ; [07CD: 26 8B 1D]
    MOV     DX, WORD [ES:DI+02]                              ; [07D0: 26 8B 55 02]
    MOV     ES, DX                                           ; [07D4: 8E C2]
loc_07d6:
    MOV     BYTE [ES:BX+01], 05                              ; [07D6: 26 C6 47 01 05]
    MOV     WORD [ES:BX+0E], 2000                            ; [07DB: 26 C7 47 0E 00 20]
    MOV     WORD [ES:BX+10], 000D                            ; [07E1: 26 C7 47 10 0D 00]
loc_07e7:
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [07E7: B8 00 30]
    MOV     ES, AX                                           ; [07EA: 8E C0]
    MOV     BX, 2000                                         ; [07EC: BB 00 20]
    LOOP    loc_07d6                                         ; [07EF: E2 E5]
    MOV     AX, CRT_VRAM_SEGMENT                             ; [07F1: B8 00 D0]
    MOV     ES, AX                                           ; [07F4: 8E C0]
    MOV     DX, io_i82730_ca_pulse       ; Intel 82730 Channel Attention (CA pulse) ; [07F6: BA 40 02]
    OUT     DX, AX                                           ; [07F9: EF]
    MOV     BX, 2000                                         ; [07FA: BB 00 20]
loc_07fd:
    MOV     AL, 01                                           ; [07FD: B0 01]
    LOCK XCHG BYTE [ES:BX], AL                               ; [07FF: F0 26 86 07]
    CMP     AL, 01                                           ; [0803: 3C 01]
    JZ      loc_07fd                                         ; [0805: 74 F6]
    INC     BX                                               ; [0807: 43]
    MOV     BYTE [ES:BX], 06                                 ; [0808: 26 C6 07 06]
    MOV     DX, io_i82730_ca_pulse       ; Intel 82730 Channel Attention (CA pulse) ; [080C: BA 40 02]
    OUT     DX, AX                                           ; [080F: EF]
    DEC     BX                                               ; [0810: 4B]
loc_0811:
    MOV     AL, 01                                           ; [0811: B0 01]
    LOCK XCHG BYTE [ES:BX], AL                               ; [0813: F0 26 86 07]
    CMP     AL, 01                                           ; [0817: 3C 01]
    JZ      loc_0811                                         ; [0819: 74 F6]
    INC     BX                                               ; [081B: 43]
    MOV     BYTE [ES:BX], 01                                 ; [081C: 26 C6 07 01]
    MOV     DX, io_i82730_ca_pulse       ; Intel 82730 Channel Attention (CA pulse) ; [0820: BA 40 02]
    OUT     DX, AX                                           ; [0823: EF]
    POP     AX                                               ; [0824: 58]
    POP     BX                                               ; [0825: 5B]
    PUSH    BX                                               ; [0826: 53]
    PUSH    AX                                               ; [0827: 50]

; ----------------------------------------------------------------------------
; check_warm_boot_skip_memtest (ROM: 4068h, FB84:0828h)
; ----------------------------------------------------------------------------
check_warm_boot_skip_memtest:
    TEST    BX, 0200                                         ; [0828: F7 C3 00 02]
    JZ      delay_40k_and_show_banner                        ; [082C: 74 03]
    JMPN    skip_memtest_dest                                ; [082E: E9 1E 02]

; ----------------------------------------------------------------------------
; delay_40k_and_show_banner (ROM: 4071h, FB84:0831h)
; ----------------------------------------------------------------------------
delay_40k_and_show_banner:
    MOV     DX, io_kbd_data              ; Keyboard Data / Status register ; [0831: BA 20 00]
    IN      AL, DX                                           ; [0834: EC]
    MOV     AX, 9C40                                         ; [0835: B8 40 9C]
    CALL    busy_loop_delay_ax                               ; [0838: E8 83 03]
    MOV     AX, CRT_VRAM_SEGMENT                             ; [083B: B8 00 D0]
    MOV     DS, AX                                           ; [083E: 8E D8]
    MOV     DI, CURSOR_ROW48_COL04                                         ; [0840: BF 04 30]
    MOV     AX, [CS:rom_segment_base]                        ; [0843: 2E A1 00 00]
    MOV     ES, AX                                           ; [0847: 8E C0]
    MOV     SI, str_piccoline_test_banner                   ; [0849: BE 79 23]
    MOV     CX, 001D                                         ; [084C: B9 1D 00]
    XOR     AH, AH                                           ; [084F: 32 E4]
loc_0851:
    MOV     AL, BYTE [ES:SI]                                 ; [0851: 26 8A 04]
    MOV     WORD [DI], AX                                    ; [0854: 89 05]
    INC     SI                                               ; [0856: 46]
    INC     DI                                               ; [0857: 47]
    INC     DI                                               ; [0858: 47]
    LOOP    loc_0851                                         ; [0859: E2 F6]
    MOV     AX, [CS:ram_segment_base]                        ; [085B: 2E A1 02 00]
    MOV     DS, AX                                           ; [085F: 8E D8]
    CMP     BYTE [var_selftest_error_flags], 00 ; Selftest error flags buffer ; [0861: 80 3E 20 01 00]
    JZ      test_system_ram_start                            ; [0866: 74 03]
    JMPN    skip_memtest_dest                                ; [0868: E9 E4 01]

; ----------------------------------------------------------------------------
; test_system_ram_start (ROM: 40ABh, FB84:086Bh)
; ----------------------------------------------------------------------------
test_system_ram_start:
    STD                                                      ; [086B: FD]
    MOV     AX, 55AA                                         ; [086C: B8 AA 55]
    MOV     CL, 02                                           ; [086F: B1 02]
loc_0871:
    XCHG    CH, AL                                           ; [0871: 86 C5]
    MOV     DX, io_ppi_porta             ; 8255 PPI Port A (Memory size, Cassette, iSBX) ; [0873: BA 70 00]
    IN      AL, DX                                           ; [0876: EC]
    SHR     AL, 1                                            ; [0877: D0 E8]
    SHR     AL, 1                                            ; [0879: D0 E8]
    SHR     AL, 1                                            ; [087B: D0 E8]
    AND     AL, 06                                           ; [087D: 24 06]
    MOV     BX, 04C1                                         ; [087F: BB C1 04]
    ADD     BL, AL                                           ; [0882: 02 D8]
    MOV     DX, WORD [CS:BX+0000]                            ; [0884: 2E 8B 97 00 00]
    XCHG    CH, AL                                           ; [0889: 86 C5]
    MOV     ES, DX                                           ; [088B: 8E C2]
    MOV     DI, FFFF                                         ; [088D: BF FF FF]
    DEC     DI                                               ; [0890: 4F]
    MOV     BX, FFFE                                         ; [0891: BB FE FF]
    NOT     AX                                               ; [0894: F7 D0]

; ----------------------------------------------------------------------------
; ram_write_loop (ROM: 40D6h, FB84:0896h)
; ----------------------------------------------------------------------------
ram_write_loop:
    NOT     AX                                               ; [0896: F7 D0]
    STOSW                                                    ; [0898: AB]
    CMP     DI, BX                                           ; [0899: 3B FB]
    JZ      loc_08a9                                         ; [089B: 74 0C]
loc_089d:
    STOSW                                                    ; [089D: AB]
    CMP     DI, BX                                           ; [089E: 3B FB]
    JZ      loc_08c7                                         ; [08A0: 74 25]
loc_08a2:
    STOSW                                                    ; [08A2: AB]
    CMP     DI, BX                                           ; [08A3: 3B FB]
    JZ      loc_08e5                                         ; [08A5: 74 3E]
loc_08a7:
    JMPS    ram_write_loop                                   ; [08A7: EB ED]

loc_08a9:
    MOV     CH, AL                                           ; [08A9: 8A E8]
    MOV     AX, ES                                           ; [08AB: 8C C0]
    CMP     AX, 1000                                         ; [08AD: 3D 00 10]
    JNZ     loc_08b5                                         ; [08B0: 75 03]
    MOV     BX, 000A                                         ; [08B2: BB 0A 00]
loc_08b5:
    CMP     AX, 0000                                         ; [08B5: 3D 00 00]
    JZ      loc_0903                                         ; [08B8: 74 49]
    SUB     AX, 1000                                         ; [08BA: 2D 00 10]
    MOV     ES, AX                                           ; [08BD: 8E C0]
    MOV     AL, CH                                           ; [08BF: 8A C5]
    MOV     AH, AL                                           ; [08C1: 8A E0]
    NOT     AH                                               ; [08C3: F6 D4]
    JMPS    loc_089d                                         ; [08C5: EB D6]

loc_08c7:
    MOV     CH, AL                                           ; [08C7: 8A E8]
    MOV     AX, ES                                           ; [08C9: 8C C0]
    CMP     AX, 1000                                         ; [08CB: 3D 00 10]
    JNZ     loc_08d3                                         ; [08CE: 75 03]
    MOV     BX, 000A                                         ; [08D0: BB 0A 00]
loc_08d3:
    CMP     AX, 0000                                         ; [08D3: 3D 00 00]
    JZ      loc_0903                                         ; [08D6: 74 2B]
    SUB     AX, 1000                                         ; [08D8: 2D 00 10]
    MOV     ES, AX                                           ; [08DB: 8E C0]
    MOV     AL, CH                                           ; [08DD: 8A C5]
    MOV     AH, AL                                           ; [08DF: 8A E0]
    NOT     AH                                               ; [08E1: F6 D4]
    JMPS    loc_08a2                                         ; [08E3: EB BD]

loc_08e5:
    MOV     CH, AL                                           ; [08E5: 8A E8]
    MOV     AX, ES                                           ; [08E7: 8C C0]
    CMP     AX, 1000                                         ; [08E9: 3D 00 10]
    JNZ     loc_08f1                                         ; [08EC: 75 03]
    MOV     BX, 000A                                         ; [08EE: BB 0A 00]
loc_08f1:
    CMP     AX, 0000                                         ; [08F1: 3D 00 00]
    JZ      loc_0903                                         ; [08F4: 74 0D]
    SUB     AX, 1000                                         ; [08F6: 2D 00 10]
    MOV     ES, AX                                           ; [08F9: 8E C0]
    MOV     AL, CH                                           ; [08FB: 8A C5]
    MOV     AH, AL                                           ; [08FD: 8A E0]
    NOT     AH                                               ; [08FF: F6 D4]
    JMPS    loc_08a7                                         ; [0901: EB A4]

loc_0903:
    MOV     BX, FFFE                                         ; [0903: BB FE FF]
    MOV     DS, DX                                           ; [0906: 8E DA]
    MOV     SI, FFFF                                         ; [0908: BE FF FF]
    MOV     AX, 55AA                                         ; [090B: B8 AA 55]
    DEC     SI                                               ; [090E: 4E]
    CMP     CL, 02                                           ; [090F: 80 F9 02]
    JZ      loc_0916                                         ; [0912: 74 02]
    NOT     AX                                               ; [0914: F7 D0]
loc_0916:
    MOV     DX, AX                                           ; [0916: 8B D0]

; ----------------------------------------------------------------------------
; ram_verify_loop (ROM: 4158h, FB84:0918h)
; ----------------------------------------------------------------------------
ram_verify_loop:
    LODSW                                                    ; [0918: AD]
    CMP     AX, DX                                           ; [0919: 3B C2]
    JNZ     error_ram_memory                                 ; [091B: 75 6B]
    CMP     SI, BX                                           ; [091D: 3B F3]
    JZ      loc_0937                                         ; [091F: 74 16]
loc_0921:
    LODSW                                                    ; [0921: AD]
    CMP     AX, DX                                           ; [0922: 3B C2]
    JNZ     error_ram_memory                                 ; [0924: 75 62]
    CMP     SI, BX                                           ; [0926: 3B F3]
    JZ      loc_094d                                         ; [0928: 74 23]
loc_092a:
    LODSW                                                    ; [092A: AD]
    CMP     AX, DX                                           ; [092B: 3B C2]
    JNZ     error_ram_memory                                 ; [092D: 75 59]
    CMP     SI, BX                                           ; [092F: 3B F3]
    JZ      loc_0963                                         ; [0931: 74 30]
loc_0933:
    NOT     DX                                               ; [0933: F7 D2]
    JMPS    ram_verify_loop                                  ; [0935: EB E1]

loc_0937:
    MOV     AX, DS                                           ; [0937: 8C D8]
    CMP     AX, 1000                                         ; [0939: 3D 00 10]
    JNZ     loc_0941                                         ; [093C: 75 03]
    MOV     BX, 000A                                         ; [093E: BB 0A 00]
loc_0941:
    CMP     AX, 0000                                         ; [0941: 3D 00 00]
    JZ      loc_0979                                         ; [0944: 74 33]
    SUB     AX, 1000                                         ; [0946: 2D 00 10]
    MOV     DS, AX                                           ; [0949: 8E D8]
    JMPS    loc_0921                                         ; [094B: EB D4]

loc_094d:
    MOV     AX, DS                                           ; [094D: 8C D8]
    CMP     AX, 1000                                         ; [094F: 3D 00 10]
    JNZ     loc_0957                                         ; [0952: 75 03]
    MOV     BX, 000A                                         ; [0954: BB 0A 00]
loc_0957:
    CMP     AX, 0000                                         ; [0957: 3D 00 00]
    JZ      loc_0979                                         ; [095A: 74 1D]
    SUB     AX, 1000                                         ; [095C: 2D 00 10]
    MOV     DS, AX                                           ; [095F: 8E D8]
    JMPS    loc_092a                                         ; [0961: EB C7]

loc_0963:
    MOV     AX, DS                                           ; [0963: 8C D8]
    CMP     AX, 1000                                         ; [0965: 3D 00 10]
    JNZ     loc_096d                                         ; [0968: 75 03]
    MOV     BX, 000A                                         ; [096A: BB 0A 00]
loc_096d:
    CMP     AX, 0000                                         ; [096D: 3D 00 00]
    JZ      loc_0979                                         ; [0970: 74 07]
    SUB     AX, 1000                                         ; [0972: 2D 00 10]
    MOV     DS, AX                                           ; [0975: 8E D8]
    JMPS    loc_0933                                         ; [0977: EB BA]

loc_0979:
    DEC     CL                                               ; [0979: FE C9]
    CMP     CL, 00                                           ; [097B: 80 F9 00]
    JZ      ram_test_passed                                  ; [097E: 74 0C]
    MOV     AX, 55AA                                         ; [0980: B8 AA 55]
    NOT     AX                                               ; [0983: F7 D0]
    JMPN    loc_0871                                         ; [0985: E9 E9 FE]

; ----------------------------------------------------------------------------
; error_ram_memory (ROM: 41C8h, FB84:0988h)
; ----------------------------------------------------------------------------
error_ram_memory:
    INC     SI                                               ; [0988: 46]
    INC     SI                                               ; [0989: 46]
    JMPS    loc_0991                                         ; [098A: EB 05]

; ----------------------------------------------------------------------------
; ram_test_passed (ROM: 41CCh, FB84:098Ch)
; ----------------------------------------------------------------------------
ram_test_passed:
    MOV     AL, 00                                           ; [098C: B0 00]
    JMPN    post_ram_test_return                             ; [098E: E9 B3 00]

loc_0991:
    PUSH    AX                                               ; [0991: 50]
    PUSH    DX                                               ; [0992: 52]
    PUSH    SI                                               ; [0993: 56]
    PUSH    DS                                               ; [0994: 1E]
    MOV     AX, [CS:rom_segment_base]                        ; [0995: 2E A1 00 00]
    MOV     DS, AX                                           ; [0999: 8E D8]
    MOV     BX, str_ram_memory_error                        ; [099B: BB E9 21]
    MOV     CX, 0011                                         ; [099E: B9 11 00]
loc_09a1:
    MOV     AL, BYTE [BX]                                    ; [09A1: 8A 07]
    CALL    char_out_helper                                  ; [09A3: E8 E1 F7]
    INC     BX                                               ; [09A6: 43]
    LOOP    loc_09a1                                         ; [09A7: E2 F8]
    MOV     BX, str_err_fld_addr                            ; [09A9: BB CD 23]
    MOV     CX, 0008                                         ; [09AC: B9 08 00]
loc_09af:
    MOV     AL, BYTE [BX]                                    ; [09AF: 8A 07]
    CALL    char_out_helper                                  ; [09B1: E8 D3 F7]
    INC     BX                                               ; [09B4: 43]
    LOOP    loc_09af                                         ; [09B5: E2 F8]
    POP     CX                                               ; [09B7: 59]
    MOV     AX, [CS:ram_segment_base]                        ; [09B8: 2E A1 02 00]
    MOV     DS, AX                                           ; [09BC: 8E D8]
    MOV     WORD [var_selftest_loop_count], CX               ; [09BE: 89 0E 27 01]
    MOV     AX, [CS:rom_segment_base]                        ; [09C2: 2E A1 00 00]
    MOV     DS, AX                                           ; [09C6: 8E D8]
    MOV     DI, post_screen_dump_subcode                     ; [09C8: BF CE 09]
    JMPN    serial_tx_hex_word                               ; [09CB: E9 71 F7]

post_screen_dump_subcode:
    MOV     AL, 3A                                           ; [09CE: B0 3A]
    CALL    char_out_helper                                  ; [09D0: E8 B4 F7]
    POP     CX                                               ; [09D3: 59]
    MOV     AX, [CS:ram_segment_base]                        ; [09D4: 2E A1 02 00]
    MOV     DS, AX                                           ; [09D8: 8E D8]
    MOV     WORD [var_selftest_error_subcode], CX            ; [09DA: 89 0E 21 01]
    MOV     AX, [CS:rom_segment_base]                        ; [09DE: 2E A1 00 00]
    MOV     DS, AX                                           ; [09E2: 8E D8]
    MOV     DI, post_screen_dump_count                       ; [09E4: BF EA 09]
    JMPN    serial_tx_hex_word                               ; [09E7: E9 55 F7]

post_screen_dump_count:
    MOV     BX, str_err_fld_exp                             ; [09EA: BB D5 23]
    MOV     CX, 0008                                         ; [09ED: B9 08 00]
loc_09f0:
    MOV     AL, BYTE [BX]                                    ; [09F0: 8A 07]
    CALL    char_out_helper                                  ; [09F2: E8 92 F7]
    INC     BX                                               ; [09F5: 43]
    LOOP    loc_09f0                                         ; [09F6: E2 F8]
    POP     CX                                               ; [09F8: 59]
    MOV     AX, [CS:ram_segment_base]                        ; [09F9: 2E A1 02 00]
    MOV     DS, AX                                           ; [09FD: 8E D8]
    MOV     WORD [var_selftest_error_count], CX              ; [09FF: 89 0E 23 01]
    MOV     AX, [CS:rom_segment_base]                        ; [0A03: 2E A1 00 00]
    MOV     DS, AX                                           ; [0A07: 8E D8]
    MOV     DI, post_screen_dump_device                      ; [0A09: BF 0F 0A]
    JMPN    serial_tx_hex_word                               ; [0A0C: E9 30 F7]

post_screen_dump_device:
    MOV     BX, str_err_fld_rec                             ; [0A0F: BB DD 23]
    MOV     CX, 0008                                         ; [0A12: B9 08 00]
loc_0a15:
    MOV     AL, BYTE [BX]                                    ; [0A15: 8A 07]
    CALL    char_out_helper                                  ; [0A17: E8 6D F7]
    INC     BX                                               ; [0A1A: 43]
    LOOP    loc_0a15                                         ; [0A1B: E2 F8]
    POP     CX                                               ; [0A1D: 59]
    MOV     AX, [CS:ram_segment_base]                        ; [0A1E: 2E A1 02 00]
    MOV     DS, AX                                           ; [0A22: 8E D8]
    MOV     WORD [var_selftest_failing_dev], CX              ; [0A24: 89 0E 25 01]
    MOV     AX, [CS:rom_segment_base]                        ; [0A28: 2E A1 00 00]
    MOV     DS, AX                                           ; [0A2C: 8E D8]
    MOV     DI, post_screen_dump_crlf                        ; [0A2E: BF 34 0A]
    JMPN    serial_tx_hex_word                               ; [0A31: E9 0B F7]

post_screen_dump_crlf:
    MOV     BX, str_selftest_error_halt                                         ; [0A34: BB BD 23]
    MOV     CX, 0002                                         ; [0A37: B9 02 00]
loc_0a3a:
    MOV     AL, BYTE [BX]                                    ; [0A3A: 8A 07]
    CALL    char_out_helper                                  ; [0A3C: E8 48 F7]
    INC     BX                                               ; [0A3F: 43]
    LOOP    loc_0a3a                                         ; [0A40: E2 F8]
    MOV     AL, 02                                           ; [0A42: B0 02]

; ----------------------------------------------------------------------------
; post_ram_test_return (ROM: 4284h, FB84:0A44h)
; ----------------------------------------------------------------------------
post_ram_test_return:
    PUSH    AX                                               ; [0A44: 50]
    MOV     AX, [CS:ram_segment_base]                        ; [0A45: 2E A1 02 00]
    MOV     DS, AX                                           ; [0A49: 8E D8]
    POP     AX                                               ; [0A4B: 58]
    MOV     [var_selftest_error_flags], AL ; Selftest error flags buffer ; [0A4C: A2 20 01]

; ----------------------------------------------------------------------------
; skip_memtest_dest (ROM: 428Fh, FB84:0A4Fh)
; ----------------------------------------------------------------------------
skip_memtest_dest:
    MOV     AX, [CS:ram_segment_base]                        ; [0A4F: 2E A1 02 00]
    MOV     DS, AX                                           ; [0A53: 8E D8]
    POP     AX                                               ; [0A55: 58]
    MOV     [var_kbd_shift_state], AX                        ; [0A56: A3 30 01]
    POP     AX                                               ; [0A59: 58]
    MOV     [var_boot_status_flags], AX  ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [0A5A: A3 2D 01]
    JMPN    init_video_buffers_and_selftest                  ; [0A5D: E9 77 01]

; ----------------------------------------------------------------------------
; isr_82730_command_done (ROM: 42A0h, FB84:0A60h)
; ----------------------------------------------------------------------------
isr_82730_command_done:
    PUSH    AX                                               ; [0A60: 50]
    PUSH    BX                                               ; [0A61: 53]
    PUSH    DX                                               ; [0A62: 52]
    PUSH    SI                                               ; [0A63: 56]
    PUSH    ES                                               ; [0A64: 06]
    PUSH    DS                                               ; [0A65: 1E]
    MOV     AX, [CS:ram_segment_base]                        ; [0A66: 2E A1 02 00]
    MOV     DS, AX                                           ; [0A6A: 8E D8]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [0A6C: B8 00 30]
    MOV     ES, AX                                           ; [0A6F: 8E C0]
    MOV     BX, 2000                                         ; [0A71: BB 00 20]
loc_0a74:
    MOV     AL, 01                                           ; [0A74: B0 01]
    LOCK XCHG BYTE [ES:BX], AL                               ; [0A76: F0 26 86 07]
    CMP     AL, 01                                           ; [0A7A: 3C 01]
    JZ      loc_0a74                                         ; [0A7C: 74 F6]
    INC     BX                                               ; [0A7E: 43]
    MOV     BYTE [ES:BX], 08                                 ; [0A7F: 26 C6 07 08]
    MOV     DX, io_i82730_ca_pulse       ; Intel 82730 Channel Attention (CA pulse) ; [0A83: BA 40 02]
    OUT     DX, AX                                           ; [0A86: EF]
    DEC     BX                                               ; [0A87: 4B]
    MOV     SI, 0014                                         ; [0A88: BE 14 00]
    MOV     AX, WORD [ES:BX+SI]                              ; [0A8B: 26 8B 00]
    TEST    AX, 0065                                         ; [0A8E: A9 65 00]
    JNZ     loc_0a9c                                         ; [0A91: 75 09]
    MOV     AX, [var_timer0_tick_count]  ; Timer 0 tick counter (incremented by timer ISR) ; [0A93: A1 35 01]
    INC     AX                                               ; [0A96: 40]
    MOV     [var_timer0_tick_count], AX  ; Timer 0 tick counter (incremented by timer ISR) ; [0A97: A3 35 01]
    JMPS    loc_0aa4                                         ; [0A9A: EB 08]

loc_0a9c:
    MOV     [var_selftest_failing_dev], AX                   ; [0A9C: A3 25 01]
    MOV     BYTE [var_selftest_error_flags], 10 ; Selftest error flags buffer ; [0A9F: C6 06 20 01 10]
loc_0aa4:
    MOV     DX, io_i82730_reset          ; Intel 82730 CRT Text Coprocessor Reset (IRST) ; [0AA4: BA 30 02]
    OUT     DX, AX                                           ; [0AA7: EF]
    CALL    issue_82730_channel_attention                    ; [0AA8: E8 3A 00]
    MOV     [var_boot_countdown_sec], AX                     ; [0AAB: A3 39 01]
    POP     DS                                               ; [0AAE: 1F]
    POP     ES                                               ; [0AAF: 07]
    POP     SI                                               ; [0AB0: 5E]
    POP     DX                                               ; [0AB1: 5A]
    POP     BX                                               ; [0AB2: 5B]
    POP     AX                                               ; [0AB3: 58]
    IRET                                                     ; [0AB4: CF]

isr_default_trap:
    MOV     BYTE [var_selftest_error_flags], 08 ; Selftest error flags buffer ; [0AB5: C6 06 20 01 08]
    IRET                                                     ; [0ABA: CF]

isr_82730_attention_done:
    PUSH    AX                                               ; [0ABB: 50]
    CALL    issue_82730_channel_attention                    ; [0ABC: E8 26 00]
    POP     AX                                               ; [0ABF: 58]
    IRET                                                     ; [0AC0: CF]

isr_nmi:
    PUSH    AX                                               ; [0AC1: 50]
    PUSH    CX                                               ; [0AC2: 51]
    MOV     CX, 0002                                         ; [0AC3: B9 02 00]
loc_0ac6:
    MOV     AX, 03E8                                         ; [0AC6: B8 E8 03]
    CALL    beep_speaker_tone_ax                                         ; [0AC9: E8 CE F9]
    MOV     AX, C350                                         ; [0ACC: B8 50 C3]
    CALL    busy_loop_delay_ax                               ; [0ACF: E8 EC 00]
    LOOP    loc_0ac6                                         ; [0AD2: E2 F2]
    POP     CX                                               ; [0AD4: 59]
    POP     AX                                               ; [0AD5: 58]
    IRET                                                     ; [0AD6: CF]

isr_hardware_irq_default:
    PUSH    AX                                               ; [0AD7: 50]
    CALL    issue_82730_channel_attention                    ; [0AD8: E8 0A 00]
    MOV     [var_selftest_error_subcode], AX                 ; [0ADB: A3 21 01]
    MOV     BYTE [var_selftest_error_flags], 05 ; Selftest error flags buffer ; [0ADE: C6 06 20 01 05]
    POP     AX                                               ; [0AE3: 58]
    IRET                                                     ; [0AE4: CF]

; ----------------------------------------------------------------------------
; issue_82730_channel_attention (ROM: 4325h, FB84:0AE5h)
; ----------------------------------------------------------------------------
issue_82730_channel_attention:
    PUSH    CX                                               ; [0AE5: 51]
    PUSH    DX                                               ; [0AE6: 52]
    MOV     DX, io_pic_icw1              ; 8259A PIC ICW1 (Base port 00h) ; [0AE7: BA 00 00]
    MOV     AL, 0B                       ; 8259A OCW3: Læs In-Service Register ISR (0Bh) ; [0AEA: B0 0B]
    OUT     DX, AL                                           ; [0AEC: EE]
    IN      AL, DX                                           ; [0AED: EC]
    MOV     AH, FF                                           ; [0AEE: B4 FF]
loc_0af0:
    INC     AH                                               ; [0AF0: FE C4]
    CMP     AH, 08                                           ; [0AF2: 80 FC 08]
    JZ      loc_0b07                                         ; [0AF5: 74 10]
    SHR     AL, 1                                            ; [0AF7: D0 E8]
    JNC     loc_0af0                                         ; [0AF9: 73 F5]
    MOV     CH, 00                                           ; [0AFB: B5 00]
    MOV     CL, AH                                           ; [0AFD: 8A CC]
    ADD     CL, 20                                           ; [0AFF: 80 C1 20]
    MOV     AL, 20                       ; 8259A OCW2: Non-Specific End-Of-Interrupt / EOI (20h) ; [0B02: B0 20]
    OUT     DX, AL                                           ; [0B04: EE]
    JMPS    loc_0b1f                                         ; [0B05: EB 18]

loc_0b07:
    MOV     DX, io_i186_int_in_service   ; 80186 INTC In-Service register ; [0B07: BA 2C FF]
    IN      AX, DX                                           ; [0B0A: ED]
    MOV     AH, FF                                           ; [0B0B: B4 FF]
loc_0b0d:
    INC     AH                                               ; [0B0D: FE C4]
    CMP     AH, 08                                           ; [0B0F: 80 FC 08]
    JZ      loc_0b18                                         ; [0B12: 74 04]
    SHR     AL, 1                                            ; [0B14: D0 E8]
    JNC     loc_0b0d                                         ; [0B16: 73 F5]
loc_0b18:
    MOV     CH, 00                                           ; [0B18: B5 00]
    MOV     CL, AH                                           ; [0B1A: 8A CC]
    ADD     CL, 08                                           ; [0B1C: 80 C1 08]
loc_0b1f:
    MOV     DX, io_i186_eoi              ; 80186 INTC End-Of-Interrupt (EOI) register ; [0B1F: BA 22 FF]
    MOV     AX, 8000                     ; 80186 EOI register: Non-Specific End-Of-Interrupt (8000h) ; [0B22: B8 00 80]
    OUT     DX, AX                                           ; [0B25: EF]
    POP     DX                                               ; [0B26: 5A]
    MOV     AX, CX                                           ; [0B27: 8B C1]
    POP     CX                                               ; [0B29: 59]
    RETN                                                     ; [0B2A: C3]

; ----------------------------------------------------------------------------
; setup_interrupt_vectors (ROM: 436Bh, FB84:0B2Bh)
; ----------------------------------------------------------------------------
setup_interrupt_vectors:
    PUSH    AX                                               ; [0B2B: 50]
    PUSH    CX                                               ; [0B2C: 51]
    PUSH    SI                                               ; [0B2D: 56]
    PUSH    DI                                               ; [0B2E: 57]
    PUSH    DS                                               ; [0B2F: 1E]
    PUSH    ES                                               ; [0B30: 06]
    MOV     AX, [CS:rom_segment_base]                        ; [0B31: 2E A1 00 00]
    MOV     DS, AX                                           ; [0B35: 8E D8]
    CLD                                                      ; [0B37: FC]
    MOV     SI, prototype_ivt_table                         ; [0B38: BE 48 22]
    MOV     DI, 0000                                         ; [0B3B: BF 00 00]
    MOV     ES, DI                                           ; [0B3E: 8E C7]
    MOV     CX, 0050                                         ; [0B40: B9 50 00]
    JMPS    loc_0b45                                         ; [0B43: EB 00]

loc_0b45:
    REP MOVSB                                                ; [0B45: F3 A4]
    MOV     SI, prototype_ivt_int14_entries                                         ; [0B47: BE 98 22]
    MOV     DI, 0080                                         ; [0B4A: BF 80 00]
    MOV     CX, 0020                                         ; [0B4D: B9 20 00]
    JMPS    loc_0b52                                         ; [0B50: EB 00]

loc_0b52:
    REP MOVSB                                                ; [0B52: F3 A4]
    POP     ES                                               ; [0B54: 07]
    POP     DS                                               ; [0B55: 1F]
    POP     DI                                               ; [0B56: 5F]
    POP     SI                                               ; [0B57: 5E]
    POP     CX                                               ; [0B58: 59]
    POP     AX                                               ; [0B59: 58]
    RETN                                                     ; [0B5A: C3]

; ----------------------------------------------------------------------------
; clear_memory_words (ROM: 439Bh, FB84:0B5Bh)
; ----------------------------------------------------------------------------
clear_memory_words:
    PUSH    ES                                               ; [0B5B: 06]
    PUSH    DI                                               ; [0B5C: 57]
    CLD                                                      ; [0B5D: FC]
    MOV     DI, AX                                           ; [0B5E: 8B F8]
    MOV     AX, [CS:ram_segment_base]                        ; [0B60: 2E A1 02 00]
    MOV     ES, AX                                           ; [0B64: 8E C0]
    XOR     AX, AX                                           ; [0B66: 33 C0]
loc_0b68:
    STOSW                                                    ; [0B68: AB]
    INC     AX                                               ; [0B69: 40]
    LOOP    loc_0b68                                         ; [0B6A: E2 FC]
    POP     DI                                               ; [0B6C: 5F]
    POP     ES                                               ; [0B6D: 07]
    RETN                                                     ; [0B6E: C3]

; ----------------------------------------------------------------------------
; zero_memory_words (ROM: 43AFh, FB84:0B6Fh)
; Nulstiller CX ord i segment 0000h fra offset AX (REP STOSW)
; ----------------------------------------------------------------------------
zero_memory_words:
    PUSH    ES                                               ; [0B6F: 06]
    PUSH    DI                                               ; [0B70: 57]
    CLD                                                      ; [0B71: FC]
    MOV     DI, AX                                           ; [0B72: 8B F8]
    MOV     AX, [CS:ram_segment_base]                        ; [0B74: 2E A1 02 00]
    MOV     ES, AX                                           ; [0B78: 8E C0]
    XOR     AX, AX                                           ; [0B7A: 33 C0]
    REP STOSW                                                ; [0B7C: F3 AB]
    POP     DI                                               ; [0B7E: 5F]
    POP     ES                                               ; [0B7F: 07]
    RETN                                                     ; [0B80: C3]

; ----------------------------------------------------------------------------
; compare_memory_words (ROM: 43C1h, FB84:0B81h)
; Sammenligner CX ord mellem 0000:AX og 0000:BX; logger fejl ved uoverensstemmelse
; ----------------------------------------------------------------------------
compare_memory_words:
    PUSH    DI                                               ; [0B81: 57]
    PUSH    SI                                               ; [0B82: 56]
    MOV     SI, AX                                           ; [0B83: 8B F0]
    MOV     DI, BX                                           ; [0B85: 8B FB]
    PUSH    ES                                               ; [0B87: 06]
    MOV     AL, 00                                           ; [0B88: B0 00]
    TEST    WORD [var_boot_status_flags], 0400 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [0B8A: F7 06 2D 01 00 04]
    JNZ     loc_0bba                                         ; [0B90: 75 28]
    MOV     AX, [CS:ram_segment_base]                        ; [0B92: 2E A1 02 00]
    MOV     ES, AX                                           ; [0B96: 8E C0]
    CLD                                                      ; [0B98: FC]
    REP CMPSW                                                ; [0B99: F3 A7]
    MOV     AL, 00                                           ; [0B9B: B0 00]
    CMP     CX, +00                                          ; [0B9D: 83 F9 00]
    JZ      loc_0bba                                         ; [0BA0: 74 18]
    SUB     DI, +02                                          ; [0BA2: 83 EF 02]
    SUB     SI, +02                                          ; [0BA5: 83 EE 02]
    MOV     AX, WORD [DI]                                    ; [0BA8: 8B 05]
    MOV     [var_selftest_failing_dev], AX                   ; [0BAA: A3 25 01]
    MOV     AX, WORD [SI]                                    ; [0BAD: 8B 04]
    MOV     [var_selftest_error_count], AX                   ; [0BAF: A3 23 01]
    SUB     DI, BX                                           ; [0BB2: 2B FB]
    MOV     WORD [var_selftest_error_subcode], DI            ; [0BB4: 89 3E 21 01]
    MOV     AL, FF                                           ; [0BB8: B0 FF]
loc_0bba:
    POP     ES                                               ; [0BBA: 07]
    POP     SI                                               ; [0BBB: 5E]
    POP     DI                                               ; [0BBC: 5F]
    RETN                                                     ; [0BBD: C3]

; ----------------------------------------------------------------------------
; busy_loop_delay_ax (ROM: 43FEh, FB84:0BBEh)
; ----------------------------------------------------------------------------
busy_loop_delay_ax:
    PUSH    CX                                               ; [0BBE: 51]
loc_0bbf:
    MOV     CL, F0                                           ; [0BBF: B1 F0]
    SHR     CL, CL                                           ; [0BC1: D2 E9]
    DEC     AX                                               ; [0BC3: 48]
    JNZ     loc_0bbf                                         ; [0BC4: 75 F9]
    POP     CX                                               ; [0BC6: 59]
    RETN                                                     ; [0BC7: C3]

; ----------------------------------------------------------------------------
; timer_tick_wait_ax (ROM: 4408h, FB84:0BC8h)
; ----------------------------------------------------------------------------
timer_tick_wait_ax:
    MOV     WORD [var_timer0_tick_count], 0000 ; Timer 0 tick counter (incremented by timer ISR) ; [0BC8: C7 06 35 01 00 00]
    STI                                                      ; [0BCE: FB]
loc_0bcf:
    CMP     AX, WORD [var_timer0_tick_count] ; Timer 0 tick counter (incremented by timer ISR) ; [0BCF: 3B 06 35 01]
    JA      loc_0bcf                                         ; [0BD3: 77 FA]
    CLI                                                      ; [0BD5: FA]
    RETN                                                     ; [0BD6: C3]

; ----------------------------------------------------------------------------
; init_video_buffers_and_selftest (ROM: 4417h, FB84:0BD7h)
; ----------------------------------------------------------------------------
init_video_buffers_and_selftest:
    CLI                                                      ; [0BD7: FA]
    MOV     AX, 1000                                         ; [0BD8: B8 00 10]
    MOV     SS, AX                                           ; [0BDB: 8E D0]
    MOV     SP, 0320                                         ; [0BDD: BC 20 03]
    MOV     BP, SP                                           ; [0BE0: 8B EC]
    MOV     AX, CRT_VRAM_SEGMENT                             ; [0BE2: B8 00 D0]
    MOV     DS, AX                                           ; [0BE5: 8E D8]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [0BE7: B8 00 30]
    MOV     ES, AX                                           ; [0BEA: 8E C0]
    MOV     SI, 2000                                         ; [0BEC: BE 00 20]
    MOV     DI, 2000                                         ; [0BEF: BF 00 20]
    MOV     CX, 2000                                         ; [0BF2: B9 00 20]
    CLD                                                      ; [0BF5: FC]
    JMPS    loc_0bf8                                         ; [0BF6: EB 00]

loc_0bf8:
    REP MOVSW                                                ; [0BF8: F3 A5]
    MOV     AX, CRT_VRAM_SEGMENT                             ; [0BFA: B8 00 D0]
    MOV     ES, AX                                           ; [0BFD: 8E C0]
    MOV     BX, 2000                                         ; [0BFF: BB 00 20]
loc_0c02:
    MOV     AL, 01                                           ; [0C02: B0 01]
    LOCK XCHG BYTE [ES:BX], AL                               ; [0C04: F0 26 86 07]
    CMP     AL, 01                                           ; [0C08: 3C 01]
    JZ      loc_0c02                                         ; [0C0A: 74 F6]
    MOV     BYTE [ES:BX+01], 03                              ; [0C0C: 26 C6 47 01 03]
    MOV     DX, io_i82730_ca_pulse       ; Intel 82730 Channel Attention (CA pulse) ; [0C11: BA 40 02]
    OUT     DX, AX                                           ; [0C14: EF]
    MOV     AX, CRT_VRAM_SEGMENT                             ; [0C15: B8 00 D0]
    MOV     ES, AX                                           ; [0C18: 8E C0]
    MOV     DI, 0000                                         ; [0C1A: BF 00 00]
    MOV     CX, 1000                                         ; [0C1D: B9 00 10]
    MOV     DX, io_ppi_portb             ; 8255 Port B bit 6: Display timing (0 = 50 Hz, 40h = 60 Hz); 8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1) ; [0C20: BA 72 00]
    IN      AL, DX                                           ; [0C23: EC]
    AND     AL, 40                                           ; [0C24: 24 40]
    JNZ     loc_0c2c                                         ; [0C26: 75 04]
    MOV     BL, FF                                           ; [0C28: B3 FF]
    JMPS    loc_0c31                                         ; [0C2A: EB 05]

loc_0c2c:
    MOV     BL, 3F                                           ; [0C2C: B3 3F]
    MOV     CX, 0800                                         ; [0C2E: B9 00 08]
loc_0c31:
    MOV     AX, WORD [ES:DI]                                 ; [0C31: 26 8B 05]
    MOV     AL, BL                                           ; [0C34: 8A C3]
    MOV     WORD [ES:DI], AX                                 ; [0C36: 26 89 05]
    INC     DI                                               ; [0C39: 47]
    INC     DI                                               ; [0C3A: 47]
    LOOP    loc_0c31                                         ; [0C3B: E2 F4]
    IN      AL, DX                                           ; [0C3D: EC]
    AND     AL, 40                                           ; [0C3E: 24 40]
    JZ      loc_0c4b                                         ; [0C40: 74 09]
    MOV     DI, 0BF8                                         ; [0C42: BF F8 0B]
    MOV     AX, FFBF                                         ; [0C45: B8 BF FF]
    MOV     WORD [ES:DI], AX                                 ; [0C48: 26 89 05]
loc_0c4b:
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [0C4B: B8 00 30]
    MOV     DS, AX                                           ; [0C4E: 8E D8]
    MOV     BX, 2000                                         ; [0C50: BB 00 20]
    MOV     AX, 0003                                         ; [0C53: B8 03 00]
    MOV     WORD [BX+08], AX                                 ; [0C56: 89 47 08]
    MOV     WORD [BX+0C], AX                                 ; [0C59: 89 47 0C]
    MOV     WORD [BX+10], AX                                 ; [0C5C: 89 47 10]
    MOV     WORD [BX+20], AX                                 ; [0C5F: 89 47 20]
    MOV     WORD [BX+24], AX                                 ; [0C62: 89 47 24]
    ADD     BX, +54                                          ; [0C65: 83 C3 54]
    MOV     WORD [BX+02], AX                                 ; [0C68: 89 47 02]
    MOV     WORD [BX+06], AX                                 ; [0C6B: 89 47 06]
    MOV     BX, 2000                                         ; [0C6E: BB 00 20]
    MOV     WORD [ES:BX+10], AX                              ; [0C71: 26 89 47 10]
loc_0c75:
    MOV     AL, 01                                           ; [0C75: B0 01]
    LOCK XCHG BYTE [ES:BX], AL                               ; [0C77: F0 26 86 07]
    CMP     AL, 01                                           ; [0C7B: 3C 01]
    JZ      loc_0c75                                         ; [0C7D: 74 F6]
    MOV     BYTE [ES:BX+01], 05                              ; [0C7F: 26 C6 47 01 05]
    MOV     DX, io_i82730_ca_pulse       ; Intel 82730 Channel Attention (CA pulse) ; [0C84: BA 40 02]
    OUT     DX, AX                                           ; [0C87: EF]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [0C88: B8 00 30]
    MOV     ES, AX                                           ; [0C8B: 8E C0]
loc_0c8d:
    MOV     AL, 01                                           ; [0C8D: B0 01]
    LOCK XCHG BYTE [ES:BX], AL                               ; [0C8F: F0 26 86 07]
    CMP     AL, 01                                           ; [0C93: 3C 01]
    JZ      loc_0c8d                                         ; [0C95: 74 F6]
    MOV     BYTE [ES:BX+01], 01                              ; [0C97: 26 C6 47 01 01]
    MOV     DX, io_i82730_ca_pulse       ; Intel 82730 Channel Attention (CA pulse) ; [0C9C: BA 40 02]
    OUT     DX, AX                                           ; [0C9F: EF]
    MOV     AX, [CS:ram_segment_base]                        ; [0CA0: 2E A1 02 00]
    MOV     DS, AX                                           ; [0CA4: 8E D8]
    MOV     AX, [CS:rom_segment_base]                        ; [0CA6: 2E A1 00 00]
    MOV     ES, AX                                           ; [0CAA: 8E C0]
    CALL    setup_interrupt_vectors                          ; [0CAC: E8 7C FE]
    CALL    detect_hardware_config                                         ; [0CAF: E8 2B 05]
    TEST    WORD [var_boot_status_flags], 0200 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [0CB2: F7 06 2D 01 00 02]
    JNZ     start_bootloader_sequence                        ; [0CB8: 75 6E]
    MOV     BYTE [var_kbd_ctrl_alt_state], 00 ; Keyboard modifier counter (Ctrl + Alt) ; [0CBA: C6 06 2F 01 00]
    MOV     BYTE [var_kbd_key_ready], 00 ; Keyboard event flag (FFh = key pressed) ; [0CBF: C6 06 32 01 00]
    MOV     BYTE [var_kbd_selftest_result], AA ; Tastatur selftest-svar (AAh = intet svar) ; [0CC4: C6 06 65 00 AA]
    MOV     AL, 00                                           ; [0CC9: B0 00]
    MOV     AH, 18                                           ; [0CCB: B4 18]
    CALL    set_cursor_pos                                   ; [0CCD: E8 A9 F5]
    MOV     AX, str_piccoline_selftest_banner               ; [0CD0: B8 96 23]
    MOV     CX, FFFF                                         ; [0CD3: B9 FF FF]
    CALL    print_string_es_ax                               ; [0CD6: E8 D3 F6]
    MOV     AX, str_memory_test_header                      ; [0CD9: B8 FC 21]
    MOV     CX, 000D                                         ; [0CDC: B9 0D 00]
    CALL    print_string_es_ax                               ; [0CDF: E8 CA F6]
    CALL    clear_screen_or_cursor                           ; [0CE2: E8 DA F4]
    CALL    cursor_blink_handler                             ; [0CE5: E8 6C 06]
    MOV     AX, 0400                                         ; [0CE8: B8 00 04]
    MOV     CX, 1000                                         ; [0CEB: B9 00 10]
    CALL    clear_memory_words                               ; [0CEE: E8 6A FE]
    CALL    selftest_status_display                          ; [0CF1: E8 5B 07]
    MOV     AX, 0006                                         ; [0CF4: B8 06 00]
    CALL    timer_tick_wait_ax                               ; [0CF7: E8 CE FE]
    MOV     BYTE [var_selftest_error_flags], 00 ; Selftest error flags buffer ; [0CFA: C6 06 20 01 00]

; ----------------------------------------------------------------------------
; selftest_countdown_loop (ROM: 453Fh, FB84:0CFFh)
; ----------------------------------------------------------------------------
selftest_countdown_loop:
    STI                                                      ; [0CFF: FB]
    NOP                                                      ; [0D00: 90]
    CLI                                                      ; [0D01: FA]
    MOV     AX, [var_boot_status_flags]  ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [0D02: A1 2D 01]
    TEST    AX, 4000                                         ; [0D05: A9 00 40]
    JNZ     loc_0d43                                         ; [0D08: 75 39]
    INC     AL                                               ; [0D0A: FE C0]
    CMP     AL, 0B                                           ; [0D0C: 3C 0B]
    JC      loc_0d43                                         ; [0D0E: 72 33]
    TEST    AX, 1000                                         ; [0D10: A9 00 10]
    JNZ     start_bootloader_sequence                        ; [0D13: 75 13]
    MOV     DX, 000F                                         ; [0D15: BA 0F 00]
    CMP     AL, DL                                           ; [0D18: 3A C2]
    JC      loc_0d43                                         ; [0D1A: 72 27]
    XOR     AL, AL                                           ; [0D1C: 32 C0]
    PUSH    AX                                               ; [0D1E: 50]
    MOV     AX, 0078                                         ; [0D1F: B8 78 00]
    CALL    timer_tick_wait_ax                               ; [0D22: E8 A3 FE]
    POP     AX                                               ; [0D25: 58]
    JMPS    loc_0d43                                         ; [0D26: EB 1B]

; ----------------------------------------------------------------------------
; start_bootloader_sequence (ROM: 4568h, FB84:0D28h)
; ----------------------------------------------------------------------------
start_bootloader_sequence:
    MOV     AH, 01                                           ; [0D28: B4 01]
    MOV     AL, 15                                           ; [0D2A: B0 15]
    MOV     CL, FF                                           ; [0D2C: B1 FF]
    CALL    boot_setup_memory_params                         ; [0D2E: E8 0A 31]
    MOV     AX, 9000                                         ; [0D31: B8 00 90]
    OR      AX, 0100                                         ; [0D34: 0D 00 01]
    MOV     [var_boot_status_flags], AX  ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [0D37: A3 2D 01]
    CALL    clear_screen_or_cursor                           ; [0D3A: E8 82 F4]
    CALL    mute_sound_chip                                  ; [0D3D: E8 F6 06]
    JMPN    bootloader_main_entry                            ; [0D40: E9 BD 19]

loc_0d43:
    MOV     [var_boot_status_flags], AX  ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [0D43: A3 2D 01]
    CALL    selftest_check_keyboard                          ; [0D46: E8 C7 03]
    CALL    selftest_poll_devices                            ; [0D49: E8 24 07]
    CALL    cursor_blink_handler                             ; [0D4C: E8 05 06]
    JMPS    selftest_countdown_loop                          ; [0D4F: EB AE]

; ----------------------------------------------------------------------------
; ascii_hex_digits_table (ROM: 4591h, FB84:0D51h)
; ASCII heksadecimale cifre opslagstabel (FB84:0D8D, FB84:22EC)
; ----------------------------------------------------------------------------
ascii_hex_digits_table:
    DB  '0123456789ABCDEF'  ; [0D51h]

; ----------------------------------------------------------------------------
; snooper_read_hex_input (ROM: 45A1h, FB84:0D61h)
; ----------------------------------------------------------------------------
snooper_read_hex_input:
    PUSH    BX                                               ; [0D61: 53]
    PUSH    CX                                               ; [0D62: 51]
    PUSH    DX                                               ; [0D63: 52]
    PUSH    SI                                               ; [0D64: 56]
    MOV     DI, FFFF                                         ; [0D65: BF FF FF]
    MOV     CH, 04                                           ; [0D68: B5 04]
    MOV     CL, 04                                           ; [0D6A: B1 04]
    MOV     DX, 0000                                         ; [0D6C: BA 00 00]
    MOV     BX, ascii_hex_digits_table                      ; [0D6F: BB 51 0D]
loc_0d72:
    PUSH    DX                                               ; [0D72: 52]
    CALL    read_key_poll                                    ; [0D73: E8 5D F6]
    MOV     SI, 0000                                         ; [0D76: BE 00 00]
    MOV     DL, 00                                           ; [0D79: B2 00]
    CMP     AL, 58                                           ; [0D7B: 3C 58]
    JNZ     loc_0d8d                                         ; [0D7D: 75 0E]
    POP     DX                                               ; [0D7F: 5A]
    SHR     DX, CL                                           ; [0D80: D3 EA]
    AND     DX, FFF0                                         ; [0D82: 81 E2 F0 FF]
    INC     CH                                               ; [0D86: FE C5]
    CALL    conout_char                                      ; [0D88: E8 0D F5]
    JMPS    loc_0d72                                         ; [0D8B: EB E5]

loc_0d8d:
    MOV     DH, BYTE [CS:BX+SI+0000]                         ; [0D8D: 2E 8A B0 00 00]
    CMP     AL, DH                                           ; [0D92: 3A C6]
    JZ      loc_0db0                                         ; [0D94: 74 1A]
    INC     SI                                               ; [0D96: 46]
    INC     DL                                               ; [0D97: FE C2]
    CMP     DL, 10                                           ; [0D99: 80 FA 10]
    JNZ     loc_0d8d                                         ; [0D9C: 75 EF]
    MOV     AH, CH                                           ; [0D9E: 8A E5]
    MOV     DI, AX                                           ; [0DA0: 8B F8]
    MOV     AL, 20                                           ; [0DA2: B0 20]
loc_0da4:
    CALL    conout_char                                      ; [0DA4: E8 F1 F4]
    DEC     CH                                               ; [0DA7: FE CD]
    JNZ     loc_0da4                                         ; [0DA9: 75 F9]
    POP     DX                                               ; [0DAB: 5A]
    SHR     DX, CL                                           ; [0DAC: D3 EA]
    JMPS    loc_0dc0                                         ; [0DAE: EB 10]

loc_0db0:
    CALL    conout_char                                      ; [0DB0: E8 E5 F4]
    MOV     AL, DL                                           ; [0DB3: 8A C2]
    POP     DX                                               ; [0DB5: 5A]
    ADD     DL, AL                                           ; [0DB6: 02 D0]
    DEC     CH                                               ; [0DB8: FE CD]
    JZ      loc_0dc0                                         ; [0DBA: 74 04]
    SHL     DX, CL                                           ; [0DBC: D3 E2]
    JMPS    loc_0d72                                         ; [0DBE: EB B2]

loc_0dc0:
    MOV     AX, DX                                           ; [0DC0: 8B C2]
    POP     SI                                               ; [0DC2: 5E]
    POP     DX                                               ; [0DC3: 5A]
    POP     CX                                               ; [0DC4: 59]
    POP     BX                                               ; [0DC5: 5B]
    RETN                                                     ; [0DC6: C3]

; ----------------------------------------------------------------------------
; snooper_main_loop (ROM: 4607h, FB84:0DC7h)
; ----------------------------------------------------------------------------
snooper_main_loop:
    PUSH    DS                                               ; [0DC7: 1E]
    PUSH    AX                                               ; [0DC8: 50]
    PUSH    BX                                               ; [0DC9: 53]
    PUSH    CX                                               ; [0DCA: 51]
    PUSH    DX                                               ; [0DCB: 52]
    PUSH    SI                                               ; [0DCC: 56]
    PUSH    DI                                               ; [0DCD: 57]
    PUSH    BP                                               ; [0DCE: 55]
    MOV     AX, str_snooper_commands                        ; [0DCF: B8 B8 22]
    MOV     CX, 000C                                         ; [0DD2: B9 0C 00]
    CALL    print_string_es_ax                               ; [0DD5: E8 D4 F5]
loc_0dd8:
    MOV     BX, str_snooper_command_list                                         ; [0DD8: BB D7 22]
loc_0ddb:
    MOV     AL, BYTE [ES:BX]                                 ; [0DDB: 26 8A 07]
    CMP     AL, FF                                           ; [0DDE: 3C FF]
    JZ      loc_0de8                                         ; [0DE0: 74 06]
    CALL    conout_char                                      ; [0DE2: E8 B3 F4]
    INC     BX                                               ; [0DE5: 43]
    JMPS    loc_0ddb                                         ; [0DE6: EB F3]

loc_0de8:
    CALL    read_key_poll                                    ; [0DE8: E8 E8 F5]
    CALL    conout_char                                      ; [0DEB: E8 AA F4]
loc_0dee:
    MOV     SI, AX                                           ; [0DEE: 8B F0]
    CMP     AL, 4E                                           ; [0DF0: 3C 4E]
    JZ      loc_0e4f                                         ; [0DF2: 74 5B]
    CMP     AL, 4D                                           ; [0DF4: 3C 4D]
    JZ      loc_0e4f                                         ; [0DF6: 74 57]
    CMP     AL, 49                                           ; [0DF8: 3C 49]
    JZ      loc_0e07                                         ; [0DFA: 74 0B]
    CMP     AL, 4F                                           ; [0DFC: 3C 4F]
    JZ      loc_0e07                                         ; [0DFE: 74 07]
    CMP     AL, 58                                           ; [0E00: 3C 58]
    JNZ     loc_0dd8                                         ; [0E02: 75 D4]
    JMPN    loc_0f71                                         ; [0E04: E9 6A 01]

loc_0e07:
    CALL    wait_key_press                                   ; [0E07: E8 BF F5]
    MOV     AX, str_snooper_mem_port_hdr                                         ; [0E0A: B8 66 23]
    MOV     CX, 0006                                         ; [0E0D: B9 06 00]
    CALL    print_string_es_ax                               ; [0E10: E8 99 F5]
    CALL    snooper_read_hex_input                           ; [0E13: E8 4B FF]
    MOV     CX, DI                                           ; [0E16: 8B CF]
    CMP     CH, 04                                           ; [0E18: 80 FD 04]
    JZ      loc_0e4c                                         ; [0E1B: 74 2F]
    MOV     DX, AX                                           ; [0E1D: 8B D0]
    MOV     AX, str_snooper_mem_data_hdr                                         ; [0E1F: B8 6C 23]
    MOV     CX, 0007                                         ; [0E22: B9 07 00]
    CALL    print_string_es_ax                               ; [0E25: E8 84 F5]
    MOV     AX, SI                                           ; [0E28: 8B C6]
    CMP     AL, 49                                           ; [0E2A: 3C 49]
    JZ      loc_0e3b                                         ; [0E2C: 74 0D]
    CALL    snooper_read_hex_input                           ; [0E2E: E8 30 FF]
    MOV     CX, DI                                           ; [0E31: 8B CF]
    CMP     CH, 04                                           ; [0E33: 80 FD 04]
    JZ      loc_0e4c                                         ; [0E36: 74 14]
    OUT     DX, AX                                           ; [0E38: EF]
    JMPS    loc_0e3f                                         ; [0E39: EB 04]

loc_0e3b:
    IN      AX, DX                                           ; [0E3B: ED]
    CALL    conout_hex_word                                  ; [0E3C: E8 06 F5]
loc_0e3f:
    CALL    read_key_poll                                    ; [0E3F: E8 91 F5]
    CALL    conout_char                                      ; [0E42: E8 53 F4]
    CMP     AL, 2C                                           ; [0E45: 3C 2C]
    JZ      loc_0e07                                         ; [0E47: 74 BE]
    JMPN    loc_0dee                                         ; [0E49: E9 A2 FF]

loc_0e4c:
    JMPN    loc_0dd8                                         ; [0E4C: E9 89 FF]

loc_0e4f:
    CALL    wait_key_press                                   ; [0E4F: E8 77 F5]
    MOV     AX, str_snooper_mem_segm_hdr                                         ; [0E52: B8 73 23]
    MOV     CX, 0006                                         ; [0E55: B9 06 00]
    CALL    print_string_es_ax                               ; [0E58: E8 51 F5]
    CALL    snooper_read_hex_input                           ; [0E5B: E8 03 FF]
    MOV     CX, DI                                           ; [0E5E: 8B CF]
    CMP     CH, 04                                           ; [0E60: 80 FD 04]
    JZ      loc_0e4c                                         ; [0E63: 74 E7]
    MOV     DS, AX                                           ; [0E65: 8E D8]
    MOV     AX, str_err_fld_addr                            ; [0E67: B8 CD 23]
    MOV     CX, 0008                                         ; [0E6A: B9 08 00]
    CALL    print_string_es_ax                               ; [0E6D: E8 3C F5]
    CALL    snooper_read_hex_input                           ; [0E70: E8 EE FE]
    MOV     CX, DI                                           ; [0E73: 8B CF]
    CMP     CH, 04                                           ; [0E75: 80 FD 04]
    JZ      loc_0e4c                                         ; [0E78: 74 D2]
    MOV     BX, AX                                           ; [0E7A: 8B D8]
loc_0e7c:
    MOV     DH, 14                                           ; [0E7C: B6 14]
    CALL    wait_key_press                                   ; [0E7E: E8 48 F5]
loc_0e81:
    CALL    wait_key_press                                   ; [0E81: E8 45 F5]
    MOV     BP, 6400                                         ; [0E84: BD 00 64]
    MOV     AX, DS                                           ; [0E87: 8C D8]
    CALL    conout_hex_word                                  ; [0E89: E8 B9 F4]
    MOV     AL, 3A                                           ; [0E8C: B0 3A]
    CALL    conout_char                                      ; [0E8E: E8 07 F4]
    MOV     AX, BX                                           ; [0E91: 8B C3]
    CALL    conout_hex_word                                  ; [0E93: E8 AF F4]
    MOV     AL, 3D                                           ; [0E96: B0 3D]
    CALL    conout_char                                      ; [0E98: E8 FD F3]
    MOV     DL, 05                                           ; [0E9B: B2 05]
loc_0e9d:
    LOCK MOV AL, BYTE [BX]                                   ; [0E9D: F0 8A 07]
    LOCK MOV AL, BYTE [BX]                                   ; [0EA0: F0 8A 07]
    LOCK MOV AL, BYTE [BX]                                   ; [0EA3: F0 8A 07]
    LOCK MOV AH, BYTE [BX+01]                                ; [0EA6: F0 8A 67 01]
    LOCK MOV AH, BYTE [BX+01]                                ; [0EAA: F0 8A 67 01]
    LOCK MOV AH, BYTE [BX+01]                                ; [0EAE: F0 8A 67 01]
    PUSH    AX                                               ; [0EB2: 50]
    CALL    conout_hex_word                                  ; [0EB3: E8 8F F4]
    MOV     AL, 2F                                           ; [0EB6: B0 2F]
    CALL    conout_char                                      ; [0EB8: E8 DD F3]
    POP     AX                                               ; [0EBB: 58]
    CMP     AL, 7F                                           ; [0EBC: 3C 7F]
    JNC     loc_0ec4                                         ; [0EBE: 73 04]
    CMP     AL, 20                                           ; [0EC0: 3C 20]
    JNC     loc_0ec6                                         ; [0EC2: 73 02]
loc_0ec4:
    MOV     AL, 2E                                           ; [0EC4: B0 2E]
loc_0ec6:
    PUSH    DS                                               ; [0EC6: 1E]
    MOV     CX, WORD [CS:ram_segment_base]                   ; [0EC7: 2E 8B 0E 02 00]
    MOV     DS, CX                                           ; [0ECC: 8E D9]
    MOV     BYTE [DS:BP+00], AL                              ; [0ECE: 3E 88 46 00]
    INC     BP                                               ; [0ED2: 45]
    POP     DS                                               ; [0ED3: 1F]
    XCHG    AL, AH                                           ; [0ED4: 86 E0]
    CMP     AL, 7F                                           ; [0ED6: 3C 7F]
    JNC     loc_0ede                                         ; [0ED8: 73 04]
    CMP     AL, 20                                           ; [0EDA: 3C 20]
    JNC     loc_0ee0                                         ; [0EDC: 73 02]
loc_0ede:
    MOV     AL, 2E                                           ; [0EDE: B0 2E]
loc_0ee0:
    PUSH    DS                                               ; [0EE0: 1E]
    MOV     CX, WORD [CS:ram_segment_base]                   ; [0EE1: 2E 8B 0E 02 00]
    MOV     DS, CX                                           ; [0EE6: 8E D9]
    MOV     BYTE [DS:BP+00], AL                              ; [0EE8: 3E 88 46 00]
    INC     BP                                               ; [0EEC: 45]
    POP     DS                                               ; [0EED: 1F]
    MOV     AL, 20                                           ; [0EEE: B0 20]
    MOV     CX, 0006                                         ; [0EF0: B9 06 00]
loc_0ef3:
    CALL    conout_char                                      ; [0EF3: E8 A2 F3]
    MOV     AX, SI                                           ; [0EF6: 8B C6]
    CMP     AL, 4E                                           ; [0EF8: 3C 4E]
    JNZ     loc_0f29                                         ; [0EFA: 75 2D]
    CALL    snooper_read_hex_input                           ; [0EFC: E8 62 FE]
    MOV     CX, DI                                           ; [0EFF: 8B CF]
    CMP     CH, 04                                           ; [0F01: 80 FD 04]
    JZ      loc_0f12                                         ; [0F04: 74 0C]
    LOCK MOV BYTE [BX], AL                                   ; [0F06: F0 88 07]
    LOCK MOV BYTE [BX+01], AH                                ; [0F09: F0 88 67 01]
    CMP     CL, FF                                           ; [0F0D: 80 F9 FF]
    JZ      loc_0f18                                         ; [0F10: 74 06]
loc_0f12:
    MOV     AX, CX                                           ; [0F12: 8B C1]
    CMP     AL, 2C                                           ; [0F14: 3C 2C]
    JNZ     loc_0f6e                                         ; [0F16: 75 56]
loc_0f18:
    MOV     AL, 20                                           ; [0F18: B0 20]
    CALL    conout_char                                      ; [0F1A: E8 7B F3]
    INC     BX                                               ; [0F1D: 43]
    INC     BX                                               ; [0F1E: 43]
    DEC     DL                                               ; [0F1F: FE CA]
    JZ      loc_0f26                                         ; [0F21: 74 03]
    JMPN    loc_0e9d                                         ; [0F23: E9 77 FF]

loc_0f26:
    JMPN    loc_0e81                                         ; [0F26: E9 58 FF]

loc_0f29:
    MOV     AL, 20                                           ; [0F29: B0 20]
    LOOP    loc_0ef3                                         ; [0F2B: E2 C6]
    INC     BX                                               ; [0F2D: 43]
    INC     BX                                               ; [0F2E: 43]
    DEC     DL                                               ; [0F2F: FE CA]
    JZ      loc_0f36                                         ; [0F31: 74 03]
    JMPN    loc_0e9d                                         ; [0F33: E9 67 FF]

loc_0f36:
    MOV     AL, 20                                           ; [0F36: B0 20]
    CALL    conout_char                                      ; [0F38: E8 5D F3]
    MOV     AL, 3C                                           ; [0F3B: B0 3C]
    CALL    conout_char                                      ; [0F3D: E8 58 F3]
    PUSH    DS                                               ; [0F40: 1E]
    MOV     AX, [CS:ram_segment_base]                        ; [0F41: 2E A1 02 00]
    MOV     DS, AX                                           ; [0F45: 8E D8]
    MOV     CX, 000A                                         ; [0F47: B9 0A 00]
    MOV     BP, 6400                                         ; [0F4A: BD 00 64]
loc_0f4d:
    MOV     AL, BYTE [DS:BP+00]                              ; [0F4D: 3E 8A 46 00]
    CALL    conout_char                                      ; [0F51: E8 44 F3]
    INC     BP                                               ; [0F54: 45]
    LOOP    loc_0f4d                                         ; [0F55: E2 F6]
    POP     DS                                               ; [0F57: 1F]
    MOV     AL, 3E                                           ; [0F58: B0 3E]
    CALL    conout_char                                      ; [0F5A: E8 3B F3]
    DEC     DH                                               ; [0F5D: FE CE]
    JNZ     loc_0f26                                         ; [0F5F: 75 C5]
    CALL    read_key_poll                                    ; [0F61: E8 6F F4]
    CALL    conout_char                                      ; [0F64: E8 31 F3]
    CMP     AL, 2C                                           ; [0F67: 3C 2C]
    JNZ     loc_0f6e                                         ; [0F69: 75 03]
    JMPN    loc_0e7c                                         ; [0F6B: E9 0E FF]

loc_0f6e:
    JMPN    loc_0dee                                         ; [0F6E: E9 7D FE]

loc_0f71:
    CALL    wait_key_press                                   ; [0F71: E8 55 F4]
    MOV     AX, str_snooper_exit_hdr                                         ; [0F74: B8 C4 22]
    MOV     CX, FFFF                                         ; [0F77: B9 FF FF]
    CALL    print_string_es_ax                               ; [0F7A: E8 2F F4]
    POP     BP                                               ; [0F7D: 5D]
    POP     DI                                               ; [0F7E: 5F]
    POP     SI                                               ; [0F7F: 5E]
    POP     DX                                               ; [0F80: 5A]
    POP     CX                                               ; [0F81: 59]
    POP     BX                                               ; [0F82: 5B]
    POP     AX                                               ; [0F83: 58]
    POP     DS                                               ; [0F84: 1F]
    RETN                                                     ; [0F85: C3]

; ----------------------------------------------------------------------------
; decimal_base_ten_const (ROM: 47C6h, FB84:0F86h)
; Inline konstant 10 decimal efter RETN instruktion (FB84:0FAC, FB84:0FC2)
; ----------------------------------------------------------------------------
decimal_base_ten_const:
    DW  0000Ah                       ; [0F86h] 10 decimal (div/mul base)
; ----------------------------------------------------------------------------
; prompt_decimal_input (ROM: 47C8h, FB84:0F88h)
; Udskriver prompt (ES:AX) + standardvaerdi BX og indlaeser decimaltal til CR
; ----------------------------------------------------------------------------
prompt_decimal_input:
    PUSH    DX                                               ; [0F88: 52]
    PUSH    BX                                               ; [0F89: 53]
    CALL    print_string_es_ax                               ; [0F8A: E8 1F F4]
    MOV     AX, BX                                           ; [0F8D: 8B C3]
    CALL    conout_dec_word                                         ; [0F8F: E8 F9 F3]
    MOV     AL, 2F                                           ; [0F92: B0 2F]
    CALL    conout_char                                      ; [0F94: E8 01 F3]
    MOV     DX, 0000                                         ; [0F97: BA 00 00]
    MOV     CX, DX                                           ; [0F9A: 8B CA]
loc_0f9c:
    CALL    read_key_poll                                    ; [0F9C: E8 34 F4]
    CMP     AL, 0D                                           ; [0F9F: 3C 0D]
    JZ      loc_0fdd                                         ; [0FA1: 74 3A]
    CALL    conout_char                                      ; [0FA3: E8 F2 F2]
    CMP     AL, 58                                           ; [0FA6: 3C 58]
    JNZ     loc_0fb7                                         ; [0FA8: 75 0D]
    MOV     AX, CX                                           ; [0FAA: 8B C1]
    DIV     WORD [CS:decimal_base_ten_const]                 ; [0FAC: 2E F7 36 86 0F]
    MOV     CX, AX                                           ; [0FB1: 8B C8]
    MOV     BX, AX                                           ; [0FB3: 8B D8]
    JMPS    loc_0f9c                                         ; [0FB5: EB E5]

loc_0fb7:
    CMP     AL, 30                                           ; [0FB7: 3C 30]
    JC      loc_0f9c                                         ; [0FB9: 72 E1]
    CMP     AL, 3A                                           ; [0FBB: 3C 3A]
    JNC     loc_0f9c                                         ; [0FBD: 73 DD]
    PUSH    AX                                               ; [0FBF: 50]
    MOV     AX, CX                                           ; [0FC0: 8B C1]
    MUL     WORD [CS:decimal_base_ten_const]                 ; [0FC2: 2E F7 26 86 0F]
    MOV     CX, AX                                           ; [0FC7: 8B C8]
    POP     AX                                               ; [0FC9: 58]
    JC      loc_0fd5                                         ; [0FCA: 72 09]
    SUB     AL, 30                                           ; [0FCC: 2C 30]
    CBW                                                      ; [0FCE: 98]
    ADD     CX, AX                                           ; [0FCF: 03 C8]
    MOV     BX, CX                                           ; [0FD1: 8B D9]
    JNC     loc_0f9c                                         ; [0FD3: 73 C7]
loc_0fd5:
    MOV     BX, FFFF                                         ; [0FD5: BB FF FF]
    MOV     AL, 3F                                           ; [0FD8: B0 3F]
    CALL    conout_char                                      ; [0FDA: E8 BB F2]
loc_0fdd:
    CALL    wait_key_press                                   ; [0FDD: E8 E9 F3]
    MOV     AX, BX                                           ; [0FE0: 8B C3]
    POP     BX                                               ; [0FE2: 5B]
    POP     DX                                               ; [0FE3: 5A]
    RETN                                                     ; [0FE4: C3]

; ----------------------------------------------------------------------------
; prompt_yes_no_flag (ROM: 4825h, FB84:0FE5h)
; Udskriver parametertekst + <Y/N> og opdaterer bit BX i var_boot_status_flags
; ----------------------------------------------------------------------------
prompt_yes_no_flag:
    CALL    print_string_es_ax                               ; [0FE5: E8 C4 F3]
    MOV     AX, str_drive_prompt_query                                         ; [0FE8: B8 0D 24]
    MOV     CX, 000A                                         ; [0FEB: B9 0A 00]
    CALL    print_string_es_ax                               ; [0FEE: E8 BB F3]
    MOV     AX, [var_boot_status_flags]  ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [0FF1: A1 2D 01]
    MOV     AL, 59                                           ; [0FF4: B0 59]
    AND     AH, BH                                           ; [0FF6: 22 E7]
    JNZ     loc_0ffc                                         ; [0FF8: 75 02]
    MOV     AL, 4E                                           ; [0FFA: B0 4E]
loc_0ffc:
    CALL    conout_char                                      ; [0FFC: E8 99 F2]
    MOV     AL, 2F                                           ; [0FFF: B0 2F]
    CALL    conout_char                                      ; [1001: E8 94 F2]
    CALL    read_key_poll                                    ; [1004: E8 CC F3]
    CALL    conout_char                                      ; [1007: E8 8E F2]
    MOV     CX, WORD [var_boot_status_flags] ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [100A: 8B 0E 2D 01]
    CMP     AL, 59                                           ; [100E: 3C 59]
    JNZ     loc_1016                                         ; [1010: 75 04]
    OR      CH, BH                                           ; [1012: 0A EF]
    JMPS    loc_101e                                         ; [1014: EB 08]

loc_1016:
    CMP     AL, 4E                                           ; [1016: 3C 4E]
    JNZ     loc_1022                                         ; [1018: 75 08]
    NOT     BH                                               ; [101A: F6 D7]
    AND     CH, BH                                           ; [101C: 22 EF]
loc_101e:
    MOV     WORD [var_boot_status_flags], CX ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [101E: 89 0E 2D 01]
loc_1022:
    CALL    wait_key_press                                   ; [1022: E8 A4 F3]
    RETN                                                     ; [1025: C3]

; ----------------------------------------------------------------------------
; menu_change_parameters (ROM: 4866h, FB84:1026h)
; Selftest menupunkt <3>: aendr fejlstyrings- og testparametre
; ----------------------------------------------------------------------------
menu_change_parameters:
    PUSH    AX                                               ; [1026: 50]
    PUSH    BX                                               ; [1027: 53]
    PUSH    CX                                               ; [1028: 51]
    MOV     AX, str_param_menu_title                                         ; [1029: B8 17 24]
    MOV     CX, FFFF                                         ; [102C: B9 FF FF]
    CALL    print_string_es_ax                               ; [102F: E8 7A F3]
    MOV     AX, str_selftest_opt_halt                                         ; [1032: B8 27 24]
    MOV     CX, 0015                                         ; [1035: B9 15 00]
    MOV     BX, 8000                                         ; [1038: BB 00 80]
    CALL    prompt_yes_no_flag                                         ; [103B: E8 A7 FF]
    MOV     AX, str_selftest_opt_loop                                         ; [103E: B8 3C 24]
    MOV     CX, 0015                                         ; [1041: B9 15 00]
    MOV     BX, 4000                                         ; [1044: BB 00 40]
    CALL    prompt_yes_no_flag                                         ; [1047: E8 9B FF]
    MOV     AX, str_selftest_opt_boot                                         ; [104A: B8 51 24]
    MOV     CX, 0015                                         ; [104D: B9 15 00]
    MOV     BX, 1000                                         ; [1050: BB 00 10]
    CALL    prompt_yes_no_flag                                         ; [1053: E8 8F FF]
    MOV     AX, str_selftest_opt_nostatus                                         ; [1056: B8 66 24]
    MOV     CX, 0015                                         ; [1059: B9 15 00]
    MOV     BX, 0800                                         ; [105C: BB 00 08]
    CALL    prompt_yes_no_flag                                         ; [105F: E8 83 FF]
    MOV     AX, str_selftest_opt_nodata                                         ; [1062: B8 7B 24]
    MOV     CX, 0015                                         ; [1065: B9 15 00]
    MOV     BX, 0400                                         ; [1068: BB 00 04]
    CALL    prompt_yes_no_flag                                         ; [106B: E8 77 FF]
loc_106e:
    MOV     BX, WORD [var_boot_status_flags] ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [106E: 8B 1E 2D 01]
    PUSH    BX                                               ; [1072: 53]
    AND     BX, 00FF                                         ; [1073: 81 E3 FF 00]
    MOV     AX, 2491                                         ; [1077: B8 91 24]
    MOV     CX, 000A                                         ; [107A: B9 0A 00]
    CALL    prompt_decimal_input                                         ; [107D: E8 08 FF]
    POP     BX                                               ; [1080: 5B]
    CMP     AX, 000F                                         ; [1081: 3D 0F 00]
    JC      loc_108d                                         ; [1084: 72 07]
    MOV     AL, 07                                           ; [1086: B0 07]
    CALL    print_selftest_error_msg                                         ; [1088: E8 12 00]
    JMPS    loc_106e                                         ; [108B: EB E1]

loc_108d:
    MOV     BL, AL                                           ; [108D: 8A D8]
    MOV     WORD [var_boot_status_flags], BX ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [108F: 89 1E 2D 01]
    MOV     WORD [var_kbd_shift_state], 0000                 ; [1093: C7 06 30 01 00 00]
    POP     CX                                               ; [1099: 59]
    POP     BX                                               ; [109A: 5B]
    POP     AX                                               ; [109B: 58]
    RETN                                                     ; [109C: C3]

; ----------------------------------------------------------------------------
; print_selftest_error_msg (ROM: 48DDh, FB84:109Dh)
; Slaar fejlkode AL op i diag_error_code_table og udskriver fejltekst + detaljer
; ----------------------------------------------------------------------------
print_selftest_error_msg:
    PUSH    BX                                               ; [109D: 53]
    PUSH    CX                                               ; [109E: 51]
    PUSH    BP                                               ; [109F: 55]
    PUSH    SI                                               ; [10A0: 56]
    MOV     BX, diag_error_code_table                       ; [10A1: BB 83 26]
    MOV     SI, 0003                                         ; [10A4: BE 03 00]
loc_10a7:
    CMP     AL, BYTE [ES:BX]                                 ; [10A7: 26 3A 07]
    JZ      loc_10b0                                         ; [10AA: 74 04]
    ADD     BX, SI                                           ; [10AC: 03 DE]
    JMPS    loc_10a7                                         ; [10AE: EB F7]

loc_10b0:
    INC     BX                                               ; [10B0: 43]
    MOV     BP, WORD [ES:BX]                                 ; [10B1: 26 8B 2F]
    MOV     CH, 00                                           ; [10B4: B5 00]
    MOV     CL, BYTE [ES:BP+00]                              ; [10B6: 26 8A 4E 00]
    MOV     SI, CX                                           ; [10BA: 8B F1]
    INC     BP                                               ; [10BC: 45]
    MOV     AX, BP                                           ; [10BD: 8B C5]
    CALL    print_string_es_ax                               ; [10BF: E8 EA F2]
    MOV     AL, BYTE [ES:BP+SI]                              ; [10C2: 26 8A 02]
    CMP     AL, FF                                           ; [10C5: 3C FF]
    JZ      loc_10cc                                         ; [10C7: 74 03]
    CALL    print_error_detail_field                                         ; [10C9: E8 08 00]
loc_10cc:
    POP     SI                                               ; [10CC: 5E]
    CALL    wait_key_press                                   ; [10CD: E8 F9 F2]
    POP     BP                                               ; [10D0: 5D]
    POP     CX                                               ; [10D1: 59]
    POP     BX                                               ; [10D2: 5B]
    RETN                                                     ; [10D3: C3]

; ----------------------------------------------------------------------------
; print_error_detail_field (ROM: 4914h, FB84:10D4h)
; Slaar feltindeks AL op i diag_test_menu_config (260Ah) og udskriver feltnavn + hex
; ----------------------------------------------------------------------------
print_error_detail_field:
    PUSH    BP                                               ; [10D4: 55]
    PUSH    BX                                               ; [10D5: 53]
    PUSH    CX                                               ; [10D6: 51]
    PUSH    SI                                               ; [10D7: 56]
loc_10d8:
    XOR     AH, AH                                           ; [10D8: 32 E4]
    MOV     CX, AX                                           ; [10DA: 8B C8]
    MOV     BX, diag_test_menu_config                       ; [10DC: BB 0A 26]
    MOV     SI, 0005                                         ; [10DF: BE 05 00]
loc_10e2:
    ADD     BX, SI                                           ; [10E2: 03 DE]
    LOOP    loc_10e2                                         ; [10E4: E2 FC]
    SUB     BX, SI                                           ; [10E6: 2B DE]
    MOV     AX, WORD [ES:BX]                                 ; [10E8: 26 8B 07]
    MOV     CX, 0008                                         ; [10EB: B9 08 00]
    CALL    print_string_es_ax                               ; [10EE: E8 BB F2]
    ADD     BX, +02                                          ; [10F1: 83 C3 02]
    MOV     SI, WORD [ES:BX]                                 ; [10F4: 26 8B 37]
    LEA     BP, WORD [var_selftest_error_subcode]            ; [10F7: 8D 2E 21 01]
    MOV     AX, WORD [DS:BP+SI]                              ; [10FB: 3E 8B 02]
    CALL    conout_hex_word                                  ; [10FE: E8 44 F2]
    ADD     BX, +02                                          ; [1101: 83 C3 02]
    MOV     AL, BYTE [ES:BX]                                 ; [1104: 26 8A 07]
    CMP     AL, FF                                           ; [1107: 3C FF]
    JNZ     loc_10d8                                         ; [1109: 75 CD]
    POP     SI                                               ; [110B: 5E]
    POP     CX                                               ; [110C: 59]
    POP     BX                                               ; [110D: 5B]
    POP     BP                                               ; [110E: 5D]
    RETN                                                     ; [110F: C3]

; ----------------------------------------------------------------------------
; selftest_check_keyboard (ROM: 4950h, FB84:1110h)
; ----------------------------------------------------------------------------
selftest_check_keyboard:
    PUSH    AX                                               ; [1110: 50]
    PUSH    BX                                               ; [1111: 53]
    PUSH    CX                                               ; [1112: 51]
    CMP     BYTE [var_kbd_key_ready], FF ; Keyboard event flag (FFh = key pressed) ; [1113: 80 3E 32 01 FF]
    JNZ     loc_1173                                         ; [1118: 75 59]
    MOV     AL, [var_kbd_ascii_char]     ; Keyboard ASCII char buffer ; [111A: A0 33 01]
    CMP     AL, 20                                           ; [111D: 3C 20]
    JNZ     loc_1173                                         ; [111F: 75 52]
    OR      WORD [var_boot_status_flags], 2000 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1121: 81 0E 2D 01 00 20]
    CALL    clear_screen_or_cursor                           ; [1127: E8 95 F0]
loc_112a:
    CMP     AL, 35                                           ; [112A: 3C 35]
    JNZ     loc_1131                                         ; [112C: 75 03]
    CALL    menu_enter_snooper                               ; [112E: E8 47 10]
loc_1131:
    CMP     AL, 34                                           ; [1131: 3C 34]
    JNZ     loc_1138                                         ; [1133: 75 03]
    CALL    menu_show_hw_config                              ; [1135: E8 A6 01]
loc_1138:
    CMP     AL, 33                                           ; [1138: 3C 33]
    JNZ     loc_113f                                         ; [113A: 75 03]
    CALL    menu_change_parameters                                         ; [113C: E8 E7 FE]
loc_113f:
    CMP     AL, 32                                           ; [113F: 3C 32]
    JNZ     loc_1146                                         ; [1141: 75 03]
    CALL    snooper_main_loop                                ; [1143: E8 81 FC]
loc_1146:
    CMP     AL, 31                                           ; [1146: 3C 31]
    JNZ     loc_114d                                         ; [1148: 75 03]
    CALL    menu_list_of_tests                               ; [114A: E8 2F 00]
loc_114d:
    CMP     AL, 30                                           ; [114D: 3C 30]
    JZ      loc_1173                                         ; [114F: 74 22]
    MOV     BX, str_selftest_menu_body                                         ; [1151: BB BB 24]
loc_1154:
    MOV     AL, BYTE [ES:BX]                                 ; [1154: 26 8A 07]
    CMP     AL, FF                                           ; [1157: 3C FF]
    JZ      loc_1161                                         ; [1159: 74 06]
    CALL    conout_char                                      ; [115B: E8 3A F1]
    INC     BX                                               ; [115E: 43]
    JMPS    loc_1154                                         ; [115F: EB F3]

loc_1161:
    MOV     BYTE [var_kbd_key_ready], 00 ; Keyboard event flag (FFh = key pressed) ; [1161: C6 06 32 01 00]
    CALL    read_key_poll                                    ; [1166: E8 6A F2]
    CALL    conout_char                                      ; [1169: E8 2C F1]
    PUSH    AX                                               ; [116C: 50]
    CALL    wait_key_press                                   ; [116D: E8 59 F2]
    POP     AX                                               ; [1170: 58]
    JMPS    loc_112a                                         ; [1171: EB B7]

loc_1173:
    MOV     BYTE [var_kbd_key_ready], 00 ; Keyboard event flag (FFh = key pressed) ; [1173: C6 06 32 01 00]
    POP     CX                                               ; [1178: 59]
    POP     BX                                               ; [1179: 5B]
    POP     AX                                               ; [117A: 58]
    RETN                                                     ; [117B: C3]

; ----------------------------------------------------------------------------
; menu_list_of_tests (ROM: 49BCh, FB84:117Ch)
; ----------------------------------------------------------------------------
menu_list_of_tests:
    PUSH    AX                                               ; [117C: 50]
    PUSH    CX                                               ; [117D: 51]
    PUSH    BX                                               ; [117E: 53]
    PUSH    DX                                               ; [117F: 52]
    PUSH    BP                                               ; [1180: 55]
    PUSH    SI                                               ; [1181: 56]
    MOV     AX, str_selftest_list_title                                         ; [1182: B8 E5 24]
    MOV     CX, FFFF                                         ; [1185: B9 FF FF]
    CALL    print_string_es_ax                               ; [1188: E8 21 F2]
    MOV     CX, 000E                                         ; [118B: B9 0E 00]
loc_118e:
    MOV     AX, CX                                           ; [118E: 8B C1]
    CALL    conout_dec_word                                         ; [1190: E8 F8 F1]
    MOV     AL, 3D                                           ; [1193: B0 3D]
    CALL    conout_char                                      ; [1195: E8 00 F1]
    CMP     CX, +00                                          ; [1198: 83 F9 00]
    JZ      loc_11cd                                         ; [119B: 74 30]
    PUSH    CX                                               ; [119D: 51]
    MOV     BX, diag_test_descriptor_table                  ; [119E: BB 4B 26]
    MOV     SI, 0004                                         ; [11A1: BE 04 00]
loc_11a4:
    ADD     BX, SI                                           ; [11A4: 03 DE]
    LOOP    loc_11a4                                         ; [11A6: E2 FC]
    SUB     BX, SI                                           ; [11A8: 2B DE]
    MOV     AX, WORD [ES:BX]                                 ; [11AA: 26 8B 07]
    MOV     CX, WORD [ES:BX+02]                              ; [11AD: 26 8B 4F 02]
    DEC     CX                                               ; [11B1: 49]
    CALL    print_string_es_ax                               ; [11B2: E8 F7 F1]
    POP     CX                                               ; [11B5: 59]
    PUSH    CX                                               ; [11B6: 51]
    RCR     CX, 1                                            ; [11B7: D1 D9]
    JNC     loc_11c0                                         ; [11B9: 73 05]
    CALL    wait_key_press                                   ; [11BB: E8 0B F2]
    JMPS    loc_11c8                                         ; [11BE: EB 08]

loc_11c0:
    CALL    get_cursor_pos                                         ; [11C0: E8 A4 F0]
    MOV     AL, 28                                           ; [11C3: B0 28]
    CALL    set_cursor_pos                                   ; [11C5: E8 B1 F0]
loc_11c8:
    POP     CX                                               ; [11C8: 59]
    DEC     CX                                               ; [11C9: 49]
    JMPN    loc_118e                                         ; [11CA: E9 C1 FF]

loc_11cd:
    MOV     AX, str_memory_test_header                      ; [11CD: B8 FC 21]
    MOV     CX, 000C                                         ; [11D0: B9 0C 00]
    CALL    print_string_es_ax                               ; [11D3: E8 D6 F1]
    POP     SI                                               ; [11D6: 5E]
    POP     BP                                               ; [11D7: 5D]
    POP     DX                                               ; [11D8: 5A]
    POP     BX                                               ; [11D9: 5B]
    POP     CX                                               ; [11DA: 59]
    POP     AX                                               ; [11DB: 58]
    RETN                                                     ; [11DC: C3]

; ----------------------------------------------------------------------------
; detect_hardware_config (ROM: 4A1Dh, FB84:11DDh)
; Detekterer RAM-stoerrelse, NET, DPA-adapter og iSBX-controller til 0050h..0064h
; ----------------------------------------------------------------------------
detect_hardware_config:
    PUSH    AX                                               ; [11DD: 50]
    PUSH    BX                                               ; [11DE: 53]
    PUSH    CX                                               ; [11DF: 51]
    PUSH    DX                                               ; [11E0: 52]
    MOV     BX, 0050                                         ; [11E1: BB 50 00]
    MOV     CX, 0015                                         ; [11E4: B9 15 00]
loc_11e7:
    MOV     BYTE [BX], 00                                    ; [11E7: C6 07 00]
    INC     BX                                               ; [11EA: 43]
    LOOP    loc_11e7                                         ; [11EB: E2 FA]
    MOV     DX, io_ppi_porta             ; 8255 PPI Port A (Memory size, Cassette, iSBX) ; [11ED: BA 70 00]
    IN      AL, DX                                           ; [11F0: EC]
    MOV     AH, AL                                           ; [11F1: 8A E0]
    SHR     AL, 1                                            ; [11F3: D0 E8]
    SHR     AL, 1                                            ; [11F5: D0 E8]
    SHR     AL, 1                                            ; [11F7: D0 E8]
    AND     AL, 06                                           ; [11F9: 24 06]
    MOV     BX, 04C9                                         ; [11FB: BB C9 04]
    ADD     BL, AL                                           ; [11FE: 02 D8]
    MOV     DX, WORD [CS:BX+0000]                            ; [1200: 2E 8B 97 00 00]
    MOV     BX, 0050                                         ; [1205: BB 50 00]
    MOV     WORD [BX], 0000                                  ; [1208: C7 07 00 00]
    INC     BX                                               ; [120C: 43]
    INC     BX                                               ; [120D: 43]
    MOV     WORD [BX], DX                                    ; [120E: 89 17]
    INC     BX                                               ; [1210: 43]
    INC     BX                                               ; [1211: 43]
    MOV     WORD [BX], 8000                                  ; [1212: C7 07 00 80]
    INC     BX                                               ; [1216: 43]
    INC     BX                                               ; [1217: 43]
    MOV     WORD [BX], DX                                    ; [1218: 89 17]
    INC     BX                                               ; [121A: 43]
    INC     BX                                               ; [121B: 43]
    MOV     WORD [BX], 2000                                  ; [121C: C7 07 00 20]
    INC     BX                                               ; [1220: 43]
    INC     BX                                               ; [1221: 43]
    MOV     WORD [BX], 0003                                  ; [1222: C7 07 03 00]
    INC     BX                                               ; [1226: 43]
    INC     BX                                               ; [1227: 43]
    MOV     DX, io_ppi_portb             ; 8255 Port B bit 1: RTC type (0 = MM58167, 02h = CDP1879); 8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1) ; [1228: BA 72 00]
    IN      AL, DX                                           ; [122B: EC]
    MOV     AH, AL                                           ; [122C: 8A E0]
    MOV     DL, 02                                           ; [122E: B2 02]
    TEST    DL, AL                                           ; [1230: 84 C2]
    JNZ     loc_1237                                         ; [1232: 75 03]
    MOV     BYTE [BX], FF                                    ; [1234: C6 07 FF]
loc_1237:
    INC     BX                                               ; [1237: 43]
    RCR     DL, 1                                            ; [1238: D0 DA]
    TEST    DL, AL                                           ; [123A: 84 C2]
    JNZ     loc_1241                                         ; [123C: 75 03]
    MOV     BYTE [BX], FF                                    ; [123E: C6 07 FF]
loc_1241:
    INC     BX                                               ; [1241: 43]
    MOV     DX, io_ppi_porta             ; 8255 PPI Port A (Memory size, Cassette, iSBX) ; [1242: BA 70 00]
    IN      AL, DX                                           ; [1245: EC]
    TEST    AL, 02                                           ; [1246: A8 02]
    JNZ     loc_124d                                         ; [1248: 75 03]
    MOV     BYTE [BX], FF                                    ; [124A: C6 07 FF]
loc_124d:
    INC     BX                                               ; [124D: 43]
    TEST    AL, 40                                           ; [124E: A8 40]
    JNZ     loc_1255                                         ; [1250: 75 03]
    MOV     BYTE [BX], FF                                    ; [1252: C6 07 FF]
loc_1255:
    INC     BX                                               ; [1255: 43]
    INC     BX                                               ; [1256: 43]
    INC     BX                                               ; [1257: 43]
    MOV     AL, AH                                           ; [1258: 8A C4]
    MOV     CL, 05                                           ; [125A: B1 05]
    SHR     AL, CL                                           ; [125C: D2 E8]
    AND     AL, 03                                           ; [125E: 24 03]
    MOV     [var_floppy_motor_timer], AL                     ; [1260: A2 62 00]
    MOV     AL, 00                                           ; [1263: B0 00]
    MOV     [var_floppy_target_drive], AL                    ; [1265: A2 63 00]
    CMP     BYTE [var_hw_dpa_present], FF                  ; [1268: 80 3E 5F 00 FF]
    JNZ     loc_12cc                                         ; [126D: 75 5D]
    MOV     AX, 0007                                         ; [126F: B8 07 00]
    CALL    nvram_read_byte_al                               ; [1272: E8 45 29]
    TEST    AL, 80                                           ; [1275: A8 80]
    JZ      loc_1285                                         ; [1277: 74 0C]
    AND     AL, 03                                           ; [1279: 24 03]
    CMP     AL, 03                                           ; [127B: 3C 03]
    JZ      loc_1285                                         ; [127D: 74 06]
    MOV     [var_floppy_target_drive], AL                    ; [127F: A2 63 00]
    JMPN    loc_12cc                                         ; [1282: E9 47 00]

loc_1285:
    INC     BYTE [var_floppy_target_drive]                   ; [1285: FE 06 63 00]
    MOV     CX, C350                                         ; [1289: B9 50 C3]
loc_128c:
    MOV     DX, io_floppy_reserve_ack    ; Floppy Reserve / Acknowledge register ; [128C: BA 8E 02]
    MOV     AL, FF                       ; Floppy Reserve: Reserver diskettebus til selftest (FFh) ; [128F: B0 FF]
    OUT     DX, AL                                           ; [1291: EE]
    IN      AL, DX                                           ; [1292: EC]
    TEST    AL, 80                                           ; [1293: A8 80]
    JZ      loc_12a6                                         ; [1295: 74 0F]
    MOV     AX, 001E                                         ; [1297: B8 1E 00]
    CALL    busy_loop_delay_ax                               ; [129A: E8 21 F9]
    LOOP    loc_128c                                         ; [129D: E2 ED]
    MOV     DX, io_floppy_release        ; Floppy Release register ; [129F: BA 90 02]
    OUT     DX, AL                                           ; [12A2: EE]
    JMPN    loc_12cc                                         ; [12A3: E9 26 00]

loc_12a6:
    MOV     DX, io_floppy_ctrl           ; Floppy Control register (Motor 0/1, Drive sel, DDEN) ; [12A6: BA 88 02]
    MOV     AL, 47                       ; Floppy Control: Motor 0 ON, Drev B, DDEN, 2MHz ur (47h) ; [12A9: B0 47]
    OUT     DX, AL                                           ; [12AB: EE]
    MOV     CX, 0001                                         ; [12AC: B9 01 00]
loc_12af:
    MOV     DX, io_wd2797_status_cmd     ; WD2797 FDC Status / Command register ; [12AF: BA 80 02]
    IN      AL, DX                                           ; [12B2: EC]
    TEST    AL, 80                                           ; [12B3: A8 80]
    JNZ     loc_12bd                                         ; [12B5: 75 06]
loc_12b7:
    INC     BYTE [var_floppy_target_drive]                   ; [12B7: FE 06 63 00]
    JMPS    loc_12c4                                         ; [12BB: EB 07]

loc_12bd:
    PUSH    CX                                               ; [12BD: 51]
    CALL    fdc_wait_ready_timeout                           ; [12BE: E8 3B 27]
    POP     CX                                               ; [12C1: 59]
    JNC     loc_12b7                                         ; [12C2: 73 F3]
loc_12c4:
    MOV     DX, io_floppy_ctrl           ; Floppy Control register (Motor 0/1, Drive sel, DDEN) ; [12C4: BA 88 02]
    MOV     AL, 46                       ; Floppy Control: Motor 0 ON, Drev A, DDEN, 2MHz ur (46h) ; [12C7: B0 46]
    OUT     DX, AL                                           ; [12C9: EE]
    LOOP    loc_12af                                         ; [12CA: E2 E3]
loc_12cc:
    CALL    fdc_deselect_and_release                                         ; [12CC: E8 F7 26]
    MOV     BX, 0068                                         ; [12CF: BB 68 00]
    MOV     BYTE [BX], 00                                    ; [12D2: C6 07 00]
    INC     BX                                               ; [12D5: 43]
    MOV     BYTE [BX], 00                                    ; [12D6: C6 07 00]
    POP     DX                                               ; [12D9: 5A]
    POP     CX                                               ; [12DA: 59]
    POP     BX                                               ; [12DB: 5B]
    POP     AX                                               ; [12DC: 58]
    RETN                                                     ; [12DD: C3]

; ----------------------------------------------------------------------------
; menu_show_hw_config (ROM: 4B1Eh, FB84:12DEh)
; ----------------------------------------------------------------------------
menu_show_hw_config:
    PUSH    AX                                               ; [12DE: 50]
    PUSH    BX                                               ; [12DF: 53]
    PUSH    CX                                               ; [12E0: 51]
    MOV     AX, str_hw_config_data_header                                         ; [12E1: B8 6C 25]
    MOV     CX, FFFF                                         ; [12E4: B9 FF FF]
    CALL    print_string_es_ax                               ; [12E7: E8 C2 F0]
    MOV     CX, 0029                                         ; [12EA: B9 29 00]
loc_12ed:
    MOV     AL, 2D                                           ; [12ED: B0 2D]
    CALL    conout_char                                      ; [12EF: E8 A6 EF]
    LOOP    loc_12ed                                         ; [12F2: E2 F9]
    MOV     AX, str_selftest_error_halt                                         ; [12F4: B8 BD 23]
    MOV     CX, FFFF                                         ; [12F7: B9 FF FF]
    CALL    print_string_es_ax                               ; [12FA: E8 AF F0]
    MOV     BX, 0054                                         ; [12FD: BB 54 00]
    MOV     AX, WORD [BX+02]                                 ; [1300: 8B 47 02]
    MOV     CL, 06                                           ; [1303: B1 06]
    SHL     AX, CL                                           ; [1305: D3 E0]
    MOV     DX, WORD [BX]                                    ; [1307: 8B 17]
    MOV     CL, 0A                                           ; [1309: B1 0A]
    SHR     DX, CL                                           ; [130B: D3 EA]
    ADD     AX, DX                                           ; [130D: 03 C2]
    CALL    conout_dec_word                                         ; [130F: E8 79 F0]
    MOV     AX, str_hw_kb_yes_no                                         ; [1312: B8 99 25]
    MOV     CX, 000C                                         ; [1315: B9 0C 00]
    CMP     BYTE [var_hw_net_present], FF                ; [1318: 80 3E 5D 00 FF]
    JZ      loc_1321                                         ; [131D: 74 02]
    ADD     AX, CX                                           ; [131F: 03 C1]
loc_1321:
    CALL    print_string_es_ax                               ; [1321: E8 88 F0]
    MOV     AH, 00                                           ; [1324: B4 00]
    MOV     AX, str_hw_status_col2                                         ; [1326: B8 B1 25]
    MOV     CX, 000C                                         ; [1329: B9 0C 00]
    CMP     BYTE [var_hw_dpa_present], FF                  ; [132C: 80 3E 5F 00 FF]
    JZ      loc_1335                                         ; [1331: 74 02]
    ADD     AX, CX                                           ; [1333: 03 C1]
loc_1335:
    CALL    print_string_es_ax                               ; [1335: E8 74 F0]
    MOV     AX, str_hw_status_col2                                         ; [1338: B8 B1 25]
    MOV     CX, 000C                                         ; [133B: B9 0C 00]
    CMP     BYTE [var_hw_isbx_present], FF                    ; [133E: 80 3E 5E 00 FF]
    JZ      loc_1347                                         ; [1343: 74 02]
    ADD     AX, CX                                           ; [1345: 03 C1]
loc_1347:
    CALL    print_string_es_ax                               ; [1347: E8 62 F0]
    MOV     CX, 0006                                         ; [134A: B9 06 00]
    CALL    wait_key_press                                   ; [134D: E8 79 F0]
    POP     CX                                               ; [1350: 59]
    POP     BX                                               ; [1351: 5B]
    POP     AX                                               ; [1352: 58]
    RETN                                                     ; [1353: C3]

; ----------------------------------------------------------------------------
; cursor_blink_handler (ROM: 4B94h, FB84:1354h)
; ----------------------------------------------------------------------------
cursor_blink_handler:
    PUSH    AX                                               ; [1354: 50]
    PUSH    CX                                               ; [1355: 51]
    PUSH    DX                                               ; [1356: 52]
    CALL    mute_sound_chip                                  ; [1357: E8 DC 00]
    MOV     AL, [var_selftest_error_flags] ; Selftest error flags buffer ; [135A: A0 20 01]
    CMP     AL, 00                                           ; [135D: 3C 00]
    JNZ     loc_136d                                         ; [135F: 75 0C]
    MOV     AX, str_selftest_end_text                                         ; [1361: B8 C8 23]
    MOV     CX, FFFF                                         ; [1364: B9 FF FF]
    CALL    print_string_es_ax                               ; [1367: E8 42 F0]
    JMPN    loc_13fc                                         ; [136A: E9 8F 00]

loc_136d:
    CALL    print_selftest_error_msg                                         ; [136D: E8 2D FD]
    CALL    get_cursor_pos                                         ; [1370: E8 F4 EE]
    PUSH    AX                                               ; [1373: 50]
    PUSH    ES                                               ; [1374: 06]
    PUSH    BX                                               ; [1375: 53]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [1376: B8 00 30]
    MOV     ES, AX                                           ; [1379: 8E C0]
    MOV     BX, 5000                                         ; [137B: BB 00 50]
    MOV     WORD [ES:BX], 8E00                               ; [137E: 26 C7 07 00 8E]
    MOV     WORD [ES:BX+02], 0400                            ; [1383: 26 C7 47 02 00 04]
    POP     BX                                               ; [1389: 5B]
    POP     ES                                               ; [138A: 07]
    MOV     AL, 00                                           ; [138B: B0 00]
    MOV     AH, 30                                           ; [138D: B4 30]
    CALL    set_cursor_pos                                   ; [138F: E8 E7 EE]
    MOV     AX, str_selftest_error_indicator                                         ; [1392: B8 BF 23]
    MOV     CX, 0007                                         ; [1395: B9 07 00]
    CALL    print_string_es_ax                               ; [1398: E8 11 F0]
    MOV     AH, 00                                           ; [139B: B4 00]
    MOV     AL, [var_selftest_error_flags] ; Selftest error flags buffer ; [139D: A0 20 01]
    CALL    conout_dec_word                                         ; [13A0: E8 E8 EF]
    MOV     AL, 0D                                           ; [13A3: B0 0D]
    CALL    conout_char                                      ; [13A5: E8 F0 EE]
    MOV     AL, 0A                                           ; [13A8: B0 0A]
    CALL    conout_char                                      ; [13AA: E8 EB EE]
    POP     AX                                               ; [13AD: 58]
    CALL    set_cursor_pos                                   ; [13AE: E8 C8 EE]
    MOV     AX, [var_boot_status_flags]  ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [13B1: A1 2D 01]
    AND     AX, 8000                                         ; [13B4: 25 00 80]
    JZ      loc_13fc                                         ; [13B7: 74 43]
    MOV     AX, str_selftest_menu                           ; [13B9: B8 A4 24]
    MOV     CX, FFFF                                         ; [13BC: B9 FF FF]
    CALL    print_string_es_ax                               ; [13BF: E8 EA EF]
loc_13c2:
    STI                                                      ; [13C2: FB]
    CALL    beep_error_code_pattern                                         ; [13C3: E8 3F 00]
    CLI                                                      ; [13C6: FA]
    MOV     WORD [var_timer0_tick_count], 0000 ; Timer 0 tick counter (incremented by timer ISR) ; [13C7: C7 06 35 01 00 00]
loc_13cd:
    STI                                                      ; [13CD: FB]
    CMP     WORD [var_timer0_tick_count], 0258 ; Timer 0 tick counter (incremented by timer ISR) ; [13CE: 81 3E 35 01 58 02]
    CLI                                                      ; [13D4: FA]
    JNC     loc_13c2                                         ; [13D5: 73 EB]
    MOV     AL, [var_kbd_key_ready]      ; Keyboard event flag (FFh = key pressed) ; [13D7: A0 32 01]
    CMP     AL, FF                                           ; [13DA: 3C FF]
    JNZ     loc_13cd                                         ; [13DC: 75 EF]
    CMP     BYTE [var_kbd_ascii_char], 20 ; Keyboard ASCII char buffer ; [13DE: 80 3E 33 01 20]
    JNZ     loc_13cd                                         ; [13E3: 75 E8]
    CALL    selftest_check_keyboard                          ; [13E5: E8 28 FD]
    MOV     AX, [var_boot_status_flags]  ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [13E8: A1 2D 01]
    TEST    AX, 4000                                         ; [13EB: A9 00 40]
    JNZ     loc_13fc                                         ; [13EE: 75 0C]
    CMP     WORD [var_kbd_shift_state], +00                  ; [13F0: 83 3E 30 01 00]
    JNZ     loc_13fc                                         ; [13F5: 75 05]
    DEC     AL                                               ; [13F7: FE C8]
    MOV     [var_boot_status_flags], AX  ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [13F9: A3 2D 01]
loc_13fc:
    MOV     BYTE [var_selftest_error_flags], 00 ; Selftest error flags buffer ; [13FC: C6 06 20 01 00]
    POP     DX                                               ; [1401: 5A]
    POP     CX                                               ; [1402: 59]
    POP     AX                                               ; [1403: 58]
    RETN                                                     ; [1404: C3]

; ----------------------------------------------------------------------------
; beep_error_code_pattern (ROM: 4C45h, FB84:1405h)
; Afspiller bip-sekvens svarende til selftest-fejlkoden i var_selftest_error_flags
; ----------------------------------------------------------------------------
beep_error_code_pattern:
    PUSH    AX                                               ; [1405: 50]
    PUSH    BX                                               ; [1406: 53]
    PUSH    CX                                               ; [1407: 51]
    MOV     CH, 00                                           ; [1408: B5 00]
    MOV     CL, BYTE [var_selftest_error_flags] ; Selftest error flags buffer ; [140A: 8A 0E 20 01]
    MOV     BL, 01                                           ; [140E: B3 01]
loc_1410:
    CMP     BYTE [var_kbd_key_ready], FF ; Keyboard event flag (FFh = key pressed) ; [1410: 80 3E 32 01 FF]
    JZ      loc_1432                                         ; [1415: 74 1B]
    MOV     AX, 03E8                                         ; [1417: B8 E8 03]
    AND     BL, 03                                           ; [141A: 80 E3 03]
    JNZ     loc_1422                                         ; [141D: 75 03]
    ADD     AX, 03E8                                         ; [141F: 05 E8 03]
loc_1422:
    PUSHF                                                    ; [1422: 9C]
    CLI                                                      ; [1423: FA]
    CALL    beep_speaker_tone_ax                                         ; [1424: E8 73 F0]
    POPF                                                     ; [1427: 9D]
    INC     BL                                               ; [1428: FE C3]
    MOV     AX, C350                                         ; [142A: B8 50 C3]
    CALL    busy_loop_delay_ax                               ; [142D: E8 8E F7]
    LOOP    loc_1410                                         ; [1430: E2 DE]
loc_1432:
    POP     CX                                               ; [1432: 59]
    POP     BX                                               ; [1433: 5B]
    POP     AX                                               ; [1434: 58]
    RETN                                                     ; [1435: C3]

; ----------------------------------------------------------------------------
; mute_sound_chip (ROM: 4C76h, FB84:1436h)
; ----------------------------------------------------------------------------
mute_sound_chip:
    PUSH    ES                                               ; [1436: 06]
    PUSH    AX                                               ; [1437: 50]
    PUSH    CX                                               ; [1438: 51]
    PUSH    DI                                               ; [1439: 57]
    CLD                                                      ; [143A: FC]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [143B: B8 00 30]
    MOV     ES, AX                                           ; [143E: 8E C0]
    MOV     DI, 5000                                         ; [1440: BF 00 50]
    MOV     CX, 0050                                         ; [1443: B9 50 00]
    XOR     AX, AX                                           ; [1446: 33 C0]
    REP STOSW                                                ; [1448: F3 AB]
    POP     DI                                               ; [144A: 5F]
    POP     CX                                               ; [144B: 59]
    POP     AX                                               ; [144C: 58]
    POP     ES                                               ; [144D: 07]
    RETN                                                     ; [144E: C3]

; ----------------------------------------------------------------------------
; selftest_status_display (ROM: 4C8Fh, FB84:144Fh)
; ----------------------------------------------------------------------------
selftest_status_display:
    MOV     AX, [var_boot_status_flags]  ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [144F: A1 2D 01]
    PUSH    AX                                               ; [1452: 50]
    OR      AX, 8000                                         ; [1453: 0D 00 80]
    MOV     [var_boot_status_flags], AX  ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1456: A3 2D 01]
    MOV     AX, str_selftest_pass_line                                         ; [1459: B8 B0 24]
    MOV     CX, 000B                                         ; [145C: B9 0B 00]
    CALL    print_string_es_ax                               ; [145F: E8 4A EF]
    MOV     AX, [var_kbd_shift_state]                        ; [1462: A1 30 01]
    CALL    conout_dec_word                                         ; [1465: E8 23 EF]
    CALL    wait_key_press                                   ; [1468: E8 5E EF]
    POP     AX                                               ; [146B: 58]
    MOV     [var_boot_status_flags], AX  ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [146C: A3 2D 01]
    RETN                                                     ; [146F: C3]

; ----------------------------------------------------------------------------
; selftest_poll_devices (ROM: 4CB0h, FB84:1470h)
; ----------------------------------------------------------------------------
selftest_poll_devices:
    PUSH    AX                                               ; [1470: 50]
    PUSH    BX                                               ; [1471: 53]
    PUSH    CX                                               ; [1472: 51]
    PUSH    DI                                               ; [1473: 57]
    PUSH    SI                                               ; [1474: 56]
    MOV     CX, WORD [var_boot_status_flags] ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1475: 8B 0E 2D 01]
    CALL    get_cursor_pos                                         ; [1479: E8 EB ED]
    PUSH    AX                                               ; [147C: 50]
    MOV     AL, CL                                           ; [147D: 8A C1]
    DEC     AL                                               ; [147F: FE C8]
    MOV     AH, 02                                           ; [1481: B4 02]
    CALL    set_cursor_pos                                   ; [1483: E8 F3 ED]
    MOV     AL, 2A                                           ; [1486: B0 2A]
    CALL    conout_char                                      ; [1488: E8 0D EE]
    POP     AX                                               ; [148B: 58]
    CALL    set_cursor_pos                                   ; [148C: E8 EA ED]
    TEST    CX, 00FF                                         ; [148F: F7 C1 FF 00]
    JNZ     loc_149e                                         ; [1493: 75 09]
loc_1495:
    INC     WORD [var_kbd_shift_state]                       ; [1495: FF 06 30 01]
    CALL    selftest_status_display                          ; [1499: E8 B3 FF]
    JMPS    loc_14a4                                         ; [149C: EB 06]

loc_149e:
    TEST    CX, 4000                                         ; [149E: F7 C1 00 40]
    JNZ     loc_1495                                         ; [14A2: 75 F1]
loc_14a4:
    MOV     CX, WORD [var_boot_status_flags] ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [14A4: 8B 0E 2D 01]
    AND     CX, 00FF                                         ; [14A8: 81 E1 FF 00]
    MOV     DI, CX                                           ; [14AC: 8B F9]
    CMP     CL, 00                                           ; [14AE: 80 F9 00]
    JZ      loc_14cb                                         ; [14B1: 74 18]
    MOV     BX, diag_test_descriptor_table                  ; [14B3: BB 4B 26]
    MOV     SI, 0004                                         ; [14B6: BE 04 00]
loc_14b9:
    ADD     BX, SI                                           ; [14B9: 03 DE]
    LOOP    loc_14b9                                         ; [14BB: E2 FC]
    SUB     BX, SI                                           ; [14BD: 2B DE]
    MOV     AX, WORD [ES:BX]                                 ; [14BF: 26 8B 07]
    MOV     CX, WORD [ES:BX+02]                              ; [14C2: 26 8B 4F 02]
    CALL    print_string_es_ax                               ; [14C6: E8 E3 EE]
    SHL     DI, 1                                            ; [14C9: D1 E7]
loc_14cb:
    CALL    WORD [ES:DI+diag_test_jump_table]                ; [14CB: 26 FF 95 2D 26]
    POP     SI                                               ; [14D0: 5E]
    POP     DI                                               ; [14D1: 5F]
    POP     CX                                               ; [14D2: 59]
    POP     BX                                               ; [14D3: 5B]
    POP     AX                                               ; [14D4: 58]
    RETN                                                     ; [14D5: C3]

; ----------------------------------------------------------------------------
; diag_test_ram_refresh (ROM: 4D16h, FB84:14D6h)
; ----------------------------------------------------------------------------
diag_test_ram_refresh:
    LEA     AX, WORD [var_dram_refresh_test_buffer]          ; [14D6: 8D 06 00 04]
    MOV     CX, 1000                                         ; [14DA: B9 00 10]
    CALL    clear_memory_words                               ; [14DD: E8 7B F6]
    MOV     CX, 0002                                         ; [14E0: B9 02 00]
    TEST    WORD [var_boot_status_flags], 4000 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [14E3: F7 06 2D 01 00 40]
    JZ      loc_14ee                                         ; [14E9: 74 03]
    MOV     CX, 003C                                         ; [14EB: B9 3C 00]
loc_14ee:
    MOV     AX, C350                                         ; [14EE: B8 50 C3]
    CALL    busy_loop_delay_ax                               ; [14F1: E8 CA F6]
    LOOP    loc_14ee                                         ; [14F4: E2 F8]
    TEST    WORD [var_boot_status_flags], 0400 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [14F6: F7 06 2D 01 00 04]
    JNZ     loc_151c                                         ; [14FC: 75 1E]
    MOV     CX, 0064                                         ; [14FE: B9 64 00]
loc_1501:
    PUSH    CX                                               ; [1501: 51]
    LEA     BX, WORD [var_dram_refresh_test_buffer]          ; [1502: 8D 1E 00 04]
    MOV     CX, 1000                                         ; [1506: B9 00 10]
    MOV     SI, 0000                                         ; [1509: BE 00 00]
    MOV     AX, 0000                                         ; [150C: B8 00 00]
loc_150f:
    CMP     AX, WORD [BX+SI]                                 ; [150F: 3B 00]
    JNZ     loc_151d                                         ; [1511: 75 0A]
    ADD     SI, +02                                          ; [1513: 83 C6 02]
    INC     AX                                               ; [1516: 40]
    LOOP    loc_150f                                         ; [1517: E2 F6]
    POP     CX                                               ; [1519: 59]
    LOOP    loc_1501                                         ; [151A: E2 E5]
loc_151c:
    RETN                                                     ; [151C: C3]

loc_151d:
    POP     CX                                               ; [151D: 59]
    MOV     WORD [var_selftest_error_subcode], SI            ; [151E: 89 36 21 01]
    MOV     [var_selftest_error_count], AX                   ; [1522: A3 23 01]
    MOV     AX, WORD [BX+SI]                                 ; [1525: 8B 00]
    MOV     [var_selftest_failing_dev], AX                   ; [1527: A3 25 01]
    MOV     BYTE [var_selftest_error_flags], 09 ; Selftest error flags buffer ; [152A: C6 06 20 01 09]
    RETN                                                     ; [152F: C3]

; ----------------------------------------------------------------------------
; diag_test_i186_timers (ROM: 4D70h, FB84:1530h)
; ----------------------------------------------------------------------------
diag_test_i186_timers:
    MOV     DX, io_i186_timer2_count     ; 80186 Timer 2 Count register (T2CNT) ; [1530: BA 60 FF]
    MOV     AX, 0000                     ; 80186 Timer 2 test: Nulstil tæller T2CNT (0000h) ; [1533: B8 00 00]
    OUT     DX, AX                                           ; [1536: EF]
    MOV     DX, io_i186_timer2_max_a     ; 80186 Timer 2 Max Count A register (T2CMPA) ; [1537: BA 62 FF]
    MOV     AX, TIMER_10MS_COUNT                     ; 80186 Timer 2 test: T2CMPA = 10.000 decimal ticks (2710h) ; [153A: B8 10 27]
    MOV     [var_selftest_error_count], AX                   ; [153D: A3 23 01]
    OUT     DX, AX                                           ; [1540: EF]
    MOV     DX, io_i186_timer2_ctrl      ; 80186 Timer 2 Mode / Control register (T2CON) ; [1541: BA 66 FF]
    MOV     AX, C000                     ; 80186 Timer 2 test: T2CON enable continuous (C000h) ; [1544: B8 00 C0]
    OUT     DX, AX                                           ; [1547: EF]
    MOV     BX, 03E8                                         ; [1548: BB E8 03]
    IN      AX, DX                                           ; [154B: ED]
    TEST    AX, 0020                                         ; [154C: A9 20 00]
    JNZ     loc_155e                                         ; [154F: 75 0D]
loc_1551:
    MOV     CL, F0                                           ; [1551: B1 F0]
    SHR     CL, CL                                           ; [1553: D2 E9]
    IN      AX, DX                                           ; [1555: ED]
    TEST    AX, 0020                                         ; [1556: A9 20 00]
    JNZ     loc_1578                                         ; [1559: 75 1D]
    DEC     BX                                               ; [155B: 4B]
    JNZ     loc_1551                                         ; [155C: 75 F3]
loc_155e:
    TEST    WORD [var_boot_status_flags], 0800 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [155E: F7 06 2D 01 00 08]
    JNZ     loc_1576                                         ; [1564: 75 10]
    MOV     BYTE [var_selftest_error_flags], 0A ; Selftest error flags buffer ; [1566: C6 06 20 01 0A]
    SUB     DX, +06                                          ; [156B: 83 EA 06]
    MOV     WORD [var_selftest_error_subcode], DX            ; [156E: 89 16 21 01]
    IN      AX, DX                                           ; [1572: ED]
    MOV     [var_selftest_failing_dev], AX                   ; [1573: A3 25 01]
loc_1576:
    JMPS    loc_15c3                                         ; [1576: EB 4B]

loc_1578:
    MOV     DX, io_i186_timer1_count     ; 80186 Timer 1 Count register (T1CNT) ; [1578: BA 58 FF]
    MOV     AX, 0000                     ; 80186 Timer 1 test: Nulstil tæller T1CNT (0000h) ; [157B: B8 00 00]
    OUT     DX, AX                                           ; [157E: EF]
    MOV     DX, io_i186_timer1_max_a     ; 80186 Timer 1 Max Count A register (T1CMPA) ; [157F: BA 5A FF]
    MOV     AX, 0005                     ; 80186 Timer 1 test: T1CMPA = 5 ticks (0005h) ; [1582: B8 05 00]
    MOV     [var_selftest_error_count], AX                   ; [1585: A3 23 01]
    OUT     DX, AX                                           ; [1588: EF]
    MOV     DX, io_i186_timer1_ctrl      ; 80186 Timer 1 Mode / Control register (T1CON) ; [1589: BA 5E FF]
    MOV     AX, C008                     ; 80186 Timer 1 test: T1CON enable med prescaler (C008h) ; [158C: B8 08 C0]
    OUT     DX, AX                                           ; [158F: EF]
    MOV     DX, io_i186_timer2_count     ; 80186 Timer 2 Count register (T2CNT) ; [1590: BA 60 FF]
    MOV     AX, 0000                     ; 80186 Timer 2 test: Nulstil tæller T2CNT (0000h) ; [1593: B8 00 00]
    OUT     DX, AX                                           ; [1596: EF]
    MOV     DX, io_i186_timer2_max_a     ; 80186 Timer 2 Max Count A register (T2CMPA) ; [1597: BA 62 FF]
    MOV     AX, TIMER_10MS_COUNT                     ; 80186 Timer 2 test: T2CMPA = 10.000 decimal ticks (2710h) ; [159A: B8 10 27]
    OUT     DX, AX                                           ; [159D: EF]
    MOV     DX, io_i186_timer2_ctrl      ; 80186 Timer 2 Mode / Control register (T2CON) ; [159E: BA 66 FF]
    MOV     AX, C000                     ; 80186 Timer 2 test: T2CON enable continuous (C000h) ; [15A1: B8 00 C0]
    ADD     AX, 0001                                         ; [15A4: 05 01 00]
    OUT     DX, AX                                           ; [15A7: EF]
    MOV     DX, io_i186_timer1_ctrl      ; 80186 Timer 1 Mode / Control register (T1CON) ; [15A8: BA 5E FF]
    MOV     BX, C350                                         ; [15AB: BB 50 C3]
    IN      AX, DX                                           ; [15AE: ED]
    TEST    AX, 0020                                         ; [15AF: A9 20 00]
    JNZ     loc_155e                                         ; [15B2: 75 AA]
loc_15b4:
    MOV     CL, F0                                           ; [15B4: B1 F0]
    SHR     CL, CL                                           ; [15B6: D2 E9]
    IN      AX, DX                                           ; [15B8: ED]
    TEST    AX, 0020                                         ; [15B9: A9 20 00]
    JNZ     loc_15c3                                         ; [15BC: 75 05]
    DEC     BX                                               ; [15BE: 4B]
    JNZ     loc_15b4                                         ; [15BF: 75 F3]
    JMPS    loc_155e                                         ; [15C1: EB 9B]

loc_15c3:
    MOV     DX, io_i186_timer2_count     ; 80186 Timer 2 Count register (T2CNT) ; [15C3: BA 60 FF]
    MOV     AX, 0000                     ; 80186 Timer 2 test: Nulstil tæller T2CNT (0000h) ; [15C6: B8 00 00]
    OUT     DX, AX                                           ; [15C9: EF]
    MOV     DX, io_i186_timer2_max_a     ; 80186 Timer 2 Max Count A register (T2CMPA) ; [15CA: BA 62 FF]
    MOV     AX, TIMER_10MS_COUNT                     ; 80186 Timer 2 test: T2CMPA = 10.000 decimal ticks (2710h) ; [15CD: B8 10 27]
    OUT     DX, AX                                           ; [15D0: EF]
    MOV     DX, io_i186_timer2_ctrl      ; 80186 Timer 2 Mode / Control register (T2CON) ; [15D1: BA 66 FF]
    MOV     AX, C000                     ; 80186 Timer 2 test: T2CON enable continuous (C000h) ; [15D4: B8 00 C0]
    OUT     DX, AX                                           ; [15D7: EF]
    MOV     DX, io_i186_timer1_count     ; 80186 Timer 1 Count register (T1CNT) ; [15D8: BA 58 FF]
    MOV     AX, 0000                     ; 80186 Timer 1 test: Nulstil tæller T1CNT (0000h) ; [15DB: B8 00 00]
    OUT     DX, AX                                           ; [15DE: EF]
    ADD     DX, +02                                          ; [15DF: 83 C2 02]
    MOV     AX, 03E8                     ; 80186 Timer 1 test: T1CMPA = 1000 decimal ticks (03E8h) ; [15E2: B8 E8 03]
    OUT     DX, AX                                           ; [15E5: EF]
    ADD     DX, +02                                          ; [15E6: 83 C2 02]
    OUT     DX, AX                                           ; [15E9: EF]
    ADD     DX, +02                                          ; [15EA: 83 C2 02]
    MOV     AX, C002                     ; 80186 Timer 1 test: T1CON enable continuous (C002h) ; [15ED: B8 02 C0]
    OUT     DX, AX                                           ; [15F0: EF]
    MOV     AX, C350                                         ; [15F1: B8 50 C3]
    CALL    busy_loop_delay_ax                               ; [15F4: E8 C7 F5]
    RETN                                                     ; [15F7: C3]

; ----------------------------------------------------------------------------
; dma0_test_transfer_setup (ROM: 4E38h, FB84:15F8h)
; Konfigurerer 80186 DMA kanal 0 til RAM-til-RAM testoverfoersel
; ----------------------------------------------------------------------------
dma0_test_transfer_setup:
    PUSH    AX                                               ; [15F8: 50]
    PUSH    BX                                               ; [15F9: 53]
    PUSH    CX                                               ; [15FA: 51]
    PUSH    DX                                               ; [15FB: 52]
    MOV     DX, io_i186_dma0_src_lo      ; 80186 DMA 0 Lower Source Address ; [15FC: BA C0 FF]
    MOV     CL, 04                                           ; [15FF: B1 04]
    MOV     BX, DS                                           ; [1601: 8C DB]
    AND     BX, 0FFF                                         ; [1603: 81 E3 FF 0F]
    SHL     BX, CL                                           ; [1607: D3 E3]
    MOV     AX, 0400                     ; 80186 DMA 0 test: Kildeadresse lav word (0400h) ; [1609: B8 00 04]
    ADD     AX, BX                                           ; [160C: 03 C3]
    OUT     DX, AX                                           ; [160E: EF]
    MOV     AX, DS                                           ; [160F: 8C D8]
    AND     AX, F000                                         ; [1611: 25 00 F0]
    XCHG    AH, AL                                           ; [1614: 86 C4]
    SHR     AL, CL                                           ; [1616: D2 E8]
    ADD     DX, +02                                          ; [1618: 83 C2 02]
    OUT     DX, AX                                           ; [161B: EF]
    MOV     AX, RAM_DMA_TEST_ADDR                     ; 80186 DMA 0 test: Destinationsadresse lav word (2400h) ; [161C: B8 00 24]
    ADD     AX, BX                                           ; [161F: 03 C3]
    ADD     DX, +02                                          ; [1621: 83 C2 02]
    OUT     DX, AX                                           ; [1624: EF]
    MOV     AX, DS                                           ; [1625: 8C D8]
    AND     AX, F000                                         ; [1627: 25 00 F0]
    XCHG    AH, AL                                           ; [162A: 86 C4]
    SHR     AL, CL                                           ; [162C: D2 E8]
    ADD     DX, +02                                          ; [162E: 83 C2 02]
    OUT     DX, AX                                           ; [1631: EF]
    MOV     AX, 1000                     ; 80186 DMA 0 test: Transfer count = 1000h ord (4 KB) ; [1632: B8 00 10]
    SHL     AX, 1                                            ; [1635: D1 E0]
    ADD     DX, +02                                          ; [1637: 83 C2 02]
    OUT     DX, AX                                           ; [163A: EF]
    MOV     AX, B606                     ; 80186 DMA 0 test: Kontrolord (Mem-to-Mem, word, start = B606h) ; [163B: B8 06 B6]
    ADD     DX, +02                                          ; [163E: 83 C2 02]
    OUT     DX, AX                                           ; [1641: EF]
    MOV     DX, io_i186_dma1_src_lo      ; 80186 DMA 1 Lower Source Address ; [1642: BA D0 FF]
    MOV     CL, 04                                           ; [1645: B1 04]
    MOV     BX, DS                                           ; [1647: 8C DB]
    AND     BX, 0FFF                                         ; [1649: 81 E3 FF 0F]
    SHL     BX, CL                                           ; [164D: D3 E3]
    MOV     AX, 0400                     ; 80186 DMA 1 test: Kildeadresse lav word (0400h) ; [164F: B8 00 04]
    ADD     AX, 1FFF                                         ; [1652: 05 FF 1F]
    ADD     AX, BX                                           ; [1655: 03 C3]
    OUT     DX, AX                                           ; [1657: EF]
    MOV     AX, DS                                           ; [1658: 8C D8]
    AND     AX, F000                                         ; [165A: 25 00 F0]
    XCHG    AH, AL                                           ; [165D: 86 C4]
    SHR     AL, CL                                           ; [165F: D2 E8]
    ADD     DX, +02                                          ; [1661: 83 C2 02]
    OUT     DX, AX                                           ; [1664: EF]
    MOV     AX, 4400                     ; 80186 DMA 1 test: Destinationsadresse lav word (4400h) ; [1665: B8 00 44]
    ADD     AX, 1FFF                                         ; [1668: 05 FF 1F]
    ADD     AX, BX                                           ; [166B: 03 C3]
    ADD     DX, +02                                          ; [166D: 83 C2 02]
    OUT     DX, AX                                           ; [1670: EF]
    MOV     AX, DS                                           ; [1671: 8C D8]
    AND     AX, F000                                         ; [1673: 25 00 F0]
    XCHG    AH, AL                                           ; [1676: 86 C4]
    SHR     AL, CL                                           ; [1678: D2 E8]
    ADD     DX, +02                                          ; [167A: 83 C2 02]
    OUT     DX, AX                                           ; [167D: EF]
    MOV     AX, 1000                     ; 80186 DMA 1 test: Transfer count = 1000h ord (4 KB) ; [167E: B8 00 10]
    SHL     AX, 1                                            ; [1681: D1 E0]
    ADD     DX, +02                                          ; [1683: 83 C2 02]
    OUT     DX, AX                                           ; [1686: EF]
    MOV     AX, DA06                     ; 80186 DMA 1 test: Kontrolord (Mem-to-Mem, word, start = DA06h) ; [1687: B8 06 DA]
    ADD     DX, +02                                          ; [168A: 83 C2 02]
    OUT     DX, AX                                           ; [168D: EF]
    POP     DX                                               ; [168E: 5A]
    POP     CX                                               ; [168F: 59]
    POP     BX                                               ; [1690: 5B]
    POP     AX                                               ; [1691: 58]
    RETN                                                     ; [1692: C3]

; ----------------------------------------------------------------------------
; diag_test_i186_dma (ROM: 4ED3h, FB84:1693h)
; ----------------------------------------------------------------------------
diag_test_i186_dma:
    MOV     AX, RAM_DMA_TEST_ADDR                                         ; [1693: B8 00 24]
    MOV     CX, 1000                                         ; [1696: B9 00 10]
    CALL    zero_memory_words                                         ; [1699: E8 D3 F4]
    MOV     AX, 4400                                         ; [169C: B8 00 44]
    MOV     CX, 1000                                         ; [169F: B9 00 10]
    CALL    zero_memory_words                                         ; [16A2: E8 CA F4]
    CALL    dma0_test_transfer_setup                                         ; [16A5: E8 50 FF]
    MOV     AX, 07D0                                         ; [16A8: B8 D0 07]
    CALL    busy_loop_delay_ax                               ; [16AB: E8 10 F5]
    MOV     DX, io_i186_dma0_count       ; 80186 DMA 0 Transfer Count ; [16AE: BA C8 FF]
    IN      AX, DX                                           ; [16B1: ED]
    CMP     AX, 0000                                         ; [16B2: 3D 00 00]
    JNZ     loc_16c0                                         ; [16B5: 75 09]
    MOV     DX, io_i186_dma1_count       ; 80186 DMA 1 Transfer Count ; [16B7: BA D8 FF]
    IN      AX, DX                                           ; [16BA: ED]
    CMP     AX, 0000                                         ; [16BB: 3D 00 00]
    JZ      loc_16db                                         ; [16BE: 74 1B]
loc_16c0:
    TEST    WORD [var_boot_status_flags], 0800 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [16C0: F7 06 2D 01 00 08]
    JNZ     loc_16da                                         ; [16C6: 75 12]
    MOV     BYTE [var_selftest_error_flags], 04 ; Selftest error flags buffer ; [16C8: C6 06 20 01 04]
    MOV     WORD [var_selftest_error_subcode], DX            ; [16CD: 89 16 21 01]
    MOV     WORD [var_selftest_error_count], 0000            ; [16D1: C7 06 23 01 00 00]
    MOV     [var_selftest_failing_dev], AX                   ; [16D7: A3 25 01]
loc_16da:
    RETN                                                     ; [16DA: C3]

loc_16db:
    MOV     AX, 0400                                         ; [16DB: B8 00 04]
    MOV     BX, RAM_DMA_TEST_ADDR                                         ; [16DE: BB 00 24]
    MOV     CX, 1000                                         ; [16E1: B9 00 10]
    CALL    compare_memory_words                                         ; [16E4: E8 9A F4]
    CMP     AL, 00                                           ; [16E7: 3C 00]
    JZ      loc_16f1                                         ; [16E9: 74 06]
loc_16eb:
    MOV     BYTE [var_selftest_error_flags], 03 ; Selftest error flags buffer ; [16EB: C6 06 20 01 03]
loc_16f0:
    RETN                                                     ; [16F0: C3]

loc_16f1:
    MOV     AX, 0400                                         ; [16F1: B8 00 04]
    MOV     BX, 4400                                         ; [16F4: BB 00 44]
    MOV     CX, 1000                                         ; [16F7: B9 00 10]
    CALL    compare_memory_words                                         ; [16FA: E8 84 F4]
    CMP     AL, 00                                           ; [16FD: 3C 00]
    JZ      loc_16f0                                         ; [16FF: 74 EF]
    JMPS    loc_16eb                                         ; [1701: EB E8]

isr_dma0_selftest:
    PUSH    AX                                               ; [1703: 50]
    CALL    issue_82730_channel_attention                    ; [1704: E8 DE F3]
    MOV     [var_boot_countdown_sec], AX                     ; [1707: A3 39 01]
    POP     AX                                               ; [170A: 58]
    IRET                                                     ; [170B: CF]

; ----------------------------------------------------------------------------
; diag_test_8259_pic (ROM: 4F4Ch, FB84:170Ch)
; ----------------------------------------------------------------------------
diag_test_8259_pic:
    STI                                                      ; [170C: FB]
    MOV     AX, C350                                         ; [170D: B8 50 C3]
    CALL    busy_loop_delay_ax                               ; [1710: E8 AB F4]
    CLI                                                      ; [1713: FA]
    TEST    WORD [var_boot_status_flags], 0800 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1714: F7 06 2D 01 00 08]
    JNZ     loc_1737                                         ; [171A: 75 1B]
    MOV     AX, [var_boot_countdown_sec]                     ; [171C: A1 39 01]
    CMP     AX, FFFF                                         ; [171F: 3D FF FF]
    JNZ     loc_172a                                         ; [1722: 75 06]
    MOV     BYTE [var_selftest_error_flags], 06 ; Selftest error flags buffer ; [1724: C6 06 20 01 06]
    RETN                                                     ; [1729: C3]

loc_172a:
    CMP     AX, 0024                                         ; [172A: 3D 24 00]
    JZ      loc_1737                                         ; [172D: 74 08]
    MOV     BYTE [var_selftest_error_flags], 0B ; Selftest error flags buffer ; [172F: C6 06 20 01 0B]
    MOV     [var_selftest_error_subcode], AX                 ; [1734: A3 21 01]
loc_1737:
    RETN                                                     ; [1737: C3]

; ----------------------------------------------------------------------------
; trigger_i186_timer2_irq (ROM: 4F78h, FB84:1738h)
; Starter 80186 Timer 2 med max=1 for at udloese intern timer-afbrydelse
; ----------------------------------------------------------------------------
trigger_i186_timer2_irq:
    PUSH    DX                                               ; [1738: 52]
    PUSH    AX                                               ; [1739: 50]
    MOV     DX, io_i186_timer2_count     ; 80186 Timer 2 Count register (T2CNT) ; [173A: BA 60 FF]
    MOV     AX, 0000                     ; 80186 Timer 2 test: Nulstil tæller T2CNT (0000h) ; [173D: B8 00 00]
    OUT     DX, AX                                           ; [1740: EF]
    MOV     DX, io_i186_timer2_max_a     ; 80186 Timer 2 Max Count A register (T2CMPA) ; [1741: BA 62 FF]
    MOV     AX, 0001                     ; 80186 Timer 2 test: T2CMPA = 1 tick (0001h) ; [1744: B8 01 00]
    OUT     DX, AX                                           ; [1747: EF]
    MOV     DX, io_i186_timer2_ctrl      ; 80186 Timer 2 Mode / Control register (T2CON) ; [1748: BA 66 FF]
    MOV     AX, E000                     ; 80186 Timer 2 test: T2CON enable med interrupt (E000h) ; [174B: B8 00 E0]
    OUT     DX, AX                                           ; [174E: EF]
    POP     AX                                               ; [174F: 58]
    POP     DX                                               ; [1750: 5A]
    RETN                                                     ; [1751: C3]

; ----------------------------------------------------------------------------
; diag_test_i186_interrupts (ROM: 4F92h, FB84:1752h)
; ----------------------------------------------------------------------------
diag_test_i186_interrupts:
    PUSH    DS                                               ; [1752: 1E]
    PUSH    ES                                               ; [1753: 06]
    MOV     WORD [var_boot_countdown_sec], FFFF              ; [1754: C7 06 39 01 FF FF]
    MOV     AX, [CS:rom_segment_base]                        ; [175A: 2E A1 00 00]
    MOV     DS, AX                                           ; [175E: 8E D8]
    MOV     AX, 0000                                         ; [1760: B8 00 00]
    MOV     ES, AX                                           ; [1763: 8E C0]
    MOV     SI, diag_i186_int_test_entry                                         ; [1765: BE 60 27]
    MOV     DI, 004C                                         ; [1768: BF 4C 00]
    MOV     CX, 0004                                         ; [176B: B9 04 00]
    CLD                                                      ; [176E: FC]
    JMPS    loc_1771                                         ; [176F: EB 00]

loc_1771:
    REP MOVSB                                                ; [1771: F3 A4]
    POP     ES                                               ; [1773: 07]
    POP     DS                                               ; [1774: 1F]
    MOV     DX, io_i186_int_mask         ; 80186 INTC Interrupt Mask register ; [1775: BA 28 FF]
    IN      AX, DX                                           ; [1778: ED]
    PUSH    AX                                               ; [1779: 50]
    MOV     AX, 00FC                     ; 80186 INTC test: Maskér alle undtagen Timer 0/1 (00FCh) ; [177A: B8 FC 00]
    OUT     DX, AX                                           ; [177D: EF]
    CALL    trigger_i186_timer2_irq                                         ; [177E: E8 B7 FF]
    STI                                                      ; [1781: FB]
    MOV     AX, 0FA0                                         ; [1782: B8 A0 0F]
    CALL    busy_loop_delay_ax                               ; [1785: E8 36 F4]
    CLI                                                      ; [1788: FA]
    POP     AX                                               ; [1789: 58]
    MOV     DX, io_i186_int_mask         ; 80186 INTC Interrupt Mask register ; [178A: BA 28 FF]
    OUT     DX, AX                                           ; [178D: EF]
    CALL    setup_interrupt_vectors                          ; [178E: E8 9A F3]
    TEST    WORD [var_boot_status_flags], 0800 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1791: F7 06 2D 01 00 08]
    JNZ     loc_17a6                                         ; [1797: 75 0D]
    MOV     AX, [var_boot_countdown_sec]                     ; [1799: A1 39 01]
    CMP     AX, FFFF                                         ; [179C: 3D FF FF]
    JNZ     loc_17a7                                         ; [179F: 75 06]
    MOV     BYTE [var_selftest_error_flags], 0C ; Selftest error flags buffer ; [17A1: C6 06 20 01 0C]
loc_17a6:
    RETN                                                     ; [17A6: C3]

loc_17a7:
    CMP     AX, 0008                                         ; [17A7: 3D 08 00]
    JZ      loc_17b5                                         ; [17AA: 74 09]
    MOV     BYTE [var_selftest_error_flags], 0D ; Selftest error flags buffer ; [17AC: C6 06 20 01 0D]
    MOV     [var_selftest_error_subcode], AX                 ; [17B1: A3 21 01]
    RETN                                                     ; [17B4: C3]

loc_17b5:
    RETN                                                     ; [17B5: C3]

; ----------------------------------------------------------------------------
; diag_test_keyboard (ROM: 4FF6h, FB84:17B6h)
; ----------------------------------------------------------------------------
diag_test_keyboard:
    TEST    WORD [var_boot_status_flags], 0800 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [17B6: F7 06 2D 01 00 08]
    JNZ     loc_17dd                                         ; [17BC: 75 1F]
    MOV     AL, [var_kbd_selftest_result]  ; Tastatur selftest-svar (AAh = intet svar) ; [17BE: A0 65 00]
    CMP     AL, AA                                           ; [17C1: 3C AA]
    JNZ     loc_17cf                                         ; [17C3: 75 0A]
    MOV     AX, 27F8                                         ; [17C5: B8 F8 27]
    MOV     CX, 0014                                         ; [17C8: B9 14 00]
    CALL    print_string_es_ax                               ; [17CB: E8 DE EB]
    RETN                                                     ; [17CE: C3]

loc_17cf:
    CMP     AL, 00                                           ; [17CF: 3C 00]
    JZ      loc_17dd                                         ; [17D1: 74 0A]
    MOV     BYTE [var_selftest_error_flags], 11 ; Selftest error flags buffer ; [17D3: C6 06 20 01 11]
    MOV     AH, 00                                           ; [17D8: B4 00]
    MOV     [var_selftest_failing_dev], AX                   ; [17DA: A3 25 01]
loc_17dd:
    RETN                                                     ; [17DD: C3]

isr_lan_selftest:
    PUSH    AX                                               ; [17DE: 50]
    PUSH    DS                                               ; [17DF: 1E]
    MOV     AX, [CS:ram_segment_base]                        ; [17E0: 2E A1 02 00]
    MOV     DS, AX                                           ; [17E4: 8E D8]
    PUSHA                                                    ; [17E6: 60]
    MOV     BYTE [var_lan_test_irq_flag], FF                    ; [17E7: C6 06 78 64 FF]
    MOV     BX, 640A                                         ; [17EC: BB 0A 64]
    CMP     BYTE [var_lan_test_irq_flag], 01                    ; [17EF: 80 3E 78 64 01]
    JZ      loc_1808                                         ; [17F4: 74 12]
    MOV     AX, 0770                                         ; [17F6: B8 70 07]
    MOV     CX, FFFF                                         ; [17F9: B9 FF FF]
loc_17fc:
    TEST    WORD [BX+02], AX                                 ; [17FC: 85 47 02]
    JZ      loc_1808                                         ; [17FF: 74 07]
    LOOP    loc_17fc                                         ; [1801: E2 F9]
    MOV     BYTE [var_lan_test_irq_flag], 00                    ; [1803: C6 06 78 64 00]
loc_1808:
    MOV     AX, WORD [BX]                                    ; [1808: 8B 07]
    MOV     [var_lan_test_scb_status], AX                        ; [180A: A3 76 64]
    AND     AX, F000                                         ; [180D: 25 00 F0]
    MOV     CX, WORD [BX+02]                                 ; [1810: 8B 4F 02]
    OR      AX, CX                                           ; [1813: 0B C1]
    MOV     WORD [BX+02], AX                                 ; [1815: 89 47 02]
    MOV     DX, io_lan_ca_pulse          ; Intel 82586 Ethernet Channel Attention / Trigger pulse ; [1818: BA 00 01]
    IN      AL, DX                                           ; [181B: EC]
loc_181c:
    MOV     AX, WORD [BX+02]                                 ; [181C: 8B 47 02]
    OR      AX, AX                                           ; [181F: 0B C0]
    JNZ     loc_181c                                         ; [1821: 75 F9]
    CALL    issue_82730_channel_attention                    ; [1823: E8 BF F2]
    POPA                                                     ; [1826: 61]
    POP     DS                                               ; [1827: 1F]
    POP     AX                                               ; [1828: 58]
    IRET                                                     ; [1829: CF]

; ----------------------------------------------------------------------------
; lan_selftest_issue_ca_and_wait (ROM: 506Ah, FB84:182Ah)
; Sender 82586 Channel Attention puls (port 0100h) og venter paa selftest-IRQ
; ----------------------------------------------------------------------------
lan_selftest_issue_ca_and_wait:
    MOV     BYTE [var_lan_test_irq_flag], 00                    ; [182A: C6 06 78 64 00]
    MOV     DX, io_lan_ca_pulse          ; Intel 82586 Ethernet Channel Attention / Trigger pulse ; [182F: BA 00 01]
    IN      AL, DX                                           ; [1832: EC]
    MOV     CX, FFFF                                         ; [1833: B9 FF FF]
; ----------------------------------------------------------------------------
; lan_selftest_wait_irq (ROM: 5076h, FB84:1836h)
; Poller var_lan_test_irq_flag med timeout; saetter fejlkode 27h (Missing interrupt)
; ----------------------------------------------------------------------------
lan_selftest_wait_irq:
    STI                                                      ; [1836: FB]
    CMP     BYTE [var_lan_test_irq_flag], FF                    ; [1837: 80 3E 78 64 FF]
    CLI                                                      ; [183C: FA]
    JZ      loc_1849                                         ; [183D: 74 0A]
    LOOP    lan_selftest_wait_irq                                         ; [183F: E2 F5]
    MOV     BYTE [var_selftest_error_flags], 27 ; Selftest error flags buffer ; [1841: C6 06 20 01 27]
    MOV     AL, FF                                           ; [1846: B0 FF]
    RETN                                                     ; [1848: C3]

loc_1849:
    MOV     AL, 00                                           ; [1849: B0 00]
    RETN                                                     ; [184B: C3]

; ----------------------------------------------------------------------------
; lan_selftest_reset_and_ca (ROM: 508Ch, FB84:184Ch)
; Sender 82586 reset-kommando (0080h) + CA og geninitialiserer SCB
; ----------------------------------------------------------------------------
lan_selftest_reset_and_ca:
    MOV     WORD [BX], 0000                                  ; [184C: C7 07 00 00]
    MOV     WORD [BX+02], 0080                               ; [1850: C7 47 02 80 00]
    MOV     DX, io_lan_ca_pulse          ; Intel 82586 Ethernet Channel Attention / Trigger pulse ; [1855: BA 00 01]
    IN      AL, DX                                           ; [1858: EC]
    MOV     CX, 03E8                                         ; [1859: B9 E8 03]
    LOOP    $                            ; Busy-wait delay: 1000 loops (6000 CPU-cykler = 1.0 ms ved 6 MHz) ; [185C: E2 FE]
    MOV     BX, 640A                                         ; [185E: BB 0A 64]
    MOV     WORD [BX], 0000                                  ; [1861: C7 07 00 00]
    MOV     WORD [BX+02], 0000                               ; [1865: C7 47 02 00 00]
    CALL    lan_selftest_issue_ca_and_wait                                         ; [186A: E8 BD FF]
    RETN                                                     ; [186D: C3]

; ----------------------------------------------------------------------------
; diag_test_82586_lan (ROM: 50AEh, FB84:186Eh)
; ----------------------------------------------------------------------------
diag_test_82586_lan:
    CMP     BYTE [var_hw_net_present], FF                ; [186E: 80 3E 5D 00 FF]
    JZ      loc_187f                                         ; [1873: 74 0A]
    MOV     AX, 2817                                         ; [1875: B8 17 28]
    MOV     CX, FFFF                                         ; [1878: B9 FF FF]
    CALL    print_string_es_ax                               ; [187B: E8 2E EB]
    RETN                                                     ; [187E: C3]

loc_187f:
    PUSH    DS                                               ; [187F: 1E]
    PUSH    ES                                               ; [1880: 06]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [1881: B8 00 30]
    MOV     DS, AX                                           ; [1884: 8E D8]
    MOV     BX, FFF6                                         ; [1886: BB F6 FF]
    MOV     WORD [BX], 0000                                  ; [1889: C7 07 00 00]
    MOV     WORD [BX+06], FFE0                               ; [188D: C7 47 06 E0 FF]
    MOV     WORD [BX+08], 0003                               ; [1892: C7 47 08 03 00]
    MOV     BX, FFE0                                         ; [1897: BB E0 FF]
loc_189a:
    MOV     AX, [CS:ram_segment_base]                        ; [189A: 2E A1 02 00]
    PUSH    AX                                               ; [189E: 50]
    MOV     CL, 0C                                           ; [189F: B1 0C]
    SHR     AX, CL                                           ; [18A1: D3 E8]
    MOV     WORD [BX+06], AX                                 ; [18A3: 89 47 06]
    POP     AX                                               ; [18A6: 58]
    MOV     CL, 04                                           ; [18A7: B1 04]
    SHL     AX, CL                                           ; [18A9: D3 E0]
    MOV     WORD [BX+04], AX                                 ; [18AB: 89 47 04]
    MOV     WORD [BX+02], 640A                               ; [18AE: C7 47 02 0A 64]
    MOV     WORD [BX], 0001                                  ; [18B3: C7 07 01 00]
    CMP     BX, -20                                          ; [18B7: 83 FB E0]
    JNZ     loc_18c6                                         ; [18BA: 75 0A]
    MOV     BX, 6000                                         ; [18BC: BB 00 60]
    MOV     AX, CRT_VRAM_SEGMENT                             ; [18BF: B8 00 D0]
    MOV     DS, AX                                           ; [18C2: 8E D8]
    JMPS    loc_189a                                         ; [18C4: EB D4]

loc_18c6:
    MOV     AX, [CS:ram_segment_base]                        ; [18C6: 2E A1 02 00]
    MOV     ES, AX                                           ; [18CA: 8E C0]
    MOV     AX, [CS:rom_segment_base]                        ; [18CC: 2E A1 00 00]
    MOV     DS, AX                                           ; [18D0: 8E D8]
    MOV     DI, 640A                                         ; [18D2: BF 0A 64]
    MOV     SI, data_lan_82586_descriptors                  ; [18D5: BE 9B 28]
    MOV     CX, 0010                                         ; [18D8: B9 10 00]
    CLD                                                      ; [18DB: FC]
    REP MOVSB                                                ; [18DC: F3 A4]
    XOR     AX, AX                                           ; [18DE: 33 C0]
    MOV     ES, AX                                           ; [18E0: 8E C0]
    MOV     DI, 0094                                         ; [18E2: BF 94 00]
    MOV     AX, isr_lan_selftest                             ; [18E5: B8 DE 17]
    STOSW                                                    ; [18E8: AB]
    MOV     AX, CS                                           ; [18E9: 8C C8]
    STOSW                                                    ; [18EB: AB]
    POP     ES                                               ; [18EC: 07]
    POP     DS                                               ; [18ED: 1F]
    MOV     DX, io_pic_icw2_ocw          ; 8259A PIC ICW2/OCW (Base vector 20h) ; [18EE: BA 02 00]
    IN      AL, DX                                           ; [18F1: EC]
    PUSH    AX                                               ; [18F2: 50]
    MOV     AL, DF                       ; 8259A OCW1: Unmask IR5 (WD2797 FDC) til LAN/FDC selftest (DFh) ; [18F3: B0 DF]
    OUT     DX, AL                                           ; [18F5: EE]
    MOV     AX, RAM_DMA_TEST_ADDR                                         ; [18F6: B8 00 24]
    MOV     CX, 0008                                         ; [18F9: B9 08 00]
    CALL    zero_memory_words                                         ; [18FC: E8 70 F2]
    MOV     BYTE [var_lan_test_irq_flag], 01                    ; [18FF: C6 06 78 64 01]
    MOV     DX, io_lan_ca_pulse          ; Intel 82586 Ethernet Channel Attention / Trigger pulse ; [1904: BA 00 01]
    IN      AL, DX                                           ; [1907: EC]
    MOV     CX, FFFF                                         ; [1908: B9 FF FF]
    CALL    lan_selftest_wait_irq                                         ; [190B: E8 28 FF]
    CMP     AL, FF                                           ; [190E: 3C FF]
    JNZ     loc_1915                                         ; [1910: 75 03]
    JMPN    loc_1a17                                         ; [1912: E9 02 01]

loc_1915:
    PUSH    DS                                               ; [1915: 1E]
    PUSH    ES                                               ; [1916: 06]
    POP     DS                                               ; [1917: 1F]
    POP     ES                                               ; [1918: 07]
    MOV     DI, 641A                                         ; [1919: BF 1A 64]
    MOV     SI, lan_cfg_cmd_block                                         ; [191C: BE AB 28]
    MOV     CX, 0012                                         ; [191F: B9 12 00]
    REP MOVSB                                                ; [1922: F3 A4]
    PUSH    DS                                               ; [1924: 1E]
    PUSH    ES                                               ; [1925: 06]
    POP     DS                                               ; [1926: 1F]
    POP     ES                                               ; [1927: 07]
    MOV     BX, 640A                                         ; [1928: BB 0A 64]
    MOV     WORD [BX], 0000                                  ; [192B: C7 07 00 00]
    MOV     WORD [BX+02], 0100                               ; [192F: C7 47 02 00 01]
    CALL    lan_selftest_issue_ca_and_wait                                         ; [1934: E8 F3 FE]
    CMP     AL, FF                                           ; [1937: 3C FF]
    JNZ     loc_193e                                         ; [1939: 75 03]
    JMPN    loc_1a17                                         ; [193B: E9 D9 00]

loc_193e:
    MOV     BX, 641A                                         ; [193E: BB 1A 64]
    MOV     WORD [BX], 0000                                  ; [1941: C7 07 00 00]
    MOV     WORD [BX+02], E007                               ; [1945: C7 47 02 07 E0]
    MOV     WORD [BX+04], 0000                               ; [194A: C7 47 04 00 00]
    MOV     BX, 640A                                         ; [194F: BB 0A 64]
    MOV     WORD [BX], 0000                                  ; [1952: C7 07 00 00]
    MOV     WORD [BX+02], 0100                               ; [1956: C7 47 02 00 01]
    CALL    lan_selftest_issue_ca_and_wait                                         ; [195B: E8 CC FE]
    CMP     AL, FF                                           ; [195E: 3C FF]
    JNZ     loc_1965                                         ; [1960: 75 03]
    JMPN    loc_1a17                                         ; [1962: E9 B2 00]

loc_1965:
    MOV     BX, 641A                                         ; [1965: BB 1A 64]
    MOV     AX, WORD [BX]                                    ; [1968: 8B 07]
    TEST    AX, 2000                                         ; [196A: A9 00 20]
    JNZ     loc_1972                                         ; [196D: 75 03]
    JMPN    loc_1a40                                         ; [196F: E9 CE 00]

loc_1972:
    MOV     BX, 640A                                         ; [1972: BB 0A 64]
    CALL    lan_selftest_reset_and_ca                                         ; [1975: E8 D4 FE]
    CMP     AL, FF                                           ; [1978: 3C FF]
    JNZ     loc_197f                                         ; [197A: 75 03]
    JMPN    loc_1a17                                         ; [197C: E9 98 00]

loc_197f:
    PUSH    DS                                               ; [197F: 1E]
    PUSH    ES                                               ; [1980: 06]
    POP     DS                                               ; [1981: 1F]
    POP     ES                                               ; [1982: 07]
    MOV     DI, 641A                                         ; [1983: BF 1A 64]
    MOV     SI, lan_cfg_cmd_block                                         ; [1986: BE AB 28]
    MOV     CX, 0012                                         ; [1989: B9 12 00]
    REP MOVSB                                                ; [198C: F3 A4]
    PUSH    DS                                               ; [198E: 1E]
    PUSH    ES                                               ; [198F: 06]
    POP     DS                                               ; [1990: 1F]
    POP     ES                                               ; [1991: 07]
    IN      AL, io_ppi_portb             ; 8255 Port B bit 7: Sæt 'R' (Remote debug) i konfigurationstabel hvis tilstede; 8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1) ; [1992: E4 72]
    TEST    AL, 80                                           ; [1994: A8 80]
    JNZ     loc_199f                                         ; [1996: 75 07]
    MOV     BX, 641A                                         ; [1998: BB 1A 64]
    MOV     BYTE [BX+09], 52                                 ; [199B: C6 47 09 52]
loc_199f:
    MOV     BX, 640A                                         ; [199F: BB 0A 64]
    MOV     WORD [BX], 0000                                  ; [19A2: C7 07 00 00]
    MOV     WORD [BX+02], 0100                               ; [19A6: C7 47 02 00 01]
    CALL    lan_selftest_issue_ca_and_wait                                         ; [19AB: E8 7C FE]
    CMP     AL, FF                                           ; [19AE: 3C FF]
    JZ      loc_1a17                                         ; [19B0: 74 65]
    PUSH    DS                                               ; [19B2: 1E]
    PUSH    ES                                               ; [19B3: 06]
    POP     DS                                               ; [19B4: 1F]
    POP     ES                                               ; [19B5: 07]
    MOV     DI, 644C                                         ; [19B6: BF 4C 64]
    MOV     SI, lan_rfd_rbd                                         ; [19B9: BE D5 28]
    MOV     CX, 0020                                         ; [19BC: B9 20 00]
    REP MOVSB                                                ; [19BF: F3 A4]
    MOV     DI, 641A                                         ; [19C1: BF 1A 64]
    MOV     SI, 28BD                                         ; [19C4: BE BD 28]
    MOV     CX, 0010                                         ; [19C7: B9 10 00]
    REP MOVSB                                                ; [19CA: F3 A4]
    MOV     DI, 6438                                         ; [19CC: BF 38 64]
    MOV     SI, lan_tbd                                         ; [19CF: BE CD 28]
    MOV     CX, 0008                                         ; [19D2: B9 08 00]
    REP MOVSB                                                ; [19D5: F3 A4]
    PUSH    DS                                               ; [19D7: 1E]
    PUSH    ES                                               ; [19D8: 06]
    POP     DS                                               ; [19D9: 1F]
    POP     ES                                               ; [19DA: 07]
    MOV     BX, 640A                                         ; [19DB: BB 0A 64]
    MOV     WORD [BX], 0000                                  ; [19DE: C7 07 00 00]
    MOV     WORD [BX+02], 0110                               ; [19E2: C7 47 02 10 01]
    CALL    lan_selftest_issue_ca_and_wait                                         ; [19E7: E8 40 FE]
    CMP     AL, FF                                           ; [19EA: 3C FF]
    JZ      loc_1a17                                         ; [19EC: 74 29]
    MOV     BX, 641A                                         ; [19EE: BB 1A 64]
    MOV     AX, WORD [BX]                                    ; [19F1: 8B 07]
    TEST    AX, 2000                                         ; [19F3: A9 00 20]
    JZ      loc_1a53                                         ; [19F6: 74 5B]
    MOV     BX, 644C                                         ; [19F8: BB 4C 64]
    MOV     AX, WORD [BX]                                    ; [19FB: 8B 07]
    TEST    AX, 2000                                         ; [19FD: A9 00 20]
    JZ      loc_1a66                                         ; [1A00: 74 64]
    MOV     AX, 0400                                         ; [1A02: B8 00 04]
    MOV     BX, RAM_DMA_TEST_ADDR                                         ; [1A05: BB 00 24]
    MOV     CX, 0008                                         ; [1A08: B9 08 00]
    CALL    compare_memory_words                                         ; [1A0B: E8 73 F1]
    CMP     AL, 00                                           ; [1A0E: 3C 00]
    JZ      loc_1a17                                         ; [1A10: 74 05]
    MOV     BYTE [var_selftest_error_flags], 26 ; Selftest error flags buffer ; [1A12: C6 06 20 01 26]
loc_1a17:
    MOV     BX, 640A                                         ; [1A17: BB 0A 64]
    MOV     WORD [BX], 0000                                  ; [1A1A: C7 07 00 00]
    MOV     WORD [BX+02], 0080                               ; [1A1E: C7 47 02 80 00]
    MOV     DX, io_lan_ca_pulse          ; Intel 82586 Ethernet Channel Attention / Trigger pulse ; [1A23: BA 00 01]
    IN      AL, DX                                           ; [1A26: EC]
    STI                                                      ; [1A27: FB]
    MOV     CX, 0FA0                                         ; [1A28: B9 A0 0F]
    LOOP    $                            ; Busy-wait delay: 4000 loops (24000 CPU-cykler = 4.0 ms ved 6 MHz) ; [1A2B: E2 FE]
    CLI                                                      ; [1A2D: FA]
    CMP     BYTE [var_selftest_error_flags], 05 ; Selftest error flags buffer ; [1A2E: 80 3E 20 01 05]
    JNZ     loc_1a3a                                         ; [1A33: 75 05]
    MOV     BYTE [var_selftest_error_flags], 00 ; Selftest error flags buffer ; [1A35: C6 06 20 01 00]
loc_1a3a:
    MOV     DX, io_pic_icw2_ocw          ; 8259A PIC ICW2/OCW (Base vector 20h) ; [1A3A: BA 02 00]
    POP     AX                                               ; [1A3D: 58]
    OUT     DX, AL                                           ; [1A3E: EE]
    RETN                                                     ; [1A3F: C3]

loc_1a40:
    TEST    WORD [var_boot_status_flags], 0800 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1A40: F7 06 2D 01 00 08]
    JNZ     loc_1a17                                         ; [1A46: 75 CF]
    MOV     BYTE [var_selftest_error_flags], 24 ; Selftest error flags buffer ; [1A48: C6 06 20 01 24]
    MOV     [var_selftest_failing_dev], AX                   ; [1A4D: A3 25 01]
    JMPN    loc_1a17                                         ; [1A50: E9 C4 FF]

loc_1a53:
    TEST    WORD [var_boot_status_flags], 0800 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1A53: F7 06 2D 01 00 08]
    JNZ     loc_1a17                                         ; [1A59: 75 BC]
    MOV     BYTE [var_selftest_error_flags], 25 ; Selftest error flags buffer ; [1A5B: C6 06 20 01 25]
    MOV     [var_selftest_failing_dev], AX                   ; [1A60: A3 25 01]
    JMPN    loc_1a17                                         ; [1A63: E9 B1 FF]

loc_1a66:
    TEST    WORD [var_boot_status_flags], 0800 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1A66: F7 06 2D 01 00 08]
    JNZ     loc_1a17                                         ; [1A6C: 75 A9]
    MOV     BYTE [var_selftest_error_flags], 28 ; Selftest error flags buffer ; [1A6E: C6 06 20 01 28]
    MOV     [var_selftest_failing_dev], AX                   ; [1A73: A3 25 01]
    JMPN    loc_1a17                                         ; [1A76: E9 9E FF]

; ----------------------------------------------------------------------------
; diag_test_8255_ppi (ROM: 52B9h, FB84:1A79h)
; ----------------------------------------------------------------------------
diag_test_8255_ppi:
    MOV     DX, io_ppi_portc             ; 8255 PPI Port C (Kbd enable, Gfx mode, NVRAM bank) ; [1A79: BA 74 00]
    IN      AL, DX                                           ; [1A7C: EC]
    PUSH    AX                                               ; [1A7D: 50]
    MOV     BL, C0                                           ; [1A7E: B3 C0]
loc_1a80:
    MOV     AL, BL                                           ; [1A80: 8A C3]
    OUT     DX, AL                                           ; [1A82: EE]
    NOT     AL                                               ; [1A83: F6 D0]
    IN      AL, DX                                           ; [1A85: EC]
    CMP     AL, BL                                           ; [1A86: 3A C3]
    JNZ     loc_1ac0                                         ; [1A88: 75 36]
    AND     BL, 3F                                           ; [1A8A: 80 E3 3F]
    SHL     BL, 1                                            ; [1A8D: D0 E3]
    AND     BL, 3F                                           ; [1A8F: 80 E3 3F]
    ADD     BL, C0                                           ; [1A92: 80 C3 C0]
    CMP     BL, C0                                           ; [1A95: 80 FB C0]
    JNZ     loc_1a80                                         ; [1A98: 75 E6]
    MOV     BL, FE                                           ; [1A9A: B3 FE]
loc_1a9c:
    MOV     AL, BL                                           ; [1A9C: 8A C3]
    OUT     DX, AL                                           ; [1A9E: EE]
    NOT     AL                                               ; [1A9F: F6 D0]
    IN      AL, DX                                           ; [1AA1: EC]
    CMP     AL, BL                                           ; [1AA2: 3A C3]
    JNZ     loc_1ac0                                         ; [1AA4: 75 1A]
    AND     BL, 3F                                           ; [1AA6: 80 E3 3F]
    ADD     BL, C0                                           ; [1AA9: 80 C3 C0]
    SHL     BL, 1                                            ; [1AAC: D0 E3]
    AND     BL, 3E                                           ; [1AAE: 80 E3 3E]
    ADD     BL, C1                                           ; [1AB1: 80 C3 C1]
    CMP     BL, FF                                           ; [1AB4: 80 FB FF]
    JNZ     loc_1a9c                                         ; [1AB7: 75 E3]
loc_1ab9:
    POP     AX                                               ; [1AB9: 58]
    OUT     DX, AL                                           ; [1ABA: EE]
    MOV     DX, io_i82730_reset          ; Intel 82730 CRT Text Coprocessor Reset (IRST) ; [1ABB: BA 30 02]
    OUT     DX, AX                                           ; [1ABE: EF]
    RETN                                                     ; [1ABF: C3]

loc_1ac0:
    TEST    WORD [var_boot_status_flags], 0400 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1AC0: F7 06 2D 01 00 04]
    JNZ     loc_1ab9                                         ; [1AC6: 75 F1]
    MOV     BYTE [var_selftest_error_flags], 12 ; Selftest error flags buffer ; [1AC8: C6 06 20 01 12]
    MOV     AH, 00                                           ; [1ACD: B4 00]
    MOV     BH, 00                                           ; [1ACF: B7 00]
    MOV     WORD [var_selftest_error_count], BX              ; [1AD1: 89 1E 23 01]
    MOV     [var_selftest_failing_dev], AX                   ; [1AD5: A3 25 01]
    JMPS    loc_1ab9                                         ; [1AD8: EB DF]

; ----------------------------------------------------------------------------
; diag_test_nvram (ROM: 531Ah, FB84:1ADAh)
; ----------------------------------------------------------------------------
diag_test_nvram:
    CALL    nvram_compute_checksum                                         ; [1ADA: E8 DD 22]
    CMP     BL, AA                                           ; [1ADD: 80 FB AA]
    JZ      loc_1af5                                         ; [1AE0: 74 13]
    TEST    WORD [var_boot_status_flags], 0400 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1AE2: F7 06 2D 01 00 04]
    JNZ     loc_1af5                                         ; [1AE8: 75 0B]
    MOV     BYTE [var_selftest_error_flags], 13 ; Selftest error flags buffer ; [1AEA: C6 06 20 01 13]
    MOV     BH, 00                                           ; [1AEF: B7 00]
    MOV     WORD [var_selftest_failing_dev], BX              ; [1AF1: 89 1E 25 01]
loc_1af5:
    RETN                                                     ; [1AF5: C3]

; ----------------------------------------------------------------------------
; diag_test_centronics_local (ROM: 5336h, FB84:1AF6h)
; ----------------------------------------------------------------------------
diag_test_centronics_local:
    TEST    WORD [var_boot_status_flags], 1000 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1AF6: F7 06 2D 01 00 10]
    JNZ     loc_1b1d                                         ; [1AFC: 75 1F]
    MOV     DX, io_centronics_ctrl       ; Centronics Printer Control register ; [1AFE: BA 60 02]
    MOV     BX, str_centronics_local_test_params                                         ; [1B01: BB 73 29]
    MOV     CX, 0004                                         ; [1B04: B9 04 00]
loc_1b07:
    MOV     AL, BYTE [ES:BX]                                 ; [1B07: 26 8A 07]
    OUT     DX, AL                                           ; [1B0A: EE]
    MOV     AX, 000F                                         ; [1B0B: B8 0F 00]
    CALL    timer_tick_wait_ax                               ; [1B0E: E8 B7 F0]
    INC     BX                                               ; [1B11: 43]
    IN      AL, DX                                           ; [1B12: EC]
    AND     AL, 60                                           ; [1B13: 24 60]
    CMP     AL, BYTE [ES:BX]                                 ; [1B15: 26 3A 07]
    JNZ     loc_1b5b                                         ; [1B18: 75 41]
    INC     BX                                               ; [1B1A: 43]
    LOOP    loc_1b07                                         ; [1B1B: E2 EA]
loc_1b1d:
    MOV     DX, io_centronics_data       ; Centronics Printer Data register ; [1B1D: BA 50 02]
    MOV     BL, 00                                           ; [1B20: B3 00]
loc_1b22:
    MOV     AL, BL                                           ; [1B22: 8A C3]
    OUT     DX, AL                                           ; [1B24: EE]
    MOV     AX, [var_timer0_tick_count]  ; Timer 0 tick counter (incremented by timer ISR) ; [1B25: A1 35 01]
    IN      AL, DX                                           ; [1B28: EC]
    CMP     AL, BL                                           ; [1B29: 3A C3]
    JNZ     loc_1b6f                                         ; [1B2B: 75 42]
    CMP     BL, 00                                           ; [1B2D: 80 FB 00]
    JNZ     loc_1b36                                         ; [1B30: 75 04]
    MOV     BL, 01                                           ; [1B32: B3 01]
    JMPS    loc_1b22                                         ; [1B34: EB EC]

loc_1b36:
    SHL     BL, 1                                            ; [1B36: D0 E3]
    JNC     loc_1b22                                         ; [1B38: 73 E8]
    MOV     BL, FF                                           ; [1B3A: B3 FF]
loc_1b3c:
    MOV     AL, BL                                           ; [1B3C: 8A C3]
    OUT     DX, AL                                           ; [1B3E: EE]
    MOV     AX, [var_timer0_tick_count]  ; Timer 0 tick counter (incremented by timer ISR) ; [1B3F: A1 35 01]
    IN      AL, DX                                           ; [1B42: EC]
    CMP     AL, BL                                           ; [1B43: 3A C3]
    JNZ     loc_1b6f                                         ; [1B45: 75 28]
    CMP     BL, FF                                           ; [1B47: 80 FB FF]
    JNZ     loc_1b50                                         ; [1B4A: 75 04]
    MOV     BL, FE                                           ; [1B4C: B3 FE]
    JMPS    loc_1b3c                                         ; [1B4E: EB EC]

loc_1b50:
    SHL     BL, 1                                            ; [1B50: D0 E3]
    JC      loc_1b3c                                         ; [1B52: 72 E8]
loc_1b54:
    MOV     DX, io_centronics_ctrl       ; Centronics Printer Control register ; [1B54: BA 60 02]
    XOR     AL, AL                                           ; [1B57: 32 C0]
    OUT     DX, AL                                           ; [1B59: EE]
    RETN                                                     ; [1B5A: C3]

loc_1b5b:
    TEST    WORD [var_boot_status_flags], 0800 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1B5B: F7 06 2D 01 00 08]
    JNZ     loc_1b1d                                         ; [1B61: 75 BA]
    MOV     AH, BYTE [ES:BX]                                 ; [1B63: 26 8A 27]
    MOV     BL, AH                                           ; [1B66: 8A DC]
    MOV     BYTE [var_selftest_error_flags], 18 ; Selftest error flags buffer ; [1B68: C6 06 20 01 18]
    JMPS    loc_1b7c                                         ; [1B6D: EB 0D]

loc_1b6f:
    TEST    WORD [var_boot_status_flags], 0400 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1B6F: F7 06 2D 01 00 04]
    JNZ     loc_1b54                                         ; [1B75: 75 DD]
    MOV     BYTE [var_selftest_error_flags], 19 ; Selftest error flags buffer ; [1B77: C6 06 20 01 19]
loc_1b7c:
    XOR     AH, AH                                           ; [1B7C: 32 E4]
    XOR     BH, BH                                           ; [1B7E: 32 FF]
    MOV     WORD [var_selftest_error_count], BX              ; [1B80: 89 1E 23 01]
    MOV     [var_selftest_failing_dev], AX                   ; [1B84: A3 25 01]
    JMPS    loc_1b54                                         ; [1B87: EB CB]

; ----------------------------------------------------------------------------
; diag_test_cassette (ROM: 53C9h, FB84:1B89h)
; ----------------------------------------------------------------------------
diag_test_cassette:
    MOV     DX, io_ppi_ctrl              ; 8255 PPI Control word (Mode setup) ; [1B89: BA 76 00]
    MOV     AL, 03                       ; 8255 BSR: Sæt Port C bit 1 (Båndoptager motor off) ; [1B8C: B0 03]
    OUT     DX, AL                                           ; [1B8E: EE]
    MOV     AL, 00                       ; 8255 BSR: Nulstil Port C bit 0 (Båndoptager interface disable) ; [1B8F: B0 00]
    OUT     DX, AL                                           ; [1B91: EE]
    MOV     DX, io_i186_timer0_max_a     ; 80186 Timer 0 Max Count A register (T0CMPA) ; [1B92: BA 52 FF]
    MOV     AX, 02EE                     ; 80186 Timer 0 test: T0CMPA = 750 decimal ticks (02EEh) ; [1B95: B8 EE 02]
    OUT     DX, AX                                           ; [1B98: EF]
    MOV     DX, io_i186_timer0_max_b     ; 80186 Timer 0 Max Count B register (T0CMPB) ; [1B99: BA 54 FF]
    MOV     AX, 02EE                     ; 80186 Timer 0 test: T0CMPB = 750 decimal ticks (02EEh) ; [1B9C: B8 EE 02]
    OUT     DX, AX                                           ; [1B9F: EF]
    MOV     DX, io_i186_timer0_ctrl      ; 80186 Timer 0 Mode / Control register (T0CON) ; [1BA0: BA 56 FF]
    MOV     AX, C013                     ; 80186 Timer 0 test: T0CON enable continuous mode (C013h) ; [1BA3: B8 13 C0]
    OUT     DX, AX                                           ; [1BA6: EF]
    MOV     DX, io_ppi_ctrl              ; 8255 PPI Control word (Mode setup) ; [1BA7: BA 76 00]
    MOV     AL, 01                       ; 8255 BSR: Sæt Port C bit 0 (Båndoptager interface enable) ; [1BAA: B0 01]
    OUT     DX, AL                                           ; [1BAC: EE]
    MOV     CX, 0028                                         ; [1BAD: B9 28 00]
    MOV     DX, io_i186_timer0_ctrl      ; 80186 Timer 0 Mode / Control register (T0CON) ; [1BB0: BA 56 FF]
loc_1bb3:
    IN      AX, DX                                           ; [1BB3: ED]
    TEST    AL, 20                                           ; [1BB4: A8 20]
    JZ      loc_1bb3                                         ; [1BB6: 74 FB]
    MOV     AX, C013                     ; 80186 Timer 0 kontrol: Genstart tæller (C013h) ; [1BB8: B8 13 C0]
    OUT     DX, AX                                           ; [1BBB: EF]
    LOOP    loc_1bb3                                         ; [1BBC: E2 F5]
    MOV     CX, 00C8                                         ; [1BBE: B9 C8 00]
loc_1bc1:
    MOV     DX, io_i186_timer0_count     ; 80186 Timer 0 Count register (T0CNT) ; [1BC1: BA 50 FF]
loc_1bc4:
    IN      AX, DX                                           ; [1BC4: ED]
    CMP     AX, 0177                                         ; [1BC5: 3D 77 01]
    JC      loc_1bc4                                         ; [1BC8: 72 FA]
    MOV     DX, io_i186_timer0_ctrl      ; 80186 Timer 0 Mode / Control register (T0CON) ; [1BCA: BA 56 FF]
    IN      AX, DX                                           ; [1BCD: ED]
    MOV     BL, 01                                           ; [1BCE: B3 01]
    AND     AH, 10                                           ; [1BD0: 80 E4 10]
    CMP     AH, 10                                           ; [1BD3: 80 FC 10]
    JZ      loc_1bda                                         ; [1BD6: 74 02]
    MOV     BL, 00                                           ; [1BD8: B3 00]
loc_1bda:
    MOV     DX, io_ppi_porta             ; 8255 PPI Port A (Memory size, Cassette, iSBX) ; [1BDA: BA 70 00]
    MOV     AH, 00                                           ; [1BDD: B4 00]
    IN      AL, DX                                           ; [1BDF: EC]
    AND     AL, 01                                           ; [1BE0: 24 01]
    CMP     AL, BL                                           ; [1BE2: 3A C3]
    JNZ     loc_1bfe                                         ; [1BE4: 75 18]
    MOV     DX, io_i186_timer0_ctrl      ; 80186 Timer 0 Mode / Control register (T0CON) ; [1BE6: BA 56 FF]
    MOV     AX, C013                     ; 80186 Timer 0 kontrol: Genstart tæller (C013h) ; [1BE9: B8 13 C0]
    OUT     DX, AX                                           ; [1BEC: EF]
loc_1bed:
    IN      AX, DX                                           ; [1BED: ED]
    TEST    AL, 20                                           ; [1BEE: A8 20]
    JZ      loc_1bed                                         ; [1BF0: 74 FB]
    LOOP    loc_1bc1                                         ; [1BF2: E2 CD]
    JMPN    loc_1c16                                         ; [1BF4: E9 1F 00]

loc_1bf7:
    MOV     DX, io_ppi_ctrl              ; 8255 PPI Control word (Mode setup) ; [1BF7: BA 76 00]
    MOV     AL, 00                       ; 8255 BSR: Nulstil Port C bit 0 (Båndoptager interface disable) ; [1BFA: B0 00]
    OUT     DX, AL                                           ; [1BFC: EE]
    RETN                                                     ; [1BFD: C3]

loc_1bfe:
    TEST    WORD [var_boot_status_flags], 0400 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1BFE: F7 06 2D 01 00 04]
    JNZ     loc_1bf7                                         ; [1C04: 75 F1]
    MOV     BYTE [var_selftest_error_flags], 20 ; Selftest error flags buffer ; [1C06: C6 06 20 01 20]
loc_1c0b:
    MOV     BH, 00                                           ; [1C0B: B7 00]
    MOV     WORD [var_selftest_error_count], BX              ; [1C0D: 89 1E 23 01]
    MOV     [var_selftest_failing_dev], AX                   ; [1C11: A3 25 01]
    JMPS    loc_1bf7                                         ; [1C14: EB E1]

loc_1c16:
    MOV     DX, io_ppi_porta             ; 8255 PPI Port A (Memory size, Cassette, iSBX) ; [1C16: BA 70 00]
    IN      AL, DX                                           ; [1C19: EC]
    AND     AL, 01                                           ; [1C1A: 24 01]
    MOV     BL, AL                                           ; [1C1C: 8A D8]
loc_1c1e:
    IN      AL, DX                                           ; [1C1E: EC]
    AND     AL, 01                                           ; [1C1F: 24 01]
    CMP     BL, AL                                           ; [1C21: 3A D8]
    JZ      loc_1c1e                                         ; [1C23: 74 F9]
    MOV     DX, io_i186_timer0_count     ; 80186 Timer 0 Count register (T0CNT) ; [1C25: BA 50 FF]
    IN      AX, DX                                           ; [1C28: ED]
    MOV     BX, 0000                                         ; [1C29: BB 00 00]
    CMP     AX, 0118                                         ; [1C2C: 3D 18 01]
    JNC     loc_1c34                                         ; [1C2F: 73 03]
    JMPN    loc_1bf7                                         ; [1C31: E9 C3 FF]

loc_1c34:
    TEST    WORD [var_boot_status_flags], 0400 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1C34: F7 06 2D 01 00 04]
    JNZ     loc_1bf7                                         ; [1C3A: 75 BB]
    MOV     BYTE [var_selftest_error_flags], 21 ; Selftest error flags buffer ; [1C3C: C6 06 20 01 21]
    JMPN    loc_1c0b                                         ; [1C41: E9 C7 FF]

; ----------------------------------------------------------------------------
; crt_test_wait_or_freeze (ROM: 5484h, FB84:1C44h)
; Venter i display-testbillede og fryser saa laenge tast 1 holdes nede
; ----------------------------------------------------------------------------
crt_test_wait_or_freeze:
    MOV     CX, 000A                                         ; [1C44: B9 0A 00]
loc_1c47:
    STI                                                      ; [1C47: FB]
    MOV     AX, C350                                         ; [1C48: B8 50 C3]
    CALL    busy_loop_delay_ax                               ; [1C4B: E8 70 EF]
    CLI                                                      ; [1C4E: FA]
    LOOP    loc_1c47                                         ; [1C4F: E2 F6]
    CMP     BYTE [var_kbd_ascii_char], 31 ; Keyboard ASCII char buffer ; [1C51: 80 3E 33 01 31]
    JZ      crt_test_wait_or_freeze                                         ; [1C56: 74 EC]
    RETN                                                     ; [1C58: C3]

; ----------------------------------------------------------------------------
; diag_test_82730_crt (ROM: 5499h, FB84:1C59h)
; ----------------------------------------------------------------------------
diag_test_82730_crt:
    MOV     AX, [var_boot_status_flags]  ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1C59: A1 2D 01]
    PUSH    AX                                               ; [1C5C: 50]
    AND     AX, 7FFF                                         ; [1C5D: 25 FF 7F]
    MOV     [var_boot_status_flags], AX  ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1C60: A3 2D 01]
    CALL    mute_sound_chip                                  ; [1C63: E8 D0 F7]
    CALL    get_cursor_pos                                         ; [1C66: E8 FE E5]
    PUSH    AX                                               ; [1C69: 50]
    MOV     AL, 00                                           ; [1C6A: B0 00]
    MOV     AH, 30                                           ; [1C6C: B4 30]
    CALL    set_cursor_pos                                   ; [1C6E: E8 08 E6]
    MOV     AX, 29B0                                         ; [1C71: B8 B0 29]
    MOV     CX, 001C                                         ; [1C74: B9 1C 00]
    CALL    print_string_es_ax                               ; [1C77: E8 32 E7]
    POP     AX                                               ; [1C7A: 58]
    CALL    set_cursor_pos                                   ; [1C7B: E8 FB E5]
    MOV     CX, 00F0                                         ; [1C7E: B9 F0 00]
loc_1c81:
    MOV     BX, 01DD                                         ; [1C81: BB DD 01]
    MOV     SI, 000B                                         ; [1C84: BE 0B 00]
    MOV     DX, io_ppi_portb             ; 8255 Port B bit 6: Vælg font (0 = 15 kHz DK710 Piccoline, 40h = 22 kHz DK914 Partner); 8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1) ; [1C87: BA 72 00]
    IN      AL, DX                                           ; [1C8A: EC]
    AND     AL, 40                                           ; [1C8B: 24 40]
    JZ      loc_1c95                                         ; [1C8D: 74 06]
    MOV     BX, 0D40                                         ; [1C8F: BB 40 0D]
    MOV     SI, 000F                                         ; [1C92: BE 0F 00]
loc_1c95:
    MOV     AL, BYTE [ES:BX]                                 ; [1C95: 26 8A 07]
    CMP     AL, 00                                           ; [1C98: 3C 00]
    JZ      loc_1ca3                                         ; [1C9A: 74 07]
    CALL    conout_char                                      ; [1C9C: E8 F9 E5]
    ADD     BX, SI                                           ; [1C9F: 03 DE]
    JMPS    loc_1c95                                         ; [1CA1: EB F2]

loc_1ca3:
    MOV     SI, 001D                                         ; [1CA3: BE 1D 00]
    INC     BX                                               ; [1CA6: 43]
loc_1ca7:
    MOV     AX, WORD [ES:BX]                                 ; [1CA7: 26 8B 07]
    CMP     AX, 0000                                         ; [1CAA: 3D 00 00]
    JZ      loc_1cb9                                         ; [1CAD: 74 0A]
    MOV     AL, BYTE [ES:BX]                                 ; [1CAF: 26 8A 07]
    CALL    conout_char                                      ; [1CB2: E8 E3 E5]
    ADD     BX, SI                                           ; [1CB5: 03 DE]
    JMPS    loc_1ca7                                         ; [1CB7: EB EE]

loc_1cb9:
    LOOP    loc_1c81                                         ; [1CB9: E2 C6]
    CALL    crt_test_wait_or_freeze                                         ; [1CBB: E8 86 FF]
    MOV     CX, 0812                                         ; [1CBE: B9 12 08]
    MOV     AL, 48                                           ; [1CC1: B0 48]
loc_1cc3:
    CALL    conout_char                                      ; [1CC3: E8 D2 E5]
    LOOP    loc_1cc3                                         ; [1CC6: E2 FB]
    CALL    crt_test_wait_or_freeze                                         ; [1CC8: E8 79 FF]
    MOV     BX, 0000                                         ; [1CCB: BB 00 00]
    MOV     CX, 0020                                         ; [1CCE: B9 20 00]
    MOV     AL, F0                       ; Intel 82730 Display test: Palet-testmønster (F0h) ; [1CD1: B0 F0]
loc_1cd3:
    MOV     DX, io_palette_base          ; Palette RAM base (180h - 19Fh) ; [1CD3: BA 80 01]
    ADD     DX, BX                                           ; [1CD6: 03 D3]
    OUT     DX, AL                                           ; [1CD8: EE]
    INC     AL                                               ; [1CD9: FE C0]
    INC     BX                                               ; [1CDB: 43]
    INC     BX                                               ; [1CDC: 43]
    SUB     AL, 10                                           ; [1CDD: 2C 10]
    LOOP    loc_1cd3                                         ; [1CDF: E2 F2]
    MOV     CX, 001A                                         ; [1CE1: B9 1A 00]
loc_1ce4:
    PUSH    CX                                               ; [1CE4: 51]
    CALL    wait_key_press                                   ; [1CE5: E8 E1 E6]
    POP     CX                                               ; [1CE8: 59]
    LOOP    loc_1ce4                                         ; [1CE9: E2 F9]
    PUSH    ES                                               ; [1CEB: 06]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [1CEC: B8 00 30]
    MOV     ES, AX                                           ; [1CEF: 8E C0]
    MOV     BX, 4000                                         ; [1CF1: BB 00 40]
    ADD     BX, 0280                                         ; [1CF4: 81 C3 80 02]
    XOR     AH, AH                                           ; [1CF8: 32 E4]
    MOV     CX, 0020                                         ; [1CFA: B9 20 00]
loc_1cfd:
    PUSH    CX                                               ; [1CFD: 51]
    MOV     CX, 0004                                         ; [1CFE: B9 04 00]
loc_1d01:
    PUSH    CX                                               ; [1D01: 51]
    MOV     AL, 30                                           ; [1D02: B0 30]
    MOV     CX, 000A                                         ; [1D04: B9 0A 00]
loc_1d07:
    MOV     WORD [ES:BX+04], AX                              ; [1D07: 26 89 47 04]
    INC     AL                                               ; [1D0B: FE C0]
    INC     BX                                               ; [1D0D: 43]
    INC     BX                                               ; [1D0E: 43]
    LOOP    loc_1d07                                         ; [1D0F: E2 F6]
    POP     CX                                               ; [1D11: 59]
    LOOP    loc_1d01                                         ; [1D12: E2 ED]
    ADD     AH, 04                                           ; [1D14: 80 C4 04]
    POP     CX                                               ; [1D17: 59]
    LOOP    loc_1cfd                                         ; [1D18: E2 E3]
    POP     ES                                               ; [1D1A: 07]
    CALL    crt_test_wait_or_freeze                                         ; [1D1B: E8 26 FF]
    PUSH    ES                                               ; [1D1E: 06]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [1D1F: B8 00 30]
    MOV     ES, AX                                           ; [1D22: 8E C0]
    MOV     DI, 4000                                         ; [1D24: BF 00 40]
    ADD     DI, 00A0                                         ; [1D27: 81 C7 A0 00]
    MOV     CX, 0730                                         ; [1D2B: B9 30 07]
    XOR     AX, AX                                           ; [1D2E: 33 C0]
    CLD                                                      ; [1D30: FC]
    REP STOSW                                                ; [1D31: F3 AB]
    POP     ES                                               ; [1D33: 07]
    MOV     CX, 07D0                                         ; [1D34: B9 D0 07]
loc_1d37:
    MOV     AL, FF                                           ; [1D37: B0 FF]
    CALL    conout_char                                      ; [1D39: E8 5C E5]
    MOV     AL, 37                                           ; [1D3C: B0 37]
    CALL    conout_char                                      ; [1D3E: E8 57 E5]
    MOV     AL, 35                                           ; [1D41: B0 35]
    CALL    conout_char                                      ; [1D43: E8 52 E5]
    MOV     AL, 39                                           ; [1D46: B0 39]
    CALL    conout_char                                      ; [1D48: E8 4D E5]
    LOOP    loc_1d37                                         ; [1D4B: E2 EA]
    CALL    crt_test_wait_or_freeze                                         ; [1D4D: E8 F4 FE]
    MOV     DX, io_ppi_ctrl              ; 8255 PPI Control word (Mode setup) ; [1D50: BA 76 00]
    MOV     AL, 0C                       ; 8255 BSR: Nulstil Port C bit 6 (Skærm timing test) ; [1D53: B0 0C]
    OUT     DX, AL                                           ; [1D55: EE]
    CALL    crt_test_wait_or_freeze                                         ; [1D56: E8 EB FE]
    MOV     CX, 001A                                         ; [1D59: B9 1A 00]
loc_1d5c:
    PUSH    CX                                               ; [1D5C: 51]
    CALL    wait_key_press                                   ; [1D5D: E8 69 E6]
    POP     CX                                               ; [1D60: 59]
    LOOP    loc_1d5c                                         ; [1D61: E2 F9]
    CALL    crt_test_wait_or_freeze                                         ; [1D63: E8 DE FE]
    MOV     DX, io_ppi_ctrl              ; 8255 PPI Control word (Mode setup) ; [1D66: BA 76 00]
    MOV     AL, 0D                       ; 8255 BSR: Sæt Port C bit 6 (Skærm timing test) ; [1D69: B0 0D]
    OUT     DX, AL                                           ; [1D6B: EE]
    CALL    mute_sound_chip                                  ; [1D6C: E8 C7 F6]
    MOV     BX, 0000                                         ; [1D6F: BB 00 00]
    MOV     CX, 0010                                         ; [1D72: B9 10 00]
    MOV     AL, F0                       ; Palette RAM testmønster (F0h) ; [1D75: B0 F0]
loc_1d77:
    MOV     DX, io_palette_base          ; Palette RAM base (180h - 19Fh) ; [1D77: BA 80 01]
    ADD     DX, BX                                           ; [1D7A: 03 D3]
    OUT     DX, AL                                           ; [1D7C: EE]
    NOT     AL                                               ; [1D7D: F6 D0]
    INC     BX                                               ; [1D7F: 43]
    INC     BX                                               ; [1D80: 43]
    LOOP    loc_1d77                                         ; [1D81: E2 F4]
    POP     AX                                               ; [1D83: 58]
    MOV     [var_boot_status_flags], AX  ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1D84: A3 2D 01]
    RETN                                                     ; [1D87: C3]

; ----------------------------------------------------------------------------
; diag_test_centronics_remote (ROM: 55C8h, FB84:1D88h)
; ----------------------------------------------------------------------------
diag_test_centronics_remote:
    CMP     BYTE [var_hw_dpa_present], FF                  ; [1D88: 80 3E 5F 00 FF]
    JZ      loc_1d99                                         ; [1D8D: 74 0A]
    MOV     AX, str_hw_no_dpa                                         ; [1D8F: B8 E3 25]
    MOV     CX, 0011                                         ; [1D92: B9 11 00]
    CALL    print_string_es_ax                               ; [1D95: E8 14 E6]
    RETN                                                     ; [1D98: C3]

loc_1d99:
    MOV     DX, io_floppy_status_aux     ; Floppy Auxiliary Status register ; [1D99: BA 92 02]
    OUT     DX, AL                                           ; [1D9C: EE]
    MOV     CX, 0032                                         ; [1D9D: B9 32 00]
loc_1da0:
    MOV     DX, io_floppy_status_aux     ; Floppy Auxiliary Status register ; [1DA0: BA 92 02]
    MOV     AL, FF                       ; Centronics printer test: Send FFh til databus ; [1DA3: B0 FF]
    OUT     DX, AL                                           ; [1DA5: EE]
    IN      AL, DX                                           ; [1DA6: EC]
    TEST    AL, 80                                           ; [1DA7: A8 80]
    JZ      loc_1dc2                                         ; [1DA9: 74 17]
    MOV     AX, 0001                                         ; [1DAB: B8 01 00]
    CALL    timer_tick_wait_ax                               ; [1DAE: E8 17 EE]
    DEC     CX                                               ; [1DB1: 49]
    JNZ     loc_1da0                                         ; [1DB2: 75 EC]
    MOV     AX, str_hw_remote_printer                                         ; [1DB4: B8 C9 25]
    MOV     CX, 001A                                         ; [1DB7: B9 1A 00]
    CALL    print_string_es_ax                               ; [1DBA: E8 EF E5]
    MOV     DX, io_floppy_param          ; Floppy Parameter register ; [1DBD: BA 94 02]
    OUT     DX, AL                                           ; [1DC0: EE]
    RETN                                                     ; [1DC1: C3]

loc_1dc2:
    TEST    WORD [var_boot_status_flags], 1000 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1DC2: F7 06 2D 01 00 10]
    JNZ     loc_1de9                                         ; [1DC8: 75 1F]
    MOV     DX, io_floppy_ext            ; Floppy Extended register ; [1DCA: BA 8C 02]
    MOV     BX, str_flexible_disk_test_params                                         ; [1DCD: BB 07 2A]
    MOV     CX, 0004                                         ; [1DD0: B9 04 00]
loc_1dd3:
    MOV     AL, BYTE [ES:BX]                                 ; [1DD3: 26 8A 07]
    OUT     DX, AL                                           ; [1DD6: EE]
    MOV     AX, 000F                                         ; [1DD7: B8 0F 00]
    CALL    timer_tick_wait_ax                               ; [1DDA: E8 EB ED]
    INC     BX                                               ; [1DDD: 43]
    IN      AL, DX                                           ; [1DDE: EC]
    AND     AL, 60                                           ; [1DDF: 24 60]
    CMP     AL, BYTE [ES:BX]                                 ; [1DE1: 26 3A 07]
    JNZ     loc_1e2b                                         ; [1DE4: 75 45]
    INC     BX                                               ; [1DE6: 43]
    LOOP    loc_1dd3                                         ; [1DE7: E2 EA]
loc_1de9:
    MOV     DX, io_floppy_test_ctrl      ; WD2797 Floppy Test / Motor control register ; [1DE9: BA 8A 02]
    MOV     BL, 00                                           ; [1DEC: B3 00]
loc_1dee:
    MOV     AL, BL                                           ; [1DEE: 8A C3]
    OUT     DX, AL                                           ; [1DF0: EE]
    MOV     AX, [var_timer0_tick_count]  ; Timer 0 tick counter (incremented by timer ISR) ; [1DF1: A1 35 01]
    IN      AL, DX                                           ; [1DF4: EC]
    CMP     AL, BL                                           ; [1DF5: 3A C3]
    JNZ     loc_1e3f                                         ; [1DF7: 75 46]
    CMP     BL, 00                                           ; [1DF9: 80 FB 00]
    JNZ     loc_1e02                                         ; [1DFC: 75 04]
    MOV     BL, 01                                           ; [1DFE: B3 01]
    JMPS    loc_1dee                                         ; [1E00: EB EC]

loc_1e02:
    SHL     BL, 1                                            ; [1E02: D0 E3]
    JNC     loc_1dee                                         ; [1E04: 73 E8]
    MOV     BL, FF                                           ; [1E06: B3 FF]
loc_1e08:
    MOV     AL, BL                                           ; [1E08: 8A C3]
    OUT     DX, AL                                           ; [1E0A: EE]
    MOV     AX, [var_timer0_tick_count]  ; Timer 0 tick counter (incremented by timer ISR) ; [1E0B: A1 35 01]
    IN      AL, DX                                           ; [1E0E: EC]
    CMP     AL, BL                                           ; [1E0F: 3A C3]
    JNZ     loc_1e3f                                         ; [1E11: 75 2C]
    CMP     BL, FF                                           ; [1E13: 80 FB FF]
    JNZ     loc_1e1c                                         ; [1E16: 75 04]
    MOV     BL, FE                                           ; [1E18: B3 FE]
    JMPS    loc_1e08                                         ; [1E1A: EB EC]

loc_1e1c:
    SHL     BL, 1                                            ; [1E1C: D0 E3]
    JC      loc_1e08                                         ; [1E1E: 72 E8]
loc_1e20:
    MOV     DX, io_floppy_ext            ; Floppy Extended register ; [1E20: BA 8C 02]
    XOR     AL, AL                                           ; [1E23: 32 C0]
    OUT     DX, AL                                           ; [1E25: EE]
    MOV     DX, io_floppy_param          ; Floppy Parameter register ; [1E26: BA 94 02]
    OUT     DX, AL                                           ; [1E29: EE]
    RETN                                                     ; [1E2A: C3]

loc_1e2b:
    TEST    WORD [var_boot_status_flags], 0800 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1E2B: F7 06 2D 01 00 08]
    JNZ     loc_1de9                                         ; [1E31: 75 B6]
    MOV     AH, BYTE [ES:BX]                                 ; [1E33: 26 8A 27]
    MOV     BL, AH                                           ; [1E36: 8A DC]
    MOV     BYTE [var_selftest_error_flags], 22 ; Selftest error flags buffer ; [1E38: C6 06 20 01 22]
    JMPS    loc_1e4c                                         ; [1E3D: EB 0D]

loc_1e3f:
    TEST    WORD [var_boot_status_flags], 0400 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1E3F: F7 06 2D 01 00 04]
    JNZ     loc_1e20                                         ; [1E45: 75 D9]
    MOV     BYTE [var_selftest_error_flags], 23 ; Selftest error flags buffer ; [1E47: C6 06 20 01 23]
loc_1e4c:
    XOR     AH, AH                                           ; [1E4C: 32 E4]
    XOR     BH, BH                                           ; [1E4E: 32 FF]
    MOV     WORD [var_selftest_error_count], BX              ; [1E50: 89 1E 23 01]
    MOV     [var_selftest_failing_dev], AX                   ; [1E54: A3 25 01]
    JMPS    loc_1e20                                         ; [1E57: EB C7]

; ----------------------------------------------------------------------------
; fdc_selftest_probe_drives (ROM: 5699h, FB84:1E59h)
; Prober diskettedrev 0 og 1 via WD2797 ready-status til 0000:647Ah..647Bh
; ----------------------------------------------------------------------------
fdc_selftest_probe_drives:
    PUSH    AX                                               ; [1E59: 50]
    PUSH    BX                                               ; [1E5A: 53]
    PUSH    CX                                               ; [1E5B: 51]
    PUSH    DX                                               ; [1E5C: 52]
    PUSH    SI                                               ; [1E5D: 56]
    MOV     BX, 647A                                         ; [1E5E: BB 7A 64]
    MOV     SI, 0000                                         ; [1E61: BE 00 00]
    MOV     DX, io_floppy_ctrl           ; Floppy Control register (Motor 0/1, Drive sel, DDEN) ; [1E64: BA 88 02]
    MOV     AL, 46                       ; Floppy Control: Motor 0 ON, Drev A, DDEN, 2MHz ur (46h) ; [1E67: B0 46]
    OUT     DX, AL                                           ; [1E69: EE]
    MOV     CX, 0002                                         ; [1E6A: B9 02 00]
loc_1e6d:
    MOV     BYTE [BX+SI], 00                                 ; [1E6D: C6 00 00]
    MOV     DX, io_wd2797_status_cmd     ; WD2797 FDC Status / Command register ; [1E70: BA 80 02]
    IN      AL, DX                                           ; [1E73: EC]
    TEST    AL, 80                                           ; [1E74: A8 80]
    JNZ     loc_1e7b                                         ; [1E76: 75 03]
    MOV     BYTE [BX+SI], FF                                 ; [1E78: C6 00 FF]
loc_1e7b:
    MOV     DX, io_floppy_ctrl           ; Floppy Control register (Motor 0/1, Drive sel, DDEN) ; [1E7B: BA 88 02]
    MOV     AL, 47                       ; Floppy Control: Motor 0 ON, Drev B, DDEN, 2MHz ur (47h) ; [1E7E: B0 47]
    OUT     DX, AL                                           ; [1E80: EE]
    INC     SI                                               ; [1E81: 46]
    LOOP    loc_1e6d                                         ; [1E82: E2 E9]
    POP     SI                                               ; [1E84: 5E]
    POP     DX                                               ; [1E85: 5A]
    POP     CX                                               ; [1E86: 59]
    POP     BX                                               ; [1E87: 5B]
    POP     AX                                               ; [1E88: 58]
    RETN                                                     ; [1E89: C3]

; ----------------------------------------------------------------------------
; fdc_selftest_seek_and_read (ROM: 56CAh, FB84:1E8Ah)
; Vaelger drev, udfoerer WD2797 seek (1Ch) og laeser testsektor via DMA
; ----------------------------------------------------------------------------
fdc_selftest_seek_and_read:
    PUSH    BX                                               ; [1E8A: 53]
    PUSH    CX                                               ; [1E8B: 51]
    PUSH    DX                                               ; [1E8C: 52]
    PUSH    DS                                               ; [1E8D: 1E]
    MOV     DX, LAN_BUFFER_SEGMENT                           ; [1E8E: BA 00 36]
    MOV     DS, DX                                           ; [1E91: 8E DA]
    MOV     BL, BYTE [var_boot_device_char] ; NVRAM Byte 25 (0x19): Boot device parameter ('A'=Floppy, 'N'=Net) ; [1E93: 8A 1E 19 00]
    MOV     AL, 46                                           ; [1E97: B0 46]
    CMP     BL, 00                                           ; [1E99: 80 FB 00]
    JZ      loc_1ea0                                         ; [1E9C: 74 02]
    MOV     AL, 47                       ; Floppy Control: Motor 0 ON, Drev B, DDEN, 2MHz ur (47h) ; [1E9E: B0 47]
loc_1ea0:
    MOV     DX, io_floppy_ctrl           ; Floppy Control register (Motor 0/1, Drive sel, DDEN) ; [1EA0: BA 88 02]
    OUT     DX, AL                                           ; [1EA3: EE]
    MOV     AL, 1C                                           ; [1EA4: B0 1C]
    MOV     [var_dma0_channel_id], AL                        ; [1EA6: A2 03 00]
    CALL    fdc_seek_to_track                                         ; [1EA9: E8 71 1B]
    JC      loc_1ed4                                         ; [1EAC: 72 26]
    MOV     AX, [CS:ram_segment_base]                        ; [1EAE: 2E A1 02 00]
    MOV     BX, RAM_DMA_TEST_ADDR                                         ; [1EB2: BB 00 24]
    CALL    fdc_compute_geometry                             ; [1EB5: E8 EA 1C]
    PUSH    ES                                               ; [1EB8: 06]
    MOV     AX, 0000                                         ; [1EB9: B8 00 00]
    MOV     ES, AX                                           ; [1EBC: 8E C0]
    MOV     BX, WORD [ES:var_floppy_sector_num]              ; [1EBE: 26 8B 1E 6B 00]
    POP     ES                                               ; [1EC3: 07]
    MOV     DL, BYTE [var_fdc_req_head]                       ; [1EC4: 8A 16 01 00]
    SHL     DL, 1                                            ; [1EC8: D0 E2]
    MOV     AL, 8C                                           ; [1ECA: B0 8C]
    MOV     [var_dma0_channel_id], AL                        ; [1ECC: A2 03 00]
    OR      AL, DL                                           ; [1ECF: 0A C2]
    CALL    fdc_read_sector_dma                              ; [1ED1: E8 81 1B]
loc_1ed4:
    POP     DS                                               ; [1ED4: 1F]
    POP     DX                                               ; [1ED5: 5A]
    POP     CX                                               ; [1ED6: 59]
    POP     BX                                               ; [1ED7: 5B]
    RETN                                                     ; [1ED8: C3]

loc_1ed9:
    MOV     AX, 2A57                                         ; [1ED9: B8 57 2A]
    MOV     CX, 000A                                         ; [1EDC: B9 0A 00]
    JMPN    loc_1f15                                         ; [1EDF: E9 33 00]

loc_1ee2:
    RETN                                                     ; [1EE2: C3]

; ----------------------------------------------------------------------------
; diag_test_wd2797_fdc (ROM: 5723h, FB84:1EE3h)
; ----------------------------------------------------------------------------
diag_test_wd2797_fdc:
    CMP     BYTE [var_hw_dpa_present], FF                  ; [1EE3: 80 3E 5F 00 FF]
    JZ      loc_1ef4                                         ; [1EE8: 74 0A]
    MOV     AX, str_hw_no_dpa                                         ; [1EEA: B8 E3 25]
    MOV     CX, 0011                                         ; [1EED: B9 11 00]
    CALL    print_string_es_ax                               ; [1EF0: E8 B9 E4]
    RETN                                                     ; [1EF3: C3]

loc_1ef4:
    MOV     DX, io_floppy_reserve_ack    ; Floppy Reserve / Acknowledge register ; [1EF4: BA 8E 02]
    OUT     DX, AL                                           ; [1EF7: EE]
    MOV     CX, 0032                                         ; [1EF8: B9 32 00]
loc_1efb:
    MOV     DX, io_floppy_reserve_ack    ; Floppy Reserve / Acknowledge register ; [1EFB: BA 8E 02]
    MOV     AL, FF                       ; Floppy Reserve: Reserver FDC-bus (FFh) ; [1EFE: B0 FF]
    OUT     DX, AL                                           ; [1F00: EE]
    IN      AL, DX                                           ; [1F01: EC]
    TEST    AL, 80                                           ; [1F02: A8 80]
    JZ      loc_1f1d                                         ; [1F04: 74 17]
    MOV     AX, 0001                                         ; [1F06: B8 01 00]
    CALL    timer_tick_wait_ax                               ; [1F09: E8 BC EC]
    DEC     CX                                               ; [1F0C: 49]
    JNZ     loc_1efb                                         ; [1F0D: 75 EC]
    MOV     AX, str_hw_no_floppy                                         ; [1F0F: B8 F4 25]
    MOV     CX, 0016                                         ; [1F12: B9 16 00]
loc_1f15:
    CALL    print_string_es_ax                               ; [1F15: E8 94 E4]
    MOV     DX, io_floppy_release        ; Floppy Release register ; [1F18: BA 90 02]
    OUT     DX, AL                                           ; [1F1B: EE]
    RETN                                                     ; [1F1C: C3]

loc_1f1d:
    MOV     DX, io_floppy_ctrl           ; Floppy Control register (Motor 0/1, Drive sel, DDEN) ; [1F1D: BA 88 02]
    MOV     AL, 47                       ; Floppy Control: Motor 0 ON, Drev B, DDEN, 2MHz ur (47h) ; [1F20: B0 47]
    OUT     DX, AL                                           ; [1F22: EE]
    MOV     CX, FFFF                                         ; [1F23: B9 FF FF]
loc_1f26:
    PUSH    CX                                               ; [1F26: 51]
    MOV     CX, 000A                                         ; [1F27: B9 0A 00]
    LOOP    $                            ; Busy-wait delay: 10 loops (60 CPU-cykler = 10.0 µs ved 6 MHz) ; [1F2A: E2 FE]
    POP     CX                                               ; [1F2C: 59]
    LOOP    loc_1f26                                         ; [1F2D: E2 F7]
    CALL    fdc_selftest_probe_drives                                         ; [1F2F: E8 27 FF]
    MOV     BP, 647A                                         ; [1F32: BD 7A 64]
    MOV     AX, RAM_DMA_TEST_ADDR                                         ; [1F35: B8 00 24]
    MOV     CX, 1000                                         ; [1F38: B9 00 10]
    CALL    zero_memory_words                                         ; [1F3B: E8 31 EC]
    CMP     WORD [DS:BP+00], +00                             ; [1F3E: 3E 83 7E 00 00]
    JZ      loc_1ed9                                         ; [1F43: 74 94]
    MOV     CX, 0002                                         ; [1F45: B9 02 00]
loc_1f48:
    MOV     AX, CX                                           ; [1F48: 8B C1]
    DEC     AX                                               ; [1F4A: 48]
    MOV     SI, AX                                           ; [1F4B: 8B F0]
    CMP     BYTE [DS:BP+SI], 00                              ; [1F4D: 3E 80 3A 00]
    JZ      loc_1f95                                         ; [1F51: 74 42]
    PUSH    CX                                               ; [1F53: 51]
    PUSH    AX                                               ; [1F54: 50]
    MOV     AX, str_drive_prompt_line                                         ; [1F55: B8 05 24]
    MOV     CX, 0008                                         ; [1F58: B9 08 00]
    CALL    print_string_es_ax                               ; [1F5B: E8 4E E4]
    POP     AX                                               ; [1F5E: 58]
    PUSH    AX                                               ; [1F5F: 50]
    ADD     AL, 41                                           ; [1F60: 04 41]
    CALL    conout_char                                      ; [1F62: E8 33 E3]
    MOV     AL, 20                                           ; [1F65: B0 20]
    CALL    conout_char                                      ; [1F67: E8 2E E3]
    POP     AX                                               ; [1F6A: 58]
    POP     CX                                               ; [1F6B: 59]
    PUSH    DS                                               ; [1F6C: 1E]
    MOV     DX, LAN_BUFFER_SEGMENT                           ; [1F6D: BA 00 36]
    MOV     DS, DX                                           ; [1F70: 8E DA]
    MOV     [var_boot_device_char], AL   ; NVRAM Byte 25 (0x19): Boot device parameter ('A'=Floppy, 'N'=Net) ; [1F72: A2 19 00]
    MOV     BYTE [var_dma0_channel_id], 1C                   ; [1F75: C6 06 03 00 1C]
    PUSH    CX                                               ; [1F7A: 51]
    PUSH    ES                                               ; [1F7B: 06]
    MOV     DX, 0000                                         ; [1F7C: BA 00 00]
    MOV     ES, DX                                           ; [1F7F: 8E C2]
    CALL    get_cursor_pos                                         ; [1F81: E8 E3 E2]
    PUSH    AX                                               ; [1F84: 50]
    CALL    fdc_recalibrate_track0                           ; [1F85: E8 7E 19]
    XCHG    AX, CX                                           ; [1F88: 91]
    POP     AX                                               ; [1F89: 58]
    PUSHF                                                    ; [1F8A: 9C]
    CALL    set_cursor_pos                                   ; [1F8B: E8 EB E2]
    POPF                                                     ; [1F8E: 9D]
    XCHG    AX, CX                                           ; [1F8F: 91]
    POP     ES                                               ; [1F90: 07]
    POP     CX                                               ; [1F91: 59]
    POP     DS                                               ; [1F92: 1F]
    JC      fdc_decode_status_error                                         ; [1F93: 72 48]
loc_1f95:
    MOV     BX, fdc_selftest_chs_table                      ; [1F95: BB 62 2A]
loc_1f98:
    PUSH    DS                                               ; [1F98: 1E]
    MOV     DX, LAN_BUFFER_SEGMENT                           ; [1F99: BA 00 36]
    MOV     DS, DX                                           ; [1F9C: 8E DA]
    MOV     AL, BYTE [ES:BX]                                 ; [1F9E: 26 8A 07]
    MOV     [var_fdc_req_track], AL                           ; [1FA1: A2 00 00]
    INC     BX                                               ; [1FA4: 43]
    MOV     AL, BYTE [ES:BX]                                 ; [1FA5: 26 8A 07]
    MOV     [var_fdc_req_sector], AL                           ; [1FA8: A2 02 00]
    INC     BX                                               ; [1FAB: 43]
    MOV     AL, BYTE [ES:BX]                                 ; [1FAC: 26 8A 07]
    MOV     [var_fdc_req_head], AL                            ; [1FAF: A2 01 00]
    INC     BX                                               ; [1FB2: 43]
    POP     DS                                               ; [1FB3: 1F]
    MOV     AX, CX                                           ; [1FB4: 8B C1]
    DEC     AX                                               ; [1FB6: 48]
    MOV     SI, AX                                           ; [1FB7: 8B F0]
    CMP     BYTE [DS:BP+SI], 00                              ; [1FB9: 3E 80 3A 00]
    JZ      loc_1fce                                         ; [1FBD: 74 0F]
    PUSH    DS                                               ; [1FBF: 1E]
    MOV     DX, LAN_BUFFER_SEGMENT                           ; [1FC0: BA 00 36]
    MOV     DS, DX                                           ; [1FC3: 8E DA]
    MOV     [var_boot_device_char], AL   ; NVRAM Byte 25 (0x19): Boot device parameter ('A'=Floppy, 'N'=Net) ; [1FC5: A2 19 00]
    POP     DS                                               ; [1FC8: 1F]
    CALL    fdc_selftest_seek_and_read                                         ; [1FC9: E8 BE FE]
    JC      fdc_decode_status_error                                         ; [1FCC: 72 0F]
loc_1fce:
    CMP     BX, 2A7D                                         ; [1FCE: 81 FB 7D 2A]
    JC      loc_1f98                                         ; [1FD2: 72 C4]
    LOOP    loc_1fda                                         ; [1FD4: E2 04]
loc_1fd6:
    CALL    fdc_deselect_and_release                                         ; [1FD6: E8 ED 19]
    RETN                                                     ; [1FD9: C3]

loc_1fda:
    JMPN    loc_1f48                                         ; [1FDA: E9 6B FF]

; ----------------------------------------------------------------------------
; fdc_decode_status_error (ROM: 581Dh, FB84:1FDDh)
; Oversatter WD2797-statusbits i AL til selftest-fejlkoder 1Ah..1Eh
; ----------------------------------------------------------------------------
fdc_decode_status_error:
    XOR     AH, AH                                           ; [1FDD: 32 E4]
    MOV     [var_selftest_failing_dev], AX                   ; [1FDF: A3 25 01]
    TEST    WORD [var_boot_status_flags], 0800 ; Selftest status / warm-boot flag word (bit 9 = skip memtest) ; [1FE2: F7 06 2D 01 00 08]
    JNZ     loc_1fd6                                         ; [1FE8: 75 EC]
    PUSH    DS                                               ; [1FEA: 1E]
    MOV     DX, LAN_BUFFER_SEGMENT                           ; [1FEB: BA 00 36]
    MOV     DS, DX                                           ; [1FEE: 8E DA]
    CMP     BYTE [var_dma0_channel_id], 1C                   ; [1FF0: 80 3E 03 00 1C]
    POP     DS                                               ; [1FF5: 1F]
    JNZ     loc_1fff                                         ; [1FF6: 75 07]
    MOV     BYTE [var_selftest_error_flags], 1D ; Selftest error flags buffer ; [1FF8: C6 06 20 01 1D]
    JMPS    loc_1fd6                                         ; [1FFD: EB D7]

loc_1fff:
    TEST    AL, 1C                                           ; [1FFF: A8 1C]
    JZ      loc_2020                                         ; [2001: 74 1D]
    TEST    AL, 04                                           ; [2003: A8 04]
    JZ      loc_200c                                         ; [2005: 74 05]
    MOV     BYTE [var_selftest_error_flags], 1A ; Selftest error flags buffer ; [2007: C6 06 20 01 1A]
loc_200c:
    TEST    AL, 08                                           ; [200C: A8 08]
    JZ      loc_2015                                         ; [200E: 74 05]
    MOV     BYTE [var_selftest_error_flags], 1B ; Selftest error flags buffer ; [2010: C6 06 20 01 1B]
loc_2015:
    TEST    AL, 10                                           ; [2015: A8 10]
    JZ      loc_1fd6                                         ; [2017: 74 BD]
    MOV     BYTE [var_selftest_error_flags], 1C ; Selftest error flags buffer ; [2019: C6 06 20 01 1C]
    JMPS    loc_1fd6                                         ; [201E: EB B6]

loc_2020:
    MOV     BYTE [var_selftest_error_flags], 1E ; Selftest error flags buffer ; [2020: C6 06 20 01 1E]
    JMPS    loc_1fd6                                         ; [2025: EB AF]

; ----------------------------------------------------------------------------
; cfg_get_param_desc_ptr (ROM: 5867h, FB84:2027h)
; Henter aktuel NVRAM-parameter deskriptorpointer fra 0000:647Ch til BX
; ----------------------------------------------------------------------------
cfg_get_param_desc_ptr:
    PUSH    DX                                               ; [2027: 52]
    MOV     BX, 647C                                         ; [2028: BB 7C 64]
    MOV     DX, WORD [BX]                                    ; [202B: 8B 17]
    MOV     BX, DX                                           ; [202D: 8B DA]
    POP     DX                                               ; [202F: 5A]
    RETN                                                     ; [2030: C3]

; ----------------------------------------------------------------------------
; cfg_set_param_desc_ptr (ROM: 5871h, FB84:2031h)
; Gemmer aktuel NVRAM-parameter deskriptorpointer BX til 0000:647Ch
; ----------------------------------------------------------------------------
cfg_set_param_desc_ptr:
    PUSH    DX                                               ; [2031: 52]
    MOV     DX, BX                                           ; [2032: 8B D3]
    MOV     BX, 647C                                         ; [2034: BB 7C 64]
    MOV     WORD [BX], DX                                    ; [2037: 89 17]
    MOV     BX, DX                                           ; [2039: 8B DA]
    POP     DX                                               ; [203B: 5A]
    RETN                                                     ; [203C: C3]

; ----------------------------------------------------------------------------
; cfg_get_val_entry_ptr (ROM: 587Dh, FB84:203Dh)
; Henter aktuel NVRAM-vaerditabel-pointer fra 0000:647Eh til BX
; ----------------------------------------------------------------------------
cfg_get_val_entry_ptr:
    PUSH    DX                                               ; [203D: 52]
    MOV     BX, 647E                                         ; [203E: BB 7E 64]
    MOV     DX, WORD [BX]                                    ; [2041: 8B 17]
    MOV     BX, DX                                           ; [2043: 8B DA]
    POP     DX                                               ; [2045: 5A]
    RETN                                                     ; [2046: C3]

; ----------------------------------------------------------------------------
; cfg_set_val_entry_ptr (ROM: 5887h, FB84:2047h)
; Gemmer aktuel NVRAM-vaerditabel-pointer BX til 0000:647Eh
; ----------------------------------------------------------------------------
cfg_set_val_entry_ptr:
    PUSH    DX                                               ; [2047: 52]
    MOV     DX, BX                                           ; [2048: 8B D3]
    MOV     BX, 647E                                         ; [204A: BB 7E 64]
    MOV     WORD [BX], DX                                    ; [204D: 89 17]
    MOV     BX, DX                                           ; [204F: 8B DA]
    POP     DX                                               ; [2051: 5A]
    RETN                                                     ; [2052: C3]

; ----------------------------------------------------------------------------
; cfg_print_param_name (ROM: 5893h, FB84:2053h)
; Udskriver 12-tegns NVRAM-parameternavn paa markoerposition 3002h
; ----------------------------------------------------------------------------
cfg_print_param_name:
    MOV     AX, CURSOR_ROW48_COL02                                         ; [2053: B8 02 30]
    CALL    set_cursor_pos                                   ; [2056: E8 20 E2]
    CALL    cfg_get_param_desc_ptr                                         ; [2059: E8 CB FF]
    ADD     BX, +04                                          ; [205C: 83 C3 04]
    MOV     AX, BX                                           ; [205F: 8B C3]
    MOV     CX, 000C                                         ; [2061: B9 0C 00]
    CALL    print_string_es_ax                               ; [2064: E8 45 E3]
; ----------------------------------------------------------------------------
; cfg_print_param_value (ROM: 58A7h, FB84:2067h)
; Udskriver 9-tegns NVRAM-parametervaerdi paa markoerposition 3039h
; ----------------------------------------------------------------------------
cfg_print_param_value:
    MOV     AX, CURSOR_ROW48_COL39                                         ; [2067: B8 39 30]
    CALL    set_cursor_pos                                   ; [206A: E8 0C E2]
    CALL    cfg_get_val_entry_ptr                                         ; [206D: E8 CD FF]
    MOV     AX, BX                                           ; [2070: 8B C3]
    ADD     AX, 0001                                         ; [2072: 05 01 00]
    MOV     CX, 0009                                         ; [2075: B9 09 00]
    CALL    print_string_es_ax                               ; [2078: E8 31 E3]
    RETN                                                     ; [207B: C3]

; ----------------------------------------------------------------------------
; cfg_next_param_value (ROM: 58BCh, FB84:207Ch)
; Skifter til naeste vaerdi (+10 B) i aktiv NVRAM-vaerditabel med wrap-around
; ----------------------------------------------------------------------------
cfg_next_param_value:
    PUSH    AX                                               ; [207C: 50]
    CALL    cfg_get_val_entry_ptr                                         ; [207D: E8 BD FF]
    ADD     BX, +0A                                          ; [2080: 83 C3 0A]
    MOV     AL, BYTE [ES:BX]                                 ; [2083: 26 8A 07]
    CMP     AL, FF                                           ; [2086: 3C FF]
    JNZ     loc_2097                                         ; [2088: 75 0D]
loc_208a:
    SUB     BX, +0A                                          ; [208A: 83 EB 0A]
    MOV     AL, BYTE [ES:BX]                                 ; [208D: 26 8A 07]
    CMP     AL, FF                                           ; [2090: 3C FF]
    JNZ     loc_208a                                         ; [2092: 75 F6]
    ADD     BX, +0A                                          ; [2094: 83 C3 0A]
loc_2097:
    CALL    cfg_set_val_entry_ptr                                         ; [2097: E8 AD FF]
    CALL    cfg_print_param_value                                         ; [209A: E8 CA FF]
    POP     AX                                               ; [209D: 58]
    RETN                                                     ; [209E: C3]

; ----------------------------------------------------------------------------
; cfg_prev_param_value (ROM: 58DFh, FB84:209Fh)
; Skifter til forrige vaerdi (-10 B) i aktiv NVRAM-vaerditabel med wrap-around
; ----------------------------------------------------------------------------
cfg_prev_param_value:
    PUSH    AX                                               ; [209F: 50]
    CALL    cfg_get_val_entry_ptr                                         ; [20A0: E8 9A FF]
    SUB     BX, +0A                                          ; [20A3: 83 EB 0A]
    MOV     AL, BYTE [ES:BX]                                 ; [20A6: 26 8A 07]
    CMP     AL, FF                                           ; [20A9: 3C FF]
    JNZ     loc_20ba                                         ; [20AB: 75 0D]
loc_20ad:
    ADD     BX, +0A                                          ; [20AD: 83 C3 0A]
    MOV     AL, BYTE [ES:BX]                                 ; [20B0: 26 8A 07]
    CMP     AL, FF                                           ; [20B3: 3C FF]
    JNZ     loc_20ad                                         ; [20B5: 75 F6]
    SUB     BX, +0A                                          ; [20B7: 83 EB 0A]
loc_20ba:
    CALL    cfg_set_val_entry_ptr                                         ; [20BA: E8 8A FF]
    CALL    cfg_print_param_value                                         ; [20BD: E8 A7 FF]
    POP     AX                                               ; [20C0: 58]
    RETN                                                     ; [20C1: C3]

; ----------------------------------------------------------------------------
; cfg_store_selected_value (ROM: 5902h, FB84:20C2h)
; Maskerer og gemmer valgt parametervaerdi i NVRAM-skyggelager (648Dh + nv_addr)
; ----------------------------------------------------------------------------
cfg_store_selected_value:
    CALL    cfg_get_param_desc_ptr                                         ; [20C2: E8 62 FF]
    MOV     AL, BYTE [ES:BX]                                 ; [20C5: 26 8A 07]
    XOR     AH, AH                                           ; [20C8: 32 E4]
    MOV     BX, 648D                                         ; [20CA: BB 8D 64]
    ADD     BX, AX                                           ; [20CD: 03 D8]
    PUSH    BX                                               ; [20CF: 53]
    MOV     AL, BYTE [BX]                                    ; [20D0: 8A 07]
    CALL    cfg_get_param_desc_ptr                                         ; [20D2: E8 52 FF]
    INC     BX                                               ; [20D5: 43]
    AND     AL, BYTE [ES:BX]                                 ; [20D6: 26 22 07]
    CALL    cfg_get_val_entry_ptr                                         ; [20D9: E8 61 FF]
    ADD     AL, BYTE [ES:BX]                                 ; [20DC: 26 02 07]
    POP     BX                                               ; [20DF: 5B]
    MOV     BYTE [BX], AL                                    ; [20E0: 88 07]
    RETN                                                     ; [20E2: C3]

; ----------------------------------------------------------------------------
; cfg_load_and_show_param (ROM: 5923h, FB84:20E3h)
; Indlaeser aktuel vaerdi for valgt NVRAM-parameter og viser navn + vaerdi
; ----------------------------------------------------------------------------
cfg_load_and_show_param:
    CALL    cfg_get_param_desc_ptr                                         ; [20E3: E8 41 FF]
    MOV     AL, BYTE [ES:BX]                                 ; [20E6: 26 8A 07]
    XOR     AH, AH                                           ; [20E9: 32 E4]
    MOV     BX, 648D                                         ; [20EB: BB 8D 64]
    ADD     BX, AX                                           ; [20EE: 03 D8]
    MOV     AL, BYTE [BX]                                    ; [20F0: 8A 07]
    CALL    cfg_get_param_desc_ptr                                         ; [20F2: E8 32 FF]
    INC     BX                                               ; [20F5: 43]
    MOV     AH, BYTE [ES:BX]                                 ; [20F6: 26 8A 27]
    NOT     AH                                               ; [20F9: F6 D4]
    AND     AL, AH                                           ; [20FB: 22 C4]
    INC     BX                                               ; [20FD: 43]
    MOV     CX, WORD [ES:BX]                                 ; [20FE: 26 8B 0F]
    MOV     BX, CX                                           ; [2101: 8B D9]
loc_2103:
    CMP     AL, BYTE [ES:BX]                                 ; [2103: 26 3A 07]
    JZ      loc_2129                                         ; [2106: 74 21]
    ADD     BX, +0A                                          ; [2108: 83 C3 0A]
    CMP     BYTE [ES:BX], FF                                 ; [210B: 26 80 3F FF]
    JNZ     loc_2103                                         ; [210F: 75 F2]
    MOV     BX, CX                                           ; [2111: 8B D9]
    CALL    cfg_set_val_entry_ptr                                         ; [2113: E8 31 FF]
    CALL    cfg_print_param_name                                         ; [2116: E8 3A FF]
    MOV     AX, CURSOR_ROW48_COL39                                         ; [2119: B8 39 30]
    CALL    set_cursor_pos                                   ; [211C: E8 5A E1]
    MOV     AX, str_sys_config_undefined                    ; [211F: B8 35 2F]
    MOV     CX, 0009                                         ; [2122: B9 09 00]
    CALL    print_string_es_ax                               ; [2125: E8 84 E2]
    RETN                                                     ; [2128: C3]

loc_2129:
    CALL    cfg_set_val_entry_ptr                                         ; [2129: E8 1B FF]
    CALL    cfg_print_param_name                                         ; [212C: E8 24 FF]
    RETN                                                     ; [212F: C3]

; ----------------------------------------------------------------------------
; cfg_next_param_type (ROM: 5970h, FB84:2130h)
; Gemmer aktuel vaerdi og skifter til naeste parameter (+16 B) i nvram_param_descriptor_table
; ----------------------------------------------------------------------------
cfg_next_param_type:
    PUSH    AX                                               ; [2130: 50]
    CALL    cfg_store_selected_value                                         ; [2131: E8 8E FF]
    CALL    cfg_get_param_desc_ptr                                         ; [2134: E8 F0 FE]
    ADD     BX, +10                                          ; [2137: 83 C3 10]
    CMP     BYTE [ES:BX], FF                                 ; [213A: 26 80 3F FF]
    JNZ     loc_214c                                         ; [213E: 75 0C]
loc_2140:
    SUB     BX, +10                                          ; [2140: 83 EB 10]
    CMP     BYTE [ES:BX], FF                                 ; [2143: 26 80 3F FF]
    JNZ     loc_2140                                         ; [2147: 75 F7]
    ADD     BX, +10                                          ; [2149: 83 C3 10]
loc_214c:
    CALL    cfg_set_param_desc_ptr                                         ; [214C: E8 E2 FE]
    CALL    cfg_load_and_show_param                                         ; [214F: E8 91 FF]
    POP     AX                                               ; [2152: 58]
    RETN                                                     ; [2153: C3]

; ----------------------------------------------------------------------------
; cfg_prev_param_type (ROM: 5994h, FB84:2154h)
; Gemmer aktuel vaerdi og skifter til forrige parameter (-16 B) i nvram_param_descriptor_table
; ----------------------------------------------------------------------------
cfg_prev_param_type:
    PUSH    AX                                               ; [2154: 50]
    CALL    cfg_store_selected_value                                         ; [2155: E8 6A FF]
    CALL    cfg_get_param_desc_ptr                                         ; [2158: E8 CC FE]
    SUB     BX, +10                                          ; [215B: 83 EB 10]
    CMP     BYTE [ES:BX], FF                                 ; [215E: 26 80 3F FF]
    JNZ     loc_2170                                         ; [2162: 75 0C]
loc_2164:
    ADD     BX, +10                                          ; [2164: 83 C3 10]
    CMP     BYTE [ES:BX], FF                                 ; [2167: 26 80 3F FF]
    JNZ     loc_2164                                         ; [216B: 75 F7]
    SUB     BX, +10                                          ; [216D: 83 EB 10]
loc_2170:
    CALL    cfg_set_param_desc_ptr                                         ; [2170: E8 BE FE]
    CALL    cfg_load_and_show_param                                         ; [2173: E8 6D FF]
    POP     AX                                               ; [2176: 58]
    RETN                                                     ; [2177: C3]

; ----------------------------------------------------------------------------
; menu_enter_snooper (ROM: 59B8h, FB84:2178h)
; ----------------------------------------------------------------------------
menu_enter_snooper:
    PUSH    AX                                               ; [2178: 50]
    PUSH    BX                                               ; [2179: 53]
    PUSH    CX                                               ; [217A: 51]
    CALL    mute_sound_chip                                  ; [217B: E8 B8 F2]
    MOV     BX, str_sys_config_menu_header                  ; [217E: BB 92 2E]
loc_2181:
    MOV     AL, BYTE [ES:BX]                                 ; [2181: 26 8A 07]
    CMP     AL, FF                                           ; [2184: 3C FF]
    JZ      loc_218e                                         ; [2186: 74 06]
    CALL    conout_char                                      ; [2188: E8 0D E1]
    INC     BX                                               ; [218B: 43]
    JMPS    loc_2181                                         ; [218C: EB F3]

loc_218e:
    CALL    nvram_compute_checksum                                         ; [218E: E8 29 1C]
    JNC     loc_219c                                         ; [2191: 73 09]
    CALL    nvram_clear_all_4_banks                                         ; [2193: E8 67 1C]
    CALL    nvram_load_factory_defaults                                         ; [2196: E8 4D 1C]
    CALL    nvram_save_63_bytes_from_buf                                         ; [2199: E8 FE 1B]
loc_219c:
    CALL    nvram_load_64_bytes_to_buf                                         ; [219C: E8 DE 1B]
    CALL    get_cursor_pos                                         ; [219F: E8 C5 E0]
    PUSH    AX                                               ; [21A2: 50]
    PUSH    ES                                               ; [21A3: 06]
    PUSH    BX                                               ; [21A4: 53]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [21A5: B8 00 30]
    MOV     ES, AX                                           ; [21A8: 8E C0]
    MOV     BX, 5000                                         ; [21AA: BB 00 50]
    MOV     WORD [ES:BX], 8E00                               ; [21AD: 26 C7 07 00 8E]
    MOV     WORD [ES:BX+02], 0400                            ; [21B2: 26 C7 47 02 00 04]
    POP     BX                                               ; [21B8: 5B]
    POP     ES                                               ; [21B9: 07]
    MOV     BX, 2A8D                                         ; [21BA: BB 8D 2A]
    CALL    cfg_set_param_desc_ptr                                         ; [21BD: E8 71 FE]
    CALL    cfg_load_and_show_param                                         ; [21C0: E8 20 FF]
    MOV     AX, 03E8                                         ; [21C3: B8 E8 03]
    CALL    beep_speaker_tone_ax                                         ; [21C6: E8 D1 E2]
loc_21c9:
    MOV     BYTE [var_kbd_key_ready], 00 ; Keyboard event flag (FFh = key pressed) ; [21C9: C6 06 32 01 00]
    CALL    read_key_poll                                    ; [21CE: E8 02 E2]
    CMP     AL, 92                                           ; [21D1: 3C 92]
    JNZ     loc_21d8                                         ; [21D3: 75 03]
    CALL    cfg_prev_param_type                                         ; [21D5: E8 7C FF]
loc_21d8:
    CMP     AL, 93                                           ; [21D8: 3C 93]
    JNZ     loc_21df                                         ; [21DA: 75 03]
    CALL    cfg_next_param_type                                         ; [21DC: E8 51 FF]
loc_21df:
    CMP     AL, 91                                           ; [21DF: 3C 91]
    JNZ     loc_21e6                                         ; [21E1: 75 03]
    CALL    cfg_next_param_value                                         ; [21E3: E8 96 FE]
loc_21e6:
    CMP     AL, 90                                           ; [21E6: 3C 90]
    JNZ     loc_21ed                                         ; [21E8: 75 03]
    CALL    cfg_prev_param_value                                         ; [21EA: E8 B2 FE]
loc_21ed:
    CMP     AL, 4E                                           ; [21ED: 3C 4E]
    JZ      loc_21fb                                         ; [21EF: 74 0A]
    CMP     AL, 59                                           ; [21F1: 3C 59]
    JNZ     loc_21c9                                         ; [21F3: 75 D4]
    CALL    cfg_store_selected_value                                         ; [21F5: E8 CA FE]
    CALL    nvram_save_63_bytes_from_buf                                         ; [21F8: E8 9F 1B]
loc_21fb:
    CALL    mute_sound_chip                                  ; [21FB: E8 38 F2]
    POP     AX                                               ; [21FE: 58]
    CALL    set_cursor_pos                                   ; [21FF: E8 77 E0]
    POP     CX                                               ; [2202: 59]
    POP     BX                                               ; [2203: 5B]
    POP     AX                                               ; [2204: 58]
    RETN                                                     ; [2205: C3]

; ----------------------------------------------------------------------------
; kdef_load_and_apply_from_fdc (ROM: 5A46h, FB84:2206h)
; Indlaeser KDEF.SYS fra diskette; hvis fundet, udskrives og parses den
; ----------------------------------------------------------------------------
kdef_load_and_apply_from_fdc:
    CALL    kdef_read_file_from_fdc                                         ; [2206: E8 4C 01]
    JC      kdef_parse_and_apply_buffer                                         ; [2209: 72 01]
    RETN                                                     ; [220B: C3]

; ----------------------------------------------------------------------------
; kdef_parse_and_apply_buffer (ROM: 5A4Ch, FB84:220Ch)
; Udskriver READING CONFIGURATION FILE = KDEF.SYS og parser bufferen
; ----------------------------------------------------------------------------
kdef_parse_and_apply_buffer:
    CALL    wait_key_press                                   ; [220C: E8 BA E1]
    CALL    wait_key_press                                   ; [220F: E8 B7 E1]
    MOV     AX, str_reading_kdef_sys                        ; [2212: B8 4A 2F]
    MOV     CX, FFFF                                         ; [2215: B9 FF FF]
    CALL    print_string_es_ax                               ; [2218: E8 91 E1]
    CALL    kdef_parse_loop                                         ; [221B: E8 01 00]
    RETN                                                     ; [221E: C3]

; ----------------------------------------------------------------------------
; kdef_parse_loop (ROM: 5A5Fh, FB84:221Fh)
; Gennemloeber KDEF.SYS-buffer (5517h..var_lan_transfer_len) direktiv for direktiv
; ----------------------------------------------------------------------------
kdef_parse_loop:
    MOV     SI, 5517                                         ; [221F: BE 17 55]
loc_2222:
    CMP     SI, WORD [var_lan_transfer_len]                  ; [2222: 3B 36 A2 4B]
    JGE     loc_223f                                         ; [2226: 7D 17]
    CALL    kdef_find_next_directive                                         ; [2228: E8 DE 00]
    JNC     loc_223f                                         ; [222B: 73 12]
    MOV     WORD [var_lan_rx_retries], SI                    ; [222D: 89 36 A0 4B]
    DEC     WORD [var_lan_rx_retries]                        ; [2231: FF 0E A0 4B]
    CALL    kdef_apply_key_entry                                         ; [2235: E8 34 00]
    JNC     loc_2222                                         ; [2238: 73 E8]
    CALL    kdef_print_parsed_entry                                         ; [223A: E8 03 00]
    JMPS    loc_2222                                         ; [223D: EB E3]

loc_223f:
    RETN                                                     ; [223F: C3]

; ----------------------------------------------------------------------------
; kdef_print_parsed_entry (ROM: 5A80h, FB84:2240h)
; Udskriver tolket KEY=VALUE direktiv fra KDEF.SYS paa konsollen
; ----------------------------------------------------------------------------
kdef_print_parsed_entry:
    PUSH    SI                                               ; [2240: 56]
    MOV     SI, WORD [var_lan_rx_retries]                    ; [2241: 8B 36 A0 4B]
    CALL    wait_key_press                                   ; [2245: E8 81 E1]
loc_2248:
    MOV     AL, BYTE [SI]                                    ; [2248: 8A 04]
    CALL    conout_char                                      ; [224A: E8 4B E0]
    INC     SI                                               ; [224D: 46]
    CMP     AL, 3D                                           ; [224E: 3C 3D]
    JNZ     loc_2248                                         ; [2250: 75 F6]
loc_2252:
    MOV     AL, BYTE [SI]                                    ; [2252: 8A 04]
    CMP     AL, 3B                                           ; [2254: 3C 3B]
    JZ      loc_225f                                         ; [2256: 74 07]
    CMP     AL, 0D                                           ; [2258: 3C 0D]
    JZ      loc_226a                                         ; [225A: 74 0E]
    INC     SI                                               ; [225C: 46]
    JMPS    loc_2252                                         ; [225D: EB F3]

loc_225f:
    INC     SI                                               ; [225F: 46]
loc_2260:
    MOV     AL, BYTE [SI]                                    ; [2260: 8A 04]
    CALL    conout_char                                      ; [2262: E8 33 E0]
    INC     SI                                               ; [2265: 46]
    CMP     AL, 0D                                           ; [2266: 3C 0D]
    JNZ     loc_2260                                         ; [2268: 75 F6]
loc_226a:
    POP     SI                                               ; [226A: 5E]
    RETN                                                     ; [226B: C3]

; ----------------------------------------------------------------------------
; kdef_apply_key_entry (ROM: 5AACh, FB84:226Ch)
; Slaar noeglebogstav op i kdef_sys_key_map (2F71h) og opdaterer NVRAM
; ----------------------------------------------------------------------------
kdef_apply_key_entry:
    PUSH    ES                                               ; [226C: 06]
    MOV     AX, [CS:rom_segment_base]                        ; [226D: 2E A1 00 00]
    MOV     ES, AX                                           ; [2271: 8E C0]
    MOV     AL, BYTE [SI]                                    ; [2273: 8A 04]
    MOV     BX, kdef_sys_key_map                            ; [2275: BB 71 2F]
loc_2278:
    CMP     AL, BYTE [ES:BX]                                 ; [2278: 26 3A 07]
    JZ      loc_228a                                         ; [227B: 74 0D]
    MOV     DL, BYTE [ES:BX]                                 ; [227D: 26 8A 17]
    CMP     DL, FF                                           ; [2280: 80 FA FF]
    JZ      loc_22c0                                         ; [2283: 74 3B]
    ADD     BX, +03                                          ; [2285: 83 C3 03]
    JMPS    loc_2278                                         ; [2288: EB EE]

loc_228a:
    CALL    kdef_scan_to_equals                                         ; [228A: E8 93 00]
    JNC     loc_22c0                                         ; [228D: 73 31]
    CALL    kdef_parse_hex_byte                                         ; [228F: E8 31 00]
    JNC     loc_22c0                                         ; [2292: 73 2C]
    MOV     CH, AL                                           ; [2294: 8A E8]
    INC     BX                                               ; [2296: 43]
    MOV     AL, BYTE [ES:BX]                                 ; [2297: 26 8A 07]
    MOV     CL, 05                                           ; [229A: B1 05]
    SHR     AL, CL                                           ; [229C: D2 E8]
    AND     AL, 03                                           ; [229E: 24 03]
    MOV     AH, AL                                           ; [22A0: 8A E0]
    MOV     AL, BYTE [ES:BX]                                 ; [22A2: 26 8A 07]
    AND     AL, 1F                                           ; [22A5: 24 1F]
    PUSH    AX                                               ; [22A7: 50]
    CALL    nvram_read_byte_al                               ; [22A8: E8 0F 19]
    INC     BX                                               ; [22AB: 43]
    MOV     CL, AL                                           ; [22AC: 8A C8]
    MOV     AL, BYTE [ES:BX]                                 ; [22AE: 26 8A 07]
    AND     CL, AL                                           ; [22B1: 22 C8]
    NOT     AL                                               ; [22B3: F6 D0]
    AND     CH, AL                                           ; [22B5: 22 E8]
    ADD     CL, CH                                           ; [22B7: 02 CD]
    POP     AX                                               ; [22B9: 58]
    CALL    boot_setup_memory_params                         ; [22BA: E8 7E 1B]
    STC                                                      ; [22BD: F9]
    POP     ES                                               ; [22BE: 07]
    RETN                                                     ; [22BF: C3]

loc_22c0:
    CLC                                                      ; [22C0: F8]
    POP     ES                                               ; [22C1: 07]
    RETN                                                     ; [22C2: C3]

; ----------------------------------------------------------------------------
; kdef_parse_hex_byte (ROM: 5B03h, FB84:22C3h)
; Laeser 2 ASCII hex-cifre fra [SI] -> byte i AL (CF=1 hvis gyldig)
; ----------------------------------------------------------------------------
kdef_parse_hex_byte:
    PUSH    CX                                               ; [22C3: 51]
    MOV     AL, BYTE [SI]                                    ; [22C4: 8A 04]
    CALL    ascii_hex_to_nibble                                         ; [22C6: E8 18 00]
    JNC     loc_22df                                         ; [22C9: 73 14]
    MOV     CL, 04                                           ; [22CB: B1 04]
    SHL     AL, CL                                           ; [22CD: D2 E0]
    MOV     AH, AL                                           ; [22CF: 8A E0]
    AND     AH, F0                                           ; [22D1: 80 E4 F0]
    INC     SI                                               ; [22D4: 46]
    MOV     AL, BYTE [SI]                                    ; [22D5: 8A 04]
    CALL    ascii_hex_to_nibble                                         ; [22D7: E8 07 00]
    JNC     loc_22df                                         ; [22DA: 73 03]
    ADD     AL, AH                                           ; [22DC: 02 C4]
    STC                                                      ; [22DE: F9]
loc_22df:
    POP     CX                                               ; [22DF: 59]
    RETN                                                     ; [22E0: C3]

; ----------------------------------------------------------------------------
; ascii_hex_to_nibble (ROM: 5B21h, FB84:22E1h)
; Slaar ASCII hex-ciffer AL op i ascii_hex_digits_table (0D51h) -> 0..15
; ----------------------------------------------------------------------------
ascii_hex_to_nibble:
    PUSH    SI                                               ; [22E1: 56]
    PUSH    BX                                               ; [22E2: 53]
    PUSH    DX                                               ; [22E3: 52]
    MOV     BX, ascii_hex_digits_table                      ; [22E4: BB 51 0D]
    MOV     SI, 0000                                         ; [22E7: BE 00 00]
    MOV     DL, 00                                           ; [22EA: B2 00]
loc_22ec:
    MOV     DH, BYTE [CS:BX+SI+0000]                         ; [22EC: 2E 8A B0 00 00]
    CMP     AL, DH                                           ; [22F1: 3A C6]
    JZ      loc_2302                                         ; [22F3: 74 0D]
    INC     SI                                               ; [22F5: 46]
    INC     DL                                               ; [22F6: FE C2]
    CMP     DL, 10                                           ; [22F8: 80 FA 10]
    JNZ     loc_22ec                                         ; [22FB: 75 EF]
    CLC                                                      ; [22FD: F8]
    POP     DX                                               ; [22FE: 5A]
    POP     BX                                               ; [22FF: 5B]
    POP     SI                                               ; [2300: 5E]
    RETN                                                     ; [2301: C3]

loc_2302:
    STC                                                      ; [2302: F9]
    MOV     AL, DL                                           ; [2303: 8A C2]
    POP     DX                                               ; [2305: 5A]
    POP     BX                                               ; [2306: 5B]
    POP     SI                                               ; [2307: 5E]
    RETN                                                     ; [2308: C3]

; ----------------------------------------------------------------------------
; kdef_find_next_directive (ROM: 5B49h, FB84:2309h)
; Scanner frem i KDEF.SYS-buffer til naeste direktiv (* eller #)
; ----------------------------------------------------------------------------
kdef_find_next_directive:
    PUSH    AX                                               ; [2309: 50]
loc_230a:
    MOV     AL, BYTE [SI]                                    ; [230A: 8A 04]
    AND     AL, 7F                                           ; [230C: 24 7F]
    INC     SI                                               ; [230E: 46]
    CMP     AL, 2A                                           ; [230F: 3C 2A]
    JZ      loc_2331                                         ; [2311: 74 1E]
    CMP     AL, 23                                           ; [2313: 3C 23]
    JZ      loc_231d                                         ; [2315: 74 06]
    CMP     SI, WORD [var_lan_transfer_len]                  ; [2317: 3B 36 A2 4B]
    JL      loc_230a                                         ; [231B: 7C ED]
loc_231d:
    CLC                                                      ; [231D: F8]
    POP     AX                                               ; [231E: 58]
    RETN                                                     ; [231F: C3]

; ----------------------------------------------------------------------------
; kdef_scan_to_equals (ROM: 5B60h, FB84:2320h)
; Scanner frem i KDEF.SYS-buffer til lighedstegn (=) eller CR
; ----------------------------------------------------------------------------
kdef_scan_to_equals:
    PUSH    AX                                               ; [2320: 50]
loc_2321:
    MOV     AL, BYTE [SI]                                    ; [2321: 8A 04]
    AND     AL, 7F                                           ; [2323: 24 7F]
    INC     SI                                               ; [2325: 46]
    CMP     AL, 3D                                           ; [2326: 3C 3D]
    JZ      loc_2331                                         ; [2328: 74 07]
    CMP     AL, 0D                                           ; [232A: 3C 0D]
    JNZ     loc_2321                                         ; [232C: 75 F3]
    CLC                                                      ; [232E: F8]
    POP     AX                                               ; [232F: 58]
    RETN                                                     ; [2330: C3]

loc_2331:
    STC                                                      ; [2331: F9]
    POP     AX                                               ; [2332: 58]
    RETN                                                     ; [2333: C3]

; ----------------------------------------------------------------------------
; kdef_init_fcb_name (ROM: 5B74h, FB84:2334h)
; Kopierer 00h + KDEF    SYS (2F3Eh) til CP/M FCB-buffer ved 4BA4h
; ----------------------------------------------------------------------------
kdef_init_fcb_name:
    PUSH    ES                                               ; [2334: 06]
    MOV     AX, [CS:rom_segment_base]                        ; [2335: 2E A1 00 00]
    MOV     ES, AX                                           ; [2339: 8E C0]
    MOV     CX, 000C                                         ; [233B: B9 0C 00]
    MOV     SI, 0000                                         ; [233E: BE 00 00]
    MOV     DI, 0000                                         ; [2341: BF 00 00]
loc_2344:
    MOV     BX, kdef_sys_fcb                                         ; [2344: BB 3E 2F]
    MOV     AL, BYTE [ES:BX+SI]                              ; [2347: 26 8A 00]
    MOV     BX, 4BA4                                         ; [234A: BB A4 4B]
    MOV     BYTE [BX+DI], AL                                 ; [234D: 88 01]
    INC     SI                                               ; [234F: 46]
    INC     DI                                               ; [2350: 47]
    LOOP    loc_2344                                         ; [2351: E2 F1]
    POP     ES                                               ; [2353: 07]
    RETN                                                     ; [2354: C3]

; ----------------------------------------------------------------------------
; kdef_read_file_from_fdc (ROM: 5B95h, FB84:2355h)
; Soeger CP/M-directory paa diskette efter KDEF.SYS og indlaeser filen til 5517h
; ----------------------------------------------------------------------------
kdef_read_file_from_fdc:
    CALL    kdef_init_fcb_name                                         ; [2355: E8 DC FF]
    CALL    fdc_recalibrate_track0                           ; [2358: E8 AB 15]
    JNC     loc_2360                                         ; [235B: 73 03]
    JMPN    loc_2434                                         ; [235D: E9 D4 00]

loc_2360:
    MOV     AH, 04                                           ; [2360: B4 04]
    CALL    ppi_portc_set_bits_2_3                                         ; [2362: E8 30 18]
    MOV     AX, [ES:var_floppy_last_seek]                    ; [2365: 26 A1 75 00]
    MOV     [var_fdc_req_track], AL                           ; [2369: A2 00 00]
    CALL    fdc_seek_to_track                                         ; [236C: E8 AE 16]
    JNC     loc_2374                                         ; [236F: 73 03]
    JMPN    loc_2434                                         ; [2371: E9 C0 00]

loc_2374:
    MOV     AX, DS                                           ; [2374: 8C D8]
    MOV     BX, 5517                                         ; [2376: BB 17 55]
    CALL    fdc_compute_geometry                             ; [2379: E8 26 18]
loc_237c:
    MOV     BYTE [var_fdc_req_sector], 01                      ; [237C: C6 06 02 00 01]
    MOV     BX, WORD [ES:var_floppy_buffer_ptr]              ; [2381: 26 8B 1E 6D 00]
    MOV     AL, 9C                                           ; [2386: B0 9C]
    CALL    fdc_read_sector_dma                              ; [2388: E8 CA 16]
    JNC     loc_2390                                         ; [238B: 73 03]
    JMPN    loc_2434                                         ; [238D: E9 A4 00]

loc_2390:
    MOV     AX, [ES:var_floppy_track_num]                    ; [2390: 26 A1 73 00]
    SUB     AX, WORD [ES:var_floppy_buffer_ptr]              ; [2394: 26 2B 06 6D 00]
    MOV     [ES:var_floppy_track_num], AX                    ; [2399: 26 A3 73 00]
    JA      loc_23a2                                         ; [239D: 77 03]
    JMPN    loc_23e7                                         ; [239F: E9 45 00]

loc_23a2:
    MOV     AX, [ES:var_floppy_buffer_ptr]                   ; [23A2: 26 A1 6D 00]
    ADD     WORD [var_dma0_byte_count], AX                   ; [23A6: 01 06 04 00]
    MOV     BYTE [var_fdc_req_sector], 01                      ; [23AA: C6 06 02 00 01]
    MOV     BX, WORD [ES:var_floppy_buffer_ptr]              ; [23AF: 26 8B 1E 6D 00]
    MOV     AL, 9E                                           ; [23B4: B0 9E]
    CALL    fdc_read_sector_dma                              ; [23B6: E8 9C 16]
    JNC     loc_23be                                         ; [23B9: 73 03]
    JMPN    loc_2434                                         ; [23BB: E9 76 00]

loc_23be:
    MOV     AX, [ES:var_floppy_track_num]                    ; [23BE: 26 A1 73 00]
    SUB     AX, WORD [ES:var_floppy_buffer_ptr]              ; [23C2: 26 2B 06 6D 00]
    MOV     [ES:var_floppy_track_num], AX                    ; [23C7: 26 A3 73 00]
    JA      loc_23d0                                         ; [23CB: 77 03]
    JMPN    loc_23e7                                         ; [23CD: E9 17 00]

loc_23d0:
    INC     BYTE [var_fdc_req_track]                          ; [23D0: FE 06 00 00]
    CALL    fdc_seek_to_track                                         ; [23D4: E8 46 16]
    JNC     loc_23dc                                         ; [23D7: 73 03]
    JMPN    loc_2434                                         ; [23D9: E9 58 00]

loc_23dc:
    MOV     AX, [ES:var_floppy_buffer_ptr]                   ; [23DC: 26 A1 6D 00]
    ADD     WORD [var_dma0_byte_count], AX                   ; [23E0: 01 06 04 00]
    JMPN    loc_237c                                         ; [23E4: E9 95 FF]

loc_23e7:
    MOV     BYTE [var_lan_block_index], FF                   ; [23E7: C6 06 B0 4B FF]
    MOV     SI, 4BB7                                         ; [23EC: BE B7 4B]
    MOV     WORD [var_lan_buf_pointer], SI                   ; [23EF: 89 36 B5 4B]
    MOV     WORD [var_lan_data_byte_count], 0000             ; [23F3: C7 06 B3 4B 00 00]
    CALL    cpm_collect_file_extents                                         ; [23F9: E8 A4 00]
    JC      loc_2401                                         ; [23FC: 72 03]
    JMPN    loc_2440                                         ; [23FE: E9 3F 00]

loc_2401:
    MOV     SI, 5517                                         ; [2401: BE 17 55]
    MOV     WORD [var_lan_transfer_len], SI                  ; [2404: 89 36 A2 4B]
loc_2408:
    MOV     AX, DS                                           ; [2408: 8C D8]
    MOV     BX, WORD [var_lan_transfer_len]                  ; [240A: 8B 1E A2 4B]
    CALL    fdc_compute_geometry                             ; [240E: E8 91 17]
    CALL    fdc_read_chs_sector_list                                         ; [2411: E8 4C 01]
    JNC     loc_2432                                         ; [2414: 73 1C]
    ADD     WORD [var_lan_transfer_len], BX                  ; [2416: 01 1E A2 4B]
    CALL    fdc_seek_to_track                                         ; [241A: E8 00 16]
    JC      loc_2434                                         ; [241D: 72 15]
    MOV     AL, 9C                                           ; [241F: B0 9C]
    CMP     BYTE [var_fdc_req_head], 00                       ; [2421: 80 3E 01 00 00]
    JZ      loc_242a                                         ; [2426: 74 02]
    OR      AL, 02                                           ; [2428: 0C 02]
loc_242a:
    CALL    fdc_read_sector_dma                              ; [242A: E8 28 16]
    JC      loc_2434                                         ; [242D: 72 05]
    JMPN    loc_2408                                         ; [242F: E9 D6 FF]

loc_2432:
    STC                                                      ; [2432: F9]
    RETN                                                     ; [2433: C3]

loc_2434:
    PUSH    DS                                               ; [2434: 1E]
    XOR     DX, DX                                           ; [2435: 33 D2]
    MOV     DS, DX                                           ; [2437: 8E DA]
    CALL    fdc_decode_status_error                                         ; [2439: E8 A1 FB]
    POP     DS                                               ; [243C: 1F]
    CALL    fdc_print_error_code                                         ; [243D: E8 35 14]
loc_2440:
    CLC                                                      ; [2440: F8]
    RETN                                                     ; [2441: C3]

; ----------------------------------------------------------------------------
; cpm_dir_find_next_extent (ROM: 5C82h, FB84:2442h)
; Gennemloeber CP/M-directory ved 5517h (32-byte poster) efter naeste matchende extent
; ----------------------------------------------------------------------------
cpm_dir_find_next_extent:
    MOV     DI, 5517                                         ; [2442: BF 17 55]
    MOV     WORD [var_lan_file_eof_flag], 0000               ; [2445: C7 06 B1 4B 00 00]
    INC     BYTE [var_lan_block_index]                       ; [244B: FE 06 B0 4B]
loc_244f:
    CALL    cpm_dir_compare_fcb                                         ; [244F: E8 17 00]
    INC     WORD [var_lan_file_eof_flag]                     ; [2452: FF 06 B1 4B]
    JC      loc_2468                                         ; [2456: 72 10]
    MOV     AX, [ES:var_floppy_head_num]                     ; [2458: 26 A1 6F 00]
    CMP     AX, WORD [var_lan_file_eof_flag]                 ; [245C: 3B 06 B1 4B]
    JZ      loc_2467                                         ; [2460: 74 05]
    ADD     DI, +20                                          ; [2462: 83 C7 20]
    JMPS    loc_244f                                         ; [2465: EB E8]

loc_2467:
    CLC                                                      ; [2467: F8]
loc_2468:
    RETN                                                     ; [2468: C3]

; ----------------------------------------------------------------------------
; cpm_dir_compare_fcb (ROM: 5CA9h, FB84:2469h)
; Sammenligner 12-byte CP/M directory-post ved [DI] mod FCB ved [SI]
; ----------------------------------------------------------------------------
cpm_dir_compare_fcb:
    MOV     CX, 000C                                         ; [2469: B9 0C 00]
    XOR     BX, BX                                           ; [246C: 33 DB]
    MOV     DL, BYTE [ES:var_floppy_bytes_per_sec]           ; [246E: 26 8A 16 79 00]
    MOV     DH, DL                                           ; [2473: 8A F2]
loc_2475:
    MOV     AL, BYTE [BX+DI]                                 ; [2475: 8A 01]
    AND     AL, 7F                                           ; [2477: 24 7F]
    CMP     AL, BYTE [BX+SI]                                 ; [2479: 3A 00]
    JNZ     loc_249e                                         ; [247B: 75 21]
    INC     BX                                               ; [247D: 43]
    LOOP    loc_2475                                         ; [247E: E2 F5]
loc_2480:
    MOV     AL, BYTE [BX+SI]                                 ; [2480: 8A 00]
    CMP     AL, BYTE [BX+DI]                                 ; [2482: 3A 01]
    JZ      loc_249c                                         ; [2484: 74 16]
    CMP     DL, 00                                           ; [2486: 80 FA 00]
    JZ      loc_2491                                         ; [2489: 74 06]
    DEC     DL                                               ; [248B: FE CA]
    INC     BYTE [BX+SI]                                     ; [248D: FE 00]
    JMPS    loc_2480                                         ; [248F: EB EF]

loc_2491:
    CMP     DH, 00                                           ; [2491: 80 FE 00]
    JZ      loc_249e                                         ; [2494: 74 08]
    DEC     DH                                               ; [2496: FE CE]
    DEC     BYTE [BX+SI]                                     ; [2498: FE 08]
    JMPS    loc_2491                                         ; [249A: EB F5]

loc_249c:
    STC                                                      ; [249C: F9]
    RETN                                                     ; [249D: C3]

loc_249e:
    CLC                                                      ; [249E: F8]
    RETN                                                     ; [249F: C3]

; ----------------------------------------------------------------------------
; cpm_collect_file_extents (ROM: 5CE0h, FB84:24A0h)
; Samler allokeringsbloknumre fra alle matchende CP/M-extents til CHS-sektorliste
; ----------------------------------------------------------------------------
cpm_collect_file_extents:
    MOV     SI, 4BA4                                         ; [24A0: BE A4 4B]
    CALL    cpm_dir_find_next_extent                                         ; [24A3: E8 9C FF]
    JC      loc_24a9                                         ; [24A6: 72 01]
    RETN                                                     ; [24A8: C3]

loc_24a9:
    MOV     BX, 0010                                         ; [24A9: BB 10 00]
    MOV     CX, 0008                                         ; [24AC: B9 08 00]
loc_24af:
    MOV     AX, WORD [BX+DI]                                 ; [24AF: 8B 01]
    CMP     AX, 0000                                         ; [24B1: 3D 00 00]
    JZ      loc_24cc                                         ; [24B4: 74 16]
    PUSH    BX                                               ; [24B6: 53]
    PUSH    CX                                               ; [24B7: 51]
    PUSH    DI                                               ; [24B8: 57]
    CALL    cpm_block_to_chs_list                                         ; [24B9: E8 18 00]
    POP     DI                                               ; [24BC: 5F]
    POP     CX                                               ; [24BD: 59]
    POP     BX                                               ; [24BE: 5B]
    ADD     BX, +02                                          ; [24BF: 83 C3 02]
    LOOP    loc_24af                                         ; [24C2: E2 EB]
    MOV     SI, 4BA4                                         ; [24C4: BE A4 4B]
    CALL    cpm_dir_find_next_extent                                         ; [24C7: E8 78 FF]
    JC      loc_24a9                                         ; [24CA: 72 DD]
loc_24cc:
    MOV     WORD [var_lan_buf_pointer], 4BB7                 ; [24CC: C7 06 B5 4B B7 4B]
    STC                                                      ; [24D2: F9]
    RETN                                                     ; [24D3: C3]

; ----------------------------------------------------------------------------
; cpm_block_to_chs_list (ROM: 5D14h, FB84:24D4h)
; Omregner CP/M allokeringsbloknummer AX til (track, head, sector)-poster
; ----------------------------------------------------------------------------
cpm_block_to_chs_list:
    MOV     SI, WORD [var_lan_buf_pointer]                   ; [24D4: 8B 36 B5 4B]
    MOV     DI, SI                                           ; [24D8: 8B FE]
    MOV     CX, WORD [ES:var_floppy_gap_length]              ; [24DA: 26 8B 0E 7C 00]
    XOR     DX, DX                                           ; [24DF: 33 D2]
    DIV     CX                                               ; [24E1: F7 F1]
    ADD     AX, WORD [ES:var_floppy_last_seek]               ; [24E3: 26 03 06 75 00]
    MOV     BYTE [SI], AL                                    ; [24E8: 88 04]
    MOV     AX, DX                                           ; [24EA: 8B C2]
    XOR     DX, DX                                           ; [24EC: 33 D2]
    MOV     CX, WORD [ES:var_nvram_boot_default]             ; [24EE: 26 8B 0E 80 00]
    DIV     CX                                               ; [24F3: F7 F1]
    MOV     BYTE [SI+01], AL                                 ; [24F5: 88 44 01]
    MOV     AX, DX                                           ; [24F8: 8B C2]
    MOV     CX, WORD [ES:var_floppy_data_length]             ; [24FA: 26 8B 0E 7E 00]
    MUL     CX                                               ; [24FF: F7 E1]
    INC     AX                                               ; [2501: 40]
    MOV     BYTE [SI+02], AL                                 ; [2502: 88 44 02]
    INC     WORD [var_lan_data_byte_count]                   ; [2505: FF 06 B3 4B]
    ADD     DI, +03                                          ; [2509: 83 C7 03]
    MOV     CX, WORD [ES:var_floppy_data_length]             ; [250C: 26 8B 0E 7E 00]
    DEC     CX                                               ; [2511: 49]
    MOV     DL, BYTE [ES:var_floppy_drive_type]              ; [2512: 26 8A 16 6A 00]
loc_2517:
    CMP     AL, DL                                           ; [2517: 3A C2]
    JZ      loc_252c                                         ; [2519: 74 11]
    INC     AL                                               ; [251B: FE C0]
    MOV     BYTE [DI+02], AL                                 ; [251D: 88 45 02]
    MOV     AH, BYTE [SI]                                    ; [2520: 8A 24]
    MOV     BYTE [DI], AH                                    ; [2522: 88 25]
    MOV     AH, BYTE [SI+01]                                 ; [2524: 8A 64 01]
    MOV     BYTE [DI+01], AH                                 ; [2527: 88 65 01]
    JMPS    loc_254f                                         ; [252A: EB 23]

loc_252c:
    CMP     BYTE [SI+01], 00                                 ; [252C: 80 7C 01 00]
    JNZ     loc_253f                                         ; [2530: 75 0D]
    MOV     BYTE [DI+02], AL                                 ; [2532: 88 45 02]
    MOV     BYTE [DI+01], 01                                 ; [2535: C6 45 01 01]
    MOV     AH, BYTE [SI]                                    ; [2539: 8A 24]
    MOV     BYTE [DI], AH                                    ; [253B: 88 25]
    JMPS    loc_254f                                         ; [253D: EB 10]

loc_253f:
    MOV     AH, BYTE [SI]                                    ; [253F: 8A 24]
    INC     AH                                               ; [2541: FE C4]
    MOV     BYTE [DI], AH                                    ; [2543: 88 25]
    MOV     BYTE [DI+01], 00                                 ; [2545: C6 45 01 00]
    MOV     BYTE [DI+02], 01                                 ; [2549: C6 45 02 01]
    MOV     AL, 01                                           ; [254D: B0 01]
loc_254f:
    ADD     DI, +03                                          ; [254F: 83 C7 03]
    ADD     SI, +03                                          ; [2552: 83 C6 03]
    INC     WORD [var_lan_data_byte_count]                   ; [2555: FF 06 B3 4B]
    LOOP    loc_2517                                         ; [2559: E2 BC]
    MOV     WORD [var_lan_buf_pointer], DI                   ; [255B: 89 3E B5 4B]
    RETN                                                     ; [255F: C3]

; ----------------------------------------------------------------------------
; fdc_read_chs_sector_list (ROM: 5DA0h, FB84:2560h)
; Laeser alle sektorer i den beregnede CHS-liste fra diskette til RAM-buffer
; ----------------------------------------------------------------------------
fdc_read_chs_sector_list:
    MOV     CX, WORD [var_lan_data_byte_count]               ; [2560: 8B 0E B3 4B]
    MOV     BX, 0000                                         ; [2564: BB 00 00]
    CMP     CX, +00                                          ; [2567: 83 F9 00]
    JNZ     loc_256e                                         ; [256A: 75 02]
    CLC                                                      ; [256C: F8]
    RETN                                                     ; [256D: C3]

loc_256e:
    MOV     DI, WORD [var_lan_buf_pointer]                   ; [256E: 8B 3E B5 4B]
    MOV     AH, BYTE [DI]                                    ; [2572: 8A 25]
    MOV     BYTE [var_fdc_req_track], AH                      ; [2574: 88 26 00 00]
    MOV     DL, BYTE [DI+01]                                 ; [2578: 8A 55 01]
    MOV     BYTE [var_fdc_req_head], DL                       ; [257B: 88 16 01 00]
    MOV     AL, BYTE [DI+02]                                 ; [257F: 8A 45 02]
    MOV     [var_fdc_req_sector], AL                           ; [2582: A2 02 00]
loc_2585:
    CMP     BYTE [DI], AH                                    ; [2585: 38 25]
    JNZ     loc_259f                                         ; [2587: 75 16]
    CMP     BYTE [DI+01], DL                                 ; [2589: 38 55 01]
    JNZ     loc_259f                                         ; [258C: 75 11]
    CMP     BYTE [DI+02], AL                                 ; [258E: 38 45 02]
    JNZ     loc_259f                                         ; [2591: 75 0C]
    ADD     BX, WORD [ES:var_floppy_sector_num]              ; [2593: 26 03 1E 6B 00]
    INC     AL                                               ; [2598: FE C0]
    ADD     DI, +03                                          ; [259A: 83 C7 03]
    LOOP    loc_2585                                         ; [259D: E2 E6]
loc_259f:
    MOV     WORD [var_lan_buf_pointer], DI                   ; [259F: 89 3E B5 4B]
    MOV     WORD [var_lan_data_byte_count], CX               ; [25A3: 89 0E B3 4B]
    STC                                                      ; [25A7: F9]
    RETN                                                     ; [25A8: C3]

; ----------------------------------------------------------------------------
; ppi_read_portb_status (ROM: 5DE9h, FB84:25A9h)
; Laeser 8255 PPI Port B (0072h) til AL (bit 1 = MM58167 RTC tilstede)
; ----------------------------------------------------------------------------
ppi_read_portb_status:
    MOV     DX, io_ppi_portb             ; 8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1) ; [25A9: BA 72 00]
    IN      AL, DX                                           ; [25AC: EC]
    RETN                                                     ; [25AD: C3]

; ----------------------------------------------------------------------------
; rtc_write_reg_bcd (ROM: 5DEEh, FB84:25AEh)
; Konverterer AH til BCD og skriver til MM58167 RTC-register AL
; ----------------------------------------------------------------------------
rtc_write_reg_bcd:
    CALL    binary_to_bcd_ah                                         ; [25AE: E8 37 01]
    MOV     DX, io_rtc_addr              ; MM58167 RTC Address / Control register ; [25B1: BA 5C 00]
    AND     AL, 1F                                           ; [25B4: 24 1F]
    OUT     DX, AL                                           ; [25B6: EE]
    SUB     DX, +02                                          ; [25B7: 83 EA 02]
    XCHG    AL, AH                                           ; [25BA: 86 E0]
    OUT     DX, AL                                           ; [25BC: EE]
    XCHG    AL, AH                                           ; [25BD: 86 E0]
    ADD     DX, +02                                          ; [25BF: 83 C2 02]
    OR      AL, 40                                           ; [25C2: 0C 40]
    OUT     DX, AL                                           ; [25C4: EE]
    NOP                                                      ; [25C5: 90]
    NOP                                                      ; [25C6: 90]
    NOP                                                      ; [25C7: 90]
    NOP                                                      ; [25C8: 90]
    AND     AL, 1F                                           ; [25C9: 24 1F]
    OUT     DX, AL                                           ; [25CB: EE]
    RETN                                                     ; [25CC: C3]

; ----------------------------------------------------------------------------
; rtc_read_reg_bin (ROM: 5E0Dh, FB84:25CDh)
; Laeser MM58167 RTC-register AL og konverterer fra BCD til binaer i AH
; ----------------------------------------------------------------------------
rtc_read_reg_bin:
    MOV     DX, io_rtc_addr              ; MM58167 RTC Address / Control register ; [25CD: BA 5C 00]
    OR      AL, 80                                           ; [25D0: 0C 80]
    OUT     DX, AL                                           ; [25D2: EE]
    OR      AL, A0                                           ; [25D3: 0C A0]
    OUT     DX, AL                                           ; [25D5: EE]
    NOP                                                      ; [25D6: 90]
    NOP                                                      ; [25D7: 90]
    NOP                                                      ; [25D8: 90]
    NOP                                                      ; [25D9: 90]
    XCHG    AL, AH                                           ; [25DA: 86 E0]
    IN      AL, DX                                           ; [25DC: EC]
    XCHG    AL, AH                                           ; [25DD: 86 E0]
    AND     AL, 9F                                           ; [25DF: 24 9F]
    OUT     DX, AL                                           ; [25E1: EE]
    AND     AH, 7F                                           ; [25E2: 80 E4 7F]
    CALL    bcd_to_binary_ah                                         ; [25E5: E8 E4 00]
    RETN                                                     ; [25E8: C3]

; ----------------------------------------------------------------------------
; rtc_save_date_time_from_buf (ROM: 5E29h, FB84:25E9h)
; Gemmer aar/maaned/dag/time/minut/sekund fra 648Dh..6492h til NVRAM og MM58167 RTC
; ----------------------------------------------------------------------------
rtc_save_date_time_from_buf:
    MOV     BX, 648D                                         ; [25E9: BB 8D 64]
    MOV     AH, 00                                           ; [25EC: B4 00]
    MOV     AL, 18                                           ; [25EE: B0 18]
    PUSH    AX                                               ; [25F0: 50]
    MOV     AH, BYTE [BX]                                    ; [25F1: 8A 27]
    CALL    binary_to_bcd_ah                                         ; [25F3: E8 F2 00]
    MOV     CL, AH                                           ; [25F6: 8A CC]
    POP     AX                                               ; [25F8: 58]
    CALL    boot_setup_memory_params                         ; [25F9: E8 3F 18]
    MOV     AH, 00                                           ; [25FC: B4 00]
    MOV     AL, 17                                           ; [25FE: B0 17]
    INC     BX                                               ; [2600: 43]
    PUSH    AX                                               ; [2601: 50]
    MOV     AH, BYTE [BX]                                    ; [2602: 8A 27]
    CALL    binary_to_bcd_ah                                         ; [2604: E8 E1 00]
    MOV     CL, AH                                           ; [2607: 8A CC]
    POP     AX                                               ; [2609: 58]
    CALL    boot_setup_memory_params                         ; [260A: E8 2E 18]
    CALL    ppi_read_portb_status                                         ; [260D: E8 99 FF]
    AND     AL, 02                                           ; [2610: 24 02]
    JZ      loc_263c                                         ; [2612: 74 28]
    MOV     AH, BYTE [BX]                                    ; [2614: 8A 27]
    MOV     AL, 07                                           ; [2616: B0 07]
    CALL    rtc_write_reg_bcd                                         ; [2618: E8 93 FF]
    INC     BX                                               ; [261B: 43]
    MOV     AH, BYTE [BX]                                    ; [261C: 8A 27]
    MOV     AL, 06                                           ; [261E: B0 06]
    CALL    rtc_write_reg_bcd                                         ; [2620: E8 8B FF]
    INC     BX                                               ; [2623: 43]
    MOV     AH, BYTE [BX]                                    ; [2624: 8A 27]
    MOV     AL, 04                                           ; [2626: B0 04]
    CALL    rtc_write_reg_bcd                                         ; [2628: E8 83 FF]
    INC     BX                                               ; [262B: 43]
    MOV     AH, BYTE [BX]                                    ; [262C: 8A 27]
    MOV     AL, 03                                           ; [262E: B0 03]
    CALL    rtc_write_reg_bcd                                         ; [2630: E8 7B FF]
    INC     BX                                               ; [2633: 43]
    MOV     AH, BYTE [BX]                                    ; [2634: 8A 27]
    MOV     AL, 02                                           ; [2636: B0 02]
    CALL    rtc_write_reg_bcd                                         ; [2638: E8 73 FF]
    RETN                                                     ; [263B: C3]

loc_263c:
    MOV     AH, BYTE [BX]                                    ; [263C: 8A 27]
    MOV     AL, 06                                           ; [263E: B0 06]
    CALL    rtc_write_reg_bcd                                         ; [2640: E8 6B FF]
    INC     BX                                               ; [2643: 43]
    MOV     AH, BYTE [BX]                                    ; [2644: 8A 27]
    MOV     AL, 05                                           ; [2646: B0 05]
    CALL    rtc_write_reg_bcd                                         ; [2648: E8 63 FF]
    INC     BX                                               ; [264B: 43]
    MOV     AH, BYTE [BX]                                    ; [264C: 8A 27]
    MOV     AL, 04                                           ; [264E: B0 04]
    CALL    rtc_write_reg_bcd                                         ; [2650: E8 5B FF]
    INC     BX                                               ; [2653: 43]
    MOV     AH, BYTE [BX]                                    ; [2654: 8A 27]
    MOV     AL, 03                                           ; [2656: B0 03]
    CALL    rtc_write_reg_bcd                                         ; [2658: E8 53 FF]
    INC     BX                                               ; [265B: 43]
    MOV     AH, BYTE [BX]                                    ; [265C: 8A 27]
    MOV     AL, 02                                           ; [265E: B0 02]
    CALL    rtc_write_reg_bcd                                         ; [2660: E8 4B FF]
    RETN                                                     ; [2663: C3]

; ----------------------------------------------------------------------------
; rtc_load_date_time_to_buf (ROM: 5EA4h, FB84:2664h)
; Indlaeser aar/maaned/dag/time/minut/sekund fra NVRAM og MM58167 RTC til 648Dh..6492h
; ----------------------------------------------------------------------------
rtc_load_date_time_to_buf:
    MOV     BX, 648D                                         ; [2664: BB 8D 64]
    MOV     AX, 0018                                         ; [2667: B8 18 00]
    CALL    nvram_read_byte_al                               ; [266A: E8 4D 15]
    MOV     AH, AL                                           ; [266D: 8A E0]
    CALL    bcd_to_binary_ah                                         ; [266F: E8 5A 00]
    MOV     BYTE [BX], AH                                    ; [2672: 88 27]
    INC     BX                                               ; [2674: 43]
    CALL    ppi_read_portb_status                                         ; [2675: E8 31 FF]
    AND     AL, 02                                           ; [2678: 24 02]
    JZ      loc_26a4                                         ; [267A: 74 28]
    MOV     AL, 07                                           ; [267C: B0 07]
    CALL    rtc_read_reg_bin                                         ; [267E: E8 4C FF]
    MOV     BYTE [BX], AH                                    ; [2681: 88 27]
    INC     BX                                               ; [2683: 43]
    MOV     AL, 06                                           ; [2684: B0 06]
    CALL    rtc_read_reg_bin                                         ; [2686: E8 44 FF]
    MOV     BYTE [BX], AH                                    ; [2689: 88 27]
    INC     BX                                               ; [268B: 43]
    MOV     AL, 04                                           ; [268C: B0 04]
    CALL    rtc_read_reg_bin                                         ; [268E: E8 3C FF]
    MOV     BYTE [BX], AH                                    ; [2691: 88 27]
    INC     BX                                               ; [2693: 43]
    MOV     AL, 03                                           ; [2694: B0 03]
    CALL    rtc_read_reg_bin                                         ; [2696: E8 34 FF]
    MOV     BYTE [BX], AH                                    ; [2699: 88 27]
    INC     BX                                               ; [269B: 43]
    MOV     AL, 02                                           ; [269C: B0 02]
    CALL    rtc_read_reg_bin                                         ; [269E: E8 2C FF]
    MOV     BYTE [BX], AH                                    ; [26A1: 88 27]
    RETN                                                     ; [26A3: C3]

loc_26a4:
    MOV     AL, 06                                           ; [26A4: B0 06]
    CALL    rtc_read_reg_bin                                         ; [26A6: E8 24 FF]
    MOV     BYTE [BX], AH                                    ; [26A9: 88 27]
    INC     BX                                               ; [26AB: 43]
    MOV     AL, 05                                           ; [26AC: B0 05]
    CALL    rtc_read_reg_bin                                         ; [26AE: E8 1C FF]
    MOV     BYTE [BX], AH                                    ; [26B1: 88 27]
    INC     BX                                               ; [26B3: 43]
    MOV     AL, 04                                           ; [26B4: B0 04]
    CALL    rtc_read_reg_bin                                         ; [26B6: E8 14 FF]
    MOV     BYTE [BX], AH                                    ; [26B9: 88 27]
    INC     BX                                               ; [26BB: 43]
    MOV     AL, 03                                           ; [26BC: B0 03]
    CALL    rtc_read_reg_bin                                         ; [26BE: E8 0C FF]
    MOV     BYTE [BX], AH                                    ; [26C1: 88 27]
    INC     BX                                               ; [26C3: 43]
    MOV     AL, 02                                           ; [26C4: B0 02]
    CALL    rtc_read_reg_bin                                         ; [26C6: E8 04 FF]
    MOV     BYTE [BX], AH                                    ; [26C9: 88 27]
    RETN                                                     ; [26CB: C3]

; ----------------------------------------------------------------------------
; bcd_to_binary_ah (ROM: 5F0Ch, FB84:26CCh)
; Konverterer 2-cifret BCD i AH til binaer (0..99) i AH
; ----------------------------------------------------------------------------
bcd_to_binary_ah:
    MOV     DH, AL                                           ; [26CC: 8A F0]
    MOV     AL, AH                                           ; [26CE: 8A C4]
    PUSH    AX                                               ; [26D0: 50]
    MOV     CL, 04                                           ; [26D1: B1 04]
    SHR     AL, CL                                           ; [26D3: D2 E8]
    AND     AL, 0F                                           ; [26D5: 24 0F]
    MOV     DL, 0A                                           ; [26D7: B2 0A]
    MUL     DL                                               ; [26D9: F6 E2]
    MOV     DL, AL                                           ; [26DB: 8A D0]
    POP     AX                                               ; [26DD: 58]
    AND     AH, 0F                                           ; [26DE: 80 E4 0F]
    ADD     AH, DL                                           ; [26E1: 02 E2]
    MOV     AL, DH                                           ; [26E3: 8A C6]
    MOV     AL, DH                                           ; [26E5: 8A C6]
    RETN                                                     ; [26E7: C3]

; ----------------------------------------------------------------------------
; binary_to_bcd_ah (ROM: 5F28h, FB84:26E8h)
; Konverterer binaer (0..99) i AH til 2-cifret BCD i AH
; ----------------------------------------------------------------------------
binary_to_bcd_ah:
    MOV     DH, AL                                           ; [26E8: 8A F0]
    MOV     AL, AH                                           ; [26EA: 8A C4]
    MOV     AH, 00                                           ; [26EC: B4 00]
    MOV     DL, 0A                                           ; [26EE: B2 0A]
    DIV     DL                                               ; [26F0: F6 F2]
    MOV     CL, 04                                           ; [26F2: B1 04]
    SHL     AL, CL                                           ; [26F4: D2 E0]
    AND     AL, F0                                           ; [26F6: 24 F0]
    AND     AH, 0F                                           ; [26F8: 80 E4 0F]
    ADD     AH, AL                                           ; [26FB: 02 E0]
    MOV     AL, DH                                           ; [26FD: 8A C6]
    RETN                                                     ; [26FF: C3]

; ----------------------------------------------------------------------------
; bootloader_main_entry (ROM: 5F40h, FB84:2700h)
; ----------------------------------------------------------------------------
bootloader_main_entry:
    CLI                                                      ; [2700: FA]
    XOR     AX, AX                                           ; [2701: 33 C0]
    MOV     ES, AX                                           ; [2703: 8E C0]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [2705: B8 00 36]
    MOV     DS, AX                                           ; [2708: 8E D8]
    MOV     SS, AX                                           ; [270A: 8E D0]
    MOV     SP, 4000                                         ; [270C: BC 00 40]
    CALL    fdc_motor_off                                    ; [270F: E8 FB 15]
    CALL    fdc_release_bus                                  ; [2712: E8 0F 16]
    CALL    init_fdc_hardware                                ; [2715: E8 C6 11]
    MOV     BYTE [var_boot_status], 00                       ; [2718: C6 06 14 00 00]
loc_271d:
    MOV     DX, io_i186_dma0_ctrl        ; 80186 DMA 0 Control register ; [271D: BA CA FF]
    MOV     AX, 0004                     ; 80186 DMA 0 kontrol: Stop DMA transfer (0004h) ; [2720: B8 04 00]
    OUT     DX, AX                                           ; [2723: EF]
    MOV     DX, io_i186_dma1_ctrl        ; 80186 DMA 1 Control register ; [2724: BA DA FF]
    OUT     DX, AX                                           ; [2727: EF]
    MOV     DX, io_pic_icw2_ocw          ; 8259A PIC ICW2/OCW (Base vector 20h) ; [2728: BA 02 00]
    MOV     AL, FD                       ; 8259A OCW1: Maskér alle undtagen IR1 tastatur (FDh) ; [272B: B0 FD]
    OUT     DX, AL                                           ; [272D: EE]
    MOV     DX, io_i186_eoi              ; 80186 INTC End-Of-Interrupt (EOI) register ; [272E: BA 22 FF]
    MOV     AX, 8000                     ; 80186 EOI: Non-specific End-Of-Interrupt (8000h) ; [2731: B8 00 80]
    OUT     DX, AX                                           ; [2734: EF]
    STI                                                      ; [2735: FB]
    MOV     AL, [ES:var_boot_drive_preselect] ; Boot drive preselection buffer ('A', 'B', etc.) ; [2736: 26 A0 67 00]
    CALL    validate_boot_device_char                        ; [273A: E8 61 11]
    JNC     loc_2759                                         ; [273D: 73 1A]
    MOV     AH, 00                                           ; [273F: B4 00]
    MOV     AL, 19                                           ; [2741: B0 19]
    CALL    nvram_read_byte_al                               ; [2743: E8 74 14]
    CALL    validate_boot_device_char                        ; [2746: E8 55 11]
    JNC     loc_2759                                         ; [2749: 73 0E]
    CMP     BYTE [var_boot_drive_table], 00                  ; [274B: 80 3E 15 00 00]
    JZ      loc_2757                                         ; [2750: 74 05]
    MOV     AL, 00                                           ; [2752: B0 00]
    JMPN    loc_2759                                         ; [2754: E9 02 00]

loc_2757:
    MOV     AL, 04                                           ; [2757: B0 04]
loc_2759:
    XOR     AH, AH                                           ; [2759: 32 E4]
    PUSH    AX                                               ; [275B: 50]
    PUSH    ES                                               ; [275C: 06]
    MOV     AX, 0000                                         ; [275D: B8 00 00]
    CALL    set_cursor_pos                                   ; [2760: E8 16 DB]
    MOV     AX, str_bootloader_banner                       ; [2763: B8 7A 31]
    MOV     CX, FFFF                                         ; [2766: B9 FF FF]
    CALL    print_string_es_ax                               ; [2769: E8 40 DC]
    POP     ES                                               ; [276C: 07]
    POP     AX                                               ; [276D: 58]
    CMP     AL, 07                                           ; [276E: 3C 07]
    JZ      loc_27a0                                         ; [2770: 74 2E]
    CALL    fdc_reserve_bus                                  ; [2772: E8 C9 15]
    MOV     DI, 278C                                         ; [2775: BF 8C 27]
    SHL     AX, 1                                            ; [2778: D1 E0]
    ADD     DI, AX                                           ; [277A: 03 F8]
    CALL    WORD [CS:DI+0000]                                ; [277C: 2E FF 95 00 00]
    CMP     BYTE [var_boot_status], FF                       ; [2781: 80 3E 14 00 FF]
    JNZ     loc_27a0                                         ; [2786: 75 18]
    JMPF    WORD [var_boot_entry_addr]                       ; [2788: FF 2E 1A 00]

; ----------------------------------------------------------------------------
; boot_device_vector_table (ROM: 5FCCh, FB84:278Ch)
; Boot device funktionstabeller for CALL [CS:DI] (FB84:277C)
; ----------------------------------------------------------------------------
boot_device_vector_table:
    DW  boot_from_floppy_a_or_b      ; [278Ch] Boot Medium 'A': Floppy A (27ACh)
    DW  boot_from_floppy_a_or_b      ; [278Eh] Boot Medium 'B': Floppy B (27ACh)
    DW  boot_from_floppy_a_or_b      ; [2790h] Boot Medium 'C': Floppy C (27ACh)
    DW  boot_from_floppy_a_or_b      ; [2792h] Boot Medium 'D': Floppy D (27ACh)
    DW  boot_from_network            ; [2794h] Boot Medium 'N': Net (28BDh)
    DW  boot_from_rom_disk           ; [2796h] Boot Medium 'M': ROM-disk (27EEh)
    DW  config_net_parameters        ; [2798h] Boot Menu 'K': Netværksparametre (4191h)
    DW  config_system_parameters     ; [279Ah] Boot Menu 'Q': Systemparametre (27CEh)
    DW  config_system_parameters     ; [279Ch] Boot Menu 'L': Systemparametre (27CEh)
    DW  config_clock_date_parameters ; [279Eh] Boot Menu 'W': Ur/dato-parametre (41CFh)
loc_27a0:
    CALL    nvram_write_byte_al                              ; [27A0: E8 49 14]
    CALL    fdc_motor_off                                    ; [27A3: E8 67 15]
    CALL    fdc_release_bus                                  ; [27A6: E8 7B 15]
    JMPN    loc_271d                                         ; [27A9: E9 71 FF]

; ----------------------------------------------------------------------------
; boot_from_floppy_a_or_b (ROM: 5FECh, FB84:27ACh)
; ----------------------------------------------------------------------------
boot_from_floppy_a_or_b:
    SHR     AL, 1                                            ; [27AC: D0 E8]
    PUSH    AX                                               ; [27AE: 50]
    MOV     [var_boot_device_char], AL   ; NVRAM Byte 25 (0x19): Boot device parameter ('A'=Floppy, 'N'=Net) ; [27AF: A2 19 00]
    ADD     AL, 41                                           ; [27B2: 04 41]
    MOV     [ES:var_boot_drive_preselect], AL ; Boot drive preselection buffer ('A', 'B', etc.) ; [27B4: 26 A2 67 00]
    POP     AX                                               ; [27B8: 58]
    MOV     BX, 0015                                         ; [27B9: BB 15 00]
    XLAT                                                     ; [27BC: D7]
    CMP     AL, 00                                           ; [27BD: 3C 00]
    MOV     BX, 0069                                         ; [27BF: BB 69 00]
    JNZ     loc_27c7                                         ; [27C2: 75 03]
    JMPN    loc_388e                                         ; [27C4: E9 C7 10]

loc_27c7:
    MOV     BYTE [ES:BX], 01                                 ; [27C7: 26 C6 07 01]
    JMPN    fdc_boot_read_sector                             ; [27CB: E9 D5 0F]

; ----------------------------------------------------------------------------
; config_system_parameters (ROM: 600Eh, FB84:27CEh)
; Boot-menupunkt 'L'/'Q': Konfiguration af systemparametre (NVRAM)
; ----------------------------------------------------------------------------
config_system_parameters:
    PUSH    DS                                               ; [27CE: 1E]
    PUSH    ES                                               ; [27CF: 06]
    CALL    fdc_release_bus                                  ; [27D0: E8 51 15]
    MOV     AX, 0200                                         ; [27D3: B8 00 02]
    CALL    set_cursor_pos                                   ; [27D6: E8 A0 DA]
    MOV     AX, [CS:rom_segment_base]                        ; [27D9: 2E A1 00 00]
    MOV     ES, AX                                           ; [27DD: 8E C0]
    MOV     AX, [CS:ram_segment_base]                        ; [27DF: 2E A1 02 00]
    MOV     DS, AX                                           ; [27E3: 8E D8]
    CALL    menu_enter_snooper                               ; [27E5: E8 90 F9]
    POP     ES                                               ; [27E8: 07]
    POP     DS                                               ; [27E9: 1F]
    CALL    fdc_release_bus                                  ; [27EA: E8 37 15]
    RETN                                                     ; [27ED: C3]

; ----------------------------------------------------------------------------
; boot_from_rom_disk (ROM: 602Eh, FB84:27EEh)
; ----------------------------------------------------------------------------
boot_from_rom_disk:
    CALL    rom_disk_validate_header                                         ; [27EE: E8 22 00]
    JC      loc_2812                                         ; [27F1: 72 1F]
    CALL    rom_disk_copy_image                                         ; [27F3: E8 80 00]
    MOV     AL, 41                                           ; [27F6: B0 41]
    MOV     [ES:var_boot_drive_preselect], AL ; Boot drive preselection buffer ('A', 'B', etc.) ; [27F8: 26 A2 67 00]
    MOV     BYTE [var_boot_status], FF                       ; [27FC: C6 06 14 00 FF]
    MOV     AX, DS                                           ; [2801: 8C D8]
    MOV     ES, AX                                           ; [2803: 8E C0]
    MOV     BX, 0020                                         ; [2805: BB 20 00]
    MOV     AX, WORD [ES:BX]                                 ; [2808: 26 8B 07]
    MOV     DS, AX                                           ; [280B: 8E D8]
    JMPF    WORD [ES:var_boot_entry_addr]                    ; [280D: 26 FF 2E 1A 00]

loc_2812:
    RETN                                                     ; [2812: C3]

; ----------------------------------------------------------------------------
; rom_disk_validate_header (ROM: 6053h, FB84:2813h)
; Validerer ROM-disk header ved 4000:0800h (signaturbyte 01h) og udtraekker parametre
; ----------------------------------------------------------------------------
rom_disk_validate_header:
    PUSH    DS                                               ; [2813: 1E]
    PUSH    ES                                               ; [2814: 06]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [2815: B8 00 36]
    MOV     ES, AX                                           ; [2818: 8E C0]
    MOV     AX, 4000                                         ; [281A: B8 00 40]
    MOV     DS, AX                                           ; [281D: 8E D8]
    MOV     DI, 0800                                         ; [281F: BF 00 08]
    CMP     BYTE [DI], 01                                    ; [2822: 80 3D 01]
    CMP     BYTE [DI], 01                                    ; [2825: 80 3D 01]
    CMP     BYTE [DI], 01                                    ; [2828: 80 3D 01]
    JNZ     loc_2872                                         ; [282B: 75 45]
    MOV     BX, WORD [DI+01]                                 ; [282D: 8B 5D 01]
    MOV     BX, WORD [DI+01]                                 ; [2830: 8B 5D 01]
    MOV     BX, WORD [DI+01]                                 ; [2833: 8B 5D 01]
    MOV     AX, WORD [DI+03]                                 ; [2836: 8B 45 03]
    MOV     AX, WORD [DI+03]                                 ; [2839: 8B 45 03]
    MOV     AX, WORD [DI+03]                                 ; [283C: 8B 45 03]
    ADD     BX, AX                                           ; [283F: 03 D8]
    PUSH    BX                                               ; [2841: 53]
    MOV     BX, 001A                                         ; [2842: BB 1A 00]
    MOV     WORD [ES:BX], 0000                               ; [2845: 26 C7 07 00 00]
    INC     BX                                               ; [284A: 43]
    INC     BX                                               ; [284B: 43]
    MOV     WORD [ES:BX], AX                                 ; [284C: 26 89 07]
    SUB     AX, 0008                                         ; [284F: 2D 08 00]
    MOV     BX, 0033                                         ; [2852: BB 33 00]
    MOV     WORD [ES:BX], AX                                 ; [2855: 26 89 07]
    POP     BX                                               ; [2858: 5B]
    MOV     AX, WORD [DI+0C]                                 ; [2859: 8B 45 0C]
    MOV     AX, WORD [DI+0C]                                 ; [285C: 8B 45 0C]
    MOV     AX, WORD [DI+0C]                                 ; [285F: 8B 45 0C]
    CMP     AX, BX                                           ; [2862: 3B C3]
    JNZ     loc_2872                                         ; [2864: 75 0C]
    PUSH    BX                                               ; [2866: 53]
    MOV     BX, 0020                                         ; [2867: BB 20 00]
    MOV     WORD [ES:BX], AX                                 ; [286A: 26 89 07]
    POP     BX                                               ; [286D: 5B]
    POP     ES                                               ; [286E: 07]
    POP     DS                                               ; [286F: 1F]
    CLC                                                      ; [2870: F8]
    RETN                                                     ; [2871: C3]

loc_2872:
    POP     ES                                               ; [2872: 07]
    POP     DS                                               ; [2873: 1F]
    STC                                                      ; [2874: F9]
    RETN                                                     ; [2875: C3]

; ----------------------------------------------------------------------------
; rom_disk_copy_image (ROM: 60B6h, FB84:2876h)
; Kopierer OS-billede fra ROM-disk ved 4000:0800h til destinationssegment i RAM
; ----------------------------------------------------------------------------
rom_disk_copy_image:
    PUSH    DS                                               ; [2876: 1E]
    PUSH    ES                                               ; [2877: 06]
    MOV     BX, 0033                                         ; [2878: BB 33 00]
    MOV     AX, WORD [BX]                                    ; [287B: 8B 07]
    MOV     DS, AX                                           ; [287D: 8E D8]
    MOV     CX, 0000                                         ; [287F: B9 00 00]
    MOV     AX, 4000                                         ; [2882: B8 00 40]
    MOV     ES, AX                                           ; [2885: 8E C0]
    MOV     DX, 0800                                         ; [2887: BA 00 08]
loc_288a:
    MOV     BX, DX                                           ; [288A: 8B DA]
    MOV     AX, WORD [ES:BX]                                 ; [288C: 26 8B 07]
    MOV     AX, WORD [ES:BX]                                 ; [288F: 26 8B 07]
    MOV     AX, WORD [ES:BX]                                 ; [2892: 26 8B 07]
    MOV     BX, CX                                           ; [2895: 8B D9]
    MOV     WORD [BX], AX                                    ; [2897: 89 07]
    INC     CX                                               ; [2899: 41]
    INC     CX                                               ; [289A: 41]
    INC     DX                                               ; [289B: 42]
    INC     DX                                               ; [289C: 42]
    CMP     CX, +00                                          ; [289D: 83 F9 00]
    JNZ     loc_28a9                                         ; [28A0: 75 07]
    MOV     AX, DS                                           ; [28A2: 8C D8]
    ADD     AX, 1000                                         ; [28A4: 05 00 10]
    MOV     DS, AX                                           ; [28A7: 8E D8]
loc_28a9:
    CMP     DX, +00                                          ; [28A9: 83 FA 00]
    JNZ     loc_288a                                         ; [28AC: 75 DC]
    MOV     AX, ES                                           ; [28AE: 8C C0]
    ADD     AX, 1000                                         ; [28B0: 05 00 10]
    MOV     ES, AX                                           ; [28B3: 8E C0]
    CMP     AX, 6000                                         ; [28B5: 3D 00 60]
    JNZ     loc_288a                                         ; [28B8: 75 D0]
    POP     ES                                               ; [28BA: 07]
    POP     DS                                               ; [28BB: 1F]
    RETN                                                     ; [28BC: C3]

; ----------------------------------------------------------------------------
; boot_from_network (ROM: 60FDh, FB84:28BDh)
; ----------------------------------------------------------------------------
boot_from_network:
    MOV     AX, [CS:ram_segment_base]                        ; [28BD: 2E A1 02 00]
    MOV     ES, AX                                           ; [28C1: 8E C0]
    CMP     BYTE [ES:var_hw_net_present], FF             ; [28C3: 26 80 3E 5D 00 FF]
    JZ      loc_28db                                         ; [28C9: 74 10]
    MOV     AX, CURSOR_ROW48_COL01                                         ; [28CB: B8 01 30]
    CALL    set_cursor_pos                                   ; [28CE: E8 A8 D9]
    MOV     AX, str_error_non_existing_medium               ; [28D1: B8 9C 31]
    MOV     CX, 0013                                         ; [28D4: B9 13 00]
    CALL    print_string_es_ax                               ; [28D7: E8 D2 DA]
    RETN                                                     ; [28DA: C3]

loc_28db:
    MOV     BYTE [var_lan_rx_ready_flag], 01                 ; [28DB: C6 06 9F 4B 01]
    JMPN    loc_3584                                         ; [28E0: E9 A1 0C]

; ----------------------------------------------------------------------------
; lan_set_tx_dest_mac (ROM: 6123h, FB84:28E3h)
; Kopierer 6-byte destinations MAC-adresse (3 ord fra [SI]) til TX-header ved 3600:00F8h
; ----------------------------------------------------------------------------
lan_set_tx_dest_mac:
    PUSHA                                                    ; [28E3: 60]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [28E4: B8 00 36]
    MOV     ES, AX                                           ; [28E7: 8E C0]
    MOV     DI, 00F8                                         ; [28E9: BF F8 00]
    MOV     CX, 0003                                         ; [28EC: B9 03 00]
    REP MOVSW                                                ; [28EF: F3 A5]
    POPA                                                     ; [28F1: 61]
    RETN                                                     ; [28F2: C3]

; ----------------------------------------------------------------------------
; lan_scb_exec_cmd (ROM: 6133h, FB84:28F3h)
; Venter til 82586 SCB Command=0, skriver AX til SCB Command og sender CA-puls (port 0100h)
; ----------------------------------------------------------------------------
lan_scb_exec_cmd:
    CMP     WORD [var_lan_scb_cmd_w], +00                ; [28F3: 83 3E E2 00 00]
    JNZ     lan_scb_exec_cmd                                         ; [28F8: 75 F9]
    MOV     [var_lan_scb_cmd_w], AX                      ; [28FA: A3 E2 00]
    MOV     DX, io_lan_ca_pulse          ; Intel 82586 Ethernet Channel Attention / Trigger pulse ; [28FD: BA 00 01]
    IN      AL, DX                                           ; [2900: EC]
    RETN                                                     ; [2901: C3]

; ----------------------------------------------------------------------------
; lan_tx_send_frame (ROM: 6142h, FB84:2902h)
; Sender Ethernet-ramme med laengde CX (min 46 bytes) via 82586 TX Command Block og venter paa TX-IRQ
; ----------------------------------------------------------------------------
lan_tx_send_frame:
    XCHG    CH, CL                                           ; [2902: 86 CD]
    MOV     WORD [var_lan_cb_status_w], CX               ; [2904: 89 0E FE 00]
    XCHG    CH, CL                                           ; [2908: 86 CD]
    CMP     CX, +2E                                          ; [290A: 83 F9 2E]
    JNC     loc_2912                                         ; [290D: 73 03]
    MOV     CX, 002E                                         ; [290F: B9 2E 00]
loc_2912:
    OR      CX, 8000                                         ; [2912: 81 C9 00 80]
    MOV     WORD [var_lan_cb_cmd_w], CX                  ; [2916: 89 0E 00 01]
    MOV     WORD [var_lan_iscp_scb_off], 8004         ; [291A: C7 06 F2 00 04 80]
    MOV     AX, 0100                                         ; [2920: B8 00 01]
    CALL    lan_scb_exec_cmd                                         ; [2923: E8 CD FF]
    CALL    lan_wait_tx_complete                                         ; [2926: E8 B1 05]
    OR      AL, AL                                           ; [2929: 0A C0]
    JNZ     loc_2934                                         ; [292B: 75 07]
    MOV     WORD [var_lan_iscp_busy], 0000             ; [292D: C7 06 F0 00 00 00]
    RETN                                                     ; [2933: C3]

loc_2934:
    RETN                                                     ; [2934: C3]

; ----------------------------------------------------------------------------
; diag_test_handler_vector_table (ROM: 6175h, FB84:2935h)
; Selftest sub-handler funktionstabel for CALL [CS:BX+2935] (FB84:299D)
; ----------------------------------------------------------------------------
diag_test_handler_vector_table:
    DW  lan_llc_handler_nop                     ; [2935h] Handler 0 (29FCh)
    DW  lan_llc_handle_connect_ack                     ; [2937h] Handler 1 (29FDh)
    DW  lan_llc_handler_nop                     ; [2939h] Handler 2 (29FCh)
    DW  lan_llc_handle_data_frame                     ; [293Bh] Handler 3 (2A96h)
    DW  lan_llc_handle_ack                     ; [293Dh] Handler 4 (2A73h)
; ----------------------------------------------------------------------------
; lan_rx_poll_and_dispatch (ROM: 617Fh, FB84:293Fh)
; Poller 82586 modtagering med timeout og dispatcher LLC-rammer via diag_test_handler_vector_table
; ----------------------------------------------------------------------------
lan_rx_poll_and_dispatch:
    MOV     BYTE [var_lan_rx_status], FF                     ; [293F: C6 06 2D 4B FF]
loc_2944:
    CALL    lan_rx_restart_if_idle                                         ; [2944: E8 E8 02]
    OR      AL, AL                                           ; [2947: 0A C0]
    JNZ     loc_2952                                         ; [2949: 75 07]
    CALL    lan_rx_count_ready_frames                                         ; [294B: E8 38 03]
    OR      CX, CX                                           ; [294E: 0B C9]
    JNZ     loc_2967                                         ; [2950: 75 15]
loc_2952:
    PUSH    ES                                               ; [2952: 06]
    MOV     AX, [CS:ram_segment_base]                        ; [2953: 2E A1 02 00]
    MOV     ES, AX                                           ; [2957: 8E C0]
    MOV     AX, [ES:var_timer0_tick_count] ; Timer 0 tick counter (incremented by timer ISR) ; [2959: 26 A1 35 01]
    POP     ES                                               ; [295D: 07]
    CMP     AX, WORD [var_lan_packet_len]                    ; [295E: 3B 06 2B 4B]
    JC      loc_2944                                         ; [2962: 72 E0]
    MOV     AL, 01                                           ; [2964: B0 01]
    RETN                                                     ; [2966: C3]

loc_2967:
    PUSH    CX                                               ; [2967: 51]
    PUSH    BX                                               ; [2968: 53]
    TEST    WORD [BX], 2000                                  ; [2969: F7 07 00 20]
    JZ      loc_29af                                         ; [296D: 74 40]
    MOV     SI, WORD [BX+06]                                 ; [296F: 8B 77 06]
    TEST    WORD [SI], 8000                                  ; [2972: F7 04 00 80]
    JNZ     loc_297a                                         ; [2976: 75 02]
    JMPS    loc_29af                                         ; [2978: EB 35]

loc_297a:
    MOV     DI, WORD [SI+04]                                 ; [297A: 8B 7C 04]
    MOV     AX, WORD [SI+06]                                 ; [297D: 8B 44 06]
    MOV     CL, 0C                                           ; [2980: B1 0C]
    SHL     AX, CL                                           ; [2982: D3 E0]
    MOV     ES, AX                                           ; [2984: 8E C0]
    CMP     BYTE [var_lan_rx_status], 00                     ; [2986: 80 3E 2D 4B 00]
    JZ      loc_29a6                                         ; [298B: 74 19]
    MOV     AL, [var_lan_protocol_type]                      ; [298D: A0 35 4B]
    CMP     BYTE [ES:DI+03], AL                              ; [2990: 26 38 45 03]
    JNZ     loc_29a6                                         ; [2994: 75 10]
loc_2996:
    PUSH    BX                                               ; [2996: 53]
    MOV     BL, AL                                           ; [2997: 8A D8]
    XOR     BH, BH                                           ; [2999: 32 FF]
    SHL     BX, 1                                            ; [299B: D1 E3]
    CALL    WORD [CS:BX+diag_test_handler_vector_table]      ; [299D: 2E FF 97 35 29]
    POP     BX                                               ; [29A2: 5B]
    JMPN    loc_29af                                         ; [29A3: E9 09 00]

loc_29a6:
    CMP     BYTE [ES:DI+03], 03                              ; [29A6: 26 80 7D 03 03]
    MOV     AL, 03                                           ; [29AB: B0 03]
    JZ      loc_2996                                         ; [29AD: 74 E7]
loc_29af:
    POP     BX                                               ; [29AF: 5B]
    POP     CX                                               ; [29B0: 59]
    MOV     WORD [BX], 0000                                  ; [29B1: C7 07 00 00]
    MOV     BX, WORD [BX+04]                                 ; [29B5: 8B 5F 04]
    LOOP    loc_2967                                         ; [29B8: E2 AD]
    CMP     BYTE [var_lan_rx_status], FF                     ; [29BA: 80 3E 2D 4B FF]
    JZ      loc_2944                                         ; [29BF: 74 83]
    XOR     AL, AL                                           ; [29C1: 32 C0]
    RETN                                                     ; [29C3: C3]

; ----------------------------------------------------------------------------
; lan_save_server_mac (ROM: 6204h, FB84:29C4h)
; Gemmer 6-byte boot-server MAC-adresse fra modtaget ramme ([BX+0Eh]) til 3600:4B4Ah
; ----------------------------------------------------------------------------
lan_save_server_mac:
    PUSH    ES                                               ; [29C4: 06]
    PUSHA                                                    ; [29C5: 60]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [29C6: B8 00 36]
    MOV     ES, AX                                           ; [29C9: 8E C0]
    MOV     DI, 4B4A                                         ; [29CB: BF 4A 4B]
    MOV     SI, BX                                           ; [29CE: 8B F3]
    ADD     SI, +0E                                          ; [29D0: 83 C6 0E]
    MOV     CX, 0006                                         ; [29D3: B9 06 00]
    REP MOVSB                                                ; [29D6: F3 A4]
    POPA                                                     ; [29D8: 61]
    POP     ES                                               ; [29D9: 07]
    RETN                                                     ; [29DA: C3]

; ----------------------------------------------------------------------------
; lan_compare_server_mac (ROM: 621Bh, FB84:29DBh)
; Sammenligner 6-byte afsender-MAC i modtaget ramme ([BX+0Eh]) mod gemt server-MAC ved 3600:4B4Ah
; ----------------------------------------------------------------------------
lan_compare_server_mac:
    PUSH    DI                                               ; [29DB: 57]
    PUSH    SI                                               ; [29DC: 56]
    MOV     SI, 4B4A                                         ; [29DD: BE 4A 4B]
    MOV     DI, BX                                           ; [29E0: 8B FB]
    ADD     DI, +0E                                          ; [29E2: 83 C7 0E]
    MOV     CX, 0006                                         ; [29E5: B9 06 00]
loc_29e8:
    MOV     AL, BYTE [DI]                                    ; [29E8: 8A 05]
    CMP     BYTE [SI], AL                                    ; [29EA: 38 04]
    JNZ     loc_29f7                                         ; [29EC: 75 09]
    INC     DI                                               ; [29EE: 47]
    INC     SI                                               ; [29EF: 46]
    LOOP    loc_29e8                                         ; [29F0: E2 F6]
    XOR     AL, AL                                           ; [29F2: 32 C0]
    POP     SI                                               ; [29F4: 5E]
    POP     DI                                               ; [29F5: 5F]
    RETN                                                     ; [29F6: C3]

loc_29f7:
    MOV     AL, 01                                           ; [29F7: B0 01]
    POP     SI                                               ; [29F9: 5E]
    POP     DI                                               ; [29FA: 5F]
    RETN                                                     ; [29FB: C3]

; ----------------------------------------------------------------------------
; lan_llc_handler_nop (ROM: 623Ch, FB84:29FCh)
; Tom LLC-rammehandler (RETN) for pakketype 0 og 2
; ----------------------------------------------------------------------------
lan_llc_handler_nop:
    RETN                                                     ; [29FC: C3]

; ----------------------------------------------------------------------------
; lan_llc_handle_connect_ack (ROM: 623Dh, FB84:29FDh)
; Behandler boot-server svar/forbindelsesramme, gemmer server-MAC og sender LLC-bekraeftelse
; ----------------------------------------------------------------------------
lan_llc_handle_connect_ack:
    MOV     AL, [var_lan_buffer_offset]                      ; [29FD: A0 36 4B]
    CMP     BYTE [ES:DI+08], AL                              ; [2A00: 26 38 45 08]
    JNZ     loc_2a55                                         ; [2A04: 75 4F]
    MOV     AL, BYTE [ES:DI+11]                              ; [2A06: 26 8A 45 11]
    MOV     [var_lan_sub_command], AL                        ; [2A0A: A2 38 4B]
    MOV     AL, BYTE [ES:DI+12]                              ; [2A0D: 26 8A 45 12]
    MOV     [var_lan_timeout_counter], AL                    ; [2A11: A2 78 4B]
    PUSH    DI                                               ; [2A14: 57]
    MOV     SI, DI                                           ; [2A15: 8B F7]
    ADD     SI, +09                                          ; [2A17: 83 C6 09]
    MOV     CX, 0008                                         ; [2A1A: B9 08 00]
    MOV     DI, 4B39                                         ; [2A1D: BF 39 4B]
    PUSH    ES                                               ; [2A20: 06]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [2A21: B8 00 36]
    MOV     ES, AX                                           ; [2A24: 8E C0]
    POP     DS                                               ; [2A26: 1F]
    REP MOVSB                                                ; [2A27: F3 A4]
    PUSH    DS                                               ; [2A29: 1E]
    POP     ES                                               ; [2A2A: 07]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [2A2B: B8 00 36]
    MOV     DS, AX                                           ; [2A2E: 8E D8]
    POP     DI                                               ; [2A30: 5F]
    MOV     AL, BYTE [ES:DI+04]                              ; [2A31: 26 8A 45 04]
    MOV     [var_lan_ack_expected], AL                       ; [2A35: A2 42 4B]
    MOV     BP, SP                                           ; [2A38: 8B EC]
    MOV     BX, WORD [BP+02]                                 ; [2A3A: 8B 5E 02]
    CALL    lan_save_server_mac                                         ; [2A3D: E8 84 FF]
    MOV     BYTE [var_lan_tx_packets], 00                    ; [2A40: C6 06 45 4B 00]
    MOV     BYTE [var_lan_sequence_num], 00                  ; [2A45: C6 06 44 4B 00]
    CALL    lan_send_llc_connect_ack                                         ; [2A4A: E8 A6 05]
    XOR     AL, AL                                           ; [2A4D: 32 C0]
    MOV     BYTE [var_lan_rx_status], 00                     ; [2A4F: C6 06 2D 4B 00]
    RETN                                                     ; [2A54: C3]

loc_2a55:
    MOV     AL, [var_lan_command_code]                       ; [2A55: A0 37 4B]
    CMP     BYTE [ES:DI+08], AL                              ; [2A58: 26 38 45 08]
    JZ      loc_2a61                                         ; [2A5C: 74 03]
    MOV     AL, 01                                           ; [2A5E: B0 01]
    RETN                                                     ; [2A60: C3]

loc_2a61:
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [2A61: B8 00 30]
    CALL    set_cursor_pos                                   ; [2A64: E8 12 D8]
    MOV     AX, err_net_node_conflict                                         ; [2A67: B8 36 34]
    MOV     CX, FFFF                                         ; [2A6A: B9 FF FF]
    CALL    print_string_es_ax                               ; [2A6D: E8 3C D9]
    MOV     AL, 02                                           ; [2A70: B0 02]
    RETN                                                     ; [2A72: C3]

; ----------------------------------------------------------------------------
; lan_llc_handle_ack (ROM: 62B3h, FB84:2A73h)
; Validerer server-MAC og sekvensnummer i modtaget LLC ACK-ramme
; ----------------------------------------------------------------------------
lan_llc_handle_ack:
    MOV     BP, SP                                           ; [2A73: 8B EC]
    MOV     BX, WORD [BP+02]                                 ; [2A75: 8B 5E 02]
    CALL    lan_compare_server_mac                                         ; [2A78: E8 60 FF]
    OR      AL, AL                                           ; [2A7B: 0A C0]
    JNZ     loc_2a8d                                         ; [2A7D: 75 0E]
    MOV     AL, [var_lan_sequence_num]                       ; [2A7F: A0 44 4B]
    CMP     AL, BYTE [ES:DI+04]                              ; [2A82: 26 3A 45 04]
    JNZ     loc_2a8d                                         ; [2A86: 75 05]
    XOR     AL, AL                                           ; [2A88: 32 C0]
    JMPN    loc_2a90                                         ; [2A8A: E9 03 00]

loc_2a8d:
    MOV     AL, 01                                           ; [2A8D: B0 01]
    RETN                                                     ; [2A8F: C3]

loc_2a90:
    MOV     BYTE [var_lan_rx_status], 00                     ; [2A90: C6 06 2D 4B 00]
    RETN                                                     ; [2A95: C3]

; ----------------------------------------------------------------------------
; lan_llc_handle_data_frame (ROM: 62D6h, FB84:2A96h)
; Validerer server-MAC og LLC-header (08/08/03) i dataramme, gemmer ES:DI og sender ACK
; ----------------------------------------------------------------------------
lan_llc_handle_data_frame:
    MOV     BP, SP                                           ; [2A96: 8B EC]
    MOV     BX, WORD [BP+02]                                 ; [2A98: 8B 5E 02]
    CALL    lan_compare_server_mac                                         ; [2A9B: E8 3D FF]
    OR      AL, AL                                           ; [2A9E: 0A C0]
    JNZ     loc_2afc                                         ; [2AA0: 75 5A]
    CMP     BYTE [ES:DI+01], 08                              ; [2AA2: 26 80 7D 01 08]
    JNZ     loc_2af5                                         ; [2AA7: 75 4C]
    CMP     BYTE [ES:DI], 08                                 ; [2AA9: 26 80 3D 08]
    JNZ     loc_2af5                                         ; [2AAD: 75 46]
    CMP     BYTE [ES:DI+02], 03                              ; [2AAF: 26 80 7D 02 03]
    JNZ     loc_2af5                                         ; [2AB4: 75 3F]
    MOV     AL, BYTE [ES:DI+04]                              ; [2AB6: 26 8A 45 04]
    CMP     BYTE [var_lan_tx_packets], AL                    ; [2ABA: 38 06 45 4B]
    JNZ     loc_2af5                                         ; [2ABE: 75 35]
    MOV     AL, [var_lan_last_error]                         ; [2AC0: A0 94 4B]
    CMP     AL, BYTE [ES:DI+0B]                              ; [2AC3: 26 3A 45 0B]
    JNZ     loc_2ace                                         ; [2AC7: 75 05]
    MOV     BYTE [var_lan_connection_state], FF              ; [2AC9: C6 06 95 4B FF]
loc_2ace:
    INC     BYTE [var_lan_tx_packets]                        ; [2ACE: FE 06 45 4B]
    AND     BYTE [var_lan_tx_packets], 01                    ; [2AD2: 80 26 45 4B 01]
    CMP     BYTE [ES:DI+0B], 4D                              ; [2AD7: 26 80 7D 0B 4D]
    JZ      loc_2af5                                         ; [2ADC: 74 17]
    MOV     BYTE [var_lan_rx_status], 00                     ; [2ADE: C6 06 2D 4B 00]
    MOV     WORD [var_lan_subnet_mask], ES                   ; [2AE3: 8C 06 25 4B]
    MOV     WORD [var_lan_gateway_id], DI                    ; [2AE7: 89 3E 27 4B]
    PUSH    ES                                               ; [2AEB: 06]
    PUSH    DI                                               ; [2AEC: 57]
    CALL    lan_send_llc_data_ack                                         ; [2AED: E8 39 05]
    POP     DI                                               ; [2AF0: 5F]
    POP     ES                                               ; [2AF1: 07]
    XOR     AL, AL                                           ; [2AF2: 32 C0]
    RETN                                                     ; [2AF4: C3]

loc_2af5:
    PUSH    ES                                               ; [2AF5: 06]
    PUSH    DI                                               ; [2AF6: 57]
    CALL    lan_send_llc_data_ack                                         ; [2AF7: E8 2F 05]
    POP     DI                                               ; [2AFA: 5F]
    POP     ES                                               ; [2AFB: 07]
loc_2afc:
    MOV     AL, 01                                           ; [2AFC: B0 01]
    RETN                                                     ; [2AFE: C3]

; ----------------------------------------------------------------------------
; lan_init_82586_tx_cb (ROM: 633Fh, FB84:2AFFh)
; Initialiserer 82586 ISCP, Command Block og CONFIGURE/IA/MC-deskriptorer i segment 3600h
; ----------------------------------------------------------------------------
lan_init_82586_tx_cb:
    MOV     WORD [var_lan_iscp_busy], 0000             ; [2AFF: C7 06 F0 00 00 00]
    MOV     WORD [var_lan_iscp_scb_off], 0000         ; [2B05: C7 06 F2 00 00 00]
    MOV     WORD [var_lan_iscp_base_lo], 0000                ; [2B0B: C7 06 F4 00 00 00]
    MOV     AX, 0100                                         ; [2B11: B8 00 01]
    MOV     [var_lan_iscp_base_hi], AX                       ; [2B14: A3 F6 00]
    MOV     WORD [var_lan_cb_status_w], 0000             ; [2B17: C7 06 FE 00 00 00]
    MOV     WORD [var_lan_cb_cmd_w], 8000                ; [2B1D: C7 06 00 01 00 80]
    MOV     WORD [var_lan_cb_link_off], 0000                ; [2B23: C7 06 02 01 00 00]
    MOV     DI, 4AEA                                         ; [2B29: BF EA 4A]
    MOV     WORD [DI], 0000                                  ; [2B2C: C7 05 00 00]
    MOV     WORD [DI+02], 0002                               ; [2B30: C7 45 02 02 00]
    MOV     WORD [DI+04], 4AF4                               ; [2B35: C7 45 04 F4 4A]
    MOV     WORD [DI+06], 0804                               ; [2B3A: C7 45 06 04 08]
    MOV     WORD [DI+08], 6600                               ; [2B3F: C7 45 08 00 66]
    MOV     WORD [DI+0A], 0000                               ; [2B44: C7 45 0A 00 00]
    MOV     AX, 0001                                         ; [2B49: B8 01 00]
    MOV     WORD [DI+0C], AX                                 ; [2B4C: 89 45 0C]
    MOV     AX, 4B00                                         ; [2B4F: B8 00 4B]
    MOV     WORD [DI+0E], AX                                 ; [2B52: 89 45 0E]
    MOV     WORD [DI+16], 0000                               ; [2B55: C7 45 16 00 00]
    MOV     AX, 0003                                         ; [2B5A: B8 03 00]
    MOV     WORD [DI+18], AX                                 ; [2B5D: 89 45 18]
    MOV     WORD [DI+1A], 4B0E                               ; [2B60: C7 45 1A 0E 4B]
    MOV     WORD [DI+1C], 0006                               ; [2B65: C7 45 1C 06 00]
    MOV     WORD [DI+1E], 0003                               ; [2B6A: C7 45 1E 03 00]
    MOV     WORD [DI+20], 0000                               ; [2B6F: C7 45 20 00 00]
    MOV     WORD [DI+22], 0000                               ; [2B74: C7 45 22 00 00]
    MOV     WORD [DI+24], 0000                               ; [2B79: C7 45 24 00 00]
    MOV     WORD [DI+26], 8002                               ; [2B7E: C7 45 26 02 80]
    MOV     WORD [DI+28], 4AF4                               ; [2B83: C7 45 28 F4 4A]
    MOV     WORD [DI+2A], 0804                               ; [2B88: C7 45 2A 04 08]
    MOV     WORD [DI+2C], 2600                               ; [2B8D: C7 45 2C 00 26]
    MOV     WORD [var_lan_scb_status_w], 0000               ; [2B92: C7 06 E0 00 00 00]
    MOV     WORD [var_lan_scb_cmd_w], 0000               ; [2B98: C7 06 E2 00 00 00]
    MOV     WORD [var_lan_scb_cbl_off], 4AEA              ; [2B9E: C7 06 E4 00 EA 4A]
    MOV     WORD [var_lan_scb_rfa_off], 056A                ; [2BA4: C7 06 E6 00 6A 05]
    MOV     WORD [var_lan_scb_crc_errs], 0000               ; [2BAA: C7 06 E8 00 00 00]
    MOV     WORD [var_lan_scb_aln_errs], 0000            ; [2BB0: C7 06 EA 00 00 00]
    MOV     WORD [var_lan_scb_rsc_errs], 0000              ; [2BB6: C7 06 EC 00 00 00]
    MOV     WORD [var_lan_scb_ovrn_errs], 0000             ; [2BBC: C7 06 EE 00 00 00]
; ----------------------------------------------------------------------------
; lan_init_rx_ring_16 (ROM: 6402h, FB84:2BC2h)
; Opbygger ringbuffer med 16 Receive Frame Descriptors (056Ah) og 16 RBDs (06CAh)
; ----------------------------------------------------------------------------
lan_init_rx_ring_16:
    MOV     CX, 0010                                         ; [2BC2: B9 10 00]
    MOV     BX, 0000                                         ; [2BC5: BB 00 00]
    MOV     DI, 056A                                         ; [2BC8: BF 6A 05]
    MOV     SI, 06CA                                         ; [2BCB: BE CA 06]
loc_2bce:
    MOV     WORD [DI], 0000                                  ; [2BCE: C7 05 00 00]
    MOV     WORD [DI+02], 0000                               ; [2BD2: C7 45 02 00 00]
    MOV     AX, DI                                           ; [2BD7: 8B C7]
    ADD     AX, 0016                                         ; [2BD9: 05 16 00]
    MOV     WORD [DI+04], AX                                 ; [2BDC: 89 45 04]
    MOV     WORD [DI+06], FFFF                               ; [2BDF: C7 45 06 FF FF]
    MOV     WORD [DI+14], 0000                               ; [2BE4: C7 45 14 00 00]
    ADD     DI, +16                                          ; [2BE9: 83 C7 16]
    LOOP    loc_2bce                                         ; [2BEC: E2 E0]
    SUB     DI, +16                                          ; [2BEE: 83 EF 16]
    MOV     WORD [DI+04], 0000                               ; [2BF1: C7 45 04 00 00]
    MOV     WORD [DI+02], C000                               ; [2BF6: C7 45 02 00 C0]
    MOV     DI, 056A                                         ; [2BFB: BF 6A 05]
    MOV     WORD [DI+06], 06CA                               ; [2BFE: C7 45 06 CA 06]
    MOV     CX, 0010                                         ; [2C03: B9 10 00]
    MOV     DI, 06CA                                         ; [2C06: BF CA 06]
loc_2c09:
    MOV     WORD [DI], 0000                                  ; [2C09: C7 05 00 00]
    MOV     AX, DI                                           ; [2C0D: 8B C7]
    ADD     AX, 000A                                         ; [2C0F: 05 0A 00]
    MOV     WORD [DI+02], AX                                 ; [2C12: 89 45 02]
    MOV     AX, 0438                                         ; [2C15: B8 38 04]
    MOV     WORD [DI+08], AX                                 ; [2C18: 89 45 08]
    ADD     DI, +0A                                          ; [2C1B: 83 C7 0A]
    LOOP    loc_2c09                                         ; [2C1E: E2 E9]
    SUB     DI, +0A                                          ; [2C20: 83 EF 0A]
    MOV     WORD [DI+02], 0000                               ; [2C23: C7 45 02 00 00]
    ADD     AX, 8000                                         ; [2C28: 05 00 80]
    MOV     WORD [DI+08], AX                                 ; [2C2B: 89 45 08]
    RETN                                                     ; [2C2E: C3]

; ----------------------------------------------------------------------------
; lan_rx_restart_if_idle (ROM: 646Fh, FB84:2C2Fh)
; Genopbygger og starter 82586 Receive Unit hvis RU er stoppet uden ventende rammer
; ----------------------------------------------------------------------------
lan_rx_restart_if_idle:
    CMP     BYTE [var_lan_server_id], 00                     ; [2C2F: 80 3E 20 4B 00]
    JZ      loc_2c82                                         ; [2C34: 74 4C]
    CMP     WORD [var_lan_station_id], +00                   ; [2C36: 83 3E 1E 4B 00]
    JNZ     loc_2c82                                         ; [2C3B: 75 45]
    PUSHF                                                    ; [2C3D: 9C]
    CLI                                                      ; [2C3E: FA]
    MOV     WORD [var_lan_scb_status_w], 0000               ; [2C3F: C7 06 E0 00 00 00]
    MOV     WORD [var_lan_scb_cmd_w], 0000               ; [2C45: C7 06 E2 00 00 00]
    CALL    lan_init_rx_ring_16                                         ; [2C4B: E8 74 FF]
    MOV     BX, 076A                                         ; [2C4E: BB 6A 07]
    MOV     CX, 0010                                         ; [2C51: B9 10 00]
    MOV     DI, 06CA                                         ; [2C54: BF CA 06]
loc_2c57:
    PUSH    CX                                               ; [2C57: 51]
    CALL    lan_seg_off_to_24bit                                         ; [2C58: E8 8D 01]
    POP     CX                                               ; [2C5B: 59]
    ADD     DI, +0A                                          ; [2C5C: 83 C7 0A]
    ADD     BX, 0438                                         ; [2C5F: 81 C3 38 04]
    LOOP    loc_2c57                                         ; [2C63: E2 F2]
    MOV     SI, WORD [var_lan_client_ip_lo]                  ; [2C65: 8B 36 21 4B]
    MOV     WORD [var_lan_scb_rfa_off], SI                  ; [2C69: 89 36 E6 00]
    MOV     WORD [var_lan_station_id], SI                    ; [2C6D: 89 36 1E 4B]
    MOV     BYTE [var_lan_activity_flag], 00                 ; [2C71: C6 06 92 4B 00]
    MOV     BYTE [var_lan_server_id], 00                     ; [2C76: C6 06 20 4B 00]
    POPF                                                     ; [2C7B: 9D]
    MOV     AX, 0010                                         ; [2C7C: B8 10 00]
    CALL    lan_scb_exec_cmd                                         ; [2C7F: E8 71 FC]
loc_2c82:
    CALL    lan_wait_rx_ready                                         ; [2C82: E8 78 02]
    RETN                                                     ; [2C85: C3]

; ----------------------------------------------------------------------------
; lan_rx_count_ready_frames (ROM: 64C6h, FB84:2C86h)
; Taeller faerdige modtagne rammer i RFD-ringen (bit 15 C-flag sat)
; ----------------------------------------------------------------------------
lan_rx_count_ready_frames:
    PUSHF                                                    ; [2C86: 9C]
    CLI                                                      ; [2C87: FA]
    XOR     CX, CX                                           ; [2C88: 33 C9]
    MOV     BX, WORD [var_lan_station_id]                    ; [2C8A: 8B 1E 1E 4B]
    MOV     SI, BX                                           ; [2C8E: 8B F3]
loc_2c90:
    TEST    WORD [SI], 8000                                  ; [2C90: F7 04 00 80]
    JZ      loc_2cae                                         ; [2C94: 74 18]
    CMP     BYTE [var_lan_activity_flag], 00                 ; [2C96: 80 3E 92 4B 00]
    JLE     loc_2cae                                         ; [2C9B: 7E 11]
    DEC     BYTE [var_lan_activity_flag]                     ; [2C9D: FE 0E 92 4B]
    INC     CX                                               ; [2CA1: 41]
    TEST    WORD [SI+02], 8000                               ; [2CA2: F7 44 02 00 80]
    MOV     SI, WORD [SI+04]                                 ; [2CA7: 8B 74 04]
    JNZ     loc_2cae                                         ; [2CAA: 75 02]
    JMPS    loc_2c90                                         ; [2CAC: EB E2]

loc_2cae:
    MOV     WORD [var_lan_station_id], SI                    ; [2CAE: 89 36 1E 4B]
    POPF                                                     ; [2CB2: 9D]
    RETN                                                     ; [2CB3: C3]

; ----------------------------------------------------------------------------
; lan_setup_82586_full (ROM: 64F4h, FB84:2CB4h)
; Opsaetter 82586 TX/RX 24-bit bufferadresser, ISCP/SCB, IA-adresse og starter 82586
; ----------------------------------------------------------------------------
lan_setup_82586_full:
    MOV     BX, 0108                                         ; [2CB4: BB 08 01]
    MOV     DI, 0100                                         ; [2CB7: BF 00 01]
    CALL    lan_seg_off_to_24bit                                         ; [2CBA: E8 2B 01]
    MOV     BX, 076A                                         ; [2CBD: BB 6A 07]
    MOV     CX, 0010                                         ; [2CC0: B9 10 00]
    MOV     DI, 06CA                                         ; [2CC3: BF CA 06]
loc_2cc6:
    PUSH    CX                                               ; [2CC6: 51]
    CALL    lan_seg_off_to_24bit                                         ; [2CC7: E8 1E 01]
    POP     CX                                               ; [2CCA: 59]
    ADD     DI, +0A                                          ; [2CCB: 83 C7 0A]
    ADD     BX, 0438                                         ; [2CCE: 81 C3 38 04]
    LOOP    loc_2cc6                                         ; [2CD2: E2 F2]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [2CD4: B8 00 30]
    MOV     ES, AX                                           ; [2CD7: 8E C0]
    MOV     DI, FFF6                                         ; [2CD9: BF F6 FF]
    MOV     WORD [ES:DI], 0000                               ; [2CDC: 26 C7 05 00 00]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [2CE1: B8 00 30]
    MOV     BX, FFE0                                         ; [2CE4: BB E0 FF]
    MOV     CL, 04                                           ; [2CE7: B1 04]
    ROL     AX, CL                                           ; [2CE9: D3 C0]
    MOV     CH, AL                                           ; [2CEB: 8A E8]
    AND     AL, F0                                           ; [2CED: 24 F0]
    ADD     AX, BX                                           ; [2CEF: 03 C3]
    ADC     CH, 00                                           ; [2CF1: 80 D5 00]
    AND     CH, 0F                                           ; [2CF4: 80 E5 0F]
    XCHG    CL, CH                                           ; [2CF7: 86 E9]
    XOR     CH, CH                                           ; [2CF9: 32 ED]
    MOV     WORD [ES:DI+06], AX                              ; [2CFB: 26 89 45 06]
    MOV     WORD [ES:DI+08], CX                              ; [2CFF: 26 89 4D 08]
    PUSH    DS                                               ; [2D03: 1E]
    MOV     AX, F000                                         ; [2D04: B8 00 F0]
    MOV     DS, AX                                           ; [2D07: 8E D8]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [2D09: B8 00 36]
    MOV     ES, AX                                           ; [2D0C: 8E C0]
    MOV     DI, 4B18                                         ; [2D0E: BF 18 4B]
    MOV     SI, 6000                                         ; [2D11: BE 00 60]
    MOV     CX, 0004                                         ; [2D14: B9 04 00]
    MOV     AX, DS                                           ; [2D17: 8C D8]
    POP     DS                                               ; [2D19: 1F]
    MOV     ES, AX                                           ; [2D1A: 8E C0]
    MOV     DI, 6000                                         ; [2D1C: BF 00 60]
    MOV     WORD [ES:DI], 0001                               ; [2D1F: 26 C7 05 01 00]
    MOV     AX, 00E0                                         ; [2D24: B8 E0 00]
    MOV     WORD [ES:DI+02], AX                              ; [2D27: 26 89 45 02]
    MOV     AX, DS                                           ; [2D2B: 8C D8]
    MOV     CL, 04                                           ; [2D2D: B1 04]
    SHL     AX, CL                                           ; [2D2F: D3 E0]
    MOV     WORD [ES:DI+04], AX                              ; [2D31: 26 89 45 04]
    MOV     AX, DS                                           ; [2D35: 8C D8]
    MOV     CL, 0C                                           ; [2D37: B1 0C]
    SHR     AX, CL                                           ; [2D39: D3 E8]
    MOV     WORD [ES:DI+06], AX                              ; [2D3B: 26 89 45 06]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [2D3F: B8 00 30]
    MOV     ES, AX                                           ; [2D42: 8E C0]
    MOV     DI, FFE0                                         ; [2D44: BF E0 FF]
    MOV     WORD [ES:DI], 0001                               ; [2D47: 26 C7 05 01 00]
    MOV     AX, 00E0                                         ; [2D4C: B8 E0 00]
    MOV     WORD [ES:DI+02], AX                              ; [2D4F: 26 89 45 02]
    MOV     AX, DS                                           ; [2D53: 8C D8]
    MOV     CL, 04                                           ; [2D55: B1 04]
    SHL     AX, CL                                           ; [2D57: D3 E0]
    MOV     WORD [ES:DI+04], AX                              ; [2D59: 26 89 45 04]
    MOV     AX, DS                                           ; [2D5D: 8C D8]
    MOV     CL, 0C                                           ; [2D5F: B1 0C]
    SHR     AX, CL                                           ; [2D61: D3 E8]
    MOV     WORD [ES:DI+06], AX                              ; [2D63: 26 89 45 06]
    CLI                                                      ; [2D67: FA]
    XOR     AX, AX                                           ; [2D68: 33 C0]
    MOV     ES, AX                                           ; [2D6A: 8E C0]
    MOV     AX, isr_lan_rx_frame                             ; [2D6C: B8 30 2E]
    MOV     DI, 0094                                         ; [2D6F: BF 94 00]
    STOSW                                                    ; [2D72: AB]
    MOV     AX, CS                                           ; [2D73: 8C C8]
    STOSW                                                    ; [2D75: AB]
    MOV     DX, io_pic_icw2_ocw          ; 8259A PIC ICW2/OCW (Base vector 20h) ; [2D76: BA 02 00]
    MOV     AL, CF                       ; 8259A OCW1: Unmask IR4 CRT og IR5 Floppy (CFh) ; [2D79: B0 CF]
    OUT     DX, AL                                           ; [2D7B: EE]
    STI                                                      ; [2D7C: FB]
    MOV     AX, DS                                           ; [2D7D: 8C D8]
    MOV     ES, AX                                           ; [2D7F: 8E C0]
    MOV     DX, io_lan_ca_pulse          ; Intel 82586 Ethernet Channel Attention / Trigger pulse ; [2D81: BA 00 01]
    IN      AL, DX                                           ; [2D84: EC]
    CALL    lan_wait_tx_complete                                         ; [2D85: E8 52 01]
    MOV     WORD [var_lan_scb_status_w], 0000               ; [2D88: C7 06 E0 00 00 00]
    MOV     AX, DS                                           ; [2D8E: 8C D8]
    MOV     ES, AX                                           ; [2D90: 8E C0]
    MOV     DI, 4AFA                                         ; [2D92: BF FA 4A]
    CALL    lan_compute_mac_from_nvram                                         ; [2D95: E8 6D 00]
    MOV     AX, 0100                                         ; [2D98: B8 00 01]
    CALL    lan_scb_exec_cmd                                         ; [2D9B: E8 55 FB]
    CALL    lan_wait_tx_complete                                         ; [2D9E: E8 39 01]
    MOV     SI, 4AEA                                         ; [2DA1: BE EA 4A]
    CMP     WORD [SI], A000                                  ; [2DA4: 81 3C 00 A0]
    JZ      loc_2dad                                         ; [2DA8: 74 03]
    JMPN    loc_2dd6                                         ; [2DAA: E9 29 00]

loc_2dad:
    MOV     SI, 4B00                                         ; [2DAD: BE 00 4B]
    CMP     WORD [SI], A000                                  ; [2DB0: 81 3C 00 A0]
    JZ      loc_2db9                                         ; [2DB4: 74 03]
    JMPN    loc_2dd6                                         ; [2DB6: E9 1D 00]

loc_2db9:
    CLI                                                      ; [2DB9: FA]
    XOR     AX, AX                                           ; [2DBA: 33 C0]
    MOV     ES, AX                                           ; [2DBC: 8E C0]
    MOV     AX, isr_lan_tx_done                              ; [2DBE: B8 68 2E]
    MOV     DI, 0094                                         ; [2DC1: BF 94 00]
    STOSW                                                    ; [2DC4: AB]
    MOV     AX, CS                                           ; [2DC5: 8C C8]
    STOSW                                                    ; [2DC7: AB]
    MOV     AX, DS                                           ; [2DC8: 8C D8]
    MOV     ES, AX                                           ; [2DCA: 8E C0]
    STI                                                      ; [2DCC: FB]
    MOV     WORD [var_lan_scb_cbl_off], 00F0              ; [2DCD: C7 06 E4 00 F0 00]
    XOR     AL, AL                                           ; [2DD3: 32 C0]
    RETN                                                     ; [2DD5: C3]

loc_2dd6:
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [2DD6: B8 00 30]
    CALL    set_cursor_pos                                   ; [2DD9: E8 9D D4]
    MOV     AX, err_net_ethernet_init                                         ; [2DDC: B8 D4 34]
    MOV     CX, FFFF                                         ; [2DDF: B9 FF FF]
    CALL    print_string_es_ax                               ; [2DE2: E8 C7 D5]
    MOV     AL, 01                                           ; [2DE5: B0 01]
    RETN                                                     ; [2DE7: C3]

; ----------------------------------------------------------------------------
; lan_seg_off_to_24bit (ROM: 6628h, FB84:2DE8h)
; Konverterer DS:BX til 24-bit fysisk 82586-adresse og gemmer i [DI+04h..+07h]
; ----------------------------------------------------------------------------
lan_seg_off_to_24bit:
    MOV     AX, DS                                           ; [2DE8: 8C D8]
    MOV     CL, 04                                           ; [2DEA: B1 04]
    ROL     AX, CL                                           ; [2DEC: D3 C0]
    MOV     CH, AL                                           ; [2DEE: 8A E8]
    AND     AL, F0                                           ; [2DF0: 24 F0]
    ADD     AX, BX                                           ; [2DF2: 03 C3]
    ADC     CH, 00                                           ; [2DF4: 80 D5 00]
    AND     CH, 0F                                           ; [2DF7: 80 E5 0F]
    XCHG    CL, CH                                           ; [2DFA: 86 E9]
    XOR     CH, CH                                           ; [2DFC: 32 ED]
    MOV     WORD [DI+04], AX                                 ; [2DFE: 89 45 04]
    MOV     WORD [DI+06], CX                                 ; [2E01: 89 4D 06]
    RETN                                                     ; [2E04: C3]

; ----------------------------------------------------------------------------
; lan_compute_mac_from_nvram (ROM: 6645h, FB84:2E05h)
; Beregner 6-byte lokal Ethernet MAC-adresse ud fra NVRAM-vaerdier i 4B2Eh og 4B97h
; ----------------------------------------------------------------------------
lan_compute_mac_from_nvram:
    MOV     SI, 4B2E                                         ; [2E05: BE 2E 4B]
    MOV     AX, WORD [SI+04]                                 ; [2E08: 8B 44 04]
    MOV     DX, WORD [SI]                                    ; [2E0B: 8B 14]
    SHL     DX, 1                                            ; [2E0D: D1 E2]
    CLC                                                      ; [2E0F: F8]
    RCL     AX, 1                                            ; [2E10: D1 D0]
    JNC     loc_2e15                                         ; [2E12: 73 01]
    INC     DX                                               ; [2E14: 42]
loc_2e15:
    MOV     SI, 4B97                                         ; [2E15: BE 97 4B]
    ADD     AX, WORD [SI]                                    ; [2E18: 03 04]
    MOV     WORD [DI], AX                                    ; [2E1A: 89 05]
    ADC     DX, WORD [SI+02]                                 ; [2E1C: 13 54 02]
    MOV     WORD [DI+02], DX                                 ; [2E1F: 89 55 02]
    MOV     AX, 0000                                         ; [2E22: B8 00 00]
    ADC     AX, WORD [SI+04]                                 ; [2E25: 13 44 04]
    MOV     WORD [DI+04], AX                                 ; [2E28: 89 45 04]
    MOV     AX, DS                                           ; [2E2B: 8C D8]
    MOV     ES, AX                                           ; [2E2D: 8E C0]
    RETN                                                     ; [2E2F: C3]

isr_lan_rx_frame:
    CLI                                                      ; [2E30: FA]
    PUSHA                                                    ; [2E31: 60]
    PUSH    DS                                               ; [2E32: 1E]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [2E33: B8 00 36]
    MOV     DS, AX                                           ; [2E36: 8E D8]
    CMP     BYTE [var_lan_frame_error_count], 02             ; [2E38: 80 3E 91 4B 02]
    JZ      loc_2e48                                         ; [2E3D: 74 09]
    MOV     AX, 0770                                         ; [2E3F: B8 70 07]
loc_2e42:
    AND     AX, WORD [var_lan_scb_cmd_w]                 ; [2E42: 23 06 E2 00]
    JNZ     loc_2e42                                         ; [2E46: 75 FA]
loc_2e48:
    MOV     AX, [var_lan_scb_status_w]                      ; [2E48: A1 E0 00]
    AND     AX, F000                                         ; [2E4B: 25 00 F0]
    MOV     [var_lan_scb_cmd_w], AX                      ; [2E4E: A3 E2 00]
    MOV     BYTE [var_lan_frame_error_count], 01             ; [2E51: C6 06 91 4B 01]
    MOV     DX, io_lan_ca_pulse          ; Intel 82586 Ethernet Channel Attention / Trigger pulse ; [2E56: BA 00 01]
    IN      AL, DX                                           ; [2E59: EC]
    MOV     AL, 20                       ; 8259A OCW2: Non-specific EOI til 8259A (20h) ; [2E5A: B0 20]
    OUT     io_pic_icw1, AL              ; 8259A PIC ICW1 (Base port 00h) ; [2E5C: E6 00]
    MOV     DX, io_i186_eoi              ; 80186 INTC End-Of-Interrupt (EOI) register ; [2E5E: BA 22 FF]
    MOV     AX, 8000                     ; 80186 EOI: Non-specific EOI til 80186 (8000h) ; [2E61: B8 00 80]
    OUT     DX, AX                                           ; [2E64: EF]
    POP     DS                                               ; [2E65: 1F]
    POPA                                                     ; [2E66: 61]
    IRET                                                     ; [2E67: CF]

isr_lan_tx_done:
    CLI                                                      ; [2E68: FA]
    PUSHA                                                    ; [2E69: 60]
    PUSH    DS                                               ; [2E6A: 1E]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [2E6B: B8 00 36]
    MOV     DS, AX                                           ; [2E6E: 8E D8]
loc_2e70:
    CMP     WORD [var_lan_scb_cmd_w], +00                ; [2E70: 83 3E E2 00 00]
    JNZ     loc_2e70                                         ; [2E75: 75 F9]
    MOV     AX, [var_lan_scb_status_w]                      ; [2E77: A1 E0 00]
    MOV     [var_lan_scb_status], AX                         ; [2E7A: A3 75 4B]
    AND     AX, F000                                         ; [2E7D: 25 00 F0]
    MOV     [var_lan_scb_cmd_w], AX                      ; [2E80: A3 E2 00]
    TEST    WORD [var_lan_scb_status], A000                  ; [2E83: F7 06 75 4B 00 A0]
    JZ      loc_2e90                                         ; [2E89: 74 05]
    MOV     BYTE [var_lan_frame_error_count], 01             ; [2E8B: C6 06 91 4B 01]
loc_2e90:
    TEST    WORD [var_lan_scb_status], 5000                  ; [2E90: F7 06 75 4B 00 50]
    JNZ     loc_2ea1                                         ; [2E96: 75 09]
    OR      WORD [var_lan_scb_cmd_w], 0000               ; [2E98: 81 0E E2 00 00 00]
    JMPN    loc_2ec8                                         ; [2E9E: E9 27 00]

loc_2ea1:
    INC     BYTE [var_lan_activity_flag]                     ; [2EA1: FE 06 92 4B]
    MOV     BYTE [var_lan_collision_count], FF               ; [2EA5: C6 06 49 4B FF]
    TEST    WORD [var_lan_scb_status], 1000                  ; [2EAA: F7 06 75 4B 00 10]
    JNZ     loc_2ebb                                         ; [2EB0: 75 09]
    OR      WORD [var_lan_scb_cmd_w], 0000               ; [2EB2: 81 0E E2 00 00 00]
    JMPN    loc_2ec8                                         ; [2EB8: E9 0D 00]

loc_2ebb:
    OR      WORD [var_lan_scb_cmd_w], 0000               ; [2EBB: 81 0E E2 00 00 00]
    MOV     BYTE [var_lan_server_id], FF                     ; [2EC1: C6 06 20 4B FF]
    JMPS    loc_2ec8                                         ; [2EC6: EB 00]

loc_2ec8:
    MOV     DX, io_lan_ca_pulse          ; Intel 82586 Ethernet Channel Attention / Trigger pulse ; [2EC8: BA 00 01]
    IN      AL, DX                                           ; [2ECB: EC]
    MOV     AL, 20                       ; 8259A OCW2: Non-specific EOI til 8259A (20h) ; [2ECC: B0 20]
    OUT     io_pic_icw1, AL              ; 8259A PIC ICW1 (Base port 00h) ; [2ECE: E6 00]
    MOV     DX, io_i186_eoi              ; 80186 INTC End-Of-Interrupt (EOI) register ; [2ED0: BA 22 FF]
    MOV     AX, 8000                     ; 80186 EOI: Non-specific EOI til 80186 (8000h) ; [2ED3: B8 00 80]
    OUT     DX, AX                                           ; [2ED6: EF]
    POP     DS                                               ; [2ED7: 1F]
    POPA                                                     ; [2ED8: 61]
    IRET                                                     ; [2ED9: CF]

; ----------------------------------------------------------------------------
; lan_wait_tx_complete (ROM: 671Ah, FB84:2EDAh)
; Poller med timeout til isr_lan_tx_done saetter TX-faerdig flag (var_lan_frame_error_count=1)
; ----------------------------------------------------------------------------
lan_wait_tx_complete:
    MOV     WORD [var_lan_retry_limit], 0FFF                 ; [2EDA: C7 06 29 4B FF 0F]
loc_2ee0:
    CLI                                                      ; [2EE0: FA]
    CMP     BYTE [var_lan_frame_error_count], 01             ; [2EE1: 80 3E 91 4B 01]
    JZ      loc_2ef1                                         ; [2EE6: 74 09]
    STI                                                      ; [2EE8: FB]
    DEC     WORD [var_lan_retry_limit]                       ; [2EE9: FF 0E 29 4B]
    JZ      loc_2efa                                         ; [2EED: 74 0B]
    JMPS    loc_2ee0                                         ; [2EEF: EB EF]

loc_2ef1:
    XOR     AL, AL                                           ; [2EF1: 32 C0]
    MOV     BYTE [var_lan_frame_error_count], 00             ; [2EF3: C6 06 91 4B 00]
    STI                                                      ; [2EF8: FB]
    RETN                                                     ; [2EF9: C3]

loc_2efa:
    MOV     AL, 01                                           ; [2EFA: B0 01]
    RETN                                                     ; [2EFC: C3]

; ----------------------------------------------------------------------------
; lan_wait_rx_ready (ROM: 673Dh, FB84:2EFDh)
; Poller med timeout til mindst een modtaget ramme er klar (var_lan_activity_flag >= 1)
; ----------------------------------------------------------------------------
lan_wait_rx_ready:
    MOV     WORD [var_lan_retry_limit], 0FFF                 ; [2EFD: C7 06 29 4B FF 0F]
loc_2f03:
    CLI                                                      ; [2F03: FA]
    CMP     BYTE [var_lan_activity_flag], 01                 ; [2F04: 80 3E 92 4B 01]
    JGE     loc_2f14                                         ; [2F09: 7D 09]
    STI                                                      ; [2F0B: FB]
    DEC     WORD [var_lan_retry_limit]                       ; [2F0C: FF 0E 29 4B]
    JZ      loc_2f18                                         ; [2F10: 74 06]
    JMPS    loc_2f03                                         ; [2F12: EB EF]

loc_2f14:
    XOR     AL, AL                                           ; [2F14: 32 C0]
    STI                                                      ; [2F16: FB]
    RETN                                                     ; [2F17: C3]

loc_2f18:
    MOV     AL, 01                                           ; [2F18: B0 01]
    RETN                                                     ; [2F1A: C3]

; ----------------------------------------------------------------------------
; lan_load_nvram_params (ROM: 675Bh, FB84:2F1Bh)
; Indlaeser netvaerksparametre (station/server/MAC-felter) fra NVRAM til 3600:4Bxx
; ----------------------------------------------------------------------------
lan_load_nvram_params:
    XOR     AH, AH                                           ; [2F1B: 32 E4]
    MOV     AL, 1D                                           ; [2F1D: B0 1D]
    CALL    nvram_read_byte_al                               ; [2F1F: E8 98 0C]
    MOV     [var_lan_command_code], AL                       ; [2F22: A2 37 4B]
    MOV     AL, 1E                                           ; [2F25: B0 1E]
    XOR     AH, AH                                           ; [2F27: 32 E4]
    CALL    nvram_read_byte_al                               ; [2F29: E8 8E 0C]
    MOV     [var_lan_buffer_offset], AL                      ; [2F2C: A2 36 4B]
    MOV     CX, 0006                                         ; [2F2F: B9 06 00]
    XOR     AH, AH                                           ; [2F32: 32 E4]
    MOV     AL, 01                                           ; [2F34: B0 01]
    MOV     SI, 4B2E                                         ; [2F36: BE 2E 4B]
loc_2f39:
    PUSH    CX                                               ; [2F39: 51]
    PUSH    AX                                               ; [2F3A: 50]
    PUSH    SI                                               ; [2F3B: 56]
    CALL    nvram_read_byte_al                               ; [2F3C: E8 7B 0C]
    POP     SI                                               ; [2F3F: 5E]
    MOV     BYTE [SI], AL                                    ; [2F40: 88 04]
    POP     AX                                               ; [2F42: 58]
    POP     CX                                               ; [2F43: 59]
    INC     AL                                               ; [2F44: FE C0]
    INC     SI                                               ; [2F46: 46]
    LOOP    loc_2f39                                         ; [2F47: E2 F0]
    MOV     AL, 1F                                           ; [2F49: B0 1F]
    CALL    nvram_read_byte_al                               ; [2F4B: E8 6C 0C]
    MOV     [var_lan_window_size], AL                        ; [2F4E: A2 41 4B]
    PUSH    DS                                               ; [2F51: 1E]
    PUSH    ES                                               ; [2F52: 06]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [2F53: B8 00 36]
    MOV     ES, AX                                           ; [2F56: 8E C0]
    MOV     SI, fcb_default_boot_os                                         ; [2F58: BE 47 33]
    MOV     DI, 4B51                                         ; [2F5B: BF 51 4B]
    MOV     AX, [CS:rom_segment_base]                        ; [2F5E: 2E A1 00 00]
    MOV     DS, AX                                           ; [2F62: 8E D8]
    MOV     CX, 0024                                         ; [2F64: B9 24 00]
    REP MOVSB                                                ; [2F67: F3 A4]
    POP     ES                                               ; [2F69: 07]
    POP     DS                                               ; [2F6A: 1F]
    MOV     AH, 01                                           ; [2F6B: B4 01]
    MOV     AL, 0B                                           ; [2F6D: B0 0B]
    CALL    nvram_read_byte_al                               ; [2F6F: E8 48 0C]
    OR      AL, AL                                           ; [2F72: 0A C0]
    JZ      loc_2f90                                         ; [2F74: 74 1A]
    MOV     CX, 0008                                         ; [2F76: B9 08 00]
    MOV     AH, 01                                           ; [2F79: B4 01]
    MOV     AL, 0B                                           ; [2F7B: B0 0B]
    MOV     DI, 4B52                                         ; [2F7D: BF 52 4B]
loc_2f80:
    PUSH    AX                                               ; [2F80: 50]
    PUSH    CX                                               ; [2F81: 51]
    PUSH    DI                                               ; [2F82: 57]
    CALL    nvram_read_byte_al                               ; [2F83: E8 34 0C]
    POP     DI                                               ; [2F86: 5F]
    POP     CX                                               ; [2F87: 59]
    MOV     BYTE [DI], AL                                    ; [2F88: 88 05]
    POP     AX                                               ; [2F8A: 58]
    INC     DI                                               ; [2F8B: 47]
    INC     AL                                               ; [2F8C: FE C0]
    LOOP    loc_2f80                                         ; [2F8E: E2 F0]
loc_2f90:
    RETN                                                     ; [2F90: C3]

; ----------------------------------------------------------------------------
; lan_send_broadcast_hello (ROM: 67D1h, FB84:2F91h)
; Sender IEEE 802.2 LLC (08/08/03) broadcast-forespoergsel paa netvaerket
; ----------------------------------------------------------------------------
lan_send_broadcast_hello:
    MOV     SI, 053C                                         ; [2F91: BE 3C 05]
    MOV     AL, [var_lan_rx_packets]                         ; [2F94: A0 46 4B]
    CMP     AL, FE                                           ; [2F97: 3C FE]
    JZ      loc_2f9f                                         ; [2F99: 74 04]
    INC     BYTE [var_lan_rx_packets]                        ; [2F9B: FE 06 46 4B]
loc_2f9f:
    MOV     SI, 053C                                         ; [2F9F: BE 3C 05]
    MOV     BYTE [SI], 08                                    ; [2FA2: C6 04 08]
    MOV     BYTE [SI+01], 08                                 ; [2FA5: C6 44 01 08]
    MOV     BYTE [SI+02], 03                                 ; [2FA9: C6 44 02 03]
    MOV     AH, 00                                           ; [2FAD: B4 00]
    MOV     BYTE [SI+03], AH                                 ; [2FAF: 88 64 03]
    MOV     BYTE [SI+04], 00                                 ; [2FB2: C6 44 04 00]
    MOV     BYTE [SI+05], AL                                 ; [2FB6: 88 44 05]
    MOV     WORD [SI+06], FFFF                               ; [2FB9: C7 44 06 FF FF]
    MOV     AL, [var_lan_command_code]                       ; [2FBE: A0 37 4B]
    MOV     BYTE [SI+08], AL                                 ; [2FC1: 88 44 08]
    MOV     BX, 053C                                         ; [2FC4: BB 3C 05]
    MOV     DI, 0100                                         ; [2FC7: BF 00 01]
    CALL    lan_seg_off_to_24bit                                         ; [2FCA: E8 1B FE]
    CMP     BYTE [var_lan_local_port], FF                    ; [2FCD: 80 3E 9D 4B FF]
    JZ      loc_2fd9                                         ; [2FD2: 74 05]
    MOV     SI, 4B83                                         ; [2FD4: BE 83 4B]
    JMPS    loc_2fdc                                         ; [2FD7: EB 03]

loc_2fd9:
    MOV     SI, 4B4A                                         ; [2FD9: BE 4A 4B]
loc_2fdc:
    PUSH    DS                                               ; [2FDC: 1E]
    POP     ES                                               ; [2FDD: 07]
    MOV     DI, 00F8                                         ; [2FDE: BF F8 00]
    MOV     CX, 0003                                         ; [2FE1: B9 03 00]
    REP MOVSW                                                ; [2FE4: F3 A5]
    MOV     WORD [var_lan_cb_cmd_w], 802E                ; [2FE6: C7 06 00 01 2E 80]
    MOV     CX, 002E                                         ; [2FEC: B9 2E 00]
    CALL    lan_tx_send_frame                                         ; [2FEF: E8 10 F9]
    RETN                                                     ; [2FF2: C3]

; ----------------------------------------------------------------------------
; lan_send_llc_connect_ack (ROM: 6833h, FB84:2FF3h)
; Sender LLC type 02h bekraeftelsesramme til boot-serverens MAC-adresse
; ----------------------------------------------------------------------------
lan_send_llc_connect_ack:
    MOV     SI, 0108                                         ; [2FF3: BE 08 01]
    MOV     BYTE [SI], 08                                    ; [2FF6: C6 04 08]
    MOV     BYTE [SI+01], 08                                 ; [2FF9: C6 44 01 08]
    MOV     BYTE [SI+02], 03                                 ; [2FFD: C6 44 02 03]
    MOV     AL, 02                                           ; [3001: B0 02]
    MOV     BYTE [SI+03], AL                                 ; [3003: 88 44 03]
    MOV     AL, [var_lan_last_ack]                           ; [3006: A0 43 4B]
    MOV     BYTE [SI+04], AL                                 ; [3009: 88 44 04]
    MOV     AL, BYTE [ES:DI+04]                              ; [300C: 26 8A 45 04]
    MOV     BYTE [SI+05], AL                                 ; [3010: 88 44 05]
    MOV     BX, 0108                                         ; [3013: BB 08 01]
    MOV     DI, 0100                                         ; [3016: BF 00 01]
    CALL    lan_seg_off_to_24bit                                         ; [3019: E8 CC FD]
    MOV     SI, 4B4A                                         ; [301C: BE 4A 4B]
    CALL    lan_set_tx_dest_mac                                         ; [301F: E8 C1 F8]
    MOV     CX, 0006                                         ; [3022: B9 06 00]
    CALL    lan_tx_send_frame                                         ; [3025: E8 DA F8]
    RETN                                                     ; [3028: C3]

; ----------------------------------------------------------------------------
; lan_send_llc_data_ack (ROM: 6869h, FB84:3029h)
; Sender LLC type 04h ACK-ramme med modtaget sekvensnummer til boot-serveren
; ----------------------------------------------------------------------------
lan_send_llc_data_ack:
    MOV     SI, 0108                                         ; [3029: BE 08 01]
    MOV     BYTE [SI], 08                                    ; [302C: C6 04 08]
    MOV     BYTE [SI+01], 08                                 ; [302F: C6 44 01 08]
    MOV     BYTE [SI+02], 03                                 ; [3033: C6 44 02 03]
    MOV     AL, 04                                           ; [3037: B0 04]
    MOV     BYTE [SI+03], AL                                 ; [3039: 88 44 03]
    MOV     AL, BYTE [ES:DI+04]                              ; [303C: 26 8A 45 04]
    MOV     BYTE [SI+04], AL                                 ; [3040: 88 44 04]
    MOV     AL, [var_lan_ack_expected]                       ; [3043: A0 42 4B]
    MOV     BYTE [SI+05], AL                                 ; [3046: 88 44 05]
    MOV     BX, 0108                                         ; [3049: BB 08 01]
    MOV     DI, 0100                                         ; [304C: BF 00 01]
    CALL    lan_seg_off_to_24bit                                         ; [304F: E8 96 FD]
    PUSH    ES                                               ; [3052: 06]
    MOV     SI, 4B4A                                         ; [3053: BE 4A 4B]
    CALL    lan_set_tx_dest_mac                                         ; [3056: E8 8A F8]
    POP     ES                                               ; [3059: 07]
    MOV     CX, 0006                                         ; [305A: B9 06 00]
    CALL    lan_tx_send_frame                                         ; [305D: E8 A2 F8]
    RETN                                                     ; [3060: C3]

; ----------------------------------------------------------------------------
; lan_send_llc_request (ROM: 68A1h, FB84:3061h)
; Sender LLC type 03h NDOS-forespoergselsramme (indhold i 3600:0108h) til serveren
; ----------------------------------------------------------------------------
lan_send_llc_request:
    PUSH    CX                                               ; [3061: 51]
    MOV     BX, 0108                                         ; [3062: BB 08 01]
    MOV     BYTE [BX], 08                                    ; [3065: C6 07 08]
    MOV     BYTE [BX+01], 08                                 ; [3068: C6 47 01 08]
    MOV     BYTE [BX+02], 03                                 ; [306C: C6 47 02 03]
    MOV     BYTE [BX+03], 03                                 ; [3070: C6 47 03 03]
    MOV     AL, [var_lan_sequence_num]                       ; [3074: A0 44 4B]
    MOV     BYTE [BX+04], AL                                 ; [3077: 88 47 04]
    MOV     AL, [var_lan_ack_expected]                       ; [307A: A0 42 4B]
    MOV     BYTE [BX+05], AL                                 ; [307D: 88 47 05]
    MOV     BX, 0108                                         ; [3080: BB 08 01]
    MOV     DI, 0100                                         ; [3083: BF 00 01]
    CALL    lan_seg_off_to_24bit                                         ; [3086: E8 5F FD]
    PUSH    ES                                               ; [3089: 06]
    MOV     SI, 4B4A                                         ; [308A: BE 4A 4B]
    CALL    lan_set_tx_dest_mac                                         ; [308D: E8 53 F8]
    POP     ES                                               ; [3090: 07]
    POP     CX                                               ; [3091: 59]
    CALL    lan_tx_send_frame                                         ; [3092: E8 6D F8]
    RETN                                                     ; [3095: C3]

; ----------------------------------------------------------------------------
; lan_ndos_transact (ROM: 68D6h, FB84:3096h)
; Genstarter 82586 RU, sender NDOS-forespoergsel og venter paa svarramme med genudsendelser
; ----------------------------------------------------------------------------
lan_ndos_transact:
    PUSH    CX                                               ; [3096: 51]
    PUSHF                                                    ; [3097: 9C]
    CLI                                                      ; [3098: FA]
    MOV     WORD [var_lan_scb_status_w], 0000               ; [3099: C7 06 E0 00 00 00]
    MOV     WORD [var_lan_scb_cmd_w], 0000               ; [309F: C7 06 E2 00 00 00]
    CALL    lan_init_rx_ring_16                                         ; [30A5: E8 1A FB]
    MOV     BX, 076A                                         ; [30A8: BB 6A 07]
    MOV     CX, 0010                                         ; [30AB: B9 10 00]
    MOV     DI, 06CA                                         ; [30AE: BF CA 06]
loc_30b1:
    PUSH    CX                                               ; [30B1: 51]
    CALL    lan_seg_off_to_24bit                                         ; [30B2: E8 33 FD]
    POP     CX                                               ; [30B5: 59]
    ADD     DI, +0A                                          ; [30B6: 83 C7 0A]
    ADD     BX, 0438                                         ; [30B9: 81 C3 38 04]
    LOOP    loc_30b1                                         ; [30BD: E2 F2]
    MOV     SI, WORD [var_lan_client_ip_lo]                  ; [30BF: 8B 36 21 4B]
    MOV     WORD [var_lan_scb_rfa_off], SI                  ; [30C3: 89 36 E6 00]
    MOV     WORD [var_lan_station_id], SI                    ; [30C7: 89 36 1E 4B]
    MOV     BYTE [var_lan_activity_flag], 00                 ; [30CB: C6 06 92 4B 00]
    MOV     BYTE [var_lan_server_id], 00                     ; [30D0: C6 06 20 4B 00]
    POPF                                                     ; [30D5: 9D]
    MOV     AX, 0010                                         ; [30D6: B8 10 00]
    CALL    lan_scb_exec_cmd                                         ; [30D9: E8 17 F8]
    POP     CX                                               ; [30DC: 59]
    MOV     BYTE [var_lan_connection_state], 00              ; [30DD: C6 06 95 4B 00]
    MOV     BYTE [var_lan_scb_command], 05                   ; [30E2: C6 06 77 4B 05]
    MOV     BYTE [var_lan_connection_state], 00              ; [30E7: C6 06 95 4B 00]
loc_30ec:
    CMP     BYTE [var_lan_scb_command], 00                   ; [30EC: 80 3E 77 4B 00]
    JNZ     loc_30f6                                         ; [30F1: 75 03]
    JMPN    loc_317a                                         ; [30F3: E9 84 00]

loc_30f6:
    DEC     BYTE [var_lan_scb_command]                       ; [30F6: FE 0E 77 4B]
    PUSH    CX                                               ; [30FA: 51]
    CALL    lan_send_llc_request                                         ; [30FB: E8 63 FF]
    MOV     AL, 04                                           ; [30FE: B0 04]
    MOV     [var_lan_protocol_type], AL                      ; [3100: A2 35 4B]
    PUSH    ES                                               ; [3103: 06]
    MOV     AX, [CS:ram_segment_base]                        ; [3104: 2E A1 02 00]
    MOV     ES, AX                                           ; [3108: 8E C0]
    MOV     AX, [ES:var_timer0_tick_count] ; Timer 0 tick counter (incremented by timer ISR) ; [310A: 26 A1 35 01]
    POP     ES                                               ; [310E: 07]
    MOV     WORD [var_lan_packet_len], 0014                  ; [310F: C7 06 2B 4B 14 00]
    ADD     WORD [var_lan_packet_len], AX                    ; [3115: 01 06 2B 4B]
    CALL    lan_rx_poll_and_dispatch                                         ; [3119: E8 23 F8]
    POP     CX                                               ; [311C: 59]
    CMP     BYTE [var_lan_connection_state], FF              ; [311D: 80 3E 95 4B FF]
    JZ      loc_3128                                         ; [3122: 74 04]
    OR      AL, AL                                           ; [3124: 0A C0]
    JNZ     loc_30ec                                         ; [3126: 75 C4]
loc_3128:
    INC     BYTE [var_lan_sequence_num]                      ; [3128: FE 06 44 4B]
    AND     BYTE [var_lan_sequence_num], 01                  ; [312C: 80 26 44 4B 01]
    CMP     BYTE [var_lan_connection_state], FF              ; [3131: 80 3E 95 4B FF]
    JZ      loc_315a                                         ; [3136: 74 22]
    MOV     AL, 03                                           ; [3138: B0 03]
    MOV     [var_lan_protocol_type], AL                      ; [313A: A2 35 4B]
    PUSH    ES                                               ; [313D: 06]
    MOV     AX, [CS:ram_segment_base]                        ; [313E: 2E A1 02 00]
    MOV     ES, AX                                           ; [3142: 8E C0]
    MOV     AX, [ES:var_timer0_tick_count] ; Timer 0 tick counter (incremented by timer ISR) ; [3144: 26 A1 35 01]
    POP     ES                                               ; [3148: 07]
    MOV     WORD [var_lan_packet_len], 03E8                  ; [3149: C7 06 2B 4B E8 03]
    ADD     WORD [var_lan_packet_len], AX                    ; [314F: 01 06 2B 4B]
    CALL    lan_rx_poll_and_dispatch                                         ; [3153: E8 E9 F7]
    OR      AL, AL                                           ; [3156: 0A C0]
    JNZ     loc_3168                                         ; [3158: 75 0E]
loc_315a:
    CALL    lan_send_server_discovery                                         ; [315A: E8 2F 00]
    MOV     ES, WORD [var_lan_subnet_mask]                   ; [315D: 8E 06 25 4B]
    MOV     DI, WORD [var_lan_gateway_id]                    ; [3161: 8B 3E 27 4B]
    XOR     AL, AL                                           ; [3165: 32 C0]
    RETN                                                     ; [3167: C3]

loc_3168:
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [3168: B8 00 30]
    CALL    set_cursor_pos                                   ; [316B: E8 0B D1]
    MOV     AX, err_net_no_ndos                                         ; [316E: B8 87 34]
    MOV     CX, FFFF                                         ; [3171: B9 FF FF]
    CALL    print_string_es_ax                               ; [3174: E8 35 D2]
    MOV     AL, 01                                           ; [3177: B0 01]
    RETN                                                     ; [3179: C3]

loc_317a:
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [317A: B8 00 30]
    CALL    set_cursor_pos                                   ; [317D: E8 F9 D0]
    MOV     AX, err_net_transmission                                         ; [3180: B8 0E 34]
    MOV     CX, FFFF                                         ; [3183: B9 FF FF]
    CALL    print_string_es_ax                               ; [3186: E8 23 D2]
    MOV     AL, 01                                           ; [3189: B0 01]
    RETN                                                     ; [318B: C3]

; ----------------------------------------------------------------------------
; lan_send_server_discovery (ROM: 69CCh, FB84:318Ch)
; Sender broadcast hello + NDOS 4Dh server-discovery hvis timer0-timeout (1000 ticks) er naaet
; ----------------------------------------------------------------------------
lan_send_server_discovery:
    PUSH    ES                                               ; [318C: 06]
    MOV     AX, [CS:ram_segment_base]                        ; [318D: 2E A1 02 00]
    MOV     ES, AX                                           ; [3191: 8E C0]
    CMP     WORD [ES:var_timer0_tick_count], 03E8 ; Timer 0 tick counter (incremented by timer ISR) ; [3193: 26 81 3E 35 01 E8 03]
    POP     ES                                               ; [319A: 07]
    JGE     loc_319e                                         ; [319B: 7D 01]
    RETN                                                     ; [319D: C3]

loc_319e:
    PUSHA                                                    ; [319E: 60]
    CALL    lan_send_broadcast_hello                                         ; [319F: E8 EF FD]
    CALL    ndos_build_discover_req                                         ; [31A2: E8 7E 00]
    CALL    lan_send_llc_request                                         ; [31A5: E8 B9 FE]
    MOV     BYTE [var_lan_protocol_type], 04                 ; [31A8: C6 06 35 4B 04]
    PUSH    ES                                               ; [31AD: 06]
    MOV     AX, [CS:ram_segment_base]                        ; [31AE: 2E A1 02 00]
    MOV     ES, AX                                           ; [31B2: 8E C0]
    MOV     AX, [ES:var_timer0_tick_count] ; Timer 0 tick counter (incremented by timer ISR) ; [31B4: 26 A1 35 01]
    POP     ES                                               ; [31B8: 07]
    MOV     WORD [var_lan_packet_len], 0014                  ; [31B9: C7 06 2B 4B 14 00]
    ADD     WORD [var_lan_packet_len], AX                    ; [31BF: 01 06 2B 4B]
    CALL    lan_rx_poll_and_dispatch                                         ; [31C3: E8 79 F7]
    OR      AL, AL                                           ; [31C6: 0A C0]
    JNZ     loc_31d3                                         ; [31C8: 75 09]
    INC     BYTE [var_lan_sequence_num]                      ; [31CA: FE 06 44 4B]
    AND     BYTE [var_lan_sequence_num], 01                  ; [31CE: 80 26 44 4B 01]
loc_31d3:
    PUSH    ES                                               ; [31D3: 06]
    MOV     AX, [CS:ram_segment_base]                        ; [31D4: 2E A1 02 00]
    MOV     ES, AX                                           ; [31D8: 8E C0]
    MOV     WORD [ES:var_timer0_tick_count], 0000 ; Timer 0 tick counter (incremented by timer ISR) ; [31DA: 26 C7 06 35 01 00 00]
    POP     ES                                               ; [31E1: 07]
    POPA                                                     ; [31E2: 61]
    RETN                                                     ; [31E3: C3]

; ----------------------------------------------------------------------------
; ndos_parse_os_load_header (ROM: 6A24h, FB84:31E4h)
; Udtraekker OS-loadsegment og indgangsadresse fra modtaget CP/M-86 header (offset +33h)
; ----------------------------------------------------------------------------
ndos_parse_os_load_header:
    PUSH    SI                                               ; [31E4: 56]
    PUSH    BX                                               ; [31E5: 53]
    MOV     SI, DI                                           ; [31E6: 8B F7]
    ADD     SI, +33                                          ; [31E8: 83 C6 33]
    CMP     BYTE [ES:SI], 01                                 ; [31EB: 26 80 3C 01]
    JNZ     loc_321f                                         ; [31EF: 75 2E]
    MOV     BX, WORD [ES:SI+01]                              ; [31F1: 26 8B 5C 01]
    MOV     AX, WORD [ES:SI+03]                              ; [31F5: 26 8B 44 03]
    ADD     BX, AX                                           ; [31F9: 03 D8]
    MOV     [var_lan_dma_channel], AX                        ; [31FB: A3 7B 4B]
    MOV     WORD [var_lan_boot_entry], 0000                  ; [31FE: C7 06 79 4B 00 00]
    SUB     AX, 0008                                         ; [3204: 2D 08 00]
    MOV     [var_lan_tx_buffer_ptr], AX                      ; [3207: A3 7F 4B]
    MOV     WORD [var_lan_rx_buffer_ptr], 0000               ; [320A: C7 06 81 4B 00 00]
    MOV     AX, WORD [ES:SI+0C]                              ; [3210: 26 8B 44 0C]
    CMP     AX, BX                                           ; [3214: 3B C3]
    JNZ     loc_321f                                         ; [3216: 75 07]
    MOV     [var_lan_irq_vector], AX                         ; [3218: A3 7D 4B]
    CLC                                                      ; [321B: F8]
    POP     BX                                               ; [321C: 5B]
    POP     SI                                               ; [321D: 5E]
    RETN                                                     ; [321E: C3]

loc_321f:
    STC                                                      ; [321F: F9]
    POP     BX                                               ; [3220: 5B]
    POP     SI                                               ; [3221: 5E]
    RETN                                                     ; [3222: C3]

; ----------------------------------------------------------------------------
; ndos_build_discover_req (ROM: 6A63h, FB84:3223h)
; Bygger NDOS funktion 4Dh forespoergselspakke (server-discovery) i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_discover_req:
    MOV     BX, 0108                                         ; [3223: BB 08 01]
    MOV     BYTE [BX+06], 06                                 ; [3226: C6 47 06 06]
    MOV     AL, [var_lan_buffer_offset]                      ; [322A: A0 36 4B]
    XOR     AH, AH                                           ; [322D: 32 E4]
    MOV     WORD [BX+07], AX                                 ; [322F: 89 47 07]
    MOV     AL, [var_lan_command_code]                       ; [3232: A0 37 4B]
    MOV     AH, FF                                           ; [3235: B4 FF]
    MOV     WORD [BX+09], AX                                 ; [3237: 89 47 09]
    MOV     BYTE [BX+0B], 4D                                 ; [323A: C6 47 0B 4D]
    MOV     WORD [BX+0C], 0000                               ; [323E: C7 47 0C 00 00]
    MOV     BYTE [BX+0E], 00                                 ; [3243: C6 47 0E 00]
    MOV     CX, 0010                                         ; [3247: B9 10 00]
    RETN                                                     ; [324A: C3]

; ----------------------------------------------------------------------------
; ndos_build_logon_req (ROM: 6A8Bh, FB84:324Bh)
; Bygger CP/NET NDOS funktion 40h LOGON-pakke (20 bytes) i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_logon_req:
    MOV     BYTE [var_lan_last_error], 40                    ; [324B: C6 06 94 4B 40]
    MOV     BX, 0108                                         ; [3250: BB 08 01]
    MOV     BYTE [BX+06], 06                                 ; [3253: C6 47 06 06]
    MOV     AL, [var_lan_buffer_offset]                      ; [3257: A0 36 4B]
    XOR     AH, AH                                           ; [325A: 32 E4]
    MOV     WORD [BX+07], AX                                 ; [325C: 89 47 07]
    MOV     AL, [var_lan_command_code]                       ; [325F: A0 37 4B]
    MOV     AH, BYTE [var_lan_remote_port]                   ; [3262: 8A 26 96 4B]
    MOV     WORD [BX+09], AX                                 ; [3266: 89 47 09]
    MOV     BYTE [BX+0B], 40                                 ; [3269: C6 47 0B 40]
    MOV     WORD [BX+0C], 0014                               ; [326D: C7 47 0C 14 00]
    MOV     DI, 0116                                         ; [3272: BF 16 01]
    MOV     SI, 4B39                                         ; [3275: BE 39 4B]
    PUSH    DS                                               ; [3278: 1E]
    POP     ES                                               ; [3279: 07]
    MOV     CX, 0008                                         ; [327A: B9 08 00]
    REP MOVSB                                                ; [327D: F3 A4]
    MOV     AL, [var_lan_command_code]                       ; [327F: A0 37 4B]
    MOV     BYTE [DI], AL                                    ; [3282: 88 05]
    INC     DI                                               ; [3284: 47]
    MOV     WORD [DI], 0000                                  ; [3285: C7 05 00 00]
    INC     DI                                               ; [3289: 47]
    MOV     SI, 4B89                                         ; [328A: BE 89 4B]
    MOV     CX, 0008                                         ; [328D: B9 08 00]
    REP MOVSB                                                ; [3290: F3 A4]
    XOR     AL, AL                                           ; [3292: 32 C0]
    MOV     BYTE [DI], AL                                    ; [3294: 88 05]
    INC     DI                                               ; [3296: 47]
    MOV     AL, 02                                           ; [3297: B0 02]
    MOV     BYTE [DI], AL                                    ; [3299: 88 05]
    MOV     AL, FF                                           ; [329B: B0 FF]
    INC     DI                                               ; [329D: 47]
    MOV     BYTE [DI], AL                                    ; [329E: 88 05]
    MOV     CX, 0023                                         ; [32A0: B9 23 00]
    RETN                                                     ; [32A3: C3]

; ----------------------------------------------------------------------------
; ndos_build_logoff_req (ROM: 6AE4h, FB84:32A4h)
; Bygger CP/NET NDOS funktion 41h LOGOFF-pakke (9 bytes) i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_logoff_req:
    MOV     BYTE [var_lan_last_error], 41                    ; [32A4: C6 06 94 4B 41]
    MOV     BX, 0108                                         ; [32A9: BB 08 01]
    MOV     BYTE [BX+06], 06                                 ; [32AC: C6 47 06 06]
    MOV     AL, [var_lan_buffer_offset]                      ; [32B0: A0 36 4B]
    XOR     AH, AH                                           ; [32B3: 32 E4]
    MOV     WORD [BX+07], AX                                 ; [32B5: 89 47 07]
    MOV     AL, [var_lan_command_code]                       ; [32B8: A0 37 4B]
    MOV     AH, BYTE [var_lan_remote_port]                   ; [32BB: 8A 26 96 4B]
    MOV     WORD [BX+09], AX                                 ; [32BF: 89 47 09]
    MOV     BYTE [BX+0B], 41                                 ; [32C2: C6 47 0B 41]
    MOV     WORD [BX+0C], 0009                               ; [32C6: C7 47 0C 09 00]
    MOV     DI, 0116                                         ; [32CB: BF 16 01]
    MOV     SI, 4B39                                         ; [32CE: BE 39 4B]
    PUSH    DS                                               ; [32D1: 1E]
    POP     ES                                               ; [32D2: 07]
    MOV     CX, 0008                                         ; [32D3: B9 08 00]
    REP MOVSB                                                ; [32D6: F3 A4]
    MOV     AL, [var_lan_command_code]                       ; [32D8: A0 37 4B]
    MOV     BYTE [DI], AL                                    ; [32DB: 88 05]
    INC     DI                                               ; [32DD: 47]
    MOV     WORD [DI], 0000                                  ; [32DE: C7 05 00 00]
    MOV     CX, 0018                                         ; [32E2: B9 18 00]
    RETN                                                     ; [32E5: C3]

; ----------------------------------------------------------------------------
; ndos_build_multisector_req (ROM: 6B26h, FB84:32E6h)
; Bygger CP/NET NDOS funktion 2Ch Set Multi-Sector Count (8 sektorer = 1 KB) i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_multisector_req:
    MOV     BYTE [var_lan_last_error], 2C                    ; [32E6: C6 06 94 4B 2C]
    MOV     DI, 0108                                         ; [32EB: BF 08 01]
    MOV     BYTE [DI+06], 06                                 ; [32EE: C6 45 06 06]
    MOV     AL, [var_lan_buffer_offset]                      ; [32F2: A0 36 4B]
    XOR     AH, AH                                           ; [32F5: 32 E4]
    MOV     WORD [DI+07], AX                                 ; [32F7: 89 45 07]
    MOV     AL, [var_lan_command_code]                       ; [32FA: A0 37 4B]
    MOV     AH, BYTE [var_lan_remote_port]                   ; [32FD: 8A 26 96 4B]
    MOV     WORD [DI+09], AX                                 ; [3301: 89 45 09]
    MOV     BYTE [DI+0B], 2C                                 ; [3304: C6 45 0B 2C]
    MOV     WORD [DI+0C], 0001                               ; [3308: C7 45 0C 01 00]
    MOV     BYTE [DI+0E], 08                                 ; [330D: C6 45 0E 08]
    INC     DI                                               ; [3311: 47]
    MOV     BYTE [DI+0E], 08                                 ; [3312: C6 45 0E 08]
    MOV     CX, 0010                                         ; [3316: B9 10 00]
    RETN                                                     ; [3319: C3]

; ----------------------------------------------------------------------------
; ndos_build_bufsize_req (ROM: 6B5Ah, FB84:331Ah)
; Bygger CP/NET NDOS funktion 4Bh Set Buffer Size (042Eh bytes) i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_bufsize_req:
    MOV     BYTE [var_lan_last_error], 4B                    ; [331A: C6 06 94 4B 4B]
    MOV     DI, 0108                                         ; [331F: BF 08 01]
    MOV     BYTE [DI+06], 06                                 ; [3322: C6 45 06 06]
    MOV     AL, [var_lan_buffer_offset]                      ; [3326: A0 36 4B]
    XOR     AH, AH                                           ; [3329: 32 E4]
    MOV     WORD [DI+07], AX                                 ; [332B: 89 45 07]
    MOV     AL, [var_lan_command_code]                       ; [332E: A0 37 4B]
    MOV     AH, BYTE [var_lan_remote_port]                   ; [3331: 8A 26 96 4B]
    MOV     WORD [DI+09], AX                                 ; [3335: 89 45 09]
    MOV     BYTE [DI+0B], 4B                                 ; [3338: C6 45 0B 4B]
    MOV     WORD [DI+0C], 0001                               ; [333C: C7 45 0C 01 00]
    MOV     WORD [DI+0E], 042E                               ; [3341: C7 45 0E 2E 04]
    MOV     CX, 0010                                         ; [3346: B9 10 00]
    RETN                                                     ; [3349: C3]

; ----------------------------------------------------------------------------
; ndos_build_open_file_req (ROM: 6B8Ah, FB84:334Ah)
; Bygger CP/NET NDOS funktion 0Fh Open File pakke (36-byte FCB fra 4B51h) i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_open_file_req:
    MOV     BYTE [var_lan_last_error], 0F                    ; [334A: C6 06 94 4B 0F]
    MOV     DI, 0108                                         ; [334F: BF 08 01]
    MOV     BYTE [DI+06], 06                                 ; [3352: C6 45 06 06]
    MOV     AL, [var_lan_buffer_offset]                      ; [3356: A0 36 4B]
    XOR     AH, AH                                           ; [3359: 32 E4]
    MOV     WORD [DI+07], AX                                 ; [335B: 89 45 07]
    MOV     AL, [var_lan_command_code]                       ; [335E: A0 37 4B]
    MOV     AH, BYTE [var_lan_remote_port]                   ; [3361: 8A 26 96 4B]
    MOV     WORD [DI+09], AX                                 ; [3365: 89 45 09]
    MOV     BYTE [DI+0B], 0F                                 ; [3368: C6 45 0B 0F]
    MOV     WORD [DI+0C], 002C                               ; [336C: C7 45 0C 2C 00]
    MOV     BYTE [DI+0E], 00                                 ; [3371: C6 45 0E 00]
    ADD     DI, +0F                                          ; [3375: 83 C7 0F]
    MOV     SI, 4B51                                         ; [3378: BE 51 4B]
    OR      BYTE [SI+06], 80                                 ; [337B: 80 4C 06 80]
    MOV     AL, [var_lan_sub_command]                        ; [337F: A0 38 4B]
    CMP     BYTE [var_lan_timeout_counter], 00               ; [3382: 80 3E 78 4B 00]
    JZ      loc_338c                                         ; [3387: 74 03]
    MOV     AL, [var_lan_timeout_counter]                    ; [3389: A0 78 4B]
loc_338c:
    INC     AL                                               ; [338C: FE C0]
    MOV     BYTE [SI], AL                                    ; [338E: 88 04]
    PUSH    DS                                               ; [3390: 1E]
    POP     ES                                               ; [3391: 07]
    MOV     CX, 0024                                         ; [3392: B9 24 00]
    REP MOVSB                                                ; [3395: F3 A4]
    MOV     SI, 4B89                                         ; [3397: BE 89 4B]
    MOV     CX, 0008                                         ; [339A: B9 08 00]
    REP MOVSB                                                ; [339D: F3 A4]
    MOV     CX, 003B                                         ; [339F: B9 3B 00]
    RETN                                                     ; [33A2: C3]

; ----------------------------------------------------------------------------
; ndos_build_read_seq_req (ROM: 6BE3h, FB84:33A3h)
; Bygger CP/NET NDOS funktion 14h Read Sequential pakke i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_read_seq_req:
    MOV     BYTE [var_lan_last_error], 14                    ; [33A3: C6 06 94 4B 14]
    MOV     DI, 0108                                         ; [33A8: BF 08 01]
    MOV     BYTE [DI+06], 06                                 ; [33AB: C6 45 06 06]
    MOV     AL, [var_lan_buffer_offset]                      ; [33AF: A0 36 4B]
    XOR     AH, AH                                           ; [33B2: 32 E4]
    MOV     WORD [DI+07], AX                                 ; [33B4: 89 45 07]
    MOV     AL, [var_lan_command_code]                       ; [33B7: A0 37 4B]
    MOV     AH, BYTE [var_lan_remote_port]                   ; [33BA: 8A 26 96 4B]
    MOV     WORD [DI+09], AX                                 ; [33BE: 89 45 09]
    MOV     BYTE [DI+0B], 14                                 ; [33C1: C6 45 0B 14]
    MOV     WORD [DI+0C], 0024                               ; [33C5: C7 45 0C 24 00]
    MOV     BYTE [DI+0E], 00                                 ; [33CA: C6 45 0E 00]
    ADD     DI, +0F                                          ; [33CE: 83 C7 0F]
    PUSH    DS                                               ; [33D1: 1E]
    POP     ES                                               ; [33D2: 07]
    MOV     SI, 4B51                                         ; [33D3: BE 51 4B]
    MOV     CX, 0024                                         ; [33D6: B9 24 00]
    REP MOVSB                                                ; [33D9: F3 A4]
    MOV     CX, 0033                                         ; [33DB: B9 33 00]
    RETN                                                     ; [33DE: C3]

; ----------------------------------------------------------------------------
; ndos_build_close_file_req (ROM: 6C1Fh, FB84:33DFh)
; Bygger CP/NET NDOS funktion 10h Close File pakke i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_close_file_req:
    MOV     BYTE [var_lan_last_error], 10                    ; [33DF: C6 06 94 4B 10]
    MOV     DI, 0108                                         ; [33E4: BF 08 01]
    MOV     BYTE [DI+06], 06                                 ; [33E7: C6 45 06 06]
    MOV     AL, [var_lan_buffer_offset]                      ; [33EB: A0 36 4B]
    XOR     AH, AH                                           ; [33EE: 32 E4]
    MOV     WORD [DI+07], AX                                 ; [33F0: 89 45 07]
    MOV     AL, [var_lan_command_code]                       ; [33F3: A0 37 4B]
    MOV     AH, BYTE [var_lan_remote_port]                   ; [33F6: 8A 26 96 4B]
    MOV     WORD [DI+09], AX                                 ; [33FA: 89 45 09]
    MOV     BYTE [DI+0B], 10                                 ; [33FD: C6 45 0B 10]
    MOV     WORD [DI+0C], 002C                               ; [3401: C7 45 0C 2C 00]
    ADD     DI, +0F                                          ; [3406: 83 C7 0F]
    MOV     SI, 4B51                                         ; [3409: BE 51 4B]
    PUSH    DS                                               ; [340C: 1E]
    POP     ES                                               ; [340D: 07]
    MOV     CX, 0024                                         ; [340E: B9 24 00]
    REP MOVSB                                                ; [3411: F3 A4]
    MOV     CX, 003B                                         ; [3413: B9 3B 00]
    RETN                                                     ; [3416: C3]

; ----------------------------------------------------------------------------
; ndos_check_logon_reply (ROM: 6C57h, FB84:3417h)
; Tjekker CP/NET LOGON-svar (status=0 OK; ellers udskrives logon error 336Bh)
; ----------------------------------------------------------------------------
ndos_check_logon_reply:
    CMP     BYTE [ES:DI+0E], 00                              ; [3417: 26 80 7D 0E 00]
    JNZ     loc_3421                                         ; [341C: 75 03]
    XOR     AL, AL                                           ; [341E: 32 C0]
    RETN                                                     ; [3420: C3]

loc_3421:
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [3421: B8 00 30]
    CALL    set_cursor_pos                                   ; [3424: E8 52 CE]
    MOV     AX, str_network_boot_errors                     ; [3427: B8 6B 33]
    MOV     CX, FFFF                                         ; [342A: B9 FF FF]
    CALL    print_string_es_ax                               ; [342D: E8 7C CF]
    MOV     AL, 01                                           ; [3430: B0 01]
    RETN                                                     ; [3432: C3]

; ----------------------------------------------------------------------------
; ndos_check_logoff_reply_nop (ROM: 6C73h, FB84:3433h)
; Tom svarhandler for CP/NET LOGOFF (RETN)
; ----------------------------------------------------------------------------
ndos_check_logoff_reply_nop:
    RETN                                                     ; [3433: C3]

; ----------------------------------------------------------------------------
; ndos_check_multisector_reply (ROM: 6C74h, FB84:3434h)
; Tjekker CP/NET multisector-svar (status=0 OK; ellers udskrives fejl 3388h)
; ----------------------------------------------------------------------------
ndos_check_multisector_reply:
    CMP     BYTE [ES:DI+0E], 00                              ; [3434: 26 80 7D 0E 00]
    JNZ     loc_343e                                         ; [3439: 75 03]
    XOR     AL, AL                                           ; [343B: 32 C0]
    RETN                                                     ; [343D: C3]

loc_343e:
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [343E: B8 00 30]
    CALL    set_cursor_pos                                   ; [3441: E8 35 CE]
    MOV     AX, err_net_ndos_multisector                                         ; [3444: B8 88 33]
    MOV     CX, FFFF                                         ; [3447: B9 FF FF]
    CALL    print_string_es_ax                               ; [344A: E8 5F CF]
    MOV     AL, 01                                           ; [344D: B0 01]
    RETN                                                     ; [344F: C3]

; ----------------------------------------------------------------------------
; ndos_check_bufsize_reply (ROM: 6C90h, FB84:3450h)
; Tjekker CP/NET bufsize-svar (status=0 OK; ellers udskrives fejl 34B1h)
; ----------------------------------------------------------------------------
ndos_check_bufsize_reply:
    CMP     BYTE [ES:DI+0E], 00                              ; [3450: 26 80 7D 0E 00]
    JNZ     loc_345a                                         ; [3455: 75 03]
    XOR     AL, AL                                           ; [3457: 32 C0]
    RETN                                                     ; [3459: C3]

loc_345a:
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [345A: B8 00 30]
    CALL    set_cursor_pos                                   ; [345D: E8 19 CE]
    MOV     AX, err_net_ndos_bufsize                                         ; [3460: B8 B1 34]
    MOV     CX, FFFF                                         ; [3463: B9 FF FF]
    CALL    print_string_es_ax                               ; [3466: E8 43 CF]
    MOV     AL, 01                                           ; [3469: B0 01]
    RETN                                                     ; [346B: C3]

; ----------------------------------------------------------------------------
; ndos_handle_open_file_reply (ROM: 6CACh, FB84:346Ch)
; Behandler CP/NET Open File svar og kopierer 36-byte FCB tilbage til 4B51h
; ----------------------------------------------------------------------------
ndos_handle_open_file_reply:
    CMP     BYTE [ES:DI+0E], 00                              ; [346C: 26 80 7D 0E 00]
    JNZ     loc_348b                                         ; [3471: 75 18]
    PUSH    ES                                               ; [3473: 06]
    PUSH    DS                                               ; [3474: 1E]
    POP     ES                                               ; [3475: 07]
    POP     DS                                               ; [3476: 1F]
    MOV     SI, DI                                           ; [3477: 8B F7]
    ADD     SI, +0F                                          ; [3479: 83 C6 0F]
    MOV     DI, 4B51                                         ; [347C: BF 51 4B]
    MOV     CX, 0024                                         ; [347F: B9 24 00]
    REP MOVSB                                                ; [3482: F3 A4]
    PUSH    ES                                               ; [3484: 06]
    PUSH    DS                                               ; [3485: 1E]
    POP     ES                                               ; [3486: 07]
    POP     DS                                               ; [3487: 1F]
    XOR     AL, AL                                           ; [3488: 32 C0]
    RETN                                                     ; [348A: C3]

loc_348b:
    CMP     BYTE [var_lan_timeout_counter], 00               ; [348B: 80 3E 78 4B 00]
    JNZ     loc_34a8                                         ; [3490: 75 16]
    CMP     BYTE [var_lan_rx_ready_flag], 01                 ; [3492: 80 3E 9F 4B 01]
    JZ      loc_34a8                                         ; [3497: 74 0F]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [3499: B8 00 30]
    CALL    set_cursor_pos                                   ; [349C: E8 DA CD]
    MOV     AX, err_net_openfile                                         ; [349F: B8 B1 33]
    MOV     CX, FFFF                                         ; [34A2: B9 FF FF]
    CALL    print_string_es_ax                               ; [34A5: E8 04 CF]
loc_34a8:
    MOV     AL, 01                                           ; [34A8: B0 01]
    RETN                                                     ; [34AA: C3]

; ----------------------------------------------------------------------------
; ndos_handle_read_seq_reply (ROM: 6CEBh, FB84:34ABh)
; Behandler CP/NET Read Sequential datablok (kopierer 1 KB payload, haandterer EOF og OS-header)
; ----------------------------------------------------------------------------
ndos_handle_read_seq_reply:
    CMP     BYTE [ES:DI+0E], 02                              ; [34AB: 26 80 7D 0E 02]
    JGE     loc_352c                                         ; [34B0: 7D 7A]
    CMP     BYTE [ES:DI+0E], 01                              ; [34B2: 26 80 7D 0E 01]
    JNZ     loc_34be                                         ; [34B7: 75 05]
    MOV     BYTE [var_lan_multicast_flag], 01                ; [34B9: C6 06 50 4B 01]
loc_34be:
    CMP     BYTE [var_lan_link_status], FF                   ; [34BE: 80 3E 93 4B FF]
    JNZ     loc_34e0                                         ; [34C3: 75 1B]
    PUSH    DS                                               ; [34C5: 1E]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [34C6: B8 00 36]
    MOV     DS, AX                                           ; [34C9: 8E D8]
    CMP     BYTE [var_lan_rx_ready_flag], 01                 ; [34CB: 80 3E 9F 4B 01]
    POP     DS                                               ; [34D0: 1F]
    JZ      loc_34e0                                         ; [34D1: 74 0D]
    CALL    ndos_parse_os_load_header                                         ; [34D3: E8 0E FD]
    MOV     BYTE [var_lan_link_status], 00                   ; [34D6: C6 06 93 4B 00]
    JNC     loc_34e0                                         ; [34DB: 73 03]
    JMPN    loc_3529                                         ; [34DD: E9 49 00]

loc_34e0:
    PUSH    ES                                               ; [34E0: 06]
    POP     DS                                               ; [34E1: 1F]
    MOV     SI, DI                                           ; [34E2: 8B F7]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [34E4: B8 00 36]
    MOV     ES, AX                                           ; [34E7: 8E C0]
    ADD     SI, +0F                                          ; [34E9: 83 C6 0F]
    MOV     DI, 4B51                                         ; [34EC: BF 51 4B]
    MOV     CX, 0012                                         ; [34EF: B9 12 00]
    REP MOVSW                                                ; [34F2: F3 A5]
    PUSHA                                                    ; [34F4: 60]
    MOV     DI, WORD [ES:var_lan_rx_buffer_ptr]              ; [34F5: 26 8B 3E 81 4B]
    MOV     ES, WORD [ES:var_lan_tx_buffer_ptr]              ; [34FA: 26 8E 06 7F 4B]
    MOV     CX, 0200                                         ; [34FF: B9 00 02]
    REP MOVSW                                                ; [3502: F3 A5]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [3504: B8 00 36]
    MOV     DS, AX                                           ; [3507: 8E D8]
    CMP     WORD [var_lan_rx_buffer_ptr], FC00               ; [3509: 81 3E 81 4B 00 FC]
    JZ      loc_3519                                         ; [350F: 74 08]
    ADD     WORD [var_lan_rx_buffer_ptr], 0400               ; [3511: 81 06 81 4B 00 04]
    JMPS    loc_3525                                         ; [3517: EB 0C]

loc_3519:
    ADD     WORD [var_lan_tx_buffer_ptr], 1000               ; [3519: 81 06 7F 4B 00 10]
    MOV     WORD [var_lan_rx_buffer_ptr], 0000               ; [351F: C7 06 81 4B 00 00]
loc_3525:
    POPA                                                     ; [3525: 61]
    XOR     AL, AL                                           ; [3526: 32 C0]
    RETN                                                     ; [3528: C3]

loc_3529:
    MOV     AL, 01                                           ; [3529: B0 01]
    RETN                                                     ; [352B: C3]

loc_352c:
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [352C: B8 00 30]
    CALL    set_cursor_pos                                   ; [352F: E8 47 CD]
    MOV     AX, err_net_readfile                                         ; [3532: B8 D0 33]
    MOV     CX, FFFF                                         ; [3535: B9 FF FF]
    CALL    print_string_es_ax                               ; [3538: E8 71 CE]
    MOV     AL, 01                                           ; [353B: B0 01]
    RETN                                                     ; [353D: C3]

; ----------------------------------------------------------------------------
; ndos_check_close_file_reply (ROM: 6D7Eh, FB84:353Eh)
; Tjekker CP/NET Close File svar (status=0 OK; ellers udskrives closefile error 33EFh)
; ----------------------------------------------------------------------------
ndos_check_close_file_reply:
    CMP     BYTE [ES:DI+0E], 00                              ; [353E: 26 80 7D 0E 00]
    JNZ     loc_3548                                         ; [3543: 75 03]
    XOR     AL, AL                                           ; [3545: 32 C0]
    RETN                                                     ; [3547: C3]

loc_3548:
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [3548: B8 00 30]
    CALL    set_cursor_pos                                   ; [354B: E8 2B CD]
    MOV     AX, err_net_closefile                                         ; [354E: B8 EF 33]
    MOV     CX, FFFF                                         ; [3551: B9 FF FF]
    CALL    print_string_es_ax                               ; [3554: E8 55 CE]
    MOV     AL, 01                                           ; [3557: B0 01]
    RETN                                                     ; [3559: C3]

isr_net_packet_received:
    PUSHA                                                    ; [355A: 60]
    PUSH    DS                                               ; [355B: 1E]
    PUSH    ES                                               ; [355C: 06]
    PUSHF                                                    ; [355D: 9C]
    MOV     BP, SP                                           ; [355E: 8B EC]
    MOV     AL, 0D                                           ; [3560: B0 0D]
    CALL    conout_char                                      ; [3562: E8 33 CD]
    MOV     AL, 0A                                           ; [3565: B0 0A]
    CALL    conout_char                                      ; [3567: E8 2E CD]
    MOV     CX, 000D                                         ; [356A: B9 0D 00]
loc_356d:
    PUSH    CX                                               ; [356D: 51]
    MOV     AX, WORD [BP+00]                                 ; [356E: 8B 46 00]
    CALL    conout_hex_word                                  ; [3571: E8 D1 CD]
    MOV     AL, 20                                           ; [3574: B0 20]
    CALL    conout_char                                      ; [3576: E8 1F CD]
    ADD     BP, +02                                          ; [3579: 83 C5 02]
    POP     CX                                               ; [357C: 59]
    LOOP    loc_356d                                         ; [357D: E2 EE]
    POPF                                                     ; [357F: 9D]
    POP     ES                                               ; [3580: 07]
    POP     DS                                               ; [3581: 1F]
    POPA                                                     ; [3582: 61]
    RETF                                                     ; [3583: CB]

loc_3584:
    CLD                                                      ; [3584: FC]
    MOV     AX, [CS:rom_segment_base]                        ; [3585: 2E A1 00 00]
    MOV     DS, AX                                           ; [3589: 8E D8]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [358B: B8 00 36]
    MOV     ES, AX                                           ; [358E: 8E C0]
    MOV     SI, boot_select_data                                         ; [3590: BE 2B 33]
    MOV     DI, 4B83                                         ; [3593: BF 83 4B]
    MOV     CX, 001C                                         ; [3596: B9 1C 00]
    REP MOVSB                                                ; [3599: F3 A4]
    PUSH    DS                                               ; [359B: 1E]
    PUSH    ES                                               ; [359C: 06]
    POP     DS                                               ; [359D: 1F]
    POP     ES                                               ; [359E: 07]
    MOV     BYTE [var_lan_last_ack], 00                      ; [359F: C6 06 43 4B 00]
    MOV     BYTE [var_lan_tx_timeout], 05                    ; [35A4: C6 06 34 4B 05]
    CALL    lan_load_nvram_params                                         ; [35A9: E8 6F F9]
    CALL    ndos_prepare_kdef_sys_fcb                                         ; [35AC: E8 CF 01]
    MOV     AL, [var_lan_buffer_offset]                      ; [35AF: A0 36 4B]
    CMP     AL, BYTE [var_lan_command_code]                  ; [35B2: 3A 06 37 4B]
    JNZ     loc_35ca                                         ; [35B6: 75 12]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [35B8: B8 00 30]
    CALL    set_cursor_pos                                   ; [35BB: E8 BB CC]
    MOV     AX, err_net_node_conflict                                         ; [35BE: B8 36 34]
    MOV     CX, FFFF                                         ; [35C1: B9 FF FF]
    CALL    print_string_es_ax                               ; [35C4: E8 E5 CD]
    JMPN    loc_374e                                         ; [35C7: E9 84 01]

loc_35ca:
    MOV     AX, 056A                                         ; [35CA: B8 6A 05]
    MOV     [var_lan_station_id], AX                         ; [35CD: A3 1E 4B]
    MOV     [var_lan_client_ip_lo], AX                       ; [35D0: A3 21 4B]
    MOV     AX, 06CA                                         ; [35D3: B8 CA 06]
    MOV     [var_lan_client_ip_hi], AX                       ; [35D6: A3 23 4B]
    CALL    lan_init_82586_tx_cb                                         ; [35D9: E8 23 F5]
    MOV     BYTE [var_lan_server_id], 00                     ; [35DC: C6 06 20 4B 00]
    CALL    lan_setup_82586_full                                         ; [35E1: E8 D0 F6]
    OR      AL, AL                                           ; [35E4: 0A C0]
    JZ      loc_35eb                                         ; [35E6: 74 03]
    JMPN    loc_374e                                         ; [35E8: E9 63 01]

loc_35eb:
    MOV     AX, 0010                                         ; [35EB: B8 10 00]
    CALL    lan_scb_exec_cmd                                         ; [35EE: E8 02 F3]
    MOV     BYTE [var_lan_rx_packets], 00                    ; [35F1: C6 06 46 4B 00]
    PUSH    ES                                               ; [35F6: 06]
    MOV     AX, [CS:ram_segment_base]                        ; [35F7: 2E A1 02 00]
    MOV     ES, AX                                           ; [35FB: 8E C0]
    MOV     WORD [ES:var_timer0_tick_count], 0000 ; Timer 0 tick counter (incremented by timer ISR) ; [35FD: 26 C7 06 35 01 00 00]
    POP     ES                                               ; [3604: 07]
loc_3605:
    DEC     BYTE [var_lan_tx_timeout]                        ; [3605: FE 0E 34 4B]
    JZ      loc_3633                                         ; [3609: 74 28]
    CALL    lan_send_broadcast_hello                                         ; [360B: E8 83 F9]
    MOV     AL, 01                                           ; [360E: B0 01]
    MOV     [var_lan_protocol_type], AL                      ; [3610: A2 35 4B]
    PUSH    ES                                               ; [3613: 06]
    MOV     AX, [CS:ram_segment_base]                        ; [3614: 2E A1 02 00]
    MOV     ES, AX                                           ; [3618: 8E C0]
    MOV     AX, [ES:var_timer0_tick_count] ; Timer 0 tick counter (incremented by timer ISR) ; [361A: 26 A1 35 01]
    POP     ES                                               ; [361E: 07]
    MOV     WORD [var_lan_packet_len], 0014                  ; [361F: C7 06 2B 4B 14 00]
    ADD     WORD [var_lan_packet_len], AX                    ; [3625: 01 06 2B 4B]
    CALL    lan_rx_poll_and_dispatch                                         ; [3629: E8 13 F3]
    OR      AL, AL                                           ; [362C: 0A C0]
    JNZ     loc_3605                                         ; [362E: 75 D5]
    JMPN    loc_3645                                         ; [3630: E9 12 00]

loc_3633:
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [3633: B8 00 30]
    CALL    set_cursor_pos                                   ; [3636: E8 40 CC]
    MOV     AX, err_net_no_connection                                         ; [3639: B8 5F 34]
    MOV     CX, FFFF                                         ; [363C: B9 FF FF]
    CALL    print_string_es_ax                               ; [363F: E8 6A CD]
    JMPN    loc_374e                                         ; [3642: E9 09 01]

loc_3645:
    MOV     BYTE [var_lan_local_port], FF                    ; [3645: C6 06 9D 4B FF]
    CALL    ndos_build_logon_req                                         ; [364A: E8 FE FB]
    CALL    lan_ndos_transact                                         ; [364D: E8 46 FA]
    OR      AL, AL                                           ; [3650: 0A C0]
    JZ      loc_3657                                         ; [3652: 74 03]
    JMPN    loc_374e                                         ; [3654: E9 F7 00]

loc_3657:
    CALL    ndos_check_logon_reply                                         ; [3657: E8 BD FD]
    OR      AL, AL                                           ; [365A: 0A C0]
    JZ      loc_3661                                         ; [365C: 74 03]
    JMPN    loc_374e                                         ; [365E: E9 ED 00]

loc_3661:
    CALL    ndos_build_open_file_req                                         ; [3661: E8 E6 FC]
    CALL    lan_ndos_transact                                         ; [3664: E8 2F FA]
    OR      AL, AL                                           ; [3667: 0A C0]
    JZ      loc_366e                                         ; [3669: 74 03]
    JMPN    loc_374e                                         ; [366B: E9 E0 00]

loc_366e:
    CALL    ndos_handle_open_file_reply                                         ; [366E: E8 FB FD]
    OR      AL, AL                                           ; [3671: 0A C0]
    JZ      loc_3684                                         ; [3673: 74 0F]
    CMP     BYTE [var_lan_timeout_counter], 00               ; [3675: 80 3E 78 4B 00]
    MOV     BYTE [var_lan_timeout_counter], 00               ; [367A: C6 06 78 4B 00]
    JNZ     loc_3661                                         ; [367F: 75 E0]
    JMPN    loc_374e                                         ; [3681: E9 CA 00]

loc_3684:
    CALL    ndos_build_bufsize_req                                         ; [3684: E8 93 FC]
    CALL    lan_ndos_transact                                         ; [3687: E8 0C FA]
    OR      AL, AL                                           ; [368A: 0A C0]
    JZ      loc_3691                                         ; [368C: 74 03]
    JMPN    loc_374e                                         ; [368E: E9 BD 00]

loc_3691:
    CALL    ndos_check_bufsize_reply                                         ; [3691: E8 BC FD]
    OR      AL, AL                                           ; [3694: 0A C0]
    JZ      loc_369b                                         ; [3696: 74 03]
    JMPN    loc_374e                                         ; [3698: E9 B3 00]

loc_369b:
    CALL    ndos_build_multisector_req                                         ; [369B: E8 48 FC]
    CALL    lan_ndos_transact                                         ; [369E: E8 F5 F9]
    OR      AL, AL                                           ; [36A1: 0A C0]
    JZ      loc_36a8                                         ; [36A3: 74 03]
    JMPN    loc_374e                                         ; [36A5: E9 A6 00]

loc_36a8:
    CALL    ndos_check_multisector_reply                                         ; [36A8: E8 89 FD]
    OR      AL, AL                                           ; [36AB: 0A C0]
    JZ      loc_36b2                                         ; [36AD: 74 03]
    JMPN    loc_374e                                         ; [36AF: E9 9C 00]

loc_36b2:
    MOV     BYTE [var_lan_multicast_flag], 00                ; [36B2: C6 06 50 4B 00]
    MOV     AX, 0300                                         ; [36B7: B8 00 03]
    CALL    set_cursor_pos                                   ; [36BA: E8 BC CB]
loc_36bd:
    MOV     AL, 2A                                           ; [36BD: B0 2A]
    CALL    conout_char                                      ; [36BF: E8 D6 CB]
    CMP     BYTE [var_lan_multicast_flag], 01                ; [36C2: 80 3E 50 4B 01]
    JZ      loc_36e0                                         ; [36C7: 74 17]
    CALL    ndos_build_read_seq_req                                         ; [36C9: E8 D7 FC]
    CALL    lan_ndos_transact                                         ; [36CC: E8 C7 F9]
    OR      AL, AL                                           ; [36CF: 0A C0]
    JZ      loc_36d6                                         ; [36D1: 74 03]
    JMPN    loc_374e                                         ; [36D3: E9 78 00]

loc_36d6:
    CALL    ndos_handle_read_seq_reply                                         ; [36D6: E8 D2 FD]
    OR      AL, AL                                           ; [36D9: 0A C0]
    JZ      loc_36bd                                         ; [36DB: 74 E0]
    JMPN    loc_374e                                         ; [36DD: E9 6E 00]

loc_36e0:
    CALL    ndos_build_close_file_req                                         ; [36E0: E8 FC FC]
    CALL    lan_ndos_transact                                         ; [36E3: E8 B0 F9]
    OR      AL, AL                                           ; [36E6: 0A C0]
    JZ      loc_36ed                                         ; [36E8: 74 03]
    JMPN    loc_374e                                         ; [36EA: E9 61 00]

loc_36ed:
    CALL    ndos_check_close_file_reply                                         ; [36ED: E8 4E FE]
    OR      AL, AL                                           ; [36F0: 0A C0]
    JZ      loc_36f7                                         ; [36F2: 74 03]
    JMPN    loc_374e                                         ; [36F4: E9 57 00]

loc_36f7:
    CALL    ndos_build_logoff_req                                         ; [36F7: E8 AA FB]
    CALL    lan_ndos_transact                                         ; [36FA: E8 99 F9]
    OR      AL, AL                                           ; [36FD: 0A C0]
    JZ      loc_3704                                         ; [36FF: 74 03]
    JMPN    loc_374e                                         ; [3701: E9 4A 00]

loc_3704:
    CALL    ndos_check_logoff_reply_nop                                         ; [3704: E8 2C FD]
    MOV     BX, 00E0                                         ; [3707: BB E0 00]
    MOV     WORD [BX], 0000                                  ; [370A: C7 07 00 00]
    MOV     WORD [BX+02], 0080                               ; [370E: C7 47 02 80 00]
    MOV     DX, io_lan_ca_pulse          ; Intel 82586 Ethernet Channel Attention / Trigger pulse ; [3713: BA 00 01]
    IN      AL, DX                                           ; [3716: EC]
    MOV     CX, 0064                                         ; [3717: B9 64 00]
    LOOP    $                            ; Busy-wait delay: 100 loops (600 CPU-cykler = 100.0 µs ved 6 MHz) ; [371A: E2 FE]
    PUSH    ES                                               ; [371C: 06]
    PUSH    DS                                               ; [371D: 1E]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [371E: B8 00 36]
    MOV     DS, AX                                           ; [3721: 8E D8]
    XOR     AX, AX                                           ; [3723: 33 C0]
    MOV     ES, AX                                           ; [3725: 8E C0]
    CMP     BYTE [var_lan_rx_ready_flag], 01                 ; [3727: 80 3E 9F 4B 01]
    JNZ     loc_3741                                         ; [372C: 75 13]
    MOV     BYTE [var_lan_rx_ready_flag], 00                 ; [372E: C6 06 9F 4B 00]
    MOV     AX, [var_lan_rx_buffer_ptr]                      ; [3733: A1 81 4B]
    MOV     [var_lan_transfer_len], AX                       ; [3736: A3 A2 4B]
    CALL    kdef_parse_and_apply_buffer                                         ; [3739: E8 D0 EA]
    POP     DS                                               ; [373C: 1F]
    POP     ES                                               ; [373D: 07]
    JMPN    loc_3584                                         ; [373E: E9 43 FE]

loc_3741:
    POP     DS                                               ; [3741: 1F]
    POP     ES                                               ; [3742: 07]
    PUSH    DS                                               ; [3743: 1E]
    POP     ES                                               ; [3744: 07]
    MOV     DS, WORD [var_lan_irq_vector]                    ; [3745: 8E 1E 7D 4B]
    JMPF    WORD [ES:var_lan_boot_entry]                     ; [3749: 26 FF 2E 79 4B]

loc_374e:
    MOV     BX, 00E0                                         ; [374E: BB E0 00]
    MOV     WORD [BX], 0000                                  ; [3751: C7 07 00 00]
    MOV     WORD [BX+02], 0080                               ; [3755: C7 47 02 80 00]
    MOV     DX, io_lan_ca_pulse          ; Intel 82586 Ethernet Channel Attention / Trigger pulse ; [375A: BA 00 01]
    IN      AL, DX                                           ; [375D: EC]
    MOV     CX, 0064                                         ; [375E: B9 64 00]
    LOOP    $                            ; Busy-wait delay: 100 loops (600 CPU-cykler = 100.0 µs ved 6 MHz) ; [3761: E2 FE]
    MOV     BYTE [var_boot_status], 00                       ; [3763: C6 06 14 00 00]
    CMP     BYTE [var_lan_rx_ready_flag], 01                 ; [3768: 80 3E 9F 4B 01]
    JNZ     loc_377a                                         ; [376D: 75 0B]
    MOV     BYTE [var_lan_rx_ready_flag], 00                 ; [376F: C6 06 9F 4B 00]
    CALL    fdc_motor_off                                    ; [3774: E8 96 05]
    JMPN    loc_3584                                         ; [3777: E9 0A FE]

loc_377a:
    CALL    fdc_release_bus                                  ; [377A: E8 A7 05]
    RETN                                                     ; [377D: C3]

; ----------------------------------------------------------------------------
; ndos_prepare_kdef_sys_fcb (ROM: 6FBEh, FB84:377Eh)
; Opsaetter FCB ved 4B52h med KDEF    SYS og bufferpointer 5517h til netvaerks-KDEF.SYS
; ----------------------------------------------------------------------------
ndos_prepare_kdef_sys_fcb:
    CMP     BYTE [var_lan_rx_ready_flag], 01                 ; [377E: 80 3E 9F 4B 01]
    JNZ     loc_37a2                                         ; [3783: 75 1D]
    MOV     DI, 4B52                                         ; [3785: BF 52 4B]
    MOV     CX, 0008                                         ; [3788: B9 08 00]
    MOV     BX, str_kdef_sys_filename                       ; [378B: BB 3F 2F]
loc_378e:
    MOV     AL, BYTE [ES:BX]                                 ; [378E: 26 8A 07]
    MOV     BYTE [DI], AL                                    ; [3791: 88 05]
    INC     DI                                               ; [3793: 47]
    INC     BX                                               ; [3794: 43]
    LOOP    loc_378e                                         ; [3795: E2 F7]
    MOV     AX, 5517                                         ; [3797: B8 17 55]
    MOV     [var_lan_rx_buffer_ptr], AX                      ; [379A: A3 81 4B]
    MOV     AX, DS                                           ; [379D: 8C D8]
    MOV     [var_lan_tx_buffer_ptr], AX                      ; [379F: A3 7F 4B]
loc_37a2:
    RETN                                                     ; [37A2: C3]

; ----------------------------------------------------------------------------
; fdc_boot_read_sector (ROM: 6FE3h, FB84:37A3h)
; ----------------------------------------------------------------------------
fdc_boot_read_sector:
    MOV     BX, 005F                                         ; [37A3: BB 5F 00]
    CMP     BYTE [ES:BX], FF                                 ; [37A6: 26 80 3F FF]
    JZ      loc_37bc                                         ; [37AA: 74 10]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [37AC: B8 00 30]
    CALL    set_cursor_pos                                   ; [37AF: E8 C7 CA]
    MOV     AX, str_hw_no_dpa                                         ; [37B2: B8 E3 25]
    MOV     CX, 0011                                         ; [37B5: B9 11 00]
    CALL    print_string_es_ax                               ; [37B8: E8 F1 CB]
    RETN                                                     ; [37BB: C3]

loc_37bc:
    MOV     DX, io_floppy_reserve_ack    ; Floppy Reserve / Acknowledge register ; [37BC: BA 8E 02]
    OUT     DX, AL                                           ; [37BF: EE]
loc_37c0:
    MOV     DX, io_floppy_reserve_ack    ; Floppy Reserve / Acknowledge register ; [37C0: BA 8E 02]
    MOV     AL, FF                       ; Floppy Reserve: Reserver diskettedrev-controller bus (FFh) ; [37C3: B0 FF]
    OUT     DX, AL                                           ; [37C5: EE]
    IN      AL, DX                                           ; [37C6: EC]
    TEST    AL, 80                                           ; [37C7: A8 80]
    JNZ     loc_37c0                                         ; [37C9: 75 F5]
    MOV     AX, 0007                                         ; [37CB: B8 07 00]
    CALL    nvram_read_byte_al                               ; [37CE: E8 E9 03]
    TEST    AL, 80                                           ; [37D1: A8 80]
    JNZ     loc_37fc                                         ; [37D3: 75 27]
    MOV     AL, [ES:var_floppy_target_drive]                 ; [37D5: 26 A0 63 00]
    CMP     AL, 02                                           ; [37D9: 3C 02]
    JZ      loc_37fc                                         ; [37DB: 74 1F]
    MOV     DX, io_floppy_ctrl           ; Floppy Control register (Motor 0/1, Drive sel, DDEN) ; [37DD: BA 88 02]
    MOV     AL, 47                       ; Floppy Control: Motor 0 ON, Drev B, DDEN, 2MHz ur (47h) ; [37E0: B0 47]
    OUT     DX, AL                                           ; [37E2: EE]
    MOV     DX, io_wd2797_status_cmd     ; WD2797 FDC Status / Command register ; [37E3: BA 80 02]
    IN      AL, DX                                           ; [37E6: EC]
    TEST    AL, 80                                           ; [37E7: A8 80]
    JNZ     loc_37f2                                         ; [37E9: 75 07]
    INC     BYTE [ES:var_floppy_target_drive]                ; [37EB: 26 FE 06 63 00]
    JMPS    loc_37fc                                         ; [37F0: EB 0A]

loc_37f2:
    CALL    fdc_wait_ready_timeout                           ; [37F2: E8 07 02]
    JC      loc_37fc                                         ; [37F5: 72 05]
    INC     BYTE [ES:var_floppy_target_drive]                ; [37F7: 26 FE 06 63 00]
loc_37fc:
    CALL    kdef_load_and_apply_from_fdc                                         ; [37FC: E8 07 EA]
    CALL    fdc_recalibrate_track0                           ; [37FF: E8 04 01]
    JC      loc_3852                                         ; [3802: 72 4E]
    CALL    fdc_check_status                                 ; [3804: E8 DA 04]
    JNC     loc_380c                                         ; [3807: 73 03]
    JMPN    loc_3862                                         ; [3809: E9 56 00]

loc_380c:
    MOV     AX, [var_boot_os_load_seg]                      ; [380C: A1 D9 00]
    MOV     BX, WORD [var_boot_os_load_size]                ; [380F: 8B 1E DB 00]
    CALL    fdc_compute_geometry                             ; [3813: E8 8C 03]
    MOV     BX, WORD [ES:var_floppy_buffer_ptr]              ; [3816: 26 8B 1E 6D 00]
    SUB     BX, WORD [ES:var_floppy_sector_num]              ; [381B: 26 2B 1E 6B 00]
    PUSH    BX                                               ; [3820: 53]
    MOV     AL, 9C                                           ; [3821: B0 9C]
    CALL    fdc_read_sector_dma                              ; [3823: E8 2F 02]
    POP     BX                                               ; [3826: 5B]
    JC      loc_3852                                         ; [3827: 72 29]
    ADD     WORD [var_dma0_byte_count], BX                   ; [3829: 01 1E 04 00]
    MOV     BYTE [var_fdc_req_sector], 01                      ; [382D: C6 06 02 00 01]
    MOV     BX, WORD [ES:var_floppy_buffer_ptr]              ; [3832: 26 8B 1E 6D 00]
    MOV     AL, 9E                                           ; [3837: B0 9E]
    CALL    fdc_read_sector_dma                              ; [3839: E8 19 02]
    JC      loc_3852                                         ; [383C: 72 14]
    MOV     BX, 001A                                         ; [383E: BB 1A 00]
    MOV     AX, [var_boot_os_entry_ip]                      ; [3841: A1 DD 00]
    MOV     WORD [BX], AX                                    ; [3844: 89 07]
    MOV     AX, [var_boot_os_load_seg]                      ; [3846: A1 D9 00]
    MOV     WORD [BX+02], AX                                 ; [3849: 89 47 02]
    MOV     BYTE [var_boot_status], FF                       ; [384C: C6 06 14 00 FF]
    RETN                                                     ; [3851: C3]

loc_3852:
    PUSH    DS                                               ; [3852: 1E]
    XOR     DX, DX                                           ; [3853: 33 D2]
    MOV     DS, DX                                           ; [3855: 8E DA]
    CALL    fdc_decode_status_error                                         ; [3857: E8 83 E7]
    POP     DS                                               ; [385A: 1F]
    CALL    fdc_print_error_code                                         ; [385B: E8 17 00]
    CALL    fdc_deselect_and_release                                         ; [385E: E8 65 01]
    RETN                                                     ; [3861: C3]

loc_3862:
    MOV     AX, CURSOR_ROW48_COL01                                         ; [3862: B8 01 30]
    CALL    set_cursor_pos                                   ; [3865: E8 11 CA]
    MOV     AX, str_error_diskette_not_formatted            ; [3868: B8 BE 31]
    MOV     CX, 0016                                         ; [386B: B9 16 00]
    CALL    print_string_es_ax                               ; [386E: E8 3B CB]
    CALL    fdc_deselect_and_release                                         ; [3871: E8 52 01]
    RETN                                                     ; [3874: C3]

; ----------------------------------------------------------------------------
; fdc_print_error_code (ROM: 70B5h, FB84:3875h)
; Udskriver diskette-fejltekst og decimal fejlkode fra var_selftest_error_flags
; ----------------------------------------------------------------------------
fdc_print_error_code:
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [3875: B8 00 30]
    CALL    set_cursor_pos                                   ; [3878: E8 FE C9]
    MOV     AX, str_selftest_error_indicator                                         ; [387B: B8 BF 23]
    MOV     CX, 0007                                         ; [387E: B9 07 00]
    CALL    print_string_es_ax                               ; [3881: E8 28 CB]
    MOV     AL, [ES:var_selftest_error_flags] ; Selftest error flags buffer ; [3884: 26 A0 20 01]
    XOR     AH, AH                                           ; [3888: 32 E4]
    CALL    conout_dec_word                                         ; [388A: E8 FE CA]
    RETN                                                     ; [388D: C3]

loc_388e:
    MOV     AX, CURSOR_ROW48_COL01                                         ; [388E: B8 01 30]
    CALL    set_cursor_pos                                   ; [3891: E8 E5 C9]
    MOV     AX, str_error_non_existing_medium               ; [3894: B8 9C 31]
    MOV     CX, 0013                                         ; [3897: B9 13 00]
    CALL    print_string_es_ax                               ; [389A: E8 0F CB]
    RETN                                                     ; [389D: C3]

; ----------------------------------------------------------------------------
; validate_boot_device_char (ROM: 70DEh, FB84:389Eh)
; ----------------------------------------------------------------------------
validate_boot_device_char:
    AND     AL, DF                                           ; [389E: 24 DF]
    CMP     AL, 41                                           ; [38A0: 3C 41]
    JC      loc_38dc                                         ; [38A2: 72 38]
    CMP     AL, 44                                           ; [38A4: 3C 44]
    JA      loc_38ac                                         ; [38A6: 77 04]
    SUB     AL, 41                                           ; [38A8: 2C 41]
    CLC                                                      ; [38AA: F8]
    RETN                                                     ; [38AB: C3]

loc_38ac:
    CMP     AL, 4D                                           ; [38AC: 3C 4D]
    JNZ     loc_38b4                                         ; [38AE: 75 04]
    CLC                                                      ; [38B0: F8]
    MOV     AL, 05                                           ; [38B1: B0 05]
    RETN                                                     ; [38B3: C3]

loc_38b4:
    CMP     AL, 4E                                           ; [38B4: 3C 4E]
    JNZ     loc_38bc                                         ; [38B6: 75 04]
    CLC                                                      ; [38B8: F8]
    MOV     AL, 04                                           ; [38B9: B0 04]
    RETN                                                     ; [38BB: C3]

loc_38bc:
    CMP     AL, 4B                                           ; [38BC: 3C 4B]
    JNZ     loc_38c4                                         ; [38BE: 75 04]
    CLC                                                      ; [38C0: F8]
    MOV     AL, 06                                           ; [38C1: B0 06]
    RETN                                                     ; [38C3: C3]

loc_38c4:
    CMP     AL, 51                                           ; [38C4: 3C 51]
    JNZ     loc_38cc                                         ; [38C6: 75 04]
    CLC                                                      ; [38C8: F8]
    MOV     AL, 07                                           ; [38C9: B0 07]
    RETN                                                     ; [38CB: C3]

loc_38cc:
    CMP     AL, 4C                                           ; [38CC: 3C 4C]
    JNZ     loc_38d4                                         ; [38CE: 75 04]
    CLC                                                      ; [38D0: F8]
    MOV     AL, 08                                           ; [38D1: B0 08]
    RETN                                                     ; [38D3: C3]

loc_38d4:
    CMP     AL, 57                                           ; [38D4: 3C 57]
    JNZ     loc_38dc                                         ; [38D6: 75 04]
    CLC                                                      ; [38D8: F8]
    MOV     AL, 09                                           ; [38D9: B0 09]
    RETN                                                     ; [38DB: C3]

loc_38dc:
    STC                                                      ; [38DC: F9]
    RETN                                                     ; [38DD: C3]

; ----------------------------------------------------------------------------
; init_fdc_hardware (ROM: 711Eh, FB84:38DEh)
; ----------------------------------------------------------------------------
init_fdc_hardware:
    PUSH    AX                                               ; [38DE: 50]
    PUSH    SI                                               ; [38DF: 56]
    PUSH    CX                                               ; [38E0: 51]
    MOV     SI, 0015                                         ; [38E1: BE 15 00]
    PUSH    SI                                               ; [38E4: 56]
    MOV     CX, 0004                                         ; [38E5: B9 04 00]
loc_38e8:
    MOV     BYTE [SI], 00                                    ; [38E8: C6 04 00]
    INC     SI                                               ; [38EB: 46]
    LOOP    loc_38e8                                         ; [38EC: E2 FA]
    POP     SI                                               ; [38EE: 5E]
    MOV     AL, [ES:var_floppy_target_drive]                 ; [38EF: 26 A0 63 00]
    CMP     AL, 00                                           ; [38F3: 3C 00]
    JZ      loc_3902                                         ; [38F5: 74 0B]
    DEC     AL                                               ; [38F7: FE C8]
    MOV     BYTE [SI], 01                                    ; [38F9: C6 04 01]
    JZ      loc_3902                                         ; [38FC: 74 04]
    MOV     BYTE [SI+01], 01                                 ; [38FE: C6 44 01 01]
loc_3902:
    POP     CX                                               ; [3902: 59]
    POP     SI                                               ; [3903: 5E]
    POP     AX                                               ; [3904: 58]
    RETN                                                     ; [3905: C3]

; ----------------------------------------------------------------------------
; fdc_recalibrate_track0 (ROM: 7146h, FB84:3906h)
; ----------------------------------------------------------------------------
fdc_recalibrate_track0:
    MOV     BYTE [var_fdc_req_track], 00                      ; [3906: C6 06 00 00 00]
    MOV     BYTE [var_fdc_req_sector], 01                      ; [390B: C6 06 02 00 01]
    MOV     BYTE [var_fdc_req_head], 00                       ; [3910: C6 06 01 00 00]
    MOV     WORD [var_dma0_reg_dest_hi], FFC6                ; [3915: C7 06 07 00 C6 FF]
    MOV     WORD [var_dma0_reg_dest_lo], FFC4                ; [391B: C7 06 09 00 C4 FF]
    MOV     WORD [var_dma0_reg_src_hi], FFC2                 ; [3921: C7 06 0B 00 C2 FF]
    MOV     WORD [var_dma0_reg_src_lo], FFC0                 ; [3927: C7 06 0D 00 C0 FF]
    MOV     WORD [var_dma0_reg_count], FFC8                  ; [392D: C7 06 0F 00 C8 FF]
    MOV     WORD [var_dma0_reg_control], FFCA                ; [3933: C7 06 11 00 CA FF]
    MOV     AH, 04                                           ; [3939: B4 04]
    CALL    ppi_portc_set_bits_2_3                                         ; [393B: E8 57 02]
    MOV     DX, io_floppy_ctrl           ; Floppy Control register (Motor 0/1, Drive sel, DDEN) ; [393E: BA 88 02]
    MOV     AL, 42                       ; Floppy Control: Motor 0 ON, Drev A, Single Density FM (42h) ; [3941: B0 42]
    CMP     BYTE [var_boot_device_char], 00 ; Aktivt FDC drevindeks (0=Drive A) ; [3943: 80 3E 19 00 00]
    JZ      loc_394c                                         ; [3948: 74 02]
    MOV     AL, 45                       ; Floppy Control: Motor 0 ON, Drev A, Double Density MFM (45h) ; [394A: B0 45]
loc_394c:
    OUT     DX, AL                                           ; [394C: EE]
    MOV     CX, FFFF                                         ; [394D: B9 FF FF]
loc_3950:
    PUSH    CX                                               ; [3950: 51]
    MOV     CX, 000A                                         ; [3951: B9 0A 00]
    LOOP    $                            ; Busy-wait delay: 10 loops (60 CPU-cykler = 10.0 µs ved 6 MHz) ; [3954: E2 FE]
    POP     CX                                               ; [3956: 59]
    LOOP    loc_3950                                         ; [3957: E2 F7]
    MOV     DX, io_wd2797_status_cmd     ; WD2797 FDC Status / Command register ; [3959: BA 80 02]
    IN      AL, DX                                           ; [395C: EC]
    AND     AL, 80                                           ; [395D: 24 80]
    JZ      loc_397b                                         ; [395F: 74 1A]
    MOV     AX, CURSOR_ROW48_COL01                                         ; [3961: B8 01 30]
    CALL    set_cursor_pos                                   ; [3964: E8 12 C9]
    MOV     AX, str_error_insert_diskette                   ; [3967: B8 AF 31]
    MOV     CX, 000F                                         ; [396A: B9 0F 00]
    CALL    print_string_es_ax                               ; [396D: E8 3C CA]
    MOV     DX, io_wd2797_status_cmd     ; WD2797 FDC Status / Command register ; [3970: BA 80 02]
loc_3973:
    IN      AL, DX                                           ; [3973: EC]
    AND     AL, 80                                           ; [3974: 24 80]
    JNZ     loc_3973                                         ; [3976: 75 FB]
    CALL    fdc_motor_off                                    ; [3978: E8 92 03]
loc_397b:
    CALL    fdc_wait_ready_timeout                           ; [397B: E8 7E 00]
    JC      loc_39c0                                         ; [397E: 72 40]
    MOV     AX, DS                                           ; [3980: 8C D8]
    MOV     BX, 00B5                                         ; [3982: BB B5 00]
    CALL    fdc_compute_geometry                             ; [3985: E8 1A 02]
    MOV     BX, 0400                                         ; [3988: BB 00 04]
    MOV     AL, 8C                                           ; [398B: B0 8C]
    CALL    fdc_read_sector_dma                              ; [398D: E8 C5 00]
    JC      loc_39c0                                         ; [3990: 72 2E]
    CALL    fdc_parse_boot_dpb                                         ; [3992: E8 5F 01]
    MOV     AX, [var_boot_hdr_param_d4]                     ; [3995: A1 D4 00]
    SHR     AX, 1                                            ; [3998: D1 E8]
    MOV     [ES:var_floppy_last_seek], AX                    ; [399A: 26 A3 75 00]
    MOV     AX, [ES:var_floppy_buffer_ptr]                   ; [399E: 26 A1 6D 00]
    PUSH    AX                                               ; [39A2: 50]
    MOV     CX, 0002                                         ; [39A3: B9 02 00]
    MUL     CX                                               ; [39A6: F7 E1]
    XOR     DX, DX                                           ; [39A8: 33 D2]
    DIV     WORD [ES:var_floppy_sectors_per_trk]             ; [39AA: 26 F7 36 7A 00]
    MOV     [ES:var_floppy_gap_length], AX                   ; [39AF: 26 A3 7C 00]
    POP     AX                                               ; [39B3: 58]
    XOR     DX, DX                                           ; [39B4: 33 D2]
    DIV     WORD [ES:var_floppy_sectors_per_trk]             ; [39B6: 26 F7 36 7A 00]
    MOV     [ES:var_nvram_boot_default], AX                  ; [39BB: 26 A3 80 00]
    CLC                                                      ; [39BF: F8]
loc_39c0:
    MOV     BYTE [var_fdc_req_sector], 02                      ; [39C0: C6 06 02 00 02]
    RETN                                                     ; [39C5: C3]

; ----------------------------------------------------------------------------
; fdc_deselect_and_release (ROM: 7206h, FB84:39C6h)
; Deaktiverer floppy-drevvalg (40h til port 0288h) og frigiver FDC-bussen
; ----------------------------------------------------------------------------
fdc_deselect_and_release:
    MOV     DX, io_floppy_ctrl           ; Floppy Control register (Motor 0/1, Drive sel, DDEN) ; [39C6: BA 88 02]
    MOV     AL, 40                       ; Floppy Control: Sluk diskettemotorer (40h) ; [39C9: B0 40]
    OUT     DX, AL                                           ; [39CB: EE]
    PUSH    ES                                               ; [39CC: 06]
    PUSH    DS                                               ; [39CD: 1E]
    MOV     AX, LAN_BUFFER_SEGMENT                           ; [39CE: B8 00 36]
    MOV     DS, AX                                           ; [39D1: 8E D8]
    XOR     AX, AX                                           ; [39D3: 33 C0]
    MOV     ES, AX                                           ; [39D5: 8E C0]
    MOV     AL, [ES:var_boot_drive_preselect] ; Boot drive preselection buffer ('A', 'B', etc.) ; [39D7: 26 A0 67 00]
    CMP     AL, 41                                           ; [39DB: 3C 41]
    JZ      loc_39f9                                         ; [39DD: 74 1A]
    CMP     AL, 42                                           ; [39DF: 3C 42]
    JZ      loc_39f9                                         ; [39E1: 74 16]
    CMP     AL, 00                                           ; [39E3: 3C 00]
    JNZ     loc_39f5                                         ; [39E5: 75 0E]
    MOV     AH, 00                                           ; [39E7: B4 00]
    MOV     AL, 19                                           ; [39E9: B0 19]
    CALL    nvram_read_byte_al                               ; [39EB: E8 CC 01]
    CALL    validate_boot_device_char                        ; [39EE: E8 AD FE]
    AND     AL, 0E                                           ; [39F1: 24 0E]
    JZ      loc_39f9                                         ; [39F3: 74 04]
loc_39f5:
    MOV     DX, io_floppy_release        ; Floppy Release register ; [39F5: BA 90 02]
    OUT     DX, AL                                           ; [39F8: EE]
loc_39f9:
    POP     DS                                               ; [39F9: 1F]
    POP     ES                                               ; [39FA: 07]
    RETN                                                     ; [39FB: C3]

; ----------------------------------------------------------------------------
; fdc_wait_ready_timeout (ROM: 723Ch, FB84:39FCh)
; ----------------------------------------------------------------------------
fdc_wait_ready_timeout:
    MOV     CX, 0005                                         ; [39FC: B9 05 00]
loc_39ff:
    PUSH    DX                                               ; [39FF: 52]
    PUSH    CX                                               ; [3A00: 51]
    MOV     AL, 00                       ; WD2797 Kommando 00h: Restore (seek til spor 0, recalibrate) ; [3A01: B0 00]
    MOV     DX, io_wd2797_status_cmd     ; WD2797 FDC Status / Command register ; [3A03: BA 80 02]
    OUT     DX, AL                                           ; [3A06: EE]
    CALL    fdc_wait_cmd_done                                         ; [3A07: E8 87 00]
    POP     CX                                               ; [3A0A: 59]
    POP     DX                                               ; [3A0B: 5A]
    TEST    AL, 04                                           ; [3A0C: A8 04]
    JZ      loc_3a12                                         ; [3A0E: 74 02]
    CLC                                                      ; [3A10: F8]
    RETN                                                     ; [3A11: C3]

loc_3a12:
    PUSH    CX                                               ; [3A12: 51]
    MOV     CX, 0009                                         ; [3A13: B9 09 00]
    LOOP    $                            ; Busy-wait delay: 9 loops (54 CPU-cykler = 9.0 µs ved 6 MHz) ; [3A16: E2 FE]
    POP     CX                                               ; [3A18: 59]
    LOOP    loc_39ff                                         ; [3A19: E2 E4]
    STC                                                      ; [3A1B: F9]
    RETN                                                     ; [3A1C: C3]

; ----------------------------------------------------------------------------
; fdc_seek_to_track (ROM: 725Dh, FB84:3A1Dh)
; Sammenligner WD2797 track-reg mod var_fdc_req_track og udfoerer op til 5 seek-forsoeg
; ----------------------------------------------------------------------------
fdc_seek_to_track:
    MOV     CX, 0005                                         ; [3A1D: B9 05 00]
    PUSH    DX                                               ; [3A20: 52]
    MOV     DX, io_wd2797_track          ; WD2797 FDC Track register ; [3A21: BA 82 02]
    IN      AL, DX                                           ; [3A24: EC]
    CMP     AL, BYTE [var_fdc_req_track]                      ; [3A25: 3A 06 00 00]
    POP     DX                                               ; [3A29: 5A]
    JNZ     loc_3a2e                                         ; [3A2A: 75 02]
    CLC                                                      ; [3A2C: F8]
    RETN                                                     ; [3A2D: C3]

loc_3a2e:
    PUSH    DX                                               ; [3A2E: 52]
    PUSH    CX                                               ; [3A2F: 51]
    MOV     AL, [var_fdc_req_track]                           ; [3A30: A0 00 00]
    MOV     DX, io_wd2797_data           ; WD2797 FDC Data register ; [3A33: BA 86 02]
    OUT     DX, AL                                           ; [3A36: EE]
    MOV     AL, 1C                       ; WD2797 Kommando 1Ch: Seek med verify og 30ms step rate ; [3A37: B0 1C]
    MOV     DX, io_wd2797_status_cmd     ; WD2797 FDC Status / Command register ; [3A39: BA 80 02]
    OUT     DX, AL                                           ; [3A3C: EE]
    CALL    fdc_wait_cmd_done                                         ; [3A3D: E8 51 00]
    POP     CX                                               ; [3A40: 59]
    POP     DX                                               ; [3A41: 5A]
    TEST    AL, 99                                           ; [3A42: A8 99]
    JZ      loc_3a53                                         ; [3A44: 74 0D]
    PUSH    CX                                               ; [3A46: 51]
    PUSH    AX                                               ; [3A47: 50]
    CALL    fdc_wait_ready_timeout                           ; [3A48: E8 B1 FF]
    POP     AX                                               ; [3A4B: 58]
    POP     CX                                               ; [3A4C: 59]
    JC      loc_3a51                                         ; [3A4D: 72 02]
    LOOP    loc_3a2e                                         ; [3A4F: E2 DD]
loc_3a51:
    STC                                                      ; [3A51: F9]
    RETN                                                     ; [3A52: C3]

loc_3a53:
    CLC                                                      ; [3A53: F8]
    RETN                                                     ; [3A54: C3]

; ----------------------------------------------------------------------------
; fdc_read_sector_dma (ROM: 7295h, FB84:3A55h)
; ----------------------------------------------------------------------------
fdc_read_sector_dma:
    MOV     CX, 000A                                         ; [3A55: B9 0A 00]
    MOV     [var_dma0_channel_id], AL                        ; [3A58: A2 03 00]
loc_3a5b:
    PUSH    DX                                               ; [3A5B: 52]
    PUSH    CX                                               ; [3A5C: 51]
    MOV     AX, 0286                                         ; [3A5D: B8 86 02]
    MOV     CX, BX                                           ; [3A60: 8B CB]
    CALL    dma0_program_fdc_read                                         ; [3A62: E8 FE 00]
    MOV     DX, io_wd2797_sector         ; WD2797 FDC Sector register ; [3A65: BA 84 02]
    MOV     AL, [var_fdc_req_sector]                           ; [3A68: A0 02 00]
    OUT     DX, AL                                           ; [3A6B: EE]
    MOV     DX, io_wd2797_status_cmd     ; WD2797 FDC Status / Command register ; [3A6C: BA 80 02]
    MOV     AL, [var_dma0_channel_id]                        ; [3A6F: A0 03 00]
    OUT     DX, AL                                           ; [3A72: EE]
    CALL    fdc_wait_dma_transfer_done                                         ; [3A73: E8 4D 00]
    POP     CX                                               ; [3A76: 59]
    POP     DX                                               ; [3A77: 5A]
    TEST    AL, 10                                           ; [3A78: A8 10]
    JZ      loc_3a87                                         ; [3A7A: 74 0B]
    PUSH    AX                                               ; [3A7C: 50]
    MOV     DX, WORD [var_dma0_reg_count]                    ; [3A7D: 8B 16 0F 00]
    IN      AX, DX                                           ; [3A81: ED]
    OR      AX, AX                                           ; [3A82: 0B C0]
    POP     AX                                               ; [3A84: 58]
    JNZ     loc_3a8b                                         ; [3A85: 75 04]
loc_3a87:
    TEST    AL, 8F                                           ; [3A87: A8 8F]
    JZ      loc_3a8f                                         ; [3A89: 74 04]
loc_3a8b:
    LOOP    loc_3a5b                                         ; [3A8B: E2 CE]
    STC                                                      ; [3A8D: F9]
    RETN                                                     ; [3A8E: C3]

loc_3a8f:
    CLC                                                      ; [3A8F: F8]
    RETN                                                     ; [3A90: C3]

; ----------------------------------------------------------------------------
; fdc_wait_cmd_done (ROM: 72D1h, FB84:3A91h)
; Poller WD2797 BUSY-bit 0 med timeout; sender Force Interrupt (D8h) ved timeout
; ----------------------------------------------------------------------------
fdc_wait_cmd_done:
    PUSH    CX                                               ; [3A91: 51]
    PUSH    DX                                               ; [3A92: 52]
    MOV     DX, io_wd2797_status_cmd     ; WD2797 FDC Status / Command register ; [3A93: BA 80 02]
    MOV     CX, 000B                                         ; [3A96: B9 0B 00]
    LOOP    $                            ; Busy-wait delay: 11 loops (66 CPU-cykler = 11.0 µs ved 6 MHz) ; [3A99: E2 FE]
    MOV     CX, FFFF                                         ; [3A9B: B9 FF FF]
loc_3a9e:
    IN      AL, DX                                           ; [3A9E: EC]
    TEST    AL, 01                                           ; [3A9F: A8 01]
    JZ      loc_3ac0                                         ; [3AA1: 74 1D]
    LOOP    loc_3a9e                                         ; [3AA3: E2 F9]
    MOV     DX, io_wd2797_status_cmd     ; WD2797 FDC Status / Command register ; [3AA5: BA 80 02]
    MOV     AL, D8                       ; WD2797 Kommando D8h: Force Interrupt på Index puls ; [3AA8: B0 D8]
    OUT     DX, AL                                           ; [3AAA: EE]
    MOV     CX, 0009                                         ; [3AAB: B9 09 00]
    LOOP    $                            ; Busy-wait delay: 9 loops (54 CPU-cykler = 9.0 µs ved 6 MHz) ; [3AAE: E2 FE]
    IN      AL, DX                                           ; [3AB0: EC]
    PUSH    AX                                               ; [3AB1: 50]
    MOV     CX, 0009                                         ; [3AB2: B9 09 00]
    LOOP    $                            ; Busy-wait delay: 9 loops (54 CPU-cykler = 9.0 µs ved 6 MHz) ; [3AB5: E2 FE]
    MOV     AL, D0                       ; WD2797 Kommando D0h: Force Interrupt (afbryd igangværende kommando) ; [3AB7: B0 D0]
    OUT     DX, AL                                           ; [3AB9: EE]
    MOV     CX, 0009                                         ; [3ABA: B9 09 00]
    LOOP    $                            ; Busy-wait delay: 9 loops (54 CPU-cykler = 9.0 µs ved 6 MHz) ; [3ABD: E2 FE]
    POP     AX                                               ; [3ABF: 58]
loc_3ac0:
    POP     DX                                               ; [3AC0: 5A]
    POP     CX                                               ; [3AC1: 59]
    RETN                                                     ; [3AC2: C3]

; ----------------------------------------------------------------------------
; fdc_wait_dma_transfer_done (ROM: 7303h, FB84:3AC3h)
; Venter til WD2797 BUSY=0 eller 80186 DMA0 transfer-count naar 0
; ----------------------------------------------------------------------------
fdc_wait_dma_transfer_done:
    PUSH    CX                                               ; [3AC3: 51]
    PUSH    DX                                               ; [3AC4: 52]
    MOV     CX, 0009                                         ; [3AC5: B9 09 00]
    LOOP    $                            ; Busy-wait delay: 9 loops (54 CPU-cykler = 9.0 µs ved 6 MHz) ; [3AC8: E2 FE]
loc_3aca:
    MOV     DX, io_wd2797_status_cmd     ; WD2797 FDC Status / Command register ; [3ACA: BA 80 02]
    IN      AL, DX                                           ; [3ACD: EC]
    TEST    AL, 01                                           ; [3ACE: A8 01]
    JZ      loc_3af1                                         ; [3AD0: 74 1F]
    MOV     DX, WORD [var_dma0_reg_count]                    ; [3AD2: 8B 16 0F 00]
    IN      AX, DX                                           ; [3AD6: ED]
    CMP     AX, 0000                                         ; [3AD7: 3D 00 00]
    JNZ     loc_3aca                                         ; [3ADA: 75 EE]
    MOV     DX, io_wd2797_status_cmd     ; WD2797 FDC Status / Command register ; [3ADC: BA 80 02]
    MOV     AL, D8                       ; WD2797 Kommando D8h: Force Interrupt på Index puls ; [3ADF: B0 D8]
    OUT     DX, AL                                           ; [3AE1: EE]
    MOV     CX, 0009                                         ; [3AE2: B9 09 00]
    LOOP    $                            ; Busy-wait delay: 9 loops (54 CPU-cykler = 9.0 µs ved 6 MHz) ; [3AE5: E2 FE]
    MOV     AL, D0                       ; WD2797 Kommando D0h: Force Interrupt (afbryd igangværende kommando) ; [3AE7: B0 D0]
    OUT     DX, AL                                           ; [3AE9: EE]
    MOV     CX, 0009                                         ; [3AEA: B9 09 00]
    LOOP    $                            ; Busy-wait delay: 9 loops (54 CPU-cykler = 9.0 µs ved 6 MHz) ; [3AED: E2 FE]
    XOR     AX, AX                                           ; [3AEF: 33 C0]
loc_3af1:
    POP     DX                                               ; [3AF1: 5A]
    POP     CX                                               ; [3AF2: 59]
    RETN                                                     ; [3AF3: C3]

; ----------------------------------------------------------------------------
; fdc_parse_boot_dpb (ROM: 7334h, FB84:3AF4h)
; Beregner sektor-, spor-, blok- og directory-geometri fra bootsektorens DPB (3600:00C7h..00D6h)
; ----------------------------------------------------------------------------
fdc_parse_boot_dpb:
    MOV     AX, 0001                                         ; [3AF4: B8 01 00]
    MOV     CL, BYTE [var_boot_dpb_psh]                  ; [3AF7: 8A 0E D6 00]
    SHL     AX, CL                                           ; [3AFB: D3 E0]
    MOV     CX, 0080                                         ; [3AFD: B9 80 00]
    MUL     CX                                               ; [3B00: F7 E1]
    MOV     [ES:var_floppy_sector_num], AX                   ; [3B02: 26 A3 6B 00]
    MOV     CX, WORD [var_boot_dpb_spt]                   ; [3B06: 8B 0E C7 00]
    MOV     BYTE [ES:var_floppy_drive_type], CL              ; [3B0A: 26 88 0E 6A 00]
    MUL     CX                                               ; [3B0F: F7 E1]
    MOV     [ES:var_floppy_buffer_ptr], AX                   ; [3B11: 26 A3 6D 00]
    MOV     AX, 0001                                         ; [3B15: B8 01 00]
    MOV     CL, BYTE [var_boot_dpb_bsh]              ; [3B18: 8A 0E C9 00]
    SHL     AX, CL                                           ; [3B1C: D3 E0]
    MOV     CX, 0080                                         ; [3B1E: B9 80 00]
    MUL     CX                                               ; [3B21: F7 E1]
    MOV     [ES:var_floppy_sectors_per_trk], AX              ; [3B23: 26 A3 7A 00]
    MOV     AX, [var_boot_dpb_drm]                       ; [3B27: A1 CE 00]
    INC     AX                                               ; [3B2A: 40]
    MOV     [ES:var_floppy_head_num], AX                     ; [3B2B: 26 A3 6F 00]
    MOV     CX, 0020                                         ; [3B2F: B9 20 00]
    MUL     CX                                               ; [3B32: F7 E1]
    MOV     [ES:var_floppy_track_num], AX                    ; [3B34: 26 A3 73 00]
    MOV     DX, 0000                                         ; [3B38: BA 00 00]
    MOV     CX, WORD [ES:var_floppy_sector_num]              ; [3B3B: 26 8B 0E 6B 00]
    DIV     CX                                               ; [3B40: F7 F1]
    CMP     DX, +00                                          ; [3B42: 83 FA 00]
    JZ      loc_3b48                                         ; [3B45: 74 01]
    INC     AX                                               ; [3B47: 40]
loc_3b48:
    MOV     [ES:var_floppy_media_density], AX                ; [3B48: 26 A3 71 00]
    MOV     AL, [var_boot_dpb_off]                       ; [3B4C: A0 CB 00]
    MOV     [ES:var_floppy_bytes_per_sec], AL                ; [3B4F: 26 A2 79 00]
    MOV     AX, [ES:var_floppy_sectors_per_trk]              ; [3B53: 26 A1 7A 00]
    XOR     DX, DX                                           ; [3B57: 33 D2]
    DIV     WORD [ES:var_floppy_sector_num]                  ; [3B59: 26 F7 36 6B 00]
    MOV     [ES:var_floppy_data_length], AX                  ; [3B5E: 26 A3 7E 00]
    RETN                                                     ; [3B62: C3]

; ----------------------------------------------------------------------------
; dma0_program_fdc_read (ROM: 73A3h, FB84:3B63h)
; Programmerer 80186 DMA kanal 0 registre (3600:0004h..0011h) til FDC-sektorlaesning
; ----------------------------------------------------------------------------
dma0_program_fdc_read:
    PUSH    DX                                               ; [3B63: 52]
    PUSH    CX                                               ; [3B64: 51]
    PUSH    AX                                               ; [3B65: 50]
    MOV     DX, WORD [var_dma0_reg_dest_lo]                  ; [3B66: 8B 16 09 00]
    MOV     AX, [var_dma0_byte_count]                        ; [3B6A: A1 04 00]
    OUT     DX, AX                                           ; [3B6D: EF]
    MOV     DX, WORD [var_dma0_reg_dest_hi]                  ; [3B6E: 8B 16 07 00]
    XOR     AH, AH                                           ; [3B72: 32 E4]
    MOV     AL, [var_dma0_mode_flags]                        ; [3B74: A0 06 00]
    OUT     DX, AX                                           ; [3B77: EF]
    MOV     DX, WORD [var_dma0_reg_src_lo]                   ; [3B78: 8B 16 0D 00]
    POP     AX                                               ; [3B7C: 58]
    OUT     DX, AX                                           ; [3B7D: EF]
    XOR     AX, AX                                           ; [3B7E: 33 C0]
    MOV     DX, WORD [var_dma0_reg_src_hi]                   ; [3B80: 8B 16 0B 00]
    OUT     DX, AX                                           ; [3B84: EF]
    MOV     DX, WORD [var_dma0_reg_count]                    ; [3B85: 8B 16 0F 00]
    POP     AX                                               ; [3B89: 58]
    OUT     DX, AX                                           ; [3B8A: EF]
    MOV     DX, WORD [var_dma0_reg_control]                  ; [3B8B: 8B 16 11 00]
    MOV     AX, AE66                     ; 80186 DMA 0 kontrol: I/O-to-Memory, byte transfer, TC interrupt (AE66h) ; [3B8F: B8 66 AE]
    OUT     DX, AX                                           ; [3B92: EF]
    POP     DX                                               ; [3B93: 5A]
    RETN                                                     ; [3B94: C3]

; ----------------------------------------------------------------------------
; ppi_portc_set_bits_2_3 (ROM: 73D5h, FB84:3B95h)
; Opdaterer bit 2-3 i 8255 PPI Port C (0074h) med vaerdien i AH
; ----------------------------------------------------------------------------
ppi_portc_set_bits_2_3:
    PUSH    CX                                               ; [3B95: 51]
    MOV     CH, F3                                           ; [3B96: B5 F3]
    IN      AL, io_ppi_portc             ; 8255 PPI Port C (Kbd enable, Gfx mode, NVRAM bank) ; [3B98: E4 74]
    AND     AL, CH                                           ; [3B9A: 22 C5]
    OR      AL, AH                                           ; [3B9C: 0A C4]
    OUT     io_ppi_portc, AL             ; 8255 PPI Port C (Kbd enable, Gfx mode, NVRAM bank) ; [3B9E: E6 74]
    POP     CX                                               ; [3BA0: 59]
    RETN                                                     ; [3BA1: C3]

; ----------------------------------------------------------------------------
; fdc_compute_geometry (ROM: 73E2h, FB84:3BA2h)
; ----------------------------------------------------------------------------
fdc_compute_geometry:
    MOV     CL, 04                                           ; [3BA2: B1 04]
    ROL     AX, CL                                           ; [3BA4: D3 C0]
    MOV     CH, AL                                           ; [3BA6: 8A E8]
    AND     AL, F0                                           ; [3BA8: 24 F0]
    ADD     AX, BX                                           ; [3BAA: 03 C3]
    ADC     CH, 00                                           ; [3BAC: 80 D5 00]
    AND     CH, 0F                                           ; [3BAF: 80 E5 0F]
    MOV     [var_dma0_byte_count], AX                        ; [3BB2: A3 04 00]
    MOV     BYTE [var_dma0_mode_flags], CH                   ; [3BB5: 88 2E 06 00]
    RETN                                                     ; [3BB9: C3]

; ----------------------------------------------------------------------------
; nvram_read_byte_al (ROM: 73FAh, FB84:3BBAh)
; ----------------------------------------------------------------------------
nvram_read_byte_al:
    PUSH    DX                                               ; [3BBA: 52]
    PUSH    CX                                               ; [3BBB: 51]
    PUSH    AX                                               ; [3BBC: 50]
    CALL    nvram_select_bank_ah                                         ; [3BBD: E8 1E 00]
    MOV     DX, io_nvram_base            ; NVRAM start (128 bytes bank-switched, 80h-FFh) ; [3BC0: BA 80 00]
    POP     AX                                               ; [3BC3: 58]
    SHL     AL, 1                                            ; [3BC4: D0 E0]
    SHL     AL, 1                                            ; [3BC6: D0 E0]
    XOR     AH, AH                                           ; [3BC8: 32 E4]
    ADD     DX, AX                                           ; [3BCA: 03 D0]
    IN      AL, DX                                           ; [3BCC: EC]
    ADD     DX, +02                                          ; [3BCD: 83 C2 02]
    XCHG    AL, AH                                           ; [3BD0: 86 E0]
    IN      AL, DX                                           ; [3BD2: EC]
    MOV     CL, 04                                           ; [3BD3: B1 04]
    SHL     AH, CL                                           ; [3BD5: D2 E4]
    AND     AL, 0F                                           ; [3BD7: 24 0F]
    OR      AL, AH                                           ; [3BD9: 0A C4]
    POP     CX                                               ; [3BDB: 59]
    POP     DX                                               ; [3BDC: 5A]
    RETN                                                     ; [3BDD: C3]

; ----------------------------------------------------------------------------
; nvram_select_bank_ah (ROM: 741Eh, FB84:3BDEh)
; Vaelger NVRAM-bank 0..3 i bit 4-5 paa 8255 PPI Port C (0074h)
; ----------------------------------------------------------------------------
nvram_select_bank_ah:
    MOV     DX, io_ppi_portc             ; 8255 PPI Port C (Kbd enable, Gfx mode, NVRAM bank) ; [3BDE: BA 74 00]
    IN      AL, DX                                           ; [3BE1: EC]
    AND     AL, CF                                           ; [3BE2: 24 CF]
    MOV     CL, 04                                           ; [3BE4: B1 04]
    SHL     AH, CL                                           ; [3BE6: D2 E4]
    OR      AL, AH                                           ; [3BE8: 0A C4]
    OUT     DX, AL                                           ; [3BEA: EE]
    RETN                                                     ; [3BEB: C3]

; ----------------------------------------------------------------------------
; nvram_write_byte_al (ROM: 742Ch, FB84:3BECh)
; ----------------------------------------------------------------------------
nvram_write_byte_al:
    CLI                                                      ; [3BEC: FA]
    MOV     DX, io_pic_icw2_ocw          ; 8259A PIC ICW2/OCW (Base vector 20h) ; [3BED: BA 02 00]
    MOV     AL, FD                       ; 8259A OCW1: Maskér alle undtagen IR1 tastatur (FDh) ; [3BF0: B0 FD]
    OUT     DX, AL                                           ; [3BF2: EE]
    MOV     DX, io_i186_eoi              ; 80186 INTC End-Of-Interrupt (EOI) register ; [3BF3: BA 22 FF]
    MOV     AX, 8000                     ; 80186 EOI: Non-specific End-Of-Interrupt (8000h) ; [3BF6: B8 00 80]
    OUT     DX, AX                                           ; [3BF9: EF]
    STI                                                      ; [3BFA: FB]
    MOV     AX, 0202                                         ; [3BFB: B8 02 02]
    CALL    set_cursor_pos                                   ; [3BFE: E8 78 C6]
    MOV     CX, 0032                                         ; [3C01: B9 32 00]
    MOV     AL, 20                                           ; [3C04: B0 20]
loc_3c06:
    CALL    conout_char                                      ; [3C06: E8 8F C6]
    LOOP    loc_3c06                                         ; [3C09: E2 FB]
    MOV     AX, 0202                                         ; [3C0B: B8 02 02]
    CALL    set_cursor_pos                                   ; [3C0E: E8 68 C6]
    MOV     CX, FFFF                                         ; [3C11: B9 FF FF]
    MOV     AX, str_select_loadmedium                       ; [3C14: B8 E2 31]
    CALL    print_string_es_ax                               ; [3C17: E8 92 C7]
    CALL    conout_crlf                                         ; [3C1A: E8 9C 00]
    MOV     BX, 0015                                         ; [3C1D: BB 15 00]
    XOR     SI, SI                                           ; [3C20: 33 F6]
    MOV     CX, 0004                                         ; [3C22: B9 04 00]
loc_3c25:
    PUSH    CX                                               ; [3C25: 51]
    CMP     BYTE [BX], 00                                    ; [3C26: 80 3F 00]
    JZ      loc_3c2e                                         ; [3C29: 74 03]
    CALL    boot_print_media_option_si                                         ; [3C2B: E8 95 00]
loc_3c2e:
    POP     CX                                               ; [3C2E: 59]
    INC     BX                                               ; [3C2F: 43]
    INC     SI                                               ; [3C30: 46]
    LOOP    loc_3c25                                         ; [3C31: E2 F2]
    XOR     AX, AX                                           ; [3C33: 33 C0]
    MOV     ES, AX                                           ; [3C35: 8E C0]
    CMP     BYTE [ES:var_hw_net_present], FF             ; [3C37: 26 80 3E 5D 00 FF]
    JNZ     loc_3c4b                                         ; [3C3D: 75 0C]
    MOV     SI, 0004                                         ; [3C3F: BE 04 00]
    CALL    boot_print_media_option_si                                         ; [3C42: E8 7E 00]
    MOV     SI, 0006                                         ; [3C45: BE 06 00]
    CALL    boot_print_media_option_si                                         ; [3C48: E8 78 00]
loc_3c4b:
    CALL    rom_disk_validate_header                                         ; [3C4B: E8 C5 EB]
    JC      loc_3c56                                         ; [3C4E: 72 06]
    MOV     SI, 0004                                         ; [3C50: BE 04 00]
    CALL    boot_print_media_option_si                                         ; [3C53: E8 6D 00]
loc_3c56:
    MOV     SI, 0007                                         ; [3C56: BE 07 00]
    CALL    boot_print_media_option_si                                         ; [3C59: E8 67 00]
    MOV     SI, 0009                                         ; [3C5C: BE 09 00]
    CALL    boot_print_media_option_si                                         ; [3C5F: E8 61 00]
    MOV     AX, 1402                                         ; [3C62: B8 02 14]
    CALL    set_cursor_pos                                   ; [3C65: E8 11 C6]
    MOV     AX, str_boot_select_prompt                                         ; [3C68: B8 23 33]
    MOV     CX, 0008                                         ; [3C6B: B9 08 00]
    CALL    print_string_es_ax                               ; [3C6E: E8 3B C7]
    PUSH    AX                                               ; [3C71: 50]
loc_3c72:
    POP     AX                                               ; [3C72: 58]
    CALL    read_key_poll                                    ; [3C73: E8 5D C7]
    PUSH    AX                                               ; [3C76: 50]
    CMP     AL, 4E                                           ; [3C77: 3C 4E]
    JZ      loc_3ca8                                         ; [3C79: 74 2D]
    CMP     AL, 57                                           ; [3C7B: 3C 57]
    JZ      loc_3cb0                                         ; [3C7D: 74 31]
    CMP     AL, 4C                                           ; [3C7F: 3C 4C]
    JZ      loc_3cb0                                         ; [3C81: 74 2D]
    CMP     AL, 4B                                           ; [3C83: 3C 4B]
    JZ      loc_3cb0                                         ; [3C85: 74 29]
    CMP     AL, 4D                                           ; [3C87: 3C 4D]
    JZ      loc_3cb0                                         ; [3C89: 74 25]
    SUB     AL, 41                                           ; [3C8B: 2C 41]
    CMP     AL, 03                                           ; [3C8D: 3C 03]
    JG      loc_3c72                                         ; [3C8F: 7F E1]
    CMP     AL, 00                                           ; [3C91: 3C 00]
    JC      loc_3c72                                         ; [3C93: 72 DD]
    MOV     BX, 0015                                         ; [3C95: BB 15 00]
    XLAT                                                     ; [3C98: D7]
    CMP     AL, 00                                           ; [3C99: 3C 00]
    JZ      loc_3c72                                         ; [3C9B: 74 D5]
    POP     AX                                               ; [3C9D: 58]
    PUSH    AX                                               ; [3C9E: 50]
    CALL    conout_char                                      ; [3C9F: E8 F6 C5]
    POP     AX                                               ; [3CA2: 58]
    MOV     [ES:var_boot_drive_preselect], AL ; Boot drive preselection buffer ('A', 'B', etc.) ; [3CA3: 26 A2 67 00]
    RETN                                                     ; [3CA7: C3]

loc_3ca8:
    CMP     BYTE [ES:var_hw_net_present], FF             ; [3CA8: 26 80 3E 5D 00 FF]
    JNZ     loc_3c72                                         ; [3CAE: 75 C2]
loc_3cb0:
    CALL    conout_char                                      ; [3CB0: E8 E5 C5]
    POP     AX                                               ; [3CB3: 58]
    MOV     [ES:var_boot_drive_preselect], AL ; Boot drive preselection buffer ('A', 'B', etc.) ; [3CB4: 26 A2 67 00]
    RETN                                                     ; [3CB8: C3]

; ----------------------------------------------------------------------------
; conout_crlf (ROM: 74F9h, FB84:3CB9h)
; Udskriver CR+LF (31F5h) til konsollen via print_string_es_ax
; ----------------------------------------------------------------------------
conout_crlf:
    MOV     AX, str_crlf                                         ; [3CB9: B8 F5 31]
    MOV     CX, FFFF                                         ; [3CBC: B9 FF FF]
    CALL    print_string_es_ax                               ; [3CBF: E8 EA C6]
    RETN                                                     ; [3CC2: C3]

; ----------------------------------------------------------------------------
; boot_print_media_option_si (ROM: 7503h, FB84:3CC3h)
; Slaar boot-menupunkt SI op i boot_media_ptr_table (31F7h) og udskriver linje + CRLF
; ----------------------------------------------------------------------------
boot_print_media_option_si:
    PUSH    DS                                               ; [3CC3: 1E]
    PUSH    BX                                               ; [3CC4: 53]
    PUSH    AX                                               ; [3CC5: 50]
    PUSH    SI                                               ; [3CC6: 56]
    MOV     AX, ROM_DATA_SEGMENT                             ; [3CC7: B8 00 F8]
    MOV     DS, AX                                           ; [3CCA: 8E D8]
    SHL     SI, 1                                            ; [3CCC: D1 E6]
    MOV     BX, boot_media_ptr_table                        ; [3CCE: BB F7 31]
    MOV     CX, FFFF                                         ; [3CD1: B9 FF FF]
    MOV     AX, WORD [BX+SI]                                 ; [3CD4: 8B 00]
    CALL    print_string_es_ax                               ; [3CD6: E8 D3 C6]
    CALL    conout_crlf                                         ; [3CD9: E8 DD FF]
    POP     SI                                               ; [3CDC: 5E]
    POP     AX                                               ; [3CDD: 58]
    POP     BX                                               ; [3CDE: 5B]
    POP     DS                                               ; [3CDF: 1F]
    RETN                                                     ; [3CE0: C3]

; ----------------------------------------------------------------------------
; fdc_check_status (ROM: 7521h, FB84:3CE1h)
; ----------------------------------------------------------------------------
fdc_check_status:
    PUSH    AX                                               ; [3CE1: 50]
    PUSH    SI                                               ; [3CE2: 56]
    MOV     SI, 00B5                                         ; [3CE3: BE B5 00]
    CLD                                                      ; [3CE6: FC]
    LODSB                                                    ; [3CE7: AC]
    CMP     AL, 52                                           ; [3CE8: 3C 52]
    JNZ     loc_3d09                                         ; [3CEA: 75 1D]
    LODSB                                                    ; [3CEC: AC]
    CMP     AL, 43                                           ; [3CED: 3C 43]
    JNZ     loc_3d09                                         ; [3CEF: 75 18]
    LODSB                                                    ; [3CF1: AC]
    CMP     AL, 37                                           ; [3CF2: 3C 37]
    JNZ     loc_3d09                                         ; [3CF4: 75 13]
    LODSB                                                    ; [3CF6: AC]
    CMP     AL, 35                                           ; [3CF7: 3C 35]
    JNZ     loc_3d09                                         ; [3CF9: 75 0E]
    LODSB                                                    ; [3CFB: AC]
    CMP     AL, 39                                           ; [3CFC: 3C 39]
    JNZ     loc_3d09                                         ; [3CFE: 75 09]
    LODSB                                                    ; [3D00: AC]
    CMP     AL, 20                                           ; [3D01: 3C 20]
    JNZ     loc_3d09                                         ; [3D03: 75 04]
    POP     SI                                               ; [3D05: 5E]
    POP     AX                                               ; [3D06: 58]
    CLC                                                      ; [3D07: F8]
    RETN                                                     ; [3D08: C3]

loc_3d09:
    POP     SI                                               ; [3D09: 5E]
    POP     AX                                               ; [3D0A: 58]
    STC                                                      ; [3D0B: F9]
    RETN                                                     ; [3D0C: C3]

; ----------------------------------------------------------------------------
; fdc_motor_off (ROM: 754Dh, FB84:3D0Dh)
; ----------------------------------------------------------------------------
fdc_motor_off:
    PUSH    AX                                               ; [3D0D: 50]
    PUSH    CX                                               ; [3D0E: 51]
    MOV     AX, LAN_BUFFER_ALT_SEGMENT                       ; [3D0F: B8 00 30]
    CALL    set_cursor_pos                                   ; [3D12: E8 64 C5]
    MOV     CX, 0050                                         ; [3D15: B9 50 00]
loc_3d18:
    XOR     AX, AX                                           ; [3D18: 33 C0]
    MOV     AL, 20                                           ; [3D1A: B0 20]
    CALL    conout_char                                      ; [3D1C: E8 79 C5]
    LOOP    loc_3d18                                         ; [3D1F: E2 F7]
    POP     CX                                               ; [3D21: 59]
    POP     AX                                               ; [3D22: 58]
    RETN                                                     ; [3D23: C3]

; ----------------------------------------------------------------------------
; fdc_release_bus (ROM: 7564h, FB84:3D24h)
; ----------------------------------------------------------------------------
fdc_release_bus:
    PUSH    AX                                               ; [3D24: 50]
    PUSH    CX                                               ; [3D25: 51]
    MOV     AX, 0000                                         ; [3D26: B8 00 00]
    ADD     AX, 0100                                         ; [3D29: 05 00 01]
    CALL    set_cursor_pos                                   ; [3D2C: E8 4A C5]
    MOV     CX, 0780                                         ; [3D2F: B9 80 07]
    XOR     AX, AX                                           ; [3D32: 33 C0]
    MOV     AL, 20                                           ; [3D34: B0 20]
loc_3d36:
    CALL    conout_char                                      ; [3D36: E8 5F C5]
    LOOP    loc_3d36                                         ; [3D39: E2 FB]
    POP     CX                                               ; [3D3B: 59]
    POP     AX                                               ; [3D3C: 58]
    RETN                                                     ; [3D3D: C3]

; ----------------------------------------------------------------------------
; fdc_reserve_bus (ROM: 757Eh, FB84:3D3Eh)
; ----------------------------------------------------------------------------
fdc_reserve_bus:
    CMP     AL, 06                                           ; [3D3E: 3C 06]
    JNZ     loc_3d47                                         ; [3D40: 75 05]
    CMP     AL, 08                                           ; [3D42: 3C 08]
    JNZ     loc_3d47                                         ; [3D44: 75 01]
    RETN                                                     ; [3D46: C3]

loc_3d47:
    PUSH    DS                                               ; [3D47: 1E]
    PUSH    BX                                               ; [3D48: 53]
    PUSH    CX                                               ; [3D49: 51]
    PUSH    SI                                               ; [3D4A: 56]
    PUSH    AX                                               ; [3D4B: 50]
    MOV     AX, 0200                                         ; [3D4C: B8 00 02]
    CALL    set_cursor_pos                                   ; [3D4F: E8 27 C5]
    MOV     AX, str_wait_loadmedium                                         ; [3D52: B8 D4 31]
    MOV     CX, 000E                                         ; [3D55: B9 0E 00]
    CALL    print_string_es_ax                               ; [3D58: E8 51 C6]
    POP     SI                                               ; [3D5B: 5E]
    PUSH    SI                                               ; [3D5C: 56]
    MOV     AX, ROM_DATA_SEGMENT                             ; [3D5D: B8 00 F8]
    MOV     DS, AX                                           ; [3D60: 8E D8]
    MOV     BX, boot_media_ptr_table                        ; [3D62: BB F7 31]
    SHL     SI, 1                                            ; [3D65: D1 E6]
    MOV     AX, WORD [BX+SI]                                 ; [3D67: 8B 00]
    CMP     AX, 0000                                         ; [3D69: 3D 00 00]
    JZ      loc_3d77                                         ; [3D6C: 74 09]
    ADD     AX, 0003                                         ; [3D6E: 05 03 00]
    MOV     CX, FFFF                                         ; [3D71: B9 FF FF]
    CALL    print_string_es_ax                               ; [3D74: E8 35 C6]
loc_3d77:
    POP     AX                                               ; [3D77: 58]
    POP     SI                                               ; [3D78: 5E]
    POP     CX                                               ; [3D79: 59]
    POP     BX                                               ; [3D7A: 5B]
    POP     DS                                               ; [3D7B: 1F]
    RETN                                                     ; [3D7C: C3]

; ----------------------------------------------------------------------------
; nvram_load_64_bytes_to_buf (ROM: 75BDh, FB84:3D7Dh)
; Laeser 64 bytes fra NVRAM bank 0+1 til skyggebuffer ved 0000:648Dh
; ----------------------------------------------------------------------------
nvram_load_64_bytes_to_buf:
    MOV     CX, 0040                                         ; [3D7D: B9 40 00]
    MOV     BX, 648D                                         ; [3D80: BB 8D 64]
    XOR     AX, AX                                           ; [3D83: 33 C0]
loc_3d85:
    CMP     CX, +20                                          ; [3D85: 83 F9 20]
    JNZ     loc_3d8e                                         ; [3D88: 75 04]
    MOV     AH, 01                                           ; [3D8A: B4 01]
    XOR     AL, AL                                           ; [3D8C: 32 C0]
loc_3d8e:
    PUSHA                                                    ; [3D8E: 60]
    CALL    nvram_read_byte_al                               ; [3D8F: E8 28 FE]
    MOV     BYTE [BX], AL                                    ; [3D92: 88 07]
    POPA                                                     ; [3D94: 61]
    INC     BX                                               ; [3D95: 43]
    INC     AX                                               ; [3D96: 40]
    LOOP    loc_3d85                                         ; [3D97: E2 EC]
    RETN                                                     ; [3D99: C3]

; ----------------------------------------------------------------------------
; nvram_save_63_bytes_from_buf (ROM: 75DAh, FB84:3D9Ah)
; Skriver 63 bytes fra skyggebuffer ved 0000:648Eh tilbage til NVRAM bank 0+1
; ----------------------------------------------------------------------------
nvram_save_63_bytes_from_buf:
    MOV     CX, 003F                                         ; [3D9A: B9 3F 00]
    MOV     BX, 648E                                         ; [3D9D: BB 8E 64]
    XOR     AX, AX                                           ; [3DA0: 33 C0]
    INC     AL                                               ; [3DA2: FE C0]
loc_3da4:
    CMP     CX, +20                                          ; [3DA4: 83 F9 20]
    JNZ     loc_3dad                                         ; [3DA7: 75 04]
    MOV     AH, 01                                           ; [3DA9: B4 01]
    XOR     AL, AL                                           ; [3DAB: 32 C0]
loc_3dad:
    PUSHA                                                    ; [3DAD: 60]
    MOV     CL, BYTE [BX]                                    ; [3DAE: 8A 0F]
    CALL    boot_setup_memory_params                         ; [3DB0: E8 88 00]
    POPA                                                     ; [3DB3: 61]
    INC     BX                                               ; [3DB4: 43]
    INC     AL                                               ; [3DB5: FE C0]
    LOOP    loc_3da4                                         ; [3DB7: E2 EB]
    RETN                                                     ; [3DB9: C3]

; ----------------------------------------------------------------------------
; nvram_compute_checksum (ROM: 75FAh, FB84:3DBAh)
; Beregner 8-bit kontrolsum i BL over NVRAM bank 0..2
; ----------------------------------------------------------------------------
nvram_compute_checksum:
    PUSH    AX                                               ; [3DBA: 50]
    MOV     AX, 0000                                         ; [3DBB: B8 00 00]
    MOV     BL, 00                                           ; [3DBE: B3 00]
    MOV     BH, 03                                           ; [3DC0: B7 03]
    MOV     CX, 0020                                         ; [3DC2: B9 20 00]
loc_3dc5:
    PUSH    AX                                               ; [3DC5: 50]
    CALL    nvram_read_byte_al                               ; [3DC6: E8 F1 FD]
    ADD     BL, AL                                           ; [3DC9: 02 D8]
    POP     AX                                               ; [3DCB: 58]
    INC     AL                                               ; [3DCC: FE C0]
    LOOP    loc_3dc5                                         ; [3DCE: E2 F5]
    INC     AH                                               ; [3DD0: FE C4]
    XOR     AL, AL                                           ; [3DD2: 32 C0]
    MOV     CX, 0020                                         ; [3DD4: B9 20 00]
    DEC     BH                                               ; [3DD7: FE CF]
    JNZ     loc_3dc5                                         ; [3DD9: 75 EA]
    CMP     BL, AA                                           ; [3DDB: 80 FB AA]
    JZ      loc_3de3                                         ; [3DDE: 74 03]
    STC                                                      ; [3DE0: F9]
    POP     AX                                               ; [3DE1: 58]
    RETN                                                     ; [3DE2: C3]

loc_3de3:
    CLC                                                      ; [3DE3: F8]
    POP     AX                                               ; [3DE4: 58]
    RETN                                                     ; [3DE5: C3]

; ----------------------------------------------------------------------------
; nvram_load_factory_defaults (ROM: 7626h, FB84:3DE6h)
; Kopierer 63 standard-NVRAM bytes fra ROM (350Ch) til skyggebuffer ved 0000:648Eh
; ----------------------------------------------------------------------------
nvram_load_factory_defaults:
    MOV     CX, 003F                                         ; [3DE6: B9 3F 00]
    MOV     DX, 648E                                         ; [3DE9: BA 8E 64]
    MOV     BX, ndos_factory_defaults                                         ; [3DEC: BB 0C 35]
loc_3def:
    MOV     AX, WORD [ES:BX]                                 ; [3DEF: 26 8B 07]
    PUSH    BX                                               ; [3DF2: 53]
    MOV     BX, DX                                           ; [3DF3: 8B DA]
    MOV     WORD [BX], AX                                    ; [3DF5: 89 07]
    POP     BX                                               ; [3DF7: 5B]
    INC     DX                                               ; [3DF8: 42]
    INC     BX                                               ; [3DF9: 43]
    LOOP    loc_3def                                         ; [3DFA: E2 F3]
    RETN                                                     ; [3DFC: C3]

; ----------------------------------------------------------------------------
; nvram_clear_all_4_banks (ROM: 763Dh, FB84:3DFDh)
; Nulstiller samtlige 4 NVRAM-banker (4 x 64 bytes) og genvaelger bank 0
; ----------------------------------------------------------------------------
nvram_clear_all_4_banks:
    XOR     AH, AH                                           ; [3DFD: 32 E4]
    CALL    nvram_select_bank_ah                                         ; [3DFF: E8 DC FD]
    CALL    nvram_zero_current_bank                                         ; [3E02: E8 27 00]
    MOV     AH, 01                                           ; [3E05: B4 01]
    CALL    nvram_select_bank_ah                                         ; [3E07: E8 D4 FD]
    CALL    nvram_zero_current_bank                                         ; [3E0A: E8 1F 00]
    MOV     AH, 02                                           ; [3E0D: B4 02]
    CALL    nvram_select_bank_ah                                         ; [3E0F: E8 CC FD]
    CALL    nvram_zero_current_bank                                         ; [3E12: E8 17 00]
    MOV     AH, 03                                           ; [3E15: B4 03]
    CALL    nvram_select_bank_ah                                         ; [3E17: E8 C4 FD]
    CALL    nvram_zero_current_bank                                         ; [3E1A: E8 0F 00]
    XOR     AH, AH                                           ; [3E1D: 32 E4]
    CALL    nvram_select_bank_ah                                         ; [3E1F: E8 BC FD]
    MOV     DX, io_nvram_base            ; NVRAM start (128 bytes bank-switched, 80h-FFh) ; [3E22: BA 80 00]
    MOV     AL, 0A                       ; NVRAM register 0Ah (Lager-enhed / boot parameter) ; [3E25: B0 0A]
    OUT     DX, AL                                           ; [3E27: EE]
    INC     DX                                               ; [3E28: 42]
    INC     DX                                               ; [3E29: 42]
    OUT     DX, AL                                           ; [3E2A: EE]
    RETN                                                     ; [3E2B: C3]

; ----------------------------------------------------------------------------
; nvram_zero_current_bank (ROM: 766Ch, FB84:3E2Ch)
; Nulstiller 64 bytes i aktiv NVRAM-bank via port 0080h..00FEh
; ----------------------------------------------------------------------------
nvram_zero_current_bank:
    MOV     DX, io_nvram_base            ; NVRAM start (128 bytes bank-switched, 80h-FFh) ; [3E2C: BA 80 00]
    XOR     AL, AL                                           ; [3E2F: 32 C0]
    MOV     CX, 0040                                         ; [3E31: B9 40 00]
loc_3e34:
    OUT     DX, AL                                           ; [3E34: EE]
    ADD     DX, +02                                          ; [3E35: 83 C2 02]
    LOOP    loc_3e34                                         ; [3E38: E2 FA]
    RETN                                                     ; [3E3A: C3]

; ----------------------------------------------------------------------------
; boot_setup_memory_params (ROM: 767Bh, FB84:3E3Bh)
; ----------------------------------------------------------------------------
boot_setup_memory_params:
    PUSH    DX                                               ; [3E3B: 52]
    PUSH    BX                                               ; [3E3C: 53]
    PUSH    CX                                               ; [3E3D: 51]
    PUSH    AX                                               ; [3E3E: 50]
    CALL    nvram_read_byte_al                               ; [3E3F: E8 78 FD]
    MOV     BL, AL                                           ; [3E42: 8A D8]
    MOV     AH, 00                                           ; [3E44: B4 00]
    MOV     AL, 00                                           ; [3E46: B0 00]
    CALL    nvram_read_byte_al                               ; [3E48: E8 6F FD]
    MOV     BH, AL                                           ; [3E4B: 8A F8]
    POP     AX                                               ; [3E4D: 58]
    PUSH    AX                                               ; [3E4E: 50]
    CALL    nvram_select_bank_ah                                         ; [3E4F: E8 8C FD]
    POP     AX                                               ; [3E52: 58]
    MOV     DX, io_nvram_base            ; NVRAM start (128 bytes bank-switched, 80h-FFh) ; [3E53: BA 80 00]
    SHL     AL, 1                                            ; [3E56: D0 E0]
    SHL     AL, 1                                            ; [3E58: D0 E0]
    XOR     AH, AH                                           ; [3E5A: 32 E4]
    ADD     DX, AX                                           ; [3E5C: 03 D0]
    POP     CX                                               ; [3E5E: 59]
    PUSH    CX                                               ; [3E5F: 51]
    MOV     AL, CL                                           ; [3E60: 8A C1]
    MOV     CL, 04                                           ; [3E62: B1 04]
    SHR     AL, CL                                           ; [3E64: D2 E8]
    OUT     DX, AL                                           ; [3E66: EE]
    POP     CX                                               ; [3E67: 59]
    MOV     AL, CL                                           ; [3E68: 8A C1]
    AND     AL, 0F                                           ; [3E6A: 24 0F]
    ADD     DX, +02                                          ; [3E6C: 83 C2 02]
    OUT     DX, AL                                           ; [3E6F: EE]
    SUB     BL, CL                                           ; [3E70: 2A D9]
    ADD     BH, BL                                           ; [3E72: 02 FB]
    MOV     AH, 00                                           ; [3E74: B4 00]
    CALL    nvram_select_bank_ah                                         ; [3E76: E8 65 FD]
    MOV     DX, io_nvram_base            ; NVRAM start (128 bytes bank-switched, 80h-FFh) ; [3E79: BA 80 00]
    MOV     AL, BH                                           ; [3E7C: 8A C7]
    MOV     CL, 04                                           ; [3E7E: B1 04]
    SHR     AL, CL                                           ; [3E80: D2 E8]
    OUT     DX, AL                                           ; [3E82: EE]
    MOV     AL, BH                                           ; [3E83: 8A C7]
    AND     AL, 0F                                           ; [3E85: 24 0F]
    ADD     DX, +02                                          ; [3E87: 83 C2 02]
    OUT     DX, AL                                           ; [3E8A: EE]
    POP     BX                                               ; [3E8B: 5B]
    POP     DX                                               ; [3E8C: 5A]
    RETN                                                     ; [3E8D: C3]

; ----------------------------------------------------------------------------
; cfg_menu_draw_screen (ROM: 76CEh, FB84:3E8Eh)
; Tegner netvaerks- (354Bh) eller RTC-konfigurationsmenu (2F8Dh) inkl. aktuelle vaerdier
; ----------------------------------------------------------------------------
cfg_menu_draw_screen:
    CALL    fdc_release_bus                                  ; [3E8E: E8 93 FE]
    MOV     AX, 0000                                         ; [3E91: B8 00 00]
    CALL    set_cursor_pos                                   ; [3E94: E8 E2 C3]
    MOV     AX, str_bootloader_banner                       ; [3E97: B8 7A 31]
    MOV     CX, FFFF                                         ; [3E9A: B9 FF FF]
    CALL    print_string_es_ax                               ; [3E9D: E8 0C C5]
    MOV     AX, 0200                                         ; [3EA0: B8 00 02]
    MOV     [var_menu_cursor_pos], AX                       ; [3EA3: A3 88 64]
    CALL    set_cursor_pos                                   ; [3EA6: E8 D0 C3]
    MOV     AX, str_net_config_header                                         ; [3EA9: B8 E0 37]
    MOV     CX, FFFF                                         ; [3EAC: B9 FF FF]
    CALL    print_string_es_ax                               ; [3EAF: E8 FA C4]
    ADD     WORD [var_menu_cursor_pos], 0200                ; [3EB2: 81 06 88 64 00 02]
    MOV     DI, net_config_menu_entries                                         ; [3EB8: BF 4B 35]
    CMP     BYTE [var_cfg_menu_mode], 00                    ; [3EBB: 80 3E 8C 64 00]
    JZ      loc_3ec5                                         ; [3EC0: 74 03]
    MOV     DI, rtc_config_menu_table                       ; [3EC2: BF 8D 2F]
loc_3ec5:
    MOV     AX, [var_menu_cursor_pos]                       ; [3EC5: A1 88 64]
    CALL    set_cursor_pos                                   ; [3EC8: E8 AE C3]
    CMP     BYTE [ES:DI], FF                                 ; [3ECB: 26 80 3D FF]
    JZ      loc_3f0a                                         ; [3ECF: 74 39]
    MOV     AX, DI                                           ; [3ED1: 8B C7]
    MOV     CX, FFFF                                         ; [3ED3: B9 FF FF]
    ADD     AX, 0002                                         ; [3ED6: 05 02 00]
    PUSH    DI                                               ; [3ED9: 57]
    CALL    print_string_es_ax                               ; [3EDA: E8 CF C4]
    POP     DI                                               ; [3EDD: 5F]
    CMP     BYTE [ES:DI+3A], 05                              ; [3EDE: 26 80 7D 3A 05]
    JZ      loc_3eff                                         ; [3EE3: 74 1A]
    MOV     AX, [var_menu_cursor_pos]                       ; [3EE5: A1 88 64]
    ADD     AX, 0036                                         ; [3EE8: 05 36 00]
    CALL    set_cursor_pos                                   ; [3EEB: E8 8B C3]
    MOV     BL, BYTE [ES:DI+3A]                              ; [3EEE: 26 8A 5D 3A]
    XOR     BH, BH                                           ; [3EF2: 32 FF]
    SHL     BX, 1                                            ; [3EF4: D1 E3]
    PUSH    DI                                               ; [3EF6: 57]
    XOR     AL, AL                                           ; [3EF7: 32 C0]
    CALL    WORD [CS:BX+menu_format_vector_table]            ; [3EF9: 2E FF 97 99 3F]
    POP     DI                                               ; [3EFE: 5F]
loc_3eff:
    ADD     DI, +3C                                          ; [3EFF: 83 C7 3C]
    ADD     WORD [var_menu_cursor_pos], 0100                ; [3F02: 81 06 88 64 00 01]
    JMPS    loc_3ec5                                         ; [3F08: EB BB]

loc_3f0a:
    RETN                                                     ; [3F0A: C3]

; ----------------------------------------------------------------------------
; cfg_menu_prompt_select (ROM: 774Bh, FB84:3F0Bh)
; Afspiller bip, viser Select:-prompt, laeser tast og finder menupost i DI
; ----------------------------------------------------------------------------
cfg_menu_prompt_select:
    MOV     AX, 03E8                                         ; [3F0B: B8 E8 03]
    CALL    beep_speaker_tone_ax                                         ; [3F0E: E8 89 C5]
    MOV     AX, 1400                                         ; [3F11: B8 00 14]
    CALL    set_cursor_pos                                   ; [3F14: E8 62 C3]
    MOV     AX, str_net_select_prompt                                         ; [3F17: B8 0F 38]
    MOV     CX, FFFF                                         ; [3F1A: B9 FF FF]
    CALL    print_string_es_ax                               ; [3F1D: E8 8C C4]
    CALL    read_key_poll                                    ; [3F20: E8 B0 C4]
    MOV     DI, net_config_menu_entries                                         ; [3F23: BF 4B 35]
    CMP     BYTE [var_cfg_menu_mode], 00                    ; [3F26: 80 3E 8C 64 00]
    JZ      loc_3f30                                         ; [3F2B: 74 03]
    MOV     DI, rtc_config_menu_table                       ; [3F2D: BF 8D 2F]
loc_3f30:
    CMP     BYTE [ES:DI+3B], AL                              ; [3F30: 26 38 45 3B]
    JZ      loc_3f41                                         ; [3F34: 74 0B]
    ADD     DI, +3C                                          ; [3F36: 83 C7 3C]
    CMP     BYTE [ES:DI], FF                                 ; [3F39: 26 80 3D FF]
    JNZ     loc_3f30                                         ; [3F3D: 75 F1]
    JMPS    cfg_menu_prompt_select                                         ; [3F3F: EB CA]

loc_3f41:
    PUSH    DI                                               ; [3F41: 57]
    CALL    fdc_release_bus                                  ; [3F42: E8 DF FD]
    MOV     AX, 0000                                         ; [3F45: B8 00 00]
    CALL    set_cursor_pos                                   ; [3F48: E8 2E C3]
    MOV     AX, str_bootloader_banner                       ; [3F4B: B8 7A 31]
    MOV     CX, FFFF                                         ; [3F4E: B9 FF FF]
    CALL    print_string_es_ax                               ; [3F51: E8 58 C4]
    POP     DI                                               ; [3F54: 5F]
    RETN                                                     ; [3F55: C3]

; ----------------------------------------------------------------------------
; cfg_menu_edit_selected_item (ROM: 7796h, FB84:3F56h)
; Viser redigeringsprompt og dispatcher valgt menupost via menu_format_vector_table
; ----------------------------------------------------------------------------
cfg_menu_edit_selected_item:
    PUSH    DI                                               ; [3F56: 57]
    CMP     BYTE [ES:DI+3A], 05                              ; [3F57: 26 80 7D 3A 05]
    JZ      loc_3f88                                         ; [3F5C: 74 2A]
    MOV     AX, 1400                                         ; [3F5E: B8 00 14]
    CALL    set_cursor_pos                                   ; [3F61: E8 15 C3]
    MOV     AX, str_net_type_new_value                                         ; [3F64: B8 1A 38]
    MOV     CX, FFFF                                         ; [3F67: B9 FF FF]
    CALL    print_string_es_ax                               ; [3F6A: E8 3F C4]
    MOV     AX, 0400                                         ; [3F6D: B8 00 04]
    CALL    set_cursor_pos                                   ; [3F70: E8 06 C3]
    POP     DI                                               ; [3F73: 5F]
    PUSH    DI                                               ; [3F74: 57]
    MOV     AX, DI                                           ; [3F75: 8B C7]
    ADD     AX, 0005                                         ; [3F77: 05 05 00]
    MOV     CX, FFFF                                         ; [3F7A: B9 FF FF]
    CALL    print_string_es_ax                               ; [3F7D: E8 2C C4]
    POP     DI                                               ; [3F80: 5F]
    PUSH    DI                                               ; [3F81: 57]
    MOV     AX, 0433                                         ; [3F82: B8 33 04]
    CALL    set_cursor_pos                                   ; [3F85: E8 F1 C2]
loc_3f88:
    MOV     BL, BYTE [ES:DI+3A]                              ; [3F88: 26 8A 5D 3A]
    XOR     BH, BH                                           ; [3F8C: 32 FF]
    SHL     BX, 1                                            ; [3F8E: D1 E3]
    MOV     AL, 01                                           ; [3F90: B0 01]
    CALL    WORD [CS:BX+menu_format_vector_table]            ; [3F92: 2E FF 97 99 3F]
    POP     DI                                               ; [3F97: 5F]
    RETN                                                     ; [3F98: C3]

; ----------------------------------------------------------------------------
; menu_format_vector_table (ROM: 77D9h, FB84:3F99h)
; Skærmformat og menu dispatch-tabel for CALL [CS:BX+3F99] (FB84:3EF9, 3F92)
; ----------------------------------------------------------------------------
menu_format_vector_table:
    DW  cfg_field_byte_dec                     ; [3F99h] Menu 0 (3FA5h)
    DW  cfg_field_yes_no_bit                     ; [3F9Bh] Menu 1 (4088h)
    DW  cfg_field_filename_str                     ; [3F9Dh] Menu 2 (40EAh)
    DW  cfg_field_station_id                     ; [3F9Fh] Menu 3 (4058h)
    DW  cfg_field_word_dec                     ; [3FA1h] Menu 4 (402Fh)
    DW  cfg_menu_exit_or_save                     ; [3FA3h] Menu 5 (4164h)
; ----------------------------------------------------------------------------
; cfg_field_byte_dec (ROM: 77E5h, FB84:3FA5h)
; Menu handler 0: viser/redigerer 8-bit decimalfelt (inkl. RTC min/max-validering)
; ----------------------------------------------------------------------------
cfg_field_byte_dec:
    PUSH    DI                                               ; [3FA5: 57]
    PUSH    AX                                               ; [3FA6: 50]
    MOV     SI, 648D                                         ; [3FA7: BE 8D 64]
    MOV     AL, BYTE [ES:DI]                                 ; [3FAA: 26 8A 05]
    MOV     [var_menu_field_idx], AL                        ; [3FAD: A2 8B 64]
    XOR     AH, AH                                           ; [3FB0: 32 E4]
    ADD     SI, AX                                           ; [3FB2: 03 F0]
    MOV     BL, BYTE [SI]                                    ; [3FB4: 8A 1C]
    XOR     BH, BH                                           ; [3FB6: 32 FF]
    POP     AX                                               ; [3FB8: 58]
    OR      AL, AL                                           ; [3FB9: 0A C0]
    JNZ     loc_3fc4                                         ; [3FBB: 75 07]
    MOV     AX, BX                                           ; [3FBD: 8B C3]
    CALL    conout_dec_word                                         ; [3FBF: E8 C9 C3]
    POP     DI                                               ; [3FC2: 5F]
    RETN                                                     ; [3FC3: C3]

loc_3fc4:
    PUSH    BX                                               ; [3FC4: 53]
    PUSH    SI                                               ; [3FC5: 56]
    MOV     CX, 0001                                         ; [3FC6: B9 01 00]
    MOV     AX, str_net_yn_ccpm                                         ; [3FC9: B8 08 38]
    CALL    prompt_decimal_input                                         ; [3FCC: E8 B9 CF]
    CMP     BYTE [var_cfg_menu_mode], 01                    ; [3FCF: 80 3E 8C 64 01]
    JZ      loc_3ffe                                         ; [3FD4: 74 28]
    CMP     AX, 00FF                                         ; [3FD6: 3D FF 00]
    JGE     loc_3fe1                                         ; [3FD9: 7D 06]
loc_3fdb:
    POP     SI                                               ; [3FDB: 5E]
    MOV     BYTE [SI], AL                                    ; [3FDC: 88 04]
    POP     BX                                               ; [3FDE: 5B]
    POP     DI                                               ; [3FDF: 5F]
    RETN                                                     ; [3FE0: C3]

loc_3fe1:
    MOV     AX, 0433                                         ; [3FE1: B8 33 04]
    CALL    set_cursor_pos                                   ; [3FE4: E8 92 C2]
    MOV     CX, 001D                                         ; [3FE7: B9 1D 00]
loc_3fea:
    MOV     AL, 20                                           ; [3FEA: B0 20]
    CALL    conout_char                                      ; [3FEC: E8 A9 C2]
    LOOP    loc_3fea                                         ; [3FEF: E2 F9]
    MOV     AX, 0433                                         ; [3FF1: B8 33 04]
    CALL    set_cursor_pos                                   ; [3FF4: E8 82 C2]
    POP     SI                                               ; [3FF7: 5E]
    POP     BX                                               ; [3FF8: 5B]
    POP     DI                                               ; [3FF9: 5F]
    MOV     AL, 01                                           ; [3FFA: B0 01]
    JMPS    cfg_field_byte_dec                                         ; [3FFC: EB A7]

loc_3ffe:
    PUSH    BX                                               ; [3FFE: 53]
    MOV     BX, rtc_field_min_values                        ; [3FFF: BB 6E 31]
    PUSH    AX                                               ; [4002: 50]
    XOR     AH, AH                                           ; [4003: 32 E4]
    MOV     AL, [var_menu_field_idx]                        ; [4005: A0 8B 64]
    ADD     BX, AX                                           ; [4008: 03 D8]
    MOV     AL, BYTE [ES:BX]                                 ; [400A: 26 8A 07]
    MOV     BX, AX                                           ; [400D: 8B D8]
    POP     AX                                               ; [400F: 58]
    CMP     AX, BX                                           ; [4010: 3B C3]
    POP     BX                                               ; [4012: 5B]
    JL      loc_3fe1                                         ; [4013: 7C CC]
    PUSH    BX                                               ; [4015: 53]
    MOV     BX, rtc_field_max_limits                        ; [4016: BB 74 31]
    PUSH    AX                                               ; [4019: 50]
    XOR     AH, AH                                           ; [401A: 32 E4]
    MOV     AL, [var_menu_field_idx]                        ; [401C: A0 8B 64]
    ADD     BX, AX                                           ; [401F: 03 D8]
    MOV     AL, BYTE [ES:BX]                                 ; [4021: 26 8A 07]
    MOV     BX, AX                                           ; [4024: 8B D8]
    POP     AX                                               ; [4026: 58]
    CMP     AX, BX                                           ; [4027: 3B C3]
    POP     BX                                               ; [4029: 5B]
    JGE     loc_3fe1                                         ; [402A: 7D B5]
    JMPN    loc_3fdb                                         ; [402C: E9 AC FF]

; ----------------------------------------------------------------------------
; cfg_field_word_dec (ROM: 786Fh, FB84:402Fh)
; Menu handler 4: viser/redigerer 16-bit decimalfelt ved 0000:648Dh + offset
; ----------------------------------------------------------------------------
cfg_field_word_dec:
    PUSH    DI                                               ; [402F: 57]
    PUSH    AX                                               ; [4030: 50]
    MOV     SI, 648D                                         ; [4031: BE 8D 64]
    MOV     AL, BYTE [ES:DI]                                 ; [4034: 26 8A 05]
    XOR     AH, AH                                           ; [4037: 32 E4]
    ADD     SI, AX                                           ; [4039: 03 F0]
    MOV     BX, WORD [SI]                                    ; [403B: 8B 1C]
    POP     AX                                               ; [403D: 58]
    OR      AL, AL                                           ; [403E: 0A C0]
    JNZ     loc_4049                                         ; [4040: 75 07]
    MOV     AX, BX                                           ; [4042: 8B C3]
    CALL    conout_dec_word                                         ; [4044: E8 44 C3]
    POP     DI                                               ; [4047: 5F]
    RETN                                                     ; [4048: C3]

loc_4049:
    PUSH    SI                                               ; [4049: 56]
    MOV     CX, 0001                                         ; [404A: B9 01 00]
    MOV     AX, str_net_yn_ccpm                                         ; [404D: B8 08 38]
    CALL    prompt_decimal_input                                         ; [4050: E8 35 CF]
    POP     SI                                               ; [4053: 5E]
    MOV     WORD [SI], AX                                    ; [4054: 89 04]
    POP     DI                                               ; [4056: 5F]
    RETN                                                     ; [4057: C3]

; ----------------------------------------------------------------------------
; cfg_field_station_id (ROM: 7898h, FB84:4058h)
; Menu handler 3: viser/redigerer 16-bit felt med fast offset +02C3h (+707 dec)
; ----------------------------------------------------------------------------
cfg_field_station_id:
    PUSH    DI                                               ; [4058: 57]
    PUSH    AX                                               ; [4059: 50]
    MOV     SI, 648D                                         ; [405A: BE 8D 64]
    MOV     AL, BYTE [ES:DI]                                 ; [405D: 26 8A 05]
    XOR     AH, AH                                           ; [4060: 32 E4]
    ADD     SI, AX                                           ; [4062: 03 F0]
    MOV     BX, WORD [SI]                                    ; [4064: 8B 1C]
    ADD     BX, 02C3                                         ; [4066: 81 C3 C3 02]
    POP     AX                                               ; [406A: 58]
    OR      AL, AL                                           ; [406B: 0A C0]
    JNZ     loc_4076                                         ; [406D: 75 07]
    MOV     AX, BX                                           ; [406F: 8B C3]
    CALL    conout_dec_word                                         ; [4071: E8 17 C3]
    POP     DI                                               ; [4074: 5F]
    RETN                                                     ; [4075: C3]

loc_4076:
    PUSH    SI                                               ; [4076: 56]
    MOV     CX, 0001                                         ; [4077: B9 01 00]
    MOV     AX, str_net_yn_ccpm                                         ; [407A: B8 08 38]
    CALL    prompt_decimal_input                                         ; [407D: E8 08 CF]
    SUB     AX, 02C3                                         ; [4080: 2D C3 02]
    POP     SI                                               ; [4083: 5E]
    MOV     WORD [SI], AX                                    ; [4084: 89 04]
    POP     DI                                               ; [4086: 5F]
    RETN                                                     ; [4087: C3]

; ----------------------------------------------------------------------------
; cfg_field_yes_no_bit (ROM: 78C8h, FB84:4088h)
; Menu handler 1: viser/redigerer bitflag i NVRAM-buffer som Y/N
; ----------------------------------------------------------------------------
cfg_field_yes_no_bit:
    PUSH    DI                                               ; [4088: 57]
    PUSH    AX                                               ; [4089: 50]
    MOV     SI, 648D                                         ; [408A: BE 8D 64]
    MOV     AL, BYTE [ES:DI]                                 ; [408D: 26 8A 05]
    XOR     AH, AH                                           ; [4090: 32 E4]
    ADD     SI, AX                                           ; [4092: 03 F0]
    PUSH    SI                                               ; [4094: 56]
    MOV     AL, BYTE [SI]                                    ; [4095: 8A 04]
    AND     AL, BYTE [ES:DI+01]                              ; [4097: 26 22 45 01]
    MOV     AX, str_net_yn_no                                         ; [409B: B8 05 38]
    JZ      loc_40a3                                         ; [409E: 74 03]
    MOV     AX, str_net_yn_yes                                         ; [40A0: B8 02 38]
loc_40a3:
    MOV     CX, 0001                                         ; [40A3: B9 01 00]
    CALL    print_string_es_ax                               ; [40A6: E8 03 C3]
    POP     SI                                               ; [40A9: 5E]
    POP     AX                                               ; [40AA: 58]
    OR      AL, AL                                           ; [40AB: 0A C0]
    JNZ     loc_40b1                                         ; [40AD: 75 02]
    POP     DI                                               ; [40AF: 5F]
    RETN                                                     ; [40B0: C3]

loc_40b1:
    PUSH    SI                                               ; [40B1: 56]
    MOV     AL, 2F                                           ; [40B2: B0 2F]
    CALL    conout_char                                      ; [40B4: E8 E1 C1]
    CALL    read_key_poll                                    ; [40B7: E8 19 C3]
    CMP     AL, 0D                                           ; [40BA: 3C 0D]
    JZ      loc_40e7                                         ; [40BC: 74 29]
    PUSH    AX                                               ; [40BE: 50]
    CALL    conout_char                                      ; [40BF: E8 D6 C1]
    CALL    read_key_poll                                    ; [40C2: E8 0E C3]
    POP     AX                                               ; [40C5: 58]
    CMP     AL, 4E                                           ; [40C6: 3C 4E]
    JZ      loc_40d2                                         ; [40C8: 74 08]
    CMP     AL, 59                                           ; [40CA: 3C 59]
    JZ      loc_40de                                         ; [40CC: 74 10]
    POP     SI                                               ; [40CE: 5E]
    POP     DI                                               ; [40CF: 5F]
    JMPS    cfg_field_yes_no_bit                                         ; [40D0: EB B6]

loc_40d2:
    POP     SI                                               ; [40D2: 5E]
    POP     DI                                               ; [40D3: 5F]
    MOV     AH, BYTE [ES:DI+01]                              ; [40D4: 26 8A 65 01]
    XOR     AH, FF                                           ; [40D8: 80 F4 FF]
    AND     BYTE [SI], AH                                    ; [40DB: 20 24]
    RETN                                                     ; [40DD: C3]

loc_40de:
    POP     SI                                               ; [40DE: 5E]
    POP     DI                                               ; [40DF: 5F]
    MOV     AH, BYTE [ES:DI+01]                              ; [40E0: 26 8A 65 01]
    OR      BYTE [SI], AH                                    ; [40E4: 08 24]
    RETN                                                     ; [40E6: C3]

loc_40e7:
    POP     SI                                               ; [40E7: 5E]
    POP     DI                                               ; [40E8: 5F]
    RETN                                                     ; [40E9: C3]

; ----------------------------------------------------------------------------
; cfg_field_filename_str (ROM: 792Ah, FB84:40EAh)
; Menu handler 2: viser/redigerer boot-OS filnavn (standard CCPM)
; ----------------------------------------------------------------------------
cfg_field_filename_str:
    PUSH    DI                                               ; [40EA: 57]
    PUSH    AX                                               ; [40EB: 50]
    MOV     SI, 648D                                         ; [40EC: BE 8D 64]
    MOV     AL, BYTE [ES:DI]                                 ; [40EF: 26 8A 05]
    XOR     AH, AH                                           ; [40F2: 32 E4]
    ADD     SI, AX                                           ; [40F4: 03 F0]
    ADD     SI, +20                                          ; [40F6: 83 C6 20]
    CMP     BYTE [SI], 00                                    ; [40F9: 80 3C 00]
    JNZ     loc_410e                                         ; [40FC: 75 10]
    MOV     AX, str_net_ccpm_text                                         ; [40FE: B8 09 38]
    MOV     CX, FFFF                                         ; [4101: B9 FF FF]
    CALL    print_string_es_ax                               ; [4104: E8 A5 C2]
    POP     AX                                               ; [4107: 58]
    OR      AL, AL                                           ; [4108: 0A C0]
    JNZ     loc_412a                                         ; [410A: 75 1E]
    POP     DI                                               ; [410C: 5F]
    RETN                                                     ; [410D: C3]

loc_410e:
    PUSH    SI                                               ; [410E: 56]
    MOV     CX, 0008                                         ; [410F: B9 08 00]
    XOR     AH, AH                                           ; [4112: 32 E4]
loc_4114:
    MOV     AL, BYTE [SI]                                    ; [4114: 8A 04]
    CMP     AL, 20                                           ; [4116: 3C 20]
    JZ      loc_4122                                         ; [4118: 74 08]
    PUSHA                                                    ; [411A: 60]
    CALL    conout_char                                      ; [411B: E8 7A C1]
    POPA                                                     ; [411E: 61]
    INC     SI                                               ; [411F: 46]
    LOOP    loc_4114                                         ; [4120: E2 F2]
loc_4122:
    POP     SI                                               ; [4122: 5E]
    POP     AX                                               ; [4123: 58]
    OR      AL, AL                                           ; [4124: 0A C0]
    JNZ     loc_412a                                         ; [4126: 75 02]
    POP     DI                                               ; [4128: 5F]
    RETN                                                     ; [4129: C3]

loc_412a:
    PUSH    SI                                               ; [412A: 56]
    MOV     AL, 2F                                           ; [412B: B0 2F]
    CALL    conout_char                                      ; [412D: E8 68 C1]
    MOV     CX, 0008                                         ; [4130: B9 08 00]
    MOV     SI, 6480                                         ; [4133: BE 80 64]
loc_4136:
    CALL    read_key_poll                                    ; [4136: E8 9A C2]
    CMP     AL, 0D                                           ; [4139: 3C 0D]
    JZ      loc_4154                                         ; [413B: 74 17]
    MOV     BYTE [SI], AL                                    ; [413D: 88 04]
    CALL    conout_char                                      ; [413F: E8 56 C1]
    INC     SI                                               ; [4142: 46]
    LOOP    loc_4136                                         ; [4143: E2 F1]
loc_4145:
    POP     DI                                               ; [4145: 5F]
    PUSH    ES                                               ; [4146: 06]
    PUSH    DS                                               ; [4147: 1E]
    POP     ES                                               ; [4148: 07]
    MOV     CX, 0008                                         ; [4149: B9 08 00]
    MOV     SI, 6480                                         ; [414C: BE 80 64]
    REP MOVSB                                                ; [414F: F3 A4]
    POP     ES                                               ; [4151: 07]
    POP     DI                                               ; [4152: 5F]
    RETN                                                     ; [4153: C3]

loc_4154:
    CMP     CX, +08                                          ; [4154: 83 F9 08]
    JNZ     loc_415c                                         ; [4157: 75 03]
    POP     SI                                               ; [4159: 5E]
    POP     DI                                               ; [415A: 5F]
    RETN                                                     ; [415B: C3]

loc_415c:
    MOV     BYTE [SI], 20                                    ; [415C: C6 04 20]
    INC     SI                                               ; [415F: 46]
    LOOP    loc_415c                                         ; [4160: E2 FA]
    JMPS    loc_4145                                         ; [4162: EB E1]

; ----------------------------------------------------------------------------
; cfg_menu_exit_or_save (ROM: 79A4h, FB84:4164h)
; Menu handler 5: afslutter konfigurationsmenu; ved Y gemmes NVRAM/RTC og skaerm ryddes
; ----------------------------------------------------------------------------
cfg_menu_exit_or_save:
    CMP     BYTE [ES:DI+3B], 4E                              ; [4164: 26 80 7D 3B 4E]
    JZ      loc_4175                                         ; [4169: 74 0A]
    CMP     BYTE [var_cfg_menu_mode], 01                    ; [416B: 80 3E 8C 64 01]
    JZ      loc_418b                                         ; [4170: 74 19]
    CALL    nvram_save_63_bytes_from_buf                                         ; [4172: E8 25 FC]
loc_4175:
    MOV     BYTE [var_cfg_menu_state], 00                  ; [4175: C6 06 8A 64 00]
    MOV     AX, 0200                                         ; [417A: B8 00 02]
    CALL    set_cursor_pos                                   ; [417D: E8 F9 C0]
    MOV     AL, 20                                           ; [4180: B0 20]
    MOV     CX, 0640                                         ; [4182: B9 40 06]
loc_4185:
    CALL    conout_char                                      ; [4185: E8 10 C1]
    LOOP    loc_4185                                         ; [4188: E2 FB]
    RETN                                                     ; [418A: C3]

loc_418b:
    CALL    rtc_save_date_time_from_buf                                         ; [418B: E8 5B E4]
    JMPN    loc_4175                                         ; [418E: E9 E4 FF]

; ----------------------------------------------------------------------------
; config_net_parameters (ROM: 79D1h, FB84:4191h)
; Boot-menupunkt 'K': Konfiguration af netværksparametre
; ----------------------------------------------------------------------------
config_net_parameters:
    PUSH    DS                                               ; [4191: 1E]
    PUSH    ES                                               ; [4192: 06]
    MOV     AX, [CS:rom_segment_base]                        ; [4193: 2E A1 00 00]
    MOV     ES, AX                                           ; [4197: 8E C0]
    MOV     AX, [CS:ram_segment_base]                        ; [4199: 2E A1 02 00]
    MOV     DS, AX                                           ; [419D: 8E D8]
    PUSHA                                                    ; [419F: 60]
    MOV     BYTE [var_cfg_menu_mode], 00                    ; [41A0: C6 06 8C 64 00]
    CALL    nvram_compute_checksum                                         ; [41A5: E8 12 FC]
    JNC     loc_41b3                                         ; [41A8: 73 09]
    CALL    nvram_clear_all_4_banks                                         ; [41AA: E8 50 FC]
    CALL    nvram_load_factory_defaults                                         ; [41AD: E8 36 FC]
    CALL    nvram_save_63_bytes_from_buf                                         ; [41B0: E8 E7 FB]
loc_41b3:
    CALL    nvram_load_64_bytes_to_buf                                         ; [41B3: E8 C7 FB]
    MOV     BYTE [var_cfg_menu_state], 01                  ; [41B6: C6 06 8A 64 01]
loc_41bb:
    CALL    cfg_menu_draw_screen                                         ; [41BB: E8 D0 FC]
    CALL    cfg_menu_prompt_select                                         ; [41BE: E8 4A FD]
    CALL    cfg_menu_edit_selected_item                                         ; [41C1: E8 92 FD]
    CMP     BYTE [var_cfg_menu_state], 01                  ; [41C4: 80 3E 8A 64 01]
    JZ      loc_41bb                                         ; [41C9: 74 F0]
    POPA                                                     ; [41CB: 61]
    POP     ES                                               ; [41CC: 07]
    POP     DS                                               ; [41CD: 1F]
    RETN                                                     ; [41CE: C3]

; ----------------------------------------------------------------------------
; config_clock_date_parameters (ROM: 7A0Fh, FB84:41CFh)
; Boot-menupunkt 'W': Konfiguration af ur/dato-parametre (RTC)
; ----------------------------------------------------------------------------
config_clock_date_parameters:
    PUSH    DS                                               ; [41CF: 1E]
    PUSH    ES                                               ; [41D0: 06]
    MOV     AX, [CS:rom_segment_base]                        ; [41D1: 2E A1 00 00]
    MOV     ES, AX                                           ; [41D5: 8E C0]
    MOV     AX, [CS:ram_segment_base]                        ; [41D7: 2E A1 02 00]
    MOV     DS, AX                                           ; [41DB: 8E D8]
    PUSHA                                                    ; [41DD: 60]
    MOV     BYTE [var_cfg_menu_mode], 01                    ; [41DE: C6 06 8C 64 01]
    CALL    rtc_load_date_time_to_buf                                         ; [41E3: E8 7E E4]
    MOV     BYTE [var_cfg_menu_state], 01                  ; [41E6: C6 06 8A 64 01]
    JMPN    loc_41bb                                         ; [41EB: E9 CD FF]

; ----------------------------------------------------------------------------
; ROM Padding / Ubrugt ROM-plads (ROM 7A2Eh - 7F7Fh, 1362 bytes)
; ----------------------------------------------------------------------------
    TIMES 1362 DB 0FFh

; ----------------------------------------------------------------------------
; ROM Vektorer / Tabelfarpointere (ROM 7F80h - 7F87h)
; ----------------------------------------------------------------------------
    DW  0009Eh, ROM_DATA_SEGMENT ; [7F80h] Far pointer til special_glyphs_01_to_1f
    DW  00B7Eh, ROM_DATA_SEGMENT ; [7F84h] Far pointer til font/display tabel

; ============================================================================
; SECTION 4: 80186 RESET ENTRY STUB (ROM offset 7F88h - 7FDFh)
; Target for initial far jump from reset vector (FFFF:0000h)
; Konfigurerer 80186 integrerede Peripheral Control Block (PCB) chip-selects
; ============================================================================
SEGMENT RESET_FFF8 AT RESET_STUB_SEGMENT
ORG RESET_STUB_IP

reset_entry_fff8_0008:
    CLI                                                      ; [0008: FA]
    MOV     SP, 0001                                         ; [0009: BC 01 00]
    MOV     BP, 9000                                         ; [000C: BD 00 90]
    JNC     reset_config_pcb_chips                           ; [000F: 73 24]
    OR      BP, 0200                                         ; [0011: 81 CD 00 02]
reset_check_test_lock:
    MOV     AL, 01                                           ; [0015: B0 01]
    LOCK XCHG BYTE [ES:BX], AL                               ; [0017: F0 26 86 07]
    CMP     AL, 01                                           ; [001B: 3C 01]
    JZ      reset_check_test_lock                            ; [001D: 74 F6]
    MOV     BYTE [ES:BX+01], 03                              ; [001F: 26 C6 47 01 03]
    MOV     DX, io_i82730_ca_pulse       ; Intel 82730 Channel Attention (CA pulse) ; [0024: BA 40 02]
    OUT     DX, AX                                           ; [0027: EF]
    MOV     AX, 0000                                         ; [0028: B8 00 00]
    MOV     DS, AX                                           ; [002B: 8E D8]
    MOV     DI, 0058                                         ; [002D: BF 58 00]
    MOV     WORD [DI], BX                                    ; [0030: 89 1D]
    MOV     WORD [DI+02], ES                                 ; [0032: 8C 45 02]
reset_config_pcb_chips:
    MOV     DX, io_i186_umcs             ; 80186 UMCS (Upper Memory Chip Select: Boot ROM 32KB) ; [0035: BA A0 FF]
    MOV     AX, F838                     ; 80186 UMCS: 32 KB Boot ROM (Base F8000h, 3 wait states = F838h) ; [0038: B8 38 F8]
    OUT     DX, AX                                           ; [003B: EF]
    MOV     AX, 003A                     ; 80186 LMCS: 256 KB Base RAM (Base 00000h, 2 wait states = 003Ah) ; [003C: B8 3A 00]
    MOV     DX, io_i186_lmcs             ; 80186 LMCS (Lower Memory Chip Select: Base RAM) ; [003F: BA A4 FF]
    OUT     DX, AX                                           ; [0042: EF]
    MOV     AX, 90BA                     ; 80186 MMCS: 32 KB CRT-VRAM (Base D0000h, 2 wait states = 90BAh) ; [0043: B8 BA 90]
    MOV     DX, io_i186_mmcs             ; 80186 MMCS (Mid-Range Memory Chip Select: CRT-RAM D0000h) ; [0046: BA A8 FF]
    OUT     DX, AX                                           ; [0049: EF]
    MOV     DX, io_i186_mpcs             ; 80186 MPCS (Mid-Range Memory / Peripheral Chip Select) ; [004A: BA A6 FF]
    MOV     AX, 01F8                     ; 80186 MPCS: Peripheral chip selects I/O mode, 7 blokke à 128B (01F8h) ; [004D: B8 F8 01]
    OUT     DX, AX                                           ; [0050: EF]
    MOV     DX, io_i186_pacs             ; 80186 PACS (Peripheral Chip Select: Base 0000h) ; [0051: BA A2 FF]
    MOV     AX, 3FF8                     ; 80186 PACS: Peripheral chip selects base 0000h, 3 wait states (3FF8h) ; [0054: B8 F8 3F]
    OUT     DX, AX                                           ; [0057: EF]
    JMPF    CODE_SEGMENT_BASE:cold_boot_entry                ; [0058: EA 04 00 84 FB]

; ----------------------------------------------------------------------------
; Reset Stub Padding (ROM 7FDDh - 7FEFh, 19 bytes)
; ----------------------------------------------------------------------------
    TIMES 19 DB 0FFh

; ============================================================================
; SECTION 5: 80186 RESET VECTOR & INTEL 82730 SCP (ROM offset 7FF0h - 7FFFh)
; Fysisk adresse 0xFFFF0 (CPU opstartsadresse efter hardware RESET)
; ============================================================================
SEGMENT RESET_FFFF AT RESET_VECTOR_SEGMENT
ORG 0000h

reset_vector_ffff_0000:
    CLI                                                      ; [0000: FA]
    JMPF    RESET_STUB_SEGMENT:reset_entry_fff8_0008         ; [0001: EA 08 00 F8 FF]

; ----------------------------------------------------------------------------
; Intel 82730 System Configuration Pointer (SCP)
; Fast placering i toppen af hukommelsen (fysisk 0xFFFF6 - 0xFFFFFh).
; Intel 82730 Text Coprocessor læser denne blok ved RESET / initial Channel
; Attention (CA-puls på port 0240h) for at bestemme busbredde og finde IBP/SCB.
; ----------------------------------------------------------------------------
i82730_system_configuration_pointer:
    DB  001h                                                 ; [0006: 01] SYSBUS: 16-bit system bus mode (bit 0 = 1)
    DB  0FFh, 000h, 000h, 000h, 000h                         ; [0007: FF 00 00 00 00] Reserveret / padding
    DW  06000h                                               ; [000C: 00 60] IBP base address lav word
    DW  0000Dh                                               ; [000E: 0D 00] IBP base address høj word -> fysisk 0D6000h (D000:6000h)
