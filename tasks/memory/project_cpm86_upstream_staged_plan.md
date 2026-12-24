---
name: project_cpm86_upstream_staged_plan
description: Opdateret 5-PR staged plan for CP/M-86 upstream til open-watcom/open-watcom-v2 — aux-lib-arkitektur, forankret i upstream-issue #1699.
metadata:
  type: project
---

Status pr. 2026-12-20 (genverificeret mod træet, ikke fra hukommelse):

**Lokal fork 2026-12-24:** `cpm86-aux-lib` er merget til forkens `master`
som `ae9663e6bf` og den gamle featuregren er slettet. Dette er ikke en
upstream-PR; planen nedenfor kræver fortsat særskilt brugergodkendelse.

- **Upstream-issue åben:** open-watcom/open-watcom-v2#1699 "CP/M-86
  support" (ravn, OPEN). jmalak kommenterede 2026-12-06: (1) anbefaler
  **auxiliary library**-mønsteret (pc98/doslfn/win10) linket FØR OW CRTL;
  (2) 16-bit er OK, BDOS via `INT 0E0h` kan pakkes som C-API med
  `#pragma aux`. TRÅDEN ER upstream-venue — alle PRer skal binde til den.
- **Forken følger jmalaks anbefaling:** branch `cpm86-aux-lib`
  (HEAD `7ba1b839a3`) erstattede `_cpm`-seamen med rent aux-lib i
  `f0a633f4d8`; gammel `_cpm/`-wiring fjernet på `cpm86-clean-cut`.
- **Kerndiff mod upstream/master:** 48 filer i `bld/` (+3615/−66) +
  `docs/doc/lg/ldformat.gml` (+13). `contrib/ravn/` (~68k linjer) og
  `.github/workflows/docker-cpm86.yml` er UNDTAGEN — jf.
  `feedback_cpm86_upstream_minimal_core` og #1596-præcedensen.
- **De tre gamle præ-PR-uvisheder er LØST (verificeret denne session):**
  (a) `ARCH i86 -bt=cpm86` matcher upstream-konventionen (alle upstream-
  blokke bruger `ARCH i86 -bt=<name>`); (b) "cpm86" forekommer 0 gange i
  upstream `bld/` — ingen formatnavn-kollision; (c) `option osname='CP/M-86'`
  er valgt; CCP/M-86 far-heap-kravet nævnes i PR-body.

**Why:** Hvert PR skal kunne reviewes selvstændigt af `jmalak` (eneste
merger). Mønster følger `reference_ow2_contribution_process`.

**How to apply:** Aktiveres når brugeren siger "nu er det tid til
upstream" — ikke før. BRUGERS SIGNAL 2026-12-20: "vi skal ikke lave
PR's nu. jeg er mere interesseret i kvaliteten" — ingen PR-forberedelser;
indsatsen går på portens kvalitet (se `project_owcc_cpm86_open_issues`).
Per-filing forklaring + eksplicit go-ahead per
`feedback_explain_before_filing`; ingen upstream-handling uden eksplicit
"ja post" denne tur per `feedback_ravn_open_upstream_never`.

## PR-sekvens (aux-lib, 2026-12-20)

### PR 0 (valgfri, selvstændig bugfix): `wl/dwarfw: fix DWARF-2 output for 16-bit targets`
- Filer: `bld/wl/c/dbgdwarf.c` (+168/−~), `bld/dwarf/dw/c/dwmakeab.c` (+4).
- Indhold: 16-bit `addr_size`, abbrev-terminator, base_types-form
  (`7ba1b839a3`). CP/M-86-agnostisk — kan reviewes og merges uafhængigt.
- Formål: renser bakgrunden så PR 1 bliver ren format-tilføjelse;
  jmalak ser en ægte bugfix uden platform-scope-creep.
- Beslut: selvstændig PR eller bundle i PR 1 — spørg jmalak i #1699.

### PR 1: `wl: add CP/M-86 .CMD output format` (~850 linjer)
- Nye: `bld/wl/c/loadcpm86.c` (516), `bld/wl/h/loadcpm86.h` (44),
  `bld/wl/c/cmdcpm86.c` (125), `bld/wl/h/cmdcpm86.h` (48).
- Edits: `_formats.h` (MK_CPM86 = 0x00200000, idx 21), `formats.h`,
  `ldefext.h`, `loadfile.h`, `wlinkcfg.h`, `cmdall.c` (+13),
  `cmdline.c` (+4), `loadfile.c` (+44), `obj2supp.c` (+33), `msg.c` (+2),
  `wlobjs.mif` (+2).
- Dokument: `docs/doc/lg/ldformat.gml` (+13) MED — linker-guiden
  dækker alle formater; en ny format uden guide-tekst vil jmalak vende.
- PR-body: CP/M-86 System Guide-reference + small-model-begrænsningen
  (type-1 kode-/type-2 datagruppe ≤ 64k, paragraph-granularitet, ingen
  relookationstabeller).
- Risiko: medium — group-descriptor-logikken i `loadcpm86.c` er den
  svære del for en reviewer.

### PR 2: `wl: add cpm86 system definition` (~12 linjer)
- Edit: `bld/wl/lnk/specs.sp` — block verificeret mod konventionen
  (`osname='CP/M-86'`, libpath `%WATCOM%/lib286` + `/cpm86` + `/dos`,
  `option dosseg`, `format cpm86`).
- Kan fusioneres med PR 1; holdes separat for clean review.

### PR 3: `clib: add cpm86 auxiliary library` (~2400 linjer)
- Nye under `bld/clib/cpm86/`: `a/` (cstrtcpm.asm 230, fhend.asm 37,
  fpsoft086.asm 53), `c/` (abortcpm, clockcpm, direntcpm, envcpm,
  farheap 279, fcbio 766, fesoft, filecpm, gtctmcpm, sbrkcpm, setenvcpm),
  `h/tinycpm.h` (112), `objects.mif` (34), `library/msdos.086/{mc,mh,ml,mm,ms}/makefile`.
- Nye rod-filer: `bld/clib/cpm86.mif` (5); edit `bld/clib/builder.ctl` (+5,
  installation af cpm86{s,m,c,l,h}.lib til `lib286/cpm86/`).
- ARGUMENTATION i PR-body: det er NETOP pc98/doslfn aux-lib-mønsteret
  jmalak selv anbefalede i #1699 — linket før CRTL, ingen ændring af
  eksisterende DOS CRTL. De gamle døde `__CPM86__`-hooks i fmalloc/
  grownear/nheapmin/iob findes IKKE længere (clean-cut).
- Risiko: medium — `fcbio.c` (766) + `diskio`-arv er bredest; overvej
  split på anmodning.

### PR 4: `cc/wcl: wire -bt=cpm86 and aux-lib default linking` (~80 linjer)
- Edits: `bld/cc/c/cmdlnx86.c` (+71), `bld/cc/c/cfeinfo.c` (+3,
  AUXLIB_Name linkes før CLIB_Name), `bld/cc/h/cvars.h` (+1),
  `bld/wcl/c/owcc.c` (+4, -mm/-ms/-mc/-ml/-mt single-letter fix).
- Demonstrerer end-to-end `owcc -bcpm86 hello.c` mod installeret OW2.
- ÅBEN DISKUSSION: er `AUXLIB_Name` en generisk mekanisme OW2 vil have,
  eller skal det være cpm86-specifikt? Rejs i #1699 før PR.

## Hvad der IKKE kommer med upstream
- Hele `contrib/ravn/` (runnere, orakler, DR C-, Aztec-, Siemens-stof,
  benchmarks, samples, tests under `watcom-cpm86-libc/test/`).
- `.github/workflows/docker-cpm86.yml` (#1596-præcedens: CI er touchy).
- `cpm86run_unicorn.py` og alle Unicorn/emu2-orakler.

## Åbne fork-issues før upstream-debut (ravn/open-watcom-v2-ccpm86)
- **#23** medium stdin FILE*-hæng — sidste SKIP-blokker; burde lukkes
  FØR PR 3 annonceres i #1699.
- #36 NEARHEAP-option, #37 pipe-operator, #39 argv[0], #50 cgsupp-
  dækning (sard/shld/shrd/ldiv086/i4m/i4d i objects.mif) — kan
  dokumenteres som kendte begrænsninger i PR-body hvis de er åbne da.

## Resterende uvished (rejs i #1699 før PR 0/1)
1. PR 0 som selvstændig eller bundle i PR 1?
2. Ønsker jmalak tests for .CMD-writeren? (upstream har ingen CP/M-86-
   runner; #1596-showed CI-tilføjelser lukkes — afvent hans holdning.)
3. `AUXLIB_Name`-generik i cfeinfo/cvars (se PR 4).
4. Må `__CPM86__`-prædefineret makro hedde sådan?

## Relaterede memories
- `reference_ow2_cpm86_aux_lib_analysis` — jmalaks #1699-kommentarer,
  clean-cut, aux-lib-audit, native wmake-bygning
- `reference_ow2_contribution_process` — proces/præcedenser
- `feedback_cpm86_upstream_minimal_core` — kun kerne
- `project_owcc_cpm86_open_issues` — fork-issue-status
- `project_cpm86_release_notes_staging` — release-noter
- `feedback_explain_before_filing`, `feedback_ravn_open_upstream_never`
