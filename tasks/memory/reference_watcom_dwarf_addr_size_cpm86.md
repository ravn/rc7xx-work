---
name: reference-watcom-dwarf-addr-size-cpm86
description: Rodårsag til hvorfor Watcom WLINK emitterer DWARF addr_size=4 for CP/M-86 (16-bit segmenteret), og den foreslåede fix. Parkeret 2026-12-09 pga. utilgængelig native arm64-build.
metadata:
  type: reference
---

# Watcom DWARF emitter er hårdkodet til 32-bit addr_size

## Observation (2026-12-09)

WLINK producerer DWARF-2 output hvor `.debug_info` CU-headeren og
`.debug_aranges` begge rapporterer `addr_size=4`, selv for et CP/M-86
large-model binær med 16-bit segmenteret adresserum. Konsekvens:
standard-værktøjer (`llvm-dwarfdump`, `readelf --debug-dump`, gdb)
tolker adresse-operands forkert — hver symbolpost læser 4 bytes
hvor der kun ligger 2 reelle adresse-bytes (plus ofte 2 bytes af
nabo-data), så alle `DW_AT_low_pc`/`DW_AT_high_pc` bliver skrald.

## Rodårsag

`open-watcom-v2/bld/wl/h/taddr.h`:

```c
typedef unsigned_32 offset;
```

Typen `offset` bruges over hele WLINK's DWARF-emitter til at
repræsentere target-adresser. Det er en kompromis-typedef der
antager at output-fil-positioner og target-adresser deler samme
bredde — det passer for 32-bit flade formater (ELF32, PE32, DOS/4GW),
men ikke for 16-bit segmenterede formater (CP/M-86, DOS EXE/COM,
OS/2 NE, Win NE).

I `bld/wl/c/dbgdwarf.c` emittes headerfelter som:

```c
arange_hdr.offset_size = sizeof( offset );   // = 4, altid
compuhdr.addr_size    = sizeof( offset );    // = 4, altid
```

samt symbol-DIE- og arange-tuple-indhold der skriver hele
`sizeof(offset)=4` bytes pr. target-adresse.

## Foreslået fix (Level A, user-godkendt struktur)

To stadier:

### Stage 1 — headerfelter (patch skrevet, ikke verificeret)

I `taddr.h`: tilføj en ny `target_addr_t = unsigned_32` som
beholder bred intern repræsentation.

I `dbgdwarf.c`: tilføj runtime-helper med switch/case som
bruger-bedt om:

```c
static unsigned_8 WlinkTargetAddrSize( void )
{
    switch( FmtData.type ) {
    case MK_CPM86:
    case MK_DOS_EXE:
    case MK_COM:
    case MK_OVERLAYS:
    case MK_OS2_NE:
    case MK_WIN_NE:
    case MK_DOS16M:
    case MK_RDOS_16:
        return( 2 );
    case MK_PE:
    case MK_ELF:
        return( (LinkState & LS_HAVE_X64_CODE) ? 8 : 4 );
    default:
        return( 4 );
    }
}
```

Erstat så:
- `arange_hdr.offset_size = sizeof( offset );` → `= WlinkTargetAddrSize();`
- `compuhdr.addr_size = sizeof( offset );` → `= WlinkTargetAddrSize();`

### Stage 2 — indhold (IKKE skrevet endnu)

Symbol-DIE'ers `.off` og arange-tuple-adresserne skal ligeledes
emitteres som variabel bredde (2/4/8 bytes afhængigt af
`WlinkTargetAddrSize()`). En Stage 1-only commit producerer en
inkonsistent fil (header siger 2, body skriver 4) og er IKKE
shippable alene.

## Hvorfor patch'en er parkeret

For at verificere Stage 1 skal WLINK bygges natively og køres mod
en CP/M-86 testlinkage. På macOS arm64 kræver det en fuld native
toolchain-build. Status 2026-12-09 kl. 19:00:

- `bld/builder/osxa64/builder.exe` (62 KB Mach-O arm64) ✅
- `wmake` arm64 via `./build.sh preboot` ✅
- **wl-træet kompilerer nu rent native arm64** efter OW2-commit
  `2f6c9319b1` + `51869bf7d7` — de fiksede **vores egne**
  merge-resolution-fejl (ikke upstream bugs som først formodet):
  - `loadfile.c:1290` — stale `info.lastgrp` (vores commit
    `46d3d0ad23d` 2026-08-27, 10 dage efter Jiris rename)
  - `obj2supp.c` ×3 — stale `fix->tgt_addr` + lokal variabel
    `target` skygget af omdøbt parameter (vores commit
    `75b3aec934b` 2026-08-19, 2 dage efter Jiris rename)
  - `loadcpm86.c` — stale `grp_addr` i kommentarer
- **Fuld native arm64 toolchain nu bygget 2026-12-09 kl. 19:30** via
  `bootstrap-native.sh` i OW2-roden (commit `0e32b176a1`). 64/67
  targets pass, inkl. hele CP/M-86 compile/link-kæden: wmake,
  builder, byacc, optencod, bwcpp, orl.lib, wres.lib, dwarfw.lib,
  owl.lib, cf.lib, cgi86.lib + cgi86osx.lib, bwrc, bwlib, bwstrip,
  bwasm, bwcc (16-bit codegen), bwpp, bwlink, bowcc (owcc driver),
  wdis. Resterende Linux-x64 binære i `build/binbuild/` (bcwc,
  bdmpobj, bedbind, bwcl*, bwdis, bwipfc, vicomp, ...) er ikke på
  CP/M-86 critical path.

Rodårsag til hvorfor `./build.sh boot` ikke producerer dette:
den invokerer `wmake -h -f ../binmake bootstrap=1` i hver
`bld/*/binbuild/` **uden eksplicit target**, og wmake exiter da
stille 0 uden at trigge default-reglen. De Linux-x64 binære i
shipped `build/binbuild/` er bygget andre steder (ingen timestamp-
match med noget bld/*/binbuild/).

Nu er stien åben: bwlink arm64 kan tage en patchet dbgdwarf.c og
linke en CP/M-86 test, og DWARF-outputtet kan verificeres med
`llvm-dwarfdump` / standard værktøjer. Stage 1-patch venter stadig
på eksplicit go-ahead.

## Hvordan fortsættes

Tre veje, i stigende omkostning:

1. **Linux-session** (laveste omkostning): kør Stage 1-patchen under
   eksisterende Linux-x64 toolchain, verificer DWARF-output med
   `llvm-dwarfdump` på en CP/M-86 testlinkage. Native binaries i
   `build/binbuild/` er allerede klar på Linux.

2. **Docker-build på macOS**: brug OW2's officielle Linux-container
   til bygning; samme verificerings-sti som (1).

3. **Færdiggør native arm64-build**: fiks alle pre-existing
   fork-source-bugs én ad gangen. Ikke anbefalet før der er en
   konkret grund (f.eks. en kommende OW2 PR der kræver verificering
   fra macOS).

## Relaterede

- Oprindelig motivation: `[[reference_watcom_cpm86_unzip_port]]` — vi
  ville have postmortem debug-info for Info-ZIP under emu2-cpm86.
- Alternativ debug-sti: `[[reference_emu2_tty_fatal_headless]]` +
  emu2-cpm86's `EMU2_COREDUMP` ELF32-core + `tools/analyze-core.py`
  dækker nu det praktiske behov uden at WLINK-fiks er påkrævet.
- `[[reference_openwatcom_full_build_linux]]` — den ikke-parkerede
  bygge-sti.
