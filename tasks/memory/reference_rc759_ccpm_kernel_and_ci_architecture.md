# Reference: Regnecentralen CCP/M-86 v3.1 Kernel & CI Architecture

Date: 2026-11-29  
Status: Complete & Verified (100% byte-match on all modules + CCPM1.SYS)  
Tag: `milestone-rc75x-ccpm-source-complete-2026-11-29`

## 1. Toolchain Division: ASM86 vs. RASM86

In the Digital Research Concurrent CP/M-86 v3.1 architecture, modules are partitioned by assembly model:

| Module | Assembler | Linker / Converter | Reason |
| :--- | :--- | :--- | :--- |
| `SUP.CON` | `ASM86 v1.1` | `GENCMD` | Absolute assembly (`.H86` hex). Contains non-relocatable `ORG ((OFFSET $)+1) AND 0FFFEH` expressions that `RASM86` rejects. Type 82 DSEG records stripped before `GENCMD`. |
| `RTM.CON` | `ASM86 v1.1` | `GENCMD` | Absolute assembly (`.H86` -> `GENCMD`). |
| `MEM.CON` | `ASM86 v1.1` | `GENCMD` | Absolute assembly (`.H86` -> `GENCMD`). |
| `CIO.CON` | `ASM86 v1.1` | `GENCMD` | Absolute assembly (`.H86` -> `GENCMD`). |
| `SYSDAT.CON`| `ASM86 v1.1` | `GENCMD` | Absolute assembly (`.H86` -> `GENCMD`). |
| `BDOS.CON` | `RASM86 v1.2` | `LINK86` | Relocatable assembly (`.OBJ`). Linked with `[DATA[ORIGIN[0]]]`. |

## 2. Regnecentralen (Flemming Kraglund) Modifications

Across all 84 files in the DRI kernel sources, exactly 7 files contain RC customizations:
1. **Serial Number `1034-0261-007041`**: Replaces DRI dummy serial `XXXX-0000-654321` in `RTMIF.RTM`, `MEMIF.MEM`, `CIOIF.CIO`, `BDOSIF.BDO`, and `INIT.SUP`.
2. **Author Signature (`INIT.SUP`)**: `'COPYRIGHT (C) 1982,1983,1984 DIGITAL RESEARCH 1034-0261-007041 Modifyed by Flemming Kraglund Rc-Computer Denmark '`.
3. **Password Bypass (`COMMAND.SUP`)**: Skips password lookup if `fcb_pwd` is empty (`cmp byte ptr 1ah[si], 0 ! jz cli_nopwd`).
4. **Extended Error Table (`COMMAND.SUP` / `cli_bo`)**: Maps BDOS `BH` error codes to specific user error numbers (`0017h`, `0026h`, `0018h`, `001dh`, `0028h`) instead of generic `e_bad_open`. Trampoline `cli_go: jmps cli_gopen` added to avoid short-jump range error.
5. **Ctrl-C Protection during `fclose` (`COMMAND.SUP` / `flclse`)**: Masks `pf_ctlc` in `p_flag[si]` during `f_fclose` to prevent aborted file closure.
6. **`EQU.BDO`**: Adds `u_nameitem equ es:word ptr .0054h` required by DRI 3.1M record locking patch.
7. **`PARSE.SUP`**: Line 122 hardcoded as `db 02eh, 038h, 005h` to force compact 3-byte encoding.

## 3. GitHub Actions CI & Cross-Platform Execution Findings

1. **Pseudo-Terminal (PTY) Requirement for `emu2`**:
   `emu2` attempts `open("/dev/tty", O_NOCTTY | O_RDONLY)` in `init_keyboard()`. In non-interactive CI environments (GitHub Actions runners), `/dev/tty` fails with `ENXIO (No such device or address)`. Wrapping the build invocation in Python `pty.spawn()` satisfies the TTY requirement cleanly without modifying `emu2` source.
2. **Case Sensitivity & File Normalization**:
   macOS filesystem is case-insensitive, while Linux CI runners (ext4) are case-sensitive. DRI tools emit uppercase extensions or lowercase filenames depending on flags. Output handling must use case-insensitive globbing (`[rR][tT][mM].[cC][mM][dD]`) and explicit self-copy guards (`[ "$f" != "target" ] && mv -f "$f" "target"`).
3. **Strict CP/M Line Endings**:
   `RASM86` and `ASM86` fail with syntax errors if files contain bare `\n` line endings. All source and include files must be normalized to CRLF (`\r\n`) and terminated with CP/M EOF (`0x1A`) prior to invocation.
4. **Submodule Cloning in GitHub Actions**:
   Submodules configured with SSH URLs (`git@github.com:...`) in `.gitmodules` fail on GitHub runners unless an SSH key is configured. Overriding the submodule URL at clone time with HTTPS (`git -c submodule.emu2-cpm86.url="https://github.com/ravn/emu2-cpm86.git" submodule update ...`) resolves this without requiring write access to `.gitmodules`.
5. **Node.js 24 Runtime in CI**:
   `actions/checkout@v7` natively runs on Node 24 and eliminates deprecation warnings from `actions/checkout@v4`.
