# RC759 Resident System Processes (RSP) — Kildetekster og Byggearkitektur

Dette katalog indeholder kildeteksterne til de 7 Resident System Processes (RSP), som indgår i Concurrent CP/M-86 v3.1 for Regnecentralen RC759 Piccoline.

---

## 1. Moduloversigt

| RSP Modul | Primær Kilde | Sprog | Størrelse | Funktion |
|---|---|---|---|---|
| **CLOCK** | `clock/clock.asm` | UASM (MASM-syntaks) | 640 bytes | Realtidsur og timer-process (100 Hz / system tick) |
| **SCROLL** | `scroll/scroll.asm` | UASM (MASM-syntaks) | 640 bytes | Skærm-scrolling og viewport-håndtering |
| **VOUT** | `vout/VOUT.PLM` (`vout.asm`) | Intel PL/M-86 / UASM | 2.944 bytes | Skærm-output driver og virtual console buffer |
| **PIN** | `pin/PIN.PLM` (`pin.asm`) | Intel PL/M-86 / UASM | 3.328 bytes | Tastatur-input driver og input bufferstyring |
| **TMP759** | `tmp759/tmp759.asm` | UASM (MASM-syntaks) | 7.168 bytes | Terminal Message Process (kommandolinjeparser) |
| **NETDRV** | `netdrv/netdrv.asm` (`-DNETDRV_REV=1`) | UASM (MASM-syntaks) | 17.664 bytes | RC-Net netværksdriver (standard buffer) |
| **NETDRVB** | `netdrv/netdrv.asm` (`-DNETDRV_REV=2`) | UASM (MASM-syntaks) | 22.784 bytes | RC-Net netværksdriver (udvidet buffer) |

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

### Findes der en `PLM86.CMD` til CP/M-86?
* **Ikke fundet i arkiverne:** Der er ikke fundet nogen eksekverbar `PLM86.CMD` i de bevarede CP/M-86- eller retro-arkiver (`cpm.z80.de`, Bitsavers, RetroArchive).
* **Ikke officielt understøttet af Intel:** Intel førte ikke CP/M-86 som officielt værtsmiljø i deres produktmanualer for PL/M-86 (de officielle værter var ISIS-II, iMDX/iRMX, VAX/VMS, PDP-11 og senere MS-DOS).
* **DRI udbød andre sprog:** Digital Research tilbød sine egne sprog til CP/M-86: **PL/I-86** (`PLI.CMD`), **Pascal/MT+86**, **CBASIC-86** og **DRI C**, men ikke PL/M-86. DRI benyttede selv Intels VAX/VMS-krydskompiler internt.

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

1. **Deterministic Byte-Match Oracle (UASM `.asm`):**
   * De 6 UASM-kilder (`clock.asm`, `scroll.asm`, `vout.asm`, `pin.asm`, `tmp759.asm`, samt fælles `netdrv.asm` med `-DNETDRV_REV=1|2`) bevares i git og anvendes af `build_all.sh` og `build_and_verify_rsp.sh`.
   * De samles med native `UASM` (`-q -nomlib -omf`) og linkes via `LINK-86 v1.4` (`[DATA[ORIGIN[0]]]`), hvilket garanterer **100% byte-for-byte identitet (0 diffs)** mod de originale RC759 distributionsdisketter fra 1983.
2. **Kanonisk Højniveau-kilde (`.PLM`):**
   * `VOUT.PLM` og `PIN.PLM` (og tilhørende `.lit`-filer i `include/`) udgør de kanoniske højniveau-kildetekster.
   * Begge filer kompilerer fejlfrit med 0 fejl under `emu2` med Intel PL/M-86 v3.30.
3. **Fremtidige builds:**
   * **Til fremtidige builds, når vi ændrer på kildeteksten (f.eks. ved portering til RC750 Partner eller udvidelse af driverfunktionalitet), er 100% byte-match mod 1983-orakelet ikke længere krævet.**
   * På dette tidspunkt kan byggekæden skifte til direkte kompilering af `.PLM`-filerne via `plm86.exe`.
