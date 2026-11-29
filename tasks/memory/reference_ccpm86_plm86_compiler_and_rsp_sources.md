---
name: reference_ccpm86_plm86_compiler_and_rsp_sources
description: Intel PL/M-86 compiler-værktøjskæde, peephole-optimeringer, VOUT/PIN rekonstruktion og dual-source strategi
metadata:
  type: reference
---

# Intel PL/M-86 Compiler & RSP Kildetekster i Concurrent CP/M-86

Dette dokument beskriver den historiske og nutidige compiler-arkitektur for de Resident System Processes (RSP), som Digital Research og Regnecentralen udviklede i Intel PL/M-86 til Concurrent CP/M-86 v3.1 på RC759 Piccoline (og forberedt til RC750 Partner).

---

## 1. Historisk kontekst & Værktøjskæde (Digital Research 1983)

Digital Research (DRI) udviklede de centrale operativsystemprocesser `VOUT.RSP` (skærm-output) og `PIN.RSP` (tastatur-input) i programmeringssproget **Intel PL/M-86**.

Som bekræftet i de originale DRI-listfiler (`scratch/ccpm86-src/vout/vout.lst`):
```text
VAX/VMS PL/M-86 V1.0 COMPILATION OF MODULE VOUT
OBJECT MODULE PLACED IN VOUT.OBJ
COMPILER INVOKED BY:  PLM86 VOUT.PLM OPTIMIZE(3) DEBUG XREF
```

### Byggeforløb på VAX/VMS
DRI benyttede en krydskompiler på en DEC VAX minicomputer under VMS:
1. `asm86 rvout.a86` (samler RSP-header og UDA-stub)
2. `plm86 vout.plm optimize(3) debug 'p1' 'p2' 'p3'` (kompilerer PL/M-højniveaukoden)
3. `link86 rvout.obj, pxios.obj, vout.obj to vout.lnk`
4. `loc86 vout.lnk od(sm(code,dats,data,const,stack)) ad(sm(code(0))) ss(stack(0))`
5. `h86 vout.dat` (genererer hex-fil, som derefter konverteredes med `gencmd vout data[bxxx]` på en mikromaskine).

### Hvorfor findes `PLM86.CMD` ikke til CP/M-86?
* **Intel ejerskab:** PL/M-86 var Intels proprietære sprog til MCS-86 systemudvikling. Intel udgav aldrig deres compiler til konkurrenten Digital Researchs CP/M-86.
* **DRI udbød andre sprog:** DRI solgte **PL/I-86** (`PLI.CMD`), **Pascal/MT+86**, **CBASIC-86** og **DRI C**, men aldrig PL/M-86.
* **Historiske værtsplatforme for PL/M-86:**
  1. **ISIS-II / iMDX** på Intels Intellec MDS-800 og Series II/III.
  2. **VAX/VMS** og **PDP-11 / RSX-11** (krydskompilere licenseret af virksomheder som DRI).
  3. **MS-DOS / PC-DOS** (senere udgaver v2.7 i 1984 og v3.30 i 1987, eksekverbare via Intels DOS-extender som standard `.EXE`).

---

## 2. Nutidig Afvikling under `emu2`

I vores krydsudviklingsmiljø anvendes den officielle Intel PL/M-86 v3.30 (`cpm86-crossdev/share/intel/plm86.exe`), som er en MS-DOS binary (`MZ`-header, INT 21h systemkald).

Den afvikles transparent via emulatoren `emu2`:
```bash
export EMU2_APPEND="D:\\"
export EMU2_DRIVE_D="/sti/til/cpm86-crossdev/share/intel"
export EMU2_PROGNAME="D:\\plm86.exe"

emu2 "$EMU2_DRIVE_D/plm86.exe" VOUT.PLM "OPTIMIZE(3)" -- PATH="D:\\" LIB="D:\\"
```
`emu2` emulerer både CP/M-86 BDOS og MS-DOS INT 21h, hvilket gør det muligt at køre både DRIs CP/M-86 værktøjer (`RASM-86`, `LINK-86`) og Intels DOS værktøjer (`PLM86.EXE`) på macOS og Linux uden ekstern emulation (Docker/DOSBox).

---

## 3. Årsag til de 7 Bytes Forskel (Peephole-optimering)

Når `VOUT.PLM` kompileres med Intel PL/M-86 v3.30 under `OPTIMIZE(3)`, fylder kodesegmentet **1.703 bytes** (`06A7H`), mens DRIs originale binære fil fra april 1983 fylder **1.710 bytes** (`06AEH`) — en forskel på præcis **7 bytes**:
* **PL/M-86 v1.0 (1983):** Kodegeneratoren udstedte altid `mov ax, 0` (`B8 00 00` – 3 bytes).
* **PL/M-86 v2.7 / v3.30 (1984–1987):** Intel indførte en peephole-optimering i `OPTIMIZE(2)` og `OPTIMIZE(3)`, som automatisk erstatter konstant nulstilling med `xor ax, ax` (`31 C0` – 2 bytes).
* I `VOUT.PLM` forekommer denne situation præcis 7 steder (returværdier fra funktioner og nul-parametre til systemkald). Hver forekomst sparer 1 byte: 7 × 1 byte = 7 bytes.
* **Ingen granular kontrol:** Intel PL/M-86 tilbyder intet `NOPEEPHOLE`-flag eller finkornet styring af individuelle optimeringsregler. `OPTIMIZE(0..3)` er grove niveauer; lavere niveauer deaktiverer alle globale optimeringer og forøger koden med flere hundrede bytes (`OPTIMIZE(0)` giver 2.062 bytes, `OPTIMIZE(1)` giver 1.958 bytes).

---

## 4. Regnecentralens Tilpasninger i PL/M-kilden

Gennem analyse af de disassemblerede RC759-binærer mod Digital Researchs referencekilder er Regnecentralens hardwaretilpasninger identificeret:

### 1. `VOUT.PLM` (Skærm-output)
Præcis **én linjes forskel** fra DRIs standard:
```diff
- call pxios1(mx$upstatus, 0, 0);
+ call pxios1(mx$upstatus, 0, ccb.pc);
```
Denne ændring overfører den fysiske konsolidentifikator (`ccb.pc`) til XIOS ved opdatering af skærmstatus, så RC759 CRTC 82730 controlleren ved, hvilken skærmbuffervinkel der opdateres.

### 2. `PIN.PLM` (Tastatur-input)
Regnecentralen indførte tre specifikke ændringer i tastaturlæsningen for at håndtere RC759 skærmkonsol-mode:
1. Variabel: `cnmode word` tilføjet til procesvariablerne.
2. Hjælpeprocedure:
   ```plm
   get$cons$mode: procedure;
       cnmode = pxios3(30, 100h, ccb.vc);
   end get$cons$mode;
   ```
   (Kalder XIOS funktion 30 for at hente konsolstatus).
3. Validering i `switch`-proceduren:
   ```plm
   call get$cons$mode;
   if low(cnmode) > 0fh then return;
   ```

---

## 5. Dual-source Strategi & Fremtidige Builds

1. **Regressions-orakel (`.A86`):**
   * `VOUT.A86` og `PIN.A86` bevares i git og anvendes af `build_all.sh`.
   * De samles via `RASM-86 v1.2` og `LINK-86 v1.4`, hvilket sikrer **100% byte-for-byte identitet (0 diffs)** mod de originale distributionsdisketter fra 1983 og det samlede `CCPM1.SYS`.
2. **Kanoniske kildetekster (`.PLM`):**
   * `VOUT.PLM` og `PIN.PLM` (samt de 10 `.lit`-definitionsfiler i `include/`) udgør de kanoniske højniveau-kildetekster.
   * Begge filer kompilerer fejlfrit under `emu2` med Intel PL/M-86 v3.30.
3. **Fremtidige builds:**
   * **Til fremtidige builds, når vi ændrer på kildeteksten (f.eks. ved portering til RC750 Partner eller udvidelse af driverfunktionalitet), er 100% byte-match mod 1983-orakelet ikke længere krævet.**
   * På dette tidspunkt kan byggekæden skifte til direkte kompilering af `.PLM`-filerne via `plm86.exe`.
