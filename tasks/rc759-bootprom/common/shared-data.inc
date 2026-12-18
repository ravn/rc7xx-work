; ============================================================================
; FELLES DATA-BLOKKE — RC759 v2.1  <->  RC750 v4.3 / v6.0
;
; Dokumentations-artfakt: blokke byte-identiske på tværs af alle tre PROMs,
; fra DATA-regionen (0x0000-0x3843). Indholdet er iAPX186-diagnostik-meddelelser
; (snooper-menu, 8259/Timer/DMA-test, diskfejl) plus binær data.
;
; STANDALONE: inkluderes IKKE af build-oraklerne (bootrom.a86 / rc750v43.a86 /
; rc750v60.a86 forbliver byte-eksakte). Formaalet er at dokumentere den delte
; herkomst af de eksterne binære artifakter.
;
; Provenans-format:  v2.1 0xXXXX = v4.3 0xYYYY = v6.0 0xZZZZ  (længde B)
; Blokkene er position-uafhængige (relative spring + faste immediates).
;
; Genereret af tools/gen_common_includes.py — ikke-redigerbar.
; PROMs (roms/):
;   RC759 v2.1  ROA956/ROA955  crc32 3a777d56
;   RC750 v4.3  ROD398/ROD399  crc32 731d2f46
;   RC750 v6.0  ROE114/ROE115  crc32 32d220c0
; ============================================================================

; ----------------------------------------------------------------------------
; DATA-BLOK 001:  v2.1 0x006A = v4.3 0x004B = v6.0 0x004B  (46 B)
;   [binær data]  83 3 y ] G G 0
shared_data_006A:
    DB  05h, 38h, 33h, 06h, 33h, 06h, 01h, 00h
    DB  0Dh, 00h, 0Dh, 00h, 06h, 00h, 0Dh, 07h
    DB  0Dh, 0Ch, 0Dh, 00h, 0Dh, 0Dh, 00h, 00h
    DB  79h, 01h, 04h, 00h, 16h, 00h, 5Dh, 01h
    DB  00h, 00h, 00h, 00h, 01h, 47h, 03h, 47h
    DB  00h, FEh, FDh, FFh, 00h, 30h

; ----------------------------------------------------------------------------
; DATA-BLOK 002:  v2.1 0x216F = v4.3 0x042C = v6.0 0x042C  (77 B)
;   [binær data]  X3, 0 1 2 3 4 5 6
;   læsbart:
;   ..X3,.0.1.2.3.4.5.6.7.8.9a0]1^2_3X4Y5Z6S7T8U9.A0B.C D.E!F"G#H$J.I%K&L2M1
;   N.O.P
shared_data_216F:
    DB  0Dh, 0Eh, 58h, 33h, 2Ch, 0Bh, 30h, 02h
    DB  31h, 03h, 32h, 04h, 33h, 05h, 34h, 06h
    DB  35h, 07h, 36h, 08h, 37h, 09h, 38h, 0Ah
    DB  39h, 61h, 30h, 5Dh, 31h, 5Eh, 32h, 5Fh
    DB  33h, 58h, 34h, 59h, 35h, 5Ah, 36h, 53h
    DB  37h, 54h, 38h, 55h, 39h, 1Eh, 41h, 30h
    DB  42h, 2Eh, 43h, 20h, 44h, 12h, 45h, 21h
    DB  46h, 22h, 47h, 23h, 48h, 24h, 4Ah, 17h
    DB  49h, 25h, 4Bh, 26h, 4Ch, 32h, 4Dh, 31h
    DB  4Eh, 18h, 4Fh, 19h, 50h

; ----------------------------------------------------------------------------
; DATA-BLOK 003:  v2.1 0x21D0 = v4.3 0x048D = v6.0 0x048D  (120 B)
;   [streng]   Prom checksum error  RAM memory error  :Memory test : illeg
;   læsbart:
;   .. Prom checksum error ..RAM memory error .:Memory test :.illegal interr
;   upt..>> instruction exception..crt status error.
shared_data_21D0:
    DB  00h, 15h, 20h, 50h, 72h, 6Fh, 6Dh, 20h
    DB  63h, 68h, 65h, 63h, 6Bh, 73h, 75h, 6Dh
    DB  20h, 65h, 72h, 72h, 6Fh, 72h, 20h, 03h
    DB  11h, 52h, 41h, 4Dh, 20h, 6Dh, 65h, 6Dh
    DB  6Fh, 72h, 79h, 20h, 65h, 72h, 72h, 6Fh
    DB  72h, 20h, 06h, 3Ah, 4Dh, 65h, 6Dh, 6Fh
    DB  72h, 79h, 20h, 74h, 65h, 73h, 74h, 20h
    DB  3Ah, 11h, 69h, 6Ch, 6Ch, 65h, 67h, 61h
    DB  6Ch, 20h, 69h, 6Eh, 74h, 65h, 72h, 72h
    DB  75h, 70h, 74h, 04h, 18h, 3Eh, 3Eh, 20h
    DB  69h, 6Eh, 73h, 74h, 72h, 75h, 63h, 74h
    DB  69h, 6Fh, 6Eh, 20h, 65h, 78h, 63h, 65h
    DB  70h, 74h, 69h, 6Fh, 6Eh, FFh, 10h, 63h
    DB  72h, 74h, 20h, 73h, 74h, 61h, 74h, 75h
    DB  73h, 20h, 65h, 72h, 72h, 6Fh, 72h, 03h

; ----------------------------------------------------------------------------
; DATA-BLOK 004:  v2.1 0x220A = v4.3 0x0A1C = v6.0 0x0A1C  (17 B)
;   [streng]  illegal interrupt
;   læsbart:
;   illegal interrupt
shared_data_220A:
    DB  69h, 6Ch, 6Ch, 65h, 67h, 61h, 6Ch, 20h
    DB  69h, 6Eh, 74h, 65h, 72h, 72h, 75h, 70h
    DB  74h

; ----------------------------------------------------------------------------
; DATA-BLOK 005:  v2.1 0x22B8 = v4.3 0x0595 = v6.0 0x0595  (193 B)
;   [streng]  >> Snooper >> End of snooper <O> : output to port <I> : inpu
;   læsbart:
;   >> Snooper..>> End of snooper....<O> : output to port..<I> : input from 
;   port..<N> : substitute word..<M> : display memory..<,> : continue select
;   ed..<X> : exit from snooper...port : data :segm.:
shared_data_22B8:
    DB  3Eh, 3Eh, 20h, 53h, 6Eh, 6Fh, 6Fh, 70h
    DB  65h, 72h, 0Dh, 0Ah, 3Eh, 3Eh, 20h, 45h
    DB  6Eh, 64h, 20h, 6Fh, 66h, 20h, 73h, 6Eh
    DB  6Fh, 6Fh, 70h, 65h, 72h, 0Dh, 0Ah, 0Dh
    DB  0Ah, 3Ch, 4Fh, 3Eh, 20h, 3Ah, 20h, 6Fh
    DB  75h, 74h, 70h, 75h, 74h, 20h, 74h, 6Fh
    DB  20h, 70h, 6Fh, 72h, 74h, 0Dh, 0Ah, 3Ch
    DB  49h, 3Eh, 20h, 3Ah, 20h, 69h, 6Eh, 70h
    DB  75h, 74h, 20h, 66h, 72h, 6Fh, 6Dh, 20h
    DB  70h, 6Fh, 72h, 74h, 0Dh, 0Ah, 3Ch, 4Eh
    DB  3Eh, 20h, 3Ah, 20h, 73h, 75h, 62h, 73h
    DB  74h, 69h, 74h, 75h, 74h, 65h, 20h, 77h
    DB  6Fh, 72h, 64h, 0Dh, 0Ah, 3Ch, 4Dh, 3Eh
    DB  20h, 3Ah, 20h, 64h, 69h, 73h, 70h, 6Ch
    DB  61h, 79h, 20h, 6Dh, 65h, 6Dh, 6Fh, 72h
    DB  79h, 0Dh, 0Ah, 3Ch, 2Ch, 3Eh, 20h, 3Ah
    DB  20h, 63h, 6Fh, 6Eh, 74h, 69h, 6Eh, 75h
    DB  65h, 20h, 73h, 65h, 6Ch, 65h, 63h, 74h
    DB  65h, 64h, 0Dh, 0Ah, 3Ch, 58h, 3Eh, 20h
    DB  3Ah, 20h, 65h, 78h, 69h, 74h, 20h, 66h
    DB  72h, 6Fh, 6Dh, 20h, 73h, 6Eh, 6Fh, 6Fh
    DB  70h, 65h, 72h, 0Dh, 0Ah, FFh, 70h, 6Fh
    DB  72h, 74h, 20h, 3Ah, 20h, 64h, 61h, 74h
    DB  61h, 20h, 3Ah, 73h, 65h, 67h, 6Dh, 2Eh
    DB  3Ah

; ----------------------------------------------------------------------------
; DATA-BLOK 006:  v2.1 0x23A4 = v4.3 0x0677 = v6.0 0x0677  (18 B)
;   [streng]  , PC, Selftest, V.
;   læsbart:
;   , PC, Selftest, V.
shared_data_23A4:
    DB  2Ch, 20h, 50h, 43h, 2Ch, 20h, 53h, 65h
    DB  6Ch, 66h, 74h, 65h, 73h, 74h, 2Ch, 20h
    DB  56h, 2Eh

; ----------------------------------------------------------------------------
; DATA-BLOK 007:  v2.1 0x23B9 = v4.3 0x068C = v6.0 0x068C  (393 B)
;   [streng]   ***  error  END , addr.: , exp.: , rec.: , lev.: , reg.:, s
;   læsbart:
;    ***.. error ..END.., addr.: , exp.: , rec.: , lev.: , reg.:, segm.:, st
;   at :  drive: ? <Y/N>, > Parameters <..halt on error        loop in test 
;           boot after test      suppress status checksuppress data check  .
;   test no.: too big!.--HALTED--..**** pass :..---- MENU ----..<0>: proceed
;    test..<1>: list of tests..<2>: enter snooper..<3>: change parameters..<
;   4>: show hardware configuration..
shared_data_23B9:
    DB  20h, 2Ah, 2Ah, 2Ah, 0Dh, 0Ah, 20h, 65h
    DB  72h, 72h, 6Fh, 72h, 20h, 0Dh, 0Ah, 45h
    DB  4Eh, 44h, 0Dh, 0Ah, 2Ch, 20h, 61h, 64h
    DB  64h, 72h, 2Eh, 3Ah, 20h, 2Ch, 20h, 65h
    DB  78h, 70h, 2Eh, 3Ah, 20h, 2Ch, 20h, 72h
    DB  65h, 63h, 2Eh, 3Ah, 20h, 2Ch, 20h, 6Ch
    DB  65h, 76h, 2Eh, 3Ah, 20h, 2Ch, 20h, 72h
    DB  65h, 67h, 2Eh, 3Ah, 2Ch, 20h, 73h, 65h
    DB  67h, 6Dh, 2Eh, 3Ah, 2Ch, 20h, 73h, 74h
    DB  61h, 74h, 20h, 3Ah, 20h, 20h, 64h, 72h
    DB  69h, 76h, 65h, 3Ah, 20h, 3Fh, 20h, 3Ch
    DB  59h, 2Fh, 4Eh, 3Eh, 2Ch, 20h, 3Eh, 20h
    DB  50h, 61h, 72h, 61h, 6Dh, 65h, 74h, 65h
    DB  72h, 73h, 20h, 3Ch, 0Dh, 0Ah, 68h, 61h
    DB  6Ch, 74h, 20h, 6Fh, 6Eh, 20h, 65h, 72h
    DB  72h, 6Fh, 72h, 20h, 20h, 20h, 20h, 20h
    DB  20h, 20h, 20h, 6Ch, 6Fh, 6Fh, 70h, 20h
    DB  69h, 6Eh, 20h, 74h, 65h, 73h, 74h, 20h
    DB  20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h
    DB  62h, 6Fh, 6Fh, 74h, 20h, 61h, 66h, 74h
    DB  65h, 72h, 20h, 74h, 65h, 73h, 74h, 20h
    DB  20h, 20h, 20h, 20h, 20h, 73h, 75h, 70h
    DB  70h, 72h, 65h, 73h, 73h, 20h, 73h, 74h
    DB  61h, 74h, 75h, 73h, 20h, 63h, 68h, 65h
    DB  63h, 6Bh, 73h, 75h, 70h, 70h, 72h, 65h
    DB  73h, 73h, 20h, 64h, 61h, 74h, 61h, 20h
    DB  63h, 68h, 65h, 63h, 6Bh, 20h, 20h, 12h
    DB  74h, 65h, 73h, 74h, 20h, 6Eh, 6Fh, 2Eh
    DB  3Ah, 20h, 74h, 6Fh, 6Fh, 20h, 62h, 69h
    DB  67h, 21h, FFh, 2Dh, 2Dh, 48h, 41h, 4Ch
    DB  54h, 45h, 44h, 2Dh, 2Dh, 0Dh, 0Ah, 2Ah
    DB  2Ah, 2Ah, 2Ah, 20h, 70h, 61h, 73h, 73h
    DB  20h, 3Ah, 0Dh, 0Ah, 2Dh, 2Dh, 2Dh, 2Dh
    DB  20h, 4Dh, 45h, 4Eh, 55h, 20h, 2Dh, 2Dh
    DB  2Dh, 2Dh, 0Dh, 0Ah, 3Ch, 30h, 3Eh, 3Ah
    DB  20h, 70h, 72h, 6Fh, 63h, 65h, 65h, 64h
    DB  20h, 74h, 65h, 73h, 74h, 0Dh, 0Ah, 3Ch
    DB  31h, 3Eh, 3Ah, 20h, 6Ch, 69h, 73h, 74h
    DB  20h, 6Fh, 66h, 20h, 74h, 65h, 73h, 74h
    DB  73h, 0Dh, 0Ah, 3Ch, 32h, 3Eh, 3Ah, 20h
    DB  65h, 6Eh, 74h, 65h, 72h, 20h, 73h, 6Eh
    DB  6Fh, 6Fh, 70h, 65h, 72h, 0Dh, 0Ah, 3Ch
    DB  33h, 3Eh, 3Ah, 20h, 63h, 68h, 61h, 6Eh
    DB  67h, 65h, 20h, 70h, 61h, 72h, 61h, 6Dh
    DB  65h, 74h, 65h, 72h, 73h, 0Dh, 0Ah, 3Ch
    DB  34h, 3Eh, 3Ah, 20h, 73h, 68h, 6Fh, 77h
    DB  20h, 68h, 61h, 72h, 64h, 77h, 61h, 72h
    DB  65h, 20h, 63h, 6Fh, 6Eh, 66h, 69h, 67h
    DB  75h, 72h, 61h, 74h, 69h, 6Fh, 6Eh, 0Dh
    DB  0Ah

; ----------------------------------------------------------------------------
; DATA-BLOK 008:  v2.1 0x2555 = v4.3 0x0813 = v6.0 0x0813  (39 B)
;   [streng]  SELECT FROM MENU : RAM size, NET, D
;   læsbart:
;   ....SELECT FROM MENU :.RAM size, NET, D
shared_data_2555:
    DB  0Dh, 0Ah, 0Dh, 0Ah, 53h, 45h, 4Ch, 45h
    DB  43h, 54h, 20h, 46h, 52h, 4Fh, 4Dh, 20h
    DB  4Dh, 45h, 4Eh, 55h, 20h, 3Ah, FFh, 52h
    DB  41h, 4Dh, 20h, 73h, 69h, 7Ah, 65h, 2Ch
    DB  20h, 4Eh, 45h, 54h, 2Ch, 20h, 44h

; ----------------------------------------------------------------------------
; DATA-BLOK 009:  v2.1 0x258C = v4.3 0x0848 = v6.0 0x0848  (37 B)
;   [streng]   controller  KB  YES     KB  NO     
;   læsbart:
;    controller.. KB  YES     KB  NO     
shared_data_258C:
    DB  20h, 63h, 6Fh, 6Eh, 74h, 72h, 6Fh, 6Ch
    DB  6Ch, 65h, 72h, 0Dh, 0Ah, 20h, 4Bh, 42h
    DB  20h, 20h, 59h, 45h, 53h, 20h, 20h, 20h
    DB  20h, 20h, 4Bh, 42h, 20h, 20h, 4Eh, 4Fh
    DB  20h, 20h, 20h, 20h, 20h

; ----------------------------------------------------------------------------
; DATA-BLOK 010:  v2.1 0x26E7 = v4.3 0x095E = v6.0 0x095E  (121 B)
;   [streng]  RAM refresh test : not refreshed iAPX186 Timer test : counti
;   læsbart:
;   RAM refresh test :.not refreshed.iAPX186 Timer test :.counting error.iAP
;   X186 DMA test :.data error..transfer count error.
shared_data_26E7:
    DB  52h, 41h, 4Dh, 20h, 72h, 65h, 66h, 72h
    DB  65h, 73h, 68h, 20h, 74h, 65h, 73h, 74h
    DB  20h, 3Ah, 0Dh, 6Eh, 6Fh, 74h, 20h, 72h
    DB  65h, 66h, 72h, 65h, 73h, 68h, 65h, 64h
    DB  01h, 69h, 41h, 50h, 58h, 31h, 38h, 36h
    DB  20h, 54h, 69h, 6Dh, 65h, 72h, 20h, 74h
    DB  65h, 73h, 74h, 20h, 3Ah, 0Eh, 63h, 6Fh
    DB  75h, 6Eh, 74h, 69h, 6Eh, 67h, 20h, 65h
    DB  72h, 72h, 6Fh, 72h, 05h, 69h, 41h, 50h
    DB  58h, 31h, 38h, 36h, 20h, 44h, 4Dh, 41h
    DB  20h, 74h, 65h, 73h, 74h, 20h, 3Ah, 0Ah
    DB  64h, 61h, 74h, 61h, 20h, 65h, 72h, 72h
    DB  6Fh, 72h, 01h, 14h, 74h, 72h, 61h, 6Eh
    DB  73h, 66h, 65h, 72h, 20h, 63h, 6Fh, 75h
    DB  6Eh, 74h, 20h, 65h, 72h, 72h, 6Fh, 72h
    DB  05h

; ----------------------------------------------------------------------------
; DATA-BLOK 011:  v2.1 0x2764 = v4.3 0x09DB = v6.0 0x09DB  (168 B)
;   [streng]  8259 interrupt test :iAPX186 interrupt test : interrupt time
;   læsbart:
;   8259 interrupt test :iAPX186 interrupt test :.interrupt timeout..illegal
;    interrupt serviced..timeout..illegal level serviced.Keyboard :.Test res
;   ult.no result received, 
shared_data_2764:
    DB  38h, 32h, 35h, 39h, 20h, 69h, 6Eh, 74h
    DB  65h, 72h, 72h, 75h, 70h, 74h, 20h, 74h
    DB  65h, 73h, 74h, 20h, 3Ah, 69h, 41h, 50h
    DB  58h, 31h, 38h, 36h, 20h, 69h, 6Eh, 74h
    DB  65h, 72h, 72h, 75h, 70h, 74h, 20h, 74h
    DB  65h, 73h, 74h, 20h, 3Ah, 11h, 69h, 6Eh
    DB  74h, 65h, 72h, 72h, 75h, 70h, 74h, 20h
    DB  74h, 69h, 6Dh, 65h, 6Fh, 75h, 74h, FFh
    DB  1Ah, 69h, 6Ch, 6Ch, 65h, 67h, 61h, 6Ch
    DB  20h, 69h, 6Eh, 74h, 65h, 72h, 72h, 75h
    DB  70h, 74h, 20h, 73h, 65h, 72h, 76h, 69h
    DB  63h, 65h, 64h, 04h, 07h, 74h, 69h, 6Dh
    DB  65h, 6Fh, 75h, 74h, FFh, 16h, 69h, 6Ch
    DB  6Ch, 65h, 67h, 61h, 6Ch, 20h, 6Ch, 65h
    DB  76h, 65h, 6Ch, 20h, 73h, 65h, 72h, 76h
    DB  69h, 63h, 65h, 64h, 04h, 4Bh, 65h, 79h
    DB  62h, 6Fh, 61h, 72h, 64h, 20h, 3Ah, 0Bh
    DB  54h, 65h, 73h, 74h, 20h, 72h, 65h, 73h
    DB  75h, 6Ch, 74h, 03h, 6Eh, 6Fh, 20h, 72h
    DB  65h, 73h, 75h, 6Ch, 74h, 20h, 72h, 65h
    DB  63h, 65h, 69h, 76h, 65h, 64h, 2Ch, 20h

; ----------------------------------------------------------------------------
; DATA-BLOK 012:  v2.1 0x2768 = v4.3 0x09F7 = v6.0 0x09F7  (17 B)
;   [streng]   interrupt test :
;   læsbart:
;    interrupt test :
shared_data_2768:
    DB  20h, 69h, 6Eh, 74h, 65h, 72h, 72h, 75h
    DB  70h, 74h, 20h, 74h, 65h, 73h, 74h, 20h
    DB  3Ah

; ----------------------------------------------------------------------------
; DATA-BLOK 013:  v2.1 0x2780 = v4.3 0x09DF = v6.0 0x09DF  (17 B)
;   [streng]   interrupt test :
;   læsbart:
;    interrupt test :
shared_data_2780:
    DB  20h, 69h, 6Eh, 74h, 65h, 72h, 72h, 75h
    DB  70h, 74h, 20h, 74h, 65h, 73h, 74h, 20h
    DB  3Ah

; ----------------------------------------------------------------------------
; DATA-BLOK 014:  v2.1 0x27A5 = v4.3 0x04C7 = v6.0 0x04C7  (17 B)
;   [streng]  illegal interrupt
;   læsbart:
;   illegal interrupt
shared_data_27A5:
    DB  69h, 6Ch, 6Ch, 65h, 67h, 61h, 6Ch, 20h
    DB  69h, 6Eh, 74h, 65h, 72h, 72h, 75h, 70h
    DB  74h

; ----------------------------------------------------------------------------
; DATA-BLOK 015:  v2.1 0x280C = v4.3 0x0B03 = v6.0 0x0B03  (233 B)
;   [binær data]  LAN 82586 :No Network Controller Self Diagnostic error Trans
;   læsbart:
;   LAN 82586 :No Network Controller...Self Diagnostic error..Transmit Statu
;   s error..Loop Back Data error..Missing interrupt..Receive Status error..
;   ....dLd.................f.`............8d..........8d..........bd.......
;   .........bd.$....
shared_data_280C:
    DB  4Ch, 41h, 4Eh, 20h, 38h, 32h, 35h, 38h
    DB  36h, 20h, 3Ah, 4Eh, 6Fh, 20h, 4Eh, 65h
    DB  74h, 77h, 6Fh, 72h, 6Bh, 20h, 43h, 6Fh
    DB  6Eh, 74h, 72h, 6Fh, 6Ch, 6Ch, 65h, 72h
    DB  0Dh, 0Ah, 15h, 53h, 65h, 6Ch, 66h, 20h
    DB  44h, 69h, 61h, 67h, 6Eh, 6Fh, 73h, 74h
    DB  69h, 63h, 20h, 65h, 72h, 72h, 6Fh, 72h
    DB  07h, 15h, 54h, 72h, 61h, 6Eh, 73h, 6Dh
    DB  69h, 74h, 20h, 53h, 74h, 61h, 74h, 75h
    DB  73h, 20h, 65h, 72h, 72h, 6Fh, 72h, 07h
    DB  14h, 4Ch, 6Fh, 6Fh, 70h, 20h, 42h, 61h
    DB  63h, 6Bh, 20h, 44h, 61h, 74h, 61h, 20h
    DB  65h, 72h, 72h, 6Fh, 72h, 02h, 11h, 4Dh
    DB  69h, 73h, 73h, 69h, 6Eh, 67h, 20h, 69h
    DB  6Eh, 74h, 65h, 72h, 72h, 75h, 70h, 74h
    DB  FFh, 14h, 52h, 65h, 63h, 65h, 69h, 76h
    DB  65h, 20h, 53h, 74h, 61h, 74h, 75h, 73h
    DB  20h, 65h, 72h, 72h, 6Fh, 72h, 07h, 00h
    DB  00h, 00h, 00h, 1Ah, 64h, 4Ch, 64h, 00h
    DB  00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
    DB  00h, 02h, E0h, 00h, 00h, 0Ch, 08h, 00h
    DB  66h, 00h, 60h, 00h, F2h, 01h, 00h, 10h
    DB  00h, 00h, 00h, 04h, E0h, 00h, 00h, 38h
    DB  64h, FFh, FFh, FFh, FFh, FFh, FFh, 00h
    DB  00h, 10h, 80h, 38h, 64h, 00h, 04h, 00h
    DB  00h, 00h, 00h, 00h, C0h, 00h, 00h, 62h
    DB  64h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
    DB  00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
    DB  00h, 62h, 64h, 00h, 24h, 00h, 00h, 10h
    DB  80h

; ----------------------------------------------------------------------------
; DATA-BLOK 016:  v2.1 0x28F5 = v4.3 0x0A83 = v6.0 0x0A83  (68 B)
;   [streng]  PPI 8255 : port, bit error Non volatile memory : Incorrect c
;   læsbart:
;   PPI 8255 :.port, bit error.Non volatile memory :.Incorrect checksum.
shared_data_28F5:
    DB  50h, 50h, 49h, 20h, 38h, 32h, 35h, 35h
    DB  20h, 3Ah, 0Fh, 70h, 6Fh, 72h, 74h, 2Ch
    DB  20h, 62h, 69h, 74h, 20h, 65h, 72h, 72h
    DB  6Fh, 72h, 02h, 4Eh, 6Fh, 6Eh, 20h, 76h
    DB  6Fh, 6Ch, 61h, 74h, 69h, 6Ch, 65h, 20h
    DB  6Dh, 65h, 6Dh, 6Fh, 72h, 79h, 20h, 3Ah
    DB  12h, 49h, 6Eh, 63h, 6Fh, 72h, 72h, 65h
    DB  63h, 74h, 20h, 63h, 68h, 65h, 63h, 6Bh
    DB  73h, 75h, 6Dh, 03h

; ----------------------------------------------------------------------------
; DATA-BLOK 017:  v2.1 0x293F = v4.3 0x0AC7 = v6.0 0x0AC7  (60 B)
;   [binær data]  Centronic Interface : control signals data signals   `
;   læsbart:
;   Centronic Interface :.control signals..data signals.... .`..
shared_data_293F:
    DB  43h, 65h, 6Eh, 74h, 72h, 6Fh, 6Eh, 69h
    DB  63h, 20h, 49h, 6Eh, 74h, 65h, 72h, 66h
    DB  61h, 63h, 65h, 20h, 3Ah, 0Fh, 63h, 6Fh
    DB  6Eh, 74h, 72h, 6Fh, 6Ch, 20h, 73h, 69h
    DB  67h, 6Eh, 61h, 6Ch, 73h, 02h, 0Ch, 64h
    DB  61h, 74h, 61h, 20h, 73h, 69h, 67h, 6Eh
    DB  61h, 6Ch, 73h, 02h, 00h, 00h, 01h, 20h
    DB  05h, 60h, 00h, 00h

; ----------------------------------------------------------------------------
; DATA-BLOK 018:  v2.1 0x29A2 = v4.3 0x0CBC = v6.0 0x0CBC  (42 B)
;   [streng]  Display test :type <1> : to freeze picture
;   læsbart:
;   Display test :type <1> : to freeze picture
shared_data_29A2:
    DB  44h, 69h, 73h, 70h, 6Ch, 61h, 79h, 20h
    DB  74h, 65h, 73h, 74h, 20h, 3Ah, 74h, 79h
    DB  70h, 65h, 20h, 3Ch, 31h, 3Eh, 20h, 3Ah
    DB  20h, 74h, 6Fh, 20h, 66h, 72h, 65h, 65h
    DB  7Ah, 65h, 20h, 70h, 69h, 63h, 74h, 75h
    DB  72h, 65h

; ----------------------------------------------------------------------------
; DATA-BLOK 019:  v2.1 0x29D3 = v4.3 0x0AC7 = v6.0 0x0AC7  (60 B)
;   [binær data]  Centronic Interface : control signals data signals   `
;   læsbart:
;   Centronic Interface :.control signals..data signals.... .`..
shared_data_29D3:
    DB  43h, 65h, 6Eh, 74h, 72h, 6Fh, 6Eh, 69h
    DB  63h, 20h, 49h, 6Eh, 74h, 65h, 72h, 66h
    DB  61h, 63h, 65h, 20h, 3Ah, 0Fh, 63h, 6Fh
    DB  6Eh, 74h, 72h, 6Fh, 6Ch, 20h, 73h, 69h
    DB  67h, 6Eh, 61h, 6Ch, 73h, 02h, 0Ch, 64h
    DB  61h, 74h, 61h, 20h, 73h, 69h, 67h, 6Eh
    DB  61h, 6Ch, 73h, 02h, 00h, 00h, 01h, 20h
    DB  05h, 60h, 00h, 00h

; ----------------------------------------------------------------------------
; DATA-BLOK 020:  v2.1 0x2A0F = v4.3 0x0CE6 = v6.0 0x0CE6  (110 B)
;   [binær data]  Flexible disk : Data lost  CRC error  Record not found  Seek
;   læsbart:
;   Flexible disk :.Data lost ..CRC error ..Record not found ..Seek error ..
;   NOT READY ....F.."..K..L.....#.....L..
shared_data_2A0F:
    DB  46h, 6Ch, 65h, 78h, 69h, 62h, 6Ch, 65h
    DB  20h, 64h, 69h, 73h, 6Bh, 20h, 3Ah, 0Ah
    DB  44h, 61h, 74h, 61h, 20h, 6Ch, 6Fh, 73h
    DB  74h, 20h, 07h, 0Ah, 43h, 52h, 43h, 20h
    DB  65h, 72h, 72h, 6Fh, 72h, 20h, 07h, 11h
    DB  52h, 65h, 63h, 6Fh, 72h, 64h, 20h, 6Eh
    DB  6Fh, 74h, 20h, 66h, 6Fh, 75h, 6Eh, 64h
    DB  20h, 07h, 0Bh, 53h, 65h, 65h, 6Bh, 20h
    DB  65h, 72h, 72h, 6Fh, 72h, 20h, 07h, 0Ah
    DB  4Eh, 4Fh, 54h, 20h, 52h, 45h, 41h, 44h
    DB  59h, 20h, 07h, 00h, 01h, 00h, 46h, 07h
    DB  01h, 22h, 03h, 00h, 4Bh, 06h, 01h, 4Ch
    DB  05h, 00h, 14h, 02h, 01h, 23h, 04h, 00h
    DB  00h, 02h, 01h, 4Ch, 01h, 01h

; ----------------------------------------------------------------------------
; DATA-BLOK 021:  v2.1 0x2E94 = v4.3 0x0FCA = v6.0 0x0FCA  (17 B)
;   [streng]  CONFIGURATION OF 
;   læsbart:
;   CONFIGURATION OF 
shared_data_2E94:
    DB  43h, 4Fh, 4Eh, 46h, 49h, 47h, 55h, 52h
    DB  41h, 54h, 49h, 4Fh, 4Eh, 20h, 4Fh, 46h
    DB  20h

; ----------------------------------------------------------------------------
; DATA-BLOK 022:  v2.1 0x319A = v4.3 0x0DEE = v6.0 0x0DEE  (58 B)
;   [streng]  NON EXISTING MEDIUMINSERT DISKETTEDISKETTE NOT FORMATTED
;   læsbart:
;   ..NON EXISTING MEDIUMINSERT DISKETTEDISKETTE NOT FORMATTED
shared_data_319A:
    DB  0Dh, 0Ah, 4Eh, 4Fh, 4Eh, 20h, 45h, 58h
    DB  49h, 53h, 54h, 49h, 4Eh, 47h, 20h, 4Dh
    DB  45h, 44h, 49h, 55h, 4Dh, 49h, 4Eh, 53h
    DB  45h, 52h, 54h, 20h, 44h, 49h, 53h, 4Bh
    DB  45h, 54h, 54h, 45h, 44h, 49h, 53h, 4Bh
    DB  45h, 54h, 54h, 45h, 20h, 4Eh, 4Fh, 54h
    DB  20h, 46h, 4Fh, 52h, 4Dh, 41h, 54h, 54h
    DB  45h, 44h

; ----------------------------------------------------------------------------
; DATA-BLOK 023:  v2.1 0x31D4 = v4.3 0x0ED7 = v6.0 0x0ED7  (35 B)
;   [streng]    LOADMEDIUM: SELECT LOADMEDIUM: 
;   læsbart:
;     LOADMEDIUM: SELECT LOADMEDIUM: ..
shared_data_31D4:
    DB  20h, 20h, 4Ch, 4Fh, 41h, 44h, 4Dh, 45h
    DB  44h, 49h, 55h, 4Dh, 3Ah, 20h, 53h, 45h
    DB  4Ch, 45h, 43h, 54h, 20h, 4Ch, 4Fh, 41h
    DB  44h, 4Dh, 45h, 44h, 49h, 55h, 4Dh, 3Ah
    DB  20h, 0Dh, 0Ah

; ----------------------------------------------------------------------------
; DATA-BLOK 024:  v2.1 0x32A2 = v4.3 0x0FBC = v6.0 0x0FBC  (47 B)
;   [streng]            K: CONFIGURATION OF NET PARAMETERS
;   læsbart:
;            ..K: CONFIGURATION OF NET PARAMETERS..
shared_data_32A2:
    DB  20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h
    DB  20h, 0Dh, 0Ah, 4Bh, 3Ah, 20h, 43h, 4Fh
    DB  4Eh, 46h, 49h, 47h, 55h, 52h, 41h, 54h
    DB  49h, 4Fh, 4Eh, 20h, 4Fh, 46h, 20h, 4Eh
    DB  45h, 54h, 20h, 50h, 41h, 52h, 41h, 4Dh
    DB  45h, 54h, 45h, 52h, 53h, 0Dh, 0Ah

; ----------------------------------------------------------------------------
; DATA-BLOK 025:  v2.1 0x32D2 = v4.3 0x0FC8 = v6.0 0x0FC8  (19 B)
;   [streng]  : CONFIGURATION OF 
;   læsbart:
;   : CONFIGURATION OF 
shared_data_32D2:
    DB  3Ah, 20h, 43h, 4Fh, 4Eh, 46h, 49h, 47h
    DB  55h, 52h, 41h, 54h, 49h, 4Fh, 4Eh, 20h
    DB  4Fh, 46h, 20h

; ----------------------------------------------------------------------------
; DATA-BLOK 026:  v2.1 0x32F9 = v4.3 0x0FC8 = v6.0 0x0FC8  (19 B)
;   [streng]  : CONFIGURATION OF 
;   læsbart:
;   : CONFIGURATION OF 
shared_data_32F9:
    DB  3Ah, 20h, 43h, 4Fh, 4Eh, 46h, 49h, 47h
    DB  55h, 52h, 41h, 54h, 49h, 4Fh, 4Eh, 20h
    DB  4Fh, 46h, 20h

; ----------------------------------------------------------------------------
; DATA-BLOK 027:  v2.1 0x3316 = v4.3 0x0FDE = v6.0 0x0FDE  (27 B)
;   [binær data]   PARAMETERS SELECT: 
;   læsbart:
;    PARAMETERS..SELECT: ......
shared_data_3316:
    DB  20h, 50h, 41h, 52h, 41h, 4Dh, 45h, 54h
    DB  45h, 52h, 53h, 0Dh, 0Ah, 53h, 45h, 4Ch
    DB  45h, 43h, 54h, 3Ah, 20h, 03h, 00h, 00h
    DB  00h, 00h, 00h

; ----------------------------------------------------------------------------
; DATA-BLOK 028:  v2.1 0x3383 = v4.3 0x105D = v6.0 0x1063  (44 B)
;   [streng]      error: 42    NDOS error (multisector)  
;   læsbart:
;      ..error: 42    NDOS error (multisector)  
shared_data_3383:
    DB  20h, 20h, 20h, 0Dh, 0Ah, 65h, 72h, 72h
    DB  6Fh, 72h, 3Ah, 20h, 34h, 32h, 20h, 20h
    DB  20h, 20h, 4Eh, 44h, 4Fh, 53h, 20h, 65h
    DB  72h, 72h, 6Fh, 72h, 20h, 28h, 6Dh, 75h
    DB  6Ch, 74h, 69h, 73h, 65h, 63h, 74h, 6Fh
    DB  72h, 29h, 20h, 20h

; ----------------------------------------------------------------------------
; DATA-BLOK 029:  v2.1 0x33AD = v4.3 0x108D = v6.0 0x1093  (33 B)
;   [streng]     error: 42    openfile error  
;   læsbart:
;     ..error: 42    openfile error  
shared_data_33AD:
    DB  20h, 20h, 0Dh, 0Ah, 65h, 72h, 72h, 6Fh
    DB  72h, 3Ah, 20h, 34h, 32h, 20h, 20h, 20h
    DB  20h, 6Fh, 70h, 65h, 6Eh, 66h, 69h, 6Ch
    DB  65h, 20h, 65h, 72h, 72h, 6Fh, 72h, 20h
    DB  20h

; ----------------------------------------------------------------------------
; DATA-BLOK 030:  v2.1 0x33CC = v4.3 0x10BC = v6.0 0x10C2  (33 B)
;   [streng]     error: 42    readfile error  
;   læsbart:
;     ..error: 42    readfile error  
shared_data_33CC:
    DB  20h, 20h, 0Dh, 0Ah, 65h, 72h, 72h, 6Fh
    DB  72h, 3Ah, 20h, 34h, 32h, 20h, 20h, 20h
    DB  20h, 72h, 65h, 61h, 64h, 66h, 69h, 6Ch
    DB  65h, 20h, 65h, 72h, 72h, 6Fh, 72h, 20h
    DB  20h

; ----------------------------------------------------------------------------
; DATA-BLOK 031:  v2.1 0x33EB = v4.3 0x10EB = v6.0 0x10F1  (33 B)
;   [streng]     error: 42    closefile error 
;   læsbart:
;     ..error: 42    closefile error 
shared_data_33EB:
    DB  20h, 20h, 0Dh, 0Ah, 65h, 72h, 72h, 6Fh
    DB  72h, 3Ah, 20h, 34h, 32h, 20h, 20h, 20h
    DB  20h, 63h, 6Ch, 6Fh, 73h, 65h, 66h, 69h
    DB  6Ch, 65h, 20h, 65h, 72h, 72h, 6Fh, 72h
    DB  20h

; ----------------------------------------------------------------------------
; DATA-BLOK 032:  v2.1 0x340B = v4.3 0x111B = v6.0 0x1121  (41 B)
;   [streng]    error: 41    transmission error       
;   læsbart:
;    ..error: 41    transmission error       
shared_data_340B:
    DB  20h, 0Dh, 0Ah, 65h, 72h, 72h, 6Fh, 72h
    DB  3Ah, 20h, 34h, 31h, 20h, 20h, 20h, 20h
    DB  74h, 72h, 61h, 6Eh, 73h, 6Dh, 69h, 73h
    DB  73h, 69h, 6Fh, 6Eh, 20h, 65h, 72h, 72h
    DB  6Fh, 72h, 20h, 20h, 20h, 20h, 20h, 20h
    DB  20h

; ----------------------------------------------------------------------------
; DATA-BLOK 033:  v2.1 0x3457 = v4.3 0x1174 = v6.0 0x117A  (46 B)
;   [streng]         error: 44    no connection to server  
;   læsbart:
;         ..error: 44    no connection to server  
shared_data_3457:
    DB  20h, 20h, 20h, 20h, 20h, 20h, 0Dh, 0Ah
    DB  65h, 72h, 72h, 6Fh, 72h, 3Ah, 20h, 34h
    DB  34h, 20h, 20h, 20h, 20h, 6Eh, 6Fh, 20h
    DB  63h, 6Fh, 6Eh, 6Eh, 65h, 63h, 74h, 69h
    DB  6Fh, 6Eh, 20h, 74h, 6Fh, 20h, 73h, 65h
    DB  72h, 76h, 65h, 72h, 20h, 20h

; ----------------------------------------------------------------------------
; DATA-BLOK 034:  v2.1 0x3483 = v4.3 0x11A7 = v6.0 0x11AD  (44 B)
;   [streng]     error: 45    no NDOS-answer from server 
;   læsbart:
;     ..error: 45    no NDOS-answer from server 
shared_data_3483:
    DB  20h, 20h, 0Dh, 0Ah, 65h, 72h, 72h, 6Fh
    DB  72h, 3Ah, 20h, 34h, 35h, 20h, 20h, 20h
    DB  20h, 6Eh, 6Fh, 20h, 4Eh, 44h, 4Fh, 53h
    DB  2Dh, 61h, 6Eh, 73h, 77h, 65h, 72h, 20h
    DB  66h, 72h, 6Fh, 6Dh, 20h, 73h, 65h, 72h
    DB  76h, 65h, 72h, 20h

; ----------------------------------------------------------------------------
; DATA-BLOK 035:  v2.1 0x34AE = v4.3 0x11D7 = v6.0 0x11DD  (36 B)
;   [streng]    error: 42    NDOS error (bufsize)
;   læsbart:
;    ..error: 42    NDOS error (bufsize)
shared_data_34AE:
    DB  20h, 0Dh, 0Ah, 65h, 72h, 72h, 6Fh, 72h
    DB  3Ah, 20h, 34h, 32h, 20h, 20h, 20h, 20h
    DB  4Eh, 44h, 4Fh, 53h, 20h, 65h, 72h, 72h
    DB  6Fh, 72h, 20h, 28h, 62h, 75h, 66h, 73h
    DB  69h, 7Ah, 65h, 29h

; ----------------------------------------------------------------------------
; DATA-BLOK 036:  v2.1 0x34D2 = v4.3 0x1207 = v6.0 0x120D  (57 B)
;   [streng]  error: 46    Ethernet controller initialization error
;   læsbart:
;   ..error: 46    Ethernet controller initialization error..
shared_data_34D2:
    DB  0Dh, 0Ah, 65h, 72h, 72h, 6Fh, 72h, 3Ah
    DB  20h, 34h, 36h, 20h, 20h, 20h, 20h, 45h
    DB  74h, 68h, 65h, 72h, 6Eh, 65h, 74h, 20h
    DB  63h, 6Fh, 6Eh, 74h, 72h, 6Fh, 6Ch, 6Ch
    DB  65h, 72h, 20h, 69h, 6Eh, 69h, 74h, 69h
    DB  61h, 6Ch, 69h, 7Ah, 61h, 74h, 69h, 6Fh
    DB  6Eh, 20h, 65h, 72h, 72h, 6Fh, 72h, 0Dh
    DB  0Ah

; ----------------------------------------------------------------------------
; DATA-BLOK 037:  v2.1 0x3520 = v4.3 0x1284 = v6.0 0x1330  (32 B)
;   [binær data]  A PASSWORD CCPM    
;   læsbart:
;   ....A........PASSWORD.CCPM    ..
shared_data_3520:
    DB  00h, 00h, 00h, 00h, 41h, 02h, 00h, 00h
    DB  00h, 00h, 00h, 02h, 02h, 50h, 41h, 53h
    DB  53h, 57h, 4Fh, 52h, 44h, 02h, 43h, 43h
    DB  50h, 4Dh, 20h, 20h, 20h, 20h, 00h, 00h

; ----------------------------------------------------------------------------
; DATA-BLOK 038:  v2.1 0x36F3 = v4.3 0x13A3 = v6.0 0x146F  (55 B)
;   [streng]  > Machine identification                       KBN: 
;   læsbart:
;   > Machine identification                       KBN: ...
shared_data_36F3:
    DB  3Eh, 20h, 4Dh, 61h, 63h, 68h, 69h, 6Eh
    DB  65h, 20h, 69h, 64h, 65h, 6Eh, 74h, 69h
    DB  66h, 69h, 63h, 61h, 74h, 69h, 6Fh, 6Eh
    DB  20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h
    DB  20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h
    DB  20h, 20h, 20h, 20h, 20h, 20h, 20h, 4Bh
    DB  42h, 4Eh, 3Ah, 20h, 0Dh, 0Ah, 03h

; ----------------------------------------------------------------------------
; DATA-BLOK 039:  v2.1 0x37DF = v4.3 0x1453 = v6.0 0x155B  (74 B)
;   [streng]  Configuration of Net Parameters: Y N  CCPM Select:   Type ne
;   læsbart:
;   .Configuration of Net Parameters:..Y..N.. CCPM..Select:  ..Type new valu
;   e 
shared_data_37DF:
    DB  FFh, 43h, 6Fh, 6Eh, 66h, 69h, 67h, 75h
    DB  72h, 61h, 74h, 69h, 6Fh, 6Eh, 20h, 6Fh
    DB  66h, 20h, 4Eh, 65h, 74h, 20h, 50h, 61h
    DB  72h, 61h, 6Dh, 65h, 74h, 65h, 72h, 73h
    DB  3Ah, 0Dh, 0Ah, 59h, 0Dh, 0Ah, 4Eh, 0Dh
    DB  0Ah, 20h, 43h, 43h, 50h, 4Dh, 0Dh, 0Ah
    DB  53h, 65h, 6Ch, 65h, 63h, 74h, 3Ah, 20h
    DB  20h, 0Dh, 0Ah, 54h, 79h, 70h, 65h, 20h
    DB  6Eh, 65h, 77h, 20h, 76h, 61h, 6Ch, 75h
    DB  65h, 20h

; ----------------------------------------------------------------------------
; DATA-BLOK 040:  v2.1 0x382B = v4.3 0x14A0 = v6.0 0x15A8  (17 B)
;   [streng]   press <RETURN>
;   læsbart:
;    press <RETURN>..
shared_data_382B:
    DB  20h, 70h, 72h, 65h, 73h, 73h, 20h, 3Ch
    DB  52h, 45h, 54h, 55h, 52h, 4Eh, 3Eh, 0Dh
    DB  0Ah

; --- fælles data-blokke: 40 ---
END
