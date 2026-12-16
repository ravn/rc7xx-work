---
name: feedback-check-memory-before-coding
description: HARD rule — before starting any substantive coding task, scan tasks/memory/MEMORY.md for rules that apply to this task's area, read the linked files, and name which rules apply in your first response. Don't skip and "rely on the session-start read" — that read happens once; new tasks within the session need their own targeted re-scan.
metadata:
  type: feedback
---

**HARD: Before writing the first edit for any substantive task, scan
MEMORY.md for the sections relevant to that task, READ the linked rule
files for anything that looks applicable, and explicitly name which
rules apply in your first response.  Only then start coding.**

**Why:**  The session-start read of MEMORY.md is necessary but not
sufficient.  A 200-line index is impossible to keep in working memory
across an hour-long session — rules drift out as new context loads.
Specific incidents this rule pins:

  - 2026-06-08, ticks termination investigation: spent ~40 min
    reverse-engineering `ticks.c:1039` HALT semantics from scratch
    before realizing the project already used the `ED FE` syscall
    trap everywhere (z88dk testsuite, `+test` CRT).  A targeted scan
    of MEMORY.md sections 7 (file/script ops) + 8 (test/debug
    discipline) for "ticks" / "exit" / "termination" — and a quick
    grep of `z88dk/test/` — would have surfaced the canonical
    mechanism in under 2 minutes.  See
    [[reference_ticks_canonical_exit_trap]] (the rule that was
    missing, now added) and [[feedback_grep_repo_docs_before_deriving]]
    (related — grep existing project infra before deriving from
    first principles).

  - 2026-08-18, MAME `floptool` missing for the far-heap Phase-A4 disk
    build: hit `make: *** No rule to make target "floptool"` and spent
    three separate `make TOOLS=1 ...` / `make REGENIE=1 TOOLS=1 ...`
    guesses (one of them a full untargeted MAME+tools rebuild) before
    the user pointed out "we've gotten MAME disks working before,
    search the memory." `tasks/memory/reference_mame_regnecentralen_rc75x_imd.md`
    already had the exact answer — "floptool ships with a TOOLS=1
    build" plus the full working command, `make SUBTARGET=regnecentralen
    REGENIE=1 ... TOOLS=1 SOURCES=... OSD=sdl` — because this MAME
    build uses a non-default `SUBTARGET`, which a bare top-level `make
    TOOLS=1` silently doesn't touch. **Trigger to generalize:** an
    unexpected build/tool-invocation failure mid-task is itself a
    "new task" for this rule's purposes — grep `tasks/memory/` for the
    tool/target name (`floptool`, `SUBTARGET`, …) BEFORE trying a
    second variant of the failing command, not just at the task's
    start.

  - 2026-11-26, RC759 RSP reassembly after a COMPACTED resumption: the
    session was handed a task-continuation summary and went straight into
    chunk-ordering archaeology on the .RSP files (stale-bin confusion,
    several probe rounds) — while `reference_ccpm86_rsp_process_model.md`
    already documented the whole layout (header-stripped PD+UDA-first
    placement in ccpm.sys, code-first in the on-disk files, GENCCPM
    mechanism, per-process offsets) AND pointed at the original DRI
    sources (`scratch/ccpm31-src/D7` GENCCPM, `D9` CLOCK.A86) and the
    working DR C toolchain (`rc759-cmd-toolchain/drc-toolchain`, emu2
    headless recipe in `reference_rc759_official_drc_disk.md`). The user
    had to ask "burde du ikke have den viden i hukommelsen?".
    **Trigger to generalize:** a context-compaction summary is a
    SESSION START — the summary's next-steps never substitute for the
    MEMORY.md read; on the first turn of a resumed session, grep
    `tasks/memory/` for the task's domain nouns (RSP, GENCCPM, rasm86,
    …) BEFORE the first investigative tool call.

  - The pre-existing [[feedback_consult_rules_before_acting]] covers
    "before commit/PR/issue" but fires too LATE for many tasks.  By
    the time the commit message is being drafted, the wrong approach
    may already be implemented.  This rule fires EARLIER: before the
    first edit.

**How to apply:**

  1. When the user gives a task, identify which MEMORY.md sections
     plausibly apply (e.g., a compiler change touches §5; a harness
     change touches §4 + §8; a memory-layout change touches §3).

  2. Scan those sections' index lines.  For any line that looks
     even peripherally relevant, READ the linked file (cheap — one
     Read call each).

  3. In your first user-facing response, name the rules that apply.
     One line each is enough: "Applicable rules: `feedback_X`
     (because Y); `reference_Z` (canonical mechanism for W)."

  4. Then start coding.

This is a HARD rule because the cost of skipping is high and not
visible to the user until much later: silent re-derivation of solved
problems, contradictory approaches, time-sink debug loops that the
relevant rule would have short-circuited.

Cross-listed in §1 (always-on for every task-start, not just every
response) and §2 (before any commit — a delayed-fire backup).

Related: [[feedback_consult_rules_before_acting]] (fires at commit
time; this fires earlier), [[feedback_grep_repo_docs_before_deriving]]
(grep project docs/code, this rule scans memory),
[[feedback_extract_rules_from_time_sinks]] (the inverse — propose new
rules after debug loops; this rule prevents the loop by checking
first).

---

## 2026-12-16 incident — partial node read re-derived solved facts (b3b)

While writing the b3b FDC/DMA extraction (§9), I read only the HEAD + TAIL
of `project_rc750_partner_boot_bringup.md` (the 529-line authoritative
node) and classified four port clusters as "unclassified [G]": 0x240
(coprocessor mailbox), 0x250/0x260 (walking-bit), 0x100 (completion-poll),
0x0030-0x0036 (LAN/SIO). ALL FOUR were already resolved in the node's
September section (82730 CA + mailbox, Centronics readback, LAN interrupt
poll, SCSI/Winchester — see extraction doc §9.7/§9.8 after correction).
The committed §9 text contradicted the node's verified facts; corrected
2026-12-16 in both files.

**Rule (extension of the session-start skill):** when a memory node is
cited as authority for ANY conclusion, read the FULL node — head+tail is
not enough. The node's structure (dated sections accumulating corrections)
hides solved facts in the middle. If a node exceeds ~300 lines, read it in
full before writing classifications that say "unclassified/unknown".

**Second lesson (oracle hierarchy):** for "is there a gap in MAME's
behaviour" questions, an empirical oracle (two machines boot and do I/O
with the pattern in question) outranks source-reading inference. The
naive-map+even-byte-ROM question was chased through emumem dispatch
source and hit an unresolved offset-convention contradiction; it was
closed empirically instead: rc750 (DIR A:, snapshot-verified) and rc759
(same pattern, working floppy) both boot with the pattern — no gap. The
dispatch mechanism stayed marked [G]; the behavioural conclusion is [V].
