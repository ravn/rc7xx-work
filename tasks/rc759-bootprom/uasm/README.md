# bootrom.a86 — RC759 v2.1 boot-PROM porteret til uasm

**Verdict (2026-12-17): BYTE-EKSAK MATCH.** uasm v2.60 genskaber den originale
PROM — 32768 byte, CRC32 `3a777d56` — byte for byte fra den porterede kilde.

**Opdatering (2026-12-18): RC750 v4.3 og v6.0 er også portet til uasm og er
byte-eksakte** (CRC32 `731d2f46` / `32d220c0`) — se afsnit
"RC750 v4.3/v6.0-port" nedenfor. Samme R1-R10-regler; oracle
(`build_and_verify_rc750.py`). Kilden er nu kanonisk uasm-tekst;
bootstrap-porteren `port_rc750_to_uasm.py` er taget af drift og fjernet
(git-history).

**Opdatering (2026-12-18): bootrom-porten uden kode-DB.** R13-mekanismerne
fra RC750-porteren er nu også anvendt på v2.1-porten: de 8 `LOCK MOV`-linjer
(native via det patchede uasm + `-1`), de 5 `CS:[reg]`-quirk-linjer (native
via ZERO_DISP-ankeren) og 25 PUSHA/POPA + 2 XLAT-linjer (native i `-1`-
tilstand; XLAT = D7 verificeret med probe) er alle rigtige mnemoniker.
**Kode-DB-linjer: 0** — byte-eksakt mod PROM forbliver verificeret
(CRC32 `3a777d56`, genvalideret efter omskrivningen). Data-DB/DW (fontdata,
strenge, tabeller) er urørt — de er data, ikke kode.

Reproduktion (en kommando):

```sh
cd tasks/rc759-bootprom/uasm
python3 build_and_verify.py    # uasm-byg + byte-sammenligning mod PROM
```

Kilden er `bootrom.a86` + de 6 `*.a86`-moduler — den kanoniske
tekst, der redigeres direkte. Bootstrap fra ASM86-kilden skete engang med
`port_from_asm86.py` (regler R1-R11); det filter er taget af drift og filen
er fjernet (git-history).

## Hvorfor denne port findes

1. **Tredje uafhængige encoder (orakel-argument).** v2.1-rekonstruktionen
   (`../plan-rc750-byte-exact-2026-12-17.md`) er verificeret med ASM86 v1.1
   under emu2: den genererede .H86 er ≡ PROM i alle 32768 byte. Men ASM86 er
   der både oprindelse og eneste verifier — samme implementation encoder og
   verificerer. Disassemblere (libdis86-baseret, WP1) er uafhængige *dekodere*.
   uasm (ClangUnixR v2.60) tilføjer en uafhængig *encoder* uden fælles kode
   med nogen af dem. Byte-eksakt match på tværs af alle tre er et
   correctness-orakel mod det fysiske artefakt — ikke blot en ekvivalens-
   kontrol mellem afledte kunststykker.
2. **Native værktøjskæde til RC750 v4.3/v6.0-arbejdet.** Projektmålet
   (`../../memory/reference_rc750_bootprom_re.md`) er at bringe v4.3
   (CRC32 `731d2f46`) og v6.0 (`32d220c0`) på v2.1-niveau. Denne port
   beviser metoden ende-til-ende på v2.1: mekaniseret dialekt-kortlægning
   (probes), deterministisk porter, byte-eksakt oracle. uasm er native,
   fri og scriptbar — til forskel fra ASM86 under emu2.

## Pipeline

```
bootrom.a86 + 6 x *.a86                 (kanonisk kilde; redigeres direkte)
   |   build_and_verify.py:
   |     uasm -q -1 -bin -Fo build/bootrom.bin bootrom.a86
   |     (cwd = uasm/; master refereres med bart navn)
   v
build/bootrom.bin  --byte-sammenligning + CRC32-->
../roms/RC759-ROM-v1-2.1_ROA956-ROA955.rom
```

- uasm-binær: `../../rc75x-ccpm/tools/uasm/ClangUnixR/uasm` (delt med
  rc75x-ccpm-arbejdet).
- `-1` = 80186-tilstand — krævet (code.a86 bruger PUSHA/POPA/LOCK).
- `-bin` = flad binær fra laveste til højeste udlagte offset; tomme huller
  fyldes med 00. Modulerne dækker 0000h-7FFFh kontinuert, så outputtet
  skal være præcis 32768 byte.

## Modul-layout

| Modul | ORG | Størrelse | Indhold |
|---|---|---|---|
| display_init.a86 | 00000h | 158 B | ROM-signatur, i82730-blokke |
| fontdata.a86 | 0009Eh | 8388 B | 50/60 Hz skærmsfonte |
| tables.a86 | 02162h | 5854 B | Tabeller, strenge, IVT-prototype |
| code.a86 | 03840h | 18248 B | Primaer kode (FB84:0000h-) |
| reset_stub.a86 | 07F88h | 104 B | 80186 reset-entry (FFF8:0008h) |
| reset_vector.a86 | 07FF0h | 16 B | CPU-reset + 82730 SCP |

### Variantflag: RC759_NEWER_FONT (fontdata.a86)

Den eneste font-forskel mellem v2.1 og den nyere RC759-familie (v1-5.1, v2-4.0,
v2-5.1) er glyf-kode 07h [V]. `fontdata.a86` bærer flaget `RC759_NEWER_FONT`
(EQU, default **0** = v2.1's tomme glyf -- oraklet forbliver BYTE-EKSAK);
sættes det til **1** bliver linje 2-10 til en hul boks, og hele fontregionen
(8388 B, 009Eh-2161h) er byte-identisk med alle tre nyere PROMs ved -3 B
forskydning (målt 2026-12-18). Flaget er en in-file EQU, fordi denne UASM-build
hverken lader `IFDEF` se `-D`-makroer eller respekterer `-Fi` (testet tomt).

## Dialekt-forskelle ASM86 -> uasm (regler R1-R11)

Antallene stammer fra porterens egen output for v2.1 (2026-12-17).
Bootstrappen (ASM86 -> uasm) kørte i `port_from_asm86.py`, hvis docstring
dokumenterede hver regel; filteret er taget af drift og filen fjernet, så
denne tabel + git-history er nu den autoritative regelbeskrivelse.

| Regel | Transformation | Antal | Hvorfor |
|---|---|---|---|
| R1 | DSEG/CSEG-deklarationer droppes | 6 | uasm kender ikke ASM86-segmenter; ét SEGMENT-blok + ORG |
| R2 | Module-ENDs droppes | 7 | master-filen har det ene END |
| R3 | `JMPS lbl` -> `JMP SHORT lbl` | 98 | ASM86's kort-hop = EB xx; uasm kræver SHORT |
| R4 | `.NNNNh` -> `[NNNNh]` (kodedel) | 663 | ASM86's prikkede direkte adresse -> brakket memoform |
| R5 | `JMPF ...` -> `JMP ...` | 3 | uasm kender ikke JMPF; `JMP DWORD PTR [mem]` giver samme FF /5 |
| R6 | `LOCK MOV ...` -> native (R13) | 8 | patchet uasm (AP_LOCK) + `-1` kodter F0 8A/88 native; whitelist-validering bevaret |
| R7 | Alt andet uændret | - | ORG, EQU, DB/DW, strenge, overrides, LOCK XCHG, RETN/RETF |
| R8 | `JMP lbl` -> `JMP NEAR PTR lbl` | 98 | uasm ville optimere til kort EB xx; PROM'en har near E9 xx xx |
| R9 | `WORD PTR` tvunget foran immediat | 33 | uasm forkorter, hvor ASM86 ikke gør (set nedenfor) |
| R10 | `CS:[reg]` -> `CS:[reg+ZERO_DISP]` (R13) | 5 | ZERO_DISP-anker (LABEL WORD, værdi 0) tvinger mod=10+disp16=0000 — LABEL-foldes ikke |
| R11 | `DB 060h/061h/0D7h` med PUSHA/POPA/XLAT-kommentar -> native | 27 | uasm `-1` kender dem (60/61/D7 verificeret med prober); operand/mnemonic-par valideres |

R9-fordeling: 29 AX-linjer (13x `CMP AX,0` + diverse små ADD/SUB/CMP),
`AND DX,0FFF0h` (L2244), 3x `OR WORD PTR .000E2h,0` (L6806/6814/6818).
R10-linjer (alle code.asm): L1507, L2250, L2890 (`MOV DX, CS:WORD PTR [BX]`),
L5243 (`MOV DH, CS:BYTE PTR [BX+SI]`), L5920 (`CALL CS:WORD PTR [DI]`).

## Målte encoderingsregler (probe-kæden)

**ASM86's immediate-forkortning (prober 7-9; ASM86 under emu2 er dommeren):**

| Operand | ADD/ADC/SUB/SBB/CMP | AND/OR/XOR |
|---|---|---|
| AX (16-bit akkumulator) | altid acc-imm16 (05/0D/1D/25/2D/35/3D iw), aldrig kortet — ikke engang for 0 | altid 81 /r iw |
| Andre 16-bit regs + WORD PTR mem | forkortes signed [-128,127] (83 /r ib); -128 forkortes, +128 gør ikke | aldrig kortet |
| 8-bit regs + BYTE PTR mem | altid imm8 — begge assemblere enige | altid imm8 |

uasm's default matcher netop forkortnings-kolonnen -> R9 tvinger WORD PTR
kun dér, hvor ASM86 ikke forkorter, men uasm ville: AX i [-128,127] og
AND/OR/XOR i [-128,127].

**CS:-override-quirken (probe 10):** ASM86 koder `CS:` + bar register-indirect
operand med eksplicit disp16=0 (mod=10): `CS:WORD PTR [BX]` -> `2E 8B 97 00 00`,
`CALL CS:WORD PTR [DI]` -> `2E FF 95 00 00`, `CS:BYTE PTR [BX+SI]` -> `2E 8A B0 00 00`.
ES/DS med samme former giver mod=00 uden disp — det er CS-specific.
uasm folder ALLE former for *literal* +0 (`[BX]`, `[BX+00000h]`, EQU-symbol,
`(5-5)`-udtryk) og har intet flag, der slår foldingen fra (kun `-zld`, som
vedrører OMF far-call-record). En literal +0 kan altså ikke tvinges — men
R13 fandt en syntaks-vej: en `LABEL WORD`-displacement (ZERO_DISP-ankeren,
værdi 0) folder **ikke**, og tvinger dermed mod=10+disp16=0000 -> R10.

**Probe-filer:** `probe7_asm86_negimm.asm`, `probe8_asm86_bounds.asm`,
`probe9_asm86_posbound.asm` (ASM86) og `probe10_uasm_disp0.asm` (uasm) ligger
bevaret i denne mappe. ASM86-prober køres fra `../`:
`python3 tools/asm86_run.py uasm/<probe>.asm --keep --timeout 180`
(ASM86's mem-operander bruger prikket form `.00000h`); probe 10 køres
direkte med uasm. Prober 1-6 (grundlæggende dialekt-kortlægning, WORD
PTR-imm-former) blev kørt inline under sessionen; konklusionerne er
indarbejdet i porterens docstring.

## RC750 v4.3/v6.0-port (2026-12-18): BYTE-EKSAK for begge [V]

uasm genskaber **begge** RC750-PROMs byte-eksakt fra den porterede kilde:

| Version | PROM-fil | CRC32 | uasm-output | |
|---|---|---|---|---|
| v4.3 | `../roms/RC750_V4.3-linear_ROD398-ROD399.rom` | `731d2f46` | 32768 B, `731d2f46` | BYTE-EKSAK |
| v6.0 | `../roms/RC750_ROM_v6.0-ROE114-ROE115.rom` | `32d220c0` | 32768 B, `32d220c0` | BYTE-EKSAK |

Reproduktion (en kommando, fra denne mappe):

```sh
python3 build_and_verify_rc750.py          # bygger + verificerer begge
```

**Forudsætning:** uasm-binæret (`tasks/rc75x-ccpm/tools/uasm/ClangUnixR/uasm`)
skal være bygget af den patched kilde — R13 skriver native `LOCK MOV`, som
upatchet uasm afviser (A2028). Patch + rebuild-instruktion:
`../../rc75x-ccpm/tools/uasm/UPSTREAM.md` ("Lokale patches").

Kilden er `rc750v60.a86` / `rc750v43.a86` -- den kanoniske tekst,
der redigeres direkte. Siden 2026-12-18 er hver af dem en hovedfil der
INCLUDE'er de fire fælles basismoduler (`rc750_data_base.a86`,
`rc750_code_base.a86`, `rc750_reset_stub_base.a86`,
`rc750_reset_vector_base.a86`; dækker kontinuert 0000h-7FFFh) -- samme
mønster som `bootrom.a86` for RC759. INCLUDE er tekstuel, så output er
uændret; begge versioner verificeret byte-eksakte.

**Fælles tegntabel (2026-12-18):** `rc750_font_table.a86` (ROM 007Fh-0426h,
936 B) er byte-identisk på samme offset i begge PROM [V] og INCLUDEs af
`rc750_data_base.a86` (linjerne er splittet ved `[0078h]`/`[0427h]`).
Indhold: 55 glyph-poster `[tegnkode][16 rækkebytes]` + `00h`-terminator --
klassisk 7-pixels-bred design, anderledes end RC759's DK710/DK914 (0 af 47
fælles tegnkoder matcher [V]). Begge versioner verificeret byte-eksakte
på ny efter udtrækningen. Bootstrapget oprindeligt fra den porterede ASM86-kilde
fra RC750-RE-kæden (`disassemble_bootrom.py --auto-label` -> `asm86_port.py`;
kilderne `rc750v60.asm` / `rc759boo-v43.asm` lå i `scratch/tmp/`,
regenererbare fra PROM') via `port_rc750_to_uasm.py` (regler R1-R13); det
filter er taget af drift og filen fjernet (git-history).

### Regel-counts (porterens egen output)

| Regel | v6.0 | v4.3 | Note |
|---|---|---|---|
| R1 segdecl droppet | 4 | 4 | DSEG/CSEG |
| R2 END droppet | 1 | 1 | |
| R3 JMPS->JMP SHORT | 125 | 125 | |
| R4 .addr->[addr] | 1002 | 889 | |
| R5 JMPF->JMP | 4 | 3 | |
| R6 LOCK MOV->native | 4 | 4 | kræver lokalt uasm-patch (AP_LOCK), se R13 |
| R8 JMP->NEAR PTR | 132 | 108 | |
| R9 WORD PTR tvunget | 33 (+4 log-mem) | 29 (+4 log-mem) | |
| R10 CS:[reg]->mnemonic | 6 | 6 | ZERO_DISP-anke (R13-mekanisme), se R13 |
| R11 0FFh-padding->DUP | 1 (5809 B) | 1 (7387 B) | uasm MASM-DUP, verificeret v2.60 |
| R12 PUSHA/POPA/XLAT->mnemonic | 59 (24+31+4) | 44 (18+22+4) | native 80186 i `uasm -1` |

R1-R10 (dialekt) dækkede RC750 **fuldstændigt** — ingen nye *dialekt*-regler
krævedes; v4.3 og v6.0 er to uafhængige rekonstruktioner (ikke én delt kilde),
og porteren klarede begge uden dialekt-udvidelser. R11 (2026-12-18) er ikke en
dialekt-regel men en kompaktering: den ubrugte PROM-plads var tusindvis af
identiske `DB 0FFh`-linjer (v6.0: 5809, v4.3: 7387), som uasm's MASM-DUP
(`DB n DUP(0FFh)`, verificeret v2.60) samler til én linje hver. ORG-huller
fyldes med 00h ikke FFh, så padding skal være eksplicit — men kompakt.
Byte-eksaktheden er uændret: begge PROMs genverificeret efter kompakteringen.
R12 (2026-12-18) genopretter derimod læsbarhed: de ~100 PUSHA/POPA/XLAT
DB-fald (ASM86 (8086) kendte dem ikke; disassembleren skrev dem som
enkelt-byte `DB`-linjer med `'; PUSHA:'`-lignende annotering) skrives nu som
native 80186-mnemoniker — `uasm -1` koder dem til de samme bytes (60/61/D7,
maalt med probe). Kun standalone-linjer hvor bytten matcher
mnemonic-annoteringen konverteres (uenighed = hard fejl), og byteliste-
annoteringen `'; [Fxxxx: bb]'` bevares. Begge PROMs forbliver byte-eksakte.
R13 (2026-12-18) opfylder brugskravet "DB-linjer der svarer til kode skal
være rigtig assembler" (data-DB'er forbliver): de sidste 10 kode-DB-linjer
pr. version (6 `CS:[reg]` + 4 `LOCK MOV`) bliver rigtige mnemoniker. To
mekanismer: (a) **lokalt uasm-patch** -- AP_LOCK på MOVs mem-former
(0x8A/0x88 i `H/instruct.h`, spejler XCHG's mem-former og ari()-macroen);
uden patchet afviser uasm `LOCK MOV` med A2028. Patchen er dokumenteret i
`../../rc75x-ccpm/tools/uasm/UPSTREAM.md` ("Lokale patches") -- husk rebuild
(`make -f Makefile-Linux-Clang-64.mak`) når uasm-træet opdateres.
(b) **ZERO_DISP-anke** -- en `LABEL WORD`-linje (værdi 0, udgiver ingen
bytes) indsættes af porteren efter første `ORG 00000h`; de 6 bare
`CS:[reg]`-linjer omskrives til `CS:[reg+ZERO_DISP]`, hvilket giver mod=10
+ disp16=0000 -- præcis PROM-byteformen (CS:-disp16-quirken tvinges altså
med syntaks efter alt). Eneste tilbageværende kode-DB'er: EA-fjernhoppet
@7FE5 (1 linje/pr. version) -- uasm kan ikke udtrykke direkte fjern-hop
til en numerisk segment (A2251 NEEDLABEL afviser tal-immediate; colon_op
kræver reelt SEGMENT/GROUP-symbol som override; uasm har ingen
SEGMENT...AT). Begge PROMs forbliver byte-eksakte (genverificeret efter
R13).

### Ny dialektviden (RC750-specifik, målt med prober)

- **LOCK MOV afvises af uasm uden patch** (Error A2028 "Instruction prefix
  not allowed") — alle fire former (`AL,[BX]`, `AH,00001h[BX]`, `[BX],AL`,
  `[BX],AH`). R13 løser det med et lokalt uasm-patch (AP_LOCK på MOVs
  mem-former) -> native mnemoniker. **LOCK XCHG derimod
  er native** (`LOCK XCHG ES:BYTE PTR [BX],AL` -> `F0 26 86 07`, matcher
  PROM; 9 forekomster i hver version).
- **CS: + moffs/direkte adresse er native-korrekt i uasm** (i modsætning til
  den bare `[reg]`-form): `MOV AX, CS:WORD PTR [00000h]` -> `2E A1 00 00`,
  `MOV BX, CS:WORD PTR [00002h]` -> `2E 8B 1E 02 00`,
  `MOV DS/ES, CS:WORD PTR [...]` -> `2E 8E ...`,
  `IDIV/MUL/DIV CS:WORD PTR ...` -> `2E F7 ...`,
  `JMP CS:DWORD PTR [04C52h]` -> `2E FF 2E 52 4C` — alle matcher PROM.
  Kun de 6 bare `CS:<size> PTR [reg]`-linjer folder +0; R13 tvinger
  PROM-formen med en ZERO_DISP-anke (`CS:[reg+ZERO_DISP]` -> mod=10 +
  disp16=0000) og genopretter dermed mnemonikken.
- **uasm's `-Fo`-syntax er streng:** `-Fo<fil>` virker; et bart `-F` giver
  warning A4109 og falder tilbage til default-navn. Build-kommandoen i
  `build_and_verify_rc750.py` bruger `-Fo<ud>`.

### Prisvurdering (bagkendskab)

Porter-skelettet blev genbragt direkte; prisen lå i dialekt-kortlægning
(probes for LOCK MOV, CS:-moffs, base-encodning), ikke i infrastrukturen.
DB-fallback-mønstret (R6/R10) var det eneste værktøj der skulle
generaliseres (lån bytes af kildekomentaren i stedet for hardcoded tabel) --
og R13 udraderede det igen for kode-linjer: et lokalt uasm-patch (LOCK MOV)
og en ZERO_DISP-anke (CS:[reg]) gjorde begge DB-fald til rigtige
mnemoniker. DB-fald fürer nu kun der, hvor assembleren reelt ikke kan
udtrykke PROM-encodningen (EA-fjernhop @7FE5).

## Læringspointer

1. **Prober før portering.** Kortlæg dialekten med små ASM86-kørsler, før
   encoderen røres (jf. også
   `../../memory/feedback_two_error_spaces_and_measured_proxies.md`: den
   assembler, der skal generere produktet, er dommeren; en uafhængig
   dekoder er et modtilbud til at falsificere teser).
2. **DB-fallback-mønstret -- og dets grænser.** Når to assemblere ueniges om
   encodning, og det ikke kan tvinges med syntaks, emitteres de verificerede
   bytes som DB med mnemonikken bevaret i kommentaren. Oraklet beviser stadig
   byte-eksakthed. R13's lektion: undersøg om uenigheden kan bringes ned --
   et lokalt assembler-patch (LOCK MOV/AP_LOCK) eller en nul-displacement-
   anke (ZERO_DISP) kan gøre DB-faldet overflødigt; DB-fald er kun
   berettiget når værktøjet reelt mangler udtryk (EA-fjernhop).
3. **ENOENT, der overlever retries, er en logik-bug — ikke en miljø-bug
   (2026-12-17).** Buildet fejlede "master-fil ikke fundet" og blev først
   diagnosticeret som iCloud-provider-race — en realistisk mistanke, for
   en ægte eviction-hændelse havde fundet sted samme dag. En 30 s
   retry-løkke hjalp ikke; byte-sammenligning af filnavnet på disk med
   scriptets konstant afslørede sandheden: `bootrom_uasm.asm` vs
   `bootprom_uasm.asm` — et ekstra "p". Tidligere byggesucces havde
   maskeret mismatchet, fordi en fil med det gamle navn (kodnings-identisk
   indhold; master-hovedet er rene kommentarer) endnu lå på disk, da
   successerne kørte. Lektion: når en miljø-forklaring + retry ikke flytter
   metrikken, falsificér den egen logik først (progress-receipt-reglen).
4. **iCloud-eviction er ægte, men sekundær.** Filer under `~/z80` kan være
   midlertidigt utilgængelige (observeret 2026-12-17). Indbygget
   modforanstaltning: buildet har en kort retry som forsikring. (Master-
   filen genopbyggedes tidligere deterministisk fra porterens MASTER-
   templatet; den er nu kanonisk kilde og genopbygges ikke.)

## Filer

- `build_and_verify.py` — uasm-byg + byte-eksakt oracle, v2.1.
- `bootrom.a86` — kanonisk master (redigeres direkte).
- `*.a86` — 6 kanoniske moduler; den primære kilde (redigeres direkte).
- `port_from_asm86.py` — **fjernet** (bootstrap ASM86 -> uasm, regler
  R1-R11; taget af drift 2026-12-18 — se git-history).
- `probe*.asm` — probe-evidens-kæden 7-10.
- `port_rc750_to_uasm.py` — **fjernet** (RC750-bootstrap ASM86 -> uasm,
  regler R1-R13; R11 samler ren 0FFh-padding til én DUP-linje; R12 skriver
  PUSHA/POPA/XLAT-DB-fald som native 80186-mnemoniker; R13 erstatter R6/R10
  DB-fald med rigtige mnemoniker via lokalt uasm-patch (AP_LOCK) +
  ZERO_DISP-anke -- krævede patchet uasm-binær, se
  `../../rc75x-ccpm/tools/uasm/UPSTREAM.md`; taget af drift 2026-12-18 --
  se git-history).
- `build_and_verify_rc750.py` — uasm-byg + byte-eksakt oracle for v4.3 + v6.0.
- `rc750v60.a86` / `rc750v43.a86` — kanoniske RC750-hovedfiler
  (redigeres direkte; INCLUDE'er de fire fælles basismoduler direkte;
  oprindeligt bootstrapget fra den porterede ASM86-kilde via
  `port_rc750_to_uasm.py`, se git-history).
- `rc750_{code,data,reset_stub,reset_vector}_base.a86` — **kanonisk
  håndredigeret kilde** for RC750 v4.3+v6.0 med `IF RC750_V60`/ELSE/ENDIF-
  regioner per afvigelse (INCLUDEt direkte af `rc750v43.a86` /
  `rc750v60.a86`). Engangs-bootstrappet af `../archive/gen_rc750_base.py`
  (de gamle tynde `rc750v43_*.a86`/`rc750v60_*.a86`-wrappers er fjernet).
  `rc750_code_base.a86` har nu **124 navngivne labels** (**91,7 %**
  CALL-dækning: 656/715 kald) og kun **50** `IF RC750_V60`-regioner;
  `rc750_data_base.a86` har **29 navngivne data-labels** og læsbare
  ASCII-strenge. Begge orakler byte-eksakte (v4.3 731d2f46, v6.0 32d220c0).
- `rc750_ram_vars.a86` — typede `DB ?`/`DW ?`-RAM-variabler i 3
  `AT`-segmenter (`RAMSEG` @`0000h`, `LANWORK` @`3A00h`, `DISKWORK`
  @`3A00h`; 26 variabler i alt, udgiver 0 byte til `-bin`).
  `V60_*_DELTA`-forskydningerne er samlet heroppe; hovedfilerne sætter
  `ASSUME CS:PROMSEG, DS:RAMSEG`, mens `code_base` skifter lokalt til
  `LANWORK`/`DISKWORK` via `ASSUME DS:...`.
- `rc750_font_table.a86` — fælles tegntabel v4.3/v6.0 (ROM 007Fh-0426h,
  936 B, byte-identisk i begge PROM; INCLUDEt af `rc750_data_base.a86`).
- `../archive/asm86/` — pensionerede ASM86-kilder (`uasm/` er nu eneste
  vedligeholdte byggesti for alle tre boot-PROMs).
- `build/*.bin` — build-output, **ikke** committet.