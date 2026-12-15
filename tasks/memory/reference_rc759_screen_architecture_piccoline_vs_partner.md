---
name: reference_rc759_screen_architecture_piccoline_vs_partner
description: RC759 Piccoline vs. RC750 Partner skærmarkitektur, hukommelsesreservation og interrupthåndtering i XIOS
metadata:
  type: reference
---

# Skærmarkitektur & Forskelle: RC759 Piccoline vs. RC750 Partner

Kilder:
- **Kildekodegennemgang af unified XIOS** i [tasks/rc759-xios/mod4_xios.asm](file:///Users/ravn/z80/tasks/rc759-xios/mod4_xios.asm).
- **RC759 Piccoline Programmer's Guide v2**, kapitel 4 (*The Screen*, side 29–48).
- **RC750 Partner Hardware Manual**.
- Detaljeret arkitektur- og designanalyse: [tasks/rc759-xios/screen_architecture_piccoline_vs_partner.md](file:///Users/ravn/z80/tasks/rc759-xios/screen_architecture_piccoline_vs_partner.md).

---

## 1. Dynamisk Maskin-ID Detektion

Regnecentralen vedligeholdt ét samlet XIOS-*kildesæt*, kompileret pr. maskine (se §Binær-verifikation). XIOS forgrener sig dynamisk baseret på **Auto-Configuration Map**:
- Placeret af boot-ROM ved `0000:0050h` (kopieres til `SYSDAT:4225h` / `xios_autoconfig_table` under boot).
- **Byte offset 0x17 (`AUTOCONF.sys_type`)**:
  - `0x50` = `AUTOCONF_SYS_RC759` (xios.inc:161, kommentar "RC759 Piccoline"): **RC759 Piccoline**. Bit 5 (`0x20`, `AUTOCONF_SYS_VARIANT`) er et variant-flag, der nulstilles (`and 0xDF`) før sammenligning.
  - Enhver anden værdi: ikke-RC759 (herunder RC750 Partner; Partners konkrete `sys_type`-værdi er **ikke verificeret**).

**Korrection (2026-12-16, gate-verifikation):** dette nodes oprindelige læsning "`'P'` (`0x50`) = RC750 Partner" var **vendt**. `0x50` er `AUTOCONF_SYS_RC759` = Piccoline — `0x50` falder bare tilfældigvis sammen med ASCII 'P'. Vores kilde (`init.asm:469-473` og `507-511`) gater 24 KB-reservationen på `sys_type == AUTOCONF_SYS_RC759`, dvs. **Piccoline**. Læren: opslå konstantens definition, læs ikke mening i en rå byte.

---

## 2. To Fundamentale Arkitekturforskelle

### Forskel 1: Skærmbilled hukommelse og 24 KB-reservation
* **RC759 Piccoline (24 KB reservation i system-RAM, gatel af RC759)**:
  - XIOS reserverer 24 KB i system-RAM via `[cs:0x593d] = 0x18` paragraffer, **gatel af `sys_type == 0x50` (RC759)**; fratrækkes total-RAM-KB ved hukommelsespulje-beregning (`init.asm:610-615`, `xios_mx_low_mem_reserve`).
  - Benytter en avanceret **Intel 82730 tekstprocessor** og 32 KB dedikeret, dual-ported CRT-RAM placeret uden for system-RAM (i I/O-adresserummet `0xD0000`–`0xD7FFF`).
  - **Formålet med 24 KB-reservationen er ikke verificeret.** Da Piccoline har dedikeret CRT-RAM, er den *ikke* indlysende en skærmbuffer. Kandidater (ubekræftet): xios_mx RTM-subsystem-buffere, 82730 DMA-descriptorer.
* **RC750 Partner**:
  - Partner-XIOS.CON indeholder **ikke** 24 KB-reservationen (write-instruktionen `mov word [0x593d],0x18` mangler i Partner-bytene). Hvordan Partner fratrækker hukommelse — om hele taget — er **ikke verificeret**.
  - Den oprindelige påstand "Partner 24 KB frame-buffer-reservation" var **vendt** (se §Binær-verifikation pkt. 2 + korrektionen i §1). Partner-hardwaren (6845 CRTC mv.) er ikke genbesøgt i denne correction.

### Forskel 2: Interrupthåndtering & ROM Debugger
* **RC750 Partner**:
  - Maskinen leveredes med en indbygget ROM-monitor/debugger til service og udvikling.
  - XIOS bevarer og genopretter eksisterende vektorindhold for **INT 1** (Single Step), **INT 3** (Breakpoint) og **INT 0xE1** via en backup-tabel ved `0x5087`–`0x5093`, så ROM-debuggermiljøet ikke ødelægges.
* **RC759 Piccoline**:
  - Skolemaskine uden hardware ROM-debugger.
  - XIOS overskriver og installerer sin egen interne breakpoint-handler ved `CS:0x471E`.

---

## 3. Rullemekanisme (Soft Scroll vs. Line Scroll)

* **Flag**: `[bx + 0x71]` i konsollens CCB samt global standard `[cs:0x2c08]`.
  - `0` = Hård rulning (Line/Jump Scroll): Opdaterer 82730 displayliste direkte.
  - `1` = Blød rulning (Soft Scroll): Vækker `SCROLL.RSP` via RTM Flag 4. `SCROLL.RSP` driver 1-scanline forskydning via `INT 28H, AL=2` synkroniseret med VSYNC (Flag 9/10).
* **Initialisering**: Hentes fra NVRAM byte 18 (`0x12`), 4 MSB (`0x10` = soft scroll, `0x00` = line scroll).
* **Runtime kontrol via Escape-sekvenser**:
  - `ESC <244>` (`0x1B, 0xF4`): Aktiverer Soft Scroll.
  - `ESC <245>` (`0x1B, 0xF5`): Aktiverer Line Scroll.

---

## 4. Tekstattributter, Tegnbanker og Statuslinje (VMENU.CMD)

### Displayord og attributter
På Piccoline repræsenteres hver tegnposition i VRAM af et 16-bit displayord:
* **Nedre byte (bit 0–7)**: ASCII / tegnkode (0–255).
* **Øvre byte (bit 8–15)**: Attributter og tegnbank:
  * **Bit 8 (`0x0100`)**: Tegnbank 1 (tegn 256–511) og/eller understregning (underline).
  * **Bit 8, 10, 14**: Høj intensitet (fremhævet ravgul tekst / highlight).
  * **Bit 9, 11, etc.**: Formatering, bl.a. inverteret visning (reverse video) via paletteregistre.

### VMENU.CMD statuslinje og MAME-faldgrube
I Concurrent CP/M-86 på RC759 skriver menusystemet `VMENU.CMD` direkte til displaybufferen for status-/menulinjen i bunden af skærmen:
* **Uvalgte menupunkter**: Skrives med displayord `0x0800 | char` (normal intensitet, bank 0).
* **Aktivt/valgt menupunkt**: Skrives med displayord `0x0900 | char` (bit 8 sat $\rightarrow$ bank 1 / fremhævet).

**Opdagelse og rettelse i MAME (`src/mame/regnecentralen/rc75x.cpp`)**:
1. Piccoline boot-ROM indlæser kun tegn 0–255 i VRAM ved boot; tegnbank 1 (256–511) efterlades uinitialiseret som lutter nuller (`0x00`).
2. MAMEs tidligere gengivelse af tekstlinjer havde et guard-check:
   ```cpp
   if ((gfx & 0xff) == 0 && !cursor_here) continue;
   ```
   Da bank 1 var tom, blev `gfx == 0`, hvilket fik MAME til at springe tegnet over. Det aktive valg i `VMENU.CMD` blev derfor usynligt!
3. Samtidig hardkodede MAME al tekst til standard ravgul og ignorerede alle attributter.
4. **Løsning**:
   - Falder tilbage til tegnbank 0 (`ch & 0xff`), hvis det opslåede tegn i bank 1 er tomt (`(gfx & 0xff) == 0`).
   - Tegner understregning på scanline 9 (`lc == 9`), når bit 8 er sat.
   - Forøger lysstyrken (lysende ravgul `rgb_t(0xff, 0xe0, 0x60)`) ved bit 8, 10 eller 14.
   - Håndterer invers video via `m_palette` forgrund/baggrund.

## Binær-verifikation 2026-12-15 (to rettelser til ovenstående)

Efter @ravn's spørgsmål om én fælles kilde for Partner+Piccoline XIOS blev
dette-node tjekket mod alle 15 distribuerede binærer (se
`reference_rc759_xios_version_audit_2026-12-15.md` §Partner + plan §3):

1. **"Ét samlet XIOS-binær" gælder kun på kildenniveau.** De distribuerede
   filer er maskinspecifikke: ingen binær indeholder begge maskinnavne;
   Partner-discs bærer "Kan ikke køre på PICCOLINE". Ét fælles
   *kildesæt* kompileret pr. maskine er derimod veldokumenteret (probe/
   IVT-backup-skelet `cmp byte [bx+0x17],0x50` strukturelt byte-identisk i
   alle 15 binærer, kun adresse-operander differer; identisk meddelelses-
   katalog med samme korruptioner).
2. **`0x593d = 0x18`-tilskrivningen "Partner frame-buffer-reservation" er
   ikke bakket op af binærerne**: `mov word [0x593d],0x18` (alle encodings
   søgt) findes KUN i Piccoline v2.3 XIOS1 + v2.3 ccpm.sys — ikke i nogen
   Partner-binær. **AFKLARET 2026-12-16:** gate-verifikationen (`cmp byte
   [bx+0x17],0x50` -> `mov word [cs:0x593d],0x18` i mod4 0BFD2-0BFD8, spejlet
   i `init.asm:507-511`) viser at `0x50` = `AUTOCONF_SYS_RC759` =
   **Piccoline** — ikke 'P'=Partner. Reservationen er Piccoline-specifik;
   byte-scan-asymmetrien forklares deraf. Formålet for reservationen
   forbliver *[uverified]* (se §2 Forskel 1).

Verificeret og consistent med node-toppen: IVT-save-listen (INT 1, INT 3,
INT 0xE1) matcher `mov cx,3`-backup-loopet i alle binærer; de to platforms
hardware-skille (82730 vs 6845/frame-buffer) ses som maskinkonditionerede
sektioner i den fælles kilde.
