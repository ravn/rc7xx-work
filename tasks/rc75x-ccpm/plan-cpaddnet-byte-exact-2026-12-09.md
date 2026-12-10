# Plan: byte-exact ccpm1r.sys — køre fabrikkens merge-værktøj (2026-12-09)

Mål: `ccpm1r.sys` (123136 B) generatorisk == `dist/sw1400-v2.3/disk3/ccpm1r.sys`
(`cmp` ren), produceret af det VIRKELIGE merge-værktøj — ikke min python-model
(sejler allerede byte-exact, men er en reverse-engineeret genfortælling).

Den fulde tekniske tilstand ligger i
`tasks/memory/reference_cpaddnet_merge_trace_state_2026_12_09.md`
(sektion "CORRECTIONS + new state, same-day segment 2" — READ FIRST).
Kort genfortalt (alle punkter verificeret):

1. Alle filer (ccpm1.sys, drnet.cmd, cpaddnet.cmd, oraklet) er DR **OVLY**
   sig 0x0901/0xb101; emu2 loader dem RAW uden overlay-relokering.
2. DR cpaddnet under emu2: 123776 B (+640). Beslutningsfunktionen er dekoderet
   fra den rigtige loaded image (`scratch/tmp/cpgennet-probe/bd28/code.bin`,
   IP == offset i den fil): shr/shl-by-CL (CL=7, IKKE division), dword-eq/neq
   comparatorer 0x22b3/0x22cb, KEEP-gren ved `count*128 == 0` (0x156A),
   [0x1012] aldrig skrevet, alle BDOS-kald returnerer succes.
3. Diff-strukturen: oraklet **nullet/nummererede OM BDOS-dispatch-tabellen**
   (periodiske 12-B indhug 0xD892–0xE44A, 658-B vindue 0xE44A–0xE6DC);
   fra ~0x1F000 ren +640 komprimering. Min kørsel beholder tabellen uhåndteret.
4. **RC-sporet (prime lead, ubekræftet):** `dist/rr3.1-d2/` indeholder
   `rcaddnet.cmd` (35200 B) og `rcgennet.cmd` (46976 B) med danske strenge
   ("NETDRV.RSP mangler i styresystemet, kald GENCCPM igen og inkluder",
   "RCADDNET: %s%s"). Oraklet er RC-produktet => fabrikkens værktøj var
   formodentlig rcaddnet/rcgennet, ikke DR cpaddnet. rcaddnet bryder sammen
   under emu2 (BDOS f=0x48/0x9c/0x8f fra CS=0237/00D1) — pga. punkt 1.

## Route A (foretrukken): OVLY-relokering i emu2, kør rcaddnet

1. Læs OVLY-header-felterne korrekt i `emu2-cpm86/src/loader.c`
   (`dos_read_overlay`, linje ~791) — header 16 B: [sig, segsize, segsize,
   0x0200, codestart, 0, codestart, ...]; find feltet(er) der giver
   sekventiel segment-basis + reloc-tabellen (sammenlign med MZ-stien).
2. Implementér OVLY-segment-relokering i loaderen og i BDOS 4B03-overlay-load
   (`src/dos.c`, 4B03-handler ~1462). Kilden til sand format-semantik:
   DR DOS 3.2/CP/M-86- eller DR-net-manualerne i `tasks/rc75x-ccpm/ocr|dri`
   (hvis OVLY-afsnit mangler: check `docs`/manual-PDF'erne i projektet FØR net).
3. Valider emu2's nye loader MOD DR cpaddnet: output skal forblive 123776
   (ingen regression) — cpaddnet kører i dag "tilfældigt rigtigt" rådt.
4. Kør `rcaddnet.cmd` i bdNN-mappen med inputs fra `dist/rr3.1-d2/`
   (ccpm1.sys, drnet.cmd, netdrv.rsp; husk recopy af CCPM.SYS for hvert run —
   case-insensitive APFS-fælde). Hvis argv kræves: check emu2's PSP/command-
   tail-levering; værktøjet kan være interaktivt (stdin fra fil virker for
   cpaddnet; brug samme teknik).
5. Accept: output 123136 B og `cmp` ren mod oraklet. Ellers: sammenlign
   rcaddnets BDOS-kaldsekvens (EMU2_TRACE_BDOS) med cpaddnets (bd33) — afvigelsen
   peger på hvad der mangler.
6. Hvis rcaddnet producerer 123136 men != orakel byte-for-byte: gentag med
   `rcgennet.cmd` (GENCCPM-varianten, 46976 B — "kald GENCCPM igen" i strenge
   antyder at rcgennet er den primære generator).

## Route B (backup): kør rcaddnet under ægte DR CP/M-86 i MAME

rc702sem702-booter CP/M-86 (se `tasks/memory/` for MAME-regler; KUN via
Makefile-targets/`scripts/mame_capture.sh`-agige wrappers — aldrig rå MAME).
Disk-billede: rr3.1-d2-filerne + COMMAND.COM. Samme acceptkriterie.

## Route C (fallback, ingen emulering): korrelations-analyse

Fra bd34/bd35-logs: korélér de 731 `0x219b` copy-outs med output-offsets; find
iterationerne der SKULLE have nulstillet/omnummereret dispatch-tabellen
(0xD860–0xE6DC); instrument præcis disse. Dette er den langsomme vej — brug den
kun hvis A og B fejler.

## Instrumentering (emu2-cpm86, commit lokalt — ikke pushet uden ordre)

Env-vars: `EMU2_TRACE_JCC`, `EMU2_TRACE_CALLARGS=<hex-ip-list>`,
`EMU2_WATCHMEM=<lo>-<hi>`, `EMU2_DUMPMEM`, `EMU2_TRACE_BDOS`,
`EMU2_NO_EOF_ZERO`. Kørselsopskrift: ny bdNN-map pr. run, recopy
`bd7/{cpaddnet.cmd,drnet.cmd}` + frisk `dist/sw1400-v2.3/disk2/ccpm1.sys`
som `ccpm.sys` (bd26-merger-kopien er PATCHED — brug den aldrig).

## Bedst-before-husk

- IP == offset i bd28/code.bin (CS=0098). ALDRIG fil-offset for OVLY'er.
- "div-7", "0x39400000-input", "IP==filoffset", "EOF-zero-forårsagelse" er alle
  FALSIFICEREDE — genopliv dem ikke.
- Python-modellen (`tasks/rc75x-ccpm/` jf. memory-node) er byte-exact og
  dækker produktions behovet; denne plan handler om at understande via
  fabrikkens eget værktøj.

## Route-B status-opdatering (2026-12-09, sen aften)

- **Skaerm-laesning loest:** display-buffer fysisk 0x1A000, 320 B/raekke, lo=ASCII,
  hi=attr (0x18 normal, 0x08 = marker/highlight). Se
  `tasks/memory/reference_netvedl_screen_drive_2026_12_09.md`.
- **MENU-VERKLIGHED (VERIFICERET via passiv recorder):** NETVEDL's menu har ALLE
  8 punkter A–H paa SAMME side (tidligere A–F-only var midt-render-snapshot).
  G = "Ukonfigureret styresystem fra [CCPM.SYS]", H = "Generering af netsystem til
  [CCPMNET.SYS]" — filnavne er alleredefyldte felter.
- **TAST-MODEL:** bogstav flytter marker, CR aktiverer (bruger-faktum + nav6/7/8
  bekraeftet). seq_pressed DOWN/UP/PGUP/PGDN flytter IKKE marker (tokens findes
  men naaer ikke HLE-tastatur-matrixen, se rc759_kbd.cpp row_4/row_5). Naeste
  automatiseringsforsog: `ioport.ports["row_5"]:write()` direkte paa matrix-bits,
  ELLER seq_from_tokens paa PORT_NAME "A1".."A4".
- **FALSIFICERET:** manglende SNET/RNET/RSNET/ADDNET.CMD alene blokerer ikke;
  der findes IKKE noget "Kører" der LOSNER med flere CR'er.
- **MANUEL SESSION:** `tools/run_rc759_manual.sh` (1x fart, 900 s, passiv
  skermlog i scratch/tmp/cpgennet-probe/manual.log). 10x-feld (AGENTS-sikret
  wrapper havde -nothrottle) fik brugeren til at lobe tor — hold -nothrottle
  UDE af interaktive koversler.

## STATUS 2026-12-10 (Route A realiseret offline — byte-exact er nu revisions-arbejde)
- HELE kaeden (GENCCPM, rcgennet, rcaddnet) koerer OFFLINE under emu2-cpm86; se
  `tasks/memory/reference_netvedl_offline_emu2_chain_2026_12_09.md` for opskrifter.
- rcaddnet-verifikation: samme 5-region-edit-struktur paa baade bd67-base OG egen
  GENCCPM-base (b_net1) -> mergeren er paavist den aegte.
- +6656-B-deltaet var FORKERTE MODUL-REVISIONER i arbejdsdir, ikke menu-svar.
  Fabriks-basen (orc[:0x18e80]) er 100% dækket af 256-B-blokke fra dist (398/398).
- Noegle-revisioner: sup.con = sw1400-v1.2 (7936 B!), netdrv.rsp = genccpm-kit
  (17664 B, IKKE rr3.1's 17792 B), bdos/cio/mem = v2.3-disk2, xios1 = genccpm-kit.
- work2/ (korrekte revisioner, RSP: tmp759,pin759,vout,netdrv) -> 93696 B; mangler
  ~7936 B hale (scroll/MXdma0 + RSP-partitionspadding) -> naeste koersel MED
  clock.rsp+scroll.rsp (rr3.1-d2). Invertering af oraklet er vejslut (flag-checks).

## STATUS 2026-12-10 (LØST — integreret i `build_all.sh`)
- **Rodårsag verificeret:** `dist/sw1400-v2.3/disk3/ccpm1r.sys` (123136 B) er
  bygget af `sw1400-v2.3/disk2`-modulerne via `GENCCPM.CMD` + `CPADDNET.CMD`
  + `drnet.cmd` (ikke `rcaddnet.cmd` og ikke `sup.con` v1.2). Hele `grp0`
  (`0x80..0x6bb0`, 27440 B) matcher `disk2/ccpm1.sys` på nær `oslabel`
  (`"Netbruger-system med 1 konsol"`), og `drnet.cmd` ligger verbatim fra
  `0x170c0`.
- **Hvorfor tidligere kørsler gav 123776 B (+640 B):** `disk2/ccpm1.sys` har
  41 hukommelsespartitioner (`MEM1`), mens oraklets base (94464 B) har **35**
  partitioner (`a=2220,2420,200`, `a=2420,2830,410`, `a=2830,4430,200`,
  `a=4430,8030,400`, `a=8030,c030,1000`), hvilket giver `-656 B` (`-320 B` i
  `mfl`/`mdul`, `-336 B` i `pul` -> `rspseg=0x1731`).
- **Verificeret match:** `build_all.sh` bygger nu alle moduler fra kildekode
  og genererer `disk3/ccpm1r.sys` = **123136 B**, **100% byte-identisk på
  alle 122965 definerede bytes (`0x00000..0x1e054`)**. De sidste 171 bytes
  (`0x1e055..0x1e0ff`) er uinitialiseret RAM-slack (`genccpm.cmd`-rester +
  `55 AA` BIOS-mønster i oraklet).
