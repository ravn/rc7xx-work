;=============================================================================
; DISPLAY_INIT.ASM -- RC759 Piccoline display-initialiserings-data
; Assembler: uasm v2.60 (80186-tilstand, -1)
; Oprindeligt linket med: LINK86 DISPLAY_INIT.OBJ, FONTDATA.OBJ, ...
;
; Daekning: F800:0000h-009Dh (158 bytes)
;   0000h-0001h  ROM-signatur + checksum-justering
;   0002h-0004h  Intel 8251A USART init-sekvens
;   0005h-000Bh  Intel 82730 Intermediate Block + SCB (7 bytes)
;   000Ch-0031h  Intel 82730 General Command Block (38 bytes)
;   0032h-0067h  Intel 82730 Mode Block 50 Hz / 15 kHz PAL (54 bytes)
;   0068h-009Dh  Intel 82730 Mode Block 60 Hz / 22 kHz (54 bytes)
;
; CRC32 kilde-PROM: 3a777d56 (rc759-1-2.1.rom)
;
; Bemærk: ASM86 v1.1 understøtter ikke NAME/PUBLIC/EXTRN.
; Labels herunder er lokale (dokumentation); adresser refereres absolutt
; fra kodesektionen (CODE_FB84).
;=============================================================================

        ORG     00000h
ZERO_DISP LABEL WORD  ; R13: anker vaerdi 0 -- CS:[reg+ZERO_DISP] giver disp16=0000

rom_header_signature DB  059h, 0F4h  ; ROM signatur ('Y', F4h) + 16-bit checksum-justering
isbx_uart_init_stream:
; Intel 8251A USART init-sekvens for iSBX Slot 0 (port 0302h, indlaeses ved FB84:00CE)
    DB  0FAh  ; Mode: 2 stop-bit (11), lige paritet (11), 7-bit tegn (10), 16x baud-faktor (10)
    DB  037h  ; Command: RTS=aktiv (20h), ErrReset (10h), RxEn (04h), DTR=aktiv (02h), TxEn (01h)
    DB  0FFh  ; End-of-stream terminator for isbx_init_stream_loop

i82730_scb_block:
; Intel 82730 Intermediate Block (IB) + System Configuration Byte (SCB, 7 bytes)
; Kopieres ved FB84:077A til D000:6000 (fysisk 0D6000h, som SCP ved FFFF:FFFCh peger paa)
    DB  001h, 000h  ; +00h: BUSY=01h (nulstilles af 82730 efter init), reserveret=00h
    DB  000h, 020h, 00Dh, 000h  ; +02h: CBP (Command Block Pointer) = 000D2000h (D000:2000h)
    DB  061h  ; +06h: SCB=61h (bit6=1: 16-bit data, bit5=1: master, bit0=1: 32-bit addr, async ready)

i82730_cb_block:
; Intel 82730 General Command Block (CB, 38 bytes)
; Kopieres ved FB84:078D til D000:2000 (fysisk 0D2000h)
    DB  001h  ; +00h: BUSY=01h (1=afventer udfoerelse, nulstilles af 82730 ved slut)
    DB  004h  ; +01h: COMMAND=04h (04h = MODE SET, indlaeser Mode Block fra MPTR)
    DB  040h, 000h  ; +02h: CONTROL=0040h (bit7=0: ListBase 0, bit6=1: Auto Line Feed)
    DB  050h, 000h  ; +04h: MAX DMA COUNT=0050h (80 tegnord pr. tekstlinje)
    DB  054h, 020h, 00Dh, 000h  ; +06h: LISTBASE 0 = 000D2054h (peger paa D000:2054h -> 000D3000h)
    DB  058h, 020h, 00Dh, 000h  ; +0Ah: LISTBASE 1 = 000D2058h (peger paa D000:2058h -> 000D4000h)
    DB  000h, 020h, 00Dh, 000h  ; +0Eh: NEW CBP = 000D2000h (maaladresse ved LOAD CBP-kommando 05h)
    DB  000h, 000h  ; +12h: STATUS = 0000h (udfyldes af 82730 ved READ STATUS 08h)
    DB  000h, 000h  ; +14h: INT STATUS = 0000h (aktive umaskerede afbrydelsesflag)
    DB  002h, 000h  ; +16h: INTMASK = 0002h (bit1=1: maskerer LPU/Light Pen Update)
    DB  0FFh, 0FFh  ; +18h: LIGHT PEN POS = FFFFh (ubrugt / initialiseret til FFFFh)
    DB  0FFh, 0FFh  ; +1Ah: CURSOR 1 POS (X=FFh, Y=FFh -> uden for felt / skjult)
    DB  0FFh, 0FFh  ; +1Ch: CURSOR 2 POS (X=FFh, Y=FFh -> uden for felt / skjult)
    DB  026h, 020h, 00Dh, 000h  ; +1Eh: MPTR (Mode Block Pointer) = 000D2026h (D000:2026h)
    DB  000h, 050h, 00Dh, 000h  ; +22h: STATUS ROW PTR = 000D5000h (statuslinjebuffer ved D000:5000h)

i82730_mode_params_50hz:
; Intel 82730 Mode Block (15 kHz DK710 Piccoline / 50 Hz PAL, 54 bytes)
; Kopieres af bootprom (FB84:07B5) til D000:2026 i display controllerens styreblok
    DB  000h, 040h  ; +00h: DMA Burst Space=0, Burst Length=64
    DB  004h, 02Fh  ; +02h: HSync Stop=4 tegn, Linjelangde=47 tegn (47*16 clocks)
    DB  02Ah, 007h  ; +04h: H-Field Stop kolonne 42, Start kolonne 7 (35 tegn aktiv bredde)
    DB  02Ah, 007h  ; +06h: H-Border Stop 42, Start 7
    DB  001h, 000h  ; +08h: Bloed scroll margin (1 scanlines)
    DB  009h, 000h  ; +0Ah: Lines Per Row (lpr)=9 (10 scanlines pr. tekstlinje)
    DB  009h, 000h  ; +0Ch: Normal tekst start scanline 0, stop 9
    DB  005h, 000h  ; +0Eh: Haevet skrift (superscript) start 0, stop 5
    DB  009h, 006h  ; +10h: Saenket skrift (subscript) start 6, stop 9
    DB  009h, 008h  ; +12h: Markoer 1 (understregning): start scanline 8, stop 9
    DB  009h, 000h  ; +14h: Markoer 2 (blokmarkoer): start scanline 0, stop 9
    DB  009h, 009h  ; +16h: Understregning linjeplacering: U1=9, U2=9
    DB  000h, 000h  ; +18h: Feltattribut-maske (0000h = default)
    DB  038h, 001h  ; +1Ah: Billedhoejde (Frame length)=312 scanlines total
    DB  005h, 000h  ; +1Ch: VSync Stop=5 scanlines
    DB  024h, 000h  ; +1Eh: V-Field Start scanline 36
    DB  01Eh, 001h  ; +20h: V-Field Stop scanline 286 (250 aktive scanlines)
    DB  000h, 000h  ; +22h: Reserveret
    DB  000h, 000h  ; +24h: Reserveret
    DB  001h, 047h  ; +26h: Markoer-blink: FrameIntCount=1, Rate=7, Duty=4
    DB  003h, 047h  ; +28h: Tegn-blink: Mode-flag=03h, Rate=7, Duty=4
    DB  000h, 0FEh  ; +2Ah: Attributkontrol / usynlige tegn / linjetaeller
    DB  0F9h, 0FFh  ; +2Ch: Mode Block slutord / attributmaske (FFF9h)
    DB  000h, 030h, 00Dh, 000h  ; +2Eh (D000:2054h): Display List 0 strengpointer = 000D3000h
    DB  000h, 040h, 00Dh, 000h  ; +32h (D000:2058h): Display List 1 strengpointer = 000D4000h

i82730_mode_params_60hz:
; Intel 82730 Mode Block (22 kHz DK914 Partner / 60 Hz, 54 bytes)
; Kopieres af bootprom (FB84:07B5) til D000:2026 i display controllerens styreblok
    DB  000h, 040h  ; +00h: DMA Burst Space=0, Burst Length=64
    DB  005h, 038h  ; +02h: HSync Stop=5 tegn, Linjelangde=56 tegn (56*16 clocks)
    DB  033h, 006h  ; +04h: H-Field Stop kolonne 51, Start kolonne 6 (45 tegn aktiv bredde)
    DB  033h, 006h  ; +06h: H-Border Stop 51, Start 6
    DB  001h, 000h  ; +08h: Bloed scroll margin (1 scanlines)
    DB  00Dh, 000h  ; +0Ah: Lines Per Row (lpr)=13 (14 scanlines pr. tekstlinje)
    DB  00Dh, 000h  ; +0Ch: Normal tekst start scanline 0, stop 13
    DB  006h, 000h  ; +0Eh: Haevet skrift (superscript) start 0, stop 6
    DB  00Dh, 007h  ; +10h: Saenket skrift (subscript) start 7, stop 13
    DB  00Dh, 00Ch  ; +12h: Markoer 1 (understregning): start scanline 12, stop 13
    DB  00Dh, 000h  ; +14h: Markoer 2 (blokmarkoer): start scanline 0, stop 13
    DB  00Dh, 00Dh  ; +16h: Understregning linjeplacering: U1=13, U2=13
    DB  000h, 000h  ; +18h: Feltattribut-maske (0000h = default)
    DB  079h, 001h  ; +1Ah: Billedhoejde (Frame length)=377 scanlines total
    DB  004h, 000h  ; +1Ch: VSync Stop=4 scanlines
    DB  016h, 000h  ; +1Eh: V-Field Start scanline 22
    DB  05Dh, 001h  ; +20h: V-Field Stop scanline 349 (327 aktive scanlines)
    DB  000h, 000h  ; +22h: Reserveret
    DB  000h, 000h  ; +24h: Reserveret
    DB  001h, 047h  ; +26h: Markoer-blink: FrameIntCount=1, Rate=7, Duty=4
    DB  003h, 047h  ; +28h: Tegn-blink: Mode-flag=03h, Rate=7, Duty=4
    DB  000h, 0FEh  ; +2Ah: Attributkontrol / usynlige tegn / linjetaeller
    DB  0FDh, 0FFh  ; +2Ch: Mode Block slutord / attributmaske (FFFDh)
    DB  000h, 030h, 00Dh, 000h  ; +2Eh (D000:2054h): Display List 0 strengpointer = 000D3000h
    DB  000h, 040h, 00Dh, 000h  ; +32h (D000:2058h): Display List 1 strengpointer = 000D4000h

