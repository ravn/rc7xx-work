---
name: memory-build
description: Build/tooling detail notes (ccache, cmake, ninja hygiene, docker, zmac, rebuild scripts) — relocated out of the MEMORY.md index 2026-11-29 to keep the always-on index under the read limit
metadata:
  type: reference
---

Read this file before non-trivial toolchain builds, cmake/ccache reconfiguration,
or when a MEMORY.md pointer names it. Process-safety rules (never kill ninja,
pgrep first, no concurrent builds) and the ZX0/static-frame rules stay inline in
MEMORY.md §4; this file holds the how-to detail.

- [ccache + cmake + sti-nøgle](feedback_ccache_llvm_build.md) — brug `cmake -C Z80.cmake`; hits kræver SAMME kildesti (worktrees deler ikke)
- **[Read Z80.cmake header before improvising cmake call](feedback_read_cmake_cache_header.md) — HARD: flagene -DCMAKE_DISABLE_PRECOMPILE_HEADERS=ON står i Z80.cmake linje 4-5, læs før ad-hoc configure**
- **[Verify CMake fixes with compile_commands](feedback_verify_cmake_fixes.md) — HARD: cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON + confirm actual -I flags**
- **[Compiler builds](feedback_parallel_compiler_builds.md) — genbrug builddir + ccache efter branchskift; separat kun til samtidige versioner**
- **[Rebuild scripts + pending state](project_rebuild_scripts_2026-10-26.md) — root rebuild-*.sh (mame/llvmz80/z88dk/OW); stale MAME objs, z88dk clean gotchas; READ at reboot** · [Builds: optimize + show progress](feedback_builds_optimized_with_progress.md) — ccache/-j + .progress file; never edit a running script in place
- **[Self-compact during long builds](feedback_self_compact_during_long_builds.md) — kør /compact selv mens ninja/docker/MAME kører i baggrund**
- **[Docker shim batch](feedback_docker_shim_batch.md) — HARD: batch multi-step Docker calls into ONE docker run sh -c "..."**
- **[zmac local labels are global](feedback_zmac_local_label_scope.md) — HARD: dotted locals collide across subroutines; prefix with initials**
- **[Record macOS utility surprises](feedback_record_macos_utility_surprises.md) — HARD: BSD vs GNU; save memory note + workaround**
- **[PROM-størrelse er build-stamp-afhængig](reference_autoload_prom_stamp_size.md) — autoload-banner embedder dato+tid+git-SHA → samme kilde kan bygge ±1 B; opgiv at reproducere et tal uden build-stamp**
- **[Bar ninja fejler i z80_rt.lib](reference_build_default_target_breaks.md) — HARD: brug `make toolchain` / eksplicit TOOLS-mål; verificér binærerne er current FØR nogen måling**
