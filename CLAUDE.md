# CLAUDE.md

Guidance for Claude Code when working in this repository.

## ⛔ TOP-PRIORITY HARD RULE — never search outside the workspace

**Before EVERY `find`, `ls`, `glob`, `grep`, `mdfind`, `locate`, or agent search: read the path. If it does NOT start with `/Users/ravn/z80/` (macbook) or `/home/ravn/z80/` (sonnyboy), STOP. Ask the user. Do NOT run the command.**

This includes "parallel just in case" broad searches — they walk iCloud-synced dirs and force-download every offloaded file, costing real bandwidth/disk regardless of whether anyone reads the result. Four documented incidents (2026-04-21/05-09/06-10/06-14) — see `tasks/memory/feedback_no_home_search.md`. Further violations are a session-ending failure of trust. If a workspace-internal lookup returns nothing, **ask the user where the file lives** — never "search wider."

## ⛔ TOP-PRIORITY HARD RULE — never invoke MAME binaries directly

**Never invoke `mame`, `rc702test`, `regnecentralen`, or `regnecentralend` directly from the shell — no exceptions, not even for quick checks, `--help`, or inline Lua scripts.** All MAME interaction MUST go through:
1. Makefile targets (`make mame`, `make cpnos-polypascal-test`, `make mame-test`), or
2. The project launcher script `rc700-gensmedet/scripts/mame_capture.sh` (or a dedicated wrapper script) that enforces `-window`, `-seconds_to_run N`, `-skip_gameinfo`, and `-sound none`.

Calling MAME binaries raw defaults to fullscreen exclusive mode with SDL input-grab on macOS, capturing mouse and keyboard and halting indefinitely on modal ROM warnings, which completely locks the user's desktop and forces a hard reboot (freeze incident 2026-10-19).

## ⛔ TOP-PRIORITY HARD RULE — read memory at every session start (incl. resumed/compacted)

**Durable rules, preferences, and lessons live in `tasks/memory/` (index: `tasks/memory/MEMORY.md`). Read `MEMORY.md` at the start of EVERY session — including a session that resumes from a context-compaction summary or `/compact`; treat resumed context as a brand-new session. On the first turn of a resumed session, grep `tasks/memory/` for the task's domain nouns BEFORE the first investigative tool call. A handoff summary's next-steps NEVER substitute for this read. This rule is also enforced as the project skill `session-start-memory` (.claude/skills/), which the harness surfaces as a mandatory first action — invoke it at session start.** (migrated out of `~/.claude/` 2026-05-28, so it is no longer auto-injected — the read is honor-system and has been skipped with costly re-derivation; incidents logged in `feedback_check_memory_before_coding.md`). To record a durable note: add a file under `tasks/memory/` + a one-line index entry in `MEMORY.md`. **Never write to `~/.claude/`** — that harness default is OVERRIDDEN.

## Project Goal

Optimize the Z80 backend of ravn/llvm-z80 (a GlobalISel LLVM fork) to match/beat SDCC code density. Test against RC700 PROM/BIOS sources in rc700-gensmedet.

**Direction (user 2026-06-03):** the four RC702 firmware components — **rcbios, autoload-in-c, CP/NET, cpnos** — are the production deliverables this compiler work serves. All four *work*; the goal is to bring them to **finished** (no known bugs, clear docs, oracle coverage, headroom). Bias priorities toward items that advance one of these four. See `tasks/memory/project_finishing_firmware_components.md`.

## Current State (headline)

clang beats SDCC on all production targets and dominates the AES corpus. Cheap codegen/regalloc levers are exhausted (dominant residual waste is ISA-fundamental); remaining high-value compiler work is upstream-submission packaging.

Sizes (refreshed dates noted; re-verify MAME boot after any code change):
- **autoload PROM** (clang/llvm-z80, ZX0): 2018 B / 2048 B cap (30 B free, 2026-11-18). **Hardware-verified PASS** — stable display, CP/M boot from diskette confirmed on real RC702. Burn artifact: `autoload-in-c/ROA375_llvm-z80_2026-11-18_07e6366_v2.bin`. **Hard-capped at 2 KB** (no A11 bridge on user's HW — `project_rc702_2kb_prom_hard_limit`). Key fix: VRTC ISR must `in a,(0x01)` (8275 status) not `in a,(0x0c)` (CTC ch0) — see `tasks/memory/feedback_8275_status_read_in_vrtc_isr.md`.
- **BIOS**: clang 5462 B vs SDCC 6091 B (−629 B / ~10.3%, 2026-06-15).
- **cpnos-in-c PROM1-only line program**: clang {PIO+SIO} dual 2014 B / 2048 B (34 B free, 2026-06-28). **PIO (pio-irq) is the verified/recommended transport** (Makefile default). **SIO PARKED 2026-07-07** — deterministic mod-2 pass/fail flake, intrinsic to SIO not MAME (`cpnos-in-c/tasks/KNOWN_ISSUE_polypascal_alternation_2026-07-07.md`). SDCC 2151 B / 4 KB MAME-only. Build: `cd cpnos-in-c && make prom1-lineprog COMPILER={clang,sdcc}`.
- **AES-256 corpus** (`rc700-gensmedet/tasks/aes256-corpus`): `09_Oz_prod_like` clang −22% size / +51% slower vs zsdcc. Size win intact; speed gap accepted, off critical path — `[[project_aes_kr_speed_gap_accepted]]`.
- **Z80 lit suite**: 164 PASS + 6 XFAIL, CI green. Two-tier CI: `build-and-lit` + `runtime-tests`; production verifier-clean via `z80-utils/test-runner/scripts/verify-production.sh`.

Durable facts:
- **Compiler intrinsics/attributes** (#42/#4) — **llvm-z80 er parkeret pr. 2026-11-22 ved `park-2026-11-22` (`8c496ca6d6f4`, se `llvm-z80/HANDOFF.md`)**. Upstream-PRs er opgivet; alt arbejde er konsolideret i ravn/llvm-z80-codedensity. Den parkerede version indeholder samtlige 17 reimpl-optimeringer og packet-parser-codegen forbedringer. Intrinsics findes på gren `s4/z80-clang-builtins` (og tag `archive/fw-intrinsics-adca219`). Firmware-headers har `__has_builtin`-fallback til inline asm, og `cpnos-in-c` bygger verificeret rent mod denne toolchain. Tidligere pinned baseline `da06bcd8acc2` er arkiveret som tag `archive/root-pin-da06bcd`.
- **SW1 bit allocation** (canonical: `rc700-gensmedet/docs/SW1_BIT_MAP.md`): bit 0 (S01) console mode (rcbios+cpnos); bit 1 (S02) PROM1 lineprog enable (autoload); bit 2 (S03) CP/NET transport PIO/SIO (cpnos + rcbios SNIOS). Default DIPs (S03=On=0) route to PIO.
- **rcbios CP/NET SNIOS dedicated SIO and PIO variants**: `SNIOSSIO.SPR` (3 pages / 768 B, 47.0 KB TPA, +512 B gain) and `SNIOSPIO.SPR` (4 pages / 1024 B, 46.75 KB TPA). Startup banner prints timestamp + git SHA. Automated disk preparation via `cpnet/prepare_interactive_disk.py` with `0:$$$.SUB` (binary reverse records for CCP auto-execution) and `0:AUTO.SUB` (CRLF text). Headless roundtrip verification via `cpnet/chksum_roundtrip_test.sh`. MAME z80pio fix in ravn/mame-rc702-rc759-rc750 `2eb88cea` (upstream candidate ravn/mame-rc702-rc759-rc750#13).
- **IX allocatable when !hasFP, IY reserved by default** (un-reserved IX enabled on branch reimpl 2026-11-15; getLargestLegalSuperClass fix via hasSuperClassEq; RELOAD_ANY16 for stack pointer args; reference_ix_allocatable_pointer_2026_11_15.md). IY unreserve worth ~0 on production (re-measured 2026-07-14); #23 Phase 2 cost-tier split PARKED (`llvm-z80/tasks/plan-z80-cost-model-refinement-2026-06-08.md`).
- **MAME**: `rc702sem702` machine = rc702 clone with SEM702 RAM-backed chargen (ports 0xD1/D2/D3). rc702 col-80 fix `set_size(560,...)` (ravn/mame-rc702-rc759-rc750@035d29086bf). Video capture via `scripts/mame_capture.sh` → `scratch/mame-videos/`.
- **PARKED**: two-PROM build (2026-05-17), cpnos-in-asm (2026-05-17, superseded by cpnos-in-c), cpnos PIO→INIR #115 (2026-06-14, needs physical HW — `cpnos-in-c/tasks/PIO_INIR_PARKED.md`). Sole production topology: autoload-in-c (ROA375, PROM 0) + cpnos-in-c PROM1-only (PROM 1).

## Canonical Plan

- Master roadmap: `llvm-z80/tasks/roadmap-to-maturity.md`; overlay `llvm-z80/tasks/plan-2026-05-03-structural.md`.
- Strategic frame: bring `llvm-z80/llvm-z80` (active fork-of-record, owner @zlfn) to maturity collaboratively; official LLVM upstream is long-term.
- **Phase status**: Foundation + Correctness sweep DONE; Cluster A regalloc complete. **Correctness gate CLEARED** — no open miscompiles. Remaining pre-upstream work is **packaging, not fixing**.
- **Upstream filing queue** (staged for llvm/llvm-project): `llvm-z80/tasks/upstream-filing-queue.md`. All filings require per-filing explanation + explicit go-ahead (`feedback_explain_before_filing`); generic-LLVM bugs route to llvm/llvm-project, never the fork (`feedback_upstream_routing_two_targets`).
- **Indexes**: coherence map `llvm-z80/tasks/upstream-coherence-map-2026-05-22.md`; execution plan `llvm-z80/tasks/execution-plan-2026-05-22.md`; known-suboptimal-codegen index `llvm-z80/tasks/known-suboptimal-codegen.md` (add an entry when a new "should be better" pattern surfaces).

## Session History

Detailed session-by-session log: `rc700-gensmedet/tasks/timeline.md`. Per-session summaries: `llvm-z80/tasks/session*-summary.md` and `rc700-gensmedet/cpnos-rom/tasks/`. Notable: **#77 upstream PR #17 RETRACTED 2026-06-05** (@zlfn: contributors must explain their contributions) — spawned `feedback_explain_before_filing` + the two-target routing rule.

## Workspace Layout

Root is per-host (`/Users/ravn/z80/` macbook, `/home/ravn/z80/` sonnyboy):
- `llvm-z80/` — LLVM/clang fork with Z80 backend (github.com/ravn/llvm-z80)
- `rc700-gensmedet/` — RC700 CP/M system sources (github.com/ravn/rc700-gensmedet)
  - `autoload-in-c/` — ROA375 boot PROM in C (production, PROM 0)
  - `rcbios-in-c/` — CP/M BIOS in C
  - `cpnos-in-c/` — CP/NOS slave PROM1-only line program (production, PROM 1)
  - `cpnos-rom/`, `cpnos-in-asm/` — parked predecessors
  - `z88dk/` — **RETIRED 2026-08-10.** Was a pinned prebuilt stock z88dk 2.4 (479 MB unzip of `z88dk-osx-2.4.zip`). Deleted; SDCC builds now run through the **`z88dk:2.4` Docker image** (pull `z88dk/z88dk:2.4` + `docker tag ... z88dk:2.4`, or build from the fork per `rc700-gensmedet/docs/z88dk_docker_rebuild.md`). Only the `z88dk:2.4` Docker image ships the classic `sdcc_iy/z80.lib`; newer official images (`latest`/nightlies) do NOT, so stay pinned to `2.4`. Makefiles auto-select Docker when no native z88dk with `sdcc_iy/z80.lib` is present.
- `z88dk/` — the **development fork** (github.com/ravn/z88dk, own repo). Native clang integration uses existing runtime entries, headers and `test/llvmz80/`; the old `libsrc/l/llvmz80/` bridge directory is gone. Built from source. The sole on-disk z88dk tree in the workspace now (classic sccz80 + zx0 + clang integration); it does NOT ship the classic `sdcc_iy/z80.lib` — that lives only in the Docker image.

The autoload Makefile references `LLVM_Z80` via `$(CURDIR)/../../llvm-z80`.

## Build Commands

### Toolchain builds (from workspace root — uses ccache + Ninja, auto-detects host)
```bash
make toolchain            # Build native LLVM-Z80 toolchain (clang, llc, lld, llvm-nm, llvm-objcopy, llvm-objdump)
make -C z88dk all         # Build native z88dk tools with ccache
```

### Firmware builds (each component: `make help` lists its real targets)
The native llvm-z80 toolchain is **auto-detected** in every firmware Makefile
(`$(firstword $(wildcard .../build-linux/bin .../build-macos-asserts/bin .../build/bin))`)
— no `LLVM_Z80=` or path args needed on any host. Run `make help` in a component
dir for the authoritative target list.

```bash
# autoload-in-c/  (ROA375 boot PROM, PROM 0)
make prom                 # clang PROM (COMPILER=clang default) -> clang/prom.clang.bin  [2 KB cap]
make prom COMPILER=sdcc   # SDCC PROM -> sdcc/prom.bin                                    [4 KB, MAME-only]
make mame                 # build PROM + boot-test in MAME
make clang_asm            # show clang assembly

# cpnos-in-c/  (CP/NOS slave PROM1-only line program, PROM 1)
make prom1-lineprog COMPILER=clang   # production PROM1 line program (PIO transport default)
make cpnos-polypascal-test           # full-stack MP/M + slave + PolyPascal boot test

# rcbios-in-c/  (CP/M BIOS in C)
make bios                 # build BIOS (clang)
make mame-test            # boot-test in MAME (rcbios standalone)
```
Note: the old `make clang` / `make clang_prom` names never existed here; the
clang build is `make prom` (autoload) — COMPILER defaults to clang.

### Tests

**Canonical test aggregators (run from workspace root):**
```bash
./run-llvmz80-tests.sh              # clang C value suite (all opt levels) + lit tests
./run-z88dk-tests.sh                # z88dk + llvmz80 integration suite
./tasks/tools/run-all-tests.sh fast # lit + z88dk integration (~1 min)
./tasks/tools/run-all-tests.sh      # full workspace test suite (lit, runtime oracle, z88dk)
```

Use `build-macos-asserts` (macOS) or `build-linux` (Linux) for all testing and firmware builds.
Always ensure `TOOLS` (`clang`, `llc`, `lld`, `llvm-nm`, `llvm-objcopy`, `opt`, `FileCheck`) are rebuilt via `make toolchain`.

```bash
# Standalone direct tool invocations (if not using the runners above):
llvm-lit llvm/test/CodeGen/Z80/                           # LLVM lit
cd z80-utils/test-runner && cargo run -- clang            # runtime tests
```

## Architecture

GlobalISel backend (not SelectionDAG). Key files:
- `Z80InstructionSelector.cpp` — instruction selection (largest)
- `Z80LateOptimization.cpp` — peephole opts (most modified)
- `Z80ExpandPseudo.cpp` — post-RA pseudo expansion
- `Z80CallLowering.cpp` — sdcccall(0/1) calling conventions
- `Z80LegalizerInfo.cpp` — legalization; `Z80RegisterBankInfo.cpp` — reg bank selection

PROM build: `--target=z80 -Os` with `+static-frame` (BSS locals via `-ffreestanding`) + `+shadow-regs` (EXX for ISRs), linked with `ld.lld` via custom linker script.

## Code Density (BIOS)

clang BIOS 5462 B vs SDCC 6091 B. Remaining clang waste is **ISA-fundamental** (8-bit memory is A-only → BSS-via-A + A-shuttle moves irreducible without #172-class machinery; all approaches so far net negative). cpnos is near-optimal. Dominant cause: BSS load/store traffic (30–48% of large functions). Full per-function profile: `rc700-gensmedet/tasks/timeline.md`.

## Key Z80 Optimization Patterns (from SDCC)

- **DJNZ** for `do {} while(--n)` (2 B vs 4) · **LDIR/LDDR** for memcpy/memset
- **CP (HL)** direct memory compare · **BIT n,A** single-bit test
- **ADD HL,HL** 16-bit left shift · **EX DE,HL** register swap (destroys both)
- **SBC A,A** to materialize carry as 0x00/0xFF

## C Language Standard

Sources use **C23 features that work in both clang and z88dk zsdcc 4.5.0**.
- Works in both: `true`/`false`, `nullptr`, `_Bool`, `_Static_assert`, `__typeof`/`typeof`, `0b` literals, designated initializers, for-loop decls, `#embed`.
- NOT in zsdcc: `constexpr`, `[[attributes]]` (use `__attribute__`), digit separators, `typeof` in expressions.

**How `-std` is set on the clang path (three routes):**
- **Production firmware drives clang directly** (`--target=z80 ... -std=c23`) — authoritative, already C23.
- **`zcc +cpm -compiler=llvmz80`**: hardcodes `-std` in `src/zcc/zcc.c`; **default `gnu23`** (2026-08-06). Override per build with `-Cg-std=<std>` (clang honours the LAST `-std`). The driver selects `z80-unknown-none-z88dk`; the compiler target defaults to `sdcccall(0)` without a driver-injected convention flag. Float libcalls use native math32 lowering, not the historical `-z80-float-sdcccall0`/fmath-bridge route. Use `--math32` to select the library (`-lm` also selects it on the current z88dk 2.5 development line). See `[[project_llvmz80_bridge_elimination]]` and `[[feedback_use_math32_flag]]`.
- **Bare `clang --target=z80`** (no `-std`): default `gnu17`, lacks C23 keywords.

**GCC builtins operate on 16-bit `int` here — never assume 32-bit.** `__builtin_clz`/`ctz`/`popcount`/`ffs` count over **16 bits**; `__builtin_*_overflow`/`bswap` follow 16-bit `int`. Before relying on a width-sensitive builtin (or a flag routing to one), verify operand width in emitted asm. This caused ravn/llvm-z80#273 (`-DSOFTFLOAT_BUILTIN_CLZ` → 16-bit clz → every `(double)int` corrupt); fixed by width-matching the builtin (`__builtin_clzl` for 32-bit clz) in `opts-GCC.h`, NOT a backend change. Corollary: a runtime closure isn't verified until every entry point runs AND its result is observed **losslessly** (a lossy `(long)` cast hid the 2¹⁶ error).

## Environment

- Docker for SDCC. **No brew** — never use or suggest it.
- Native LLVM-Z80 clang at `llvm-z80/build-macos/bin/` (`make toolchain`) on macbook; per-host paths in `tasks/memory/reference_z80_tool_paths.md` + `reference_host_sonnyboy.md`.
- z88dk via Docker (do not rebuild from source). CLion as IDE. MAME for HW emulation.
- **Never create pull requests unless explicitly told.**
- **Always `--no-ff` for git merges.**
- **Only push to origin at merges.** Commit locally freely; push only at merge points (feature→main, `--no-ff`) or when asked. Exception: the workspace repo is commit-pushed at the end of every working segment (cross-machine rule).
- **Keep GitHub Actions green.** Run lit/checks locally BEFORE committing; after any merge/push check `gh run list`/`view` and fix failures promptly. Z80 CI = `.github/workflows/z80-ci.yml`.
- **Run both test tiers before and after any compiler merge or branch merge** (2026-09-30 incident: `upstream-div-fast-o3` merge silently regressed zlfn's G_SDIVREM fix because only lit was run, not the cargo runtime suite): `build-macos-asserts/bin/llvm-lit llvm/test/CodeGen/Z80/` **and** `cd z80-utils && BUILD_DIR=../build-macos-asserts cargo run -- clang`. Lit catches codegen structure; cargo catches runtime correctness. Neither alone is sufficient.

## Workflow

- Record all user prompts in `tasks/prompts.md`. Plan in `tasks/todo.md`, lessons in `tasks/lessons.md`.
- Think out loud. Never apologize. Be concise and accurate.
- **Plan before non-trivial tasks** (Claude Code: plan mode; Copilot CLI:
  maintain the plan as sql todos or in `tasks/todo.md` — same rule, and
  re-plan if things go sideways). Verify changes (tests, MAME boot) before marking done.
- **Persistent memory lives in the project, never `~/.claude/`** — confirm the destination is inside this project before recording any durable note.
- **Whenever you modify the compiler, always add a lit test** (in `llvm/test/CodeGen/Z80/`) pinning the instruction sequence with FileCheck — it is the CI-gated proof. If correctness is only observable at runtime, ALSO add a test-runner fixture (`z80-utils/test-runner/testcases/clang/*.c`, `/* expect 0xNNNN */`) — it complements, never replaces, the lit test.

## Reverse-engineering toolchains (ASM86 / emu2 / PROM-orakler)

Reglerne for dette arbejde ligger i `tasks/memory/feedback_two_error_spaces_and_measured_proxies.md`
og `tasks/memory/reference_asm86_emu2_dialect.md`. De tre der vejer tungest:

- **Et `DB`-fald (blind PROM-kopi) må ikke bruges uden begrundelse per byte:** enten er
  indholdet *data*, eller også skal der stå den **målte** fejlgrund (ERROR NO fra ASM86)
  for at værktøjet ikke kan skrive den. Et fald er ellers **ikke** neutralt — det
  kopierer PROM-bytene og gør fejl i de *opslåede værdier* (labeler, EQU) fuldstændig
  usynlige. Det sås da otte hop-DB'er blev til rigtige instruktioner og afslørede 21
  DATA-labeler med forkerte adresser.
- **Kør oraklerne efter hvert fjernet fald**, og kør oraklet på den *færdige* kilde (med
  alle data-arkiver inkluderet), før du fjerner flere fald. Et orakel der kører på en
  anden kilde end den produktet bygges fra er ikke et orakel.
- **Den assembler der skal generere produktet er dommeren**; en uafhængig dekoder
  (capstone `CS_MODE_16`) er et **modtilbud** der skal bruges til at falsificere egne
  teser — ikke til at overprøve dommeren. At ASM86 giver ERROR 21 på `FF /3` betyder at
  formen ikke findes i ASM86, ikke at ASM86 er forkert. Mål værktøjets dialekt færdig
  (tabel over kildens instruktionssynder → hvad værktøjet magter) **før** du ændrer
  enkoderen.

## Known Bugs in llvm-z80

- **hasFP=false has a runtime bug** (parked).

Recently fixed (full writeups in the cited files; kept as pointers):
- `(double)int` / `__floatsisf` was NOT a backend bug — it was a SoftFloat clz-width config issue (ravn/llvm-z80#273, FIXED 2026-07-21). See C Language Standard above. (The former `llvmz80-softfloat/` tree that hosted the writeup has since been retired, ravn/z88dk#44.)
- Textual `-S` out-of-range `jr cc` — VAR-shift & other expanding `Z80Pseudo`s sized 0 in `getInstSizeInBytes` (ravn/llvm-z80#267, FIXED 2026-07-20/21). Systemic class + drift guard `-z80-verify-inline-runtime-size`; see `tasks/memory/issue267_pseudo_undersize_class.md`. (A separate fmt64@-O2 failure was our z88dk `bridge_postproc.sh` `jr→jp` rewrite, removed.)
- sret copied to wrong dest from an sret-returning call (`cf6c78afd775`, ravn/llvm-z80#268 CLOSED); sret setup skipped for no-arg >4-byte returns (`74378e7a78cc`, #274 CLOSED).
- Bare pair inline-asm constraints (`"hl"` etc.) crashed IRTranslator — `Z80TargetInfo::convertConstraint` rewrites to braced form.

## Z80 port I/O

- Do not assume `address_space(2)` pointer dereferences are supported by every
  compiler revision. Upstream merge `48c1b4b` dropped the `AS_IO` lowering:
  its parent `d52e233` builds c863c55 and emits IN/OUT, while the later
  `199178...` tree fails on the same volatile `G_STORE`. The local
  `compiler-pre-pr40` tag identifies the working pre-merge revision. Current
  autoload uses inline assembly (`rc700-gensmedet/autoload-in-c/rom.h`).
- The separate `llvm.z80.in/out` intrinsics have codegen coverage in
  `llvm/test/CodeGen/Z80/port-io-any-register.ll`. Verify the exact operation
  and compiler build before reusing older address-space-2 claims.

## z88dk `+cpm -compiler=llvmz80` stdlib status (2026-07-17)

The active native integration uses classic CP/M headers and existing z88dk
runtime entries, with no llvmz80-specific bridge archive. Current integration
coverage is in `z88dk/test/llvmz80/`; historical ntvcm/MAME results below are
not a complete revalidation of every stdlib entry on the active branches.

- **Current coverage:** arithmetic/conversions/comparisons and libm through math32, printf autoformat, qsort callbacks, and selected classic file I/O pass the native integration suite (2026-10-04). Classic headers retain explicit library/callback ABIs; the target's `sdcccall(0)` default returns 16-bit values in HL, without the old HL→DE bridge.
- **`double`/`float` runtime:** on z80 `double`==`float`==`long double`==32-bit IEEE-754 binary32 (#277), so clang emits only single-precision (`sf`) operations. On `z80-unknown-none-z88dk`, the backend calls existing `cm32_sdcc_*` entries with `Z80_SDCCCall0`; no llvmz80-specific math32 bridge is linked. Pass `--math32` to select the z88dk runtime. This integration targets the current z88dk 2.5 development line; the pinned z88dk:2.4 environment is not proof of its linking or numerical behavior. The old 64-bit Berkeley-SoftFloat closure (`softfloat_cpm_z80.lib`/`LLVMZ80RTLIB`, tree `llvmz80-softfloat/`) is **RETIRED** (ravn/z88dk#44, `[[project_double_is_float32_retire_softfloat]]`).
- **Fixed:** variadic stdio return value (z88dk header, ravn/z88dk#31); `va_start`/`va_arg` in user functions (ravn/z88dk `bb914a18`, #270); `printf("%f")` on newlib with `-D__LLVMZ80_IEEE_PRINTF` (ravn/z88dk#35, see `tasks/memory/reference_llvmz80_newlib_ieee_printf_fix.md`).
- **WONTFIX / out of scope:** disk FILE\* on newlib (ravn/z88dk#34 — CP/M newlib ships no file-open driver; classic is the forward direction). POSIX fd-layer (open/read/write…) resolves to no-op stubs on classic `+cpm` by design — real CP/M file I/O is the FILE\* layer under classic.
