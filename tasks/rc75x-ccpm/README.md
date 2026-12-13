# RC75x Concurrent CP/M-86 (CC/M-86) Byggemiljø

Dette katalog (`tasks/rc75x-ccpm/`) indeholder det komplette kildetekst- og byggemiljø til Concurrent CP/M-86 v3.1 for Regnecentralens RC75x-serie (RC759 Piccoline og forberedt for RC750 Partner).

Byggemiljøet bygger samtlige DRI kerne-moduler med Digital Researchs originale værktøjer (`ASM86 v1.1`, `RASM-86 v1.2`, `LINK-86 v1.4`, `GENCMD.CMD`) og samtlige RC759 XIOS- og RSP-moduler med **UASM v2.60** (`-nomlib -omf`) + **DRI LINK-86 v1.4** samt systemgenerering via `GENCCPM.CMD` afviklet under CP/M-86 emulatoren `emu2`. Bygningen opnår **100% byte-perfekthed (0 diffs)** mod de originale distributionsdisketter på alle delkomponenter og mod den dokumenterede `CCPM1.SYS`-baseline.

---

## Systemarkitektur og Byggekæde

```text
[ tasks/rc75x-ccpm/dri/src/ ]
  SUP.A86, RTM.A86, MEM.A86, CIO.A86, SYSDAT.A86  -->  ASM86 + GENCMD  -->  .CON moduler
  BDOS.A86                                         -->  RASM86 + LINK86 -->  BDOS.CON
                                                                                 |
[ tasks/rc75x-ccpm/rc/rc759/xios/ ]                                              |
  11 modulære .asm filer + .inc (-DNUM_VIR_CONS=1|4) -->  UASM + LINK86 -->  XIOS1/4.CON
                                                                                 |
[ tasks/rc75x-ccpm/rc/rc759/rsp/ ]                                               |
  6x UASM .asm (netdrv.asm med -DNETDRV_REV=1|2)     -->  UASM + LINK86 -->  7x .RSP
                                                                                 |
                                                                                 v
                                                                            GENCCPM.CMD
                                                                                 |
                                                                                 v
                                                                            CCPM1.SYS (77.568 B)
                                                                            (100% byte-match)
```

---

## 1. Mappestruktur

```text
tasks/rc75x-ccpm/
├── build_all.sh                 # Samlet build script (DRI-kerne, XIOS1, XIOS4, alle 7 RSP'er, GENCCPM)
├── build_and_verify_xios.sh     # Wrapper til rc/rc759/xios/build_uasm.sh (XIOS1.CON & XIOS4.CON)
├── build_and_verify_rsp.sh      # Byg og verificér alle 7 RSP moduler via UASM + LINK-86
├── README.md                    # Denne dokumentation
├── dri/                         # Digital Research originale moduler og værktøjer
│   ├── build_dri.sh             # Bygger alle 6 DRI kerne-moduler fra kildekode
│   ├── src/                     # DRI kildetekster og includes (SUP, RTM, MEM, CIO, BDOS, SYSDAT)
│   ├── con/                     # Genererede DRI moduler og konfigurationsdefinitioner
│   └── tools/                   # DRI værktøjer (ASM86, RASM86, LINK86, GENCMD, GENCCPM)
└── rc/                          # Regnecentralen maskinspecifikke moduler
    ├── rc759/                   # RC759 Piccoline
    │   ├── xios/                # UASM XIOS-kildetekst (xios.asm samler 11 INCLUDE-filer + 2 .inc)
    │   │   ├── build_uasm.sh    # Bygger og verificerer XIOS1.CON & XIOS4.CON via UASM + LINK-86
    │   │   ├── xios.asm         # Hovedfil (INCLUDE af de 11 del-filer til én OMF-objektfil)
    │   │   ├── header.asm       # XIOS header, entry, dispatch-tabeller & DRI CCB/LCB
    │   │   ├── keyboard.asm     # Tastatur-ISR, konsol-status/input & skærmtrimning-menu
    │   │   ├── display.asm      # Skærmdriver, ESC-sekvenser & i82730 CRTC
    │   │   ├── window.asm       # Vinduesstyring for 4 virtuelle konsoller
    │   │   ├── mouse.asm        # Musdriver & INT 28h funktion 30
    │   │   ├── disk.asm         # Floppy/RAM-disk driver & DPB/DPH-tabeller
    │   │   ├── serial.asm       # Seriel I/O & iSBX/printer
    │   │   ├── rtc.asm          # Realtidsur (MM58167A) & lyd/timer
    │   │   ├── init.asm         # XIOS initialisering & autokonfiguration
    │   │   ├── cassette.asm     # Kassettebåndstation & fælles helpers
    │   │   ├── crtdata.asm      # Tastatur-oversættelsestabeller & CRT-data
    │   │   ├── hardware.inc     # RC759 I/O-porte, CRTC 82730, Floppy/HDC definitioner
    │   │   └── xios.inc         # Fælles XIOS konstanter, CCB/PD/NVRAM offsets og makroer
    │   └── rsp/                 # Resident System Processes (UASM .asm -> .RSP)
    │       ├── clock/           # clock.asm (realtidsur / tick process)
    │       ├── pin/             # pin.asm + PIN.PLM (tastatur / input process)
    │       ├── scroll/          # scroll.asm (skærm-scrolling process)
    │       ├── tmp759/          # tmp759.asm (Terminal Message Process)
    │       ├── vout/            # vout.asm + VOUT.PLM (skærm-output driver process)
    │       └── netdrv/          # netdrv.asm (-DNETDRV_REV=1|2 -> NETDRV.RSP & NETDRVB.RSP)
    └── rc750/                   # RC750 Partner (forberedt)
        └── README.md            # Hardwarearkitektur og forskelle fra RC759
```

---

## 2. Arkitektur og Varianter

Regnecentralen leverede to primære Concurrent CP/M kernevarianter til RC759 Piccoline samt 7 specifikke RSP-moduler:

### XIOS-kerner
| Kerne | Filnavn | Størrelse | Beskrivelse |
|---|---|---|---|
| **Kerne 1** | `XIOS1.CON` | 25.728 bytes | 1 virtuel konsol (`NUM_VIR_CONS=1`) |
| **Kerne 4** | `XIOS4.CON` | 29.440 bytes | 4 virtuelle konsoller (`NUM_VIR_CONS=4`) |

Begge kerner samles fra de samme 11 selvstændige UASM-moduler i `rc/rc759/xios/` parametriseret med `-DNUM_VIR_CONS=1` eller `-DNUM_VIR_CONS=4` og linket med `LINK-86 v1.4` (`[DATA[ORIGIN[0]]]`).

### Resident System Processes (RSP)
| RSP Modul | Kildekode | Sprog / Assembler | Link-option | Outputstørrelse | Beskrivelse |
|---|---|---|---|---|---|
| **CLOCK** | `clock/clock.asm` | UASM (MASM-syntaks) | `[DATA[ORIGIN[0]]]` | 640 bytes | Realtidsur / periodisk timer |
| **SCROLL** | `scroll/scroll.asm` | UASM (MASM-syntaks) | `[DATA[ORIGIN[0]]]` | 640 bytes | Skærm scrolling og viewport management |
| **VOUT** | `vout/VOUT.PLM` / `vout/vout.asm` | Intel PL/M-86 / UASM | `[DATA[ORIGIN[0]]]` | 2.944 bytes | Skærm-output driver til RC759 CRTC |
| **PIN** | `pin/PIN.PLM` / `pin/pin.asm` | Intel PL/M-86 / UASM | `[DATA[ORIGIN[0]]]` | 3.328 bytes | Tastatur-input driver og bufferstyring |
| **TMP759** | `tmp759/tmp759.asm` | UASM (MASM-syntaks) | `[DATA[ORIGIN[0]]]` | 7.168 bytes | Terminal Message Process (kommandolinjeparser) |
| **NETDRV** | `netdrv/netdrv.asm` (`-DNETDRV_REV=1`) | UASM (MASM-syntaks) | `[DATA[ORIGIN[0]]]` | 17.664 bytes | RC-Net netværksdriver (32 forbindelser) |
| **NETDRVB** | `netdrv/netdrv.asm` (`-DNETDRV_REV=2`) | UASM (MASM-syntaks) | `[DATA[ORIGIN[0]]]` | 22.784 bytes | RC-Net netværksdriver (100 forbindelser) |

Alle 7 RSP-moduler er fuldstændigt disassemblerede og kildekodemæssigt rekonstruerede. For `VOUT` og `PIN` foreligger de originale Intel PL/M-86 kildetekster (`VOUT.PLM` og `PIN.PLM`), mens UASM `.asm`-kilderne bygger 100% byte-identisk med distributionsdisketterne fra 1983. Til fremtidige builds, når vi ændrer på kildeteksten (f.eks. til RC750 Partner eller udvidelser), er 100% byte-match ikke længere et krav, og byggekæden kan skifte direkte til PL/M-kilderne.

For en detaljeret gennemgang af PL/M-86 compiler-forskellene (v1.0 vs. v3.30 peephole-optimeringer) og Regnecentralens specifikke kildekodedifferencer, se [rc/rc759/rsp/README.md](file:///Users/ravn/z80/tasks/rc75x-ccpm/rc/rc759/rsp/README.md).

For en udtømmende teknisk reference over samtlige styresystems- og hardware-datastrukturer (Process Descriptor, Queue Descriptor, Queue Parameter Block, User Data Area, CCB, SYSDAT og netværksdeskriptorer), se [DATA_STRUCTURES.md](file:///Users/ravn/z80/tasks/rc75x-ccpm/DATA_STRUCTURES.md).

---

## 3. Byggevejledning

### Forudsætninger
Byggesystemet benytter **UASM v2.60** (`scratch/tools/uasm`, kan overstyres med `UASM=...`) til RC759 XIOS og RSP-modulerne samt `emu2` til at afvikle Digital Researchs 16-bit værktøjer (`ASM86`, `RASM86`, `LINK86`, `GENCMD`, `GENCCPM`):
- UASM (`scratch/tools/uasm`).
- C-compiler / Make (hvis `emu2` skal bygges automatisk fra submodule).

### Hurtig bygning
Kør byggescriptet fra workspace-roden eller fra `tasks/rc75x-ccpm/`:

```bash
cd tasks/rc75x-ccpm
./build_all.sh
```

Scriptet udfører automatisk:
1. Bygger automatisk `emu2-cpm86/emu2`, hvis eksekverbaren ikke allerede findes.
2. Bygger og verificerer alle 6 Digital Research kerne-moduler (`SUP`, `RTM`, `MEM`, `CIO`, `BDOS`, `SYSDAT`) fra kilder via `ASM86` og `RASM86`.
3. Samler de 11 XIOS-moduler med UASM (`-q -nomlib -omf -DNUM_VIR_CONS=1|4`) og linker dem med `LINK-86` til `XIOS1.CON` og `XIOS4.CON`.
4. Samler alle 7 RSP-moduler (`CLOCK`, `SCROLL`, `VOUT`, `PIN`, `TMP759`, `NETDRV`, `NETDRVB`) med UASM og linker med `LINK-86`.
5. Kører `GENCCPM.CMD` (+ `CPGENNET.CMD` / `CPADDNET.CMD` for net-varianterne) og verificerer samtlige **10 SW1400 v2.3 `ccpm*.sys`-varianter** (`disk3/ccpm1`, `disk3/ccpm4`, `disk2/ccpm1`, `disk2/ccpm4` 100% byte-identiske; `disk3/ccpm1r`, `ccpm4r`, `ccpm1s`, `ccpm4s`, `ccpm1rs`, `ccpm4rs` 100% byte-identiske på alle definerede bytes + 59–203 B uinitialiseret RAM-slack i slutningen).
6. Validerer samtlige delmoduler mod `dist/genccpm-kit/` (100% byte-match) samt `CCPM1.SYS` mod den dokumenterede baseline (`cff62227...`). For detaljer om Flemming Kraglunds tilpasninger i kernen, se [dri/RC_CUSTOMIZATIONS.md](file:///Users/ravn/z80/tasks/rc75x-ccpm/dri/RC_CUSTOMIZATIONS.md).

---

## 4. Verifikations-orakel (SHA-256)

Følgende kontrolsummer verificerer 100% byte-identitet mod distributionsdisketterne (`dist/genccpm-kit/`):

| Komponent | Filnavn | Bytes | SHA-256 Checksum |
|---|---|---|---|
| XIOS Kerne 1 | `xios1.con` | 25.728 | `6e52c1cac38202fff5c6a8e24a9c8747892f6956591373a161aa2da76b6e592d` |
| XIOS Kerne 4 | `xios4.con` | 29.440 | `7ac3a6b9925483795539b42f0be93ec952791dc9fcf33fca740ecec07fbf6a53` |
| CLOCK RSP | `clock.rsp` | 640 | `9b24ff61d5f5892e24539ac3d428fb42fb92dedac7cc6f38256c842ce859199d` |
| SCROLL RSP | `scroll.rsp` | 640 | `a29593a77c26fcd23b12e115f5dc5ba9b171a3235093dbe8bf62fe6cf6cf4814` |
| VOUT RSP | `vout.rsp` | 2.944 | `f665ed8912d8477a0dcaea6ea57002faa43ccba70539ea610e3722c7732845c3` |
| PIN RSP | `pin.rsp` | 3.328 | `65c9cbd7d6be3c7b9fd6d870b83dab9dc1a9d338af1aa00a673ca5e41452403a` |
| TMP759 RSP | `tmp759.rsp` | 7.168 | `87ee6d2ba31706d8e6fe09021dedfc2e78dbbef859253916db8e6bf0ac613f16` |
| NETDRV RSP | `netdrv.rsp` | 17.664 | `6de4aef19f026b172fe5774c70329b6877c6ea7b68fad262a59489e88de48ba6` |
| NETDRVB RSP | `netdrvb.rsp` | 22.784 | `8077c95d510c314cc00f86560f353e421728fb6f5765aabace17a7a6eafc309b` |
| Systemkerne (GENCCPM genereret) | `ccpm.sys` | 77.568 | `cff62227a6241dd7ed244f769028d0731569059c733354172c04d0e8958be7c5` |

---

## 5. Forberedelse for RC750 Partner

RC750 Partner deler CPU (Intel 80186) og operativsystemstruktur med RC759 Piccoline, men har forskelle i:
- LCD fladskærmscontroller vs. RC759 Intel 82730 CRT controller.
- Intern I/O- og tastaturinterfacetilknytning.
- Fastmonteret RAM/ROM layout.
- Specifikke Partner RSP'er (`pin750.rsp`, `vout750.rsp` etc.).
