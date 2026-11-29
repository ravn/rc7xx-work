---
name: reference-build-default-target-breaks
description: bar ninja -C build-macos-asserts (all-targets) fejler i z80_rt.lib pga manglende z88dk sdar; make toolchain er den understøttede vej; how to make binaries current before measuring
metadata:
  node_type: memory
  type: reference
---

**Formål**: to fælder i één: (1) "byg alt"-målet er i stykker af en
miljøårsag, og (2) binærerne kan stå og være STALE uden at nogen opdager det —
og begge ødelægger målinger af PROM-størrelse/test-resultater.

## 1. Bar `ninja -C build-macos-asserts` (default/all) fejler

```
FAILED: lib/z80/z80_rt.lib
/Users/ravn/z80/z88dk/src/sdcc-build/bin/sdar: line 13:
  /Users/ravn/z80/z88dk/src/sdcc-build/support/sdbinutils/binutils/sdar: No such file or directory
```

compiler-rt's Z80-bibliotek arkiveres med `sdar` fra z88dk-træet, og det træet
har ikke bygget `sdbinutils` (SDCC-binutils). Det er en miljødefekt, ikke en
regression i llvm-z80.

Understøttet vej er rodmålet `make toolchain`, som kun bygger `$(TOOLS)`
(clang, llc, lld, llvm-nm, llvm-objcopy, opt, FileCheck) og dermed aldrig
berører compiler-rt-målet. Kør ALDRIG bar `ninja` for at "verificere at alt
bygger" og tolk så fejlen som et compilerproblem.

## 2. Toolchain-binærer kan være stale — verificér før måling

2026-11-30: `bin/clang`/`bin/llc` havde mtime 2026-11-15 23:52 mens sidste
kode-commit `58bce35ae06e` var 23:53 samme dag. `ninja -C build-macos-asserts
bin/clang bin/llc bin/lld bin/z80-run bin/FileCheck` relinkede llc+lld (EXIT=0)
→ binærerne var altså IKKE current. Konsekvens for målinger: cpnos PROM1
målte 2023 B med de stalde binærer og **2025 B** med current (se
`reference_autoload_prom_stamp_size.md`).

## Regel

Før nogen måling (PROM-størrelse, lit, e2e, AES-sweep):

```
cd /Users/ravn/z80/llvm-z80
ninja -C build-macos-asserts bin/clang bin/llc bin/lld bin/z80-run bin/FileCheck
```

Ingenting at gøre = toolchainen er current. Kør kun THIS (eller
`make toolchain`) — ikke bar `ninja`. Én ad gangen, `pgrep -f ninja` først
(`feedback_never_concurrent_or_kill_builds.md`).

## Kilder

- 2026-11-30: opdaget da projektets "hvor er vi"-gennemgang krægede friske
  tal; to separate forgæves lead (fejltolkning af ninja-fejlen, måling mod
  stale binærer) undgået bagefter.
