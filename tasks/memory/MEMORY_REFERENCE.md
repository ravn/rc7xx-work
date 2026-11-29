---
name: memory-reference
description: Low-frequency reference facts (z88dk/llvmz80 integration notes, host/user profile, bitsavers, tooling daemons) — relocated out of the MEMORY.md index 2026-11-29 to keep the always-on index under the read limit
metadata:
  type: reference
---

Read this file when working on z88dk/llvmz80 integration, host/tooling setup,
SDCC/z88dk link details, or whenever a MEMORY.md pointer names it. Rules with
HARD markers stay in the always-on index; this file holds reference facts that
are consulted on demand rather than every response.

## z88dk / llvmz80 integration

- **[EXX-protokol: z88dk 32-bit kerne-ABI + legalizer](reference_exx_protocol_z88dk_32bit.md) — addSym; EXX uses/defs; gem IX ved dynamic frames**
- [llvmz80 native runtime (bridge-eliminering)](project_llvmz80_bridge_elimination.md) — RTLIB + sdcccall(0); strict NaN-tests PASS
- [C_LINE debug + z88dk-dis -c](reference_z80asm_c_line_debug.md) — z80asm source maps; z88dk-dis -c shows source in disassembly
- **[z88dk llvmz80 evaluation doc](reference_z88dk_evaluation_doc.md) — tasks/z88dk-llvmz80-evaluation-2026-07-21.md; update after bridge/benchmark/float change**
- **[zsdcc 4.5 BSS duplication](reference_zsdcc_bss_duplication.md) — .h i ucpp cwd / explicit = 0 / pragma constseg trigger data_compiler duplikering; byg fra /tmp med headers i inc/ subdir (ravn/z88dk#88)**
- **[sdcc _memcpy stub fix](feedback_sdcc_memcpy_stub_fix.md) — z88dk z0.lib conflicts w/ z80_rt.lib; fixed via ___z80_memcpy_builtin + ___memcpy stubs** · **[sdldz80 ar archives](feedback_sdldz80_ar_archives.md) — sdldz80 -k/-l CANNOT resolve ar archives; pass z80_rt.a as direct file arg (fixes #359)**
- [Rebase 2026-11-13](project_llvm_z80_rebase_20261113.md) — main rebased til upstream/main; 16 ravn+6 zlfn-WIP commits; z88dk-wip branch; reimpl-plan
- [Reimplementeringsplan](../llvm-z80/tasks/plan-ravn-commits-reimplementation.md) — 17-trins plan fra upstream/main; Fase 7 = #74 no-callback (kræver fork-owner go-ahead)

## Host, bruger, tooling

- [User Profile](user_profile.md) — experienced dev, Z80/LLVM/SDCC, CLion, Docker, no brew
- [Host: sonnyboy](reference_host_sonnyboy.md) — Ubuntu 26.04 x86_64, /home/ravn/z80, headless; upstream LLVM at ~/llvm-upstream/
- [Bitsavers rsync + 80186/MM58167A fund](reference_bitsavers_rsync.md) — rsync://bitsavers.org/bitsavers/; 80186 TCW-bits + MM58167A reg-kort; PDF'er i scratch/tmp/
- [Copilot tgrep daemon](reference_copilot_tgrep_daemon.md) — CLI's own search-index daemon; CPU-burn = workspace indexing; `kill <worker-PID>` er kun en udskydelse, off-switch er `USE_TGREP=false` i copilot-processens env + genstart

## Måling, test-harness og memory-vedligehold

- **[ticks canonical exit = ED FE trap](reference_ticks_canonical_exit_trap.md) — HARD: ED FE syscall (A=CMD_EXIT, L=code); -output bypassed** · [ticks CP/M harness: ticks_cpm.py](reference_ticks_cpm_harness.md) — `scratch/dcc-clang-bench/ticks_cpm.py`; BDOS stub; ntvcm cycle counts wrong for prefixed opcodes
- **[llvmz80 + z88dk test scripts](reference_llvmz80_test_scripts.md) — `./run-llvmz80-tests.sh test` (816/841); `full` adds torture+utils; rel2elf must be built**
- **[Extract rules from time-sinks](feedback_extract_rules_from_time_sinks.md) — HARD: after long debug sessions, propose new memory rules proactively**

## RC702 / firmware status (reference)

- **[RC700 family + PROM inventory](reference_rc700_family_proms.md) — RC701/702/703; target RC702/ROA375; RC701 has DIFFERENT ports + NO semigraphics**
- [autoload 2 KB recovery progress](project_autoload_2kb_progress.md) — 2216/2048 B (168 B gap); CP(HL) + static frames needed; branch autoload-2kb-recovery-20261009
