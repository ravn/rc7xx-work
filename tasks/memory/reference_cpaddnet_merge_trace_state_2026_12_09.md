# CPADDNET merge reproduction — full trace state (2026-12-09 handoff)

Task: byte-exact reproduction of DR Concurrent CP/M-86 v3.1 net-merged oracles
by running the factory merger `cpaddnet.cmd` under emu2 (`/Users/ravn/z80/emu2-cpm86`).
Oracle: `tasks/rc75x-ccpm/dist/sw1400-v2.3/disk3/ccpm1r.sys` = 123136 B
(workspace-root `tasks/`, NOT `rc700-gensmedet/tasks/`).
My runs produce **123776 B (+640)**. Inputs byte-identical -> divergence is an
emu2 answer or runtime data, not the inputs.

## CORRECTIONS + new state, same-day segment 2 (READ THIS FIRST)

**Mapping truth (supersedes all "flat = file_off + 0x900" claims):** all four
files (ccpm1.sys, drnet.cmd, cpaddnet.cmd, ccpm1r.sys) are DR **OVLY** images
(sig word 0x0901/0xb101 family), header 16 B = [sig, segsize, segsize, 0x0200,
codestart=0x106.., 0, codestart]. emu2 loads them RAW (no OVLY relocation).
Trace IP (CS=0098) == offset in **`scratch/tmp/cpgennet-probe/bd28/code.bin`**
(24576-B dump of the real loaded segment; phys 0x980+IP). File offset != IP.
Any conclusion from pre-OVLY-disassembly disasm (bd6 "decision function
0x1428-0x1572", bd20 forced-jmp falsification, "div-7") used WRONG BYTES.

**Verified this segment (from code.bin disasm + bd30-bd36 traces):**
- `0x3406`/`0x33EA` are **shr/shl 32-bit pair by CL** (loop shr/r/rcr) — NOT
  div/mod. The "div-7" was CL=7 => /128. Trace bd32: decision-function shift
  input is CONSTANT dword 0x00000080 => result 1 (973x).
- Comparators: `0x22b3` = "two far dwords EQUAL" (1 if eq), `0x22cb` = "NEQ"
  (1 if neq), `0x22da` = pair-core via `0x219b`. (Node text below has these
  wrong — this is the capstone-verified truth.)
- Decision fn (~0x13F0, real IPs): `0x301d`(sel 0x21) returns count ->
  size=count*0x80 via `0x3422`; **KEEP-exit at 0x156A when size==0** (hit 242x
  in my run); else 0x1575 -> f=0x22 sub-call -> 0x1604 `CALL 0x219b` writes
  (far copy). `0x301d` di>1 branch uses global `[DS:0x1012] sar 12`; bd36
  watch phys 0x5110-17: **[0x1012] is NEVER written at runtime** (stays image
  init value) — the f=0x22 fail-path 0x15B9 never executes.
- bd33 full BDOS trace: f=33 x1946, 1a x1946, 21 x979, 22 x967 — ALL return 0
  (success); no visible OS error anywhere.
- Byte-diff structure mine(123776) vs oracle(123136) vs base(95104): lcp is
  only 10 B (OVLY header +0x0A/+0x0E fixups differ on both). **mine==base
  exactly 0xCF18..0x17350** (base copied verbatim). oracle==mine (unshifted)
  0x000F..0x1620, 0x164C..0x6BDA, then mismatch windows: 0x6BDA-0x6C13,
  0xCEE0-0xD086 (422 B), 0xD086-0xD75A (692 B), then **periodic stride-48
  12-B-diff entries 0xD892..0xE44A** (this is the BDOS jump-table region:
  mine keeps base ptr words 6cae/6cb8/6cc2/6ccc/6cd6/6cea, oracle ZEROES
  them and has its own 6c9a@0xD87B, 6cca@0xD8AA), window 0xE44A..0xE6DC
  (~658 B = the "deleted table"), then more 100-6000 B windows to 0x16FFB;
  from ~0x1F000-0x20000 on, oracle[i]==mine[i+640] holds exactly (pure
  640-byte compaction). => The factory merge REPLACES/renumbers BDOS dispatch
  entries (deleting DRNET-replaced ones) — "keeps 656-B table" is my run's
  shorthand for "did not renumber the dispatch table".

**NEW PRIME LEAD (unverified): the real RC-lineage tool.** `dist/rr3.1-d2/`
contains **`rcaddnet.cmd`** (35200 B), **`rcgennet.cmd`** (46976 B),
`rnet.cmd`, `netdrv.rsp` — RC-branded successors of cpaddnet. rcaddnet strings:
"DRNET.CMD", "NETDRV.RSP mangler i styresystemet, kald GENCCPM igen og
inkluder", "RCADDNET: %s%s" (Danish = built for this market). Since the
oracle ccpm1r.sys is the RC-shipped product, the factory merger was probably
**rcaddnet (or rcgennet), not DR cpaddnet** — which would explain systematic
keep-vs-delete differences. Run under emu2: bails after ~17 BDOS calls;
executes at CS=0237 IP=00D1 issuing BDOS f=0x48/0x9c/0x8f/0x8f (invalid) from
00d1/0237 => OVLY overlay-segment load/relocation is NOT implemented in emu2
(dos_read_overlay handles MZ relocs only; OVLY raw). Next: implement OVLY
segment relocation in emu2 (dos.c ~1462 4B03 handler + loader.c:791) OR run
rcaddnet on real DR CP/M-86 in MAME (rc702sem702 boots CP/M-86 per
`mame rc702sem702 -flop ...cpm86`). If rcaddnet under a correct loader yields
123136 == oracle, case closed.

emulators-instrumentation added this segment (emu2 UNCOMMITTED):
EMU2_NO_EOF_ZERO (dos.c), EMU2_TRACE_JCC, EMU2_TRACE_CALLARGS (cpu.c — must be
in do_instruction NOT do_instruction_limited), EMU2_DUMPMEM atexit (main.c),
EMU2_TRACE_BDOS already existed (cpm86.c). Run recipe unchanged (bdNN dir +
recopy ccpm.sys from disk2 each run; bd26 merger copy is PATCHED, use bd7).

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

> **CAVEAT (2026-12-09 late):** the branch mapping in this section was later
> **retracted** — see "Late-segment update" below. The helper identifications
> (0x2333 far-dword==0 test, 0x346a div-by-7, wrappers) stand; the claim that
> gate 0x1438/0x1448 selects keep-vs-delete did NOT survive the force-patch
> test (bd20). Note also: in the bd18+ runs, trace IP == file offset directly
> (CS=0098 flat = 0x980+IP is the *loaded* view; disassembling file bytes at the
> printed IP produced coherent code throughout).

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

## Late-segment update 2026-12-09 (bd19..bd23) — decision-fn dataflow cracked to one sentinel

VERIFIED this segment:
1. **Same-DRNET proof**: oracle DRNET region (0x17040) vs mine (0x172D0): 120 bytes
   differ, ALL 16-bit pointers with delta exactly **0x29 paragraphs (= 0x290 B)**.
   Same DRNET build, same base — only divergence = the table deletion (and its
   pointer fixups). Merge model (base minus [0xE5F0,0xE880) + DRNET 0x290 earlier)
   confirmed from the DRNET side too.
2. **Gate@0x1438/0x1448 RETRACTED as the deletion branch** (it was a hypothesis):
   patching file offset 0x1448 `75 03` -> `EB 50` (force jmp 0x149a path B, bd20)
   changed NOTHING. Real code: 0x2333 = far-dword==0 test helper; gate reads
   [bp+c]:[bp+e] = far ptr into 06E1:06D2 stack/DTA area (holds DRNET record-0
   header after SetDTA(06d2)+read => always != 0). NOT the keep/delete switch.
3. **BDOS path**: all OS calls via `int 0xE0` inside wrapper **0x3591**
   (func=[bp+4]; for 1Ah it emits DOS 33h(segment)+1Ah(offset) pair = the
   ubiquitous f=33+f=1a trace pairs); trampoline 0x352a (`mov bp,sp;push di,si;jmp dx`).
   No int 21 in program code. Copy engine writes SEQUENTIALLY: per record
   wrapper(1Ah ->33h+1Ah DMA=DS:off e.g. 15c2:0000->phys 15C20) + f=22 write via
   FCB@0878. Factory "skip" = not copying those records (no special write path).
4. **Descriptor scratch** (DS=04A1:07B8 => phys 0x51C8 base, stride 0x2E; NOT
   file content — arithmetic scratch). Word writes only via store helpers
   0x2189/0x218C (+0x331F/0x3323) from REG-held values. Sequence in bd18 around
   line 161951: desc+2 := 0x00728000 (div-by-7 result family: 0x346a with
   push 0/push 7 on the desc+0x2E dword, caller 0x2725..0x274B; also helper
   0x33EA bit-serial div loop verified: CX=7, AX E500->BX 0072/AX 8000),
   desc+A := same 0x00728000, then **overwritten with 0xFFFF8000** (line 162086).
   The FFFF enters via POP (pushed by caller ~0x26FC region) — computed argument,
   not RAM garbage. Producer: **scan loop 0x26AC..0x26E2**: walks +0x32-stride
   entries from desc+0x32, stops when entry byte == 0x1A or 0x35db (=> far-dword
   zero test at entry+0xB2 via 0x2373) fails; then 0x26FC `sub bx,ax` -> count.
   MY run: scan ends with count that becomes sentinel FFFF -> desc+A != desc+2
   -> EQ-test fails -> keep-table. Factory must get them EQ -> delete.
5. **SetDTA/DMA emulation faithful**: DS at wrapper time = 06E1 (stack seg) /
   04A1 (DS data) exactly as program passes them; DMA=DS*16+DX matches program
   intent (0x74E2, 0x5148, 0x15C20...). Probe reads all succeed (no FAIL traces).
   bd19 added DS/ES to `[dos21]` print (emu2 uncommitted).

STILL OPEN: why the factory scan produced count == desc+2 value. Candidates:
(a) scan-loop termination differs: depends on bytes at desc+0x32.. entries
(phys ~0x51FA+; [0x51F6]=0xE500 div input, [0x51C8]=0x09 byte) and far dword
at entry+0xB2 (phys ~0x527A) — these come from header/probe reads;
(b) **EOF-zero memset fix still NOT A/B tested** (see Next 1);
(c) 0x1A entry absent in my DMA content (scan overrun -> FFFF).

## emu2 instrumentation additions this segment
- `src/dos.c` intr21 `[dos21]` now prints DS/ES too (bd19).
- `src/cpu.c` EMU2_WATCHMEM watch (from earlier) used with 2 ranges
  `lo-hi,lo2-hi2`; NOTE fread into DMA bypasses SetMem watches (invisible).
- Probe dirs bd19 (DS trace), bd20 (forced-jmp cmd, no effect), bd21
  (single-file stderr log), bd22 (watch 15c20 — useless, fread), bd23
  (watch 05630-0565f+051b0-051df — 056xx never touched; FFFF was stack-borne).

## Next experiments (ordered, all cheap)

1. Redo run in fresh dir with correct base `CCPM.SYS` (= disk2/ccpm1.sys 95104 B) +
   `DRNET.CMD`, EMU2_TRACE_RW=1 -> `rw.log`; compare the two probe-read content
   lines (pos=0x6B80 rec 215 -> expect the NOP-sled/BDOS-jump-table region;
   pos=0x7780 rec 239) against what bytes the factory would have read from the
   real DR DOS FCB random-read at those records. bd7's 4 lines (wrong input)
   showed rec 215 = `9090...` NOP sled, rec 239 = zeros — sanity-check vs file.
2. (RESOLVED bd23: 0xFFFF8000 is computed+pushed by caller ~0x26FC, not stale
   memory — see late-segment update.) Next: watch the scan-loop termination:
   reads of desc+0x32 entries (phys 0x51FA+) and far dword at entry+0xB2
   (phys ~0x527A) in the bd18 window; find which entry should have byte 0x1A.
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
