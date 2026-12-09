# CPADDNET merge reproduction — full trace state (2026-12-09 handoff)

Task: byte-exact reproduction of DR Concurrent CP/M-86 v3.1 net-merged oracles
by running the factory merger `cpaddnet.cmd` under emu2 (`/Users/ravn/z80/emu2-cpm86`).
Oracle: `tasks/rc75x-ccpm/dist/sw1400-v2.3/disk3/ccpm1r.sys` = 123136 B
(workspace-root `tasks/`, NOT `rc700-gensmedet/tasks/`).
My runs produce **123776 B (+640)**. Inputs byte-identical -> divergence is an
emu2 answer or runtime data, not the inputs.

## The core anomaly (verified symptoms)

Factory run: base compacts -0x290 (656 B): BDOS function jump table at
c1[0xd75c..0xd9ec) (ccpm1.sys 0xd764, stride-10 entries, ptrs 0x6BAA+8i) is
DELETED from the base copy; grp1 out len 0x107a -> 0x174b (+0x6d1); min
0x107a -> 0x1051; output 0x1E100 B / 962 recs.
Mine: verbatim base copy; grp1 len -> 0x1774 (delta vs factory +0x29 = 41 B);
min stays 0x107a; alloc = 0x1E38 paragraphs (BDOS f=37); output 0x1E380 / 967 recs.
Delta between group-len sums: mine 0x1E27 para, factory 0x1DFE para — alloc
tracks the group table the tool built, so the deletion decision happens
BEFORE the alloc (trace line ~165999 of the 2.375M-line bd6 cpu log).

## Tool anatomy (cpaddnet.cmd, 24192 B, self-relocating)

Code grp at file 0x80 len 0x4090 loaded at para 0x98; flat = file_off + 0x900.
CPU logs show CS:IP with raw IP, CS=0098 -> flat = 0x980 + IP.
`dis/cpaddnet.asm` = flat `00980:` disasm; `/tmp/full.asm` = seg-relative (= flat - 0x980).
TRAP: the CMD loader applies fixups — runtime bytes at hot addresses can differ
from file bytes (flat 0x1273 executes `E9A400 JMP 131A` while file has `55` push bp).
Trust the cpu-trace disasm column, not static file disasm, at hot code.
Hot wrappers (flat): 0x2174/0x217B far-read dword thunk (PUSH ES:[BX+2]; PUSH ES:[BX]; JMP DX);
0x22DA 32-bit compare (pops ES,BX,DX,CX,AX; SUB/SBB; returns 1 if NEQ at 0x22C0, 0 if EQ at 0x22C6);
0x2345 far read word / 0x233A far write word / 0x2180 far fill;
0x22CB/0x22B3 write/close helpers; 0x16B6 open helper (AX=handle, -1 fail);
0x301D record-read loop (SetDTA pair + random read + compare);
0x3317/0x3325 far-copy/init helpers; 0x3406 div-mod 32/16; 0x3422 record-read (BX=buf, AX=0x80);
0x3511/0x3527/0x3531 SetDTA-pair wrapper (CX=0x33 then 0x1A; returns 3527/3531 = the ubiquitous trace "from");
MC_ALLOC wrapper flat 0x1273->jmp 0x131A: func [bp+4]->CX, lds dx [bp+6], int 0xE0, ret.
BDOS wrappers at 0x125b, 0x1273. Banner "DR Net System File Creation Program Release 1.0 03-23-84".

BDOS call inventory (f=33 x1946, 1a x1946, 21 x979, 22 x967, 02 x337, 23 x2,
37 x1 = THE alloc, 0f x3, 13 x2, 10 x2, 16 x1, 00 x1 terminate).
The f=37 MC_ALLOC executed at bd6 cpu log line 165999: `0098:0900 INT E0`,
CX=0037 DX=06CD BX=0700 (MCB descriptor at DS:DX, size word at MCB+2 = 0x1E38).

## Decision function (found this segment, bd6 cpu trace)

Flat 0x1428..0x1572, a per-file helper executed hundreds of times (also inside
the main copy loop; 300+ hits on the 0x1502 compare). Shape per execution:
1. prologue zeroes [BP-1A/-18]; CALL 0x3406 (div by 7 of [BP+0C..E]);
2. CALL 0x22DA compare -> if EQ jump 0x1483; else far-read/write +2 patch at 0x14A6..0x14B1 (buf+0x02 word += 2);
3. CALL 0x3422 twice (record reads 0x80 into [BP+04] buffer at offsets derived from div result);
4. 0x14EA-0x1502: far-read dword at ES:[BP+04]+2 and +0x0A (thunk 0x2174), compare via 0x22DA;
5. if NEQ (0x1508 JZ not taken): read word, ADD 0x0A, write back via 0x233A (0x151B..0x1526) —
   i.e. a group-table len word += 10 on mismatch;
6. 0x1529 CALL 0x22CB; if AX!=0 error path 0x153E-0x1556; else 0x1558 CALL 0x22B3 (close), JMP 0x16C7.

In MY run the two probe executions compared dwords **0x00000080 vs 0xFFFF8000**
(sentinel-looking value!) at ES=04A1: 07BA/07C2 (pass 1, [BP+04]=0x07B8 = DTA 0x738+0x80)
and 071A/0722 (pass 2, [BP+04]=0x0710; DRNET pass). Both NEQ -> both took the
+0x0A patch path (0x150A..0x1526 executed). In the factory run at least one of
these comparisons must be EQ (or the buffer content differs) — the 0xFFFF8000
operand is the prime suspect: uninitialized/unwritten memory in emu2 vs real
record bytes on the factory machine, OR my EOF-zero fix changing what a
past-EOF probe read leaves in the buffer (CCPM file has 743 recs so probe recs
0xEF/0xD7 are in-range; DRNET has 229 recs so rec 0xEF=239 is PAST EOF).

Related static find (earlier segment, /tmp/full.asm seg-rel ~0x24e): branch
`mov ax,[bp-0xa5]; and ax,0x40; or ax,ax; je 0xbe1` in the alloc-size function
(the one summing 5 stride-9 group-table len words + round8(X)+round8(Y)+8) —
candidate deletion trigger; alloc accum at [bp-0x89]; MC_ALLOC via
`push SS:[bp-0x8b]; push 0x37; call wrapper`.
Probe record numbers (0x6B80/128=215 and 0x7780/128=239) are computed at
runtime; no relevant immediates in code.

## emu2 instrumentation state (ALL UNCOMMITTED in /Users/ravn/z80/emu2-cpm86)

- `src/dos.c` dos_rw_record_fcb ~573: `[rw]` stderr trace under EMU2_TRACE_RW=1,
  NOW extended to print first 32 bytes read (n=, bytes=...) AFTER fread.
  Reads reach this fn via DOS 0x21 random-read (dos.c case ~1882) and seq read (1817).
- `src/dos.c` dos_rw_record_fcb tail: EOF-zero fix — past-EOF read memsets buffer
  and returns 1 (EOF). SUSPECT for the probe divergence; not yet A/B tested.
- `src/dos.c` intr21 head ~1572: `[dos21]` AX trace; 0xC2 gateway branch ~1579: `[call21]`.
- `src/loader.c` mem_alloc_segment ~633: `[alloc] size=... par from CS:IP`.
- `src/cpm86.c` intr_cpm_bdos ~1377: `[bdos] f=..` trace (EMU2_TRACE_BDOS=1);
  MC_ALLOC case 53/55 ~1643 (MCB at DS:DX, size=get16(mcb+2));
  stack-descriptor fix in parse_header ~369 (earlier session, needed for boot).
- CPU single-step: EMU2_DEBUG=cpu -> `<prog>-cpu.0.log` (regs + disasm/line,
  ~400 MB full run). Build: `make --no-print-directory -j8` in emu2-cpm86.

## Trace artifacts (scratch/tmp/cpgennet-probe/)

- `bd6/cpaddnet.cmd-cpu.0.log` — THE dynamic artifact, 2375405 lines, full run
  (output 123776 B). Key anchors: MC_ALLOC INT E0 line 165999; decision fn
  window lines ~161311..165777 (pass1 301D at 161400, compare 161902; pass2
  301D 162632, compare 163134).
- `bd3/` — EMU2_DEBUG=dos + EMU2_TRACE_BDOS (D-21xx lines, probe FCB rn=00:ra=000000ef/000000d7).
- `bd7/` — first content-fingerprint run was done with WRONG INPUT (see trap
  below, only 4 [rw] lines). NOW RE-PREPED: `CCPM.SYS` = fresh 95104-B base from
  `tasks/rc75x-ccpm/dist/sw1400-v2.3/disk2/ccpm1.sys`, `drnet.cmd` 29312 B.
  Next action: `cd bd7 && EMU2_TRACE_RW=1 /Users/ravn/z80/emu2-cpm86/emu2 cpaddnet.cmd </dev/null >run.out 2>rw.log`
  then inspect the `[rw] ... bytes=` lines for the two probe reads (pos=27520=rec215,
  pos=30592=rec239). Output should become 123776 again (verify!) before comparing contents.
- `dis/` capstone disasms; `expect_cpgennet.py` pty driver (for later addnet.cmd work).
- Tool runs with stdin from /dev/null, no prompts, reads `CCPM.SYS` + `DRNET.CMD`
  (hardcoded names), writes `CCPM.SYS` (banner says "Writing completed system to CCPM.SYS").

## TRAP (bit me twice): case-insensitive filesystem overwrite

The tool OUTPUT `CCPM.SYS` is the same file as input `ccpm.sys` on macOS
case-insensitive APFS. bd6/bd7 dirs now contain a MERGED 123776-byte ccpm.sys,
not the 95104-byte base! **Always re-copy fresh inputs per run:**
`cp /Users/ravn/z80/tasks/rc75x-ccpm/dist/sw1400-v2.3/disk2/ccpm1.sys ./CCPM.SYS;
cp /Users/ravn/z80/tasks/rc75x-ccpm/dist/sw1400-v2.3/disk2/drnet.cmd .`
(drnet.cmd 29312 B is
fine — tool writes only CCPM.SYS). bd7 must be redone with the true base.

## Next experiments (ordered, all cheap)

1. Redo run in fresh dir with correct base `CCPM.SYS` (= disk2/ccpm1.sys 95104 B) +
   `DRNET.CMD`, EMU2_TRACE_RW=1 -> `rw.log`; compare the two probe-read content
   lines (pos=0x6B80 rec 215 -> expect the NOP-sled/BDOS-jump-table region;
   pos=0x7780 rec 239) against what bytes the factory would have read from the
   real DR DOS FCB random-read at those records. bd7's 4 lines (wrong input)
   showed rec 215 = `9090...` NOP sled, rec 239 = zeros — sanity-check vs file.
2. Find who writes 0xFFFF8000 at 04A1:071C/07C4 (or whether it is never-written
   memory): trace backwards in bd6 for the far-write helper 0x233A executions
   targeting 071C/0722/07C2/07C4, and check what SetDTA was active. If never
   written by tool: it is stale buffer memory -> factory had record bytes there.
3. A/B the EOF-zero fix: gate the memset(buf,0,rsize) behind env var; run with
   it disabled (leave stale buffer) and with forced-error answer; watch output size.
4. If needed: instrument BDOS/DOS return AL per call (esp. f=21/0x21 reads past
   EOF on DRNET rec 0xEF > 229 recs — what does REAL DR DOS return? verify from
   RBIL/dosemu docs, not from memory) — the mismatch sentinel 0xFFFF8000 pattern.
5. After root cause: cmp output vs disk3/ccpm1r.sys == 0; then s/rs variants
   (addnet.cmd 12544 B exists in disk2), 4-series (ccpm4.sys), build_all.sh wiring.

Related memory: `reference_asm86_emu2_dialect.md`,
`feedback_two_error_spaces_and_measured_proxies.md` (oracle rules — run the
oracles on the FINAL source; capstone is a counter-offer, not the judge),
`reference_cpm86_emu2_p_load_reloc.md` (CMD relocation), `reference_emu2_variants.md`,
`reference_emu2_workspace_location.md`, `feedback_emu2_missing_functionality_issues.md`,
`reference_emu2_tpa_pool_fidelity.md`.
