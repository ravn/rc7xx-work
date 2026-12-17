# bootrom_uasm — RC759 v2.1 boot-PROM porteret til uasm

**Verdict (2026-12-17): BYTE-EKSAK MATCH.** uasm v2.60 genskaber den originale
PROM — 32768 byte, CRC32 `3a777d56` — byte for byte fra den porterede kilde.

Reproduktion (to kommandoer):

```sh
cd tasks/rc759-bootprom/uasm
python3 port_from_asm86.py     # ASM86-kilde -> uasm-moduler (regler R1-R10)
python3 build_and_verify.py    # uasm-byg + byte-sammenligning mod PROM
```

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
../{display_init,fontdata,tables,code,reset_stub,reset_vector}.asm  (ASM86 v1.1-dialekt)
   |   port_from_asm86.py   regler R1-R10; deterministisk; master
   |                        genopbygges fra indlejret MASTER-templatet
   v
bootrom_uasm.asm + 6 x *_uasm.asm       (genererede; committet som proveniens)
   |   build_and_verify.py:
   |     uasm -q -1 -bin -Fo build/bootrom_uasm.bin bootrom_uasm.asm
   |     (cwd = uasm/; master refereres med bart navn)
   v
build/bootrom_uasm.bin  --byte-sammenligning + CRC32-->
../roms/RC759-ROM-v1-2.1_ROA956-ROA955.rom
```

- uasm-binær: `../../rc75x-ccpm/tools/uasm/ClangUnixR/uasm` (delt med
  rc75x-ccpm-arbejdet).
- `-1` = 80186-tilstand — krævet (code.asm bruger PUSHA/POPA/LOCK).
- `-bin` = flad binær fra laveste til højeste udlagte offset; tomme huller
  fyldes med 00. Modulerne dækker 0000h-7FFFh kontinuert, så outputtet
  skal være præcis 32768 byte.

## Modul-layout

| Modul | ORG | Størrelse | Indhold |
|---|---|---|---|
| display_init_uasm.asm | 00000h | 158 B | ROM-signatur, i82730-blokke |
| fontdata_uasm.asm | 0009Eh | 8388 B | 50/60 Hz skærmsfonte |
| tables_uasm.asm | 02162h | 5854 B | Tabeller, strenge, IVT-prototype |
| code_uasm.asm | 03840h | 18248 B | Primaer kode (FB84:0000h-) |
| reset_stub_uasm.asm | 07F88h | 104 B | 80186 reset-entry (FFF8:0008h) |
| reset_vector_uasm.asm | 07FF0h | 16 B | CPU-reset + 82730 SCP |

## Dialekt-forskelle ASM86 -> uasm (regler R1-R10)

Antallene stammer fra porterens egen output for v2.1 (2026-12-17). Fuld
regeltekst ligger i `port_from_asm86.py`-docstringen — den er autoritativ.

| Regel | Transformation | Antal | Hvorfor |
|---|---|---|---|
| R1 | DSEG/CSEG-deklarationer droppes | 6 | uasm kender ikke ASM86-segmenter; ét SEGMENT-blok + ORG |
| R2 | Module-ENDs droppes | 7 | master-filen har det ene END |
| R3 | `JMPS lbl` -> `JMP SHORT lbl` | 98 | ASM86's kort-hop = EB xx; uasm kræver SHORT |
| R4 | `.NNNNh` -> `[NNNNh]` (kodedel) | 663 | ASM86's prikkede direkte adresse -> brakket memoform |
| R5 | `JMPF ...` -> `JMP ...` | 3 | uasm kender ikke JMPF; `JMP DWORD PTR [mem]` giver samme FF /5 |
| R6 | `LOCK MOV ...` -> `DB <bytes>` | 8 | uasm afviser LOCK MOV (A2028); bytes lånes af kildekomentaren |
| R7 | Alt andet uændret | - | ORG, EQU, DB/DW, strenge, overrides, LOCK XCHG, PUSHA/POPA, RETN/RETF |
| R8 | `JMP lbl` -> `JMP NEAR PTR lbl` | 98 | uasm ville optimere til kort EB xx; PROM'en har near E9 xx xx |
| R9 | `WORD PTR` tvunget foran immediat | 33 | uasm forkorter, hvor ASM86 ikke gør (set nedenfor) |
| R10 | `CS:[reg]` -> `DB <bytes>` | 5 | CS:-disp16-quirken kan ikke tvinges med syntaks (set nedenfor) |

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
uasm folder ALLE +0-former (literal `[BX]`, `[BX+00000h]`, EQU-symbol,
`(5-5)`-udtryk) og har intet flag, der slår foldingen fra (kun `-zld`, som
vedrører OMF far-call-record). DB er eneste måde at tvinge encodningen -> R10.

**Probe-filer:** `probe7_asm86_negimm.asm`, `probe8_asm86_bounds.asm`,
`probe9_asm86_posbound.asm` (ASM86) og `probe10_uasm_disp0.asm` (uasm) ligger
bevaret i denne mappe. ASM86-prober køres fra `../`:
`python3 tools/asm86_run.py uasm/<probe>.asm --keep --timeout 180`
(ASM86's mem-operander bruger prikket form `.00000h`); probe 10 køres
direkte med uasm. Prober 1-6 (grundlæggende dialekt-kortlægning, WORD
PTR-imm-former) blev kørt inline under sessionen; konklusionerne er
indarbejdet i porterens docstring.

## Omkostningsvurdering for RC750 v4.3/v6.0

- **Proven:** metoden virker ende-til-ende på v2.1. Reglerne er mekaniseret
  i en deterministisk porter; oraklet er to kommandoer.
- **Forventet nyt arbejde:** v4.3/v6.0 er to uafhængige rekonstruktioner
  (ikke én delt kilde — `../../memory/reference_rc750_bootprom_re.md`).
  Deres instruktions-blanding kan afsløre nye dialekt-huller; playbooket
  pr. hul er probe -> regel -> DB-fallback. DB-fallback-mønstret (R6/R10)
  er generelt: lån de verificerede bytes fra kildekomentaren, bevar
  mnemonikken, og oraklet beviser stadig byte-eksakthed.
- **Grov prisvurdering:** porter-skelettet genbruges direkte for former af
  samme størrelse; prisen ligger i ny dialekt-kortlægning (probes), ikke
  i infrastrukturen.

## Læringspointer

1. **Prober før portering.** Kortlæg dialekten med små ASM86-kørsler, før
   encoderen røres (jf. også
   `../../memory/feedback_two_error_spaces_and_measured_proxies.md`: den
   assembler, der skal generere produktet, er dommeren; en uafhængig
   dekoder er et modtilbud til at falsificere teser).
2. **DB-fallback-mønstret.** Når to assemblere ueniges om encodning, og det
   ikke kan tvinges med syntaks, emitteres de verificerede bytes som DB med
   mnemonikken bevaret i kommentaren. Oraklet beviser stadig byte-eksakthed.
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
   modforanstaltning: master-filen genopbygges deterministisk fra porterens
   indlejrede MASTER-templatet, så pipelinen er self-healing; buildet har
   en kort retry som forsikring.

## Filer

- `port_from_asm86.py` — porter (R1-R10 + indlejret MASTER-templatet).
- `build_and_verify.py` — uasm-byg + byte-eksakt oracle.
- `bootrom_uasm.asm` — genereret master (kan regenereres med porteren).
- `*_uasm.asm` — 6 genererede moduler (kan regenereres; committet som
  proveniens, samme princip som `../archive/asm86_port.py`).
- `probe*.asm` — probe-evidens-kæden 7-10.
- `build/bootrom_uasm.bin` — build-output, **ikke** committet.