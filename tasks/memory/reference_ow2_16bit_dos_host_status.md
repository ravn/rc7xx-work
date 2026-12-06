---
name: reference_ow2_16bit_dos_host_status
description: Hvilke OW2-tools findes stadig som 16-bit DOS binære vs. kun 32-bit protected-mode. Baseline for selfhosted CP/M-86-overvejelser.
metadata:
  type: reference
---

OW2's tree pr. 2026-12-06 har et `dosi86` host-target for mange tools men
IKKE for C-compileren eller linkeren. Mønsteret er stabilt gennem OW2's
historik — git `--diff-filter=D` viser ikke at wcc's 16-bit host nogensinde
er fjernet fra træet; den eksisterer simpelthen ikke i den open-sourced
codebase (siden Watcom C 1.0/v10 ca. 1993 har compileren været 32-bit
protected-mode).

## Tools med `dosi86` host-target (stadig 16-bit DOS .exe)

Verificeret via `find bld -maxdepth 3 -type d -name "dosi86"`:

- **wasm** — assembleren
- **wmake** (bygges som `wmaker.exe`) — make-utility
- **cpp** — preprocessor
- **wpack, wstrip, wtouch** — OMF-manipulation
- **exedump, dmpobj** — object/exe dumpere
- **hcdos** — help-compiler
- **bdiff** — binary diff
- **wcl, wcl386, owcc, wclaxp, wclppc** — driver-wrappers (ikke selve compileren)
- **wl/exe2bin, wl/ovlldr, wl/fcenable, wl/ms2wlink** — linker-hjælpere
- **wres, rcsdll, womp** — resource/OMF-tools
- posix-tools, vi, graphlib, ui, cmdedit, techinfo
- **causeway/cwc** — DOS extender kerne
- fpuemu, wattcp, wsample, wprof, ide/lib, gui/ui

## Tools der KUN har 32-bit host (dos386 eller lignende)

- **`wcc`** — C-compiler for i86 (bld/cc/i86/) har hosts: `dos386`,
  `linux386`, `linuxa64`, `linuxarm`, `linuxx64`, `bsda64`, `bsdx64`,
  `nt386.*`, `ntaxp.dll`, `ntx64.dll`, `os2386.*`, `osxa64`, `osxarm`,
  `osxx64`, `qnx386`. Ingen `dosi86`.
- **`wcc386`** — C-compiler for 386. Samme mønster, 32-bit only.
- **`plusplus`** — C++ compiler. Samme.
- **`wlink`** — linkeren (bld/wl/) har `dos386`, `dos2386` m.m. — kun
  32-bit DOS hosts. INGEN `dosi86`.

## Hvorfor — eksplicit maintainer-beslutning

**Smoking gun:** commit **`7756fb1cc2`** af Jiri Malak (OW2's eneste
merger), 13. maj 2021, med titel **"fix hw registers definitions / 16-bit
host CPU no longer supported"**. Commit'en konverterer code-generatorens
register-definitioner (`bld/cg/risc/mps/h/mps64reg.h`,
`bld/cg/s37/h/cgs37reg.h`) fra 10×`0xNNNNU` (16-bit immediates, der kunne
repræsenteres på 16-bit host) til 5×`0xNNNNNNNNU` (32-bit immediates). Det
der tidligere kunne have compileret på 16-bit host blev aktivt brudt.

Baggrund: Watcom C/C++ 10 (1993) konsolidere på 32-bit protected mode
(Phar Lap's `run386`/`run286` extender, senere DOS/4GW, nu DOS/32A).
Compileren og linkeren blev omskrevet til at udnytte flad 32-bit
adressering.

**Præcis bisect-historik (2002-05-15):**

| Commit | Tidspunkt | Status |
|---|---|---|
| `6b9cb44389` "Initial checkin" | 04:29 | **wcc 16-bit DOS host EKSISTEREDE** (`bld/cc/dosi86/`). Watcom C/C++ 1.1 fra Sybase. |
| `1b9e0ce0d5` "OpenWatcom Perforce Development" | 23:24 | **Fjernet samme dag**. |
| `7756fb1cc2` "16-bit host CPU no longer supported" | 2021-05-13 | jmalak bryder CG-register-makroer. |

Commit `1b9e0ce0d5` er monstrøst: 26.993 filer ændret, +3.238.184 /
−466.079 linjer, Perforce-changelist-interval 17272 → 37426 (~20.000
interne Watcom/Sybase changelists squashed i én offentlig commit).
Commit-messaget er bare "OpenWatcom Perforce Development" — ingen
forklaring på hvorfor 16-bit host blev dropped. Sletningen ramte både
wcc (`dosi86`, `nti86`, `os2i86`, `osii86`, `qnxi86`, `qnxi86.l`) og
plusplus (`dosi86`, `dosi86.mif`, `nti86.axp`, `codei86.gh`).

**Konsekvens for at skaffe en 16-bit wcc i live:** eneste vej er at
forka fra `6b9cb44389` (Watcom 1.1 source, 2002-04) og aldrig merge med
moderne OW2. Den codebase er 23+ år gammel, mangler alle OW2-fixes,
C99/C11/C23 forbedringer, DWARF debug, moderne Linux/BSD-hosts.
Realistisk pris: genimplementere alle OW2-forbedringer selv.

De auxiliary tools (wasm, wmake, cpp, utilities) blev beholdt som 16-bit
hosts fordi de er små, enkle, og nyttige for selvbyggere på DOS.

## Praktiske konsekvenser

- Enhver selfhosted DOS-byggerkæde i dag kræver en 32-bit DOS extender
  (DOS/32A, Causeway, DOS/4GW) for at compileren kan køre.
- For CP/M-86 host af et OW2-subset er wasm + wmake + cpp + ms2wlink
  realistiske porter; wcc er IKKE det uden store ændringer i selve
  compilerkodebasen.
- Se `[[project_cpm86_selfhosted_paths]]` for konkrete scenarier.

## Relateret
- `reference_ow2_contribution_process` — bidragsproces
- `project_cpm86_selfhosted_paths` — hvad kan realistisk køre på CP/M-86
