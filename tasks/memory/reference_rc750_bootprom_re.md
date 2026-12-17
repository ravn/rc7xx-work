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

## Næste (WP2+)

WP2: v4.3-annotering fra extractions-dokumentet (§11.4 data-regioner,
§11.2 JMP DI-chain, §9 FDC, §12 port-kort); DB-fald pr. byte med begrundelse.
WP3: ASM86-dialektport + orakel-løkke (probe FØRST: LOCK XCHG, JBE/JO/JCXZ/
LDS/LOOPZ/SAR/INT, REP MOVSW/STOSB). WP4: v6.0 via egen listing + v4.3
label-genbrug. WP5: komplet oracle-parameterisering. WP6: docs + memory.