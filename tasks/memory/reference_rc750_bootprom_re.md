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
(WP0-WP6). WP1 DONE 2026-12-17 (commit b97f4db).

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

## Næste (WP3-status + WP4+)

WP3 (2026-12-18): probes kørt og målt (detaljer + dialekt-tabel i
`reference_rc750_asm86_dialekt.md`); `asm86_port.py` processor v4.3-listingen
som den er -> 10077 linjer flat output (PUSHA/POPA->DB 40, minneomskrivninger
1510, SEGMENT->ORG 4, EQU foldet 14/14). **Hårdtværsproblem fundet +
diagnosticeret [V]:** ASM86 1.1 kræver symbolike labels for alle direkte
grenmål; rå hex og EQU afvises (ERROR 7 "OPERAND MISMATCH"), labels virker
baglæns og fremad. v4.3 har kun 6 labels men hundredvis af grenmål ->
1629/1647 fejl. Fix-sti: generalisér label-mekanikken (auto-label alle
grenmål) -- i disassembleren (renest, kender alle mål) eller en isoleret
post-pass labelizer på porter-output. Resterende efter fix: 16 ERROR 8
(LOCK XCHG/LDS/minneformer), 1 ERROR 0, 1 ERROR 1; derefter orakel-løkke til
byte-eksakt (crc32 731d2f46). Bemærk: LOCK-præfiks er OK i ASM86 (LOCK MOV
accepteret) -- v2.1's "LOCK MOV->DB" var uasm-specifikt, ikke ASM86.
WP4: v6.0 via egen listing + v4.3 label-genbrug. WP5: komplet oracle-
parameterisering. WP6: docs + memory.