---
name: project_cpm86_selfhosted_paths
description: Tre realistiske scenarier for selfhosted OW2 under CP/M-86 — fra "subset af auxiliary tools" til "fuld compiler". Baseline: wcc har aldrig været 16-bit DOS i OW2.
metadata:
  type: project
---

**Nordstjernen** (bruger 2026-12-06): "køre OW2 selfhosted under CP/M-86
(med nok hukommelse). Eventuelt en delmængde. Bare compileren, ikke
debugger og tilscarede."

**Why:** Målet er ambitøst men ikke urealistisk på moderne RC759-klasse
hardware (1 MB+ RAM muligt via EMS-kort, 80186@6 MHz). Giver langsigtet
mening fordi det ville være end-to-end CP/M-86-værktøjskæde uden
krydskompilering.

**How to apply:** Hvis/når brugeren aktiverer dette som arbejdsmål,
vælg scenarie ud fra faktisk tilgængelig RAM, tolerance for
porteringsarbejde, og om "selfhosted" betyder "al compilering sker på
CP/M-86" eller "lokal assembly/link, kildekode compiles eksternt".

## Baseline-begrænsning

Verificeret i `[[reference_ow2_16bit_dos_host_status]]`:
- **`wcc` har aldrig været 16-bit DOS** i OW2's codebase (minimum
  siden Watcom C 10 ca. 1993). Al compiler-kode antager flad 32-bit
  adressering — symboltabeller, pointer-aritmetik, memory-model-
  håndtering i selve parseren. Porteringsindsats til 16-bit segmenteret:
  anslået **flere personår**.
- **`wlink` har heller aldrig været 16-bit DOS** i OW2. Samme problem.
- **`wasm`, `wmake`, `cpp`** og en lang række auxiliary tools har stadig
  `dosi86` host-target og bygger som 16-bit DOS binære. Disse er
  realistiske porter.

## Scenarie A: Auxiliary tools subset på CP/M-86 (realistisk)

**Omfang:** wasm + wmake + cpp + wl/ms2wlink + wl/exe2bin (+ evt. wpack,
wstrip, wtouch).
**Betyder:** Du kan assemble, preprocessere, kalde make og linke på
CP/M-86. **C-kildekode compiles eksternt** på moderne host, OMF-objekter
sendes til CP/M-86 for link.
**Porteringsindsats pr. tool:** 1-4 uger — hvert tool er 50-200 KB kode,
ny OS-seam under `bld/<tool>/cpm86/` + `bld/clib/_cpm/` (findes
allerede). Første port er sværest; efterfølgende bliver sandsynligvis
genbrug.
**RAM-krav:** ~200-400 KB TPA pr. tool. Passer på en RC759 med 293 KB TPA.
**Status:** Ikke begyndt. Realistisk første mål hvis "selfhosted" aktiveres.

## Scenarie B: Scenarie A + wcc386 via 32-bit extender på CP/M-86 (eksperimentelt)

**Omfang:** Scenarie A + port en 32-bit DOS extender (DOS/32A?) til at
køre på CP/M-86's 80186, så wcc386 kan køre native.
**Betyder:** End-to-end C-compilering på CP/M-86.
**Porteringsindsats:** DOS/32A er ~15 KLoC assembly der går op i
protected mode og hooker DOS INT 21h. Skal ændres til at hooke CP/M-86's
INT E0h (BDOS) i stedet. Overskueligt kompleks, ikke umuligt på moderne
80186 med 80286-klasse protected mode. Men: **RC759 er 80186-klassen,
har IKKE protected mode** — så dette kræver 80286+ eller 80386+ CPU, hvilket
RC759 ikke har. Flyttes dette til en 80286/386-baseret CP/M-86 maskine
(findes de?) er det måske muligt. **Blokeret af HW på RC759.**
**Status:** Blokeret. Noter til arkivet.

## Scenarie C: Omskrive wcc til 16-bit (umuligt uden fork)

**Omfang:** Revampe `bld/cc/i86/` så den kan bygges med `wcc -mc` eller
`-ml` som 16-bit DOS .exe, derefter porte til CP/M-86.
**Betyder:** Ægte 16-bit C-compiler på RC759.
**Blokeret af eksplicit maintainer-beslutning:** commit `7756fb1cc2` af
jmalak (2021-05-13, titel: *"fix hw registers definitions / 16-bit host
CPU no longer supported"*) konverterer code-generatorens register-
definitioner fra 16-bit immediates til 32-bit immediates. 16-bit host er
eksplicit erklæret ikke-supporteret af OW2's eneste merger. Ethvert
forsøg på at bygge wcc 16-bit skal derfor rulle den beslutning tilbage.
**Porteringsindsats i øvrigt:** Enorm. Code generator antager 32-bit
flat; symbol tables er typisk store `int`-indexed arrays; parser-kode
bruger `unsigned long` i mange steder der ville kræve 32-bit integer-
support via libgcc-style helper-routines. Realistisk indsats:
**flere personår**, hvorefter performance sandsynligvis er ringe pga.
far-pointer-overhead i alt. Plus: ingen upstream-interesse hos `jmalak`
— det er en divergens der aldrig kan merges tilbage.
**Status:** Ikke realistisk som enkeltpersonprojekt. Ikke muligt uden
permanent fork af OW2.

## Anbefalet rækkefølge hvis målet aktiveres

1. **Prototype port af `wasm` til CP/M-86** — mindste, mest afgrænsede
   tool. Succeskriterium: kan assemble `hello.asm` på RC759 og producere
   samme byte-sekvens som værktøjet på moderne host.
2. **Derefter wmake** — så byggerscripts kan køre native på CP/M-86.
3. **Derefter cpp + ms2wlink** — komplet "OMF-byggerkæde på CP/M-86".
4. **Eventuelt wstrip, wpack, wtouch** — oprydningstools.
5. **Vurder om scenarie B er værd at forfølge** på en 80286/386-baseret
   CP/M-86 maskine hvis en sådan skaffes (ikke RC759).

Alt sammen er tydeligt separat fra `[[project_cpm86_upstream_staged_plan]]`
(platform-support upstream) og `[[feedback_cpm86_upstream_minimal_core]]`
(upstream = kun kerne). Selfhosted CP/M-86 er en langsigtet nedstrøms
anvendelse af upstream-platformen.

## Relateret
- `reference_ow2_16bit_dos_host_status` — hvilke tools har dosi86 host
- `feedback_cpm86_upstream_minimal_core` — upstream-prioritet
- `project_cpm86_upstream_staged_plan` — upstream PR-plan
- `project_rc702_2kb_prom_hard_limit` — RC702 hardware-grænser
