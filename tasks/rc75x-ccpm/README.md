# RC75x Concurrent CP/M-86 (CC/M-86) Byggemiljø

Dette katalog (`tasks/rc75x-ccpm/`) indeholder det komplette kildetekst- og byggemiljø til Concurrent CP/M-86 v3.1 for Regnecentralens RC75x-serie (RC759 Piccoline og forberedt for RC750 Partner).

Byggemiljøet bygger samtlige DRI kerne-moduler, XIOS-kerner, RSP-processer og det samlede system udelukkende med Digital Researchs originale værktøjer (`ASM86 v1.1`, `RASM-86 v1.2`, `LINK-86 v1.4`, `GENCMD.CMD` og `GENCCPM.CMD`) afviklet via CP/M-86 emulatoren `emu2`. Bygningen opnår **100% byte-perfekthed (0 diffs)** mod de originale distributionsdisketter på alle delkomponenter og på den genererede `CCPM1.SYS`.

---

## Systemarkitektur og Byggekæde

```text
[ tasks/rc75x-ccpm/dri/src/ ]
  SUP.A86, RTM.A86, MEM.A86, CIO.A86, SYSDAT.A86  -->  ASM86 + GENCMD  -->  .CON moduler
  BDOS.A86                                         -->  RASM86 + LINK86 -->  BDOS.CON
                                                                                 |
[ tasks/rc75x-ccpm/rc/rc759/xios/ ]                                              |
  xios_code.asm + gen_xios.py                      -->  RASM86 + LINK86 -->  XIOS1/4.CON
                                                                                 |
[ tasks/rc75x-ccpm/rc/rc759/rsp/ ]                                               |
  7x RSP kilder (.A86 / .PLM)                      -->  RASM86 + LINK86 -->  7x .RSP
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
├── build_and_verify_rsp.sh      # Byg og verificér alle 7 RSP moduler via RASM-86/LINK-86
├── README.md                    # Denne dokumentation
├── dri/                         # Digital Research originale moduler og værktøjer
│   ├── build_dri.sh             # Bygger alle 6 DRI kerne-moduler fra kildekode
│   ├── src/                     # DRI kildetekster og includes (SUP, RTM, MEM, CIO, BDOS, SYSDAT)
│   ├── con/                     # Genererede DRI moduler og konfigurationsdefinitioner
│   └── tools/                   # DRI værktøjer (ASM86, RASM86, LINK86, GENCMD, GENCCPM)
└── rc/                          # Regnecentralen maskinspecifikke moduler
    ├── rc759/                   # RC759 Piccoline
    │   ├── xios/                # XIOS kildetekst og generator
    │   │   ├── xios_code.asm    # Fuld XIOS kildetekst (1 samlet modul, sigende labels)
    │   │   ├── gen_xios.py      # Generator for XIOS1/XIOS4 A86 kildetekst
    │   │   ├── hardware.inc     # RC759 I/O-porte, CRTC 82730, Floppy/HDC definitioner
    │   │   ├── license.inc      # RC/DRI licenshoved
    │   │   └── rasm86.inc       # RASM-86 kompatibilitetsmakroer og konstanter
    │   └── rsp/                 # Resident System Processes (.A86 -> .RSP)
    │       ├── clock/           # CLOCK.A86 (realtidsur / tick process)
    │       ├── pin/             # PIN.A86 (tastatur / input process)
    │       ├── scroll/          # SCROLL.A86 (skærm-scrolling process)
    │       ├── tmp759/          # TMP759.A86 (Terminal Message Process)
    │       ├── vout/            # VOUT.A86 (skærm-output driver process)
    │       └── netdrv/          # NETDRV.A86 & NETDRVB.A86 (RC-Net netværksdrivere)
    └── rc750/                   # RC750 Partner (forberedt)
        └── README.md            # Hardwarearkitektur og forskelle fra RC759
```

---

## 2. Arkitektur og Varianter

Regnecentralen leverede to primære Concurrent CP/M kernevarianter til RC759 Piccoline samt 7 specifikke RSP-moduler:

### XIOS-kerner
| Kerne | Filnavn | Størrelse | Beskrivelse |
|---|---|---|---|
| **Kerne 1** | `XIOS1.CON` | 25.728 bytes | Standard floppy-system (2x 5.25" / 3.5" diskettedrev) |
| **Kerne 4** | `XIOS4.CON` | 29.440 bytes | Harddisk-system (inkl. SASI/MFM harddisk-driver og cache) |

Begge kerner bygges af samme kildetekstgrundlag (`xios_code.asm` + parametrisering via `gen_xios.py` og `rasm86.inc`).

### Resident System Processes (RSP)
| RSP Modul | Kildekode | Sprog | Link-option | Outputstørrelse | Beskrivelse |
|---|---|---|---|---|---|
| **CLOCK** | `CLOCK.A86` | ASM-86 | `[DATA[ORIGIN[0]]]` | 640 bytes | Realtidsur / periodisk timer |
| **SCROLL** | `SCROLL.A86` | ASM-86 | `[DATA[ORIGIN[0]]]` | 640 bytes | Skærm scrolling og viewport management |
| **VOUT** | `VOUT.PLM` / `VOUT.A86` | Intel PL/M-86 | `[DATA[ORIGIN[0]]]` | 2.944 bytes | Skærm-output driver til RC759 CRTC |
| **PIN** | `PIN.PLM` / `PIN.A86` | Intel PL/M-86 | `[DATA[ORIGIN[0]]]` | 3.328 bytes | Tastatur-input driver og bufferstyring |
| **TMP759** | `TMP759.A86` | ASM-86 | `[DATA[ORIGIN[0]]]` | 7.168 bytes | Terminal Message Process (kommandolinjeparser) |
| **NETDRV** | `NETDRV.A86` | ASM-86 | `[DATA[ORIGIN[0]]]` | 17.664 bytes | RC-Net netværksdriver (standard) |
| **NETDRVB** | `NETDRVB.A86` | ASM-86 | `[DATA[ORIGIN[0]]]` | 22.784 bytes | RC-Net netværksdriver (udvidet buffer) |

Alle 7 RSP-moduler er fuldstændigt disassemblerede og kildekodemæssigt rekonstruerede. For `VOUT` og `PIN` foreligger de originale Intel PL/M-86 kildetekster (`VOUT.PLM` og `PIN.PLM`), mens `.A86`-varianterne bevares i test- og byggekæden som deterministiske orakler, der opfylder 100% byte-perfekthed mod distributionsdisketterne fra 1983. Til fremtidige builds, når vi ændrer på kildeteksten (f.eks. til RC750 Partner eller udvidelser), er 100% byte-match ikke længere et krav, og byggekæden kan skifte direkte til PL/M-kilderne.

For en detaljeret gennemgang af PL/M-86 compiler-forskellene (v1.0 vs. v3.30 peephole-optimeringer) og Regnecentralens specifikke kildekodedifferencer, se [rc/rc759/rsp/README.md](file:///Users/ravn/z80/tasks/rc75x-ccpm/rc/rc759/rsp/README.md).

For en udtømmende teknisk reference over samtlige styresystems- og hardware-datastrukturer (Process Descriptor, Queue Descriptor, Queue Parameter Block, User Data Area, CCB, SYSDAT og netværksdeskriptorer), se [DATA_STRUCTURES.md](file:///Users/ravn/z80/tasks/rc75x-ccpm/DATA_STRUCTURES.md).

---

## 3. Byggevejledning

### Forudsætninger
Byggesystemet er 100% uafhængigt af eksterne assemblere. Det benytter udelukkende `emu2` til at afvikle Digital Researchs officielle 16-bit værktøjer (`ASM86`, `RASM86`, `LINK86`, `GENCMD`, `GENCCPM`):
- C-compiler / Make (hvis `emu2` skal bygges automatisk fra submodule).
- Python 3.

### Hurtig bygning
Kør byggescriptet fra workspace-roden eller fra `tasks/rc75x-ccpm/`:

```bash
cd tasks/rc75x-ccpm
./build_all.sh
```

Scriptet udfører automatisk:
1. Bygger automatisk `emu2-cpm86/emu2`, hvis eksekverbaren ikke allerede findes.
2. Bygger og verificerer alle 6 Digital Research kerne-moduler (`SUP`, `RTM`, `MEM`, `CIO`, `BDOS`, `SYSDAT`) fra kilder via `ASM86` og `RASM86`.
3. Genererer og samler `XIOS.A86` for Kerne 1 og Kerne 4 via `gen_xios.py`, `RASM-86` og `LINK-86`.
4. Samler og linker samtlige 7 RSP-moduler (`CLOCK`, `SCROLL`, `VOUT`, `PIN`, `TMP759`, `NETDRV`, `NETDRVB`).
5. Kører `GENCCPM.CMD` for at sammensætte det færdige `CCPM1.SYS` (77.568 bytes).
6. Validerer samtlige moduler og `CCPM1.SYS` mod de officielle distributionsorakler. For detaljer om Flemming Kraglunds tilpasninger i kernen, se [dri/RC_CUSTOMIZATIONS.md](file:///Users/ravn/z80/tasks/rc75x-ccpm/dri/RC_CUSTOMIZATIONS.md).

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
