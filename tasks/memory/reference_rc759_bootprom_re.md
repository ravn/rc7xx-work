---
name: reference_rc759_bootprom_re
description: RC759 Piccoline 32 KB Boot PROM v2.1 — where the RE artifacts live, how to regenerate them, verified hashes, and the MAME "fast" BIOS-slot gap.
metadata:
  type: reference
---

2026-11-30, macbook. Alt nedenfor er verificeret denne session (kommandoer vist).

## Hvor tingene ligger

`tasks/rc759-bootprom/` (KUN katalog uden katalogindgang — det er IKKE indekseret
i `MEMORY.md`, så grep efter det):

| Fil | Indhold |
|---|---|
| `reference_piccoline_bootprom.md` | Fuld RE: hukommelsesmodel, ROM-layout pr. offset, boot-sekvens, I/O-portkort, RAM-variabler i `0000:0000`, hotkeys, fast-boot-patch |
| `rc759_bootloader_v2.1.a86` | **Eneste autoritative kilde** (redigeres direkte; CRLF; DSEG/CSEG direktiver; verificeres byte-eksakt mod PROM) |
| `archive/rc759_bootloader_v2.1_nasm.asm` | Arkiveret NASM-kilde (historisk; bruges ikke længere) |
| `archive/asm86_port.py` | Arkiveret port-script NASM→ASM86 (bruges ikke længere) |
| `fontdata.asm` | Separat linkbart DR ASM86 DSEG-modul for fonte (009Eh-2161h, 8388 bytes, byte-eksakt) |
| `font_50hz_dk710.inc`, `font_60hz_dk914.inc` | Fonte (verificeres via `tools/verify_font_incs.py`) |
| *(slettet 2026-12-01)* `tools/disassemble_bootrom.py` | Oprindelig generator — udfaset så `rc759_bootloader_v2.1.asm` kan redigeres direkte uden generator-omvej |
| `tools/patch_fast_bootprom.py` | Producerer `mame/roms/rc759/rc759-fast.rom` (4 patches) |
| `reference_rom_variants.md` | De 5 rc700.dk-PROM'e: identitet, diff-matrix, region-lineage, [V]/[G]-mærkning, åbne punkter |
| `tools/compare_roms.py` | ROM-register (filer/EPROM/crc/sha1/hentesti) + `ident`/`matrix`/`diff`/`strings`/`sdiff`/`regions`; cwd-uafhængig (`RC7XX_ROOT` overstyrer) |
| `tools/disassemble_rom.py` | Generisk 8086-dekodning + nabo-styret data/code-klassifikator + `--selftest`-orakel (PASS) |
| `tools/libdis86.dylib` | Dekoder-eksemplar (Mach-O arm64); **kilden er ikke i workspacet** — `DIS86_LIB` kan overstyre |
| `variants/` | 5 x (`.asm` + `.map.txt`) + `regions-vs-v2.1.txt`; deterministisk (genkørsel gav identiske byte) |

## Verificerede hashes (2026-11-30)

```
mame/roms/rc759/rc759-1-2.1.rom  32768 B  crc32 3a777d56  sha1 a8592d61d5e1f92651a6f5e41c4ba14c9b6cc39b
mame/roms/rc759/rc759-fast.rom    (genereret) crc32 c9c43212 sha1 383c2aa25504d8fb36f40554f608c5216b1dbb8d
```
Variant-familien (alle 32 KB undtagen rod398, crc32 — detaljer i
`reference_rc759_rom_variants_2026_11_30`): `rc759-1-5.1` e1d53845,
`rc759-2-4.0` d3cb752a, `rc759-2-5.1` 00a31948, `rc750-6.0` 32d220c0 (RC750,
ingen MAME-romdef), `rod398-test` 37bb9bf8 (**16 KB**, halvdel; matcher ikke
RC750 under nogen prøvet skive/interleave).
crc32/sha1 på den oprindelige ROM matcher både reference-dokumentet OG
`mame/src/mame/regnecentralen/rc759.cpp:500` (`ROMX_LOAD ... CRC(3a777d56)`).
EPROM-modstykker: ROA955 (low) + ROA956 (high), 2x 27128, interlevet.

## Verifikation (uafhængige byte-orakler mod PROM)

`rc759_bootloader_v2.1.asm` redigeres direkte (generatoren `disassemble_bootrom.py` er slettet 2026-12-01). Alle ændringer verificeres byte-eksakt mod PROM (`CRC32 3a777d56`):

```bash
python3 tasks/rc759-bootprom/tools/verify_asm_coverage.py
python3 tasks/rc759-bootprom/tools/verify_font_incs.py
python3 tasks/rc759-bootprom/tools/asm86_port.py
python3 tasks/rc759-bootprom/tools/asm86_run.py scratch/tmp/bp-port/rc759boo.asm --keep
python3 tasks/rc759-bootprom/tools/asm86_h86_verify.py
python3 tasks/rc759-bootprom/tools/asm86_stmt_diff.py
```

Fast-boot-patch verificeret: præcis 8 bytes ændrer sig, ved de 4 dokumenterede
offsets `3D39h`, `3D88h..3D8Bh`, `406Ch..406Dh`, `44F8h`.

## ASM mod PROM: byte-eksakt, ikke byte-identisk (verificeret 2026-11-30, vaerktoj `tools/verify_asm_coverage.py`)

* Spørgsmålet "er ASM byte-identisk med PROM" er galt stillet — ASM er tekst. Det målte
  svar: **32768/32768 byte (100%) repræsenteret eksplicit, 0 afvigelser, 0 huller** mod den
  CRC-tjekkede ROM **[V]** (rettet 2026-11-30: generatoren emitterer nu den 29-byte
  ubenyttede 60 Hz-post @12C3h–12DFh i stedet for at springe den over).
  Ikon-tabellen 009Eh–01DCh: **stride 11**, rowoff 1, 10 scanlinjer, 29 poster
  koder 00h–1Fh (UDEN BEL/LF/CR) **[V]** — generatoren emitterer per-glyf-blokke.
  Pascal-strenge i tre regioner: `DB laengde, 'tekst'` med labels (2026-11-30).
  Scancode-tabel 2162h: par [pos_code, ascii] med MAME-tast-navne annoteret **[V]**
  (ISR FB84:0428h bekraeftet + rc759_kbd.cpp).  55 par + 00h-terminator, 111 bytes.
  IVT_COMMENTS: 20 rettede per Piccoline/Partner Prog. Guide Appendix C **[V]**;
  INT 08H-13H er 80186-interne (IKKE 8259A IRQ), 8259A IRQ0-7 er INT 20H-27H.
  RAM_0000-segment: 22 nye CCPM runtime-vektorer INT 20H-30H tilfoejt.
  Tekststrenge: CRLF-formateret (DB 'tekst', 0Dh, 0Ah), bootfejl-labels
  (319Ch-31D2h) og boot-pointertabel (31F7h) identificeret, asm86_run-parser
  tilpasset datalabels uden kolon og maks 80 kolonner.
* Vaerktojet laeser fire byte-kilder: instruktions-/data-**byte-annotationer**,
  **offset-annotationer** på DB/DW/DD/TIMES, **loebende** data uden annotation, og de to
  font-.inc. Symbolske DW-indgange (`DW isr_default_trap, CODE_SEGMENT_BASE`) løses via
  85 `EQU`-konstanter + 901 **etiket-adresser** fra dekodningens egne annotationer — det
  gør IVT-prototypens 112 byte til et reelt enighedstjek, ikke et hul **[V]**.
* **Faldgruber**: (1) `0B000h` er hex, ikke binær — `0b`-test foerst giver et falsk hul
  på 2 byte. (2) Annotationer er segment-relative, men to haandskrevne DW-linjer ved
  7F80h/7F84h bruger **absolut** ROM-offset; kun den in-range fortolkning er mulig.
  (3) RAM_0000's `DB 0 ; [NNNNh]`-pladsholdere deler notation med ROM-offsets og skal
  holdes uden for, ellers male RAM-pladsholdere som PROM-byte.
* Negative kontroller koert (muterede kopier via `RC759_ASM=`): aendret literal -> 1
  afvigelse @3D05h; flippet annotation-byte -> 1 afvigelse @3846h; slettet linje ->
  daekning -2 B uden falsk alarm.

## HUL: MAME's "fast"-BIOSvalg er en no-op (verificeret 2026-11-30)

`rc759.cpp` ROM_START definerer 5 BIOS-serier, men slot 0 er:

```cpp
ROM_SYSTEM_BIOS(0, "fast", "1? Version 2.1 (Fast Boot)")
ROMX_LOAD("rc759-1-2.1.rom", ..., ROM_BIOS(0))   // == upatchet ROM!
```

Dvs. `-rc759.bios fast` giver den ALMINDELIGE ROM; den patchede `rc759-fast.rom`
(genereret af `patch_fast_bootprom.py`, CRC32 `c9c43212`) er ikke hængt på nogen
slot. `roms/` er gitignored, så filen er et lokalt artefakt. Rigtige rettelser:
skift slot 0 til `rc759-fast.rom` med `CRC(c9c43212)` + `SKIPCONFIG`, eller fjern
"fast"-etiketten. (MAME må ALDRIG startes raw — se `feedback_mame_always_window_timeout`;
brug scripts/Makefile med `-window -seconds_to_run N -sound none`.)

## Nærliggende arbejdsområder (endnu ikke besluttet)

1. Genopret PROM'en som BYGBAR kilde med 0-byte-diff-orakel, som XIOS/CCPM-arbejdet
   (`tasks/rc75x-ccpm/`): den nuværende asm er kun disassembly, der er ingen
   assembler-vej tilbage til `rc759-1-2.1.rom`. Værktøjskandidat: DR ASM86/RASM-86
   via emu2 (`reference_rc759_ccpm_kernel_and_ci_architecture`), evt.
   `cpm86-assembler-plus-november-1983/`.
   **Status 2026-11-30: MAAL OPNAET — byte-eksakt.** `tools/asm86_port.py` skriver
   dekodningen om til ASM86-dialekt; DR ASM86 v1.1 under emu2 (`tools/asm86_run.py`)
   melder `NUMBER OF ERRORS: 0`, og den `.H86` ASM86 selv laver er **identisk med
   PROM-billedet i alle 32768 byte** (`tools/asm86_h86_verify.py`, 0 afvigelser,
   1214 dataposter). Sætningsorakelet `tools/asm86_stmt_diff.py`: 0/0/0. Reglerne
   og de fire fixe: `reference_asm86_emu2_dialect`.
   **2026-12-01**: `.a86` har DSEG/CSEG direktiver i stedet for dobbelte ORG-par;
   `fontdata.asm` er et separat linkbart DSEG-modul (byte-eksakt 009Eh-2161h);
   `asm86_h86_verify.py` accepterer type 0x82 DSEG-records.
   *Korrigeret tidligere paastand*: jeg skrev at `[ES:BX+01]` skulle være
   `ES:[BX+01]` — det var **gæt**, og manualen (§2.7) dokumenterer hakede
   udtryk som `variable[bx]`, `[BX+DI]`, `[SI]` (base BX/BP, index DI/SI) med
   `BYTE/WORD PTR`, og segment-overrridering på formen `ES:.4000H`. Den reelle
   årsag til de gamle `ILLEGAL INSTRUCTION OPERANDS` var at ASM86 ikke tåler
   et symbol i klammer sammen med registerbase (displacementen tabes) — porten
   sender så sætningen på `DB`-form fra annotationen i stedet.
   *Fejl-tallene*: 204 (ASM86) vs 2204 (listingens linjer) er ingen modsigelse —
   ASM86 melder kun første fejl pr. linje, og naiv tælling af listingens
   markeringer blaser op (1491 markeringer ved 491 fejl, 47 ved 0 fejl).
2. Fast-boot-DRAM-veje: verifikationskrav = `feedback_screenshot_to_verify` +
   rc759 boot er LANGSUM (`reference_rc759_mame_c_verification`: `-seconds_to_run 400`,
   læs SEN snapshot).
3. Ingen åbne issues i ravn/rc7xx-work dækker boot-PROM (åbne er #20-#24 RC759
   XIOS/RSP/NETDRV + older CP/M-86 toolchain-sager).

## Dataformer i data-sektionen (maalt 2026-11-30, vaerktoj `tools/data_shapes.py`)

* **Fonte er posttabeller `[kodebyte][scanlinjer]`, ikke raster.** 50 Hz @01DDh stride 11
  (224 poster 20h-FFh, 8 px, terminator 00h @0B7Dh); 60 Hz @0B8Dh stride **15** som EN
  tabel med 123 poster (29 styrtegn 01h-1Fh forrest, 94 printbare bagest, **5Fh udeladt**);
  14 px/7 px-del @12E0h stride 29 (14 LE-ord: hoj byte = moenster, lav byte = atribut
  3Fh/BFh/FFh). De gamle .inc-filer holdt 1482 byte (bl.a. halvdelen af 60 Hz-tabellen)
  ude — genereren er rettet og `tools/verify_font_incs.py` begraenner byte for byte.
* **Den farlige faldgrube**: 60 Hz-tabellen er IKKE i stigende raekkefoelge
  (2Ah -> **2Dh** -> 2Bh -> 2Ch -> 2Eh). Enhver vandring der antager `d[base+i*stride] == 0x20+i`
  stopper tavst efter 13 poster. Vand altid via kodebyteene og rapporter udeladelser.
* **Skriftsnittet er det danske nationaltegnspaesatte (ISO 646-DK)**, ikke "Standard ASCII":
  5Bh=Æ 5Ch=Ø 5Dh=Å 7Bh=æ 7Ch=ø 7Dh=å, verificado med laesbar ASCII-art. De gamle
  .inc-kommentarer paastod "Standard ASCII" og labellede 5Bh/7Bh som `\`.
* **To strengeformater, ikke een**: `diag_error_code_table` @2683h = `DB kode, DW ptr` hvor
  ptr peger paa en **Pascal-laengdebyte** (32/32 gyldige, slutter 26E6h);
  `diag_test_descriptor_table` @264Bh = 14 x `(DW ptr, DW len)` hvor ptr peger paa **foerste
  tegn**. Negative kontroller: `":Memory test :"` @21FBh og 21D2h-posten peges der ingen
  tabel fra.

Relateret: `reference_rc759_xios_re_2026-11-20`, `reference_rc759_nvram_map`,
`reference_rc7xx_mame_boot_disks` (rc759 = sw1400 Piccoline, ALDRIG Partner-disk),
`reference_rc759_i82730_display`, `reference_rc759_rom_variants_2026_11_30`,
`feedback_statistical_classifiers_and_vacuous_agreement`.
