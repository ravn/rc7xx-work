# Plan: RC750 boot PROM v4.3 + v6.0 op på RC759 v2.1-niveau (byte-eksakt)

Dato: 2026-12-17. Status: PLAN (WP0 delvist udført denne session).
Goal fra @ravn: "det er 4.3 og 6.0 vi skal nå til at have samme niveau som rc759".

## 1. Success-kriterier (v2.1-paritet, pr. ROM)

Det niveau RC759 v2.1 already opfyldt (referens:
`tasks/memory/reference_asm86_emu2_dialect.md`, `reference_rc759_bootprom_re.md`):

1. Kilden assemblerer under **ASM86 v1.1** (emu2, via `tools/asm86_run.py`)
   med **0 fejl** — `NUMBER OF ERRORS` i ASM86-output er autoritativ.
2. Genereret `.H86` er **byte-identisk med PROM i alle 32768 byte**
   (`asm86_h86_verify.py`-logik, parameteriseret pr. ROM).
3. **100% eksplicit dækning**: intet stillads-hul; hvert `DB`-fald er
   begrundet per byte (data fra annotationsgrunden ELLER målt ASM86
   ERROR NO for instruktioner ASM86 ikke magter) — CLAUDE.md hårde regel.
4. **stmt-diff 0/0/0** (`asm86_stmt_diff.py` mod den færdige kilde).
5. Annotationsniveau: labels/kommentarer fra afkodningsgrundet; orakler
   køres på den **færdige** kilde efter hvert fald-fjernelse.

ROM-fakta [V]:
- **v4.3**: crc32 `731d2f46`, sha1 `9f609c6b…`, 32768 B. Code-segmentbase
  `F951h` (fysisk F9510 = filoffset 1510h); datasegment `F800h`; reset-stub
  @7F80; reset-vektor @7FF0 = `CLI; JMPF FFF8:0000`; main init @1514 via
  `JMPF F951:0004`; segment-tabel @1510 (`F800`/`0000`).
- **v6.0**: crc32 `32d220c0`, sha1 `79bcb71f…`. Descendant af v4.3:
  +0x100 net i low zone via **5 diskrete edit-punkter** (§12.12) + reel
  feature-kode (+512 B net i 3400-5400-zone) + fuld relink.
- Baseline v2.1: 32768/32768 GREEN verificeret denne session
  (`build_and_verify.py`, CRC32 3a777d56).

## 2. Målt dialekt (CLAUDE.md-krav: mål værktøjets dialekt FØR enkoder-ændring)

Værktøj: `tools/dialect_inventory.py` (nyt denne session). Resultat:
`dialect-inventory-2026-12-17.txt`. Kilder: `variants/rc759-1-2.1.asm`,
`variants/rc750-4.3.asm`, `variants/rc750-6.0.asm`.

- **Instruktions-volumen**: v2.1 5802 instr + 1385 DB-fald-linier;
  v4.3 6119 + 7386; v6.0 6778 + 5775. DB-faldene er primært
  pointer-mærkede data-offsets i UKLAR-regioner (ikke dekodede instruktioner).
- **Operand-former: identiske formklasser** i alle tre ROMer — ingen ny
  strukturel dialekt i RC750. Former: reg16/8, imm-h, imm-dec, bare-hex
  (IN/OUT-porte), mem[abs-bare-hex], mem[abs-segovr] (CS:/ES:-override),
  mem[bx±disp], mem[si/di±disp], mem[bp+disp], mem[bx+idx], rel-target,
  far seg:off, segreg, symbol, `XCHG BYTE [ES:BX]`.
- **Nye mnemonika i RC750 vs v2.1**:
  - v4.3: BOUND, INT, JBE, JCXZ, JO, MOVSW, SAR, SCASB, STOSB (+ `DS:`-
    artefakter fra enkelte 0x3E-byte = misdecodes af data, ikke kode).
  - v6.0 udover det: LDS, LOOPZ.
  - MOVSW/SCASB/STOSB dækket af ASM86 v1.1-tilføjelsesarket (rettelserpunkt
    4 [V]). JBE/JO/JCXZ/LDS/SAR/INT er standard-8086 (probe-alligevel).
  - **BOUND er 80186-only** (Intel 80186 HRM: "PUSHA, POPA, INS, OUTS,
    BOUND, ENTER, LEAVE") — inventory-hittet er `P ?`-line (lav tillid,
    sandsynligvis data-misdecode). Ekstraktionsdokumentet er ground truth;
    hvis BOUND er ægte kode -> DB-fald med målt fejlnummer.
- **80186-only i v4.3, bekræftet [V] i §2**: PUSHA/POPA @5D66/5D6C,
  LOCK-præfiks @7F9F (`LOCK XCHG [ES:BX], AL`). PUSHA/POPA -> ERROR 1 [V
  fra v2.1-arbejde]; **LOCK er uudforsket -> probe før enkodering**.
- **Bare-hex-fælden er live**: dekoderen skriver hex uden suffiks
  (`DB 64` = byte 0x64); ASM86 tolker bare tal som DECIMAL (port-rule R2)
  -> porten skal tilføje h-suffiks.

## 3. Værktøjs-arkæologi (fundet denne session)

- **Nuværende v2.1-kæde** (autoritativ): `rc759_bootloader_v2.1.a86` ->
  `gen_code_modules.py`/`gen_tables_asm.py`/`gen_fontdata_asm.py` -> 6
  moduler -> `build_and_verify.py` (ASM86 -> H86 -> PROM). V2.1-hardcodet.
- **`asm86_port.py` er ikke slettet — arkiveret**: `archive/asm86_port.py`
  (commit a57add5,.dec 2). Identisk med genfundet git-historiekopi.
  Indeholder R1-R12-RC750-portingsregler + de 4 byte-eksakthedsfiks [V].
- **`disassemble_bootrom.py` SLETTET** (commit eba594e) — den komplette
  LINEære 1-til-1 disassembler+annotator (2179 Linjer, libdis86.dylib
  `e86_disasm`). Kun findes i git-historie / genfundet på /tmp. Den nuværende
  `disassemble_rom.py` er kun region-klassifikator (spars) — utilstrækkelig
  som byte-eksakt input. **WP1 bygger på den genfundne.**
- `libdis86.dylib` ligger i `tools/` (verificeret kopi) -> WP1 kan køre.
- Gammel hand-dekodet listing (format-reference for porten):
  `/tmp/rc759_listing_old.asm` (= `rc759_bootloader_v2.1.asm` fra den
  daværende kilde; SEGMENT/ORG-syntax, `; [XXXX]`-adresse-lapper).

## 4. Work packages

### WP0 — Måling + baseline (DELSVIS DONE 2026-12-17)
- [x] Baseline: `build_and_verify.py` -> 32768/32768, alle 6 moduler OK.
- [x] Dialekt-inventory: `tools/dialect_inventory.py` oprettet, regex-fixet
  (lavværet bytekolonne + `?`-verdict-markør), normaliserede former, resultat
  gemt i `dialect-inventory-2026-12-17.txt`.
- [x] Værktøjs-arkæologi: porten localiseret i archive/; den lineære
  disassembler genfundet; listings-format kortlagt.
- [ ] Læse resten af `reference_asm86_emu2_dialect.md` (linje 120-382) —
  DONE denne session (v1.1-errata, H86-OMF, FEJL-tabel, hop-/gruppe-3-facts).

### WP1 — Parametrisk lineær disassembler — **DONE 2026-12-17**
**Beslutning (afvigelse fra oprindelig plan)**: i stedet for storssurgery på den
genfundne v2.1-værktøj (2179 linjer, ~90% håndskrevet prose-render) er det
blevet til to værktøjer:
- `tools/disassemble_bootrom_v21.py` — den genfundne tool **verbatim** bevaret
  (prøvset: 100% dækning på v2.1; porteren kører rent på dens output).
- `tools/disassemble_bootrom.py` — **nyt** JSON-profil-drevet generalværktøj
  (RC750 + v2.1-selftest): lineær decode af alle segmenter, selv-dækningssporing
  (fail-loud på huller/overlaps), labels/blokkommentarer/data-regioner fra profil.
- Profiler: `profiles/rc750-4.3.json`, `profiles/rc750-6.0.json`,
  `profiles/rc759-2.1.json`. CLI: `--profile <json> [--out] [--map] [--rom]`.
- Checker-parameterisering (minimal; WP5 gør den komplet):
  `verify_asm_coverage.py` accepts `RC759_SEG_ROM="NAVN=HEXOFF,..."` og
  `RC759_ROM=<path>`; font-.inc-placering springes over når RC759_ROM er
  sat (v2.1-specifik orakel — ellers ~7800 falske afvigelser i 01DDh-2161h).

**Resultater (verificeret i sessionen)**:
- Værktøjets selv-dækning: 32768/32768 på alle tre ROM, exit 0, deterministisk.
- Uafhængig checker (`verify_asm_coverage.py`): v4.3, v6.0 og v2.1-selftest alle
  `dækning 32768/32768, 0 afvigelser, 0 huller -> RESULTAT: byte-eksakt`.
- Gamle tools v2.1-baseline forbliver 100% (portereren kører rent på den).
- Acceptkriterie (a)(b)(c) fra oprindelig plan: alle opfyldt.

**Nytmålte fakta (denne session)**:
- v6.0's codesegment-basis er **F961h** (ikke F951): reset-stubbens sluthop
  @7FE5 = `EA 04 00 61 F9` (JMPF F961:0004 -> main_init @1614); fjernpegertabel
  @0507H har seg=61F9. v4.3: JMPF F951:0004 @7FE5 -> main_init @1514.
- Stub+vektor 7F80-7FFF er v4.3 vs v6.0 **én-byte-forskel**: @7FE8 (JMPF-segment
  lavbyte F951->F961). Resten byte-identisk.
- v6.0 datasegmentet er 256 B større: code base 1610h vs 1510h (§12.12's fem
  data-editpunkter).
- Dekoderen klarer al kode i kode-segmenterne som instruktioner; kun 2 byte i
  v4.3's kode-segment kræver DB-fallback (0DDh @IP 262Eh, 064h @IP 359Ah —
  indlejrede data-byte). Semantisk forkerte decoding af data-lignende bytes er
  acceptabelt i WP1 (lap-byterne er sandhed); semantik er WP2's arbejde.
- v4.3-listing: 8403 instruktionslinjer, 679 DB-linjer (flertallet data-
  segmentet), 1 TIMES (FF-run 62A5h-7F7Fh, 7387 B). v6.0: 8921/711/1
  (FF-run 68CFh-7F7Fh, 5809 B). v2.1: 7180/1805/1 (FF-run 7A2Eh-7F80h, 1362 B).

### WP2 — v4.3-annotering
- Grund: `variants/rc750-4.3-extraction.md` §1-12 (alle 69 regioner afkodet,
  hardware-verificeret: 82730-init, 32 KB pixmem @F0000, POST-fontload
  ROM 0x1CE2, FDC-latch 0x210, NVRAM-kort, 8259A@0x00/0x02, NVM-protokol,
  JMP DI-chain @157C IP-rebase +0x1510).
- Labels fra extraktionsdokumentet: main init 1514, disk-I/O-primitiver
  5B22/5B54, diagnostisk dump 61D3, NVM-entries 5D88/5D92/6271, strenge
  48F/EC6/ED9/EEC, XLAT-tabel 3A00:002B, menuer etfl.
- DB-fald med begrundelse pr. byte: data fra extraktionsdokumentet;
  80186-only (PUSHA/POPA/LOCK) -> målt ASM86 ERROR NO i kommentar.
- §11.5's åbne punkter (indirekte dispatches, unavngivne rutiner) blokerer
  IKKE byte-eksakthed — adresse-labels accepteres hvor dokumentet intet navn giver.

### WP3 — ASM86-dialektport + orakel-løkke (v4.3) — **DONE 2026-12-18**
- **Status 2026-12-18 [V]: DONE — v4.3 BYTE-EKSAKT.** Auto-label (--auto-
  label) løste 1629 ENO 7 -> ASM86 0 fejl; 10 data_regioner + porterens
  DB-konverteringer + LDS-fix tvingte ASM86's encodning til at matche PROM'et
  byte for byte. End-resultat: .H86 ≡ PROM **32768/32768** (crc32 731d2f46),
  stmt_diff 0/0/0. Detaljer + encodnings-lektier:
  `reference_rc750_asm86_dialekt.md`.
- Base: `archive/asm86_port.py` (R1-R12 + 4 byte-eksakthedsfiks [V]).
- **Probe Før enkodering** (CLAUDE.md): LOCK XCHG-formen, JBE/JO/JCXZ/LDS/
  LOOPZ/SAR/INT, `REP MOVSW`/`REP STOSB` (f3 a5 / f3 aa), BOUND (kun hvis
  extraktionsdokumentet viser ægte kode), mem-operand-tal-før-klamme-formen
  (`037Fh[SI]` [V] vs `[SI+037Fh]` ERROR 8 [V]).
- JAE->JNC-omskrivning (v1.1-ordbog [V]).
- Orakel-løkke: `asm86_run.py <kilde> --timeout 420 --keep` (CRLF + 8.3) ->
  `asm86_h86_verify.py` (parametriseret, v4.3-PROM crc32 731d2f46) ->
  `asm86_stmt_diff.py` -> gentag til 0 fejl + 32768/32768.
- Orakler køres efter **hvert** fjernede DB-fald (CLAUDE.md), og på den
  **færdige** kilde før final godkendelse.

### WP4 — v6.0-rekonstruktion — **DONE: v6.0 BYTE-EKSAKT**
- **Status [V]: DONE — v6.0 BYTE-EKSAKT via ASM86.** .H86 ≡ PROM 32768/32768
  (crc32 32d220c0), ASM86 0 fejl, stmt_diff 0/0/0 (8715 sætninger, 20911
  byte), 11 data_regioner + auto-label. Samme kæde som v4.3.
- **Nøgle-lektie:** første kørsel gav 19280 afvigelser pga. en **global
  +3-forskydning** (hele kode-segmentet 3 byte for tidligt). Diagnose =
  A/S/?-histogram (S=tæl flat==rom[a+3]); årsag = død blok [0x1B9B,0x1BB7)
  med 4× `ADD [BX+SI+disp],DH` der ASM86 genkoder kompakt (-3 byte). Pin med
  DB-region [7067,7095). Spejlvender v4.3 [6811,6839) på samme IP 0x593.
- Egne lineære listinger (WP1) + annotation der genbruger v4.3-labels for
  delte blokke (63% fælles [V] merge-verdict) + §12.12's 5 edit-punkter
  (+6 B @FF7, +166 B @126F CCP/M-feilstrengene, +32 B @12A2, +60 B @1417
  multicast, -8 B @1508) + relinkede adresse-operander.
- §12.12 [V]: v6.0 = descendant gren med reel feature-kode (40D8, 4352,
  4AFF, 4CF0, 4FCF, 535F, 5400 +0x19A/6-word-copy/0x5B7A-flag) — IKKE
  én IF/DB/ENDIF-merge af begge varianter. To uafhængige rekonstruktioner.
- Samme orakel-løkke (v6.0-PROM crc32 32d220c0).
- Afhængighed: WP1-WP3 for v4.3 skal først stå (label-genbrug + mapped
  fællesein blok-struktur).

### WP5 — Orakler parameteriseres
- `asm86_h86_verify.py`: --rom/--crc32-arg (i dag v2.1-defaults).
- `verify_asm_coverage.py`: PROM-path-arg (ROM_SIZE 0x8000 er fælles).
- `build_and_verify.py`: pr.-ROM modulliste + PROM (eller RC750-bygger).
- `asm86_stmt_diff.py`: har allerede --kilde/--h86/--rom [V audit].

### WP6 — Docs + memory
- Opdatér `project_rc750_partner_boot_bringup.md` med parity-status.
- Ny reference-node: RC750-dialektfund (dialekt-inventory + probe-resultater).
- MEMORY.md-index + timeline-entry.
- Commit+push pr. segment (workspace-repo-reglen).

## 5. Sekvens-antagelse (stillet, ikke bekræftet af @ravn)

**v4.3 først** (extraktionsdokument = annotationsgrund), **v6.0 bagefter**
(udnytter v4.3-dækning via §12.12-deltagelse). Antagelsen begrundes af:
extraktionsdokumentet findes kun for v4.3; v6.0's merge-barne-kræver alligevel
v4.3-struktur. Robusthed: rod398-test ≡ ROD398 (to uafhængige kopier af v4.3
enige).

## 6. Risici

1. **Disassembler-parameterisering dybere end CLI** — v2.1-annotationer er
   vævet ind i logikken. Mitigation: gates bag ROM-nøgle; generisk path
   annotations-fri; dækningstjek som objektivt acceptkriterie.
2. **DB-fald-volumen (7386 i v4.3)** — mest pointer-mærkede data i UKLAR;
   §11.4 løser 4 DATA-regioner; resten er begrundelsesarbejde pr. byte.
3. **Uudforskede 80186-former (LOCK)** — probe før enkodering (regel).
4. **Kæde-drift**: nuværende .a86-kæde (håndvedligeholdt siden dec 1-2) ≠
   listing->port-kæden. RC750 bruger port-kæden (archive-værktøjer); bland
   ikke de to autoritetsgrene.
5. **v6.0-relink**: 679 små erstatninger i 3400-5400-zone -> annotering kan
   ikke være rene v4.3-kin; offset-mapping v4.3->v6.0 kræves (§12.12-zoner
   er udgangspunkt).

## 7. Åbne spørgsmål (ikke blokerende)

- En samlet merge af v4.3+v6.0 er frarådet af §12.12 [V]; planen antager to
  uafhængige rekonstruktioner. Sig til hvis @ravn vil have én merged kilde
  alligevel (så skal IF/DB/ENDIF-arkitekturen designes om §12.12).
- ROD398/399 public-repo indsigelseswindow (fra earlier segment) — ikke
  blokerende for dette arbejde.