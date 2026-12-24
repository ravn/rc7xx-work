---
name: reference-emu2-tty-fatal-headless
description: emu2 dies via print_error if /dev/tty can't be opened — kbhit is lazy, so headless runs crash mid-execution when the first BDOS fn 11 fires
metadata:
  type: reference
---

# emu2 kills headless runs on first BDOS fn 11 (console status)

**Symptom (2026-12-09, Info-ZIP UnZip on CP/M-86):** `CORNER.ZIP` extraction
dies at a specific file (W8K-1.DAT in this run) with `EXIT=1`, zero stderr
output in the success path. The stopping file is **not** deterministic across
runs — it is wherever the first `kbhit()` call lands.

## Root cause

`src/keyb.c:init_keyboard()` lazily opens `/dev/tty` on the first `kbhit()`
call. If `open()` fails (`ENXIO "Device not configured"` — the typical
`child-of-non-interactive-shell` case on macOS; `ENOTTY` elsewhere) it calls
`print_error()` which is `NORETURN exit(EXIT_FAILURE)`. **The emulator dies
mid-run, taking down the guest.**

Call path in the guest-triggered case:

```
guest BDOS fn 11 (console status)
  → cpm86.c:cpm_con_status()
    → bdos_via_dos(0x0B)        # routes to DOS INT 21h fn 0B
      → dos.c:intr21 (fn 0x0B)
        → kbhit()
          → init_keyboard()
            → open("/dev/tty", O_NOCTTY|O_RDONLY)  # fails
              → print_error(...) → exit(1)
```

UnZip calls fn 11 periodically for Ctrl-C abort checking (not per-file —
it's based on how often the main extract loop polls). First poll fires at
an arbitrary point in the extraction; that is the file that "fails."

## Why this is misdiagnosed

- No clear error in stdout (UnZip never wrote one, it was still running).
- The `/dev/tty` error IS on stderr but merged late in `> out.txt 2>&1` (stderr
  unbuffered, stdout buffered — the error appears at the TOP of out.txt
  because stdout was still buffered when exit flushed it; looks like a
  startup failure that was somehow recovered from).
- EXIT=1 matches many other legitimate paths (DOS 4C 01, print_error,
  signal-killed exit_handler), so it doesn't point anywhere specific.

## How it was found (keep this technique)

1. `EMU2_RAMDUMP=foo.bin` already dumps 1 MB of guest RAM at exit.
2. Added `<path>.cpu` sidecar with final CS:IP/registers (tiny patch to
   `main.c:dump_ram_on_exit`).
3. Instrumented every `exit()` call site in emu2 with a one-line stderr
   print of CS:IP + path identifier (`DOS 4C`, `BDOS 0/143`, `cpu_trap`,
   `print_error`). First reproduction showed:
   `[emu2] print_error exit at guest CS:IP=0098:1F5F`.
4. That immediately named `print_error` and pointed at `init_keyboard`.

The RAM dump itself was not what cracked it — the exit-site instrumentation
was. Keep both in reserve: dump for structural guest state (FCB tables,
heap, buffers), sidecar for the "where did the trap fire" question.

## Fix

The headless fix is committed as `4416e08` and is included in
`emu2-cpm86`'s `local/cpm86` branch.

`init_keyboard` degrades to "no keyboard" when `/dev/tty` won't open.
The original patch in `src/keyb.c` guarded with a `tty_open_failed` flag;
subsequent `kbhit()` returns "no key ready":

```c
static int tty_open_failed = 0;
static void init_keyboard(void) {
    if (tty_fd < 0) {
        if (tty_open_failed) return;
        tty_fd = open("/dev/tty", O_NOCTTY | O_RDONLY);
        if (tty_fd < 0) {
            tty_open_failed = 1;
            fprintf(stderr, "%s: warning: /dev/tty not available (%s); "
                    "running headless, keyboard disabled.\n",
                    prog_name, strerror(errno));
            return;
        }
        atexit(exit_keyboard);
    }
    set_raw_term(1);
}
```

With the fix: CORNER.ZIP extracts all 16 files, EXIT=0, all CRC-32s match
`tests/corner/expected_extract.json`.

## Upstream status

Issue filed on `johnsonjh/emu2-cpm86` 2026-12-09 — see that tracker for
the full repro + proposed patch. Upstream PR not yet opened (waiting for
issue triage per the two-target routing rule
[[feedback_upstream_routing_two_targets]]).

## Unrelated fixes made in the same session (keep — they were real)

- `unzip60/cpm86`: `USE_FWRITE` + `_IONBF setvbuf` in `open_outfile` — the
  pre-existing write path had its own correctness bug (earlier commits).
  Correct, independent.
- `watcom-cpm86-libc/port/diskio.c`: invalidate `cache_fp` when a
  `dfile_t` slot is reused. Correct, independent. Fixed REPEAT1.DAT
  truncation (earlier in the session).

## What was NOT the bug

- **Not** an `ioalloc.c:59` FAR/NEAR malloc truncation. `_FP_BASE(fp)` is
  `unsigned char *`, which in Watcom large model is **FAR by default** —
  there is no truncation. Opus's hypothesis was wrong; verified against
  `bld/lib_misc/h/rtdata.h` where `_FP_BASE` is defined, and against
  `lib_malloc` which expands to `malloc` (also far in large model).
  Do not re-chase this.
