---
name: bootprom-uasm-port
description: RC759 v2.1 boot-PROM porteret til uasm v2.60 — BYTE-EKSAK match (CRC32 3a777d56); R1-R10-regsæt, ASM86-forkortningsregler, CS:-disp16-quirk, probe-metode, v4.3/v6.0-udsigter
type: reference
originDate: 2026-12-17
---

# uasm-port af RC759 v2.1 boot-PROM — status og varig viden

**Verdict [V] (2026-12-17):** uasm v2.60 genskaber den originale PROM
byte-eksakt — 32768 byte, CRC32 `3a777d56` — fra den porterede kilde.
 Gren `bootprom-uasm`. Alle detaljer (pipeline, R1-R10-tabel, probe-kæde
 7-10, omkostningsvurdering v4.3/v6.0): `tasks/rc759-bootprom/uasm/README.md`.

## Pipeline (to kommandoer)

    cd tasks/rc759-bootprom/uasm
    python3 port_from_asm86.py     # 6 .asm-moduler (ASM86-dialekt) -> *_uasm.asm + master
    python3 build_and_verify.py    # uasm -q -1 -bin -> byte-sammenligning + CRC32 mod PROM

uasm-binær: `tasks/rc75x-ccpm/tools/uasm/ClangUnixR/uasm` (delt med
rc75x-ccpm); `-1` = 80186-tilstand, krævet for PUSHA/POPA/LOCK. Master
filen `bootrom_uasm.asm` er regenerérbar (indlejret MASTER-templatet i
porteren) -> self-healing pipeline. `uasm/build/` committes ikke.

## varig dialektviden (MÅLT med prober 7-10, ASM86 under emu2 er dommeren)

- **ASM86 immediate-forkortning:** AX er altid acc-imm16 (aldrig kortet,
  ikke engang for 0: `CMP AX,0` -> `3D 00 00`); ADD/ADC/SUB/SBB/CMP på
  andre 16-bit regs/WORD PTR mem forkortes signed [-128,127] (`83 /r ib`;
  -128 forkortes, +128 gør ikke); AND/OR/XOR forkorter ALDRIG (altid
  `81 /r iw`); 8-bit altid imm8 (begge assemblere enige).
  uasm's default matcher forkortningskolonnen -> tving kun `WORD PTR`
  hvor parterne ueniges (R9: 29 AX-linjer + AND DX + 3x OR WORD PTR).
- **CS:-disp16-quirk:** ASM86 koder `CS:` + bar register-indirect med
  eksplicit disp16=0 (mod=10): `CS:WORD PTR [BX]` -> `2E 8B 97 00 00`,
  `CALL CS:WORD PTR [DI]` -> `2E FF 95 00 00`; ES/DS samme former giver
  mod=00 uden disp (CS-specific). uasm folder ALLE +0-former (literal,
  EQU, expression) og har intet flag imod det -> kun DB-fallback (R10:
  5 linjer; bytes lånes af kildekomentarens byteliste).
- **DB-fallback-mønstret (R6/R10):** når to assemblere ueniges om
  encodning, og det ikke kan tvinges med syntaks, emitteres de
  verificerede bytes som DB med mnemonikken bevaret i kommentaren;
  oraklet beviser stadig byte-eksakthed.

## Lektionslog

- **ENOENT der overlever retries er en logik-bug, ikke en miljø-bug
  (2026-12-17).** Buildet ledte efter `bootprom_uasm.asm` mens porteren
  skrev `bootrom_uasm.asm` (ekstra "p"). Mismatchet blev først syntligt,
  da den gamle master forsvandt under self-heal-eksperimentet; indledningsvis
  misdiagnosticeret som iCloud-race — en realistisk mistanke, da en ægte
  eviction-hændelse fandt sted samme dag — men en 30 s retry-løkke hjalp
  ikke, og byte-sammenligning af filnavnet på disk med scriptets konstant
  afslørede sandheden. Lektion: når miljø-forklaring + retry ikke flytter
  metrikken, falsificér den egen logik først (progress-receipt-reglen).
- **iCloud-eviction er ægte:** filer under `~/z80` kan være midlertidigt
  utilgængelige for åbning (observeret 2026-12-17); modforanstaltning =
  deterministisk regenerering + kort retry i buildet.
- **Prober før portering** (jf.
  `feedback_two_error_spaces_and_measured_proxies.md`): kortlæg dialekten
  med små ASM86-kørsler før encoderen røres; gem probe-filer som evidens.

## Næste (projektålet)

Samme metode anvendt på RC750 v4.3 (CRC32 `731d2f46`) og v6.0
(`32d220c0`) — se `reference_rc750_bootprom_re.md` (WP-plan). v2.1-porten
beviser metoden ende-til-ende; nye dialekt-huller forventes i de
uafhængige v4.3/v6.0-kilder, og playbooket pr. hul er probe -> regel ->
DB-fallback. Porter-skelettet genbruges; prisen ligger i dialekt-kortlægning.