---
name: bootprom-uasm-port
description: RC759 v2.1 + RC750 v4.3/v6.0 boot-PROM porteret til uasm v2.60 — alle BYTE-EKSAK (3a777d56 / 731d2f46 / 32d220c0); R1-R10-regsæt dækkede alle tre (+R11 0FFh-padding->DUP-kompaktering for RC750), ASM86-forkortningsregler, CS:-disp16-quirk, LOCK MOV/A2028, probe-metode
type: reference
originDate: 2026-12-17
---

# uasm-port af RC759 v2.1 boot-PROM — status og varig viden

**Verdict [V] (2026-12-17):** uasm v2.60 genskaber den originale PROM
byte-eksakt — 32768 byte, CRC32 `3a777d56` — fra den porterede kilde.
 Konsolideret i `main` 2026-12-18 (merge `e71c8f3`; gren `bootprom-uasm`
 slettet). Alle detaljer (pipeline, R1-R10-tabel, probe-kæde
 7-10, omkostningsvurdering v4.3/v6.0): `tasks/rc759-bootprom/uasm/README.md`.

**Verdict [V] (2026-12-18): RC750 v4.3 + v6.0 ALSO byte-exake under uasm**
(CRC32 `731d2f46` / `32d220c0`, 32768 byte hver). Samme R1-R10-regler
dækkede alle tre PROMs uden udvidelser; oracle
`build_and_verify_rc750.py`. Detaljer:
`tasks/rc759-bootprom/uasm/README.md` afsnit "RC750 v4.3/v6.0-port".

## Pipeline (en kommando)

    cd tasks/rc759-bootprom/uasm
    python3 build_and_verify.py    # uasm -q -1 -bin -> byte-sammenligning + CRC32 mod PROM

uasm-binær: `tasks/rc75x-ccpm/tools/uasm/ClangUnixR/uasm` (delt med
rc75x-ccpm); `-1` = 80186-tilstand, krævet for PUSHA/POPA/LOCK.
`uasm/build/` committes ikke.

**Kilden er uasm-teksten (2026-12-18):** `bootrom.a86` + de 6
`*.a86`-moduler er den kanoniske kilde (redigeres direkte; endelsen
`.a86` erstattede `_uasm.asm` 2026-12-18). Bootstrap
filteret `port_from_asm86.py` (ASM86-dialekt -> uasm, regler R1-R11) er
taget af drift og **slettet**, nu kilden er byte-eksakt uden kode-DB'er;
reglerne lever i README-tabellen + git-history. Modul-headerne er skiftet
fra "DR ASM86 v1.1" til "uasm v2.60". Master-filen genopbygges ikke fra et
MASTER-templat (self-healing-trinnet er væk).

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

## RC750 v4.3/v6.0-resultat (2026-12-18): BYTE-EKSAK for begge [V]

Samme metode anvendt på RC750 v4.3 (`731d2f46`) og v6.0 (`32d220c0`) —
**begge byte-eksakte under uasm**. Nøgle-fundt:

- **R1-R10 dækkede RC750 fuldstændigt** — ingen nye regler. v4.3 og v6.0 er
  to uafhængige rekonstruktioner (ikke én delt kilde); porteren klarede
  begge uden dialekt-udvidelser.
- **LOCK MOV afvises af uasm (A2028)** — alle former; R6 DB-fallback.
  **LOCK XCHG er derimod native** (`F0 26 86 07`, matcher PROM).
- **CS: + moffs/direkte adresse er native-korrekt** (`MOV AX, CS:WORD PTR
  [00000h]` -> `2E A1 00 00`; IDIV/MUL/DIV/JMP CS: alle matcher PROM).
  Kun de 6 bare `CS:<size> PTR [reg]`-linjer folder +0 -> R10 DB.
- **uasm `-Fo<fil>`-syntax er streng** (bart `-F` -> warning A4109).

Regel-counts v6.0/v4.3: R3 125/125, R5 4/3, R6 4/4, R8 132/108,
R9 33+4/29+4, R10 6/6. Artefakter: `build_and_verify_rc750.py`,
`rc750v60.a86`, `rc750v43.a86` (i `tasks/rc759-bootprom/uasm/`).

**Kilden er uasm-teksten (2026-12-18):** `rc750v60.a86` /
`rc750v43.a86` er den kanoniske kilde (redigeres direkte). Bootstrap
filteret `port_rc750_to_uasm.py` (ASM86-dialekt -> uasm, regler R1-R13) er
taget af drift og **slettet**; reglerne lever i README-tabellen +
git-history. Headerne er skiftet til "uasm v2.60". Begge versioner
genverificeret byte-eksakte efter porteringens fjernelse (731d2f46 /
32d220c0).

**R11 padding-kompaktering (2026-12-18):** den ubrugte PROM-plads var
identiske `DB 0FFh`-linjer (v6.0: 5809 byte, v4.3: 7387 byte — hver især ét
sammenhængende løb). uasm accepterer MASM-DUP inde i et segment
(`DB n DUP(0FFh)`, verificeret v2.60; `times`/`DS` understøttes ikke, og
ORG-huller fyldes med 00h ikke FFh, så padding skal være eksplicit).
Porterens R11 samler ethvert løb af rene, kommentarløse 0FFh-DB-linjer
(>=16 byte) til én DUP-linje; data-/kode-segmenter røres aldrig (blandede
bytes eller kommentar). Begge PROMs forbliver byte-eksakte efter
kompakteringen (genverificeret). Kildefilernes linjetal faldt v6.0
11235->10509, v4.3 10831->9908.

**R12 PUSHA/POPA/XLAT -> native mnemoniker (2026-12-18):** de standalone
enkelt-byte DB-fald for 80186-instruktionerne PUSHA/POPA/XLAT (v6.0: 24+31+4
= 59 linjer; v4.3: 18+22+4 = 44) skrives nu som native mnemoniker i
`uasm -1`-tilstanden — encodning 60/61/D7 probe-verificeret identisk med
DB-faldene. Porterens R12 konverterer kun linjer hvor bytten matcher
mnemonic-annoteringen (uenighed = hard fejl) og bevarer byteliste-
annoteringen `'; [Fxxxx: bb]'`. Flerbyttede data-linjer matcher aldrig
(regexen kræver `\s+;` efter bytten). Begge PROMs forbliver byte-eksakte
(genverificeret efter konverteringen).

**R13 kode-DB -> rigtig assembler (2026-12-18):** brugskrav: DB-linjer der
svarer til kode skal være rigtig assembler (data-DB'er er tilladt). 10
linjer/version konverteret (6 CS:[reg] + 4 LOCK MOV) via to mekanismer:
(a) lokalt uasm-patch -- AP_LOCK på MOVs mem-former (0x8A/0x88,
H/instruct.h; spejler XCHG mem-former og ari()-macroen); uden patchet
afviser uasm LOCK MOV med A2028. Dokumenteret i
tools/uasm/UPSTREAM.md "Lokale patches"; rebuild påkrævet ved uasm-opdatering.
(b) ZERO_DISP-anke -- `LABEL WORD` (værdi 0, udgiver ingen bytes) efter
første ORG 00000h; CS:[reg] omskrives til CS:[reg+ZERO_DISP] => mod=10 +
disp16=0000 = præcis PROM-byteformen. EA-fjernhoppet @7FE5 (1 linje/version)
forbliver DB -- værktøjsgrænse: A2251 (NEEDLABEL) afviser tal-immediate,
colon_op kræver reelt SEGMENT/GROUP-symbol, og uasm har ingen SEGMENT...AT
(intet T_AT-token; AT->ORG er porterens konvertering). Efter R13 findes ingen
konverterbare kode-DB'er (verificeret: eneste kode-annoterede DB'er er
de 2 EA-linjer; eneste uannoterede er R11-padding). Begge PROMs BYTE-EKSAK
(genverificeret).

**v2.1-bootromporten også uden kode-DB (2026-12-18):** R12/R13-mekanikerne
fra RC750-porteren backported til `port_from_asm86.py`: R6 LOCK MOV ->
native (patchet uasm + `-1`; whitelist-validering bevaret), R10 CS:[reg] ->
`CS:[reg+ZERO_DISP]` (anker `ZERO_DISP LABEL WORD` indskudt i display_init
umiddelbart efter ORG 00000h — symbolet er globalt på tværs af masterens
INCLUDEs), ny R11 DB->mnemonic (060h/061h/0D7h + PUSHA/POPA/XLAT-kommentar;
25 PUSHA/POPA + 2 XLAT linjer; operand/mnemonic-par valideres mod
DB_TO_MNEMONIC). XLAT-probe: `xlat` -> D7 under `-1` [V]. Bootrom-porten
har nu **0 kode-DB'er** (v2.1 har ingen EA-fjernhop — de 2 sidste kode-DB'er
var XLAT) og forbliver BYTE-EKSAK (CRC32 3a777d56, genverificeret efter
omskrivningen). Reglerne er nu R1-R11 (docstring + README autoritative).

**Konklusion for "kun uasm fremover":** uasm er en legitim enkelt-assembler
til alle tre boot-PROM'ene (v2.1, RC750 v4.3, v6.0) — output matcher PROM
byte-for-byte, og ALLE kode-DB'er er native mnemoniker. Eneste undtagelse
nogensinde: RC750's 2 EA-fjernhop/version (uasm-udtrykkelsesgrænse: ingen
SEGMENT...AT); v2.1 har ingen. Resten er data-DB'er (tilladt — data, ikke
kode).
**2026-12-18: glyf-07h-betinget + UASM-betingelses-mekanisme [V].** Den eneste
font-forskel mellem v2.1 og den nyere RC759-familie (5.1/4.0/2-5.1) er glyf
kode 07h (tom vs. hul boks i linje 2-10, 9 byte). Løst med
`IF RC759_NEWER_FONT / ELSE / ENDIF` i fontdata.a86 (EQU-flag, default 0 =
v2.1). Begge grene målt mod rigtige ROM-bytes: default = orakel BYTE-EKSAK
(3a777d56); EQU 1 = hele fontregionen 009Eh-2161h (8388 B) byte-identisk med
alle tre nyere PROMs ved -3 B forskydning. Toolchain-fakta: denne UASM
v2.60-build lader HVERKEN `IFDEF` se `-D`-tekstmakroer (-DNavn, -DNavn=1,
-DNavn=AAh testet) eller `-Fi`-tvingede includes (testet) -- den eneste
virgende mekanisme er in-file `EQU` + `IF`/`IFDEF`.
