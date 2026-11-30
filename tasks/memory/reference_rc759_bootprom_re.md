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
| `rc759_bootloader_v2.1.asm` | 10.101 linjer, fuldt symbolsk (1.396 hop/kald, 4 vektortabeller, 28 IVT-vektorer) |
| `font_50hz_dk710.inc`, `font_60hz_dk914.inc` | Genudledte fonte (3.371 / 3.805 linjer) |
| `tools/disassemble_bootrom.py` | 1.717 linjer generator — SKAL køres fra workspace-rod (relative stier) |
| `tools/patch_fast_bootprom.py` | Producerer `mame/roms/rc759/rc759-fast.rom` (4 patches) |

## Verificerede hashes (2026-11-30)

```
mame/roms/rc759/rc759-1-2.1.rom  32768 B  crc32 3a777d56  sha1 a8592d61d5e1f92651a6f5e41c4ba14c9b6cc39b
mame/roms/rc759/rc759-fast.rom    (genereret) crc32 c9c43212 sha1 383c2aa25504d8fb36f40554f608c5216b1dbb8d
```
crc32/sha1 på den oprindelige ROM matcher både reference-dokumentet OG
`mame/src/mame/regnecentralen/rc759.cpp:500` (`ROMX_LOAD ... CRC(3a777d56)`).
EPROM-modstykker: ROA955 (low) + ROA956 (high), 2x 27128, interlevet.

## Reproducerbarhed (equivalence-oracle, IKKE korrekthed)

```bash
cd /Users/ravn/z80
python3 tasks/rc759-bootprom/tools/disassemble_bootrom.py   # skriver asm + 2 .inc IN PLACE
git status --short tasks/rc759-bootprom/                    # tomt == asm er i sync med ROM+generator
```
Kørt 2026-11-30: byte-identisk, ingen diff. Det beviser kun at den commitede asm
følger generatoren og ROM-filen — ikke at disassemblyen er semantisk korrekt.

Fast-boot-patch verificeret: præcis 8 bytes ændrer sig, ved de 4 dokumenterede
offsets `3D39h`, `3D88h..3D8Bh`, `406Ch..406Dh`, `44F8h`.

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
2. Fast-boot-DRAM-veje: verifikationskrav = `feedback_screenshot_to_verify` +
   rc759 boot er LANGSUM (`reference_rc759_mame_c_verification`: `-seconds_to_run 400`,
   læs SEN snapshot).
3. Ingen åbne issues i ravn/rc7xx-work dækker boot-PROM (åbne er #20-#24 RC759
   XIOS/RSP/NETDRV + older CP/M-86 toolchain-sager).

Relateret: `reference_rc759_xios_re_2026-11-20`, `reference_rc759_nvram_map`,
`reference_rc7xx_mame_boot_disks` (rc759 = sw1400 Piccoline, ALDRIG Partner-disk),
`reference_rc759_i82730_display`.
