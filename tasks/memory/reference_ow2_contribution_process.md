---
name: reference_ow2_contribution_process
description: Observeret bidragsproces for open-watcom/open-watcom-v2 — governance, PR-konventioner, præcedenser for nye platforme.
metadata:
  type: reference
---

Open Watcom v2 upstream (`github.com/open-watcom/open-watcom-v2`) har INGEN
`CONTRIBUTING.md`. Processen er observeret empirisk pr. 2026-12-06 fra de
seneste ~40 PRs + labels + specs.sp-strukturen.

## Governance
- **`jmalak` er eneste merger** på alle nyere PRs — single-maintainer.
  Ingen reviewRequests, ingen reviewDecisions. Han svarer selv i tråde.
- **Ingen CONTRIBUTING.md** — processen er observeret, ikke dokumenteret.
- **Ingen OS/platform labels** — kun 24 labels total, alle efter subsystem
  (CG, WASM, WLINK, CRTL, C, C++, DEBUGGER, Documentation, …). Nye
  platformsupport får ingen dedikeret label.

## PR-konventioner
- **Titelformat**: `<subsystem>: <handling>` — fx `cg:`, `wasm:`, `clib:`,
  `wl:`, `dos32a:`. Se seneste 40 merged PRs for mønster.
- **Størrelse IKKE gatefaktor**: typo-fixes (+1 linje, #1683) til
  5000-linjers rewrites (#1690 dos32a) alle accepteret. Koherens
  (én tydelig ting pr. PR) er det der tæller.
- **Granularitet varierer**: enkelt stor PR (#1690 dos32a hele porten på
  én gang, 2 måneder i review) eller flere små er begge OK. Vælg efter
  hvad der bedst kan reviewes selvstændigt.

## Jmalaks observerede preferencer
- **C over asm** — #1605 kommentar: *"We always prefer C source code over
  assembly code, until there is some reason to use assembly code (still
  can be used C code and for specific code inline assembly)"*.
  Eksisterende `_cpm/_dos/_os2/_win` crt0'er er dog alle `.asm`, så
  startup-kode specifikt er accepteret precedent.
- **Hermetisk build** — #1690 dos32a blev accepteret delvist fordi den
  fjernede proprietær Borland TASM-afhængighed. Ingen eksterne tooling-
  krav til kernebyggeriet.
- **CI-tilføjelser er touchy** — #1596 "ci: add minimal Linux-only build
  and test workflow" blev CLOSED-not-merged uden offentlig begrundelse.
  Hold CI-ændringer væk fra platform-tilføjelses-PRs.

## Precedenser for nye platforme / systemer
- **#1690** "dos32a: port v9.1.2 from TASM to WASM/WLINK and add MS-DOS
  1.25-4.0+ support" — +5025/-3720, 11 kommentarer, merged 2026-11-20.
  Benchmark for stor coherent platform-PR.
- **#1657** "cg: add OWL COFF and ELF object output for 386" — +4604.
  Nyt backend, merged.
- **#1605** "Add netware_clib_lite_dll system for shared NLM modules" —
  +104/-4, 6 filer, merged. Tiny-targeted system-add; jmalak kommenterede
  kun én gang.
- **#1656** "Add IBM HLL debug type support" — +1532. Nyt debug-format.

## Status: CP/M-86 i upstream pr. 2026-12-06
**Upstream HAR IKKE CP/M-86 support** — hverken `specs.sp` system, `_formats.h`
`MK_CPM86`, eller `cmdcpm86.c`/`loadcpm86.c`. Når man grepper `cpm86` i
`specs.sp` i vores arbejdstræ ses systemblokken, MEN den er fork-only
(verificeret: `git show upstream/master:bld/wl/lnk/specs.sp | grep cpm86` →
tom). Tjek ALTID `git show upstream/master:<fil>` før du påstår at
noget allerede findes upstream — fork-kontaminering af søgeresultater er
nemt at falde i.

## Struktur for nye targets i wlink
`bld/wl/lnk/specs.sp` indeholder 78 `system begin <name>` blokke (i vores
fork; upstream har færre, da cpm86 ikke er der). Konvention:
```
system begin <name>
:segment Pspecs
    ARCH i86 -bt=<name>
:elsesegment Pwlsystem
    option osname='<Display Name>'
    libpath '%WATCOM%/lib286'
    libpath '%WATCOM%/lib286/<name>'
    option dosseg
    format <format-name>
:endsegment
end
```
`format <name>` henviser til en writer registreret via `pick_format()` i
`bld/wl/h/_formats.h` og instantieret via `cmd<name>.c`/`load<name>.c` i
`bld/wl/c/`. Nye targets opsætter 3 ting: `_formats.h` entry, `cmd<name>.c`
+ `load<name>.c` implementering, og `specs.sp` block.

## Clib-target-struktur
`bld/clib/_<os>/` indeholder OS-specifik seam-kode (eksisterende: `_dos/`,
`_os2/`, `_win/`, `_nto/`, `_netware/`, `_rdos/`, `_qnx/`). Hver har crt0,
startup, OS-wrappers (IO, time, file). Mønsteret: platform seam-kode
isoleres fra platform-agnostisk code, med 1-2-liners hooks i generic
libs (`fmalloc.c`, `grownear.c`, `nheapmin.c`, `iob.c`) der branch på
præprocessor-macros.

## Gated/målte uskrevne regler
- **Ikke upstream**: CI-ændringer, experimentals, orakler, dependencies
  som ikke eksisterer i OW2's runtime.
- **Typisk gang i review**: 1 kommentar-runde, merge inden for få dage
  når PR er klar; meget tålmodig på større PRs (dos32a var 2 måneder).
- **Hvad der fremkalder diskussion**: lavnivau-asm hvor C ville være
  mulig (jmalaks tydelige preference), build-system-strukturændringer
  der ikke følger eksisterende `_<os>/`, `cpu<N>/`, `<target>.086/`,
  `<target>.386/` konventioner.

## Relaterede memories
- `feedback_cpm86_upstream_minimal_core` — kun kerne-platformsupport
  bringes upstream; alt andet separat vurdering
- `feedback_explain_before_filing` — hver filing kræver per-item
  forklaring + eksplicit go-ahead
- `feedback_upstream_routing_two_targets` — generic-OW bugs → upstream,
  fork-specifikke behold i fork
- `project_cpm86_release_notes_staging` — RELEASE_NOTES_STAGING.md
