---
name: reference-autoload-prom-stamp-size
description: autoload PROM's størrelse er ikke kilde-bestemt alene — banneret embedder build-dato/-tid og git-SHA, så samme kilde bygger ±1 B; how to quote the 2 KB margin honestly
metadata:
  node_type: memory
  type: reference
---

**Formål**: hovedtallene i CLAUDE.md ("2018 B / 2048", "cpnos 2014 B / 34 B
free") drives stille af build-metadata. Uden denne viden bruger en session tid
på at "rodcause" en forskel på 1 byte, der slet ikke er en regression.

## Mekanisme (verificeret 2026-11-30)

`autoload-in-c/Makefile` (linje ~418/519/564/663) indlejrer
`HASH=$(git rev-parse --short HEAD)` i PROM'en, og banner-strengen indeholder
også build-dato/-tid. `strings` på det byggede binar (HEAD `4c87873`, build
2026-11-30 00:23) viser:

```
:OA375 llvm-z80 2026-11-3
.23 4c87873/ravn          # = "ROA375 llvm-z80 2026-11-30 00:23 4c87873/ravn"
```

Selve PROM'en er ZX0-komprimeret, så indholdet af stamp-strengen (hvilke hex-
cifre SHA'en har, hvor mange entropirige tegn) påvirker den komprimerede
størrelse. Ergo: **uforandret kilde + ny commit/klokkeslæt = anden PROM-størrelse**.

## Målte tal (2026-11-30, samme toolchain-build)

| Artefakt | Dokumenteret | Målt 2026-11-30 |
| --- | --- | --- |
| autoload `clang/prom.clang.bin` | 2018 B (CLAUDE.md, milestone 2026-11-18) | **2019 B** (29 B fri) |
| cpnos PROM1 lineprog | 2014 B (CLAUDE.md, 2026-06-28) / 2022 B (commit `e1bb913`, 2026-11-17) | **2025 B / 2048 (23 B fri)** |

cpnos-tallet er Makefilens egen cap-gate-linje ("PROM1 line program: 2025 /
2048 B (23 B free; hard cap 2048 B)"), stabil over to `make clean`-genbyg.
Trenden er nedad: 2014 (jun) → 2022 (17/11) → 2025 (30/11) — headroom skrumper.

Byggedeterminisme er OK: `make clean && make prom` × 2 → identisk md5
(`2b7e4094698ceb808fdffc8b959e36f5`) og 2019 B. Driften er altså stamp-indhold
(og bagvedliggende codegen), ikke ikke-determinisme.

OBS: målinger SKAL køres mod en toolchain der er current til HEAD — se
`reference_build_default_target_breaks.md` (de stalde 15/11-binærer gav cpnos
2023 B, de current 2025 B).

## Regel

- Når PROM-margin rapporteres: nævn **byggedato og SHA** sammen med tallet, og
  reserver qualche byte mer end det målte (en ugunstig SHA kan koste et par B).
- En ±1–2 B ændring i PROM-størrelse uden kildeændring er **ikke** i sig selv
  en regression — verificér md5 af et genbyg, og kig på banner-strengen, før
  du jagter den.
- 2 KB-loftet er hårdt (se `project_rc702_2kb_prom_hard_limit`); cpnos har
  p.t. kun ~25 B fri og `BOOT_MARK_ENABLED ?= 0` er allerede brugt, så der er
  ingen målt størrelses-reserve at hente.

## Relation til stamp-oraklet

`feedback_check_banner_timestamp.md` bruger NETOP denne indlejrede
`YYYY-MM-DD HH:MM <git-hash>`-streng som orakel for stale ROM i MAME (cpnos:
`cpnos_buildinfo.h` med `BUILD_DATE_STR`/`GIT_HASH_STR`). Samme mekanisme har
altså to konsekvenser: den gør ROM-stalhed synlig (godt) OG PROM-størrelsen
ikke-kilde-bestemt (uventet). Tjek stampen for stalhed — men jagt den ikke som
en size-regression.

## Kilder

- 2026-11-30: genbyggede begge produktions-PROMs for at verificere CLAUDE.md's
  hovedtal; `strings`-fundet forklarede autoload 2018→2019 discrepansen.
