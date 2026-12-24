---
name: reference-clion-cpm86-core-dwarf-analysis
description: CP/M-86 emu2-core til LLDB med Watcom DWARF, typer, near/far-unwind og kendte begrænsninger
metadata:
  type: reference
---

# CLion / LLDB / GDB på CP/M-86 coredump + Watcom `.sym`

**2026-12-24:** Typed core-debugging og ASM86-testrettelsen er merget til
`emu2-cpm86`'s standardgren `local/cpm86` i `758de73` og pushet. `make check`
passerede efter merget, inklusive ASM86-testen.

## Find igen: CLion, far-pointer, Natvis og .lldbinit (2026-12-23)

Denne note er indekseret i `tasks/memory/MEMORY.md` under "CP/M-86 core i
CLion/LLDB". Søg fx `rg -n 'CLion|far-pointer|Natvis|lldbinit'
tasks/memory/reference_clion_cpm86_core_dwarf_analysis.md`.

- **CLion-gentest:** Brugeren rapporterede efter reload to grafiske frames,
  `inspect` og `main`, og den lokale `local` i `inspect`. En watch på
  `global_node` virkede. Ingen ny manuel `.text`-mapping blev rapporteret;
  den automatiske mapping i CLion blev ikke isoleret som selvstændig test.
  Lange modulnavne i frames kan skjules ved højreklik -> **Show Module
  Name** fra; brugeren bekræftede, at det virkede.
- **Globale variable:** CLion 2026.3.0.2 var installeret på macOS. Ifølge
  [JetBrains' 2026.2-release](https://blog.jetbrains.com/clion/2026/07/2026-2-release/)
  findes automatisk visning af relevante globals og fields under Settings ->
  Build, Execution, Deployment -> Debugger -> Data Views -> C/C++ ->
  Variables. Det er ikke verificeret i denne core-session og er ikke
  dokumentation for, at alle globale variable listes. `global_node` virkede
  som manuelt tilføjet watch.
- **Formatter i CLion:** I den nye session gav `type synthetic list -w
  cpm86_node_demo` først ingen match. Efter manuel import viste kommandoen
  `Node *: Python class cpm86_node_demo.FarNodePointer`, og brugerens
  `frame variable -P 1 global_node.next` viste målstrukturens `id=17767`.
  Det er konsol-output i CLion; den nye grafiske udvidelse af pointeren blev
  ikke separat bekræftet. Hvis formatteren mangler efter reload:
  ```text
  command script import /Users/ravn/z80/tasks/tools/cpm86_node_demo.py
  type synthetic list -w cpm86_node_demo
  frame variable -P 1 global_node.next
  ```
  Både `local.next` og `global_node.next` indeholder i denne fixture
  `0372:0380`; den sidste peger på `global_node` selv. Standalone LLDBs
  udtryk `global_node.next->id` fejler stadig efter formatter-import:
  formatteren ændrer visningen, ikke dereference-semantikken.
- **Eksperimentel `.lldbinit`:** Workspace-roden har en ikke-versionsstyret
  `.lldbinit`, som importerer `tasks/tools/cpm86_node_demo.py`. Fra roden
  indlæste standalone `lldb --local-lldbinit` den automatisk og viste
  `target.id=17767`; `lldb --no-lldbinit` viste ingen formatter. Almindelig
  standalone LLDB afviste den lokale init som standard. Automatisk indlæsning
  i CLion er ikke verificeret, og ingen globale LLDB-indstillinger er ændret.
  Den typebaserede formatter kan misvise andre programmers `Node *`; aktivér
  den ikke som generel pointerløsning. At tillade cwd-`.lldbinit` globalt
  indebærer også eksekvering af lokale init-filer i andre arbejdsmapper.
- **Natvis:** CLion 2026.2+ understøtter Natvis med LLDB på macOS. Det kan
  muligvis vise et beregnet `Node`-mål, men er ikke afprøvet i CLion og er
  ikke i sig selv en generel near/far-løsning. Standalone LLDB evaluerede et
  håndbygget flat-adresseudtryk for denne fixture til `id=17767`; det beviser
  ikke, at Natvis bruger udtrykket korrekt. Se
  [JetBrains' Natvis-beskrivelse](https://blog.jetbrains.com/dotnet/2026/07/06/natvis-comes-to-linux-and-macos-in-rider-2026-2-debugger/).

## Automatisk ELF-mapping og signal-snapshot (2026-12-23)

- Konverterens core indeholder nu en syntetisk `NT_AUXV` med `AT_ENTRY`
  svarende til ELF-headerens syntetiske entry. På macOS LLDB viser den faktiske
  typed fixture `inspect -> main`, `local.id=4660` og `global_node.id=17767`
  uden manuel `.text`-mapping. En scope-test dækker fire forskellige PC'er,
  også når ELF-entry og core-PC er forskellige. CLion-observationerne efter
  genåbning er beskrevet ovenfor.
- `emu2 -C foo.core foo.cmd` eller `EMU2_COREDUMP=foo.core` gemmer ved exit;
  `-C` har forrang. `SIGUSR1` bestiller et separat `foo.core.signal`, mens
  gæsten fortsætter. `NT_PRSTATUS` gemmer emulerede FLAGS og Linux i386
  signalnumre; `SIGUSR1` markerer snapshotanmodningen, ikke en gæstefejl.
  Stier er bogstavelige og gentagne signaler overskriver snapshotfilen.

## Tidligere CLion-forsøg med far-pointer (2026-12-23)

- Brugeren åbnede det konverterede `.debug.elf`/`.debug.core`-par i
  CLion. Efter `.text`-mappingen viste LLDB-konsollens `bt` begge frames
  `inspect -> main`, og lokale structs samt `global_node` som watch virkede.
  CLions grafiske stackvisning viste derimod ikke begge frames; årsagen er
  uafklaret. Genåbning af core kræver mappingen igen.
- `local.next` indeholder 16:16-pointeren `0372:0380`, som LLDB ellers
  læser som den flade `0x03720380`. En fixture-specifik LLDB synthetic
  provider viser et `target` ved `0x100000 + 0x03aa0 = 0x103aa0` uden at
  ændre core-hukommelsen. Brugeren så `target.id=17767` i variabelvisningen;
  det er `global_node`, ikke `local` (`id=4660`). `global_node.next` peger
  på `global_node` selv.
- Den gemte forsøgsformatter er `tasks/tools/cpm86_node_demo.py`. Den er
  kun registreret for `Node *` i denne fixture og må ikke bruges som generel
  near/far-pointerløsning. I en session med de samme debugfiler:
  ```text
  target modules load --file /Users/ravn/z80/scratch/clion-cpm86-test/typed_test.debug.elf .text 0x100000
  frame select 0
  command script import /Users/ravn/z80/tasks/tools/cpm86_node_demo.py
  frame variable -P 1 local.next
  ```
  Det genererede core-par i `scratch/` er ikke versionsstyret. Formatteren
  ændrer visning, ikke verificeret semantik for C-udtryk som `local.next->id`.
  Near-pointere, andre typer, generel segmentmapping og null/boundary-tilfælde
  er ikke verificeret.

## Verificeret arbejdsvej og begrænsninger (2026-12-21)

- `EMU2_COREDUMP=foo.core emu2 foo.cmd` gemmer rå 1 MB gæstehukommelse og
  16-bit registerværdier. Konvertér med
  `python3 emu2-cpm86/tools/cpm86-core2elf.py foo.core --sym foo.sym --map foo.map -o foo`.
  I LLDB: `target create foo.debug.elf --core foo.debug.core`, derefter
  `target modules load --file foo.debug.elf .text 0x100000` og `bt`.
  Den eksplicitte `.text`-mapping var nødvendig for at forbinde frames med
  kildekode og lokale variabler i den afprøvede macOS-LLDB.
- En faktisk emu2-core fra `emu2-cpm86/tests/fixtures/typed_test.c` viste
  `inspect -> main`, og `frame variable local` viste den indlejrede `Node`
  med `id=0x1234`, `inner.count=17`, arrayet `3,5,8` og unionens
  `wide=0x12345678`. `global_node` viste `id=0x4567` og `count=29`.
  `analyze-core.py` viste også den afprøvede far-pointer som `0372:0380`.
  LLDB-dereferering uden formatter er ikke understøttet for denne pointer.
- WLINK-map'ens DGROUP-offset er relativ til runtime `DS`, ikke den udledte
  code-base: i fixturen er `DS=0372`, og global `0003:0380` ligger ved fysisk
  `0x03AA0`. Ikke-DGROUP globals er ikke generelt mappet og meldes umappede
  eller udelades med advarsel. Map og symbols skal svare til core-programmet.
- Syntetisk CFI skal skelne returtype: for den målte `inspect` er
  `DW_AT_address_class=0` og returadressen kun en 16-bit offset; callee og
  caller deler CS. I `inner`-kontrollen er klassen 2 og returadressen `IP:CS`.
  `open-watcom-v2/bld/cg/c/dfsyms.c` sætter far16-flag for far calls.
  `emu2-cpm86/tests/test_core2elf_cfi.py` tester begge repræsentationer,
  ukendt adresseklasse og tvetydig frame-identifikation.
- Ved BDOS-exit ligger det faktiske `CS:IP` i emulatorens interrupt-stub.
  Konverteren kan udlede en C-frame fra stacken, men den syntetiske PC er
  ikke den observerede stopinstruktion; et tail-call-tilfælde advares særskilt.
  BP-kæde og logisk segmentmapping er antagelser. Rekursion, optimerede/
  usædvanlige frames, live-debugging og generel segmentmapping er ikke
  verificeret. GDB er ikke end-to-end-verificeret med den typed fixture.
- Status og resterende acceptkriterier findes i `tasks/todo.md`; kommandoer og
  yderligere begrænsninger i `emu2-cpm86/docs/DEBUGGING.md`. `make -C
  emu2-cpm86 check` sprang tidligere ASM86-testen over pga. dens sti. Den
  rettede test fandt workspace-assembleren og passerede 2026-12-23: den
  oprindelige 240-byte fixture var uændret, og en gyldig ASM86-kontrol gav
  nul fejl.

## Historisk fejlanalyse (2026-12-10)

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
