---
name: project_cpm86_release_notes_staging
description: Running staging file for CP/M-86 Watcom clib release notes -- items to fold into eventual public notes.
metadata:
  type: project
---

Release-notes staging lives in the OW fork at
`open-watcom-v2/contrib/ravn/watcom-cpm86-libc/RELEASE_NOTES_STAGING.md`.
When a release is cut, source the public notes from that file (plus any
newer items landed since this memory was written).

**Why:** The user asked that material raised in conversations (not just
code commits) make it into public release notes. Without a staging file
these points vanish between sessions.

**How to apply:** When landing a user-facing change in the CP/M-86 Watcom
clib / tooling area, append a note to `RELEASE_NOTES_STAGING.md` in the
same commit. When preparing a release, read the staging file first and
fold its items into the cut.

Items the user specifically wants preserved from the 2026-12-05/06
session (see staging file for the full write-up):

1. **Model/platform portability**: s/m models run on original DRI CP/M-86
   1.x; c/l models require Concurrent CP/M-86 because compact/large crt
   calls BDOS fn 128 (`M_ALLOC`) at startup. Target is RC759/CCP/M.
2. **Why plain CP/M-86 has no memory manager**: a .CMD owns its TPA
   outright from loader-tildelte segmenter; there is no per-grow syscall
   (unlike DOS AH=4Ah). Memory manager (fn 128-132) was added in
   Concurrent CP/M-86.
3. **`cpm86run_unicorn.py` M_ALLOC/M_FREE/M_FREEALL** implementation:
   bump allocator at paragraphs 0xC000-0xF000. Unblocks c/l matrix.
4. **`cpm86run_unicorn.py --trace [N]`** diagnostic: ringbuffer dump of
   last N instructions + register state on exit; BDOS calls logged
   inline. Was the tool that pinpointed the missing M_ALLOC.
5. **`cpm86run.py` retired** — Unicorn is sole in-tree Python runner;
   emu2 covers disk/file I/O.

Related: [[project_owcc_cpm86_open_issues]]
