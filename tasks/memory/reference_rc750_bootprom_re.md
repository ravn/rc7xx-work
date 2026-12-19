---
name: rc750-bootprom-re-state
description: RC750/RC759 boot-PROM byte-exact reconstruction — state, layout facts, tool chain, goal level
type: reference
originDate: 2026-12-17
---

# RC750 boot-PROM reverse engineering — status og værktøjskæde

**Mål (@ravn 2026-12-17):** RC750 v4.3 og v6.0 skal have samme niveau som
RC759 v2.1 = byte-eksakt ASM86-verificeret rekonstruktion (ASM86 v1.1 via
emu2: 0 fejl; genereret .H86 ≡ PROM i alle 32768 byte; 100% eksplicit
dækning; stmt-diff 0/0/0).

**Plan:** `tasks/rc759-bootprom/plan-rc750-byte-exact-2026-12-17.md`
(WP0-WP6). WP1 DONE 2026-12-17 (commit b97f4db). **WP3 DONE 2026-12-18:
v4.3 BYTE-EKSAKT via ASM86** (se WP3-resultat nedenfor). **WP4 DONE:
v6.0 BYTE-EKSAKT via ASM86** (se WP4-resultat nedenfor).

## Layout-fakta [V] (målt fra ROM-byte, 2026-12-17)

- PROM F8000h-FFFFFh (32 KB). Data-segment F800h; reset-stub FFF8:0000
  @ROM `7F80`; reset-vektor FFFF:0000 @ROM `7FF0`.
- **v4.3**: code-basis `1510h`/F951h (segmenttable `00 f8 00 00` @`1510`);
  sidste kode-byte `62A4`, FF-pad `62A5`-`7F7F` (7387 B).
- **v6.0**: code-basis `1610h`/**F961h** (IKKE F951 — segmenttable @`1610`;
  stubbens sluthop @`7FE5` = `EA 04 00 61 F9`; fjernpegertabel @`0507H`
  seg=61F9); FF-pad starter `68CF` (5809 B) -> koden vokser 1578 B.
- Stub+vektor `7F80`-`7FFF`: v4.3 vs v6.0 afviger i **præcis én byte**
  (@`7FE8`, JMPF-segmentets lavbyte F951->F961).
- v6.0 = v4.3 + 5 data-editpunkter (+256 B i data) + feature-kode
  (+512 B netto i `3400`-`5400`) — to uafhængige rekonstruktioner,
  IKKE én delt kilde (extractions-doc §12.12 [V]).
- 80186-familie: PUSHA/POPA @`5D66`/`5D6C` (`60`/`61`), LOCK @`7F9F`
  (`F0 26 86 07` = LOCK;ES-override;XCHG [BX],AL).

## Værktøjskæde (alt i `tasks/rc759-bootprom/`)

- `tools/disassemble_bootrom.py` — NYT profil-drevet generalværktøj
  (JSON-profiler i `profiles/`: rc750-4.3, rc750-6.0, rc759-2.1).
  Selv-dækningssporing (exit 2 på huller/overlaps); deterministisk;
  default-output `scratch/tmp/rc750-wp1/` (ALDRIG /tmp).
- `tools/disassemble_bootrom_v21.py` — den genfundne v2.1-tool bevaret
  verbatim (prøvset 100%; portereren kører rent på dens output).
- `tools/verify_asm_coverage.py` — dæknings-orakel. Overrides:
  `RC759_ASM=<listing>`, `RC759_ROM=<rom-path>`,
  `RC759_SEG_ROM="NAVN=HEXOFF,..."`. Font-.inc-placering springes over
  når RC759_ROM er sat (v2.1-specifik ukendt).
  Kør-eksempel (v4.3):
  `RC759_ASM=... RC759_SEG_ROM="CODE_F951=1510" RC759_ROM=roms/RC750_V4.3-linear_ROD398-ROD399.rom python3 tools/verify_asm_coverage.py`
- `archive/asm86_port.py` — porter (R1-R12); WP3 bygger på den.
- `variants/rc750-4.3-extraction.md` — annoterings-grundvold (inkl.
  addendum 2026-12-17 med de målte stub/layout-fakta).
- ROMmer: `roms/RC750_V4.3-linear_ROD398-ROD399.rom` (crc32 731d2f46),
  `roms/RC750_ROM_v6.0-ROE114-ROE115.rom` (crc32 32d220c0).

## WP1-resultat

Alle tre ROM listede med 32768/32768 dækning, 0 afvigelser, 0 huller
(checkerens `RESULTAT: byte-eksakt for alt dækket indhold`).

## WP2-status (DB-fald rodkaekket, 2026-12-17)

Alle fire enkelt-byte DB-fald er rodkaekket med målte beviser (callers,
targets, prologuer, hexdumps) — se extractions-dokumentets WP2-addendum:
- v4.3 `0DDh` @262Eh = **ikke data** — midtbyte af `CALL 2A0D`; decoderen
  mislyttede fordi den decodet dispatch-tabellen @261E som kode (FF E8 =
  JMPF AX, herefter lone DD). Løst med data_region 0x3B2E-0x3B38.
- v4.3 `064h` @359Ah = **data** (lav byte af DW 100,10,1,0-divisortabel;
  0x64 = FS-præfiks, ugyldig i 8086). Løst med data_region 0x4AAA-0x4AB2.
- v6.0: dispatch-tabel @3C2E (identiske byte), divisortabel @4BE6, og en
  v6.0-only `0FFh` @4C54h = nedre byte af fjern-pointer DW 0000,FFFF
  (`JMPF [CS:4C52]` -> FFFF:0000 = reset-vektor, genstart). Løst med
  data_region 0x6262-0x6266.
- Begge profilerer har nu data_regioner + labels (dispatch_table,
  alloc_list_op, divisor_table, decimal_convert, reset_vector_ptr); 0
  DB-fald, kode genudrettet, checker byte-eksakt, deterministisk.
- Lærdom: en decoder-misalignment over en datatabel kan give (a) et
  decode-forbindelses-fald (v4.3 DD) ELLER (b) en gyldig-men-forkert
  instruktion uden fald (v6.0 LOOP @262E) — kun (a) ses med det blotte
  øje i fallback-tællingen; (b) kræver bevidst tabel-genkendelse.

## WP3-resultat (2026-12-18): v4.3 BYTE-EKSAKT [V]

WP3 er KLAR. v4.3-rekonstruktionen er nu **byte-eksakt** via ASM86-kæden
`disassemble_bootrom.py --auto-label` -> `asm86_port.py` -> `asm86_run.py`
(ASM86 v1.1 via emu2) -> `asm86_h86_verify.py`:

- **.H86 ≡ PROM i alle 32768 byte** (dækket 32768/32768; korrekte
  32768/32768; fejl 0; mangler 0) mod crc32-bekræftet PROM 731d2f46.
- ASM86 **0 fejl**; 100% eksplicit dækning.
- `asm86_stmt_diff.py` **0/0/0** (0 annotationsfejl, 0 ASM86-afvigelser,
  0 ikke-maskinkodet) — ET ANDET uafhængigt (sætnings-niveau) orakel.

Nøgle til byte-eksakthed (dialekt-detaljer + encodnings-lektier i
`reference_rc750_asm86_dialekt.md`):
- **Auto-label alle grenmål** (`--auto-label`) løste de 1629 ERROR 7
  (ASM86 kræver symbolike labels for direkte grenmål; rå hex/EQU -> ENO 7).
- **10 data_regioner** i profilen er encoded-fidelitets-værktøjet: en
  region tvinger DB-byte på en kode-adresse, når ASM86's genkodning af en
  mnemonic afviger fra PROM'et (både længde-og same-length-affivergelser;
  se dialekt-noden). Uden dem afviger ~1800 byte.
- Porterens DB-fluchåge (PUSHA/POPA/XLAT/JMPF/TIMES -> DB) + LDS-fix.

## WP4-resultat: v6.0 BYTE-EKSAKT [V]

WP4 er KLAR. v6.0-rekonstruktionen er nu **byte-eksakt** via samme
ASM86-kæde som v4.3 (`disassemble_bootrom.py --auto-label` ->
`asm86_port.py` -> `asm86_run.py` -> `asm86_h86_verify.py`):

- **.H86 ≡ PROM i alle 32768 byte** (dækket/korrekte 32768/32768; fejl 0;
  mangler 0) mod crc32-bekræftet PROM 32d220c0. Alle 4 segmenter 100%
  (DATA_F800, CODE_F961, RESET_FFF8, RESET_FFFF).
- ASM86 **0 fejl**; 100% eksplicit dækning.
- `asm86_stmt_diff.py` **0/0/0** (8715 sætnings-annoteringer, 20911
  annoterede byte) — ET ANDET uafhængigt (sætnings-niveau) orakel.
- **11 data_regioner** i v6.0-profilen (mod 10 i v4.3).

**Nøgle-lektie — den globale +3-forskydning (global shift):** Førstste
v6.0-kørsel gav 19280 afvigelser. Diagnose-metode (genbrugelig): parse
.H86 til et flad-array, klassificér hver kode-byte som 'A' (flat==rom),
'S' (flat==rom[a+3] = forkasket 3) eller '?'. Resultat: A=7709, S=18954,
?=326, uekkede=3. Én dominerende årsag: **hele kode-segmentet lå 3 byte
for tidligt** — kilden mistede 3 byte. Reset-vektoren overlevede fordi
den er ORG'd til absolut adresse (07F80/07FF0), uafhængigt af kodens
længde; de 3 uekkede byte (0x7F7D-0x7F7F) var netop hullet i kodens slutning.

**Årsag [V]:** et **dødt blok** efter RETN @0x1B9A (28 byte,
[0x1B9B,0x1BB7)) indeholder 4× `ADD [BX+SI+disp],DH` som ASM86 genkoder
kompakt (disp8 / no-disp) = **-3 byte i alt**, hvilket forskubber al
 efterfølgende kode 3 byte tidligt. Løst med data_region **[7067,7095)**
(flat, eksklusiv) som tvinger PROM'ets 28 byte som DB. Blokket ligger på
SAMME IP 0x593 som v4.3's døde blok (v4.3 flat=IP+0x1510, v6.0
flat=IP+0x1610, differens 0x100) — spejlvender v4.3-region [6811,6839).
Labels L1B9F/L1BA1/L1BA5 refereres kun internt (LOOPNZ-fælle-dælkedæ),
så DB-fald er sikkert.

**Metode-regel (genbrugelig):** When a .H86-vs-PROM comparison shows a
large deviation count, FIRST run the A/S/?-histogram to detect a global
shift before hunting individual value deviations. A global shift always
means the source LOST or GAINED bytes somewhere upstream — find the
length-changing re-encode class (compact disp, shortened immediates) that
caused it, and pin it with a DB/data_region. Value deviations
(same-length opcode re-encodes like `00 E0`->`02 C4`) are a separate,
smaller class handled region-by-region.

## uasm-pass (2026-12-18): BYTE-EKSAK for både v4.3/v6.0 [V]

**Beslutning @ravn (2026-12-18):** eksperiment med at portere boot-PROM-
assembly til uasm og "kun bruge uasm fremover" — det er IKKE et krav at
ASM86 kan gen-kode kildeteksten (det var blot det oprindelige mål). PROM'en
(fysisk byte-match, CRC-verificeret) er dommeren.

Resultat: **begge RC750-PROMs er byte-eksakte under uasm** (v4.3 `731d2f46`,
v6.0 `32d220c0`, 32768 byte hver). Samme R1-R10-regler som v2.1-porten
dækkede RC750 fuldstændigt uden udvidelser. Porterfilteret
`port_rc750_to_uasm.py` er siden slettet (git-history); oracle
`build_and_verify_rc750.py`; kilder `rc750v60.a86` / `rc750v43.a86`
er den kanoniske kilde (endelsen `.a86` erstattede `.uasm.asm`
2026-12-18).
Detaljer: `tasks/rc759-bootprom/uasm/README.md`. Dialektviden:
`reference_bootprom_uasm_port.md`.

Konklusion: uasm er en brugbar enkelt-assembler til RC750-boot-PROM'erne —
hvor uasm's naturlige encodning afviger (R6 LOCK MOV / R10 CS:[reg]+0)
tvinges PROM-byte via DB-regioner (senere erstattet af native
mnemoniker/ankre via R12/R13 -- se `reference_bootprom_uasm_port.md`).

## Næste (WP5+)

WP4 (v6.0) er DONE. uasm-pass er DONE (2026-12-18).
**2026-12-19:** @ravn besluttede at pensionere ASM86-stien — `uasm/` er nu
eneste vedligeholdte byggesti for alle tre boot-PROMs, så WP5
(ASM86-parameterisering af `h86_verify`/`stmt_diff`) udgår.
RC750-basismodulerne (`rc750_*_base.a86`) er forfremmet til kanonisk
håndredigeret kilde (de 8 tynde wrappers fjernet; `gen_rc750_base.py` og
de gamle ASM86-kilder arkiveret i `archive/`). Næste oplagte arbejde:
oprydning af `Lxxxx`-labels og reduktion af `IF RC750_V60`-regioner i
basismodulerne.