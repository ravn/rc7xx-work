---
name: reference_cpm86_hshift_pia_aux_lib
description: _HShift og pia.obj krav til CP/M-86 huge model — hvad der skal defineres i cstrtcpm.asm og build-lib.sh
metadata:
  type: reference
---

# `_HShift` og `__PIA` i CP/M-86 huge model (verificeret 2026-12-08)

## Hvad er `__PIA` / `__PIS`

`__PIA` (Pointer Integer Add) og `__PIS` (Pointer Integer Subtract) er
compiler-support-rutiner fra `bld/clib/cgsupp/a/pia.asm`. De normaliserer
far-pointere ved addition/subtraktion i **huge memory model** (`-mh`).

Compileren (wcc `-mh`) genererer kald til `__PIA`/`__PIS` automatisk når der
udføres pointer-aritmetik på `char huge *` eller lignende. Uden dem fejler
link med `__PIA is an undefined reference`.

## `_HShift` kravet

`pia.asm` læser `_HShift` (en extern byte) for at vide normaliserings-shiftet:

- Real-mode CP/M-86: `_HShift = 12` (paragraph-granularity = 4-bit)
- Beskyttet tilstand (DOS-16M, Windows): `_HShift = 3`

### Monolithic path (`build-lib.sh`)

`port/hshift.asm` definerer `_HShift db 12`. Det er allerede i arkivet via
`+hshift.obj`. `pia.obj` assembles fra `bld/clib/cgsupp/a/pia.asm` med
`-i=$B/clib/cgsupp/h`.

### Aux-lib path (`bld/clib/cpm86/`)

`cstrtcpm.asm` definerer nu `_HShift db 12` i `_DATA`-segmentet (tilføjet
`b3db7711e8`). Uden den fejler link mod `cpm86*.lib` med `_HShift` undefined.

## Injektions-mønster (aux-lib)

`bld/clib/cpm86/objects.mif`:
```
!inject "$(clib_dir)/cgsupp/library/$(system).$(processor)/$(model)/pia.obj" d16
!inject "$(clib_dir)/cgsupp/library/$(system).$(processor)/$(model)/ptc.obj" d16
!inject "$(clib_dir)/cgsupp/library/$(system).$(processor)/$(model)/pts.obj" d16
```

MIF'en deklarerer disse objekter, men de kræver eksplicitte modelstier til
cgsupps sibling-bygning. Verificeret 2026-12-20: `pia.obj` findes i alle fem
`cgsupp/library/msdos.086/{mc,mh,ml,mm,ms}`-mapper, men ikke i cpm86-mapperne.
Før rettelsen fejlede builden med F38. `cpm86/objects.mif` injicerer nu
`pia.obj`, `ptc.obj` og `pts.obj` fra den tilsvarende cgsupp-modelsti.
Alle fem cpm86 leaf-builds lykkes, og hvert arkiv indeholder `__PIA`, `__PIS`,
`__PTC` og `__PTS`. Den samlede `builder rel`-kørsel passerer cpm86, men
stopper senere i et separat Linux POSIX-target (`readdir.c`, E1031).
Den 2026-12-24 blev de fem modelbiblioteker genbygget, og alle 20 aux-lib
runtimekontroller passerede mod de friskbyggede arkiver. Rettelsen er merget
til forkens `master` i `ae9663e6bf`.

## Manglende cgsupp-objekter

Kun 3 af ~30 cgsupp d16-objekter er injiceret. Resten (sard, shld, shrd, ldiv,
i4m, i4d, ...) mangler stadig fra aux-lib. Trackes i
ravn/open-watcom-v2-ccpm86#50.
`build-lib.sh` assembler i4m og i4d manuelt (tilstrækkelig for de fleste programmer).

**Opdatering 2026-12-20 — den faktiske owcc-linksti:** `owcc -bcpm86 -O2`
blev prøvet i s/m/c/l/h med en runtime-probe for signed/unsigned 32-bit
multiplikation/division, `ldiv` og 32-bit skift. Alle aritmetiske resultater
passer. WLINK-maps viser `i4m`, `i4d` og `ldiv086` fra hver models DOS CRTL
(`clibs/clibm/clibc/clibl/clibh.lib`), så disse manglende aux-lib-injektioner
giver ikke linkgab på standard-driverstien. Skiftproben kompileres til inline
instruktioner/loops uden referencer til `__SHLD`, `__SHRD` eller `__SARD`;
derfor er der ikke belæg for at injicere disse objekter i cpm86-aux-libben.
De tre helpers' direkte ABI blev ikke testet separat. Se
`scratch/tmp/ow-cpm86-phase1-env/baseline.txt`.

## Related

- `bld/clib/cpm86/a/cstrtcpm.asm` — `_HShift db 12` linje ~87
- `bld/clib/cgsupp/a/pia.asm` — kilde
- `contrib/ravn/watcom-cpm86-libc/port/hshift.asm` — monolithic path
- [[project_owcc_cpm86_open_issues]]
