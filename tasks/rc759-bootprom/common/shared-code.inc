; ============================================================================
; FELLES KODE-BLOKKE — RC759 v2.1  <->  RC750 v4.3 / v6.0
;
; Dokumentations-artfakt: blokke byte-identiske på tværs af alle tre PROMs,
; fra KODE-regionen (0x3844-0x7A2C). Blokkene er position-uafhængige
; (relative spring + faste immediates) og indeholder ingen PROM-relative
; absolute adresser — ellers ville de ikke være byte-identiske på forskellige
; offsets.
;
; STANDALONE: inkluderes IKKE af build-oraklerne. Formaalet er at dokumentere
; den delte herkomst af de eksterne binære artifakter.
;
; Provenans-format:  v2.1 0xXXXX = v4.3 0xYYYY = v6.0 0xZZZZ  (længde B)
;
; NB: variants-disassembleringen er regionsbaseret (statistik, ikke et fuldt
; listings-niveau), saa blokkeerne her er dokumenteret som bytes + provenans,
; ikke decode dem. Byte-direktiverne er ground truth.
;
; Genereret af tools/gen_common_includes.py — ikke-redigerbar.
; PROMs (roms/):
;   RC759 v2.1  ROA956/ROA955  crc32 3a777d56
;   RC750 v4.3  ROD398/ROD399  crc32 731d2f46
;   RC750 v6.0  ROE114/ROE115  crc32 32d220c0
; ============================================================================

; ----------------------------------------------------------------------------
; KODE-BLOK 001:  v2.1 0x3878 = v4.3 0x1557 = v6.0 0x1657  (40 B)
shared_code_3878:
    DB  00h, EBh, 00h, 86h, E0h, E4h, 56h, B9h, 1Eh, 00h, E2h, FEh, B0h, 00h, E6h, 5Ch
    DB  B9h, 1Eh, 00h, E2h, FEh, 86h, E0h, E6h, 5Ah, B9h, 1Eh, 00h, E2h, FEh, E6h, 56h
    DB  B9h, 1Eh, 00h, E2h, FEh, FFh, E7h, BAh

; ----------------------------------------------------------------------------
; KODE-BLOK 002:  v2.1 0x38E3 = v4.3 0x1609 = v6.0 0x1709  (25 B)
shared_code_38E3:
    DB  BAh, 58h, FFh, B8h, 00h, 00h, EFh, 83h, C2h, 02h, B8h, E8h, 03h, EFh, 83h, C2h
    DB  02h, EFh, 83h, C2h, 02h, B8h, 02h, C0h, EFh

; ----------------------------------------------------------------------------
; KODE-BLOK 003:  v2.1 0x3919 = v4.3 0x1683 = v6.0 0x1783  (47 B)
shared_code_3919:
    DB  BBh, 00h, 00h, B9h, 10h, 00h, B0h, F0h, BAh, 80h, 01h, 03h, D3h, EEh, F6h, D0h
    DB  43h, 43h, E2h, F4h, F7h, C5h, 00h, 02h, 75h, 17h, B8h, 00h, 00h, 8Bh, D8h, B9h
    DB  08h, 00h, 8Eh, C0h, 26h, 89h, 07h, E2h, FBh, 05h, 00h, 10h, 3Dh, 00h, 00h

; ----------------------------------------------------------------------------
; KODE-BLOK 004:  v2.1 0x3985 = v4.3 0x16F8 = v6.0 0x17F8  (17 B)
shared_code_3985:
    DB  B4h, 02h, B7h, 03h, 8Ah, DDh, D0h, C5h, D0h, C5h, D0h, C5h, D0h, C5h, FEh, CFh
    DB  74h

; ----------------------------------------------------------------------------
; KODE-BLOK 005:  v2.1 0x3997 = v4.3 0x170A = v6.0 0x180A  (17 B)
shared_code_3997:
    DB  80h, E5h, 0Fh, 80h, FDh, 0Ah, 73h, 05h, 80h, C5h, 30h, EBh, 03h, 80h, C5h, 37h
    DB  BAh

; ----------------------------------------------------------------------------
; KODE-BLOK 006:  v2.1 0x3A06 = v4.3 0x178B = v6.0 0x188B  (91 B)
shared_code_3A06:
    DB  8Eh, C0h, BBh, 00h, 20h, B0h, 01h, F0h, 26h, 86h, 07h, 3Ch, 01h, 74h, F6h, 43h
    DB  26h, C6h, 07h, 01h, 43h, B0h, 40h, F7h, 06h, 2Dh, 01h, 00h, 20h, 74h, 02h, B0h
    DB  C0h, 26h, 88h, 07h, BAh, 40h, 02h, EFh, 07h, 5Ah, 5Bh, 58h, C3h, 50h, 51h, 56h
    DB  57h, 06h, 1Eh, 55h, 2Eh, A1h, 02h, 00h, 8Eh, D8h, BDh, 37h, 01h, 3Eh, 8Bh, 46h
    DB  00h, 80h, FCh, 18h, 73h, 28h, 80h, FCh, 17h, 72h, 4Eh, FEh, CCh, 3Eh, 89h, 46h
    DB  00h, BEh, 44h, 31h, BFh, A4h, 30h, B9h, DFh, 06h, FCh

; ----------------------------------------------------------------------------
; KODE-BLOK 007:  v2.1 0x3A08 = v4.3 0x1DDE = v6.0 0x1EDE  (17 B)
shared_code_3A08:
    DB  BBh, 00h, 20h, B0h, 01h, F0h, 26h, 86h, 07h, 3Ch, 01h, 74h, F6h, 43h, 26h, C6h
    DB  07h

; ----------------------------------------------------------------------------
; KODE-BLOK 008:  v2.1 0x3A64 = v4.3 0x17E9 = v6.0 0x18E9  (42 B)
shared_code_3A64:
    DB  8Eh, C0h, 8Eh, D8h, EBh, 00h, F3h, A5h, B0h, 20h, 26h, 88h, 47h, 04h, EBh, 2Bh
    DB  80h, FCh, 2Fh, 72h, 26h, 80h, FCh, 30h, 73h, 21h, FEh, CCh, 3Eh, 89h, 46h, 00h
    DB  BEh, 44h, 41h, BFh, A4h, 40h, B9h, DFh, 06h, FCh

; ----------------------------------------------------------------------------
; KODE-BLOK 009:  v2.1 0x3A91 = v4.3 0x1816 = v6.0 0x1916  (84 B)
shared_code_3A91:
    DB  8Eh, C0h, 8Eh, D8h, EBh, 00h, F3h, A5h, B0h, 20h, 26h, 88h, 47h, 04h, 5Dh, 1Fh
    DB  07h, 5Fh, 5Eh, 59h, 58h, C3h, 1Eh, 55h, 2Eh, A1h, 02h, 00h, 8Eh, D8h, BDh, 37h
    DB  01h, 3Eh, 8Bh, 46h, 00h, 5Dh, 1Fh, C3h, 53h, 1Eh, 55h, 3Ch, 50h, 72h, 06h, 2Ch
    DB  50h, FEh, C4h, EBh, F6h, 2Eh, 8Bh, 1Eh, 02h, 00h, 8Eh, DBh, BDh, 37h, 01h, 3Eh
    DB  89h, 46h, 00h, 5Dh, 1Fh, 5Bh, C3h, 50h, 53h, 52h, 1Eh, 06h, 55h, 2Eh, 8Bh, 1Eh
    DB  02h, 00h, 8Eh, DBh

; ----------------------------------------------------------------------------
; KODE-BLOK 010:  v2.1 0x3AE8 = v4.3 0x186E = v6.0 0x196E  (59 B)
shared_code_3AE8:
    DB  8Eh, C3h, BDh, 37h, 01h, BBh, 00h, 30h, 3Eh, 8Bh, 56h, 00h, 80h, FEh, 30h, 75h
    DB  07h, BBh, 00h, 50h, B6h, 00h, EBh, 0Bh, 80h, FEh, 18h, 72h, 06h, BBh, 00h, 40h
    DB  80h, EEh, 18h, F7h, 06h, 2Dh, 01h, 00h, 01h, 75h, 12h, F7h, 06h, 2Dh, 01h, 00h
    DB  80h, 75h, 07h, 80h, 3Eh, 20h, 01h, 00h, 74h, 03h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 011:  v2.1 0x3B35 = v4.3 0x18BB = v6.0 0x19BB  (22 B)
shared_code_3B35:
    DB  02h, DAh, 02h, DAh, 81h, C3h, A0h, 00h, FEh, CEh, 80h, FEh, 00h, 7Dh, F5h, 81h
    DB  EBh, A0h, 00h, 8Ah, E0h, 80h

; ----------------------------------------------------------------------------
; KODE-BLOK 012:  v2.1 0x3B63 = v4.3 0x18D0 = v6.0 0x19D0  (18 B)
shared_code_3B63:
    DB  80h, E4h, 7Fh, 80h, FCh, 61h, 72h, 05h, 80h, ECh, 20h, 8Ah, C4h, 26h, 88h, 47h
    DB  04h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 013:  v2.1 0x3B7D = v4.3 0x18EA = v6.0 0x19EA  (50 B)
shared_code_3B7D:
    DB  FEh, 5Dh, 07h, 1Fh, 5Ah, 5Bh, 58h, C3h, 50h, 53h, 51h, 8Bh, C8h, B4h, 02h, B7h
    DB  03h, 8Ah, DDh, D0h, C5h, D0h, C5h, D0h, C5h, D0h, C5h, FEh, CFh, 74h, 19h, 80h
    DB  E5h, 0Fh, 80h, FDh, 0Ah, 73h, 05h, 80h, C5h, 30h, EBh, 03h, 80h, C5h, 37h, 8Ah
    DB  C5h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 014:  v2.1 0x3B8A = v4.3 0x16F8 = v6.0 0x17F8  (17 B)
shared_code_3B8A:
    DB  B4h, 02h, B7h, 03h, 8Ah, DDh, D0h, C5h, D0h, C5h, D0h, C5h, D0h, C5h, FEh, CFh
    DB  74h

; ----------------------------------------------------------------------------
; KODE-BLOK 015:  v2.1 0x3B9C = v4.3 0x170A = v6.0 0x180A  (16 B)
shared_code_3B9C:
    DB  80h, E5h, 0Fh, 80h, FDh, 0Ah, 73h, 05h, 80h, C5h, 30h, EBh, 03h, 80h, C5h, 37h

; ----------------------------------------------------------------------------
; KODE-BLOK 016:  v2.1 0x3BB0 = v4.3 0x191D = v6.0 0x1A1D  (38 B)
shared_code_3BB0:
    DB  FFh, 8Ah, EBh, EBh, E3h, 8Ah, E9h, FEh, CCh, 75h, D1h, 59h, 5Bh, 58h, C3h, 10h
    DB  27h, E8h, 03h, 64h, 00h, 0Ah, 00h, 01h, 00h, 00h, 00h, 53h, 52h, 56h, BEh, 00h
    DB  00h, 2Bh, D2h, 2Eh, F7h, BCh

; ----------------------------------------------------------------------------
; KODE-BLOK 017:  v2.1 0x3BDF = v4.3 0x194C = v6.0 0x1A4C  (28 B)
shared_code_3BDF:
    DB  46h, 46h, 8Bh, C2h, 83h, FEh, 0Ah, 75h, E9h, 5Eh, 5Ah, 5Bh, C3h, 50h, 53h, 51h
    DB  1Eh, 8Bh, D8h, 2Eh, A1h, 00h, 00h, 8Eh, D8h, 8Ah, 07h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 018:  v2.1 0x3C12 = v4.3 0x1975 = v6.0 0x1A75  (48 B)
shared_code_3C12:
    DB  C3h, 1Eh, 06h, 2Eh, 8Eh, 1Eh, 02h, 00h, 2Eh, 8Eh, 06h, 00h, 00h, 80h, 3Eh, 32h
    DB  01h, FFh, 74h, 05h, FBh, F4h, FAh, EBh, F4h, C6h, 06h, 32h, 01h, 00h, A0h, 33h
    DB  01h, 07h, 1Fh, C3h, 3Ch, 0Eh, 75h, 0Dh, 80h, 3Eh, 2Fh, 01h, 02h, 72h, 06h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 019:  v2.1 0x3C47 = v4.3 0x19AA = v6.0 0x1AAA  (33 B)
shared_code_3C47:
    DB  3Ch, 1Dh, 75h, 04h, FEh, 06h, 2Fh, 01h, 3Ch, 9Dh, 75h, 04h, FEh, 0Eh, 2Fh, 01h
    DB  3Ch, 37h, 75h, 04h, FEh, 06h, 2Fh, 01h, 3Ch, B7h, 75h, 04h, FEh, 0Eh, 2Fh, 01h
    DB  C3h

; ----------------------------------------------------------------------------
; KODE-BLOK 020:  v2.1 0x3CA1 = v4.3 0x1A27 = v6.0 0x1B27  (28 B)
shared_code_3CA1:
    DB  43h, 26h, 8Ah, 07h, A2h, 33h, 01h, F7h, 06h, 2Dh, 01h, 00h, 20h, 75h, 07h, 3Ch
    DB  20h, 74h, 03h, A2h, 67h, 00h, C6h, 06h, 32h, 01h, FFh, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 021:  v2.1 0x3CD8 = v4.3 0x1A72 = v6.0 0x1B72  (32 B)
shared_code_3CD8:
    DB  58h, CFh, 50h, 52h, 50h, BAh, 58h, FFh, B8h, 00h, 00h, EFh, 83h, C2h, 02h, 58h
    DB  EFh, 83h, C2h, 02h, EFh, 83h, C2h, 02h, B8h, 03h, C0h, EFh, B8h, 10h, 27h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 022:  v2.1 0x3D11 = v4.3 0x1AE8 = v6.0 0x1BE8  (66 B)
shared_code_3D11:
    DB  FAh, B8h, 00h, F0h, 8Eh, C0h, BBh, FFh, FFh, B8h, 00h, 40h, D1h, E0h, 48h, 8Bh
    DB  D3h, 2Bh, D0h, 4Bh, 33h, C0h, 8Bh, C8h, 26h, 8Bh, 0Fh, 02h, E5h, 02h, C1h, 4Bh
    DB  4Bh, 3Bh, DAh, 73h, F3h, 3Dh, 00h, 00h, 74h, 4Dh, 8Bh, C8h, 2Eh, A1h, 02h, 00h
    DB  8Eh, D8h, 89h, 0Eh, 25h, 01h, C6h, 06h, 20h, 01h, 01h, 2Eh, A1h, 00h, 00h, 8Eh
    DB  D8h, BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 023:  v2.1 0x3D68 = v4.3 0x1B3F = v6.0 0x1C3F  (40 B)
shared_code_3D68:
    DB  8Eh, C0h, BBh, 00h, 20h, B0h, 01h, F0h, 26h, 86h, 07h, 3Ch, 01h, 74h, F6h, 26h
    DB  C6h, 47h, 01h, 03h, BAh, 40h, 02h, EFh, 8Bh, 2Eh, 2Dh, 01h, 8Bh, 26h, 30h, 01h
    DB  FDh, B8h, AAh, 55h, B1h, 02h, BAh, 00h

; ----------------------------------------------------------------------------
; KODE-BLOK 024:  v2.1 0x3D6D = v4.3 0x7F9D = v6.0 0x7F9D  (19 B)
shared_code_3D6D:
    DB  B0h, 01h, F0h, 26h, 86h, 07h, 3Ch, 01h, 74h, F6h, 26h, C6h, 47h, 01h, 03h, BAh
    DB  40h, 02h, EFh

; ----------------------------------------------------------------------------
; KODE-BLOK 025:  v2.1 0x3D91 = v4.3 0x1B68 = v6.0 0x1C68  (110 B)
shared_code_3D91:
    DB  8Eh, C2h, BFh, FEh, 7Fh, F7h, D0h, F7h, D0h, ABh, 83h, FFh, FEh, 73h, 0Eh, ABh
    DB  83h, FFh, FEh, 73h, 08h, ABh, 83h, FFh, FEh, 73h, 02h, EBh, EAh, 8Eh, DAh, BEh
    DB  FEh, 7Fh, B8h, AAh, 55h, 80h, F9h, 02h, 74h, 02h, F7h, D0h, 8Bh, D0h, ADh, 3Bh
    DB  C2h, 75h, 2Eh, 83h, FEh, FEh, 73h, 18h, ADh, 3Bh, C2h, 75h, 24h, 83h, FEh, FEh
    DB  73h, 0Eh, ADh, 3Bh, C2h, 75h, 1Ah, 83h, FEh, FEh, 73h, 04h, F7h, D2h, EBh, DEh
    DB  FEh, C9h, 80h, F9h, 00h, 74h, 07h, B8h, AAh, 55h, F7h, D0h, EBh, 9Fh, E9h, BAh
    DB  00h, 46h, 46h, 8Eh, D2h, 8Eh, C0h, 2Eh, A1h, 00h, 00h, 8Eh, D8h, BBh

; ----------------------------------------------------------------------------
; KODE-BLOK 026:  v2.1 0x3E19 = v4.3 0x1BF0 = v6.0 0x1CF0  (22 B)
shared_code_3E19:
    DB  2Eh, A1h, 02h, 00h, 8Eh, D8h, 89h, 0Eh, 27h, 01h, C6h, 06h, 20h, 01h, 02h, 2Eh
    DB  A1h, 00h, 00h, 8Eh, D8h, BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 027:  v2.1 0x3E40 = v4.3 0x1C17 = v6.0 0x1D17  (19 B)
shared_code_3E40:
    DB  8Bh, CEh, 2Eh, A1h, 02h, 00h, 8Eh, D8h, 89h, 0Eh, 21h, 01h, 2Eh, A1h, 00h, 00h
    DB  8Eh, D8h, BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 028:  v2.1 0x3E42 = v4.3 0x1FEA = v6.0 0x20EA  (17 B)
shared_code_3E42:
    DB  2Eh, A1h, 02h, 00h, 8Eh, D8h, 89h, 0Eh, 21h, 01h, 2Eh, A1h, 00h, 00h, 8Eh, D8h
    DB  BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 029:  v2.1 0x3E63 = v4.3 0x1C3A = v6.0 0x1D3A  (20 B)
shared_code_3E63:
    DB  FAh, 8Ch, D1h, 2Eh, A1h, 02h, 00h, 8Eh, D8h, 89h, 0Eh, 23h, 01h, 2Eh, A1h, 00h
    DB  00h, 8Eh, D8h, BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 030:  v2.1 0x3E66 = v4.3 0x200F = v6.0 0x210F  (17 B)
shared_code_3E66:
    DB  2Eh, A1h, 02h, 00h, 8Eh, D8h, 89h, 0Eh, 23h, 01h, 2Eh, A1h, 00h, 00h, 8Eh, D8h
    DB  BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 031:  v2.1 0x3E87 = v4.3 0x1C5E = v6.0 0x1D5E  (20 B)
shared_code_3E87:
    DB  FAh, 8Ch, C1h, 2Eh, A1h, 02h, 00h, 8Eh, D8h, 89h, 0Eh, 25h, 01h, 2Eh, A1h, 00h
    DB  00h, 8Eh, D8h, BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 032:  v2.1 0x3E8A = v4.3 0x2034 = v6.0 0x2134  (17 B)
shared_code_3E8A:
    DB  2Eh, A1h, 02h, 00h, 8Eh, D8h, 89h, 0Eh, 25h, 01h, 2Eh, A1h, 00h, 00h, 8Eh, D8h
    DB  BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 033:  v2.1 0x3F76 = v4.3 0x1CED = v6.0 0x1DED  (55 B)
shared_code_3F76:
    DB  BFh, 00h, 30h, B8h, 00h, 8Eh, ABh, 33h, C0h, B9h, D0h, 07h, F3h, ABh, BFh, 00h
    DB  40h, B8h, 00h, 8Eh, ABh, 33h, C0h, B9h, D0h, 07h, F3h, ABh, 33h, C0h, BFh, 00h
    DB  50h, B9h, 50h, 00h, F3h, ABh, BBh, FFh, 0Fh, 8Eh, C3h, BBh, 0Eh, 00h, 26h, C7h
    DB  07h, 00h, 60h, 26h, C7h, 47h, 02h

; ----------------------------------------------------------------------------
; KODE-BLOK 034:  v2.1 0x3FFF = v4.3 0x1D9D = v6.0 0x1E9D  (38 B)
shared_code_3FFF:
    DB  A9h, 00h, 02h, 74h, 23h, 2Eh, A1h, 02h, 00h, 8Eh, C0h, BFh, 58h, 00h, 26h, 8Bh
    DB  1Dh, 26h, 8Bh, 55h, 02h, 8Eh, C2h, 26h, C6h, 47h, 01h, 05h, 26h, C7h, 47h, 0Eh
    DB  00h, 20h, 26h, C7h, 47h, 10h

; ----------------------------------------------------------------------------
; KODE-BLOK 035:  v2.1 0x4034 = v4.3 0x1DD8 = v6.0 0x1ED8  (48 B)
shared_code_4034:
    DB  8Eh, C0h, BAh, 40h, 02h, EFh, BBh, 00h, 20h, B0h, 01h, F0h, 26h, 86h, 07h, 3Ch
    DB  01h, 74h, F6h, 43h, 26h, C6h, 07h, 06h, BAh, 40h, 02h, EFh, 4Bh, B0h, 01h, F0h
    DB  26h, 86h, 07h, 3Ch, 01h, 74h, F6h, 43h, 26h, C6h, 07h, 01h, BAh, 40h, 02h, EFh

; ----------------------------------------------------------------------------
; KODE-BLOK 036:  v2.1 0x403A = v4.3 0x178D = v6.0 0x188D  (17 B)
shared_code_403A:
    DB  BBh, 00h, 20h, B0h, 01h, F0h, 26h, 86h, 07h, 3Ch, 01h, 74h, F6h, 43h, 26h, C6h
    DB  07h

; ----------------------------------------------------------------------------
; KODE-BLOK 037:  v2.1 0x408E = v4.3 0x1E7B = v6.0 0x1F7B  (27 B)
shared_code_408E:
    DB  00h, 32h, E4h, 26h, 8Ah, 04h, 89h, 05h, 46h, 47h, 47h, E2h, F6h, 2Eh, A1h, 02h
    DB  00h, 8Eh, D8h, 80h, 3Eh, 20h, 01h, 00h, 74h, 03h, E9h

; ----------------------------------------------------------------------------
; KODE-BLOK 038:  v2.1 0x40CB = v4.3 0x1EA1 = v6.0 0x1FA1  (251 B)
shared_code_40CB:
    DB  8Eh, C2h, BFh, FFh, FFh, 4Fh, BBh, FEh, FFh, F7h, D0h, F7h, D0h, ABh, 3Bh, FBh
    DB  74h, 0Ch, ABh, 3Bh, FBh, 74h, 25h, ABh, 3Bh, FBh, 74h, 3Eh, EBh, EDh, 8Ah, E8h
    DB  8Ch, C0h, 3Dh, 00h, 10h, 75h, 03h, BBh, 0Ah, 00h, 3Dh, 00h, 00h, 74h, 49h, 2Dh
    DB  00h, 10h, 8Eh, C0h, 8Ah, C5h, 8Ah, E0h, F6h, D4h, EBh, D6h, 8Ah, E8h, 8Ch, C0h
    DB  3Dh, 00h, 10h, 75h, 03h, BBh, 0Ah, 00h, 3Dh, 00h, 00h, 74h, 2Bh, 2Dh, 00h, 10h
    DB  8Eh, C0h, 8Ah, C5h, 8Ah, E0h, F6h, D4h, EBh, BDh, 8Ah, E8h, 8Ch, C0h, 3Dh, 00h
    DB  10h, 75h, 03h, BBh, 0Ah, 00h, 3Dh, 00h, 00h, 74h, 0Dh, 2Dh, 00h, 10h, 8Eh, C0h
    DB  8Ah, C5h, 8Ah, E0h, F6h, D4h, EBh, A4h, BBh, FEh, FFh, 8Eh, DAh, BEh, FFh, FFh
    DB  B8h, AAh, 55h, 4Eh, 80h, F9h, 02h, 74h, 02h, F7h, D0h, 8Bh, D0h, ADh, 3Bh, C2h
    DB  75h, 6Bh, 3Bh, F3h, 74h, 16h, ADh, 3Bh, C2h, 75h, 62h, 3Bh, F3h, 74h, 23h, ADh
    DB  3Bh, C2h, 75h, 59h, 3Bh, F3h, 74h, 30h, F7h, D2h, EBh, E1h, 8Ch, D8h, 3Dh, 00h
    DB  10h, 75h, 03h, BBh, 0Ah, 00h, 3Dh, 00h, 00h, 74h, 33h, 2Dh, 00h, 10h, 8Eh, D8h
    DB  EBh, D4h, 8Ch, D8h, 3Dh, 00h, 10h, 75h, 03h, BBh, 0Ah, 00h, 3Dh, 00h, 00h, 74h
    DB  1Dh, 2Dh, 00h, 10h, 8Eh, D8h, EBh, C7h, 8Ch, D8h, 3Dh, 00h, 10h, 75h, 03h, BBh
    DB  0Ah, 00h, 3Dh, 00h, 00h, 74h, 07h, 2Dh, 00h, 10h, 8Eh, D8h, EBh, BAh, FEh, C9h
    DB  80h, F9h, 00h, 74h, 0Ch, B8h, AAh, 55h, F7h, D0h, E9h

; ----------------------------------------------------------------------------
; KODE-BLOK 039:  v2.1 0x40E9 = v4.3 0x1EDD = v6.0 0x1FDD  (16 B)
shared_code_40E9:
    DB  8Ah, E8h, 8Ch, C0h, 3Dh, 00h, 10h, 75h, 03h, BBh, 0Ah, 00h, 3Dh, 00h, 00h, 74h

; ----------------------------------------------------------------------------
; KODE-BLOK 040:  v2.1 0x4107 = v4.3 0x1EBF = v6.0 0x1FBF  (16 B)
shared_code_4107:
    DB  8Ah, E8h, 8Ch, C0h, 3Dh, 00h, 10h, 75h, 03h, BBh, 0Ah, 00h, 3Dh, 00h, 00h, 74h

; ----------------------------------------------------------------------------
; KODE-BLOK 041:  v2.1 0x4125 = v4.3 0x1EBF = v6.0 0x1FBF  (16 B)
shared_code_4125:
    DB  8Ah, E8h, 8Ch, C0h, 3Dh, 00h, 10h, 75h, 03h, BBh, 0Ah, 00h, 3Dh, 00h, 00h, 74h

; ----------------------------------------------------------------------------
; KODE-BLOK 042:  v2.1 0x41C8 = v4.3 0x1F9E = v6.0 0x209E  (20 B)
shared_code_41C8:
    DB  46h, 46h, EBh, 05h, B0h, 00h, E9h, B3h, 00h, 50h, 52h, 56h, 1Eh, 2Eh, A1h, 00h
    DB  00h, 8Eh, D8h, BBh

; ----------------------------------------------------------------------------
; KODE-BLOK 043:  v2.1 0x41F3 = v4.3 0x1FC9 = v6.0 0x20C9  (22 B)
shared_code_41F3:
    DB  F7h, 43h, E2h, F8h, 59h, 2Eh, A1h, 02h, 00h, 8Eh, D8h, 89h, 0Eh, 27h, 01h, 2Eh
    DB  A1h, 00h, 00h, 8Eh, D8h, BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 044:  v2.1 0x4212 = v4.3 0x1FE8 = v6.0 0x20E8  (19 B)
shared_code_4212:
    DB  F7h, 59h, 2Eh, A1h, 02h, 00h, 8Eh, D8h, 89h, 0Eh, 21h, 01h, 2Eh, A1h, 00h, 00h
    DB  8Eh, D8h, BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 045:  v2.1 0x4214 = v4.3 0x1C19 = v6.0 0x1D19  (17 B)
shared_code_4214:
    DB  2Eh, A1h, 02h, 00h, 8Eh, D8h, 89h, 0Eh, 21h, 01h, 2Eh, A1h, 00h, 00h, 8Eh, D8h
    DB  BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 046:  v2.1 0x4234 = v4.3 0x200A = v6.0 0x210A  (22 B)
shared_code_4234:
    DB  F7h, 43h, E2h, F8h, 59h, 2Eh, A1h, 02h, 00h, 8Eh, D8h, 89h, 0Eh, 23h, 01h, 2Eh
    DB  A1h, 00h, 00h, 8Eh, D8h, BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 047:  v2.1 0x4239 = v4.3 0x1C3D = v6.0 0x1D3D  (17 B)
shared_code_4239:
    DB  2Eh, A1h, 02h, 00h, 8Eh, D8h, 89h, 0Eh, 23h, 01h, 2Eh, A1h, 00h, 00h, 8Eh, D8h
    DB  BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 048:  v2.1 0x4259 = v4.3 0x202F = v6.0 0x212F  (22 B)
shared_code_4259:
    DB  F7h, 43h, E2h, F8h, 59h, 2Eh, A1h, 02h, 00h, 8Eh, D8h, 89h, 0Eh, 25h, 01h, 2Eh
    DB  A1h, 00h, 00h, 8Eh, D8h, BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 049:  v2.1 0x425E = v4.3 0x1C61 = v6.0 0x1D61  (17 B)
shared_code_425E:
    DB  2Eh, A1h, 02h, 00h, 8Eh, D8h, 89h, 0Eh, 25h, 01h, 2Eh, A1h, 00h, 00h, 8Eh, D8h
    DB  BFh

; ----------------------------------------------------------------------------
; KODE-BLOK 050:  v2.1 0x427F = v4.3 0x2055 = v6.0 0x2155  (22 B)
shared_code_427F:
    DB  43h, E2h, F8h, B0h, 02h, 50h, 2Eh, A1h, 02h, 00h, 8Eh, D8h, 58h, A2h, 20h, 01h
    DB  2Eh, A1h, 02h, 00h, 8Eh, D8h

; ----------------------------------------------------------------------------
; KODE-BLOK 051:  v2.1 0x42AF = v4.3 0x2106 = v6.0 0x2206  (32 B)
shared_code_42AF:
    DB  8Eh, C0h, BBh, 00h, 20h, B0h, 01h, F0h, 26h, 86h, 07h, 3Ch, 01h, 74h, F6h, 43h
    DB  26h, C6h, 07h, 08h, BAh, 40h, 02h, EFh, 4Bh, BEh, 14h, 00h, 26h, 8Bh, 00h, A9h

; ----------------------------------------------------------------------------
; KODE-BLOK 052:  v2.1 0x42B1 = v4.3 0x1DDE = v6.0 0x1EDE  (17 B)
shared_code_42B1:
    DB  BBh, 00h, 20h, B0h, 01h, F0h, 26h, 86h, 07h, 3Ch, 01h, 74h, F6h, 43h, 26h, C6h
    DB  07h

; ----------------------------------------------------------------------------
; KODE-BLOK 053:  v2.1 0x42D0 = v4.3 0x2127 = v6.0 0x2227  (25 B)
shared_code_42D0:
    DB  00h, 75h, 09h, A1h, 35h, 01h, 40h, A3h, 35h, 01h, EBh, 08h, A3h, 25h, 01h, C6h
    DB  06h, 20h, 01h, 10h, BAh, 30h, 02h, EFh, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 054:  v2.1 0x42EA = v4.3 0x2141 = v6.0 0x2241  (19 B)
shared_code_42EA:
    DB  00h, A3h, 39h, 01h, 1Fh, 07h, 5Eh, 5Ah, 5Bh, 58h, CFh, C6h, 06h, 20h, 01h, 08h
    DB  CFh, 50h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 055:  v2.1 0x4325 = v4.3 0x2199 = v6.0 0x2299  (84 B)
shared_code_4325:
    DB  51h, 52h, BAh, 00h, 00h, B0h, 0Bh, EEh, ECh, B4h, FFh, FEh, C4h, 80h, FCh, 08h
    DB  74h, 10h, D0h, E8h, 73h, F5h, B5h, 00h, 8Ah, CCh, 80h, C1h, 20h, B0h, 20h, EEh
    DB  EBh, 18h, BAh, 2Ch, FFh, EDh, B4h, FFh, FEh, C4h, 80h, FCh, 08h, 74h, 04h, D0h
    DB  E8h, 73h, F5h, B5h, 00h, 8Ah, CCh, 80h, C1h, 08h, BAh, 22h, FFh, B8h, 00h, 80h
    DB  EFh, 5Ah, 8Bh, C1h, 59h, C3h, 50h, 51h, 56h, 57h, 1Eh, 06h, 2Eh, A1h, 00h, 00h
    DB  8Eh, D8h, FCh, BEh

; ----------------------------------------------------------------------------
; KODE-BLOK 056:  v2.1 0x438D = v4.3 0x220E = v6.0 0x230E  (149 B)
shared_code_438D:
    DB  B9h, 20h, 00h, EBh, 00h, F3h, A4h, 07h, 1Fh, 5Fh, 5Eh, 59h, 58h, C3h, 06h, 57h
    DB  FCh, 8Bh, F8h, 2Eh, A1h, 02h, 00h, 8Eh, C0h, 33h, C0h, ABh, 40h, E2h, FCh, 5Fh
    DB  07h, C3h, 06h, 57h, FCh, 8Bh, F8h, 2Eh, A1h, 02h, 00h, 8Eh, C0h, 33h, C0h, F3h
    DB  ABh, 5Fh, 07h, C3h, 57h, 56h, 8Bh, F0h, 8Bh, FBh, 06h, B0h, 00h, F7h, 06h, 2Dh
    DB  01h, 00h, 04h, 75h, 28h, 2Eh, A1h, 02h, 00h, 8Eh, C0h, FCh, F3h, A7h, B0h, 00h
    DB  83h, F9h, 00h, 74h, 18h, 83h, EFh, 02h, 83h, EEh, 02h, 8Bh, 05h, A3h, 25h, 01h
    DB  8Bh, 04h, A3h, 23h, 01h, 2Bh, FBh, 89h, 3Eh, 21h, 01h, B0h, FFh, 07h, 5Eh, 5Fh
    DB  C3h, 51h, B1h, F0h, D2h, E9h, 48h, 75h, F9h, 59h, C3h, C7h, 06h, 35h, 01h, 00h
    DB  00h, FBh, 3Bh, 06h, 35h, 01h, 77h, FAh, FAh, C3h, FAh, B8h, 00h, 10h, 8Eh, D0h
    DB  BCh, 20h, 03h, 8Bh, ECh

; ----------------------------------------------------------------------------
; KODE-BLOK 057:  v2.1 0x443D = v4.3 0x22CF = v6.0 0x23CF  (26 B)
shared_code_443D:
    DB  8Eh, C0h, BBh, 00h, 20h, B0h, 01h, F0h, 26h, 86h, 07h, 3Ch, 01h, 74h, F6h, 26h
    DB  C6h, 47h, 01h, 03h, BAh, 40h, 02h, EFh, B8h, 00h

; ----------------------------------------------------------------------------
; KODE-BLOK 058:  v2.1 0x4442 = v4.3 0x7F9D = v6.0 0x7F9D  (21 B)
shared_code_4442:
    DB  B0h, 01h, F0h, 26h, 86h, 07h, 3Ch, 01h, 74h, F6h, 26h, C6h, 47h, 01h, 03h, BAh
    DB  40h, 02h, EFh, B8h, 00h

; ----------------------------------------------------------------------------
; KODE-BLOK 059:  v2.1 0x4496 = v4.3 0x2311 = v6.0 0x2411  (50 B)
shared_code_4496:
    DB  89h, 47h, 08h, 89h, 47h, 0Ch, 89h, 47h, 10h, 89h, 47h, 20h, 89h, 47h, 24h, 83h
    DB  C3h, 54h, 89h, 47h, 02h, 89h, 47h, 06h, BBh, 00h, 20h, 26h, 89h, 47h, 10h, B0h
    DB  01h, F0h, 26h, 86h, 07h, 3Ch, 01h, 74h, F6h, 26h, C6h, 47h, 01h, 05h, BAh, 40h
    DB  02h, EFh

; ----------------------------------------------------------------------------
; KODE-BLOK 060:  v2.1 0x44CB = v4.3 0x234C = v6.0 0x244C  (21 B)
shared_code_44CB:
    DB  8Eh, C0h, B0h, 01h, F0h, 26h, 86h, 07h, 3Ch, 01h, 74h, F6h, 26h, C6h, 47h, 01h
    DB  01h, BAh, 40h, 02h, EFh

; ----------------------------------------------------------------------------
; KODE-BLOK 061:  v2.1 0x4539 = v4.3 0x23CE = v6.0 0x24CE  (16 B)
shared_code_4539:
    DB  FEh, C6h, 06h, 20h, 01h, 00h, FBh, 90h, FAh, A1h, 2Dh, 01h, A9h, 00h, 40h, 75h

; ----------------------------------------------------------------------------
; KODE-BLOK 062:  v2.1 0x4591 = v4.3 0x241B = v6.0 0x251B  (31 B)
shared_code_4591:
    DB  30h, 31h, 32h, 33h, 34h, 35h, 36h, 37h, 38h, 39h, 41h, 42h, 43h, 44h, 45h, 46h
    DB  53h, 51h, 52h, 56h, BFh, FFh, FFh, B5h, 04h, B1h, 04h, BAh, 00h, 00h, BBh

; ----------------------------------------------------------------------------
; KODE-BLOK 063:  v2.1 0x45B6 = v4.3 0x2440 = v6.0 0x2540  (19 B)
shared_code_45B6:
    DB  BEh, 00h, 00h, B2h, 00h, 3Ch, 58h, 75h, 0Eh, 5Ah, D3h, EAh, 81h, E2h, F0h, FFh
    DB  FEh, C5h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 064:  v2.1 0x4600 = v4.3 0x248B = v6.0 0x258B  (16 B)
shared_code_4600:
    DB  8Bh, C2h, 5Eh, 5Ah, 59h, 5Bh, C3h, 1Eh, 50h, 53h, 51h, 52h, 56h, 57h, 55h, B8h

; ----------------------------------------------------------------------------
; KODE-BLOK 065:  v2.1 0x46FB = v4.3 0x2590 = v6.0 0x2690  (57 B)
shared_code_46FB:
    DB  58h, 3Ch, 7Fh, 73h, 04h, 3Ch, 20h, 73h, 02h, B0h, 2Eh, 1Eh, 2Eh, 8Bh, 0Eh, 02h
    DB  00h, 8Eh, D9h, 3Eh, 88h, 46h, 00h, 45h, 1Fh, 86h, E0h, 3Ch, 7Fh, 73h, 04h, 3Ch
    DB  20h, 73h, 02h, B0h, 2Eh, 1Eh, 2Eh, 8Bh, 0Eh, 02h, 00h, 8Eh, D9h, 3Eh, 88h, 46h
    DB  00h, 45h, 1Fh, B0h, 20h, B9h, 06h, 00h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 066:  v2.1 0x46FC = v4.3 0x25AB = v6.0 0x26AB  (24 B)
shared_code_46FC:
    DB  3Ch, 7Fh, 73h, 04h, 3Ch, 20h, 73h, 02h, B0h, 2Eh, 1Eh, 2Eh, 8Bh, 0Eh, 02h, 00h
    DB  8Eh, D9h, 3Eh, 88h, 46h, 00h, 45h, 1Fh

; ----------------------------------------------------------------------------
; KODE-BLOK 067:  v2.1 0x4716 = v4.3 0x2591 = v6.0 0x2691  (24 B)
shared_code_4716:
    DB  3Ch, 7Fh, 73h, 04h, 3Ch, 20h, 73h, 02h, B0h, 2Eh, 1Eh, 2Eh, 8Bh, 0Eh, 02h, 00h
    DB  8Eh, D9h, 3Eh, 88h, 46h, 00h, 45h, 1Fh

; ----------------------------------------------------------------------------
; KODE-BLOK 068:  v2.1 0x473E = v4.3 0x25D3 = v6.0 0x26D3  (25 B)
shared_code_473E:
    DB  FEh, 8Bh, CFh, 80h, FDh, 04h, 74h, 0Ch, F0h, 88h, 07h, F0h, 88h, 67h, 01h, 80h
    DB  F9h, FFh, 74h, 06h, 8Bh, C1h, 3Ch, 2Ch, 75h

; ----------------------------------------------------------------------------
; KODE-BLOK 069:  v2.1 0x4780 = v4.3 0x2612 = v6.0 0x2712  (18 B)
shared_code_4780:
    DB  1Eh, 2Eh, A1h, 02h, 00h, 8Eh, D8h, B9h, 0Ah, 00h, BDh, 00h, 64h, 3Eh, 8Ah, 46h
    DB  00h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 070:  v2.1 0x47F1 = v4.3 0x2689 = v6.0 0x2789  (20 B)
shared_code_47F1:
    DB  8Bh, C8h, 8Bh, D8h, EBh, E5h, 3Ch, 30h, 72h, E1h, 3Ch, 3Ah, 73h, DDh, 50h, 8Bh
    DB  C1h, 2Eh, F7h, 26h

; ----------------------------------------------------------------------------
; KODE-BLOK 071:  v2.1 0x4807 = v4.3 0x269F = v6.0 0x279F  (20 B)
shared_code_4807:
    DB  8Bh, C8h, 58h, 72h, 09h, 2Ch, 30h, 98h, 03h, C8h, 8Bh, D9h, 73h, C7h, BBh, FFh
    DB  FFh, B0h, 3Fh, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 072:  v2.1 0x484A = v4.3 0x26E8 = v6.0 0x27E8  (24 B)
shared_code_484A:
    DB  8Bh, 0Eh, 2Dh, 01h, 3Ch, 59h, 75h, 04h, 0Ah, EFh, EBh, 08h, 3Ch, 4Eh, 75h, 08h
    DB  F6h, D7h, 22h, EFh, 89h, 0Eh, 2Dh, 01h

; ----------------------------------------------------------------------------
; KODE-BLOK 073:  v2.1 0x48C0 = v4.3 0x2764 = v6.0 0x2864  (34 B)
shared_code_48C0:
    DB  5Bh, 3Dh, 0Fh, 00h, 72h, 07h, B0h, 07h, E8h, 12h, 00h, EBh, E1h, 8Ah, D8h, 89h
    DB  1Eh, 2Dh, 01h, C7h, 06h, 30h, 01h, 00h, 00h, 59h, 5Bh, 58h, C3h, 53h, 51h, 55h
    DB  56h, BBh

; ----------------------------------------------------------------------------
; KODE-BLOK 074:  v2.1 0x48E4 = v4.3 0x2788 = v6.0 0x2888  (28 B)
shared_code_48E4:
    DB  BEh, 03h, 00h, 26h, 3Ah, 07h, 74h, 04h, 03h, DEh, EBh, F7h, 43h, 26h, 8Bh, 2Fh
    DB  B5h, 00h, 26h, 8Ah, 4Eh, 00h, 8Bh, F1h, 45h, 8Bh, C5h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 075:  v2.1 0x491F = v4.3 0x27C9 = v6.0 0x28C9  (16 B)
shared_code_491F:
    DB  BEh, 05h, 00h, 03h, DEh, E2h, FCh, 2Bh, DEh, 26h, 8Bh, 07h, B9h, 08h, 00h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 076:  v2.1 0x4941 = v4.3 0x27EB = v6.0 0x28EB  (24 B)
shared_code_4941:
    DB  83h, C3h, 02h, 26h, 8Ah, 07h, 3Ch, FFh, 75h, CDh, 5Eh, 59h, 5Bh, 5Dh, C3h, 50h
    DB  53h, 51h, 80h, 3Eh, 32h, 01h, FFh, 75h

; ----------------------------------------------------------------------------
; KODE-BLOK 077:  v2.1 0x49B3 = v4.3 0x285C = v6.0 0x295C  (16 B)
shared_code_49B3:
    DB  C6h, 06h, 32h, 01h, 00h, 59h, 5Bh, 58h, C3h, 50h, 51h, 53h, 52h, 55h, 56h, B8h

; ----------------------------------------------------------------------------
; KODE-BLOK 078:  v2.1 0x49E1 = v4.3 0x288A = v6.0 0x298A  (18 B)
shared_code_49E1:
    DB  BEh, 04h, 00h, 03h, DEh, E2h, FCh, 2Bh, DEh, 26h, 8Bh, 07h, 26h, 8Bh, 4Fh, 02h
    DB  49h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 079:  v2.1 0x4B3D = v4.3 0x29ED = v6.0 0x2AED  (19 B)
shared_code_4B3D:
    DB  BBh, 54h, 00h, 8Bh, 47h, 02h, B1h, 06h, D3h, E0h, 8Bh, 17h, B1h, 0Ah, D3h, EAh
    DB  03h, C2h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 080:  v2.1 0x4B90 = v4.3 0x2A48 = v6.0 0x2B48  (18 B)
shared_code_4B90:
    DB  59h, 5Bh, 58h, C3h, 50h, 51h, 52h, E8h, DCh, 00h, A0h, 20h, 01h, 3Ch, 00h, 75h
    DB  0Ch, B8h

; ----------------------------------------------------------------------------
; KODE-BLOK 081:  v2.1 0x4BB9 = v4.3 0x2A71 = v6.0 0x2B71  (23 B)
shared_code_4BB9:
    DB  8Eh, C0h, BBh, 00h, 50h, 26h, C7h, 07h, 00h, 8Eh, 26h, C7h, 47h, 02h, 00h, 04h
    DB  5Bh, 07h, B0h, 00h, B4h, 30h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 082:  v2.1 0x4C02 = v4.3 0x2ABA = v6.0 0x2BBA  (36 B)
shared_code_4C02:
    DB  FBh, E8h, 3Fh, 00h, FAh, C7h, 06h, 35h, 01h, 00h, 00h, FBh, 81h, 3Eh, 35h, 01h
    DB  58h, 02h, FAh, 73h, EBh, A0h, 32h, 01h, 3Ch, FFh, 75h, EFh, 80h, 3Eh, 33h, 01h
    DB  20h, 75h, E8h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 083:  v2.1 0x4C27 = v4.3 0x2ADF = v6.0 0x2BDF  (62 B)
shared_code_4C27:
    DB  FDh, A1h, 2Dh, 01h, A9h, 00h, 40h, 75h, 0Ch, 83h, 3Eh, 30h, 01h, 00h, 75h, 05h
    DB  FEh, C8h, A3h, 2Dh, 01h, C6h, 06h, 20h, 01h, 00h, 5Ah, 59h, 58h, C3h, 50h, 53h
    DB  51h, B5h, 00h, 8Ah, 0Eh, 20h, 01h, B3h, 01h, 80h, 3Eh, 32h, 01h, FFh, 74h, 1Bh
    DB  B8h, E8h, 03h, 80h, E3h, 03h, 75h, 03h, 05h, E8h, 03h, 9Ch, FAh, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 084:  v2.1 0x4C7E = v4.3 0x2B36 = v6.0 0x2C36  (28 B)
shared_code_4C7E:
    DB  8Eh, C0h, BFh, 00h, 50h, B9h, 50h, 00h, 33h, C0h, F3h, ABh, 5Fh, 59h, 58h, 07h
    DB  C3h, A1h, 2Dh, 01h, 50h, 0Dh, 00h, 80h, A3h, 2Dh, 01h, B8h

; ----------------------------------------------------------------------------
; KODE-BLOK 085:  v2.1 0x4CDB = v4.3 0x2B99 = v6.0 0x2C99  (23 B)
shared_code_4CDB:
    DB  FFh, EBh, 06h, F7h, C1h, 00h, 40h, 75h, F1h, 8Bh, 0Eh, 2Dh, 01h, 81h, E1h, FFh
    DB  00h, 8Bh, F9h, 80h, F9h, 00h, 74h

; ----------------------------------------------------------------------------
; KODE-BLOK 086:  v2.1 0x4CF6 = v4.3 0x2BB4 = v6.0 0x2CB4  (17 B)
shared_code_4CF6:
    DB  BEh, 04h, 00h, 03h, DEh, E2h, FCh, 2Bh, DEh, 26h, 8Bh, 07h, 26h, 8Bh, 4Fh, 02h
    DB  E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 087:  v2.1 0x4D1F = v4.3 0x2BF5 = v6.0 0x2CF5  (19 B)
shared_code_4D1F:
    DB  F6h, B9h, 02h, 00h, F7h, 06h, 2Dh, 01h, 00h, 40h, 74h, 03h, B9h, 3Ch, 00h, B8h
    DB  50h, C3h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 088:  v2.1 0x4D33 = v4.3 0x2C09 = v6.0 0x2D09  (258 B)
shared_code_4D33:
    DB  F6h, E2h, F8h, F7h, 06h, 2Dh, 01h, 00h, 04h, 75h, 1Eh, B9h, 64h, 00h, 51h, 8Dh
    DB  1Eh, 00h, 04h, B9h, 00h, 10h, BEh, 00h, 00h, B8h, 00h, 00h, 3Bh, 00h, 75h, 0Ah
    DB  83h, C6h, 02h, 40h, E2h, F6h, 59h, E2h, E5h, C3h, 59h, 89h, 36h, 21h, 01h, A3h
    DB  23h, 01h, 8Bh, 00h, A3h, 25h, 01h, C6h, 06h, 20h, 01h, 09h, C3h, BAh, 60h, FFh
    DB  B8h, 00h, 00h, EFh, BAh, 62h, FFh, B8h, 10h, 27h, A3h, 23h, 01h, EFh, BAh, 66h
    DB  FFh, B8h, 00h, C0h, EFh, BBh, E8h, 03h, EDh, A9h, 20h, 00h, 75h, 0Dh, B1h, F0h
    DB  D2h, E9h, EDh, A9h, 20h, 00h, 75h, 1Dh, 4Bh, 75h, F3h, F7h, 06h, 2Dh, 01h, 00h
    DB  08h, 75h, 10h, C6h, 06h, 20h, 01h, 0Ah, 83h, EAh, 06h, 89h, 16h, 21h, 01h, EDh
    DB  A3h, 25h, 01h, EBh, 4Bh, BAh, 58h, FFh, B8h, 00h, 00h, EFh, BAh, 5Ah, FFh, B8h
    DB  05h, 00h, A3h, 23h, 01h, EFh, BAh, 5Eh, FFh, B8h, 08h, C0h, EFh, BAh, 60h, FFh
    DB  B8h, 00h, 00h, EFh, BAh, 62h, FFh, B8h, 10h, 27h, EFh, BAh, 66h, FFh, B8h, 00h
    DB  C0h, 05h, 01h, 00h, EFh, BAh, 5Eh, FFh, BBh, 50h, C3h, EDh, A9h, 20h, 00h, 75h
    DB  AAh, B1h, F0h, D2h, E9h, EDh, A9h, 20h, 00h, 75h, 05h, 4Bh, 75h, F3h, EBh, 9Bh
    DB  BAh, 60h, FFh, B8h, 00h, 00h, EFh, BAh, 62h, FFh, B8h, 10h, 27h, EFh, BAh, 66h
    DB  FFh, B8h, 00h, C0h, EFh, BAh, 58h, FFh, B8h, 00h, 00h, EFh, 83h, C2h, 02h, B8h
    DB  E8h, 03h, EFh, 83h, C2h, 02h, EFh, 83h, C2h, 02h, B8h, 02h, C0h, EFh, B8h, 50h
    DB  C3h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 089:  v2.1 0x4DD0 = v4.3 0x2CD9 = v6.0 0x2DD9  (20 B)
shared_code_4DD0:
    DB  BAh, 60h, FFh, B8h, 00h, 00h, EFh, BAh, 62h, FFh, B8h, 10h, 27h, EFh, BAh, 66h
    DB  FFh, B8h, 00h, C0h

; ----------------------------------------------------------------------------
; KODE-BLOK 090:  v2.1 0x4E03 = v4.3 0x2CA6 = v6.0 0x2DA6  (20 B)
shared_code_4E03:
    DB  BAh, 60h, FFh, B8h, 00h, 00h, EFh, BAh, 62h, FFh, B8h, 10h, 27h, EFh, BAh, 66h
    DB  FFh, B8h, 00h, C0h

; ----------------------------------------------------------------------------
; KODE-BLOK 091:  v2.1 0x4E16 = v4.3 0x1607 = v6.0 0x1707  (27 B)
shared_code_4E16:
    DB  C0h, EFh, BAh, 58h, FFh, B8h, 00h, 00h, EFh, 83h, C2h, 02h, B8h, E8h, 03h, EFh
    DB  83h, C2h, 02h, EFh, 83h, C2h, 02h, B8h, 02h, C0h, EFh

; ----------------------------------------------------------------------------
; KODE-BLOK 092:  v2.1 0x4E36 = v4.3 0x2D0C = v6.0 0x2E0C  (164 B)
shared_code_4E36:
    DB  F5h, C3h, 50h, 53h, 51h, 52h, BAh, C0h, FFh, B1h, 04h, 8Ch, DBh, 81h, E3h, FFh
    DB  0Fh, D3h, E3h, B8h, 00h, 04h, 03h, C3h, EFh, 8Ch, D8h, 25h, 00h, F0h, 86h, C4h
    DB  D2h, E8h, 83h, C2h, 02h, EFh, B8h, 00h, 24h, 03h, C3h, 83h, C2h, 02h, EFh, 8Ch
    DB  D8h, 25h, 00h, F0h, 86h, C4h, D2h, E8h, 83h, C2h, 02h, EFh, B8h, 00h, 10h, D1h
    DB  E0h, 83h, C2h, 02h, EFh, B8h, 06h, B6h, 83h, C2h, 02h, EFh, BAh, D0h, FFh, B1h
    DB  04h, 8Ch, DBh, 81h, E3h, FFh, 0Fh, D3h, E3h, B8h, 00h, 04h, 05h, FFh, 1Fh, 03h
    DB  C3h, EFh, 8Ch, D8h, 25h, 00h, F0h, 86h, C4h, D2h, E8h, 83h, C2h, 02h, EFh, B8h
    DB  00h, 44h, 05h, FFh, 1Fh, 03h, C3h, 83h, C2h, 02h, EFh, 8Ch, D8h, 25h, 00h, F0h
    DB  86h, C4h, D2h, E8h, 83h, C2h, 02h, EFh, B8h, 00h, 10h, D1h, E0h, 83h, C2h, 02h
    DB  EFh, B8h, 06h, DAh, 83h, C2h, 02h, EFh, 5Ah, 59h, 5Bh, 58h, C3h, B8h, 00h, 24h
    DB  B9h, 00h, 10h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 093:  v2.1 0x4E4C = v4.3 0x2D6B = v6.0 0x2E6B  (18 B)
shared_code_4E4C:
    DB  03h, C3h, EFh, 8Ch, D8h, 25h, 00h, F0h, 86h, C4h, D2h, E8h, 83h, C2h, 02h, EFh
    DB  B8h, 00h

; ----------------------------------------------------------------------------
; KODE-BLOK 094:  v2.1 0x4E4E = v4.3 0x2D3A = v6.0 0x2E3A  (16 B)
shared_code_4E4E:
    DB  EFh, 8Ch, D8h, 25h, 00h, F0h, 86h, C4h, D2h, E8h, 83h, C2h, 02h, EFh, B8h, 00h

; ----------------------------------------------------------------------------
; KODE-BLOK 095:  v2.1 0x4E5F = v4.3 0x2D81 = v6.0 0x2E81  (30 B)
shared_code_4E5F:
    DB  03h, C3h, 83h, C2h, 02h, EFh, 8Ch, D8h, 25h, 00h, F0h, 86h, C4h, D2h, E8h, 83h
    DB  C2h, 02h, EFh, B8h, 00h, 10h, D1h, E0h, 83h, C2h, 02h, EFh, B8h, 06h

; ----------------------------------------------------------------------------
; KODE-BLOK 096:  v2.1 0x4E64 = v4.3 0x2D24 = v6.0 0x2E24  (16 B)
shared_code_4E64:
    DB  EFh, 8Ch, D8h, 25h, 00h, F0h, 86h, C4h, D2h, E8h, 83h, C2h, 02h, EFh, B8h, 00h

; ----------------------------------------------------------------------------
; KODE-BLOK 097:  v2.1 0x4E95 = v4.3 0x2D22 = v6.0 0x2E22  (18 B)
shared_code_4E95:
    DB  03h, C3h, EFh, 8Ch, D8h, 25h, 00h, F0h, 86h, C4h, D2h, E8h, 83h, C2h, 02h, EFh
    DB  B8h, 00h

; ----------------------------------------------------------------------------
; KODE-BLOK 098:  v2.1 0x4E97 = v4.3 0x2D3A = v6.0 0x2E3A  (16 B)
shared_code_4E97:
    DB  EFh, 8Ch, D8h, 25h, 00h, F0h, 86h, C4h, D2h, E8h, 83h, C2h, 02h, EFh, B8h, 00h

; ----------------------------------------------------------------------------
; KODE-BLOK 099:  v2.1 0x4EAB = v4.3 0x2D35 = v6.0 0x2E35  (30 B)
shared_code_4EAB:
    DB  03h, C3h, 83h, C2h, 02h, EFh, 8Ch, D8h, 25h, 00h, F0h, 86h, C4h, D2h, E8h, 83h
    DB  C2h, 02h, EFh, B8h, 00h, 10h, D1h, E0h, 83h, C2h, 02h, EFh, B8h, 06h

; ----------------------------------------------------------------------------
; KODE-BLOK 100:  v2.1 0x4EB0 = v4.3 0x2D24 = v6.0 0x2E24  (16 B)
shared_code_4EB0:
    DB  EFh, 8Ch, D8h, 25h, 00h, F0h, 86h, C4h, D2h, E8h, 83h, C2h, 02h, EFh, B8h, 00h

; ----------------------------------------------------------------------------
; KODE-BLOK 101:  v2.1 0x4EEE = v4.3 0x2DC4 = v6.0 0x2EC4  (55 B)
shared_code_4EEE:
    DB  BAh, C8h, FFh, EDh, 3Dh, 00h, 00h, 75h, 09h, BAh, D8h, FFh, EDh, 3Dh, 00h, 00h
    DB  74h, 1Bh, F7h, 06h, 2Dh, 01h, 00h, 08h, 75h, 12h, C6h, 06h, 20h, 01h, 04h, 89h
    DB  16h, 21h, 01h, C7h, 06h, 23h, 01h, 00h, 00h, A3h, 25h, 01h, C3h, B8h, 00h, 04h
    DB  BBh, 00h, 24h, B9h, 00h, 10h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 102:  v2.1 0x4F26 = v4.3 0x2DFC = v6.0 0x2EFC  (21 B)
shared_code_4F26:
    DB  F4h, 3Ch, 00h, 74h, 06h, C6h, 06h, 20h, 01h, 03h, C3h, B8h, 00h, 04h, BBh, 00h
    DB  44h, B9h, 00h, 10h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 103:  v2.1 0x4F52 = v4.3 0x2E28 = v6.0 0x2F28  (84 B)
shared_code_4F52:
    DB  F4h, FAh, F7h, 06h, 2Dh, 01h, 00h, 08h, 75h, 1Bh, A1h, 39h, 01h, 3Dh, FFh, FFh
    DB  75h, 06h, C6h, 06h, 20h, 01h, 06h, C3h, 3Dh, 24h, 00h, 74h, 08h, C6h, 06h, 20h
    DB  01h, 0Bh, A3h, 21h, 01h, C3h, 52h, 50h, BAh, 60h, FFh, B8h, 00h, 00h, EFh, BAh
    DB  62h, FFh, B8h, 01h, 00h, EFh, BAh, 66h, FFh, B8h, 00h, E0h, EFh, 58h, 5Ah, C3h
    DB  1Eh, 06h, C7h, 06h, 39h, 01h, FFh, FFh, 2Eh, A1h, 00h, 00h, 8Eh, D8h, B8h, 00h
    DB  00h, 8Eh, C0h, BEh

; ----------------------------------------------------------------------------
; KODE-BLOK 104:  v2.1 0x4FA8 = v4.3 0x2E7E = v6.0 0x2F7E  (30 B)
shared_code_4FA8:
    DB  BFh, 4Ch, 00h, B9h, 04h, 00h, FCh, EBh, 00h, F3h, A4h, 07h, 1Fh, BAh, 28h, FFh
    DB  EDh, 50h, B8h, FCh, 00h, EFh, E8h, B7h, FFh, FBh, B8h, A0h, 0Fh, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 105:  v2.1 0x4FD0 = v4.3 0x2EA6 = v6.0 0x2FA6  (54 B)
shared_code_4FD0:
    DB  F3h, F7h, 06h, 2Dh, 01h, 00h, 08h, 75h, 0Dh, A1h, 39h, 01h, 3Dh, FFh, FFh, 75h
    DB  06h, C6h, 06h, 20h, 01h, 0Ch, C3h, 3Dh, 08h, 00h, 74h, 09h, C6h, 06h, 20h, 01h
    DB  0Dh, A3h, 21h, 01h, C3h, C3h, F7h, 06h, 2Dh, 01h, 00h, 08h, 75h, 1Fh, A0h, 65h
    DB  00h, 3Ch, AAh, 75h, 0Ah, B8h

; ----------------------------------------------------------------------------
; KODE-BLOK 106:  v2.1 0x500E = v4.3 0x2EE4 = v6.0 0x2FE4  (16 B)
shared_code_500E:
    DB  C3h, 3Ch, 00h, 74h, 0Ah, C6h, 06h, 20h, 01h, 11h, B4h, 00h, A3h, 25h, 01h, C3h

; ----------------------------------------------------------------------------
; KODE-BLOK 107:  v2.1 0x5026 = v4.3 0x3025 = v6.0 0x3125  (62 B)
shared_code_5026:
    DB  60h, C6h, 06h, 78h, 64h, FFh, BBh, 0Ah, 64h, 80h, 3Eh, 78h, 64h, 01h, 74h, 12h
    DB  B8h, 70h, 07h, B9h, FFh, FFh, 85h, 47h, 02h, 74h, 07h, E2h, F9h, C6h, 06h, 78h
    DB  64h, 00h, 8Bh, 07h, A3h, 76h, 64h, 25h, 00h, F0h, 8Bh, 4Fh, 02h, 0Bh, C1h, 89h
    DB  47h, 02h, BAh, 00h, 01h, ECh, 8Bh, 47h, 02h, 0Bh, C0h, 75h, F9h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 108:  v2.1 0x5066 = v4.3 0x3065 = v6.0 0x3165  (72 B)
shared_code_5066:
    DB  61h, 1Fh, 58h, CFh, C6h, 06h, 78h, 64h, 00h, BAh, 00h, 01h, ECh, B9h, FFh, FFh
    DB  FBh, 80h, 3Eh, 78h, 64h, FFh, FAh, 74h, 0Ah, E2h, F5h, C6h, 06h, 20h, 01h, 27h
    DB  B0h, FFh, C3h, B0h, 00h, C3h, C7h, 07h, 00h, 00h, C7h, 47h, 02h, 80h, 00h, BAh
    DB  00h, 01h, ECh, B9h, E8h, 03h, E2h, FEh, BBh, 0Ah, 64h, C7h, 07h, 00h, 00h, C7h
    DB  47h, 02h, 00h, 00h, E8h, BDh, FFh, C3h

; ----------------------------------------------------------------------------
; KODE-BLOK 109:  v2.1 0x50BE = v4.3 0x30C0 = v6.0 0x31C0  (67 B)
shared_code_50BE:
    DB  C3h, 1Eh, 06h, B8h, 00h, 30h, 8Eh, D8h, BBh, F6h, FFh, C7h, 07h, 00h, 00h, C7h
    DB  47h, 06h, E0h, FFh, C7h, 47h, 08h, 03h, 00h, BBh, E0h, FFh, 2Eh, A1h, 02h, 00h
    DB  50h, B1h, 0Ch, D3h, E8h, 89h, 47h, 06h, 58h, B1h, 04h, D3h, E0h, 89h, 47h, 04h
    DB  C7h, 47h, 02h, 0Ah, 64h, C7h, 07h, 01h, 00h, 83h, FBh, E0h, 75h, 0Ah, BBh, 00h
    DB  60h, B8h, 00h

; ----------------------------------------------------------------------------
; KODE-BLOK 110:  v2.1 0x5102 = v4.3 0x3104 = v6.0 0x3204  (20 B)
shared_code_5102:
    DB  8Eh, D8h, EBh, D4h, 2Eh, A1h, 02h, 00h, 8Eh, C0h, 2Eh, A1h, 00h, 00h, 8Eh, D8h
    DB  BFh, 0Ah, 64h, BEh

; ----------------------------------------------------------------------------
; KODE-BLOK 111:  v2.1 0x5128 = v4.3 0x312A = v6.0 0x322A  (21 B)
shared_code_5128:
    DB  ABh, 8Ch, C8h, ABh, 07h, 1Fh, BAh, 02h, 00h, ECh, 50h, B0h, DFh, EEh, B8h, 00h
    DB  24h, B9h, 08h, 00h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 112:  v2.1 0x514D = v4.3 0x314F = v6.0 0x324F  (16 B)
shared_code_514D:
    DB  FFh, 3Ch, FFh, 75h, 03h, E9h, 02h, 01h, 1Eh, 06h, 1Fh, 07h, BFh, 1Ah, 64h, BEh

; ----------------------------------------------------------------------------
; KODE-BLOK 113:  v2.1 0x515F = v4.3 0x3161 = v6.0 0x3261  (22 B)
shared_code_515F:
    DB  B9h, 12h, 00h, F3h, A4h, 1Eh, 06h, 1Fh, 07h, BBh, 0Ah, 64h, C7h, 07h, 00h, 00h
    DB  C7h, 47h, 02h, 00h, 01h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 114:  v2.1 0x5161 = v4.3 0x3216 = v6.0 0x3316  (17 B)
shared_code_5161:
    DB  00h, F3h, A4h, 1Eh, 06h, 1Fh, 07h, BBh, 0Ah, 64h, C7h, 07h, 00h, 00h, C7h, 47h
    DB  02h

; ----------------------------------------------------------------------------
; KODE-BLOK 115:  v2.1 0x5176 = v4.3 0x3178 = v6.0 0x3278  (38 B)
shared_code_5176:
    DB  FEh, 3Ch, FFh, 75h, 03h, E9h, D9h, 00h, BBh, 1Ah, 64h, C7h, 07h, 00h, 00h, C7h
    DB  47h, 02h, 07h, E0h, C7h, 47h, 04h, 00h, 00h, BBh, 0Ah, 64h, C7h, 07h, 00h, 00h
    DB  C7h, 47h, 02h, 00h, 01h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 116:  v2.1 0x519D = v4.3 0x319F = v6.0 0x329F  (25 B)
shared_code_519D:
    DB  FEh, 3Ch, FFh, 75h, 03h, E9h, B2h, 00h, BBh, 1Ah, 64h, 8Bh, 07h, A9h, 00h, 20h
    DB  75h, 03h, E9h, CEh, 00h, BBh, 0Ah, 64h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 117:  v2.1 0x51B7 = v4.3 0x31B9 = v6.0 0x32B9  (16 B)
shared_code_51B7:
    DB  FEh, 3Ch, FFh, 75h, 03h, E9h, 98h, 00h, 1Eh, 06h, 1Fh, 07h, BFh, 1Ah, 64h, BEh

; ----------------------------------------------------------------------------
; KODE-BLOK 118:  v2.1 0x51C9 = v4.3 0x31CB = v6.0 0x32CB  (35 B)
shared_code_51C9:
    DB  B9h, 12h, 00h, F3h, A4h, 1Eh, 06h, 1Fh, 07h, E4h, 72h, A8h, 80h, 75h, 07h, BBh
    DB  1Ah, 64h, C6h, 47h, 09h, 52h, BBh, 0Ah, 64h, C7h, 07h, 00h, 00h, C7h, 47h, 02h
    DB  00h, 01h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 119:  v2.1 0x5212 = v4.3 0x3214 = v6.0 0x3314  (22 B)
shared_code_5212:
    DB  B9h, 08h, 00h, F3h, A4h, 1Eh, 06h, 1Fh, 07h, BBh, 0Ah, 64h, C7h, 07h, 00h, 00h
    DB  C7h, 47h, 02h, 10h, 01h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 120:  v2.1 0x5214 = v4.3 0x3163 = v6.0 0x3263  (17 B)
shared_code_5214:
    DB  00h, F3h, A4h, 1Eh, 06h, 1Fh, 07h, BBh, 0Ah, 64h, C7h, 07h, 00h, 00h, C7h, 47h
    DB  02h

; ----------------------------------------------------------------------------
; KODE-BLOK 121:  v2.1 0x5229 = v4.3 0x322B = v6.0 0x332B  (35 B)
shared_code_5229:
    DB  FEh, 3Ch, FFh, 74h, 29h, BBh, 1Ah, 64h, 8Bh, 07h, A9h, 00h, 20h, 74h, 5Bh, BBh
    DB  4Ch, 64h, 8Bh, 07h, A9h, 00h, 20h, 74h, 64h, B8h, 00h, 04h, BBh, 00h, 24h, B9h
    DB  08h, 00h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 122:  v2.1 0x524E = v4.3 0x3250 = v6.0 0x3350  (27 B)
shared_code_524E:
    DB  3Ch, 00h, 74h, 05h, C6h, 06h, 20h, 01h, 26h, BBh, 0Ah, 64h, C7h, 07h, 00h, 00h
    DB  C7h, 47h, 02h, 80h, 00h, BAh, 00h, 01h, ECh, FBh, B9h

; ----------------------------------------------------------------------------
; KODE-BLOK 123:  v2.1 0x526B = v4.3 0x326D = v6.0 0x336D  (78 B)
shared_code_526B:
    DB  E2h, FEh, FAh, 80h, 3Eh, 20h, 01h, 05h, 75h, 05h, C6h, 06h, 20h, 01h, 00h, BAh
    DB  02h, 00h, 58h, EEh, C3h, F7h, 06h, 2Dh, 01h, 00h, 08h, 75h, CFh, C6h, 06h, 20h
    DB  01h, 24h, A3h, 25h, 01h, E9h, C4h, FFh, F7h, 06h, 2Dh, 01h, 00h, 08h, 75h, BCh
    DB  C6h, 06h, 20h, 01h, 25h, A3h, 25h, 01h, E9h, B1h, FFh, F7h, 06h, 2Dh, 01h, 00h
    DB  08h, 75h, A9h, C6h, 06h, 20h, 01h, 28h, A3h, 25h, 01h, E9h, 9Eh, FFh

; ----------------------------------------------------------------------------
; KODE-BLOK 124:  v2.1 0x52F9 = v4.3 0x2F31 = v6.0 0x3031  (33 B)
shared_code_52F9:
    DB  58h, EEh, BAh, 30h, 02h, EFh, C3h, F7h, 06h, 2Dh, 01h, 00h, 04h, 75h, F1h, C6h
    DB  06h, 20h, 01h, 12h, B4h, 00h, B7h, 00h, 89h, 1Eh, 23h, 01h, A3h, 25h, 01h, EBh
    DB  DFh

; ----------------------------------------------------------------------------
; KODE-BLOK 125:  v2.1 0x531D = v4.3 0x2F72 = v6.0 0x3072  (37 B)
shared_code_531D:
    DB  80h, FBh, AAh, 74h, 13h, F7h, 06h, 2Dh, 01h, 00h, 04h, 75h, 0Bh, C6h, 06h, 20h
    DB  01h, 13h, B7h, 00h, 89h, 1Eh, 25h, 01h, C3h, F7h, 06h, 2Dh, 01h, 00h, 10h, 75h
    DB  1Fh, BAh, 60h, 02h, BBh

; ----------------------------------------------------------------------------
; KODE-BLOK 126:  v2.1 0x5351 = v4.3 0x2FA6 = v6.0 0x30A6  (120 B)
shared_code_5351:
    DB  43h, ECh, 24h, 60h, 26h, 3Ah, 07h, 75h, 41h, 43h, E2h, EAh, BAh, 50h, 02h, B3h
    DB  00h, 8Ah, C3h, EEh, A1h, 35h, 01h, ECh, 3Ah, C3h, 75h, 42h, 80h, FBh, 00h, 75h
    DB  04h, B3h, 01h, EBh, ECh, D0h, E3h, 73h, E8h, B3h, FFh, 8Ah, C3h, EEh, A1h, 35h
    DB  01h, ECh, 3Ah, C3h, 75h, 28h, 80h, FBh, FFh, 75h, 04h, B3h, FEh, EBh, ECh, D0h
    DB  E3h, 72h, E8h, BAh, 60h, 02h, 32h, C0h, EEh, C3h, F7h, 06h, 2Dh, 01h, 00h, 08h
    DB  75h, BAh, 26h, 8Ah, 27h, 8Ah, DCh, C6h, 06h, 20h, 01h, 18h, EBh, 0Dh, F7h, 06h
    DB  2Dh, 01h, 00h, 04h, 75h, DDh, C6h, 06h, 20h, 01h, 19h, 32h, E4h, 32h, FFh, 89h
    DB  1Eh, 23h, 01h, A3h, 25h, 01h, EBh, CBh

; ----------------------------------------------------------------------------
; KODE-BLOK 127:  v2.1 0x548E = v4.3 0x35A6 = v6.0 0x36A6  (22 B)
shared_code_548E:
    DB  FAh, E2h, F6h, 80h, 3Eh, 33h, 01h, 31h, 74h, ECh, C3h, A1h, 2Dh, 01h, 50h, 25h
    DB  FFh, 7Fh, A3h, 2Dh, 01h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 128:  v2.1 0x550A = v4.3 0x35FE = v6.0 0x36FE  (27 B)
shared_code_550A:
    DB  FFh, BBh, 00h, 00h, B9h, 20h, 00h, B0h, F0h, BAh, 80h, 01h, 03h, D3h, EEh, FEh
    DB  C0h, 43h, 43h, 2Ch, 10h, E2h, F2h, B9h, 1Ah, 00h, 51h

; ----------------------------------------------------------------------------
; KODE-BLOK 129:  v2.1 0x552F = v4.3 0x3629 = v6.0 0x3729  (45 B)
shared_code_552F:
    DB  8Eh, C0h, BBh, 00h, 40h, 81h, C3h, 80h, 02h, 32h, E4h, B9h, 20h, 00h, 51h, B9h
    DB  04h, 00h, 51h, B0h, 30h, B9h, 0Ah, 00h, 26h, 89h, 47h, 04h, FEh, C0h, 43h, 43h
    DB  E2h, F6h, 59h, E2h, EDh, 80h, C4h, 04h, 59h, E2h, E3h, 07h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 130:  v2.1 0x5562 = v4.3 0x365C = v6.0 0x375C  (22 B)
shared_code_5562:
    DB  8Eh, C0h, BFh, 00h, 40h, 81h, C7h, A0h, 00h, B9h, 30h, 07h, 33h, C0h, FCh, F3h
    DB  ABh, 07h, B9h, D0h, 07h, B0h

; ----------------------------------------------------------------------------
; KODE-BLOK 131:  v2.1 0x55AF = v4.3 0x36A6 = v6.0 0x37A6  (25 B)
shared_code_55AF:
    DB  BBh, 00h, 00h, B9h, 10h, 00h, B0h, F0h, BAh, 80h, 01h, 03h, D3h, EEh, F6h, D0h
    DB  43h, 43h, E2h, F4h, 58h, A3h, 2Dh, 01h, C3h

; ----------------------------------------------------------------------------
; KODE-BLOK 132:  v2.1 0x5639 = v4.3 0x2FC2 = v6.0 0x30C2  (25 B)
shared_code_5639:
    DB  80h, FBh, 00h, 75h, 04h, B3h, 01h, EBh, ECh, D0h, E3h, 73h, E8h, B3h, FFh, 8Ah
    DB  C3h, EEh, A1h, 35h, 01h, ECh, 3Ah, C3h, 75h

; ----------------------------------------------------------------------------
; KODE-BLOK 133:  v2.1 0x56BD = v4.3 0x36E3 = v6.0 0x37E3  (19 B)
shared_code_56BD:
    DB  02h, B0h, 47h, EEh, 46h, E2h, E9h, 5Eh, 5Ah, 59h, 5Bh, 58h, C3h, 53h, 51h, 52h
    DB  1Eh, BAh, 00h

; ----------------------------------------------------------------------------
; KODE-BLOK 134:  v2.1 0x56F8 = v4.3 0x371E = v6.0 0x381E  (26 B)
shared_code_56F8:
    DB  06h, B8h, 00h, 00h, 8Eh, C0h, 26h, 8Bh, 1Eh, 6Bh, 00h, 07h, 8Ah, 16h, 01h, 00h
    DB  D0h, E2h, B0h, 8Ch, A2h, 03h, 00h, 0Ah, C2h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 135:  v2.1 0x5785 = v4.3 0x375F = v6.0 0x385F  (17 B)
shared_code_5785:
    DB  B9h, 02h, 00h, 8Bh, C1h, 48h, 8Bh, F0h, 3Eh, 80h, 3Ah, 00h, 74h, 42h, 51h, 50h
    DB  B8h

; ----------------------------------------------------------------------------
; KODE-BLOK 136:  v2.1 0x57DC = v4.3 0x37B6 = v6.0 0x38B6  (38 B)
shared_code_57DC:
    DB  8Eh, DAh, 26h, 8Ah, 07h, A2h, 00h, 00h, 43h, 26h, 8Ah, 07h, A2h, 02h, 00h, 43h
    DB  26h, 8Ah, 07h, A2h, 01h, 00h, 43h, 1Fh, 8Bh, C1h, 48h, 8Bh, F0h, 3Eh, 80h, 3Ah
    DB  00h, 74h, 0Fh, 1Eh, BAh, 00h

; ----------------------------------------------------------------------------
; KODE-BLOK 137:  v2.1 0x582E = v4.3 0x3805 = v6.0 0x3905  (16 B)
shared_code_582E:
    DB  8Eh, DAh, 80h, 3Eh, 03h, 00h, 1Ch, 1Fh, 75h, 07h, C6h, 06h, 20h, 01h, 1Dh, EBh

; ----------------------------------------------------------------------------
; KODE-BLOK 138:  v2.1 0x583F = v4.3 0x3816 = v6.0 0x3916  (25 B)
shared_code_583F:
    DB  A8h, 1Ch, 74h, 1Dh, A8h, 04h, 74h, 05h, C6h, 06h, 20h, 01h, 1Ah, A8h, 08h, 74h
    DB  05h, C6h, 06h, 20h, 01h, 1Bh, A8h, 10h, 74h

; ----------------------------------------------------------------------------
; KODE-BLOK 139:  v2.1 0x59E8 = v4.3 0x2A71 = v6.0 0x2B71  (18 B)
shared_code_59E8:
    DB  8Eh, C0h, BBh, 00h, 50h, 26h, C7h, 07h, 00h, 8Eh, 26h, C7h, 47h, 02h, 00h, 04h
    DB  5Bh, 07h

; ----------------------------------------------------------------------------
; KODE-BLOK 140:  v2.1 0x5F5B = v4.3 0x39C3 = v6.0 0x3AC3  (17 B)
shared_code_5F5B:
    DB  00h, 00h, BAh, CAh, FFh, B8h, 04h, 00h, EFh, BAh, DAh, FFh, EFh, BAh, 02h, 00h
    DB  B0h

; ----------------------------------------------------------------------------
; KODE-BLOK 141:  v2.1 0x60FD = v4.3 0x3AB8 = v6.0 0x3BB8  (18 B)
shared_code_60FD:
    DB  2Eh, A1h, 02h, 00h, 8Eh, C0h, 26h, 80h, 3Eh, 5Dh, 00h, FFh, 74h, 10h, B8h, 01h
    DB  30h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 142:  v2.1 0x6148 = v4.3 0x3B01 = v6.0 0x3C01  (16 B)
shared_code_6148:
    DB  86h, CDh, 83h, F9h, 2Eh, 73h, 03h, B9h, 2Eh, 00h, 81h, C9h, 00h, 80h, 89h, 0Eh

; ----------------------------------------------------------------------------
; KODE-BLOK 143:  v2.1 0x618E = v4.3 0x3B5F = v6.0 0x3C5F  (18 B)
shared_code_618E:
    DB  0Bh, C9h, 75h, 15h, 06h, 2Eh, A1h, 02h, 00h, 8Eh, C0h, 26h, A1h, 35h, 01h, 07h
    DB  3Bh, 06h

; ----------------------------------------------------------------------------
; KODE-BLOK 144:  v2.1 0x637F = v4.3 0x3E2D = v6.0 0x3F2D  (17 B)
shared_code_637F:
    DB  C7h, 45h, 08h, 00h, 66h, C7h, 45h, 0Ah, 00h, 00h, B8h, 01h, 00h, 89h, 45h, 0Ch
    DB  B8h

; ----------------------------------------------------------------------------
; KODE-BLOK 145:  v2.1 0x6509 = v4.3 0x3F91 = v6.0 0x4096  (66 B)
shared_code_6509:
    DB  01h, 59h, 83h, C7h, 0Ah, 81h, C3h, 38h, 04h, E2h, F2h, B8h, 00h, 30h, 8Eh, C0h
    DB  BFh, F6h, FFh, 26h, C7h, 05h, 00h, 00h, B8h, 00h, 30h, BBh, E0h, FFh, B1h, 04h
    DB  D3h, C0h, 8Ah, E8h, 24h, F0h, 03h, C3h, 80h, D5h, 00h, 80h, E5h, 0Fh, 86h, E9h
    DB  32h, EDh, 26h, 89h, 45h, 06h, 26h, 89h, 4Dh, 08h, 1Eh, B8h, 00h, F0h, 8Eh, D8h
    DB  B8h, 00h

; ----------------------------------------------------------------------------
; KODE-BLOK 146:  v2.1 0x6527 = v4.3 0x40BC = v6.0 0x41C1  (20 B)
shared_code_6527:
    DB  B1h, 04h, D3h, C0h, 8Ah, E8h, 24h, F0h, 03h, C3h, 80h, D5h, 00h, 80h, E5h, 0Fh
    DB  86h, E9h, 32h, EDh

; ----------------------------------------------------------------------------
; KODE-BLOK 147:  v2.1 0x65B1 = v4.3 0x4043 = v6.0 0x4148  (21 B)
shared_code_65B1:
    DB  00h, ABh, 8Ch, C8h, ABh, BAh, 02h, 00h, B0h, CFh, EEh, FBh, 8Ch, D8h, 8Eh, C0h
    DB  BAh, 00h, 01h, ECh, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 148:  v2.1 0x6625 = v4.3 0x40B7 = v6.0 0x41BC  (33 B)
shared_code_6625:
    DB  B0h, 01h, C3h, 8Ch, D8h, B1h, 04h, D3h, C0h, 8Ah, E8h, 24h, F0h, 03h, C3h, 80h
    DB  D5h, 00h, 80h, E5h, 0Fh, 86h, E9h, 32h, EDh, 89h, 45h, 04h, 89h, 4Dh, 06h, C3h
    DB  BEh

; ----------------------------------------------------------------------------
; KODE-BLOK 149:  v2.1 0x662A = v4.3 0x3FAF = v6.0 0x40B4  (20 B)
shared_code_662A:
    DB  B1h, 04h, D3h, C0h, 8Ah, E8h, 24h, F0h, 03h, C3h, 80h, D5h, 00h, 80h, E5h, 0Fh
    DB  86h, E9h, 32h, EDh

; ----------------------------------------------------------------------------
; KODE-BLOK 150:  v2.1 0x6696 = v4.3 0x4246 = v6.0 0x4376  (18 B)
shared_code_6696:
    DB  BAh, 00h, 01h, ECh, B0h, 20h, E6h, 00h, BAh, 22h, FFh, B8h, 00h, 80h, EFh, 1Fh
    DB  61h, CFh

; ----------------------------------------------------------------------------
; KODE-BLOK 151:  v2.1 0x6708 = v4.3 0x4128 = v6.0 0x4258  (18 B)
shared_code_6708:
    DB  BAh, 00h, 01h, ECh, B0h, 20h, E6h, 00h, BAh, 22h, FFh, B8h, 00h, 80h, EFh, 1Fh
    DB  61h, CFh

; ----------------------------------------------------------------------------
; KODE-BLOK 152:  v2.1 0x69C9 = v4.3 0x459F = v6.0 0x46DB  (23 B)
shared_code_69C9:
    DB  B0h, 01h, C3h, 06h, 2Eh, A1h, 02h, 00h, 8Eh, C0h, 26h, 81h, 3Eh, 35h, 01h, E8h
    DB  03h, 07h, 7Dh, 01h, C3h, 60h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 153:  v2.1 0x6A13 = v4.3 0x45F3 = v6.0 0x472F  (17 B)
shared_code_6A13:
    DB  06h, 2Eh, A1h, 02h, 00h, 8Eh, C0h, 26h, C7h, 06h, 35h, 01h, 00h, 00h, 07h, 61h
    DB  C3h

; ----------------------------------------------------------------------------
; KODE-BLOK 154:  v2.1 0x7127 = v4.3 0x54BC = v6.0 0x562A  (27 B)
shared_code_7127:
    DB  00h, C6h, 04h, 00h, 46h, E2h, FAh, 5Eh, 26h, A0h, 63h, 00h, 3Ch, 00h, 74h, 0Bh
    DB  FEh, C8h, C6h, 04h, 01h, 74h, 04h, C6h, 44h, 01h, 01h

; ----------------------------------------------------------------------------
; KODE-BLOK 155:  v2.1 0x71D7 = v4.3 0x5643 = v6.0 0x57BF  (47 B)
shared_code_71D7:
    DB  00h, D1h, E8h, 26h, A3h, 75h, 00h, 26h, A1h, 6Dh, 00h, 50h, B9h, 02h, 00h, F7h
    DB  E1h, 33h, D2h, 26h, F7h, 36h, 7Ah, 00h, 26h, A3h, 7Ch, 00h, 58h, 33h, D2h, 26h
    DB  F7h, 36h, 7Ah, 00h, 26h, A3h, 80h, 00h, F8h, C6h, 06h, 02h, 00h, 02h, C3h

; ----------------------------------------------------------------------------
; KODE-BLOK 156:  v2.1 0x7263 = v4.3 0x56B3 = v6.0 0x5870  (17 B)
shared_code_7263:
    DB  02h, ECh, 3Ah, 06h, 00h, 00h, 5Ah, 75h, 02h, F8h, C3h, 52h, 51h, A0h, 00h, 00h
    DB  BAh

; ----------------------------------------------------------------------------
; KODE-BLOK 157:  v2.1 0x727B = v4.3 0x56CB = v6.0 0x5888  (35 B)
shared_code_727B:
    DB  02h, EEh, E8h, 51h, 00h, 59h, 5Ah, A8h, 99h, 74h, 0Dh, 51h, 50h, E8h, B1h, FFh
    DB  58h, 59h, 72h, 02h, E2h, DDh, F9h, C3h, F8h, C3h, B9h, 0Ah, 00h, A2h, 03h, 00h
    DB  52h, 51h, B8h

; ----------------------------------------------------------------------------
; KODE-BLOK 158:  v2.1 0x72AE = v4.3 0x56FE = v6.0 0x58BB  (17 B)
shared_code_72AE:
    DB  02h, A0h, 03h, 00h, EEh, E8h, 4Dh, 00h, 59h, 5Ah, A8h, 10h, 74h, 0Bh, 50h, 8Bh
    DB  16h

; ----------------------------------------------------------------------------
; KODE-BLOK 159:  v2.1 0x72C0 = v4.3 0x5710 = v6.0 0x58CD  (20 B)
shared_code_72C0:
    DB  00h, EDh, 0Bh, C0h, 58h, 75h, 04h, A8h, 8Fh, 74h, 04h, E2h, CEh, F9h, C3h, F8h
    DB  C3h, 51h, 52h, BAh

; ----------------------------------------------------------------------------
; KODE-BLOK 160:  v2.1 0x72D5 = v4.3 0x5725 = v6.0 0x58E2  (17 B)
shared_code_72D5:
    DB  02h, B9h, 0Bh, 00h, E2h, FEh, B9h, FFh, FFh, ECh, A8h, 01h, 74h, 1Dh, E2h, F9h
    DB  BAh

; ----------------------------------------------------------------------------
; KODE-BLOK 161:  v2.1 0x72E7 = v4.3 0x5737 = v6.0 0x58F4  (36 B)
shared_code_72E7:
    DB  02h, B0h, D8h, EEh, B9h, 09h, 00h, E2h, FEh, ECh, 50h, B9h, 09h, 00h, E2h, FEh
    DB  B0h, D0h, EEh, B9h, 09h, 00h, E2h, FEh, 58h, 5Ah, 59h, C3h, 51h, 52h, B9h, 09h
    DB  00h, E2h, FEh, BAh

; ----------------------------------------------------------------------------
; KODE-BLOK 162:  v2.1 0x731E = v4.3 0x576E = v6.0 0x592B  (22 B)
shared_code_731E:
    DB  02h, B0h, D8h, EEh, B9h, 09h, 00h, E2h, FEh, B0h, D0h, EEh, B9h, 09h, 00h, E2h
    DB  FEh, 33h, C0h, 5Ah, 59h, C3h

; ----------------------------------------------------------------------------
; KODE-BLOK 163:  v2.1 0x7349 = v4.3 0x5AC8 = v6.0 0x5C85  (17 B)
shared_code_7349:
    DB  00h, 26h, 88h, 0Eh, 6Ah, 00h, F7h, E1h, 26h, A3h, 6Dh, 00h, B8h, 01h, 00h, 8Ah
    DB  0Eh

; ----------------------------------------------------------------------------
; KODE-BLOK 164:  v2.1 0x7369 = v4.3 0x5AE8 = v6.0 0x5CA5  (36 B)
shared_code_7369:
    DB  00h, 40h, 26h, A3h, 6Fh, 00h, B9h, 20h, 00h, F7h, E1h, 26h, A3h, 73h, 00h, BAh
    DB  00h, 00h, 26h, 8Bh, 0Eh, 6Bh, 00h, F7h, F1h, 83h, FAh, 00h, 74h, 01h, 40h, 26h
    DB  A3h, 71h, 00h, A0h

; ----------------------------------------------------------------------------
; KODE-BLOK 165:  v2.1 0x738E = v4.3 0x5B0D = v6.0 0x5CCA  (26 B)
shared_code_738E:
    DB  00h, 26h, A2h, 79h, 00h, 26h, A1h, 7Ah, 00h, 33h, D2h, 26h, F7h, 36h, 6Bh, 00h
    DB  26h, A3h, 7Eh, 00h, C3h, 52h, 51h, 50h, 8Bh, 16h

; ----------------------------------------------------------------------------
; KODE-BLOK 166:  v2.1 0x73E0 = v4.3 0x5B94 = v6.0 0x5D51  (19 B)
shared_code_73E0:
    DB  59h, C3h, B1h, 04h, D3h, C0h, 8Ah, E8h, 24h, F0h, 03h, C3h, 80h, D5h, 00h, 80h
    DB  E5h, 0Fh, A3h

; ----------------------------------------------------------------------------
; KODE-BLOK 167:  v2.1 0x73E2 = v4.3 0x3FAF = v6.0 0x40B4  (16 B)
shared_code_73E2:
    DB  B1h, 04h, D3h, C0h, 8Ah, E8h, 24h, F0h, 03h, C3h, 80h, D5h, 00h, 80h, E5h, 0Fh

; ----------------------------------------------------------------------------
; KODE-BLOK 168:  v2.1 0x73F8 = v4.3 0x5BAC = v6.0 0x5D69  (39 B)
shared_code_73F8:
    DB  00h, C3h, 52h, 51h, 50h, E8h, 1Eh, 00h, BAh, 80h, 00h, 58h, D0h, E0h, D0h, E0h
    DB  32h, E4h, 03h, D0h, ECh, 83h, C2h, 02h, 86h, E0h, ECh, B1h, 04h, D2h, E4h, 24h
    DB  0Fh, 0Ah, C4h, 59h, 5Ah, C3h, BAh

; ----------------------------------------------------------------------------
; KODE-BLOK 169:  v2.1 0x7426 = v4.3 0x5BDA = v6.0 0x5D97  (25 B)
shared_code_7426:
    DB  D2h, E4h, 0Ah, C4h, EEh, C3h, FAh, BAh, 02h, 00h, B0h, FDh, EEh, BAh, 22h, FFh
    DB  B8h, 00h, 80h, EFh, FBh, B8h, 02h, 02h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 170:  v2.1 0x746D = v4.3 0x5C21 = v6.0 0x5DDE  (19 B)
shared_code_746D:
    DB  00h, 59h, 43h, 46h, E2h, F2h, 33h, C0h, 8Eh, C0h, 26h, 80h, 3Eh, 5Dh, 00h, FFh
    DB  75h, 0Ch, BEh

; ----------------------------------------------------------------------------
; KODE-BLOK 171:  v2.1 0x753E = v4.3 0x5CD7 = v6.0 0x5E94  (21 B)
shared_code_753E:
    DB  75h, 09h, ACh, 3Ch, 20h, 75h, 04h, 5Eh, 58h, F8h, C3h, 5Eh, 58h, F9h, C3h, 50h
    DB  51h, B8h, 00h, 30h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 172:  v2.1 0x7614 = v4.3 0x5DAC = v6.0 0x63BE  (19 B)
shared_code_7614:
    DB  B9h, 20h, 00h, FEh, CFh, 75h, EAh, 80h, FBh, AAh, 74h, 03h, F9h, 58h, C3h, F8h
    DB  58h, C3h, B9h

; ----------------------------------------------------------------------------
; KODE-BLOK 173:  v2.1 0x770B = v4.3 0x5E9E = v6.0 0x64B0  (16 B)
shared_code_770B:
    DB  26h, 80h, 3Dh, FFh, 74h, 39h, 8Bh, C7h, B9h, FFh, FFh, 05h, 02h, 00h, 57h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 174:  v2.1 0x7770 = v4.3 0x5EF9 = v6.0 0x650B  (16 B)
shared_code_7770:
    DB  26h, 38h, 45h, 3Bh, 74h, 0Bh, 83h, C7h, 3Ch, 26h, 80h, 3Dh, FFh, 75h, F1h, EBh

; ----------------------------------------------------------------------------
; KODE-BLOK 175:  v2.1 0x77F0 = v4.3 0x5F84 = v6.0 0x6596  (16 B)
shared_code_77F0:
    DB  32h, E4h, 03h, F0h, 8Ah, 1Ch, 32h, FFh, 58h, 0Ah, C0h, 75h, 07h, 8Bh, C3h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 176:  v2.1 0x7873 = v4.3 0x5FCF = v6.0 0x65E1  (18 B)
shared_code_7873:
    DB  64h, 26h, 8Ah, 05h, 32h, E4h, 03h, F0h, 8Bh, 1Ch, 58h, 0Ah, C0h, 75h, 07h, 8Bh
    DB  C3h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 177:  v2.1 0x789C = v4.3 0x6019 = v6.0 0x662B  (22 B)
shared_code_789C:
    DB  64h, 26h, 8Ah, 05h, 32h, E4h, 03h, F0h, 8Bh, 1Ch, 81h, C3h, C3h, 02h, 58h, 0Ah
    DB  C0h, 75h, 07h, 8Bh, C3h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 178:  v2.1 0x78CC = v4.3 0x6049 = v6.0 0x665B  (16 B)
shared_code_78CC:
    DB  64h, 26h, 8Ah, 05h, 32h, E4h, 03h, F0h, 56h, 8Ah, 04h, 26h, 22h, 45h, 01h, B8h

; ----------------------------------------------------------------------------
; KODE-BLOK 179:  v2.1 0x792E = v4.3 0x60AB = v6.0 0x66D5  (17 B)
shared_code_792E:
    DB  64h, 26h, 8Ah, 05h, 32h, E4h, 03h, F0h, 83h, C6h, 20h, 80h, 3Ch, 00h, 75h, 10h
    DB  B8h

; ----------------------------------------------------------------------------
; KODE-BLOK 180:  v2.1 0x7947 = v4.3 0x60C4 = v6.0 0x66EE  (21 B)
shared_code_7947:
    DB  58h, 0Ah, C0h, 75h, 1Eh, 5Fh, C3h, 56h, B9h, 08h, 00h, 32h, E4h, 8Ah, 04h, 3Ch
    DB  20h, 74h, 08h, 60h, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 181:  v2.1 0x795E = v4.3 0x60DB = v6.0 0x6705  (16 B)
shared_code_795E:
    DB  61h, 46h, E2h, F2h, 5Eh, 58h, 0Ah, C0h, 75h, 02h, 5Fh, C3h, 56h, B0h, 2Fh, E8h

; ----------------------------------------------------------------------------
; KODE-BLOK 182:  v2.1 0x798E = v4.3 0x610B = v6.0 0x6735  (28 B)
shared_code_798E:
    DB  64h, F3h, A4h, 07h, 5Fh, C3h, 83h, F9h, 08h, 75h, 03h, 5Eh, 5Fh, C3h, C6h, 04h
    DB  20h, 46h, E2h, FAh, EBh, E1h, 26h, 80h, 7Dh, 3Bh, 4Eh, 74h

; ----------------------------------------------------------------------------
; KODE-BLOK 183:  v2.1 0x7F95 = v4.3 0x7F9D = v6.0 0x7F9D  (32 B)  [reset-stub-region]
shared_code_7F95:
    DB  B0h, 01h, F0h, 26h, 86h, 07h, 3Ch, 01h, 74h, F6h, 26h, C6h, 47h, 01h, 03h, BAh
    DB  40h, 02h, EFh, B8h, 00h, 00h, 8Eh, D8h, BFh, 58h, 00h, 89h, 1Dh, 8Ch, 45h, 02h

; ----------------------------------------------------------------------------
; KODE-BLOK 184:  v2.1 0x7FB5 = v4.3 0x7FC2 = v6.0 0x7FC2  (38 B)  [reset-stub-region]
shared_code_7FB5:
    DB  BAh, A0h, FFh, B8h, 38h, F8h, EFh, B8h, 3Ah, 00h, BAh, A4h, FFh, EFh, B8h, BAh
    DB  90h, BAh, A8h, FFh, EFh, BAh, A6h, FFh, B8h, F8h, 01h, EFh, BAh, A2h, FFh, B8h
    DB  F8h, 3Fh, EFh, EAh, 04h, 00h

; --- fælles kode-blokke: 184 ---
END
