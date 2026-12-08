# Plan: Pure CP/M-86 Auxiliary Override Library (`bld/clib/cpm86/`)

Status: ACTIVE on branch `cpm86-aux-lib` in `open-watcom-v2`.

## Why this pivot
- Upstream maintainer (`jmalak` in `open-watcom/open-watcom-v2#1699`) explicitly recommended an auxiliary library (`bld/clib/pc98`, `bld/clib/win10`, `bld/clib/doslfn` pattern) linked BEFORE OW's CRTL + `#pragma aux` wrappers for BDOS `INT 0E0h`.
- Auditing `bld/watcom/h/tinyio.h` showed 123 files across 16 `bld/` projects include it across 4 targets; touching `tinyio.h` or 18 `objects.mif` files without maintainer buy-in goes against #1699's guidance.
- Old `bld/clib/_cpm/` was frozen at 2026-08-21 (`f8046a5fb0`, small-model only) and removed cleanly on `cpm86-clean-cut`.

## Design (`cpm86-aux-lib` branch)
1. **Zero changes to existing CRTL / `tinyio.h`**: `git diff upstream/master -- bld/clib ':!bld/clib/cpm86*' ':!bld/clib/builder.ctl'` stays empty.
2. **Exact `pc98` / `win10` build pattern**:
   - `bld/clib/cpm86.mif` (`base_libname = cpm86`, includes `mklib.mif`)
   - `bld/clib/cpm86/library/msdos.086/{ms,mm,mc,ml,mh}/makefile` -> builds `cpm86s.lib`, `cpm86m.lib`, `cpm86c.lib`, `cpm86l.lib`, `cpm86h.lib` (installed to `rel/lib286/cpm86/`).
   - `bld/clib/cpm86/objects.mif` + `h/tinycpm.h` (`#pragma aux` BDOS `INT 0E0h` incl. `_fbdos` far-DS).
   - Minimal modular C/ASM overrides carrying verified fixes from `contrib/ravn/watcom-cpm86-libc/port/`: `cstrtcpm.asm` (5-model, BSS-zero, 2 KB stack, `__GETDS`, `__InitRtns` + `__CMain`, exit code in `DL`, no hardcoded `"UNZIP"`), `sbrkcpm.c`, `farheap.c` + `fhend.asm` (`FAR_END`-sentinel efter alle `FAR_DATA`/`FAR_BSS`, BDOS 128 + Extra fallback, `halloc`/`hfree`), `fcbio.c` + `filecpm.c` (using OW's `handleio` for `lseek`/`tell`/`filelength`/`creat`/`close`, plus `_eof()` override), `direntcpm.c` (`opendir`/`readdir`/`rewinddir`/`closedir` via BDOS `F_SFIRST`/`F_SNEXT`), `gtctmcpm.c`, `clockcpm.c` (BDOS `clock()` via `__getctime()`), `abortcpm.c` (`signal()`/`raise()`/`abort()`), `setenvcpm.c` (`__setenvp()`/`__freeenvp()` til tom environment-tabel), `envcpm.c`, `fpsoft086.asm`, `fesoft.c`.
   - `bld/clib/builder.ctl`: 5 `<CCCMD>` lines installing `cpm86{s,m,c,l,h}.lib` into `<OWRELROOT>/lib286/cpm86/`.
3. **Toolchain-wiring (`wcc` + `wlink`)**:
   - `wcc -bt=cpm86` sætter soft-float (`-fpc`) som default FPU-model og emitter `cpm86<m>` (`AUXLIB_Name`, prioritet `'6'`) før `math<m>` (`'5'`) og `clib<m>` (`'1'`).
   - `bld/wl/lnk/specs.sp`: `system begin cpm86` bruger `lib286`, `lib286/cpm86`, `lib286/dos`.
4. **Verification gate**:
   - All 5 models (`s/m/c/l/h`) pass the 9 core tests (`heap`, `stdio`, `float`, `math`, `fltfmt`, `scanf`, `conin`, `disk`, `dirent`) plus >64 KB `hugetest` (`-mh`, static `__huge` + `halloc`/`hfree`) via `wcc -bt=cpm86` + `wlink system cpm86` without manual `-fpc` or `library` flags (46/46 PASS, LEAKS=0).
   - Automated `.map` DOS-leak check confirms ZERO DOS `INT 21h` / `8087` modules are pulled and `cpm86/cpm86<m>.lib` + `dos/clib<m>.lib` are used.
   - `wcl -bcl=cpm86` smoke tests (`stdio`, `math`) and control MS-DOS `.EXE` runs in `emu2` pass against `rel/lib286/dos/clibs.lib`.
   - Open Watcom `bld/clibtest/` (29 portable/DOS tests run in `emu2` `-ms`): `PASS=23` (`cgsupp`, `char`, `environ`, `fmtint`, `fmttest`, `heap`, `intel`, `intmath`, `mbyte`, `memory`, `misc`, `safefmt`, `safeio`, `safembyt`, `safesrch`, `safestr`, `safwstr`, `safwtime`, `search`, `startup`, `streamio`, `string`, `time`), `SKIP=2` N/A on CP/M-86 (`direct`: no subdirs, `process`: no spawn/exec; plus `_dos`, `bios`, `ntthrd`, `os2thrd`), `FAIL=4` pending follow-up (`handleio`, `file`, `safefile`, `heap2`). `environ`, `misc` og `time` ogsa verificeret PASS under `-ml` i `emu2`.

## Gemt / udskudt til senere
- **Kommandolinje-redirection (`<IN >OUT`):** Overført fra `contrib/ravn/watcom-cpm86-libc/port/cominit.c` (+ `__apply_redirection` hook i startup + test mod `contrib/ravn/watcom-cpm86-libc/test/redirtest.c` under `emu2`). Ikke bygget i `bld/clib/cpm86/` endnu.
- **C++ runtime (`wpp`, `crt0cpp.asm`, `cpprt.c`, `ehsupp.c`) samt CI/dokumentation (`docker-cpm86.yml`, `run-all-models.sh`, `docs/doc/cg/cplibr.gml`).**
