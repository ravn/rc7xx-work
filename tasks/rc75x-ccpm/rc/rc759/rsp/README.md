# RC759 Resident System Processes (RSP) — Kildetekster og Byggearkitektur

Dette katalog indeholder kildeteksterne til de 7 Resident System Processes (RSP), som indgår i Concurrent CP/M-86 v3.1 for Regnecentralen RC759 Piccoline.

---

## 1. Moduloversigt

| RSP Modul | Primær Kilde | Sprog | Størrelse | Funktion |
|---|---|---|---|---|
| **CLOCK** | `clock/CLOCK.A86` | ASM-86 | 640 bytes | Realtidsur og timer-process (100 Hz / system tick) |
| **SCROLL** | `scroll/SCROLL.A86` | ASM-86 | 640 bytes | Skærm-scrolling og viewport-håndtering |
| **VOUT** | `vout/VOUT.PLM` (`VOUT.A86`) | Intel PL/M-86 | 2.944 bytes | Skærm-output driver og virtual console buffer |
| **PIN** | `pin/PIN.PLM` (`PIN.A86`) | Intel PL/M-86 | 3.328 bytes | Tastatur-input driver og input bufferstyring |
| **TMP759** | `tmp759/TMP759.A86` | ASM-86 | 7.168 bytes | Terminal Message Process (kommandolinjeparser) |
| **NETDRV** | `netdrv/NETDRV.A86` | ASM-86 | 17.664 bytes | RC-Net netværksdriver (standard buffer) |
| **NETDRVB** | `netdrv/NETDRVB.A86` | ASM-86 | 22.784 bytes | RC-Net netværksdriver (udvidet buffer) |

---

## 2. Historisk baggrund og PL/M-86 compiler-værktøjskæde

### Oprindelig byggekæde hos Digital Research (1983)
Digital Research udviklede de centrale RSP-processer (`VOUT` og `PIN`) i programmeringssproget **Intel PL/M-86**. 
Som dokumenteret i de originale listfiler (`scratch/ccpm86-src/vout/vout.lst`):
```text
VAX/VMS PL/M-86 V1.0 COMPILATION OF MODULE VOUT
COMPILER INVOKED BY:  PLM86 VOUT.PLM OPTIMIZE(3) DEBUG XREF
```
DRI kørte en **krydskompiler på DEC VAX/VMS** (og Intel MDS Series III under ISIS-II).

### Hvorfor findes `PLM86.CMD` ikke til CP/M-86?
* **Intel ejerskab:** PL/M-86 var Intels proprietære systemprogrammeringssprog til MCS-86-arkitekturen. Intel udgav aldrig deres compiler til Digital Researchs CP/M-86 styresystem.
* **DRI sprogudvalg:** Digital Research tilbød sine egne sprog til CP/M-86: **PL/I-86** (`PLI.CMD`), **Pascal/MT+86**, **CBASIC-86** og **DRI C**, men aldrig PL/M-86.
* **Historiske platforme:** PL/M-86 fandtes udelukkende til:
  1. **ISIS-II / iMDX** på Intels Intellec-udviklingssystemer.
  2. **VAX/VMS** og **PDP-11 / RSX-11** (krydskompilere).
  3. **MS-DOS / PC-DOS** (senere udgaver v2.7 i 1984 og v3.30 i 1987, eksekverbare med Intels DOS-extender som standard `.EXE`).

---

## 3. Nutidig PL/M-86 kompilering under `emu2`

I dette projekt afvikles den officielle Intel PL/M-86 compiler v3.30 (`cpm86-crossdev/share/intel/plm86.exe`) direkte via emulatoren `emu2`:
```bash
export EMU2_APPEND="D:\\"
export EMU2_DRIVE_D="/sti/til/cpm86-crossdev/share/intel"
export EMU2_PROGNAME="D:\\plm86.exe"

emu2 "$EMU2_DRIVE_D/plm86.exe" VOUT.PLM "OPTIMIZE(3)" -- PATH="D:\\" LIB="D:\\"
```
`emu2` emulerer både CP/M-86 BDOS og MS-DOS INT 21h, hvilket gør det muligt at køre både DRIs CP/M-86 værktøjer (`RASM-86`, `LINK-86`) og Intels DOS værktøjer (`PLM86.EXE`) i samme afviklingsmiljø på macOS og Linux uden behov for Docker eller DOSBox.

### Årsag til de 7 bytes forskel (v1.0 vs. v3.30)
Når `VOUT.PLM` kompileres med Intel PL/M-86 v3.30 med `OPTIMIZE(3)`, fylder kodesegmentet **1.703 bytes** (`06A7H`), mens DRIs originale binære fil fra april 1983 fylder **1.710 bytes** (`06AEH`) — en forskel på præcis **7 bytes**:
* **PL/M-86 v1.0 (1983):** Kodegeneratoren udstedte altid instruktionen `mov ax, 0` (`B8 00 00` – 3 bytes).
* **PL/M-86 v2.7 / v3.30 (1984-1987):** Intel indførte en peephole-optimering i `OPTIMIZE(2)` og `OPTIMIZE(3)`, som automatisk erstatter konstant nulstilling med `xor ax, ax` (`31 C0` – 2 bytes).
* I `VOUT.PLM` findes der præcis 7 steder, hvor denne optimering slår igennem (f.eks. ved funktioners returværdier og parametre til systemkald). Hver forekomst sparer 1 byte: 7 × 1 byte = 7 bytes.
* Intel PL/M-86 understøtter ingen `NOPEEPHOLE`-switch eller finkornet styring af individuelle optimeringsregler (`OPTIMIZE(0)` til `(3)` er grove niveauer, hvor lavere niveauer deaktiverer alle globale optimeringer og forøger koden med hundreder af bytes).

---

## 4. Regnecentralens specifikke modifikationer i PL/M-kilden

Gennem analyse af de disassemblerede koder mod Digital Researchs standard CCP/M-86 kilder er Regnecentralens hardwaretilpasninger for RC759 identificeret:

### 1. `VOUT.PLM` (Skærm-output)
Kildeteksten har præcis **én linjes forskel** fra DRIs originale kilde:
```diff
- call pxios1(mx$upstatus, 0, 0);
+ call pxios1(mx$upstatus, 0, ccb.pc);
```
Denne ændring overfører den fysiske konsolidentifikator (`ccb.pc`) til XIOS ved opdatering af skærmstatus, så RC759 CRTC 82730 controlleren ved, hvilken skærmbuffervinkel der opdateres.

### 2. `PIN.PLM` (Tastatur-input)
Regnecentralen indførte tre specifikke ændringer i tastaturlæsningen for at håndtere RC759 skærmkonsol-mode:
1. Variabeltilføjelse: `cnmode word` tilføjet til procesvariablerne.
2. Ny hjælpeprocedure:
   ```plm
   get$cons$mode: procedure;
       cnmode = pxios3(30, 100h, ccb.vc);
   end get$cons$mode;
   ```
   (Kalder XIOS funktion 30 for at hente konsolstatus).
3. Konsolmode-tjek i `switch`-proceduren:
   ```plm
   call get$cons$mode;
   if low(cnmode) > 0fh then return;
   ```

---

## 5. Dual-source strategi og fremtidige builds

For at forene kravet om regressionskontrol med fremtidig videreudvikling er kilderne opdelt således:

1. **Deterministic Byte-Match Oracle (`.A86`):**
   * `VOUT.A86` og `PIN.A86` bevares i git og anvendes af `build_all.sh`.
   * De samles via `RASM-86 v1.2` og `LINK-86 v1.4`, hvilket garanterer **100% byte-for-byte identitet (0 diffs)** mod de originale RC759 distributionsdisketter fra 1983 samt det samlede `CCPM1.SYS`.
2. **Kanonisk Højniveau-kilde (`.PLM`):**
   * `VOUT.PLM` og `PIN.PLM` (og tilhørende `.lit`-filer i `include/`) udgør de kanoniske højniveau-kildetekster.
   * Begge filer kompilerer fejlfrit med 0 fejl under `emu2` med Intel PL/M-86 v3.30.
3. **Fremtidige builds:**
   * **Til fremtidige builds, når vi ændrer på kildeteksten (f.eks. ved portering til RC750 Partner eller udvidelse af driverfunktionalitet), er 100% byte-match mod 1983-orakelet ikke længere krævet.**
   * På dette tidspunkt kan byggekæden skifte til direkte kompilering af `.PLM`-filerne via `plm86.exe`.
