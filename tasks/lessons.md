# Lessons Learned

## 2026-12-22: CCP/M loader is the CMD compatibility oracle

- Do not infer CCP/M loader compatibility from WLINK output or an emu2 run.
  Trace the genuine loader's group lengths, record-buffer copies, fixup
  termination and EOF handling first; distinguish source-derived behavior from
  an actual target runtime test.

## 2026-11-23: CCP/M-86 .CMD / .CON / .RSP binary structure & GENCCPM memory layout

1. **RSP Disk Format vs. System Image Structure:**
   - In standalone `.CMD` / `.RSP` files on disk, CP/M-86 places Group 1 (Code Group) first at offset `0x0080`, followed by Group 2 (Data Group), followed by block padding to 128 bytes.
   - When `GENCCPM` builds `ccpm.sys`, it separates the groups: Data Groups (`RSPHDR` + `PD` + `UDA`) are packed first into the system tables segment (`SYSDAT`), and Code Groups are placed second into the execution segment.
   - Disassemblies from monolithic images must separate process boundaries at the start of process data, avoiding spilling data from process $N+1$ into the tail of process $N$.

2. **XIOS.CON 8080-Memory Model & 3.072-byte Buffer Prefix:**
   - Digital Research's `GENCCPM` requires `XIOS.CON` to follow the 8080 model (a single code group containing code and tables; separate data groups are explicitly rejected by `GENCCPM`).
   - `struct xios_table` (`XTABLOC`) is defined at `0x0C0C`. To satisfy this, `XIOS.CON` contains a 3.072-byte (`0x0C00`) buffer prefix (`dw 0xFFFF` at `+0x8C`) in front of the entry vectors (`CS:0x0C00`), placing `struct xios_table` at exact file offset `0x0C8C` (CS:0x0C0C).

## 2026-11-23: MAME GUI (`-window`) under macOS sandbox-exec triggers Cocoa XPC crashes

- **Never launch MAME with GUI / `-window` from sandboxed agent shells:**
  On macOS, MAME's OSD initializes Cocoa (`NSApplication`). Inside the agent sandbox (`sandbox-exec` without window server permissions), Cocoa cannot establish an XPC connection to WindowServer (`com.apple.view-bridge` and `com.apple.hiservices-xpcservice`), spewing over 1 MB/sec of `Connection invalid` errors and spawning macOS crash dialogs on the user's desktop.
  Agent tasks needing MAME execution must run headless (`-video none` or offscreen rendering) or via established batch/trace wrappers, while interactive visual GUI sessions must always be run directly by the user in their own terminal.

## 2026-11-22: RC759 CCP/M-86 4-console switching, keyboard scancode offsets & macOS shortcut conflicts

1. **RC759 keyboard scancode matrix 1-based offset:**
   In `mame/src/mame/regnecentralen/rc759_kbd.cpp`, `row_0` bit 0 is unused, bit 1 is `Tab` (scancode 1), and bit 2 is the `'1'` key (scancode 2). A naive mapping matching scancode `1` to Konsol 0 resulted in an off-by-one error where pressing `1` triggered scancode 2 (Konsol 1). Always verify physical key positions against the driver's matrix layout and XIOS translation tables.

2. **macOS system shortcut interception and MacBook media keys:**
   On macOS, `Ctrl + F1..F4` are globally bound by default to system navigation (turn on/off keyboard navigation, move focus to menu bar, dock, and windows) and handled by WindowServer before SDL/MAME receives them. In addition, MacBook keyboards treat top row keys as media controls unless `Fn` is held or standard function keys are toggled in macOS settings. For emulated machine environments requiring multi-console switching on modern laptops, `Ctrl + Option + 1..4` on the numeric row provides an unintercepted, ergonomic alternative.

3. **Digital Research CCP/M-86 console switching architecture:**
   Console switching is orchestrated between XIOS and the kernel's Process Input process (`PIN.RSP`): XIOS `IO_CONIN` decodes key scan positions (Keypad 0..3 with Ctrl held emitting `0xF5..0xF8`), returning `AH = 0xFF` (`ct$switch`) and `AL = 0..3`. `PIN.RSP` catches `AH == 0xFF`, invokes `call switch;`, updates the active `CCB` (Console Control Block), and calls XIOS routine 7 (`IO_SWITCH`) to swap the active display.

## 2026-11-15: Z80 IX pointer allocation, Ninja signal handling, and InstCombine CISC RMW

1. **Allocatable IX register & proper superclass inflation (`hasSuperClassEq`):**
   Un-reserving `IX` (`!hasFP(MF)`) previously caused MachineVerifier crashes (`isRenamable set on reserved register ($ixl)`) on functions that manipulated 8-bit subregisters of 16-bit integer variables. The root cause was `RC->hasSuperClass(&Z80::GR16RegClass)` in `getLargestLegalSuperClass`: TableGen's `hasSuperClass()` checks for *proper* (strict) subclasses. Because `GR16` is not a proper subclass of itself, it fell through to `Any16`. This allowed Greedy RA to place general 16-bit integers in `IX` and subsequently attempt to read `IXL`/`IXH`. Changing to `hasSuperClassEq(&Z80::GR16RegClass)` ensures `GR16` inflates only to `GR16`.
   In addition, lowering 16-bit stack argument reloads (`G_FRAME_INDEX`) to `RELOAD_ANY16` (instead of `RELOAD_GR16`) allows Greedy RA to pass and allocate pointer arguments directly into `IX`. Expanding `SET8_IND` / `RES8_IND` / `INC8_IND` / `DEC8_IND` on `HLI` generates clean 0-offset `set 7,(ix+0)` and `inc (ix+0)` instructions.

2. **Generic InstCombine store-merging destroys CISC in-place RMW:**
   In loops with conditional stores (`if (c) *p |= 0x80; else (*p)++;`), generic LLVM InstCombine merges identical-address stores into a single `store` of a `phi` node at `if.end`. On Z80, this completely prevents the emission of `SET (IX)` and `INC (IX)`, forcing values through accumulator `A`, clobbering `A` across loop iterations, and emitting redundant memory loads and stores. In MachineIR (e.g. `Z80PreLegalizerCombiner`), sinking and cloning `G_STORE` with `G_PHI` operands back into predecessor blocks recovers the in-place RMW operations.

3. **Ninja crash resilience and recovery:**
   Killing Ninja with `SIGKILL` (`kill -9`) truncates `.ninja_deps` mid-write without closing headers, producing `ninja: warning: premature end of file; recovering` and triggering a cascading rebuild of 1800+ targets. Ninja must only be stopped with `SIGINT` (Ctrl-C / `kill -2`) or `SIGTERM` (`kill -15`), which allow Ninja to flush its log cleanly. If `.ninja_deps` is ever corrupted, `ninja -C <build-dir> -t recompact` repairs the binary log in seconds, restoring clean incremental state.

## 2026-11-01: RC759 structure-size constants belong to the assembler

Derive table bounds, record/copy counts and alignment from start/end
labels, not parallel numeric constants in assembly or Python build tables.
Keep protocol IDs, hardware geometry and chosen defaults distinct from
structure limits. Test expression syntax with the actual legacy assembler:
RASM-86 1.2 needs EQU definitions after their referenced labels and scalar
OFFSET differences for MOD. Preserve historical byte/word mismatches when
the task is byte-exact reconstruction, documenting them instead of fixing
them incidentally.

## 2026-11-01: RC759 vector-text speed estimates need a weighted profile

The initial speculative 1.5-2.5x text estimate exceeded the modeled
transformation-only ceiling: executing the original driver put point
transformation at 22.8% of standard-size text cost, hence at most 1.30x
even with free replacements. Before estimating a local optimization's
overall gain, collect weighted dynamic costs and calculate its Amdahl
ceiling. Label cycle models separately from real hardware measurements.

## 2026-10-15: Signed vs unsigned 16-bit comparisons & GlobalISel operand swapping

1. **Signed vs unsigned 16-bit comparisons on Z80:**
   `int16_t remaining = a - b; if (remaining > 0)` emits 14 bytes on Z80
   (`sub`/`sbc`, `xor $80`, `sub $1`, `sbc a, $80`, plus static frame spills).
   Changing to unsigned `if (a > b) a -= b;` emits clean 5-6 bytes with no
   sign-bit manipulation or frame spills, saving 17 B in `fdc_read_data`.

2. **GlobalISel bottom-up selection & commutative operand swapping:**
   In `Z80InstructionSelector`, commutative 16-bit `G_PTR_ADD` and `G_ADD` can
   swap operands so that accumulator `HL` holds the intermediate computed
   value, allowing `add hl, bc` / `add hl, de` directly. Because selection runs
   bottom-up, the operand producers have not been selected yet; checking
   generic opcodes (`G_SHL`, `G_ADD`, `G_PTR_ADD`) identifies values that will
   end up in `HL`, saving 10 B of register moves per multi-dimensional GEP.

## 2026-10-14: zsdcc autoload — five SDCC 4.6 boot fixes, ISR mystery remains

Native z88dk (SDCC 4.6) `make zsdcc-prom` now builds correctly (3861 B).
Five root-cause fixes required to get here:

1. `__INTVEC_ONLY` guards `static set_i_reg()` in rom.h so SDCC doesn't
   emit it in intvec.c (where it would land at 0x7200 and misalign IVT).
2. `SECTION _BOOT` + `SECTION _code_sentinel`: SDCC 4.6 prefixes
   `--codeseg NAME` with underscore (SDCC 4.1 did not).
3. `_code_end` runtime address: use `#pragma constseg _code_sentinel`
   (section name matches SDCC 4.6 convention).
4. `boot_reloc()` LDIR in _BOOT: library memcpy is in CODE section
   (runtime 0x8014) and not in RAM yet when start() runs from ROM.
   sdcccall(1) passes 3rd arg (len) on stack — pop via SP+4.
5. RELOC_SIZE = `0x1000u - _boot_tail_ptr` = 0x0F98: covers full PROM
   slot including z88dk library (asm_memcpy etc. sit above user code).

Also: linker-level IVT alignment check in Makefile (`_intvec % 256 == 0`
from map file) — guarantees build fails if IVT drifts off page boundary.
`zsdcc/prom0.map` is now always saved for post-build diagnostics.

**Boot still broken**: display stuck at 0x39, DMA ch2 never programmed.
All byte-level setup verified correct. DIAG_EARLY_EI compile flag
confirmed EI timing is not the cause. Paused — see
`tasks/memory/project_zsdcc_autoload_boot_investigation.md`.

Code size 3861 B vs clang 2363 B (+63%) — SDCC 4.6 codegen regression
to investigate after boot works.

## 2026-10-13: zcc+llvmz80 sdcc triple — sdasz80 path blocked on CRT format

`clang --target=z80-unknown-none-sdcc` produces SDCC-format assembly (.area/.globl/#).
z88dk-z80asm cannot parse this. Routing through sdasz80/sdldz80 works for user code
but fails on z88dk's CRT files (cpm_crt0.asm) which are in z88dk-z80asm syntax.

**Key zcc.c lesson:** `configure_assembler()` is called BEFORE `configure_compiler()`
sets `compiler_type`. Assembler overrides for CC_LLVMZ80 must go inside
`configure_compiler()` after `compiler_type = CC_LLVMZ80` (line 3736).

**Real blocker:** object format mismatch at link time. z88dk-z80asm linker uses `.obj`;
sdasz80 produces `.rel`. No single linker handles both. CRT format is a red herring —
the CRT can always stay in z88dk-z80asm; it's the USER code object that's incompatible.

**Resolution path:** wait for fork owner's elf2rel + runtime-2-libsdcc branches.
See `tasks/memory/project_zcc_llvmz80_sdcc_triple_blocker.md`.

## 2026-10-13: upstream/main sync — llvm-z80 two-line split resolved

The fork's two development lines (z88dk-env track vs libcall-table track) are
now resolved: use upstream/main as the sole base. The 22 z88dk-env commits are
archived at `archive/z88dk-env-20261013` in ravn/llvm-z80.

ravn/llvm-z80 main = upstream/main + reloc-fix (7aaad37) + select-sink (#117).
154/154 lit pass.

## 2026-10-13: z88dk cpm_clib links SDCC variants under underscore names

When the fork changed the z88dk triple's default from sdcccall(0) to __smallc,
ravn's `getDefaultCallingConv()` override (4e84ecb0) conflicted with the design.
The override was removed; tests were rewritten for __smallc.

cpm_clib links `_qsort.asm` and `_vsnprintf.asm` (SDCC/sdcccall(0) variants)
under the underscore-prefixed names.  To call them correctly from llvmz80
(__smallc default): declare vsnprintf/vfprintf with `__z88dk_sdcc0`, add
`-fno-builtin-vsnprintf/vfprintf` to zcc, and annotate comparator callbacks
with `sdcccall(0)`.  The `__z88dk_sdcc0` macro is defined in `sys/compiler.h`.

Root cause: clang generates `_qsort` (underscore) which resolves to the SDCC
thunk variant, not the sccz80 variant.  A future z88dk library rebuild could
expose sccz80-calling-convention variants under `_xxx` names for llvmz80.

## 2026-10-10: Port-I/O restoration must legalize the pointer conversion

Address-space-2 `G_LOAD`/`G_STORE` support is not sufficient for port-I/O
codegen: GlobalISel must also legalize `G_INTTOPTR` to `P2`. When reconstructing
a temporary backend patch, verify the exact failing MIR operation and build the
full firmware before trusting an outliner or size measurement.

## 2026-10-10: Compare static-frame mechanisms, not option names

Do not infer that a new frame feature preserves the old feature's eligibility
or safety policy from a similar name. The pre-PR-40 `+static-stack` lowering
used frame-shape checks without the current whole-module non-reentrance gate;
current `+static-frame` requires a `nonreentrant` proof. Trace both the
feature definition and frame-lowering gate, and check that remembered
`-ffreestanding`/closed-world behavior still exists in the checked-out source
before using it to explain a code-size delta.

## 2026-10-08: Target temporary prefix ('L') suppresses MC EXTERN emission

In LLVM Z80 (Mach-O mangling mode `m:o`), `PrivateGlobalPrefix` is `"L"`.
Any symbol name starting with `"L"` causes `MCSymbol::isTemporary()` to return
true. `Z80AsmPrinter::emitEndOfAsmFile()` explicitly skips temporaries when
emitting `EXTERN <sym>`, causing external symbols that contain dots (e.g.
referenced via LLVM IR or `__asm__`) to be silently dropped from the external
symbol list and fail to link with undefined symbol errors in z80asm.

Using `"_"` as the mangling prefix (`_5__test7_counter`) avoids the temporary
prefix, ensures `EXTERN` is emitted, and remains completely collision-free with
standard C identifiers because C identifiers in assembly always start with
`_[a-zA-Z_]`, never `_[0-9]`.

When splitting and rebuilding symbols in LLVM, use idiomatic
`StringRef::split(SmallVectorImpl<StringRef>&, char)` with stack-allocated
`SmallVector<StringRef, 4>` (zero heap allocation, handles empty parts) and
stream directly into `raw_svector_ostream`. Keep in-tree source comments tight
(1-2 lines on WHAT/WHY) without historical essays or large worked examples.

## 2026-10-04: Distinguish stale build dependencies from source failures

An incremental build can retain generated `.d` files naming a list file
deleted by a branch change. Inspect make's dependency diagnostics before
changing source or running a broad clean. Regenerate only the identified
stale files, then complete the normal build and runtime checks.

Here eight crt0 dependency files still referenced `l/llvmz80.lst`.
Deleting only those generated files allowed the CP/M build to complete.
The separate missing-pkg-config link failure was resolved by building the
SVG tool with the SDK libxml include path and `-lxml2 -lm`.

## 2026-10-04: Avoid formatting-only churn in functional diffs

Preserve existing line wrapping outside code that changes for the task.
Review both the working diff and the PR-base diff before publishing;
formatting inherited from an earlier local commit can still create noise.

## 2026-10-04: Resolve builtin ABIs through the selected program default

Do not translate a command-line calling-convention choice with a
target-specific hardcoded branch. Library builtin types must use
`ASTContext::getDefaultCallingConvention(Variadic, false)`, the same
resolver used for program defaults. It interprets all supported flag
values and retains variadic restrictions. Non-library builtins retain
their target convention.

The earlier Z80/default0 branch passed Z80 coverage but left x86
`__builtin_strlen` at cdecl under fastcall, stdcall and vectorcall.
The generic regression failed before the change and passed afterwards;
it also checks variadic fallback and explicit-declaration overrides.

## 2026-10-03: Isolate the emulator working directory

CP/M test data must stay in a per-run temporary directory under
`scratch/tmp/`, removed automatically on exit. Keeping the executable and
compiler temporaries there is insufficient: run the emulator with that
directory as its current working directory as well. Check isolation and
cleanup on both successful and failed runs; do not leave test data in the
workspace or repository root.

The exact producers were found in `ravn-main:test/clang`:
`issue22_stdio_abi.c` writes `hello\n` to A.DAT and
`issue23_fcntl_write.c` writes XYZ to WP.DAT. Their wrappers lacked a cwd
change. The restored `test/llvmz80` fixtures and five math32 wrappers now
run in their per-run directories. `runtime_workdir.sh` exercises nine
wrappers on success, build failure, and emulator failure, including an
emulator that prints successful results before exiting unsuccessfully.
Check the emulator's exit status before filtering stdout: a pipeline ending
in `tr` hides failure in portable shell.

## 2026-10-03: z88dk math32 runtime tests require a fresh archive

`lib/clibs/math32.lib` is ignored generated output. The math32 archive rule
depends on its C text objects, while the assembly lists are assembled inside
the recipe rather than declared as source prerequisites. On 2026-10-03 the
archive predated the current special-case assembly by several weeks: 13
NaN/Inf assertions failed against the stale library, then the same emitted C
program passed after rebuilding and relinking the current archive. Before
blaming the Z80 ABI, compiler, or math32 semantics, verify which archive was
linked and refresh it from the checked-out assembly sources.

The zcc printf-autoformat runtime also depends on a current `cpm_clib.lib`.
After refreshing math32, the installed CP/M archive still lacked the current
`__stdio_printf_sign_0` helper and failed at link time. Rebuilding that archive
made the official zcc/ntvcm test pass. zcc hardcodes `/tmp` for its temporary
files, so `TMPDIR` alone is insufficient; use a scratch-built test driver with
those paths redirected into `scratch/tmp`.

The math32 build rule now declares its assembly and `.lst` files as
prerequisites for all 13 archive variants. `test/clang/math32_archive_deps.sh`
checks this dependency graph, and `make -W <assembly-source> <math32.lib>`
verifies the real archive recipe rebuilds when an assembly input changes.

## 2026-10-03: Distinguish test language/location from compiler selection

For this printf regression, "only llvm-z80" means a z88dk C test run with
`-compiler=llvmz80`, not an LLVM IR test. Preserve the requested C source and
runtime integration when narrowing compiler coverage.

## 2026-10-03: C_LINE strings do not decode assembler escapes

z80asm `scan2.re:521-526` selects raw-string parsing for C_LINE.
An octal-escaped quote assembles, but the map stores literal `\042`, not the
original quote; source lookup therefore receives a different filename.
Verify the decoded filename in the map, not merely assembler success.
Normal data-string escape support does not establish filename escape support.

## 2026-10-03: Symbol spelling transformations need collision controls

The native-runtime branch rewrites `.` to `_` in private symbol names.
The distinct LLVM globals `@.str.1` and `@.str_1` both become `L__str_1`;
assertions llc reports `symbol 'L__str_1' is already defined`.
When adapting symbol spelling for an assembler, test pairs that differ only
in an escaped character versus its replacement. Successful assembly of one
ordinary string literal does not prove that distinct names remain distinct.

## 2026-03-27: Direct addressing has cascading benefits

Phase 1 (direct global addressing) saved 234 bytes — more than double the 100B estimate. The cascade effect is real: eliminating register pair usage for address computation reduces spill pressure, which makes IX unused in more functions, which triggers the existing unused-IX-removal pass. When estimating optimization savings, account for second-order effects on register pressure.

## 2026-03-27: Z80.cmake needs lld enabled

The Z80.cmake cache file only enabled `clang` as a project. The PROM build needs `ld.lld` for ELF linking. Added `lld` to `LLVM_ENABLE_PROJECTS`.

## 2026-03-27: LLVM IR index-based loops are the biggest Z80 code density problem

LLVM canonicalizes `*ptr++` loops into `GEP base, index` form (good for x86 with base+index addressing, catastrophic for Z80). On Z80, pointer increment is `INC HL` (1 byte, 6 T-states) but base+index recomputation is `LD HL,base; LD BC,index; ADD HL,BC` (7+ bytes). This single IR canonicalization accounts for ~100 bytes of gap across compare_6bytes, check_sysfile, fdc_write_full_cmd, and fdc_read_data.

## 2026-03-27: BIT n,A is NOT the low-hanging fruit it appears

The `xor $80; cp $40; jr c` pattern looks wasteful but is actually a 2-bit range check `(status & 0xC0) == 0x80`, NOT a single-bit test. Both SDCC and clang generate 6 bytes for this. The real Phase 2 win needs to target loop structure, not bit testing.

## 2026-03-27: hasFP=false bug is regalloc, not ISR

After thorough investigation with verified banner timestamps:
1. ISR not saving IX was a red herring — ISRs don't use IX, callees callee-save it
2. The unused-IX-removal peephole strips PUSH IX from ISRs (fixable but not the cause)
3. The real bug: regalloc makes wrong decisions with IX allocatable. In `_fdc_read_data_from_current_location`, `ld a,$1` (return value) is dropped because regalloc moved the comparison to H and the code path `or h; jr nz` doesn't set A=1 before branching.

## 2026-03-27: Rebuild clang only after changing compiler source

The PROM doesn't need the compiler rebuilt every time — only rebuild clang (ninja -C build clang) after changing llvm-z80 source. But always `make clang_clean` before `make clang` to ensure the PROM objects are fresh. Multiple MAME failures were caused by a stale clang binary left over from a branch experiment — always rebuild clang after switching branches in llvm-z80.

## 2026-03-27: Always verify PROM binary freshness via banner timestamp

When testing PROM changes in MAME, the banner string includes a build timestamp (e.g. "CL 2026-03-27 08.37/ravn"). ALWAYS check this matches the current time to confirm the binary was actually rebuilt. Earlier MAME tests without this check produced unreliable results — conclusions about root causes may have been based on stale binaries.

## 2026-03-27: SROA causes index-based loops on Z80

The LLVM SROA (Scalar Replacement of Aggregates) pass converts pointer-increment loops (`*ptr++`) to index-based GEP (`base + index`) when promoting alloca'd pointer variables to SSA values. This is the single biggest remaining code density issue on Z80 (~90 bytes on the PROM). The frontend generates correct pointer-increment form, but SROA rewrites it. Found by tracing with `-Xclang -disable-llvm-optzns` + `opt -Os -print-after-all`.

## 2026-03-27: hasFP=false investigation — code IS different, not just BSS size

The hasFP=false change appears to produce identical disassembly but the PROM binary has many byte differences. This is because the ELF VMA addresses stay the same but the BSS section layout changes, shifting global variable addresses in the relocated binary. Always compare the actual binary, not just the disassembly. The stale listing capture was misleading.

## 2026-03-27: Always create branches for issues, record prompts

User wants: create branches for issues, create tasks/issues when planning. Record all prompts.

## 2026-03-28: SPILL_IMM8 has no implicit-def of A (static-stack only)

The SPILL_IMM8 pseudo is defined with no Defs in TableGen — correct for IX-indexed expansion (`LD (IX+d),n`, no A clobber) but wrong for static-stack BSS expansion (`LD A,imm; LD (addr),A`). The register allocator sees no A clobber and may place live values in A across the pseudo. Fix: check `isRegLiveAt(A)` and PUSH AF/POP AF in the BSS expansion path, matching SPILL_GR8. This fixed 11/25 edge-case test failures.

Lesson: when a pseudo instruction has different expansion paths with different register clobbers, audit ALL paths against the declared Defs. The path-specific clobbers must be handled at expansion time if they're not in the pseudo's Defs.

## 2026-03-28: isRegLiveAt sees unexpanded pseudos — potential hidden bugs

When `eliminateFrameIndex` processes SPILL/RELOAD pseudos left-to-right, the `isRegLiveAt` scan for later instructions sees not-yet-expanded pseudos. These pseudos don't declare A as an operand (since they don't use A in their IX-indexed form), but their static-stack expansion WILL use A. This means the liveness check may undercount A usage, leading to incorrect save/restore decisions in large functions with many spills. This is the likely root cause of ravn/llvm-z80#30 (4/10 benchmark failures).

## 2026-03-28: z88dk-ticks -trace fills disk on long programs

Never use `-trace` flag with z88dk-ticks for programs that run more than ~100K instructions. The trace output is one line per instruction and can generate terabytes for pi computations or other long-running code. Use `-trace` only with `-end` on short-running tests.

## 2026-03-28: Static-stack volatile spill can use PUSH but reload from BSS

When a volatile variable is used as both a function argument (pushed to stack) and a divisor (loaded into DE), the static-stack code path may push the value but never store it to the BSS slot. A later reload from the BSS slot gets a stale value. The IX-indexed (non-static-stack) path works because spill/reload goes through the same stack frame location. This is a different mechanism from #29 (A register clobbering) — it's a missing store in the spill path.

## 2026-03-28: 32-bit CRC codegen produces wrong results

CRC-32 with the standard polynomial 0xEDB88320 produces entirely wrong results on Z80. The low 16 bits come back as 0x00FF instead of 0x9E8B. This is not static-stack related — fails both modes. Likely a bug in 32-bit right shift, conditional XOR, or the ternary `(crc & 1 ? poly : 0)` lowering. The 0x00FF smells like a mask constant leaking into the result.

## 2026-03-28: Docker platform warnings corrupt combined stdout+stderr parsing

When using `subprocess.run(capture_output=True)` with Docker, the platform warning ("The requested image's platform does not match...") goes to stderr. If you combine `r.stdout + r.stderr` for parsing, the warning ends up as the last line, breaking any "last line is the T-states count" logic. Always parse `r.stdout` alone for structured output.

## 2026-03-28: Fair cross-compiler size comparison needs CRT exclusion

Clang's Z80 CRT is ~28 bytes (_start to _main). z88dk's CRT is ~560 bytes. For fair code size comparison, use `__code_compiler_size` from z88dk's map file (user code only, excludes CRT) and subtract _main address from clang's llvm-size output. Runtime library functions (div, mod, mul) should be INCLUDED since both compilers link them based on user code needs.

## 2026-03-31: MAME can take screenshots for automated boot verification

Black screen = the 50 Hz ISR (isr_crt) that programs the DMA controller to feed the CRT is not firing. When boot-testing in MAME, take a screenshot and check for non-black content. If black, investigate ISR setup: IVT, CTC programming, DMA channel config, or EI.

## 2026-03-31: Clang BIOS smaller than both SDCC and hand-written assembly

The clang-compiled RC700 BIOS (6379B) is smaller than SDCC (6784B, -6.0%) and even the original hand-written assembly (6426B, -0.7%). This is without any Z80-specific optimization work on the BIOS — just the compiler improvements from the autoload PROM work carry over. The largest function is bios_conout_c (752B) — the CONOUT display driver with escape sequence handling.

## 2026-03-31: __asm__(x) macro trick for neutralizing SDCC inline asm

`#define __asm__(x) ((void)0)` as a function-like macro matches `__asm__("...")` but NOT `__asm__ volatile("...")`. This allows neutralizing SDCC-syntax inline asm in naked functions while keeping clang's own `__asm__ volatile` working in intrinsic.h. The naked functions become empty stubs, eliminated by `--gc-sections`.

## 2026-04-01: CONOUT must be optimized for speed, not just size

The display output path (scroll, cursor movement, character output) runs at 50Hz refresh rate. Speed matters more than size here. SDCC uses unrolled 16×LDI (16T/byte) vs LDIR (21T/byte) — 24% faster per scroll. The clang build should match SDCC's speed for CONOUT functions even if it costs a few extra bytes.

## 2026-04-01: memmove→memcpy when copy direction is known

`scroll()` copies display memory upward (src 0xF850 > dest 0xF800), so forward copy is safe. Using `memcpy` instead of `memmove` lets clang inline as LDIR (saves 39B — memmove function body eliminated by gc-sections). Always check copy direction before choosing memcpy vs memmove.

## 2026-04-01: Blanket volatile on structs kills the optimizer

The WorkArea struct at 0xFFD0 was `*(volatile WorkArea *)` — every field access was volatile. Only 6 of 15 fields are ISR-modified and need volatile. The blanket volatile prevented the compiler from keeping display fields (curx, cury, etc.) in registers, causing 45B of redundant memory loads in the clang build. Fix: per-field volatile on ISR fields only. Root cause: a refactoring (2f06e78) that replaced individual `extern volatile` variables with a struct preserved the volatile on everything. Always audit volatile granularity after refactoring.

## 2026-03-31: address_space(2) PHI crash on conditional port I/O (ravn/llvm-z80#44)

Conditional port selection (`if (flag) port_out(A); else port_out(B)`) causes the optimizer to merge address_space(2) pointers into a PHI node, crashing the Legalizer. Workaround: split into per-channel `__attribute__((noinline))` functions so port pointers never meet in a PHI.

## 2026-03-27: Docker build needs clang as host compiler

After merging upstream LLVM, the build fails with gcc because newer LLVM uses clang-specific warning flags. Pass `-DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++` to cmake, or ensure the Docker image uses clang as default cc/c++.

## 2026-05-25: Verify a propagated file's per-repo assumptions BEFORE committing

The AGENTS.md migration shipped two defects of the same class, both from committing a file propagated identically across repos without checking its assumptions held in each target: (1) llvm-z80 `.gitignore` silently excluded AGENTS.md, so the first commit captured only the AGENT.md deletion (a half-done migration); (2) the AGENTS.md pointer asserted "PROJECT.md in this repo", which dangled in the two subprojects that have no PROJECT.md (caught by the user, not by me). Both would have been caught by a 30-second pre-commit pass. Rule: when committing a change to a file kept identical across repos, verify per repo — (a) byte-identical (`cmp`), (b) it is actually tracked (`git ls-files --error-unmatch`, i.e. not gitignored), (c) every cross-file reference/claim it makes resolves in that repo. "Verify before done" applies to docs that make claims, not just to code. Generalizes the self-improvement-loop + zoom-out habits from AGENTS.md.

## 2026-07-21: The int->double miscompile (#273) was a 16-bit-int builtin trap + an oracle gap

Root cause of ravn/llvm-z80#273 ((double)5 -> 131074.5): NOT the clang-z80 backend
(as the filed issue claimed) but MY softfloat build config. `-DSOFTFLOAT_BUILTIN_CLZ`
makes opts-GCC.h define `softfloat_countLeadingZeros32(a) = __builtin_clz(a)`. On z80
`int` is 16-bit, so `__builtin_clz` counts over 16 bits (verified in asm: ends
`ld hl,16; sbc hl,de`). i32_to_f64 then gets shiftDist off by 16 -> corrupt double.
Fix (chosen): KEEP the builtins but width-match them to the clz operand
(`__builtin_clz` for 16-bit, `__builtin_clzl` for 32-bit, `__builtin_clzll` for
64-bit) + a `_Static_assert` pinning int=16/long=32/longlong=64.  Dropping
`-DSOFTFLOAT_BUILTIN_CLZ` was tried first but is BLOCKED: the auto-resolver then
pulls portable `s_countLeadingZeros8.c`, whose 256-byte `.ascii` table clang-z80
emits cannot be parsed by z88dk z80asm.  The width-matched defs live in
project-owned `vendor/config/platform.h` (NOT the vendored berkeley submodule,
which stays pristine so `git submodule update` keeps the fix reproducibly).
(See tasks/memory/ + bugs/f64_int_to_double_miscompiled.md.)

Two lessons:
1. GCC clz/ctz/popcount builtins take `unsigned int` = 16-bit here. Any softfloat/
   runtime config that assumes `__builtin_clz` is 32-bit is wrong on this target.
   I set the flag on an UNTESTED ABI assumption (platform.h:28 even documents the
   assumption in my own words) -- verify builtin widths on a 16-bit-int target.
2. Oracle gap: countLeadingZeros32 has exactly ONE user, i32_to_f64 (int->double).
   The setup was validated on literal doubles + add/sub/mul/div/sqrt/compare, which
   normalize via clz64 -- so the ONLY code path using the broken clz32 was never
   run. "A bug found by luck is a bug in your oracle": the softfloat verify corpus
   must include an int->double conversion, not just arithmetic.

---

## 2026-08-05 — Fix at the layer that OWNS the emission (ravn/z88dk#27)

64-bit `long long` global initializers were truncated to 32 bits under
`-compiler=llvmz80` (clang emitted 8-byte `.quad`; z88dk `DEFQ` is 4 bytes).
First fix was an external perl pre-pass (`splitquad.pl`) in the bridge — because
the task was framed as "fix the bridge pipeline", which biases toward pipeline
tools (copt rule / perl). The clean root-cause fix was in the **compiler
backend**: `Z80MCAsmInfo` leaves `Data64bitsDirective` null, so
`MCAsmStreamer::emitValueImpl` splits every 8-byte value into two little-endian
`.long` — no `.quad` ever reaches the bridge, and the external program is deleted.

Lesson (asked by the user: "how should I have instructed you to reach this
first?"): on a dialect/emission mismatch, **identify which layer OWNS the
emission** (frontend -> backend/MC -> bridge -> assembler) and fix in the
**earliest suitable layer** before adding a post-processing pass. Ask "who emits
this token, and can that emitter simply not?" before reaching for a text pass. A
downstream pre/post-pass is a band-aid on the symptom; AGENTS.md's "find the real
cause, as close to the source as possible" applies to the LAYER choice, not just
the code change. (See tasks/memory/reference_quad_init_backend_split.md.)

## Header edits are invisible to a `.c`-only Makefile dep → false-negative fix tests (2026-08-07)
When a fix lives in a **header** (`time.h`, `graphics.h`) but the Makefile's rule
only lists the `.c` as a prerequisite, editing the header does NOT rebuild the
`.COM` — the test re-runs the STALE binary and the fix "does nothing". Hit twice
this session: `__z88dk_fastcall` on graphics.h AND on clock()'s time.h both looked
like no-ops until a forced `rm` of the artifact. LESSON: when verifying a
header-level fix, either `make clean`/`rm` the output first, or add the header as
an explicit prerequisite. A "the attribute doesn't fix it" conclusion from an
un-forced rebuild is untrustworthy — it's the stale-binary trap, not evidence.
Corollary to AGENTS.md "building is not behaving": also *rebuild what you think
you rebuilt*.

## 2026-08-16 — ccpm86 #9 imul-widening spike (continued) + scratch retirement

- **File-bugs-not-fixes paid off as a debugging method.** Driving the widening idiom end to end (built wcc from the WIP branch, ran under lldb+emu2) turned a vague "it's hard" into a concrete layered-failure map: scins.c TryRegOp SIGSEGV → scregs.c RegAdd SIGSEGV → x86enc ZOIKS_097. Each fix uncovered the next layer, which is itself the proof that OP_EXT_MUL on i86 is unfinished scaffolding, not a near-complete back end.
- **Zoom-out discipline applied:** at the 3rd instance of the same "XX pair is foreign to the 16-bit back end" class, stopped whack-a-mole (Path A) and revised the recommendation to spike Path B (split result into DX+AX real registers, reuse existing I4-assembly machinery) — recorded in the plan + issue #9.
- **A produced object is not proof of codegen correctness.** Two of the crashes were masked by `| tail` swallowing the SIGSEGV exit code (rc=139) and by a 0-byte object that looked like a clean compile. Always check the RAW exit code and object size, and gate real correctness with a runtime value oracle (product with non-zero high 16 bits under emu2).
- **Repo commit-hook keyword trap:** the "repo settings" preToolUse hook errors on the substring l-o-c-a-t-e in any tool command / commit message. Cost ~10 probes to bisect. See tasks/memory/reference_repo_pretooluse_hook_keyword.md.

## 2026-10-09 — validate historical Z80 port-I/O claims by exact compiler

The first full build used `199178...`, the parent of PR #40, but that tree was
already after upstream merge `48c1b4b` removed the local `AS_IO` mapping. Its
`G_STORE ... addrspace 2` failure did not test the compiler that implemented
the port mapping. Use the first parent of `48c1b4b` (`d52e233...`) for the
pre-merge control, and inspect the exact revision for `AS_IO`, legalizer rules,
and selector lowering before building. When a historical build fails, first
verify that the selected tree actually contains the feature the experiment is
meant to test; a label such as “pre-PR-40” is not sufficient.

## 2026-10-15 — LLVM-Z80 `areInlineCompatible` blocks `always_inline` (> 10 instructions)

Upstream LLVM commit `7bdca287` (July 6, 2026) moved `TTI.areInlineCompatible()`
checks ahead of `always_inline` handling in `InlineCost.cpp` to prevent unsound
cross-target-feature inlining. In `llvm/lib/Target/Z80/Z80TargetTransformInfo.h`,
`areInlineCompatible()` was implemented as a cost-heuristic check returning true
only if `hasFnAttribute(Attribute::InlineHint)` or `getInstructionCount() <= 10`.
It omitted `hasFnAttribute(Attribute::AlwaysInline)`.
Because Clang sets `AlwaysInline` (not `InlineHint`) when compiling
`__attribute__((always_inline))`, every non-trivial always_inline function (>10 IR insns)
was silently rejected with the misleading message:
`conflicting target features [-Rpass-missed=inline]`.
Lesson: when overriding generic compiler hooks like `areInlineCompatible()`, verify
whether the hook is meant for architectural capability or optimization policy, and ensure
mandated compiler attributes (`always_inline`) are explicitly preserved. In C source,
macro blocks (`#define f() do { ... } while(0)`) bypass the inliner completely.
Tracked in ravn/llvm-z80#414.

## 2026-10-15 — Am9517A DMA byte-pointer flip-flop is shared across all 4 channels (port 0xFC)

The Am9517A / 8237A DMA controller has a single internal byte-pointer (BP) flip-flop
shared by all four channels. Writing 16-bit address or word-count registers requires
clearing this flip-flop (`out (0xFC), a`) before the low byte write. Writing to port
0xF8 instead of 0xFC fails to clear the BP flip-flop, inverting high/low byte order.
When channel 2 (CRT) or channel 1 (Floppy) address is loaded while the BP flip-flop is
misaligned, subsequent floppy DMA transfers write to wrong memory addresses, producing
silent RAM corruption and `**DISKETTE ERROR**` in MAME.

## 2026-10-15 — CRT DMA base address differences across compilers (0x7830 vs 0x7A00)

`DSPSTR_ADDR` is `0x7830` in clang / llvmz80 (fitting 2000 B framebuffer below 0x8000
for 32 KB RAM), but `0x7A00` in SDCC (where code relocates to 0x7200). Hardcoding
`0x00` / `0x78` (`0x7800`) in assembly ISRs shifts the display output by 48 bytes
(0x30), wrapping the banner and shifting line numbers. Always match low/high bytes
to `(DSPSTR_ADDR & 0xFF)` / `(DSPSTR_ADDR >> 8)` for each compiler target.

## 2026-10-15 — Inline `memcpy` and `memset` under `-ffreestanding` in Clang Z80

Under `-ffreestanding`, Clang ceases recognizing standard C library identifiers (`memcpy`, `memset`), emitting external library calls (`call _memcpy`, `call _memset`). In LLVM Z80:
1. `G_MEMCPY` lowers to inline `LDIR` when constant-sized (or `LDIR_GUARDED` if variable). Using `__builtin_memcpy` forces Clang to emit `@llvm.memcpy` regardless of `-ffreestanding`, producing inline `ldir` with no library stubs.
2. `G_MEMSET` in `llvm/lib/Target/Z80/Z80LegalizerInfo.cpp:1801` does NOT lower to inline code — it always falls back to `Helper.createMemLibcall()` calling `___z80_memset_builtin` in `compiler-rt`.
3. To generate 100% inline `LDIR` for `memset` without library dependencies:
   `*_dst = c; if (n > 1) __builtin_memcpy(_dst + 1, _dst, n - 1);`
   The classic Z80 self-overlapping copy trick turns `memset` into an inline 1-byte store followed by `ldir` (`ld bc, n-1; ldir`), completely eliminating `compiler-rt` runtime stubs (`rt_memcpy.o`, `rt_memset.o`) from the build.

## 2026-10-15 — Z80 static frame lacks size cost model (unlike SM83), inflating call spills

In `Z80FrameLowering.cpp:148`, commit `b28c4ab0518a` added `KeepWideOnStack` with a cost model for SM83 (leaving wide slots on stack if extra access bytes exceed the 4 B prologue savings), but hardcoded `KeepWideOnStack = false` for Z80 under the assumption that Z80 has 16-bit direct absolute addressing (`ld bc, (nn)` / `ld (nn), bc`).
However, `ld bc, (nn)` is 4 bytes. For register spills across function calls:
- Stack: `push bc; call foo; pop bc` costs 2 bytes overhead.
- Static frame: `ld (frame), bc; call foo; ld bc, (frame)` costs 8 bytes (4× code size) plus permanent BSS memory.
For non-A 8-bit registers (`D`), static frame spill/reload takes 8 bytes vs 2 bytes for `push de; pop de`.
In loops with calls (e.g. `_fdc_read_result`), this inflates code by 14 B per iteration.
## 2026-10-15 — GlobalISel bottom-up selection and commutative 16-bit operand ordering

1. In GlobalISel's `InstructionSelect`, selector passes run bottom-up (reverse basic-block order). When a consumer instruction like `G_PTR_ADD` is selected, definitions of its operands earlier in the basic block have NOT yet been selected and remain generic opcodes (`G_SHL`, `G_GLOBAL_VALUE`, `G_ADD`, etc.).
2. Therefore, testing only for post-selection forms (like `COPY from HL`) fails to match instructions that will produce their values in HL (such as 16-bit `G_SHL` with 1..7 shifts, which always select to `ADD_HL_HL`).
3. For commutative 16-bit operations (`G_PTR_ADD`, `G_ADD`), Z80 requires one operand in accumulator `HL` and the other in `BC`/`DE`. Unconditionally forcing the base into `HL` and offset into `BC`/`DE` evicts offsets that were just shifted into `HL` via `ADD_HL_HL`, causing redundant `ld c, l; ld b, h` chains and adding ~5-10 bytes overhead per multi-dimensional array lookup.
4. Detecting both generic and selected producers (`G_SHL`, `G_PTR_ADD`, `G_ADD`, `G_SUB`, `COPY from HL`) and swapping operands so the value produced in `HL` remains in `HL` allows the base to be loaded or added directly via `add hl, bc` / `add hl, de`.

## 2026-10-20 — Never tag third parties in issues, PRs, or commits

Never `@`-mention / tag any external individual (such as upstream authors or third parties) in issue bodies, pull request descriptions, or commit messages in `ravn/*` repositories without explicit instruction from @ravn. Refer to external developers by plain text name (e.g., "Dirk Best" or "upstream author"), never by their GitHub `@handle`. Tagging sends unsolicited GitHub notifications.

## 2026-11-01 — Do not inherit an emulator diagnosis as proof

The S1 change's commit comments asserted RASM86 needed it, but the
investigation initially only compared different emulator versions and
terminal setups. A clean upstream build subsequently reproduced H1,
and the upstream-identical workspace emulator reproduced all twelve
originals. The S1 change was unnecessary for the current build.

Before saying a local patch must be retained, test the exact upstream
version with the same source and harness. Treat inherited commit messages
as hypotheses. Check the target OS manual independently: S1 is reserved
in CP/M-86 and is the CS checksum byte in Concurrent CP/M, not a documented
application position counter. Correct earlier reports when evidence changes.

## 2026-10-20 — MAME Lua DIP switches: set `field.user_value`, never `field:set_value()`

1. In MAME's Lua interface, `field:set_value(val)` binds to `ioport_field::set_value()`, which sets `m_digital_value` (momentary digital keypress impulse).
2. For toggle controls (which DIP switches are: `m_flags |= FIELD_FLAG_TOGGLE`), `ioport_field::frame_update()` interprets a digital press transition as a toggle switch event and invokes `select_next_setting()`.
3. Consequently, calling `f:set_value(want)` on each run toggles the switch back and forth on alternate runs. When MAME persists modified input settings on exit into `cfg/<driver>.cfg`, the toggled value creates a deterministic mod-2 bistable multivibrator across consecutive runs.
4. Correct practice: assign the persistent user setting directly via `f.user_value = want` (which maps to `ioport_field::set_user_settings`) and clear any programmatic digital override with `f:clear_value()`.

## 2026-11-02 — Don't merge two facts into "deliberate"; a rejected tool call may have partly run

1. I wrote that the `ClangBuiltin` route "was dropped deliberately". The user had only said the fork owner doubted `AS_IO`, and guessed builtins fell out in a branch restart. Distinct facts; state each with its own evidence and say what is unverified.
2. A Bash call with a trailing `&` plus `sleep` that the user rejected had already run `rm` and started `make toolchain` in the background. After a rejection, check `pgrep`/`ls` for side effects before assuming nothing happened.
3. A claim in CLAUDE.md ("clang ships `<intrinsic.h>`") was true for one branch lineage and stale for the pinned one. Verify with `git grep` at the pinned commit, not by reading the doc.

## 2026-11-02 — TableGen intrinsic names, silent unknown `llvm.*` functions, and measuring before "fixing"

1. `def int_z80_set_i` is spelled `llvm.z80.set.i` in IR (`_` → `.`). A wrong spelling is NOT an error: it is an unknown external function, the call silently disappears and the caller also loses its static frame. Check IR names with `opt -passes=verify -S` (a real intrinsic prints attributes).
2. Test the *mechanism* before designing a fix: the "intrinsics block static frames" and "inline asm blocks static frames" claims were both half-true on different builds; a four-row table (none/asm/in/halt × two builds) settled it in minutes.
3. A new lit test must be shown to FAIL without the fix (run it on the old compiler, or remove the line and rebuild). Two tests here were wrong at first (FileCheck `DAG` cannot use a variable defined in the same group; `CHECK-NEXT` breaks on `; %bb.0:` comment lines).
4. Firmware built against a compiler lacking the builtins fails with `unknown builtin`; check the pinned commit with `git grep` before debugging headers.

## 2026-11-01 — Distinguish `/tmp` from authorized workspace scratch

A restriction on `/tmp` does not prohibit temporary files under an explicitly
authorized workspace path such as `/Users/ravn/z80/scratch/tmp`. When the user
clarifies the allowed scratch path, update any incorrect blocker notes and
resume the tests there instead of treating all temporary directories as banned.

## 2026-11-02 — Search branch history before recreating a compiler fix

The null target streamer failure already had a test and fix on `work/null-target-streamer`.
Before implementing a reproduced failure, search `git log --all` and workspace plans for existing work.
Check whether the current base contains that fix, then reuse and revalidate it.
For LTO failures involving module-level assembly, cover the target's null streamer
path with a regression test that fails on the unmodified base; separately test
the original reproducer and affected source files after rebuilding the tools.

## 2026-11-24 — Tone and style: Concise machine communication

1. No praise, flattery, or exclamation marks ('!').
2. The user requested: 'Du er en maskine, vær kort og koncis'.
3. Maintain factual, direct reporting with zero conversational filler.

## 2026-11-28 — DRI RASM-86 v1.2 syntax quirks and complete disassembly of reverse-engineered RSPs

1. **Never leave raw `db` dumps in place of disassembled instructions**: When reversing system binaries (such as CP/M-86 RSPs), do not fall back to raw opcode byte blocks just because a vintage assembler has syntax peculiarities. Reverse-engineer the symbolic instructions, labels, and data structures; then adapt the syntax to the target assembler.
2. **RASM-86 input line length limit (~80 cols)**: RASM-86 silently or erroneously truncates lines longer than ~80 characters. String literals on `db '...'` exceeding ~60-70 characters must be broken across multiple `db` lines, otherwise bytes are silently dropped.
3. **CRLF line endings**: RASM-86 requires Windows CRLF (`\r\n`). Plain LF causes spurious `ERROR NO: 10 (UNDEFINED ELEMENT OF EXPRESSION)` on lines directly following labels.
4. **Labels as operands and offset operator**: `mov ax, label` fails with `ERROR NO: 7 (OPERAND MISMATCH INSTRUCTION)`. Loading the offset of a label requires `mov ax, offset label`. Numeric and EQU memory references require a dot prefix: `mov ds, word ptr .0`, `callf dword ptr .28h`.
5. **Segment overrides on memory operands**: Segment prefixes must precede size qualifiers: `es:byte ptr [di]` and `push es:word ptr 16h[bx]` (RASM-86 rejects `byte ptr es:[di]` and `push word ptr es:...`).
6. **Short vs. near jumps**: Conditional jumps in RASM-86 (`je`, `jne`, etc.) are inherently 8-bit short and reject the `short` keyword. Unconditional short jumps require the dedicated mnemonic `jmps target` (2 bytes, `EB xx`), while `jmp target` produces a 3-byte near jump (`E9 xx xx`).
7. **80186 opcodes**: `pusha` (`0x60`) and `popa` (`0x61`) are 186 instructions unsupported by RASM-86 v1.2 (an 8086 assembler); emit as `db 060h ; pusha` and `db 061h ; popa`.

## 2026-12-20 — Derive runner expectations from the contract, not the label

For boolean test output, read the assignment and the expected API result
together; a variable named `missing_ok` is true when the missing-file open
fails, not when it succeeds. In the CP/M-86 `O_TRUNC` regression, the C probe
was correct but the runner expected `missing=0`, falsely passing the buggy
baseline. Check an independent contract and an observable side effect (here,
whether `MISSING.DAT` exists) before treating a green runner as verification.

## 2026-12-20 — Keep direct text conversion out of q-I/O

Open Watcom stdio calls `__qread`/`__qwrite` directly, so applying `O_TEXT`
translation there double-translates stdio writes. Keep the q-functions raw;
put direct-handle CRLF conversion in public `read`/`write`, and test stdio
separately plus CRLF across calls and 128-byte record boundaries.

## 2026-12-20 — Map CP/M-86 DGROUP through DS

WLINK map offsets in `DGROUP` are relative to the runtime `DS`, not to the
code-segment base inferred from `CS`. In the typed fixture, `global_node` is
`0003:0380`, the core has `DS=0372`, and its bytes are at physical `0x03AA0`;
using the CS-derived segment silently displayed a zeroed object. For LLDB
core inspection, also load `.text` at `0x100000` before evaluating locals.
Verify both the decoded value and the target address against the raw core.

## 2026-12-23 — Resolve skipped ASM86 checks against the workspace

Before reporting ASM86 unavailable, check the actual workspace path:
`cpm86-crossdev/share/cpm/asm86.cmd`. The emu2 Makefile passes its own
directory as `root`; the test now also checks the sibling crossdev path.
The original LF-only fixture with `END start` reports an assembler error;
byte-preservation success does not prove a clean assembly. Use a PTY,
workspace scratch, and a separate CRLF/`END` control.

## 2026-12-24 — Account for target filename mapping

Before calling an extraction oracle a failure, check the target port's
documented filename mapping. CP/M-86 UnZip maps `W8K+1.DAT` to
`W8K_1.DAT`; compare the extracted bytes independently under that name.
