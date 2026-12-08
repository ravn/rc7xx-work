---
name: project_owcc_cpm86_open_issues
description: Open issues on ravn/open-watcom-v2-ccpm86 for the CP/M-86 toolchain -- status 2026-12-08.
metadata:
  type: project
---

Open issues on ravn/open-watcom-v2 CP/M-86 port:

## Closed (2026-08-28)

| # | Title | Fix |
|---|-------|-----|
| [#38](https://github.com/ravn/open-watcom-v2-ccpm86/issues/38) ✓ | Trailing `^Z` in `>file` redirect | `diskio.c`: redirect output opened with `O_BINARY` → LRBC exact size on close |
| [#40](https://github.com/ravn/open-watcom-v2-ccpm86/issues/40) ✓ | `main()` return value ignored | All four crt0s: `push ax` before redirect close, `pop ax` + `mov dl,al` before BDOS fn 0 |

## Open

| # | Title | Key detail |
|---|-------|-----------|
| [#36](https://github.com/ravn/open-watcom-v2-ccpm86/issues/36) | `OPTION NEARHEAP=<size>` | `WC_ARENA_BYTES=36352` hardcoded in `lowlevel.c` |
| [#37](https://github.com/ravn/open-watcom-v2-ccpm86/issues/37) | Pipe operator `\|` | Temp-file + P_CHAIN; `redirect_one()` needs `\|` case |
| [#39](https://github.com/ravn/open-watcom-v2-ccpm86/issues/39) | `argv[0]` hardcoded `'UNZIP'` | `cstartcpm.asm`; no program name in CP/M-86 base page |
| [#41](https://github.com/ravn/open-watcom-v2-ccpm86/issues/41) | All-models test gate via Docker + stdcbench | `run-all-models.sh` uses native tools; needs Docker-native mode |
| [#42](https://github.com/ravn/open-watcom-v2-ccpm86/issues/42) | Freestanding DATA-fixup test requirements | begdata+STACK+zm layout needed; documented for future test writers |

## Also fixed (no issue)

- **owcc `-mm` flag** (`ceafcb9bc4`): single-letter memory model flags were silently dropped in `owcc.c`.
- **All 4 clib models in Docker**: `build_open_watcom_docker.sh` now builds s/m/c/l.
- **`__PIA` / `_HShift` huge model** (`b3db7711e8`): `pia.obj` now in `clibl.lib` via `build-lib.sh`; `_HShift db 12` added to `cstrtcpm.asm` for aux-lib path. Matrix: **40 PASS / 0 FAIL / 2 SKIP** (s/m/c/l/h). See [[reference_cpm86_hshift_pia_aux_lib]].
- **Issue #35** (hand-curated subset) commented: resolved by aux-lib `bld/clib/cpm86/objects.mif`. Suggested close.
- **Issue #33** (medium/large gate) commented: gate operational at 40/0/2.

## Open (2026-12-08)

| # | Title | Key detail |
|---|-------|-----------|
| [#23](https://github.com/ravn/open-watcom-v2-ccpm86/issues/23) | Medium stdin FILE* hang | far-code + near-data combo; `handle-0` path only; root cause unknown |
| [#36](https://github.com/ravn/open-watcom-v2-ccpm86/issues/36) | `OPTION NEARHEAP=<size>` | `CPM_NEAR_ARENA_BYTES` hardcoded in `sbrkcpm.c`; TODO(#36) added |
| [#37](https://github.com/ravn/open-watcom-v2-ccpm86/issues/37) | Pipe operator `\|` | Temp-file + P_CHAIN; `redirect_one()` needs `\|` case |
| [#39](https://github.com/ravn/open-watcom-v2-ccpm86/issues/39) | `argv[0]` hardcoded empty | `cstrtcpm.asm`; CP/M-86 base page has no program name; TODO(#39) added |
| [#50](https://github.com/ravn/open-watcom-v2-ccpm86/issues/50) | cgsupp coverage beyond pia/ptc/pts | sard/shld/shrd/ldiv086/i4m/i4d not yet in aux-lib objects.mif |

**Why:** Context for how complete the CP/M-86 clib is.
**How to apply:** #23 is the last SKIP blocker; #36/#37/#39 are feature gaps; #50 is a potential link-fail trap for new programs using long arithmetic.
