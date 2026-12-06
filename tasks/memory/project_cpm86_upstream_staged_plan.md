---
name: project_cpm86_upstream_staged_plan
description: Foreslået 4-5 PR staged plan for at bringe CP/M-86 platform-support upstream til open-watcom/open-watcom-v2.
metadata:
  type: project
---

Omfanget af vores fork vs. `open-watcom/open-watcom-v2` upstream pr.
2026-12-06: 3309 linjer tilføjet / 18 slettet fordelt på 44 bld-filer
(ekskl. `contrib/ravn/` og `.github/workflows/docker-cpm86.yml`, som pr.
`feedback_cpm86_upstream_minimal_core` IKKE skal upstreames).

**Why:** Når vi aktiverer en upstream-indsats skal den være
prælagt så hvert PR kan reviewes selvstændigt af `jmalak` (eneste
maintainer). Mønster følger OW2-konventioner dokumenteret i
`reference_ow2_contribution_process`.

**How to apply:** Når brugeren siger "nu er det tid til upstream",
aktiveres denne plan; ikke før. Per-filing forklaring + eksplicit
go-ahead kræves fortsat per `feedback_explain_before_filing`.

## Foreslået PR-sekvens

### PR 1: `wl: add CP/M-86 .CMD output format` (~700 linjer)
- Nye filer: `bld/wl/c/loadcpm86.c` (516), `bld/wl/h/loadcpm86.h` (44),
  `bld/wl/c/cmdcpm86.c` (125), `bld/wl/h/cmdcpm86.h` (48).
- Edits i eksisterende: `bld/wl/h/_formats.h` (+3), `bld/wl/h/formats.h`
  (+2), `bld/wl/h/ldefext.h` (+1), `bld/wl/c/cmdall.c` (+13-ish),
  `bld/wl/c/cmdline.c` (+4), `bld/wl/c/loadfile.c` (+44),
  `bld/wl/c/obj2supp.c` (+35), `bld/wl/c/msg.c` (+2).
- Testbart: wlink kan nu bygge `.CMD`-output fra OMF; ingen clib-dep.
- Risiko: medium. `loadcpm86.c` er en komplet .CMD writer; `jmalak` skal
  kunne forstå group-descriptor-logikken. Vedlæg CP/M-86 System Guide
  reference i PR-body.

### PR 2: `wl: add cpm86 system definition` (~15 linjer)
- Edit: `bld/wl/lnk/specs.sp` (+ cpm86 block mellem com og qnx).
- Trivialt oven på PR 1. Følger eksakt existing netware/dos/pharlap
  mønster.
- Kunne evt. fusioneres ind i PR 1, men holdes separat for clean review.

### PR 3: `clib: add CP/M-86 target OS seam` (~2300 linjer)
- Nye filer: hele `bld/clib/_cpm/`:
  - `cstartcpm.asm` (120) — crt0, non-issue: 3.-mindste af 10 target-
    crt0'er i træet (os2_32=63, wnt=66, vores=120, os2_16=173, qnx=191,
    win16=338, win32=426, dos386=433, dos086=542, rdos=611). Sidder i
    konventionel `_<os>/a/` sti med konventionelt navn.
  - `abortcpm.c` (21), `cominit.c` (75), `dirent.c` (259),
    `diskio.c` (1303), `errnoptr.c` (23), `farheap.c` (171),
    `gtctmcpm.c` (88), `lowlevel.c` (87), `portmisc.c` (50),
    `stubs.c` (82).
  - `bld/clib/_cpm/objects.mif` (+20).
- Edits: `bld/clib/master.mif` (+1), `bld/clib/builder.ctl` (+7),
  `bld/clib/flags.mif` (+4), `bld/clib/include.mif` (+4), 1-liners i
  `bld/clib/heap/c/fmalloc.c`, `grownear.c`, `nheapmin.c`,
  `bld/clib/streamio/c/iob.c`.
- Header hooks: `bld/hdr/stdfilno.sp`, `bld/hdr/watcom/dos.mh`,
  `bld/hdr/watcom/stdio.mh` (2-4 linjer hver).
- Risiko: medium-høj. Største PR. `diskio.c` er 1303 linjer BDOS-wrap;
  bredt review-overflade. Overvej at splitte `diskio.c` til en PR 3b
  hvis jmalak vil have mindre bidder.

### PR 4: `clib: add CP/M-86 library configuration` (~90 linjer)
- Nye filer: `bld/clib/library/cpm86.086/libs.mif` (67),
  `bld/clib/library/cpm86.086/ms/makefile` (7),
  `bld/clib/_cpm/library/cpm86.086/ms/makefile` (17).
- Formaliserer `lib286/cpm86/` som installeret target.

### PR 5: `wcl+cc: add -bcpm86 target to owcc and command line` (~60 linjer)
- Edits: `bld/wcl/c/owcc.c` (+4), `bld/cc/c/cmdlnx86.c` (+49).
- Byggerregel på PR 3+4 så drivers kan kalde det.
- Simpel coupling-PR — kunne komme sidst for at demonstrere end-to-end
  `owcc -bcpm86 hello.c` virker på installeret OW2.

## Hvad der IKKE kommer med upstream
Alt dette bliver i fork'en indtil (hvis nogensinde) separat vurderet:
- `contrib/ravn/` — hele undertræet (runnere, orakler, DR C-eksperimenter,
  Aztec, benchmarks, Siemens-manualer, samples)
- `.github/workflows/docker-cpm86.yml` — jf. #1596 præcedens
- Alle tests under `bld/clibtest/cpm86_*` (findes ikke endnu, men IKKE
  tilføj — kræver runner i upstream, som skal afgøres separat)

## Udestående uvished at validere før PR 1
- **ARCH-flag konvention**: `-bt=cpm86` ser rigtig ud (matcher `ARCH i86
  -bt=<name>` i eksisterende specs.sp blocks). Verificér at ingen anden
  `-b*` convention bruges andetsteds.
- **Formatnavn-konflikter**: tjek at "cpm86" ikke er reserveret andetsteds.
- **`option osname='CP/M-86'`** vs. `'Concurrent CP/M-86'` — platform-
  navnediskussion kan rejses af `jmalak`. Beslut inden PR om vi siger
  "CP/M-86" (bred) eller "Concurrent CP/M-86" (specifik til c/l
  far-heap). Anbefaling: "CP/M-86" i system, nævn CCP/M-86 krav i PR-body.

## Ikke-uvisheder (tjekket)
- **cstartcpm.asm størrelse**: non-issue. 120 linjer = 3.-mindste af 10
  target-crt0'er i træet. Inde i konventionel `_<os>/a/` sti, konventionelt
  navn. Intet at forsvare.

## Relaterede memories
- `reference_ow2_contribution_process` — processen generelt
- `feedback_cpm86_upstream_minimal_core` — kun kerne
- `feedback_explain_before_filing` — per-filing forklaring + go-ahead
- `project_cpm86_release_notes_staging` — RELEASE_NOTES_STAGING.md
- `project_owcc_cpm86_open_issues` — åbne issues på forken
