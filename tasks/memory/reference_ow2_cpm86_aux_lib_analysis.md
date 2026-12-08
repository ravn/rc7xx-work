---
name: reference_ow2_cpm86_aux_lib_analysis
description: Verificerede fund om OW2 issue #1699 feedback, bld/clib/_cpm drift vs port/, tinyio.h/clib d16 audit og macOS arm64 wmake build.
metadata:
  type: reference
---

Opsummering af verificerede tekniske fund (2026-12-07) omkring CP/M-86-porten i `open-watcom-v2`:

## 1. Upstream feedback (open-watcom/open-watcom-v2#1699, jmalak)
- **Kommentar #1:** Anbefaler et separat **auxiliary library** (`bld/clib/pc98`, `bld/clib/win10`, `bld/clib/doslfn` mønsteret), som linkes **før** OW CRTL så standardfunktioner overrides uden at ændre eksisterende DOS CRTL.
- **Kommentar #3:** OW understøtter ikke 8-bit arkitektur, men 16-bit CP/M-86 kan bruge OW. BDOS via `INT 0E0h` er OK når pakket som C-API via `#pragma aux` (som `tinyio.h`'s `_nTinyFCBDeleteFile`).

## 2. Drift mellem `bld/clib/_cpm/` og `contrib/ravn/watcom-cpm86-libc/port/`
- `bld/clib/_cpm/` var frosset ved `f8046a5fb0` (2026-08-21, kun `ms` small model).
- `contrib/ravn/watcom-cpm86-libc/port/` modtog 10 senere commits frem til `f827c25bde` (2026-09-08): BSS-nulstilling, 2 KB stack, `main()`-returværdi i `crt0`, `_fbdos` far-DS-sikring, CCP/M-86 BDOS fn 128 `M_ALLOC` farheap + OOM-detektion, konsol-stdin, stdout `^Z`-fix (#38), skip-close på R/O-filer, og 4 memory-modeller (`s/m/c/l`).
- `run-all-models.sh` (`PASS=34, FAIL=0, SKIP=2`) testede udelukkende `lib286/cpm86/` bygget fra `port/`, aldrig `bld/clib/_cpm/`.
- `bld/clib/_cpm/` + `bld/clib/library/cpm86.086/` + gammel `_cpm`-wiring blev fjernet på branch `cpm86-clean-cut` (`git diff upstream/master -- bld/clib` = tom).

## 3. Audit af `bld/watcom/h/tinyio.h` og `bld/clib` (`d16`)
- **`tinyio.h`** inkluderes af **123 filer i 16 `bld/`-projekter** (78 i `bld/clib`, 20 i `bld/trap`, 7 i `bld/wv`, 18 i 13 øvrige) og bruges af 4 targets (DOS16, DOS32, Win16, Win386) -> må ikke flyttes.
- **De 4 `|| defined(__CPM86__)`-ændringer** i `fmalloc.c`, `grownear.c`, `nheapmin.c`, `iob.c` var 100% døde under `sw_c_cpm86 = -bt=dos` (`diff -rq` på 16 præprocesserede `.i`-filer gav 0 forskelle).
- **`d16` clib-audit (1.124 objekter):** 11 rent agnostiske komponenter (390 objs) + ~560 agnostiske objs i de øvrige (bl.a. `cmain086`, `initrtns`, `initargv`, `errno`, `xiyi`, `stk086`, `crwd086`, `lseek`, `tell`, `filelen`, `eof`, `creat`, `close`). Kun ~68 filer (eksl. `_dos`/`doslfn`/`pc98`) rører DOS eller `tinyio.h` (94 `Tiny*`-kald).

## 4. Native macOS arm64 `wmake`-bygning og test-orakel
- `build/binbuild/wmake` er en Linux x86-64 ELF-binær fra Docker-build; native Mach-O arm64 tools ligger i `rel/armo64/`.
- Ethvert `bld/clib`-leaf bygges lokalt med:
  `export OWROOT=/Users/ravn/z80/open-watcom-v2 OWTOOLS=CLANG WATCOM=/Users/ravn/z80/open-watcom-v2/rel && . ./cmnvars.sh && export PATH=/Users/ravn/z80/open-watcom-v2/rel/armo64:$PATH && wmake cc=wcc as=wasm librarian=wlib`
- `emu2` (`/Users/ravn/z80/emu2-cpm86/emu2`) kan afvikle både CP/M-86 `.CMD` og MS-DOS 16-bit `.EXE`, så ændringer kan verificeres mod begge targets.
