# RC750/RC759-PROM'ens oprindelige assembler — research 2026-12-18

**Spørgsmål (bruger):** PROM'erne indeholder 80186-instruktioner (PUSHA/POPA), men
RASM-86 v1.2 / ASM-86 v1.1 er rene 8086-assemblere (ERROR NO: 1 på PUSHA). Hvilken
assembler kan den oprindelige programmør (Regnecentralen, ~1984-87) have brugt?

## Konklusion

**[#1] RASM-86 (DRI)** — to under-hypoteser som PROM-byte alenen ikke kan skelne
(`db 060h` og `pusha` giver identiske bytes):

1. **186-dygtig RASM-86 (1.3/1.4/1.4a, ~1986-87) med `$186`-switch** — hvis PROM'en er fra 1986+.
2. **RASM-86 v1.2 / ASM-86 v1.1 + eksplicitte `db 060h`/`db 061h`** — projekts egen
   XIOS-workflow gør præcis det (ASSEMBLER_COMPATIBILITY.md §5.I). Mappingen
   BDOS=RASM86 / de 5 øvrige moduler=ASM86 er projektdokumenteret
   (RC_CUSTOMIZATIONS.md §1 + build_dri.sh) og strukturel: LINK86 accepterer kun
   RASM-86-.OBJ (målt 2026-12-01). Men versionsetiketterne "v1.2"/"v1.1" har ingen
   RC-kilde — de stammer fra projekts binærkopier (bannerstrengs: "RASM-86 ...
   Version 1.2"; "CP/M 8086 ASSEMBLER VER 1.1") + DRI's 1985-kit-.OBJ-banners
   ("RASM-86 1.2 10/31/83"). SW1400-disk (feb-1987) lister ASM86.CMD, ikke
   RASM86.CMD (distribution_sw1400.md:125); PROM-byggetoolt er ikke dokumenteret
   af nogen kilde — kernel-modulværktøjet er ikke bevis herfor.

**Opdatering 2026-12-18 (CS:-quirk):** de 5 CS:-linjer med 5-byte-form (disp16=0000)
er kortlagt som **ASM86 v1.1's kendetegn** — RASM-86 v1.4a kan ikke gengive dem fra
nogen syntaks (folder +0 -> 3 byte; direkte probe). RASM-86 v1.4a bygger ALLIGEJEN
hele PROM'en byte-eksakt under emu2 (32768/32768) når de 5 linjer + 25 PUSHA/POPA
patches deterministisk. Se sektionen "RASM-86 v1.4a (PC-DOS) under emu2 ..." nedenfor.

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

## RASM-86 v1.4a (PC-DOS) under emu2: byte-eksakt build + CS:-quirk [2026-12-18]

**[#2] Byte-eksakt build nået.** RASM-86 v1.4a (PC-DOS EXE, Nov-1988 Concurrent DOS
Programmer's Toolkit) kørt under emu2 med `$186`-switch bygger alle 6 moduler
**byte-eksakt: 32768/32768, 0 differenser, alle moduler err=0**. Værktøjer committet
til `tasks/rc759-bootprom/tools/`: `run14.py` (emu2-runner), `rasm14_build.py` (builder +
LST-parser + PROM-sammenligning), `gen_rasm14_patched_code.py` (deterministisk patcher).
RASM86.EXE v1.4a er ikke committet (kommciel binary; peg `RASM14_EXE`/`RASM14_BUILD`).

**[#3] PUSHA/POPA uden DB — ja, via `$186`.** De 25 PUSHA/POPA-linjer kan skrives som rigtige
mnemoniker (RASM-86 v1.4a `$186` encoder `PUSHA`->0x60, `POPA`->0x61). Dette løser
brugerens "måske endda uden db-istedet-for-kode"-ønske for præcis disse 25 linjer.

**[#4] Men 5 CS:-linjer KRÆVER stadig DB — ASM86 v1.1's CS:-quirk [V, direkte probe].**
ASM86 v1.1 har en **CS:-specifik quirk**: en CS:-segmentoverride + base/index-memory-
operand encodes altid med disp16=0000 (5 byte), f.eks. `MOV DX, CS:WORD PTR [BX]` ->
`2E 8B 97 00 00` (5B). Direkte probe (scratch/tmp/asm-research/csprobe.a86 + .lst):
`CS:WORD PTR [BX]`->`2E8B970000`; `CS:BYTE PTR [BX+SI]`->`2E8AB00000`;
`CALL CS:WORD PTR [DI]`->`2EFF950000`; kontroller `ES:WORD PTR [BX]`->`268B07` (3B, kort)
og `DS:WORD PTR [BP]`->`3E8B4600` (disp8=0, standard). **RASM-86 v1.4a kan ikke gengive
den 5-byte-form fra nogen syntaks**: `[BX+0000h]`/`[BX+SI+0000h]`/`[DI+0000h]`/`[BX+0]`
-> ERROR 8 ILLEGAL INSTRUCTION OPERANDS; `00000h[BX]` accepteres (0 errors) men +0 foldes
-> `2E8B17` (3B). PSYN2/PSYN3-probes. Kun base/index-CS:-former er quirk; direkte adresse
`CS:WORD PTR .00000h` (code.asm linje 843) encodes korrekt af RASM-86 (5B, ingen fold).
De 5 quirk-linjer (code.asm 1507, 2250, 2890, 5243, 5920) skal derfor være eksplicitte
`DB 02Eh, <op>, <modrm>, 000h, 000h`.

**[#5] CS:-quirket er et fingerprint — vægt i toolchain-identifikationen [G].** PROM'en
viser quirket (5 CS:-linjer med disp16=0000). ASM86 v1.1 producerer det naturligt;
RASM-86 v1.4a kan ikke. To konsistente historier: (a) **ASM86 v1.1** — CS:-linjer er
naturlige, PUSHA/POPA er eksplicitte `db 060h/061h` (ASM86 kender dem ikke; matcher
projekts XIOS-workflow, ASSEMBLER_COMPATIBILITY.md §5.I); (b) **RASM-86 1.3+ med $186** —
PUSHA/POPA er mnemoniker, men de 5 CS:-linjer er eksplicitte DB (uvanligt). Quirket er
ikke conclusivt (begge mulige), men det er den stærkeste diskriminator hidtil: det taler
for ASM86 v1.1 (eller identisk adfærd) forCS:-linjerne.

**[#6] LST er oraklet, ikke OBJ [V].** RASM-86's LST har et 6-byte hex-felt pr. linje;
overskydende byte falder på **continuation-linjer** (præcis 6 melomrum + hex, ingen
adresse). Parseren skal følge continuation-linjer (rasm14_build.py `LST_CONT_RE`), ellers
"mangler"-huller. OBJ er non-linear (relokérbar) og blev opgivet som oracle; LST
(absolute adresser) er det pålidelige oracle.

**[#7] RASM-86-byg detaljer [V].** Kilder skal være CRLF (RASM-86 kraver CR); v1.4a
sletter .OBJ ved error; `$186` aktiverer PUSHA/POPA (ERROR NO 28 uden switch: "ATTEMPT
TO USE 186/286 INSTRUCTIONS WITHOUT SWITCH"); `CSEG/DSEG` med adresseargument skal
fjernes (RASM-86 fortolker første arg som align-type; ORGasher holder adressen).
Syntaks-kompatibilitet: både ASM86 v1.1 og RASM-86 v1.4a afviser `[reg+disp]` og
accepterer `disp[reg]` (samme dialekt-familie).

**[#8] UTF-8/latin-1 fantom-linjer [V].** Kilderne læses som latin-1 (byte-round-trip),
men fontdata.asm er UTF-8 (dansk Å/Ø). `Å` = 0xC3 0x85; latin-1-læsning giver `Ã` +
`\x85`, og Python's `str.splitlines()` behandler 0x85 (NEL) som linje-grænse -> 5
fantomlinjer uden ledende `;` -> 5 fake ERRORs ("ILLEGAL FIRST ITEM"). Fix: split kun på
ægte CR/LF (`rasm14_build.py`/`gen_rasm14_patched_code.py` `_lines`/split), ikke
splitlines(). Image forblev byte-eksakt alligevel (fragmenter var kommentar-haler), men
err=5 -> err=0 efter fix.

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
- **ASM-86 har intet 186-flag [V 2026-12-18]:** (a) v1.1 afviser `PUSHA`/`POPA`
  med ERROR NO: 1 (målt 2026-12-01 under emu2 — reference_asm86_emu2_dialect.md,
  "reelt umulige"-listen); (b) binæren indeholder ingen 186/PUSHA/POPA-strenge —
  samme fravær som RASM-86 v1.2 (som definitv ikke har 186-støtte), til forskel
  fra 1.4a som har mnemonikerne + "ATTEMPT TO USE 186/286 INSTRUCTIONS WITHOUT
  SWITCH"-strengen; en flag kan ikke aktivere instruktioner som ikke findes i
  binæren; (c) ASM-86-manualen (Concurrent CP/M-86 Programmers Utilities, mar-1983)
  nul nævninger af 186; (d) nov-1986-guiden (1065-043-001) dækker kun RASM-86 —
  ASM-86 er ikke engang i varemærkelisten. Ingen dokumentation påviser en
  186-dygtig ASM-86 nogensinde [G for fraværet]. `$186`-switchen hører til
  RASM-86 1.3+/1.4a alene.
- **ASM86 v1.1's parametersæt er udtømmende testet [V 2026-12-18]:**
  manualens Table 1-1 (mar-1983) er den hele CLI: `$I` (kilde-device), `$A`
  (hex-output), `$H` (list), `$P`/`$S` (symbol/list-routing), `$F[I|D]`
  (Intel vs DR-hex) — kun I/O-routing og hex-format, ingen instruction-set-
  switch. Emu2-målinger med RC-bygget (sw1400r3.1-d4/asm86.cmd): `$Q` ->
  PARAMETER ERROR (parseren er strik), `$FI` -> Intel-hex (`:020000009090DE`),
  `$FD` -> DR-hex (= default), `$HZ`/`$PZ` -> undertrykker output-filer, og
  **`$186` -> PARAMETER ERROR**. PUSHA/POPA giver ERROR NO: 1 uanset parameter
  (baseline, `$FD`, `$FI`). emu2-quirk: `$`-parameter skal være selvstændigt
  token (mellemrum før `$`), ellers ignoreres den (konkateneret "FIL$PZ" gav
  hverken effekt eller fejl). Konklusion: ingen flagkanal kan aktivere 186-
  instruktioner i ASM86 v1.1 — mnemonikerne findes slet ikke i binæren.
- **RC-diskens tre ASM86 v1.1-byg er kartlagt [V 2026-12-18]:**
  sw1400r3.1-d4/rr3.1/rr3.1a/sw1400-tools/sw1400-v2.3(del) = md5 83719fab
  (dato 01/25/82 XZYP); sw1400-v1.2 = ee3e0d17 (10/01/81 XZYP); dri/tools =
  67fdf17b (01/25/82 XZYP). ~25% af bytesene differer mellem byg, men strenge
  forskel kun i dato/garbage — alle tre: nul 186/286/PUSHA/POPA-strenge.
  RC's rasm86.cmd (v1.2 YNCP/M) har AUTO8087/HARD8087 (8087-mekanisme) men
  heller ingen 186-strenge.
- **DR Assem Plus = nov-1983 8087-pakke, ikke nyere assembler [V 2026-12-18]:**
  `scratch/tmp/asm-research/dr_assem_plus/.../DRASM86.IMD` indeholder samme
  RASM-86 v1.2 (YNCP/M-banner) + 8087DEF.A86 ("file for the names of the 8087
  opcodes" — 8087-specifik navneliste, ikke generisk opcode-definition) +
  dokumentation med eneste nye switch `$NC` (konverter ikke bogstaver til
  store) + 8087REQUIRED/8087CONDITIONAL. Dateret november 1983, serial
  3152-0000-000010.
- **ASM86 v1.1 har Code-macro-facilitet (manual §5) [V dok]:** det er teknisk
  muligt at definere PUSHA som code-macro — men den kan kun udvide til DB
  (0x60-byte), altså stadig "DB i forklædning" med PROM-identiske bytes; ingen
  reel gevinst i forhold til de nuværende DB-linjer. Den rigtige mnemonik-
  løsning forbliver RASM-86 v1.4a + `$186`.
- **MACRO-86/OASM/Xicom:** ikke undersøgt; MACRO-86 er ældre end 80186.

## Nyere versioner: web-undersøgelse + smoke-test [2026-12-18]

- **RASM-86 1.4 CP/M-86 (YNCP/M, 04-Feb-87) [V lokal + empirisk]:**
  `cpm86-crossdev/src/drtools/rasm86.cmd` (47488 B, md5 49571b00...). Kører under
  emu2 (CP/M-86 .CMD auto-detekteret). `$186` -> PUSHA/POPA assembleres med 0
  errors; OBJ indeholder `90 60 61 90` (PUSHA=0x60, POPA=0x61) [V]. Uden `$186`
  -> ERROR NO: 28 ×2 ("ATTEMPT TO USE 186/286 INSTRUCTIONS WITHOUT SWITCH") —
  samme gating som 1.4a [V]. **Forbehold: LST tom som default (kun header,
  128 B)** — afviger fra 1.4a PC-DOS hvor LST er pipeline-oraklet; skift af
  pipeline til 1.4 ville kræve afklaring af listing-problemet. Den committede
  1.4a-pipeline forbliver primær.
- **ASM-86 1.1N2 [V lokal + empirisk]:** `cpm86-crossdev/src/drtools/asm86.cmd`
  (27008 B, md5 ac99d695...). Banner "CP/M-86 / CCP/M-86 8086 ASSEMBLER VER
  1.1N2", null 186-strenge — kan aldrig bygge PROM'en indfødt. **Men har SAMME
  CS:-quirk som v1.1 [V empirisk]:** csprobe-h86 = `2E8B970000 / 2E8AB00000 /
  2EFF950000 / 268B07 / 3E8B4600` — eksakt v1.1-mønster. Forensisk: CS:-quirk-
 fingeraftrykket identificerer "ASM86 v1.1-familien" (1.1 eller 1.1N2) — det
 kan ikke skelne dem ad. RC-disketten har 1.1 (ikke 1.1N2), og PROM'en blev bygget på
  RC-hardware -> 1.1 forbliver foretrukken kandidat.
- **Intet nyere end RASM-86 1.4a (PC-DOS, 12-Mar-1987) findes noget sted [V
  fravær]:** bitsavers DigitalResearch-crawl, archive.org, Concurrent DOS 386
  v3.01 (1989) 8-disk-set (nul assembler-træffere), GitHub-kodesøgning. Ingen
  RASM-86 1.3/1.5/2.x, ingen ASM-86 2.x.
- **Intel "8086/87/88/186 MACRO ASSEMBLER V2.1" (4-Jun-86) [V strenge]:**
  `cpm86-crossdev/src/share/intel/asm86.exe` — native PUSHA/POPA/BOUND/ENTER/
  LEAVE/ONLY186/MOD186-strenge; non-DRI 186-dygtigt alternativ (repo-README
  fejlmærker det "Intel ASM-86 3.2"). Ikke testet under emu2.
- **YNCP/M-branding-linje [V strenge / G betydning]:** RC-disk-builds (1.1, 1.2)
  og 1.4en i cpm86-crossdev bærer alle YNCP/M-bannerer — konsistent
  distributions-linje.
- Provenance: cpm86-crossdev-binærerne spores til DRI "Unofficial CP/M Web Site"
  community-release (2022 Scott Chapman/Bryan Sparks-emailre vedr. DRI-release-
  brev); bitsavers = historisk bevaring, ingen åben licens hævdet.

## *DEF.A86-hypotesen (bruger 2026-12-18): kan ASM86 have lært 186 via en def-fil? NEJ [V dok+empiri]

Brugers idé: måske byggede PROM'en med ASM86 + en `*DEF.A86` som 8087DEF.A86.
Undersøgelse:
- **8087DEF.A86 er en RASM-86 v1.2-mekanisme** (Assem Plus README, nov-1983:
  "RASM-86 now supports 8087 opcodes, if you include file 8087DEF" — "file for
  the names of the 8087 opcodes"). Allerede i 1.4a-tiden (nov-86-guide) er
  8087 = HARD8087/AUTO8087-direktiver (§3.9) og 186 = `$186`-switch — indbygget,
  ingen def-fil. Assem Plus-IMD's binær indeholder 8087-kodningstabel
  (D8/DC/DE/D9-præfikser + FADD/FCOM64/FIST32-navne + AUTO8087) — v1.2-periodens
  8087-maskineri var kodningsbaseret, men det er RASM-86+8087, en anden kombination.
- **ASM86 v1.1's direktivliste er lukket** (mar-83-manual kap. 3: CSEG/DSEG/
  SSEG/ESEG, ORG, IF/ENDIF, INCLUDE, END, EQU, DB/DW/DD, RS/RB/RW, TITLE,
  PAGESIZE, PAGEWIDTH, EJECT, SIMFORM + code-makroer §5). **Ingen
  opcode-definitions-direktiv.** Fejlkoder bekræfter fast 8086-vokabular:
  "UNDEFINED INSTRUCTION", "ILLEGAL PSEUDO INSTRUCTION", "MISSING PSEUDO
  INSTRUCTION". Parameter-vokabaret er også lukket ($I/$A/$H/$P/$F; alt andet ->
  PARAMETER ERROR, empirisk verificeret med $Q og $186).
- **Konklusion:** INCLUDE (både ASM86 §3.5 og RASM-86 §3.10.1) indlæser kun
  kildetekst. En "186DEF.A86" til ASM86 kunne derfor kun definere PUSHA som
  code-macro over `DB 060h` — byte-identisk med dagens DB-linjer. Hypotesen er
  ikke-falsificérbar fra PROM-byte alene og reproduktions-irrelevant. For
  RASM-86-grenen dækker `$186` (1.3+) allerede 186 native — og CS:-quirken
  udelukker RASM-86 for quirk-modulet.
- **Forbehold (allerede i #1-hypotesen):** quirk-byteerne kunne også være
  håndlavede DB-linjer (præcis hvad vores RASM-86-pipeline gør); PROM-byte
  alene kan ikke bevise "naturlig kilde + ASM86" modsat "håndkodet DB".
  Fingeraftrykket er en sandsynligheds-inferens, ikke et bevis.

## [G] Uafklaret

Præcis version/dato for første 186-dygtige RASM-86; **1.4a's encodings NU PROBED
2026-12-18** (byte-eksakt build nået; PUSHA/POPA=0x60/0x61 via `$186`; men CS:-quirk
ikke gengivbar — se sektionen "RASM-86 v1.4a ... " ovenfor); om RC rent faktisk
anskaffede 1.3+;
hvilken assembler der byggede selve PROM'en (kernel-modulværktøjet er ikke
dokumentation herfor); provenance af dri/tools/-binærfilerne (RC-kopier eller
bitsavers-originaler — ikke journalført); PROM-datering (ROD398/ROD399/ROE114/
ROE115 ikke-audkodet); MASM/TASM/NASM/gas d-bits (ubekræftede rækker i tabellen).

**Materiale:** scratch/tmp/asm-research/ (guides, toolkit, A86-arkiver, probe-scripts) —
session-artefakter, ikke committet.