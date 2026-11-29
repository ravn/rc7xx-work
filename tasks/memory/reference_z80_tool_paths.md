---
name: reference-z80-tool-paths
description: Full paths and canonical invocations for llvm-z80 / z88dk / test-runner / sweep — looked up repeatedly in sessions 60-70
metadata: 
  node_type: memory
  type: reference
  originSessionId: b20efbb1-10f2-452a-bfa2-432a9ba5a6a3
---

## Build & test tool paths

| Tool | Full path |
|---|---|
| cmake (ARM Mac, from CLion bundle) | `/Applications/CLion.app/Contents/bin/cmake/mac/aarch64/bin/cmake` |
| ninja (ARM Mac, from CLion bundle) | `/Applications/CLion.app/Contents/bin/ninja/mac/aarch64/ninja` |
| **ccache** (verified 2026-10-04) | `/Users/ravn/z80/ccache/build/ccache` |
| **PRIMARY testing: clang/llc/opt/lit (asserts)** | `/Users/ravn/z80/llvm-z80/build-macos-asserts/bin/` |
| build-macos (Release, no asserts — unused) | `/Users/ravn/z80/llvm-z80/build-macos/bin/clang` |
| llvm-nm | `/Users/ravn/z80/llvm-z80/build-macos-asserts/bin/llvm-nm` |
| z88dk-ticks (Z80 emulator for runtime verification) | `/Users/ravn/z80/z88dk/bin/z88dk-ticks` |
| zcc (z88dk C compiler driver) | `/Users/ravn/z80/z88dk/bin/zcc` |
| **ntvcm** (CP/M emulator for FILE* / stdio runtime tests, arm64 native) | `/Users/ravn/z80/ntvcm/ntvcm` |
| zmac (Z80 assembler) | `/Users/ravn/z80/rc700-gensmedet/zmac/bin/zmac` |
| ez80-clang (CEdev install, symlinked from z88dk/bin) | `/Users/ravn/z80/cedev-eval/CEdev/bin/ez80-clang` (symlink: `/Users/ravn/z80/z88dk/bin/ez80-clang`) |

### Rebuilding z88dk tools — use `make bin/<tool>` at workspace root

`make -C src/<tool>` builds in-place at `src/<tool>/<tool>` but does NOT install to `bin/`; the result is a stale `bin/<tool>` that silently reproduces the pre-edit behavior. Correct recipe: `make bin/zcc` (or `bin/z88dk-ticks`, etc.) from `/Users/ravn/z80/z88dk/`. Verify with `./bin/zcc 2>&1 | head -1` → shows `v<count>-<git-sha>-<date>`; the SHA should match your working branch head, not the base. Caveat: `src/config.h` (which embeds the SHA) is NOT auto-regenerated when git state changes — `rm src/config.h && make src/config.h` to refresh. See [[feedback_validate_full_feedback_loop]] for the general rule.

### Running CP/M runtime fixtures (`z88dk/test/clang/runtime_fileio_*.sh`)

Harnesses need `zcc` + `ntvcm` on PATH; the `-compiler=llvmz80` half locates
the clang binary via the **`LLVMZ80EXE`** env var (canonical route — no PATH
shim needed; zcc source `z88dk/src/zcc/zcc.c:349`). Wire it up per session:

```bash
export ZCCCFG=/Users/ravn/z80/z88dk/lib/config
export PATH="/Users/ravn/z80/z88dk/bin:/Users/ravn/z80/ntvcm:$PATH"
export LLVMZ80EXE=/Users/ravn/z80/llvm-z80/build-macos/bin/clang
sh z88dk/test/clang/runtime_fileio_qsort.sh    # NTVCM auto-found on PATH
```

(Fallback if you can't set the env var: put a binary literally named
`llvmz80-clang` on PATH, e.g. `ln -sf .../build-macos/bin/clang /tmp/llvmz80-clang`.)


NOT a brew machine.  No system clang/llc/opt to be confused for the llvm-z80 ones.

## Canonical invocations

### Build llvm-z80 (macOS ARM, native, no Docker)

```
NINJA=/Applications/CLion.app/Contents/bin/ninja/mac/aarch64/ninja
cd /Users/ravn/z80/llvm-z80
$NINJA -C build-macos clang llc opt        # both clang+llc per feedback_ninja_clang_llc_together
```

After backend changes ALWAYS rebuild clang+llc together (the clang symlink would otherwise reference stale libLLVM if you `ninja llc` alone).

### Asserts build — PRIMARY for all testing (2026-09-30)

**Use `build-macos-asserts/` for ALL testing and firmware builds** (lit, cargo test-runner, firmware, debug).
Assertions catch IR/MIR invariant violations early.

```
$NINJA -C build-macos-asserts clang llc opt FileCheck   # rebuild before testing
BUILD_DIR=../build-macos-asserts cargo run -- clang     # runtime tests
build-macos-asserts/bin/llvm-lit llvm/test/CodeGen/Z80/ # lit
```

### zcc with the llvmz80 backend (ravn/llvm-z80 GlobalISel clang)

`zcc -compiler=llvmz80` looks for a binary named **`llvmz80-clang`** on PATH,
overridable with the **`LLVMZ80EXE`** env var (env wins).  There is no
`llvmz80-clang` on this machine, so point `LLVMZ80EXE` at the native build's
clang:

```
export PATH=/Users/ravn/z80/z88dk/bin:$PATH
export ZCCCFG=/Users/ravn/z80/z88dk/lib/config
export LLVMZ80EXE=/Users/ravn/z80/llvm-z80/build-macos/bin/clang
zcc +cpm -subtype=rc700 -compiler=llvmz80 -O2 file.c -o out -create-app
```

Without `LLVMZ80EXE` set it fails with `sh: llvmz80-clang: command not found`.
The other two z88dk C compilers need no such env: `zcc +cpm -subtype=rc700`
(default sccz80) and `... -compiler=sdcc -SO2 ...`.  For `double`/`float`/`%f`
programs add `--math32` to select the z88dk math32 runtime. On the current
`z80-unknown-none-z88dk` path, float calls go directly to existing
`cm32_sdcc_*` entries; no `llvmz80_fmath.lib` bridge is linked. The old
`LLVMZ80RTLIB` softfloat archive is retired (ravn/z88dk#44). The results here
must use the current z88dk 2.5 development line, not the pinned 2.4 image.


### SDCC runtime assembler/archiver — native, no Docker (since 2026-06-30)

The z80 runtime build (`z80_rt.a`/`z80_rt.lib`) only needs `sdasz80` + `sdar`
(plus native `llvm-ar`).  Native arm64 SDCC binaries live in
`/Users/ravn/z80/z88dk/src/sdcc-build/bin/` (`sdasz80`, `sdar`, `sdld`,
`makebin`, `sdcc`; V02.00).  The shims `~/.local/bin/{sdasz80,sdar}` were
repointed from the `sdcc-tools` Docker image to those native binaries — runtime
rebuilds now take ~10 s with no Docker.  Each shim keeps the old `docker run`
line commented as a fallback.  (Docker `sdcc-tools` image is still buildable —
`FROM ubuntu:24.04 + apt install sdcc binutils`, `--platform linux/amd64` — but
no longer needed for runtime builds.)  cmake glob `file(GLOB RT_SOURCES
*.asm)` in `llvm/lib/Target/Z80/CMakeLists.txt` auto-picks new runtime `.asm`
files after a `cmake build-macos` reconfigure.

**ccache** is active in `build-macos-asserts`: both CMakeCache's
`CCACHE_PROGRAM` and the generated Ninja compile rules point to
`/Users/ravn/z80/ccache/build/ccache` (verified 2026-10-04).
The obsolete `ccache/install/` copy was removed during artifact cleanup.
Ensure the build binary is on PATH before cmake configure:
`export PATH="/Users/ravn/z80/ccache/build:$PATH"`.

**Build size (for progress estimation, 2026-05-26):** a from-scratch `ninja clang llc`
is **~2897 ninja edges / ~2992 object files** (full Release build of clang+lld+llc).
So `[N/2897]` in ninja output tells you how far along.  Incremental relink after a
single backend `.cpp` change is ~2 min; from-scratch is much longer (the long tail is
LINKING the big static libs + executables, during which the .o count plateaus near the
top — don't mistake a stalled .o count for a hung build, check `pgrep ninja`).

### Asserts build — PRIMARY for everything (2026-09-30)

`build-macos-asserts/` is the **only** build used for testing, firmware, and debug.
`-mllvm -debug-only=<pass>`, `-mllvm -stats`, and assertion checks all work here.
`build-macos/` (Release, no asserts) is no longer used day-to-day.

To configure `build-macos-asserts/` from scratch:
```
CM=/Applications/CLion.app/Contents/bin/cmake/mac/aarch64/bin/cmake
NINJA=/Applications/CLion.app/Contents/bin/ninja/mac/aarch64/ninja
cd /Users/ravn/z80/llvm-z80
$CM -C clang/cmake/caches/Z80.cmake -G Ninja -S llvm -B build-macos-asserts \
  -DCMAKE_MAKE_PROGRAM=$NINJA -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DLLVM_ENABLE_ASSERTIONS=ON -DLLVM_ENABLE_DUMP=ON
$NINJA -C build-macos-asserts clang llc
```

Asserts build is for `-debug-only=<DEBUG_TYPE>`, `-stats`, and assert-fires-at-the-pass
during miscompile hunts.  These flags need `-mllvm`-prefix from clang (e.g.
`-mllvm -debug-only=machine-cse`).

### Run a single lit test

```
build-macos/bin/llvm-lit -v llvm/test/Transforms/AggressiveInstCombine/some-test.ll
```

Run the Z80 suite + a transforms suite together:
```
build-macos/bin/llvm-lit llvm/test/CodeGen/Z80/ llvm/test/Transforms/AggressiveInstCombine/
```

### Runtime-oracle tier: `z80-test/` (test-runner er fjernet)

Se `reference_z80_test_tiers.md` for den målte, nuværende invocation. Kort:

```
cd /Users/ravn/z80/llvm-z80
PATH="/Users/ravn/z80/z88dk/bin:$PATH" \
  build-macos-asserts/bin/llvm-lit build-macos-asserts/tools/z80-test/e2e/z80-Os-elf
```

Historisk (OBS: overstreget af upstream `b1f93c6d521c` "[Z80] Migrate the
test-runner to lit (#121)", 2026-10-19 — cratet findes ikke på disk mere):
det Rust-baserede test-runner lå i `llvm-z80/z80-utils/test-runner`, brugte
`BUILD_DIR`-override (default var `../build`, ikke `../build-macos`) +
`z88dk-ticks` på PATH, og havde subsets `clang` / `llc` / `sdcc` / `bench`.
`llvm-z80/z80-utils/` indeholder i dag kun `elf2rel/`, `rel2elf/` og
`scripts/make-release.sh`; `/Users/ravn/z80/z80-utils/test-runner/testcases/`
står tilbage som ugit-trackede fixtures.

### AES corpus sweep

```
cd /Users/ravn/z80/rc700-gensmedet/tasks/aes256-corpus
make clean && make sweep_clang        # clang side only, ~2 min
make sweep                            # clang + sdcc, ~4 min
make sizes                            # just print 4-variant binary sizes
```

The Makefile already pins `CLANG = /Users/ravn/z80/llvm-z80/build-macos/bin/clang` and uses Docker for zsdcc.  `make clean` is mandatory before re-sweep — make doesn't track the compiler binary as a build dependency.

### A/B a compiler patch against baseline

**FIRST check `rc700-gensmedet/tasks/aes256-corpus/baselines.md`** — it
records test-runner pass-counts and sweep numbers for recent llvm-z80
commits.  If the baseline you need is already there, you don't have to
stash + rebuild to re-derive it.  Update that file whenever a llvm-z80
commit moves the numbers.

Per [[feedback_ab_before_blaming_test_runner]]:

```
cd /Users/ravn/z80/llvm-z80
git stash
$NINJA -C build-macos clang llc                                       # stock
cd /path/to/test                                                        # rerun the failing thing
# capture pre-patch numbers
cd /Users/ravn/z80/llvm-z80
git stash pop
$NINJA -C build-macos clang llc                                       # patched
# rerun, compare
```

Always `git stash pop` before committing.

## Memory-rule pointers

Related rules already in memory (don't duplicate, just cross-reference):
- [[reference_build_binaries]] — same content, briefer
- [[feedback_ninja_clang_llc_together]] — why clang+llc together after backend changes
- [[feedback_check_memory_for_builds]] — always check this memory before guessing
