# UASM (Macro Assembler) — Vendoret kildekodekopi

- **Upstream:** https://github.com/Terraspace/UASM
- **Branch & commit:** `master` @ `4e31ac9085874073739dc5591f27b623f0a88e32` (2026-12-05, UASM 2.60)
- **Licens:** Sybase Open Watcom Public License 1.0 (se [License.txt](License.txt))

## Indhold

Medtaget fra upstream for at kunne bygge `uasm` direkte på Linux og macOS uden eksterne submodules eller netværkshentning i CI:
- Alle `*.c` i roden + `H/`-headerne
- `gccmod.inc`, `Makefile-Linux-common.mak`, `Makefile-Linux-GCC-64.mak`, `Makefile-Linux-Clang-64.mak`
- `License.txt`, `README.md`

Udeladt for at holde repoet kompakt: `.git/`, `regress/`, `CodeGenV2_WIP/`, `VSCodeExt/`, `Doc/`, `samples/`, `agent-skill/`, DOS/Windows-Makefiles samt byggede objekter/binære.

## Byg

- **Linux (x86_64 / GCC):**
  ```sh
  make -C tasks/rc75x-ccpm/tools/uasm -f Makefile-Linux-GCC-64.mak -j$(nproc)
  # -> tasks/rc75x-ccpm/tools/uasm/GccUnixR/uasm
  ```
- **macOS (Clang):**
  ```sh
  make -C tasks/rc75x-ccpm/tools/uasm -f Makefile-Linux-Clang-64.mak -j$(sysctl -n hw.ncpu)
  # -> tasks/rc75x-ccpm/tools/uasm/ClangUnixR/uasm
  ```
