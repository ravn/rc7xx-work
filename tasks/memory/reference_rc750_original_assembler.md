# RC750/RC759-PROM'ens oprindelige assembler — research 2026-12-18

**Spørgsmål (bruger):** PROM'erne indeholder 80186-instruktioner (PUSHA/POPA), men
RASM-86 v1.2 / ASM-86 v1.1 er rene 8086-assemblere (ERROR NO: 1 på PUSHA). Hvilken
assembler kan den oprindelige programmør (Regnecentralen, ~1984-87) have brugt?

## Konklusion

**[#1] RASM-86 (DRI)** — to under-hypoteser som PROM-byte alenen ikke kan skelne
(`db 060h` og `pusha` giver identiske bytes):

1. **186-dygtig RASM-86 (1.3/1.4/1.4a, ~1986-87) med `$186`-switch** — hvis PROM'en er fra 1986+.
2. **RASM-86 v1.2 / ASM-86 v1.1 + eksplicitte `db 060h`/`db 061h`** — projekts egen
   XIOS-workflow gør præcis det (ASSEMBLER_COMPATIBILITY.md §5.I), og RC/Kraglund
   brugte dokumenteret v1.2 (BDOS.CON) + v1.1 (SUP/RTM/MEM/CIO/SYSDAT)
   (dri/RC_CUSTOMIZATIONS.md). RC's SW1400-disk (feb-1987) shipper stadig asm86.cmd v1.1.

## Beviser

- **[V] Fingerprint = DRI-familien.** Målt på 6 disassemblerings-varianter
  (tasks/rc759-bootprom/variants/*.asm, byte-kolonner): dest-in-REG 1328:29; JMP-near
  (E9) aldrig forkortet (199 små E9'er); AX-imm aldrig forkortet (`CMP AX,0` -> `3D 00 00`);
  ADD/ADC/SUB/SBB/CMP forkortes til signeret imm8 (`83 ib`); AND/OR/XOR forkortes aldrig.
  RASM-86 v1.2 probed under emu2 (scratch/tmp/asm-research/rasm_probe/): **alle regler
  matcher — 2 byte-eksakte truf** (`AND DX,-16` -> `81 E2 F0 FF`; `CMP AX,0` -> `3D 00 00`).
  v1.2 afviser PUSHA/POPA/BOUND/ENTER/LEAVE/INSB/OUTSW/PUSH-imm/`$186` (ERROR 1/7 + SYNTAX ERROR).
- **[V] 186-dygtig RASM-86 fandtes senest nov-1986; v1.4a 12-mar-1987.**
  DRI "Programmers Utilities Guide for Concurrent DOS 86" (1065-043-001, nov 1986):
  run-time-parameter `186` "Permit 186 opcodes" + Tabel 4-18 (BOUND, ENTER, INSB/WSB,
  LEAVE, OUTSB/WSB, POPA, PUSHA, shift/rotate-by-count). RASM86.EXE i Nov-1988
  Concurrent DOS Programmer's Toolkit (bitsavers): strings "RASM-86 Assembler
  12-Mar-87 PC-DOS Version 1.4a" + "ATTEMPT TO USE 186/286 INSTRUCTIONS WITHOUT SWITCH".
  1985-CDOS-4.1-OEM-kit indeholder stadig .OBJ'er med "RASM-86 1.2 10/31/83"-banner
  -> 186-støtte kom mellem nov-1985 og nov-1986.
- **[V] DRI-familie-markør:** RASM-86/ASM-86 placerer FØRSTE operand i modrm.reg
  (omvendt Intel) — konsekvent med de 23 XCHG-operand-skift i den byte-eksakte port
  (reference_asm86_emu2_dialect.md).

## Retrettet underveis: d-taben i ASSEMBLER_COMPATIBILITY.md var forkert for UASM

Målt 2026-12-18 (uasm v2.60, scratch/tmp/asm-research/dprobe.asm): `xor ax,bx` ->
`33 C3`, `mov ax,bx` -> `8B C3`, `add ax,bx` -> `03 C3` — **d=1 (dest-in-REG),
samme som DRI og PROM'en**. Tabellens "MASM/JWasm/UASM = d=0" var derfor forkert
for UASM (rettet i dokumentet §2/§3.D). Konsekvens: MASM/TASM/NASM er IKKE udelukket
via d-bit-argumentet (rækkerne aldrig målt her); udelukkelse hviler nu kun på fravær
af bevis for 186-dygtig MASM i 1984-87 + at RC var DRI-værksted. Den reelle
UASM-vs-DRI-forskel er **imm-shortening** (`and dx,-16` -> `83 E2 F0` vs PROM's
`81 E2 F0 FF`; `cmp ax,0` -> `83 F8 00` vs `3D 00 00`) — tvinges med `WORD PTR`
(portkilden: `AND DX, WORD PTR 0FFF0h`, `CMP AX, WORD PTR 00000h`) /
`OPTION NOSIGNEXTEND`.

## Udelukket / svagt

- **A86 (Eric Isaacson — tilskrivning afklaret: "Copyright (C)1986--1987 Eric
  Isaacson", Bloomington IN; ikke DRI):** foretrækker short JMP vs PROM's 199
  uforkortede E9'er + bevidst "footprint"-blanding af opcodes (A01.DOC). [V dok / G]
- **Intel assemblere:** ingen 186-assembler fundet (bitsavers Intel-kataloger dækket). [V fravær]
- **ASM-86 hypotetisk 186-version:** nul belæg for at den er skruet sammen. [G]
- **MACRO-86/OASM/Xicom:** ikke undersøgt; MACRO-86 er ældre end 80186.

## [G] Uafklaret

Præcis version/dato for første 186-dygtige RASM-86; 1.4a's encodings (DOS EXE,
antaget identiske med v1.2 — ikke probed); om RC rent faktisk anskaffede 1.3+;
PROM-datering (ROD398/ROD399/ROE114/ROE115 ikke-audkodet); MASM/TASM/NASM/gas
d-bits (ubekræftede rækker i tabellen).

**Materiale:** scratch/tmp/asm-research/ (guides, toolkit, A86-arkiver, probe-scripts) —
session-artefakter, ikke committet.