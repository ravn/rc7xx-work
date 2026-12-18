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

## Lokale patches (afviger fra upstream)

Denne kopi er **ikke** en ren upstream-spejling; den har ét lokalt patch,
som skal bringes tilbage ved enhver fremtidig upstream-opdatering.

### 1. `H/instruct.h` — AP_LOCK på MOV reg/mem-former (LOCK MOV)

- **Problem:** RC750-boot-PROM'erne indeholder `LOCK MOV` (fire former pr.
  version). Upstream uasm afviser det med `Error A2028: Instruction prefix
  not allowed`, fordi MOVs to reg/mem-entries i V1-instruktionstabellen
  (`insn(MOV, 1, ... 0x8A ...)` = `MOV r, m` og `insn(MOV, 10, ... 0x88 ...)`
  = `MOV m, r`) har `allowed_prefix = 0`.
- **Patch:** sidst-feltet `0` -> `AP_LOCK` på præcis de to entries
  (0x8A og 0x88), markeret med en `LOCAL PATCH (rc7xx-work)`-kommentar i
  kilden. Det gør `LOCK MOV` assemblerbart.
- **Begrundelse:** spejler XCHG's mem-entries (3/4, `AP_LOCK`) og ari()-
  macroens memory-former (ADD/OR/ADC/SBB/AND/SUB/XOR med `AP_LOCK`) —
  memory-formerne af de instruktioner der ellers bærer et LOCK-prefix.
  Patchen **tilføjer kun accept** (linien blev tidligere afvist med
  A2028), så den ikke kan forstyrre kilde der ikke bruger LOCK MOV.
- **Omfang:** 16-bit-tilstand (`-1`) bruger V1-stien (instruct.h +
  codegen.c); LOCK XCHG virker native deri, og XCHG findes ikke i V2-taben
  (InstrTableV2.h) — patchen rammer derfor den sti RC750-porten faktisk
  assemblerer på.
- **Verificering:** probe gav `f08a07 f08a6701 f08807 f0886701` (præcise
  PROM-bytes for alle fire LOCK MOV-former) + almindelig MOV/XCHG/ADD
  uændret; oracle BYTE-EKSAK for begge PROMs med patchet binær.
- **Er det en fejl i uasm?** Mest sandsynligt en bevidst, SDM-konform
  afvisning — men et reelt gap til 8086-family-arbejde. uasm's tabel
  kuraterer `AP_LOCK` bevidst (kildens egen v2.11-comment: "CMP isn't
  supposed to accept this prefix"; CMP er bevidst udeladt), og den
  moderne Intel SDM's LOCK-liste omfatter ikke MOV (husket — ikke
  verificeret mod SDM i denne session). Men 8086/80186-family-manualen
  (270788-001, workspace-kopi) beskriver LOCK generisk uden
  instruktionsliste ("The 8086 activates its LOCK signal immediately
  upon executing the LOCK prefix"), og Intel's egen RC750-firmware
  indeholder LOCK MOV — for 8086-family-kode, hvad P_86-formerne findes
  til, er det altså et functionelt gap. Upstream tjekket 2026-12-18:
  master har stadig `0` i begge MOV-entries, og trackeren indeholder
  ingen eksisterende issue om LOCK MOV/A2028 (søgninger: "LOCK MOV",
  "A2028", "lock prefix", "prefix not allowed", "MOV" i titel — kun
  irrelevante hits; commit-søgning "LOCK MOV" = 0). Om upstream anser
  afvisningen for tilsigtet vides ikke. Filing til Terraspace/UASM kan
  overvejes, men kræver eksplicit go-ahead fra @ravn.
- **Rebuild påkrævet** efter patch eller upstream-pul:
  ```sh
  make -C tasks/rc75x-ccpm/tools/uasm -f Makefile-Linux-Clang-64.mak -j$(sysctl -n hw.ncpu)
  # eller GCC-varianten overfor. Binæret (ClangUnixR/uasm, GccUnixR/uasm)
  # er gitignored; kilden (H/instruct.h) er under versionkontrol —
  # reproducérbart via make på enhver maskine.
  ```
