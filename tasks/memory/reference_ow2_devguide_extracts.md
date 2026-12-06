---
name: reference_ow2_devguide_extracts
description: Nøgleindhold fra Open Watcom v2's officielle devguide, relevant for at tilføje ny platform-support (fx CP/M-86).
metadata:
  type: reference
---

Kilde: https://open-watcom.github.io/open-watcom-v2-wikidocs/devguide.pdf (HTML
version på samme sti uden `.pdf`). PDF har 112 KB, men pdftotext og poppler
er ikke installeret på macbook, så udtræk er lavet via HTML-versionen 2026-12-06.
Devguiden er gammel (nævner Perforce i stedet for Git) men stadig den
officielle reference for build-systemet.

## Host/target distinktion
Device-sprog:
- `host_os`: **dos, nt, os2, nov, qnx, win, osi, linux** (devguidens
  udtømmende liste; `osi` = OS-Independent). Bemærk: `cpm86` findes IKKE
  på listen — det er en ny host-token at introducere hvis CP/M-86 selfhost
  nogensinde aktiveres. For NU-upstream af CP/M-86 som **target** (ikke
  host) er det `target_os`, ikke `host_os`.
- `host_cpu`: 386, i86, axp, mps, ppc, x64
- Object-directory-navnekonvention: `{host_os}{host_cpu}` (fx `ntppc`,
  `os2386`, `dos386`, `dosi86`). Kryds-compiler-stier tilføjer tredje
  komponent: `ntaxp.386` (NT-AXP host der bygger 386-target).

## Makefile-krav til nye hosts/targets
Hver platform-kombination kræver:
- Object-mappe under `bld/<tool>/<host_os><host_cpu>/` med makefile
- `host_os`, `host_cpu` defineret i makefile
- Include af `cproj.mif`, `defrule.mif`, `deftarg.mif`

## Test-infrastruktur (to systemer eksisterer parallelt)
1. **`bld/clibtest/`** — nyere builder-tool-driven test: `builder.ctl`
   per område, `master.mif` definerer per-target invokation-navne
   (`dos_s`, `d4g_3r`, `os2_mt` …).
2. **`bld/clib/qa/`** — ældre interaktivt test-system med
   `.bat`/`.cmd`-scripts (`dos.bat`, `wnt.bat`, `windows.bat`,
   `os2.cmd`, `winos2.cmd`, `testall.bat`, `testall.cmd`). Kalder
   direkte de bygget `.exe`'s navn (fx `dos_s`, `run286 os2_s`).
Begge dækker ~38 områder (char, direct, environ, file, heap, memory,
streamio, string, safe*, time, startup, bios, intel, intmath, mbyte,
misc, ntthrd, os2thrd, process, …).

## Coding standards (devguide)
- Compile med max warning-level; behandl warnings som errors.
- Brug `static` liberalt for module-local functions/variables.
- Brug `const` for pointers og data (optimerings-hints).
- Copyright-header på alle source-filer.
- Følg eksisterende projektstil (**devguiden indrømmer selv: "historisk
  inkonsistent"**).
- Prepend non-standard makefile-variabler med projektnavn + underscore.

## Byggetyper
- `debug=0`: release build
- `debug=1`: debug build
- `debug=2`: development debug build
- Global kontrol via `OWDEVBUILD` / `OWDEBUGBUILD` env vars.

## Testregel
*"After making modifications to a particular tool or library, run the
appropriate tests...to ensure that the changes didn't cause any serious
regressions."*

## Hvad devguiden IKKE dokumenterer
- Ingen formel procedure for at tilføje ny platform — "guidance exists
  primarily in source code, not formal documentation."
- Ingen formel PR-workflow — **devguiden henviser til Perforce**, længe
  siden pensioneret til fordel for GitHub.
- Ingen eksplicit `CONTRIBUTING.md`-ækvivalent.
- Ingen `_<os>/`-mappe-konvention dokumenteret — den er observeret
  empirisk (se `[[reference_ow2_contribution_process]]`).
- Ingen mention af CP/M-86 (0 forekomster).

## Konsekvens for vores CP/M-86 PR
Devguiden giver **arkitektoniske patterns** men **ingen opskrift**.
Processen for at tilføje CP/M-86 som target er derfor:
1. Bestem target-tokens: `-bt=cpm86` (allerede i vores fork's specs.sp
   og konsistent med eksisterende `-bt=dos`/`-bt=pharlap` konvention).
2. Opret `bld/clib/_cpm/` som peer til `_dos/`, `_os2/`, `_win/`,
   `_netware/`, `_nto/`, `_rdos/`, `_qnx/` (vi har det allerede).
3. Opret `bld/clib/library/cpm86.086/` som peer til tilsvarende for
   andre targets (vi har det allerede).
4. Opret `bld/wl/c/cmdcpm86.c` + `loadcpm86.c` + headere til wlink
   `format cpm86` support (vi har det allerede).
5. Tilføj `system begin cpm86` block i `bld/wl/lnk/specs.sp` (vi har
   det allerede).
6. (Optionally) Tilføj `bld/clibtest/<område>/cpm86_s` target-regler i
   `master.mif` — men dette kræver en runner på byggermaskinen, hvilket
   er den vanskelige diskussion.

Vores fork har i praksis **allerede fulgt devguidens arkitektur** for
`_<os>/` + `wl/` + `specs.sp` — de ~3309 linjer ændringer vi har sidder
på "rette plads". Det er godt for upstream-planens troværdighed.

## Relateret
- `reference_ow2_contribution_process` — observeret proces (siden
  Perforce er pensioneret og devguiden er forældet på det punkt)
- `reference_ow2_16bit_dos_host_status` — hvilke tools har dosi86
- `project_cpm86_upstream_staged_plan` — PR-plan
- `project_cpm86_selfhosted_paths` — nedstrøms selfhost-anvendelse
