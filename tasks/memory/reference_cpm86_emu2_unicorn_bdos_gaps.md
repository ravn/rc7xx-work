---
name: BDOS coverage gaps — emu2-cpm86 vs the Unicorn runner (they are COMPLEMENTARY)
description: Which CP/M-86 BDOS functions each of the two CP/M-86 emulators implements, and what each is missing. The two have complementary holes; neither is a superset of the other.
metadata:
  type: reference
  verified: 2026-08-21
---

# CP/M-86 BDOS coverage — emu2-cpm86 vs Unicorn runner (verified 2026-08-21)

Two independent CP/M-86 execution oracles live in the workspace. They were built
for different jobs, so their BDOS coverage is **complementary, not nested** —
each implements a handful of functions the other does not. Use this note to pick
the right oracle and to know what will silently mis-run.

- **emu2** = `emu2-cpm86/` (fork `ravn/emu2-cpm86`, branch `local/cpm86`),
  source `src/cpm86.c` (~1575 lines). Full-ish CP/M-86: file system, memory
  allocation, DMA, S_BIOS, program chaining. Runs DR C 1.11 headless.
- **unicorn** = `open-watcom-v2/contrib/ravn/cpm86run_unicorn.py` (~656 lines).
  A deliberately minimal **console + compute + time** harness over QEMU's CPU
  core, used as an *independent* result oracle (not a file system). "Full-speed
  rule": a plain output run has only the INT hook, no per-block callback.

## Top-level BDOS functions each implements (measured from source, 2026-08-21)

emu2 (`switch(func)` in cpm86.c, 4-space cases only):
`0 1 2 6 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 29 30 31 32
33 34 35 36 47 50 51 53 54 55 56 57 58 105 143 152`
(NB: the `case 3:`/`case 4:` in cpm86.c are **S_BIOS subfunctions** inside
func 50 — CONIN/CONOUT — NOT top-level BDOS 3/4.)

unicorn (`func == N` in cpm86run_unicorn.py):
`0 1 2 5 6 9 10 11 12 13 14 25 104 105 155`

## The complementary gap (the headline)

| BDOS | Name | emu2 | unicorn | note |
|------|------|:----:|:-------:|------|
| 3  | A_READ (AUXIN / reader in)      | ✗ | ✗ | character device, nobody has it |
| 4  | A_WRITE (AUXOUT / punch out)     | ✗ | ✗ | character device, nobody has it |
| 5  | L_WRITE (list / LST: output)    | ✗ | **✓** | unicorn only |
| 7  | Get IOBYTE                       | ✗ | ✗ | redirection control byte |
| 8  | Set IOBYTE                       | ✗ | ✗ | redirection control byte |
| 104| T_SET (set date/time)           | **✓** | **✓** | now in emu2 (44270a1) |
| 155| T_SECONDS (get time + seconds)  | **✓** | **✓** | now in emu2 (44270a1); self-timing |
| 15..36 | file system (open/read/... FCB) | **✓** | ✗ | emu2 only (by design) |
| 26/51 | F_DMAOFF / F_DMASEG           | **✓** | ✗ | emu2 only |
| 27/29/30/31 | alloc/RO vec, attrib, DPB | **✓** | ✗ | emu2 only |
| 47 | P_CHAIN                          | **✓** | ✗ | emu2 only |
| 50/51 | S_BIOS / DMA seg              | **✓** | ✗ | emu2 only |
| 53..58 | MC memory allocation         | **✓** (55/53/57; 54/56 stub) | ✗ | emu2 only |
| 152 | F_PARSE                         | **✓** | ✗ | emu2 only |

**Sharpest finding for the redirection thread:** the work that started this whole
line of investigation was *stdin/stdout redirection under CP/M-86*. The BDOS
character-device functions that redirection is built on — **3 (AUXIN), 4 (AUXOUT),
5 (L_WRITE), and the 7/8 IOBYTE pair** — are almost entirely absent: emu2 has
NONE of them, unicorn has only L_WRITE (5). A program that writes to LST: or PUN:,
or reads RDR:, or consults/sets the IOBYTE, silently hits the UNIMPLEMENTED
default (emu2 returns 0xFF; unicorn stops with `BdosUnimplemented`).

**Second finding:** emu2 has `105 T_GET` but not `104 T_SET` / `155 T_SECONDS`.
That is exactly why stdcbench self-timing runs on the Unicorn runner and real
MAME rc759 but **NOT under emu2** (see MEMORY.md notes marked "(not emu2)").

> **UPDATE 2026-08-21 — emu2 now implements 104 + 155.** Filed as issue #14,
> fixed in ravn/emu2-cpm86 `44270a1` (branch `local/cpm86`). emu2's BDOS clock
> was also switched from the host wall clock (`time(0)`, which barely advances
> while emu2 races through the benchmark in a fraction of a real second) to a
> **deterministic instruction-count virtual clock**: absolute time = wall clock
> captured once at first use + emulated seconds = `cpuGetInstructionCount() /
> CLOCK_HZ`, tunable via `EMU2_CPM86_CLOCK_HZ` (default 300000 instr/sec). This
> mirrors the Unicorn runner's code-byte clock (`ticks / CPM86_CLOCK_HZ`). Both
> now give a reproducible, work-proportional timer.
>
> **Precision note (the 1-second wall):** T_SECONDS returns *whole* BCD seconds
> — there is no sub-second field in the TOD struct, so 1 s is the hard interface
> resolution on both emulators AND real hardware (the finer XIOS Int 28h fn 19
> "16 ms counter" is NOT maintained on the real RC759, which is why portme.c
> abandoned it). "More precise" therefore means (a) deterministic + reproducible
> instead of host-wall-clock noise — the real emu2 win — and (b) tuning CLOCK_HZ
> so the benchmark window spans enough emulated seconds that ±1 s quantisation is
> a small relative error. It does NOT mean sub-second resolution.
>
> **Unicorn caveat:** its `ticks` clock only advances when the block hook is
> installed, i.e. in `--count`/`--ticks` runs (the FULL-SPEED RULE keeps plain
> runs callback-free). A self-timing program run *plain* sees ticks==0 → no
> elapsed time. Run stdcbench with `--count` (build-owc-drc.sh now does).
>
> Regression oracle: `watcom-cpm86-libc/build-tsecs.sh` + `test/tsecs_test.c`
> (open-watcom-v2 `d3717b361d`) — gates ELAPSED>0, determinism, CLOCK_HZ
> scaling. Verified: emu2 66→133 s, Unicorn(--count) 186→373 s when HZ halved.

## unicorn's gaps are BY DESIGN; emu2's are genuine holes

- unicorn is a compute/console/time oracle — no file system, no memory
  allocation, no DMA. Missing 15..58/152 is intentional and should stay that way
  (adding a file system would defeat its "independent, no shared code with the
  build toolchain" purpose). The only console-adjacent thing it lacks that a
  compute test might touch is 3/4 (aux) — rarely used by benchmarks.
- emu2 aims to be a faithful CP/M-86 machine, so its missing character-device
  and time functions ARE real fidelity gaps. Filed as issues (2026-08-21):
  - **ravn/emu2-cpm86 char-device issue** — 3/4/5 + 7/8 (AUXIN/AUXOUT/L_WRITE +
    IOBYTE). Ties directly to the redirection theme.
  - **ravn/emu2-cpm86 time issue** — 104/155 (T_SET/T_SECONDS); complements the
    already-present 105, unblocks self-timing benchmarks under emu2.
    **DONE 2026-08-21** (issue #14, commit `44270a1`).
  - **ravn/emu2-cpm86 filesys-completeness issue** — 28 (DRV_SETRO), 37
    (DRV_RESET), 40 (F_WRITEZF), 52 (F_MULTISEC).
- Already-tracked emu2 gaps (do NOT re-file): 54/56 abs alloc (#10), 8080 base-page
  layout (#12), char-device 3/4/5+7/8 (#13), filesys 28/37/40/52 (#15), RSX bits (#18).
- **#11 (BDOS 59 P_LOAD) CLOSED 2026-12-08** — implementeret i upstream commit `72fe3bd`
  (PR #49); `case 59: cpm_pload()` nu i koden.
- **Nye issues 2026-12-08**: #20 (BDOS 129 M_FREE/M_FREEALL mangler mellem 128/130),
  #21 (P_LOADEG fn 60 — extra-group loading), #22 (P_GETPID fn 66 — PD segment).
  Se `gh issue list --repo ravn/emu2-cpm86`.

## How to re-derive this table (do not trust memory)

```
# emu2 top-level BDOS cases:
sed -n '/switch(func)/,/^}/p' emu2-cpm86/src/cpm86.c | grep -E '^    case ' \
  | grep -oE '[0-9]+' | sort -n | uniq
# unicorn:
grep -oE 'func == [0-9]+' open-watcom-v2/contrib/ravn/cpm86run_unicorn.py \
  | grep -oE '[0-9]+' | sort -n | uniq
```
