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
toolchain-build. Jeg bygget:

- `bld/builder/osxa64/builder.exe` (62 KB Mach-O arm64) ✅
- `wmake` arm64 via `./build.sh preboot` ✅

men `builder build` i `bld/wl/` faldt på **pre-existing OW2
fork-source-bugs** i træet, der kun manifesterer sig ved en fresh
native build (Linux-x64 binbuild'erne skjulte dem):

1. `bld/wl/c/loadfile.c:1290`: `info.lastgrp` skal være `info.last_group`
   (struct-felt omdøbt men ikke alle call sites opdateret)
2. `bld/wl/c/obj2supp.c`: ~7 fejl pga. refactor fra `target.seg`
   (struct) til `target->seg` (pointer); `tgt_addr`-feltet er væk
   fra `fix_relo_data` og erstattet af noget andet
3. Sandsynligvis flere længere nede i afhængighedskæden

Hver bug kræver separat undersøgelse af den oprindelige refactor-
intention; de er ikke DWARF-relaterede. Estimat 1-2 dages fokuseret
arbejde for fuld native arm64-build.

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
