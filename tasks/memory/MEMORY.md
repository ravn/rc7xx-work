<!-- CANONICAL: tasks/memory/MEMORY.md. Read at session start (CLAUDE.md §Memory).
     Separate files: MEMORY_LAYOUT.md (§3), MEMORY_CODEGEN.md (§5), MEMORY_REFERENCE.md (§5/§12 reference-stof),
     MEMORY_BUILD.md (§4 byggetøj), MEMORY_PARKED.md; entries ≤130 chars; never ~/.claude/. -->
<!-- **HARD** = rule with documented damage or session-ending failure. Other rules: important but lower blast radius. -->

## 0. ABSOLUTE BAN — check before EVERY find/ls/grep/gh/git-push

- **[NEVER traverse outside workspace root](feedback_no_home_search.md) — ABSOLUTE. Root: `/Users/ravn/z80/` (mac) `/home/ravn/z80/` (sonnyboy). No find/ls/mdfind outside.**
- **[Temp files in scratch/tmp](feedback_temp_files_in_scratch.md) — HARD: all temp files in scratch/tmp/, NEVER /tmp/ (prompts user).**
- **[NEVER POST ANYTHING EXTERNALLY WITHOUT EXPLICIT "JA POST DET"](feedback_no_pull_requests.md) — SESSION-ENDING ×2: gh comment POST, `gh pr create`, push til upstream = FORBIDDEN indtil brugeren i DENNE tur skriver ordene. "Naturlig næste skridt"/"tak for review" er IKKE tilladelse. Draft i chat → vent → ALDRIG post selv.**
- **[ALL PRs ALWAYS draft](feedback_upstream_prs_always_draft.md) — ABSOLUTE: `gh pr create` SKAL have `--draft`. ALTID. Ingen undtagelser. Ingen repo-undtagelser. Aldrig non-draft.**
- **[ravn/\* open, upstream NEVER](feedback_ravn_open_upstream_never.md) — HARD 2026-10-11: act directly in ravn/\* (push, comment, close, draft PR); upstream (llvm, z88dk, mamedev, …) requires explicit "ja post" this turn.**
- **[Ravn's patches rebase onto zlfn's decisions](feedback_ravn_patches_rebase_onto_zlfn.md) — HARD 2026-10-11: ravn/llvm-z80 is downstream of zlfn; conflict resolution keeps zlfn's version, cherry-pick ravn-unique on top. Never parallel-implement; wait for zlfn's design.**
- **[zlfn upstream samarbejde: maks 1-2 PRs, ingen paraply](feedback_zlfn_pr_collaboration_rules.md) — HARD 2026-11-15: 1-2 PRs ad gangen i prioriteret rækkefølge; brug write-access til stacked PRs; ingen paraply-PRs.**
- **[NEVER run raw MAME](feedback_mame_always_window_timeout.md) — ABSOLUTE: no raw mame/rc702test; use Makefiles or scripts with -window + timeout.**
- [Reviewer feedback: show before push (non-ravn/\*)](feedback_upstream_review_local_first.md) — on external PRs: show diff/results in chat, wait for OK, then push.
- **AGENTS.md + lignende meta-filer må ALDRIG inkluderes i upstream PRs** — de er lokale arbejdsaftaler, ikke kodeændringer.

## 1. Always-on (every response — genuinely frequent triggers only)

- **[Tal ALTID dansk](feedback_tal_altid_dansk.md) — HARD 2026-11-25: al prosa på dansk; aldrig norsk/nynorsk (ikkje/difor/køyr = rødt flagg).**
- **[Check memory BEFORE coding](feedback_check_memory_before_coding.md) — HARD: scan MEMORY.md, READ linked files, NAME rules in first response, THEN code. `/compact` = new session -> re-read.**
- **[MEMORY.md size check](feedback_memory_size_check.md) — HARD: if read shows "Truncated … of N total" with N>210, flag to user immediately**
- **[Revalidate historical compiler claims](feedback_revalidate_historical_compiler_claims.md) — HARD: re-run before acting on any historical size/speed/miscompile claim**
- **[Rebuild ALL Z80 tools after backend edit](feedback_rebuild_all_z80_tools.md) — HARD: `make toolchain` or rebuild all tools (incl llvm-nm, opt, FileCheck)**
- **[No-op control measurement](feedback_no_op_control_measurement.md) — HARD: baseline/no-op-control/feature-ON three cells; no-op must match baseline**
- **[Token-efficiency](feedback_token_efficiency.md) — HARD: no raw logs in context; long builds in background; handoff file at boundaries**
- **[Bell når klar](feedback_bell_when_ready.md) — HARD: printf '\a' (0x07) som SIDSTE handling ved verificeret segmentaflevering**
- **[To fejlrum + målte proxyer](feedback_two_error_spaces_and_measured_proxies.md) — generator/orakel-adskillelse: fald-skjuler-fejl-rum, DB pr. byte med ERROR NO, modtilbud ≠ dommer, verificér status-præmisser
- **[Show thinking — TIERED](feedback_show_thinking.md) — HARD: full narration at decisions/forks/surprises; one-liners in mechanical loops**
- **[State certainty](feedback_state_certainty.md) — HARD: fact only if verified this session; surface ALL doubt**
- **[Langsommere og grundigere](feedback_langsommere_grundigere.md) — HARD 2026-12-16: kilde-definitioner FØR adfærds-inferens; chip-ID'er fra dokumentation/kildecitat aldrig fra lighed; [G]/[uafklaret]-markér hvad der ikke kan verificeres nu; stop og spørg ved mystiske mønstre (FF50=SCSI-fejlen var udløseren)**
- **[RC750 boot-PROM er en anden AI's](feedback_rc750_bootprom_not_ours.md) — HARD 2026-12-20: rør ikke tasks/rc759-bootprom/ RC750-del; stop og spørg ved kryds**
- **[Arbejd aldrig i /tmp](feedback_no_tmp_work.md) — HARD 2026-12-20: repro/build-artefakter i workspace scratch/, aldrig /tmp**
- [Style](feedback_style.md) — fakta (klar og koncis), ingen ros/komplimenter, ingen undskyldninger, tænk højt
- [Suggest model switch](feedback_suggest_model_switch.md) — flag Opus/Sonnet fit before and mid-task

## 2. Before any commit / PR / issue

- **[Explain before filing](feedback_explain_before_filing.md) — HARD: root cause in chat + explicit per-filing go-ahead; check for duplicates first**
- **[Check data before flagging concerns](feedback_check_data_before_flagging_concerns.md) — tjek peer-tal/præcedens FØR "udestående" flagges; grundløse flag sænker review-kvalitet (cstartcpm 2026-12-06)**
- **[Self-caused bug? reflect](feedback_self_caused_bug_reflect_on_instructions.md) — HARD: if Co-Authored-By: anybody, identify which rule would have prevented it**
- **[File bugs, not fixes](feedback_file_bugs_not_fixes.md) — HARD: upstream filings are BUG REPORTS only; maintainer decides how to fix**
- **[Thorough tests for upstream bugs](feedback_thorough_tests_for_upstream_bugs.md) — HARD: matrix-grade (lit+runtime, negatives+positives+controls)**
- **[Include C tests for regressions](feedback_include_c_code_in_tests.md) — HARD: PR tests must have C in comments + executable .c test in test-runner**
- **[Run tests locally before pushing PR](feedback_run_tests_locally_before_pushing_pr.md) — HARD: never push to PR without running tests locally**
- **[Monitor CI checks](feedback_monitor_ci_checks.md) — HARD: hold øje med CI-checks efter push; de indikerer reelle problemer**
- **[Cross-machine workflow](feedback_cross_machine_workflow.md) — HARD: commit-push at end of every working segment; pull-with-submodules at start**
- **[ravn/llvm-z80 Actions OFF](feedback_ravn_llvm_z80_ci_disabled.md) — HARD: no CI on ravn/llvm-z80; local oracle is the merge gate**
- **[No commit on lit+size alone](feedback_no_commit_first_version.md) — HARD: value oracle (test-runner + MAME) required before commit**
- **[Consult rules before acting](feedback_consult_rules_before_acting.md) — HARD: search MEMORY.md before any fix; commit message includes Rules-checked:**
- **[Grep repo docs before deriving](feedback_grep_repo_docs_before_deriving.md) — HARD: grep for *_REFERENCE.md before re-deriving encodings**
- **[Replicate user's PR text verbatim](feedback_replicate_user_pr_text_verbatim.md) — HARD: copy revised body 1:1 when opening upstream twin**
- **[Issues: own repo first, external never without go-ahead](feedback_issues_own_repo_first.md) — HARD: "lav et issue" → ravn/* fork; external repos require explicit per-issue go-ahead. See [[feedback_no_external_issues]]**
- **[Upstream routing](feedback_upstream_routing_two_targets.md) — HARD: generic-LLVM bugs -> llvm/llvm-project; Z80-specific -> llvm-z80/llvm-z80 only**
- **[MAME upstream routing](feedback_mame_upstream_routing.md) — HARD: never file in MAME without explicit per-issue permission**
- **[No upstream sdcccall discrepancies](feedback_no_upstream_sdcccall_discrepancies.md) — HARD: ABI mismatches are known build-config issues, NOT upstream-fileable**
- **[Never mention zlfn anywhere](feedback_never_mention_zlfn.md) — HARD: never write "zlfn"/@zlfn in repos OR chat; always "the fork owner"**
- [Attribution line on filed issues](feedback_issue_attribution_line.md) — append `--- / _Filed by GitHub Copilot on behalf of @ravn._`
- **[Resolved issues get a comment](feedback_resolved_issue_gets_comment.md) — HARD: commit resolves open issue -> draft comment w/ commit SHA + evidence; per-issue go-ahead; close only on explicit OK**

## 3. Memory layout / linker / address changes

**-> Read [MEMORY_LAYOUT.md](MEMORY_LAYOUT.md) before any linker/BSS/address change**

## 4. Before any build / compile / link flag change

**-> Build-/værktøjsdetaljer (ccache/cmake, ninja-log, docker-shim, zmac, rebuild-scripts, self-compact under bygg) i [MEMORY_BUILD.md](MEMORY_BUILD.md)**

- **[+shadow-isr: EXX/EX AF,AF' ISR context save](reference_shadow_isr_feature.md) — autoload only; rcbios/cpnos unsafe (EXX in division legalizer)**
- **[ZX0 PROMs: optimize compressed, not raw](feedback_zx0_optimize_compressed_not_raw.md) — HARD: autoload metric is compressed B; raw codegen wins can grow the PROM (add a,a chains are ZX0-free)**
- **[#316 adapt to upstream, don't diverge](feedback_adapt_to_upstream_static_frame.md) — prefer build-side (LTO+internalize) or upstream fix; NOT reinstating old AutoStaticFrame** · **[Historical static-frame / closed-world / no-callbacks](feedback_static_stack_nonrecursive_only.md) — superseded by d6658ad; benchmarks revision-specific. See [[reference_z80_ffreestanding_closed_world]] + [[reference_z80_assume_no_callbacks]]**
- **[Short and concise](feedback_short_and_concise.md) — HARD: brief responses/write-ups/filings; deep detail goes in project docs, not the reply**
- **[Check sibling subprojects](feedback_check_sibling_subprojects.md) — HARD: grep siblings for same flag; mirror their wrapping** · **[Symmetric recipes per compiler](feedback_symmetric_recipes_per_compiler.md) — HARD: parallel ifeq COMPILER recipes emit SAME artifact set**
- **[llvmz80 runtime-test gotchas](feedback_llvmz80_runtime_test_gotchas.md) — use -Cg-O2; verify const data in SHELL; classic clib only (newlib abandoned)**
- **[Use --math32 for llvmz80 float builds](feedback_use_math32_flag.md) — HARD: literal --math32; triple-native calls to existing math32 entries; 2.4 facts are not 2.5**
- [Z80 tool paths](reference_z80_tool_paths.md) — full paths + canonical invocations; native llc/clang in llvm-z80/build-macos/bin
- **[Don't kill ninja mid-build](feedback_dont_kill_ninja.md) — HARD: stop SIGINT/TERM, ALDRIG kill -9; fix via ninja -t recompact**
- **[Gem fuld ninja-log](feedback_save_full_ninja_log.md) — HARD: aldrig pipe ninja til grep/tail i background; gem til scratch/tmp/build-<target>.log og grep bagefter**
- **[pgrep BEFORE every new build](feedback_check_pgrep_before_ninja.md) — HARD: `pgrep -f ninja` first; empty task-output ≠ not started; if PID exists → wait, never start another**
- **[Ninja clang+llc together](feedback_ninja_clang_llc_together.md) — HARD: after backend change, `ninja clang llc` BOTH**
- **[ld.lld LTO bypasses addIRPasses](reference_lld_lto_bypasses_addIRPasses.md) — HARD: `-flto` under ld.lld does NOT run custom Z80PassConfig passes (incl. NonReentrant) → silent static-frame regression**
- **[Machine outliner breaks timing asm](feedback_machine_outliner_breaks_timing_asm.md) — HARD: cycle-counted C delays MUST live in `.s`; LTO outlines inner loops with __asm__ volatile("") and corrupts timing**

## 5. llvm-z80 compiler / codegen changes

**-> Read [MEMORY_CODEGEN.md](MEMORY_CODEGEN.md) before any compiler/codegen/ABI change**

- **[Priority: miscompiles first for upstream](project_priority_miscompiles_for_upstream.md) — HARD: rank miscompiles above density/missed-opts; density defers until correctness gate clears**
- **[Z80 interrupt attr = bare RETI by design](reference_z80_interrupt_attr_bare_reti.md) — programmer controls EI via `__builtin_z80_ei()`; do NOT file "no EI" as compiler bug (#317 closed 2026-09-17)**
- **[Fix as close to the source as possible](reference_quad_init_backend_split.md) — HARD: fix in earliest/owning layer; never downstream band-aid**
- **[Z88DK triple trade-offs](reference_z88dk_triple_tradeoffs.md) — triple-shift ændrer float-bredde, 32-bit math-ABI, memset lowering, DWARF-emission; autoload +77 B regression, IKKE netto-win**
- **[emitRawText guard with hasRawTextSupport()](reference_emitrawtext_streamer_guard.md) — HARD: guard every AsmPrinter emitRawText site; object streamer (-c path) crashes without it (#410, d081b0d)**
- **[Test-lagene som de ER i dag](reference_z80_test_tiers.md) — HARD: lag 2 = `z80-test/e2e` via z80-run, ALDRIG `z80-utils/test-runner` (slettet af b1f93c6d); 10 e2e CHECK-tests røde på park-HEAD; check-z80-CI queued siden 11-14**

## 6. Before any MAME / boot / test run

- **[Verify banner timestamp before trust](feedback_check_banner_timestamp.md) — HARD: banner timestamp vs BUILD_INFO_STR before any diagnosis**
- **[Polypascal stage-1/2 flake = MP/M daemon state](feedback_polypascal_stage1_flake.md) — first try make _kill-mpm; sleep 5-8; retry**
- **[cpnos PIO netboot: NO -autoboot_script](feedback_cpnos_pio_netboot_no_autoboot.md) — HARD: any autoboot breaks wall-clock-coupled PIO netboot**
- **[mpm-net2 weirdness: stop+rebuild+restart first](feedback_mpm_server_first_fix.md) — HARD: ANY unexpected mp/m behavior -> stop, rebuild, restart, retry BEFORE theorizing**
- **[Session-start: kill daemons BEFORE first test](feedback_session_start_kill_daemons.md) — HARD: make -C cpnos-in-c _kill-mpm; sleep 8 before first run**
- **[Screenshot to verify](feedback_screenshot_to_verify.md) — HARD: capture MAME screenshot; PASS lines alone are NOT enough**
- **[Visual capture for display path changes](feedback_visual_capture_for_display.md) — HARD: CRT/DMA/8275/display BSS changes need multi-frame video verification**
- **[Black screen is fatal](feedback_black_screen_fatal.md) — HARD: halts all other investigation**
- **[Never concurrent builds, never kill a build](feedback_never_concurrent_or_kill_builds.md) — HARD: one ninja/make at a time; never pkill a build**
- **[Disable MAME audio in ALL tests](feedback_disable_audio_in_tests.md) — HARD: -sound none; CoreAudio causes SIGPIPE under background load**
- **[Headless host = no MAME window](feedback_host_no_graphics.md) — HARD: on sonnyboy use SDL_VIDEODRIVER=dummy**
- **[Lua errors are fatal](feedback_lua_errors_fatal.md) — HARD: any [LUA ERROR] invalidates the run; fix lua, re-run, THEN interpret**

## 7. Before file/script ops

- **[cpmtools at ~/.local/bin](reference_rc759_mame_c_verification.md) — invoke by full path; reads diskdefs from CURRENT DIR (DISKDEFS env IGNORED)**
- **[No stale dump files](feedback_no_stale_dump_files.md) — HARD: rm -f artifact BEFORE producer, every iteration**
- **[No DOTALL backtracking on source](feedback_no_dotall_backtracking.md) — HARD: no re.DOTALL + non-greedy over multi-line source; kill scans >10s**
- **[NEVER unquoted === in shell](feedback_no_double_equals.md) — HARD: zsh silently truncates; use `---` as separator**
- **[NEVER use sed to view files](feedback_no_sed_to_view_files.md) — HARD: use view_file with StartLine/EndLine, NEVER sed shell pipes**
- **[Python pakker: altid i venv](feedback_python_use_venv.md) — brug kun system-wide pakker der allerede findes; nye pakker SKAL i venv, aldrig `pip install` system-wide**

## 8. Test / debug discipline

- **[Boundary codegen needs a runtime fixture](feedback_boundary_codegen_needs_runtime_fixture.md) — HARD: switch/range-check/off-by-one codegen ships a RUNTIME FIXTURE; lit alone insufficient**
- **[Outlier-first, not sweep](feedback_outlier_first_not_sweep.md) — HARD: dig >=1.5x/>=50 B divergences; don't touch every difference**
- **[Verify matrix before theory](feedback_verify_matrix_before_theory.md) — HARD: contradictory cell pattern = stale state; clean + re-verify anchors first**
- **[Compilers agree means harness](feedback_compilers_agree_means_harness.md) — HARD: identical failure on both compilers -> suspect harness/wiring first**
- **[Compare total section sizes](feedback_compare_total_section_sizes.md) — HARD: sum .text+.rodata+.data; per-function .text hides jumptables**
- **[No mental arithmetic in fixtures](feedback_no_mental_arithmetic_in_fixtures.md) — HARD: tool or trivial math only for expected values**
- **[Diff binaries before blaming codegen](feedback_diff_binaries_before_blaming_codegen.md) — HARD: cmp -l FIRST; byte-identical = environmental**
- **[Verify writes before chasing reads](feedback_verify_writes_before_chasing_reads.md) — HARD: instrument around the store first**
- **[A/B before blaming test-runner](feedback_ab_before_blaming_test_runner.md) — HARD: stash + rebuild + rerun baseline; test_90/91 edge_*_O1 known noise**
- **[Baseline before implementing](feedback_baseline_before_implementing.md) — HARD: capture control measurement on UNMODIFIED system first**
- **[Dig one level deeper before parking](feedback_dig_deeper_before_parking.md) — HARD: instrument + bisect 30 min before declaring deferred**
- **[Minimal repro BEFORE source dive](feedback_minimal_repro_before_source_dive.md) — HARD: 30s repro first; no "suggested fix" in filed issues without repro proof**
- **[Zoom out on recurring pattern](feedback_zoom_out_on_recurring_pattern.md) — HARD: after 2-3 fixes of one class, find the systemic cause unprompted**
- **[Audit the oracle](feedback_audit_oracle_not_just_fix.md) — HARD: bug found by luck -> build the detector that would have caught it**
- **[Progress receipt before next attempt](feedback_progress_receipt.md) — HARD: attempt #2 names metric+expected delta; metric unmoved 2x = STOP+5-line map; 2nd rewrite of same component = escalate; every approach must falsify a candidate**

## 9. Code & source style

- **[Clarity in C code](feedback_clarity_in_c_code.md) — HARD: readable call shapes; compiler glue confined to hal.h/intrinsic.h** · [Size over speed for cold paths](feedback_size_over_speed_for_cold_paths.md) — bytes are permanent, T-states aren't

## 10. RC702 hardware facts

- **[2 KB PROM hard limit](project_rc702_2kb_prom_hard_limit.md) — HARD: no A11 bridge; PROM0+PROM1 capped at 2048 B each**
- **[User's RC702 HAS SEM702](project_user_rc702_has_sem702.md) — define_sextants() essential (~79 ms); don't gate/remove it**
- **[Verify machine-specific facts before concluding](feedback_verify_machine_specific_before_concluding.md) — HARD: read OWN authoritative memory map FIRST**
- **[Verify constant before attributing](feedback_verify_constant_before_attributing.md) — grep the equ/definition; 0x50='P' ASCII trap; plausible story ≠ evidence**

## 11. cpnos / cpnet / DRI facts

- **[Long-term goal: finish rcbios + autoload + CP/NET + cpnos](project_finishing_firmware_components.md) — bias work toward advancing one of the four**
- **[Never push/merge upstream remotes](feedback_never_push_or_merge_upstream_remotes.md) — HARD: cpnet-z80 origin is durgadas311/*; keep local commits FLAT**
- **[CP/NET 1.2 only](feedback_cpnet_12_only.md) — HARD: BDOS-105 NOT forwardable under 1.2; time-from-master via BDOS-66/67+FN-105**
- **[rcbios jump table is ABI](feedback_rcbios_jump_table_is_abi.md) — HARD: BIOS jump table at 0xDA00 is frozen ABI; new paths ADDITIVE only**
- **[rcbios -flto: section-attrs required](feedback_rcbios_no_lto_boot_placement.md) — RE-ENABLED 2026-07-03 on main; STILL BROKEN on test/all-prs (LTO + P2 legalizer, root cause unknown)**

## 12. Reference / standing reminders

**-> Reference-stof (z88dk/llvmz80-integration, host/profil, bitsavers, tgrep, rebase/reimpl, ticks, zsdcc/sdld) i [MEMORY_REFERENCE.md](MEMORY_REFERENCE.md)**

- **[Canonical test aggregator](reference_run_all_tests.md) — tasks/tools/run-all-tests.sh; fast=A+C+D; run at merge/checkpoint**
- **[z80-utils lives in llvm-z80](reference_z80_utils_lives_in_llvm_z80.md) — test-runner path is llvm-z80/z80-utils/, NOT workspace-root z80-utils/ (silently misses new fixtures)**
- **[Standing goal: z88dk full llvmz80 CP/M support](project_z88dk_llvmz80_full_support_goal.md) — prioritize closing evaluation-doc gaps + modern-C support**
- **[zcc+llvmz80 z88dk integration — ACTIVE](project_zcc_llvmz80_sdcc_triple_blocker.md) — 2026-10-27: rt.lib wiring Phase 1+2 done; PR #90 rebased; zlfn PR #112 coord; umulhisi3 bug; issue #127 reply pending**
- [Memory lives in tasks/memory/](feedback_no_claude_memory.md) — canonical her; ALDRIG ~/.claude/; satellitter: MEMORY_LAYOUT.md, MEMORY_CODEGEN.md, MEMORY_BUILD.md, MEMORY_REFERENCE.md, MEMORY_PARKED.md
- **[Fingerprint build after 2 no-change edits](feedback_fingerprint_build_after_two_no_change_edits.md) — HARD: add undeniable marker + prove new bytes run before edit #3** · **[Validate full feedback loop on first contradiction](feedback_validate_full_feedback_loop.md) — early gate: verify artifact mtime/hash before any new hypothesis**
- **[ccache: ÉN fælles config](project_ccache_single_config_2026-11-14.md) — HARD: kun `scripts/ccache-z80.conf` via CCACHE_CONFIGPATH/wrapper (30G midlertidig, TODO justér); bar `ccache` i sandbox trimmer cachen til 5G**

- **[emu2 manglende funktionalitet → issue på ravn/emu2-cpm86](feedback_emu2_missing_functionality_issues.md) — gaps opdaget under arbejdet laves som issues på ravn/emu2-cpm86 straks**
- **[emu2 /dev/tty fatal headless](reference_emu2_tty_fatal_headless.md) — init_keyboard→print_error→exit(1) på første BDOS fn 11 i headless run; fix: graceful skip + warning; fandt via ramdump.cpu + exit-site stderr-trace**
- [CP/M-86 _HShift + pia.obj krav til huge model](reference_cpm86_hshift_pia_aux_lib.md) — `_HShift db 12` i cstrtcpm.asm + pia.obj inject; mangler = link-fejl for -mh programmer
- **[CP/M-86 infozip WSIZE overflow → CRC=0](feedback_cpm86_wsize_overflow.md) — USE_DEFLATE64 → WSIZE=65536 → zcalloc 16-bit overflow → NULL slide → CRC=0; fix: #define WSIZE 0x8000 i cpm86cfg.h**
- **[CP/M-86 Info-ZIP corner-orakel](reference_infozip_cpm86_corner_oracle.md) — 16 filer byte-tjekket mod zipfile; `W8K+1.DAT` -> `W8K_1.DAT`.**
- **[Watcom WLINK DWARF addr_size hårdkodet til 4](reference_watcom_dwarf_addr_size_cpm86.md) — rodårsag: `typedef unsigned_32 offset` i taddr.h; Stage 1-patch skrevet, PARKERET 2026-12-09 pga. pre-existing fork-source-bugs ved native arm64-build (loadfile.c lastgrp, obj2supp.c tgt_addr); fortsættes under Linux**
- **[CP/M-86 core i CLion/LLDB](reference_clion_cpm86_core_dwarf_analysis.md) — 2 frames rapporteret i GUI; fixture-far-pointer, `.lldbinit`-forsøg og Natvis; ingen generel pointer-dereference.**

- **[CPADDNET merge trace state 2026-12-09](reference_cpaddnet_merge_trace_state_2026_12_09.md) — cpaddnet.cmd under emu2 giver 123776 mod orakel 123136; OVLY-KORREKTUR: IP == offset i bd28/code.bin (IKKE filoffset); beslutningsfunktion dekoderet fra code.bin (shr/shl-CL, dword-eq comparatorer, KEEP ved size==0); oraklet omnummererer BDOS-dispatch-tabellen; RC-SPOR: dist/rr3.1-d2/rcaddnet.cmd+rcgennet.cmd = formodet fabrikkens vaerktoj, korer ikke pga. manglende OVLY-relokering i emu2; CASE-TRAP: CCPM.SYS-output overskriver input pga. case-insensitive APFS — genkopier altid base-input for hvert run.**
- **[NETVEDL screen-drive 2026-12-09](reference_netvedl_screen_drive_2026_12_09.md) — SKAERM-LAESNING: display-buffer fysisk 0x1A000, 320 B/raekke, lo=ASCII hi=attr (0x18 normal, 0x08 marker/highlight); 0x4D000-blok er NETVEDLs egen buffer (IKKE skaermen). Menu-model: bogstav flytter kun marker, CR aktiverer. Lua: read_u8 ej read_byte; ingen emu.register_start; seq_released FINDES IKKE (kald draeber frame-callback); natkeyboard:post virker; MAME-screenshots noett (ingen billed-input/tesseract). NETVEDL-NAVNE: NETKONF.CNF (512B paramfil fra B), eksekverer RCGENNET RCGENNET.DEF + ADDNET; dist/rr3.1-d2/netkonf+stdkonf = param-TEMPLATES (sys=... mem=3000 nq=30 qb=800 nf=ff, osstart=48). MAME -nothrottle loeber ~10x — manual-vinduer lukker efter ~90 s reel tid! Wrapper: tasks/rc75x-ccpm/tools/run_rc759_manual.sh.**
- **[Plan cpaddnet byte-exact 2026-12-09](../rc75x-ccpm/plan-cpaddnet-byte-exact-2026-12-09.md) — LØST 2026-12-10: alle 10 SW1400 v2.3 `ccpm*.sys`-varianter (4 rene + 6 net) bygges og verificeres i `build_all.sh` (100% byte-identisk på alle definerede bytes + 59–203 B RAM-slack).**
- **[RC750 boot-PROM RE-status 2026-12-18](reference_rc750_bootprom_re.md) — WP1+WP3+WP4 KLAR: v4.3 BYTE-EKSAKT (crc32 731d2f46, 10 regioner) OG v6.0 BYTE-EKSAKT via ASM86 (H86 ≡ PROM 32768/32768, crc32 32d220c0, ASM86 0 fejl, stmt_diff 0/0/0; 11 data_regioner + auto-label). Nøgle-lektie v6.0: global +3-forskydning (19280 afvigelser) = dead-block 4× ADD [BX+SI+disp],DH compact-re-encode -3 byte -> pin med DB-region [7067,7095); diagnose-metode = A/S/?-histogram (S=tæl flat==rom[a+3]) FØR individual-value-hunt. v6.0 ALDRIG bundet sammen med v4.3.**
- **[bootprom uasm-port 2026-12-17/18](reference_bootprom_uasm_port.md) — BYTE-EKSAK: uasm v2.60 genskaber RC759 v2.1-PROM (32768 B, CRC32 3a777d56) fra porteret kilde; paa main (merge e71c8f3; gren bootprom-uasm slettet); R1-R10 + prober 7-10 i tasks/rc759-bootprom/uasm/ (README=autoritativ); ASM86-forkortningsregler + CS:-disp16-quirk målt; DB-fallback-mønster; lektie: ENOENT der overlever retries = logik-bug (bootrom vs bootprom). **2026-12-18: RC750 v4.3 (731d2f46) + v6.0 (32d220c0) OGSÅ byte-eksakte under uasm** — build_and_verify_rc750.py bygger direkte fra de kanoniske rc750vXX.a86 (port_rc750_to_uasm.py slettet 2026-12-18, se git-history); R1-R10 dækkede RC750 uden udvidelser; LOCK MOV afvises (A2028) men LOCK XCHG native; CS:-moffs/disp native, kun CS:[reg] folder +0. **2026-12-18: v2.1-bootromporten også uden kode-DB — R12/R13 backported (LOCK MOV native via patch, ZERO_DISP-anker for CS:[reg], PUSHA/POPA/XLAT native i -1; 0 kode-DB'er; byte-eksakt genverificeret 3a777d56. port_from_asm86.py slettet 2026-12-18 -- uasm-filerne er nu den kanoniske kilde). **2026-12-18: glyf-07h-betinget i fontdata.a86 (RC759_NEWER_FONT EQU-flag, default 0 = v2.1 BYTE-EKSAK; EQU 1 = hel fontregion 8388 B byte-identisk med alle 3 nyere RC759-PROMs); UASM v2.60: IFDEF blinde for -D-makroer, -Fi ignoreres -- kun in-file EQU virker [V].**
- **[RC750 ASM86-dialekt 2026-12-18](reference_rc750_asm86_dialekt.md) — WP3 KLAR (emu2+ASM86 1.1): auto-label (--auto-label) løste 1629 ENO 7 -> 0 fejl. NØGLELEKTIE [V]: ASM86's genkodning ≠ PROM (både længdeændrende disp-reduktion og same-length opcode-valg, fx ADD AL,BH PROM 00 F8 vs ASM86 02 C7) -> byte-eksakthed tvinges via DB/data_region (10 i v4.3-profil); ASM86 "0 fejl" = KUN syntaks-orakel, sandt orakel = H86≡PROM (byte) + stmt_diff (sætning).**
- **[RC750-PROM'ens oprindelige assembler 2026-12-18](reference_rc750_original_assembler.md) — fingerprint = DRI-familien (RASM-86 v1.2 probed under emu2: alle 7 encodings-regler matcher PROM, 2 byte-eksakte truf); #1-kandidat: 186-dygtig RASM-86 1.3/1.4a (~1986-87, `$186`-switch, dokumenteret i 1065-043-001 + v1.4a-strings 12-mar-87) ELLER v1.1/1.2 + `db 060h/061h` (samme bytes — PROM kan ikke skelne); A86 (Eric Isaacson) udelukket via short-JMP-præference; RET: uasm målt d=1 (ikke d=0) — MASM/TASM-NASM/gas-d-bits ubekræftede, ægte UASM-DRI-forskel = imm-shortening (WORD PTR). **2026-12-18: RASM-86 v1.4a (PC-DOS) byte-eksakt build under emu2 (32768/32768, alle 6 moduler err=0); PUSHA/POPA uden DB via `$186` (0x60/0x61); CS:-quirk (5 linjer disp16=0000) = ASM86 v1.1's kendetegn — RASM-86 kan ikke gengive den (folder +0 -> 3B), kræver DB; tools/ har run14.py + rasm14_build.py + gen_rasm14_patched_code.py. **Web 2026-12-18: Intet nyere end 1.4a findes noget sted; RASM-86 1.4 CP/M-86 (YNCP/M, 04-Feb-87) ligger i cpm86-crossdev/src/drtools/ og `$186`-gater virker under emu2 (PUSHA/POPA=0x60/0x61, ERROR 28 uden switch; LST dog tom by default — pipeline-orakel mangler); ASM-86 1.1N2 har SAMME CS:-quirk som 1.1 -> fingeraftrykket = v1.1-familien, kan ikke skelne 1.1/1.1N2; Intel 186-Macro-Assembler V2.1 = non-DRI-alternativ, ikke testet under emu2. **DEF.A86-hypotese afvist: 8087DEF.A86 er en RASM-86 v1.2-mekanisme (1.4a har i stedet $186-switch + 8087-direktiver); ASM86 v1.1's direktivliste er lukket (ingen opcode-definition) -> en 186DEF-fil kunne kun macro-over-DB = byte-identisk med dagens DB-linjer.**
- **[RC750 Partner boot-bringup](project_rc750_partner_boot_bringup.md) — Projekt-node: font-arkitektur (XIOS loader soft-font @0xF0000), v6.0-variant + A/B POST-halt, B-ekstraktion/NVM-protokol, backend-chip = ANSVARSER, "+256 B"-dekkomposition (§12.12), kilde-mapping 93,1 % delt (§12.13); **2026-12-18: v4.3+v6.0 mergede i fælles basismoduler med IF RC750_V60-regioner — begge orakler byte-eksakte (§12.14)**. Index-glip rettet 2026-12-18 (noden var ikke indekseret).
- **[Merge: falsk-ven def-parring 2026-12-18](reference_merge_false_friend_def_pairing.md) — Ved kilde-merge med linjemaske: bare defs (`Lxxxx:`) masker alle ens, så SequenceMatcher kan parre D43 med en v6.0-only-blok def D60; sandt modstykke = insert's SIDSTE def D60'. Symptom = få displacements diverer i ét view. Fix = def-rebind post-pass (equal krymper, IF-region, delt def efter ENDIF, alias D60'->D43). Verificeret på RC750-merge (5 byte, §12.14).**
- **[Copilot billedinput](reference_copilot_image_input.md) — non-vision-modeller text-only; override: COPILOT_PROVIDER_VISION=true i ny session; backend uafprøvet**

<!-- Parked / RC759 / CP/M-86 / one-offs -> MEMORY_PARKED.md -->
- **[NETVEDL offline emu2-chain 2026-12-09](reference_netvedl_offline_emu2_chain_2026_12_09.md) — LØST 2026-12-10: alle 10 SW1400 v2.3-kerner (`ccpm1/4`, `disk2/ccpm1/4`, `ccpm1r/4r/1s/4s/1rs/4rs`) verificeret i `build_all.sh` via `GENCCPM.CMD` + `CPGENNET.CMD` (e2e trailer=6 -> 0x117 blok) + `CPADDNET.CMD`.**
