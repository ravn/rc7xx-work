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
!inject pia.obj         d16   ; __PIA/__PIS (huge far-pointer add/sub)
!inject ptc.obj         d16   ; __PTC (pointer-to-code conversions)
!inject pts.obj         d16   ; __PTS/__PTC (pointer compare/subtract)
```

Disse objekter kompileres som del af `msdos.086` cgsupp-bygget og genbruges.

## Manglende cgsupp-objekter

Kun 3 af ~30 cgsupp d16-objekter er injiceret. Resten (sard, shld, shrd, ldiv,
i4m, i4d, ...) mangler stadig fra aux-lib. Trackes i ravn/open-watcom-v2-ccpm86 #50.
`build-lib.sh` assembler i4m og i4d manuelt (tilstrækkelig for de fleste programmer).

## Related

- `bld/clib/cpm86/a/cstrtcpm.asm` — `_HShift db 12` linje ~87
- `bld/clib/cgsupp/a/pia.asm` — kilde
- `contrib/ravn/watcom-cpm86-libc/port/hshift.asm` — monolithic path
- [[project_owcc_cpm86_open_issues]]
