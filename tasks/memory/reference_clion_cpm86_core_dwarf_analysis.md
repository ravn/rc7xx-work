---
name: reference-clion-cpm86-core-dwarf-analysis
description: Hvorfor CLion/LLDB/GDB viser 0 frames og 0 variable på emu2 ELF32-coredump + Watcom 16-bit DWARF .sym, plus konstateret UTF-8 korruption i crash_test.sym
metadata:
  type: reference
---

# CLion / LLDB / GDB på CP/M-86 coredump + Watcom `.sym` (0 frames, 0 variable)

**Observeret (2026-12-10):** `crash_test.core` + `crash_test.sym` kan åbnes i CLion, men viser 0 stack-frames og 0 variable.

## Verificerede årsager

1. **Akut filkorruption i `crash_test.sym` (kl. 07:56):**
   - `infozip-av/scratch/tmp/wcc-dwarf-verify/crash_test.sym` (9116 B, ændret 10. dec kl. 07:56 — 7 timer efter link kl. 00:56) har UTF-8 replacement-bytes (`EF BF BD`) i ELF-section-headerne (`off=0x1bdbfef`, `shstrtab` `sh_type = SHT_NULL`).
   - `/usr/bin/objdump -h` afviser den (`expected SHT_STRTAB, but got SHT_NULL`). Den skal genlinkes med `wlink.exe @crash_test.lnk` før evt. ny test. (`tiny.sym` fra 00:52 er intakt og indlæser alle 8 sektioner i `lldb`.)

2. **Flad 32-bit `PT_LOAD` vs. 16-bit `SS:BP` / `CS:IP` (0 frames):**
   - `emu2`'s `EMU2_COREDUMP` (`emu2-cpm86/src/main.c`) lægger hele 1 MB RAM som én flad `PT_LOAD` (`vaddr=0`, `filesz=0x100000`), hvor programmet ligger ved `CS_BASE*16 = 0x00980` og stakken ved `SS*16 = 0x036D0`, mens `NT_PRSTATUS` gemmer rå 16-bit offsets (`ebp=0x20B6`, `esp=0x20A0`, `eip=0x00E1`).
   - En standard 32-bit unwinder i CLion/LLDB/GDB slår op på flad adresse `0x000020B6` i stedet for `SS*16 + BP = 0x05786`, læser nul-bytes og stopper med 0 frames.
   - `.sym`-filen er en symbol-only ELF uden `.text`-sektion og med segment-relative 16-bit offsets (`inner = 0x00a4`, `main = 0x00d7`).

3. **Ingen `.debug_frame` (CFI) + Watcom `-ml` prolog:**
   - `.sym` indeholder ingen `.debug_frame`. I large model (`-ml`) gemmer Watcom 4 registre (`DI, SI, DS, BX`) mellem `BP` og far-return `IP:CS` (`DW_AT_return_address = DW_OP_fbreg +10`), ikke standard 32-bit `[EBP+0]` / `[EBP+4]`.

4. **Watcoms egne DWARF-register-numre (0 variable):**
   - `wcc` emitterer `DW_AT_frame_base (DW_OP_regx MM4)` (Watcoms 16-bit `BP`-nummer læst som standard x86 `MM4`) og `.return` ved `DW_OP_reg27 XMM6` (`AX`). Standard DWARF-evaluerere kan derfor ikke beregne `DW_OP_fbreg`-adresser til lokale variable og parametre.

5. **macOS system-LLDB note:**
   - `/usr/bin/lldb` crasher med `SIGSEGV` i `lldb_private::Process::Finalize` ved `target create tiny.sym --core tiny.core`, også på den intakte `tiny.sym`.

## Praktisk løsning
Brug `emu2-cpm86/tools/analyze-core.py` (commit `c9594ea`) via `emu2-cpm86/.venv/bin/python3`:
```sh
/Users/ravn/z80/emu2-cpm86/.venv/bin/python3 /Users/ravn/z80/emu2-cpm86/tools/analyze-core.py \
  crash_test.core --map crash_test.map --sym crash_test.sym --stack-words 32
```
Den kender `SS:BP`, `CS_BASE*16` og Watcoms `DW_AT_return_address` og udskriver både stack-frames (`file:line`) og parametre/lokale variable (`a=10`, `b=32`, `sum=42`, `magic=0x1234`, `x=10`, `y=32`).

## Sådan får du 8086-instruktioner og C-kildetekst

Da standard GDB, LLDB og CLion binder `elf32-i386` OS ABI til 32-bit disassembly, afhænger valget af værktøj af om du vil se **C-kildekode + variable** eller **ægte 16-bit 8086-instruktioner**:

1. **Samlet 16-bit 8086 disassembly + C-kildekode + variable (`analyze-core.py`):**
   ```sh
   /Users/ravn/z80/emu2-cpm86/.venv/bin/python3 /Users/ravn/z80/emu2-cpm86/tools/analyze-core.py \
     crash_test.core --map crash_test.map --sym crash_test.sym --source-lines 3
   ```
   Bruger `capstone` i `CS_MODE_16` til ægte 8086-disassembly ved `CS:IP` og ren Python DWARF-2 til `file:line`, ±3 linjers C-kildekode og lokale variable/structs/pointere fra `SS:BP`.

2. **C-frames, kildekode og variable i GDB / LLDB / CLion (`cpm86-core2elf.py`):**
   ```sh
   /Users/ravn/z80/emu2-cpm86/.venv/bin/python3 /Users/ravn/z80/emu2-cpm86/tools/cpm86-core2elf.py \
     crash_test.core --sym crash_test.sym --map crash_test.map -o crash_test
   ```
   Konverterer til flade 32-bit adresser (`VMA_BASE = 0x100000`) og syntetisk `.debug_frame`:
   - **Docker-`gdb`** (mount samme kildekode-sti så `list` finder C-filerne):
     ```sh
     docker run --rm -v /Users/ravn/z80:/Users/ravn/z80 cpm86-gdb -batch \
       -ex "file /Users/ravn/z80/.../crash_test.debug.elf" \
       -ex "core-file /Users/ravn/z80/.../crash_test.debug.core" \
       -ex "bt full" -ex "list"
     ```
   - **CLion / macOS LLDB:** åbn `crash_test.debug.elf` + `crash_test.debug.core`, og kør i LLDB-konsollen:
     `target modules load --file crash_test.debug.elf .text 0x100000`
     (viser C-kildekode og frame #0 variable; disassembly i begge forbliver dog 32-bit `i386`).

3. **Ægte 8086-instruktioner flettet med C-kildetekst (statisk & rå RAM-dump):**
   - **Watcom `wdis -s` på `.obj`** (kompileret med `-d2`): den reneste visning af 16-bit 8086-assembly side om side med C-kildelinjer:
     ```sh
     /Users/ravn/z80/open-watcom-v2/build/binbuild/wdis -s foo.obj
     ```
   - **GNU `objdump` på rå 1 MB RAM-dump** (`EMU2_RAMDUMP=ram.bin`):
     ```sh
     objdump -D -b binary -m i8086 --start-address=0x00980 --stop-address=0x00B00 ram.bin
     ```
