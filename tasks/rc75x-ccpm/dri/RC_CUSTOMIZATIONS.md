# Regnecentralen (RC) tilpasninger i DRI CCP/M-86 v3.1 moduler

Dette dokument redegør for samtlige modifikationer foretaget af **Flemming Kraglund** (Regnecentralen / RC Computer) i de officielle Digital Research CCP/M-86 v3.1 kernekilder, samt den tekniske baggrund for valget af assemblere (`ASM86` vs. `RASM86`).

---

## 1. Hvad bruges `ASM86` til vs. `RASM86`?

Under opbygningen af CCP/M-86 v3.1 kernefilerne (`.CON`-modulerne) anvendes to forskellige assemblere fra Digital Research:

| Modul | Assembler | Linker/Konverter | Årsag |
| :--- | :--- | :--- | :--- |
| **`BDOS.CON`** | `RASM86` (v1.2) | `LINK86` | Relokerbart modul (`.OBJ`), bygget med data-segment offset: `LINK86 BDOS [DATA[ORIGIN[0]]]` |
| **`SUP.CON`** | `ASM86` (v1.1) | `GENCMD` | Absolut assembler; genererer Intel `.H86` hex-records direkte til `.CMD`/`.CON` |
| **`RTM.CON`** | `ASM86` (v1.1) | `GENCMD` | Absolut assembler (`.H86` -> `GENCMD`) |
| **`MEM.CON`** | `ASM86` (v1.1) | `GENCMD` | Absolut assembler (`.H86` -> `GENCMD`) |
| **`CIO.CON`** | `ASM86` (v1.1) | `GENCMD` | Absolut assembler (`.H86` -> `GENCMD`) |
| **`SYSDAT.CON`**| `ASM86` (v1.1) | `GENCMD` | Absolut assembler (`.H86` -> `GENCMD`) |

### Hvorfor kunne `RASM86` ikke bruges til de 5 andre moduler?
Digital Research designede oprindeligt modulerne `SUP`, `RTM`, `MEM`, `CIO` og `SYSDAT` til absolut assemblering med `ASM-86`:
1. **Komplekse `ORG`-udtryk**: Kilderne benytter udtryk som:
   ```asm
   org ((offset $)+1) AND 0fffeh
   ```
   `RASM86` (som er en relokerbar assembler) tillader ikke vilkårlige runtime/offset-evalueringer i `ORG` på relokerbare segmenter og fejler med syntaksfejl.
2. **Kerne-segmentstrukturen**: De 5 moduler indeholder krydsreferencer mellem `CSEG` og `DSEG` (bl.a. datatabellerne i `SYSDAT`), som forudsætter absolut addressering ved assembleringstidspunktet snarere end fiksering ved linktidspunktet via `.OBJ`-rekorder.
3. **DRI's oprindelige buildprocedure**: DRI distribuerede selv disse moduler som kildetekster beregnet til `ASM86` + `GENCMD 8080`, mens kun `BDOS` var opdelt til modulær linkning med `LINK86`.

---

## 2. Gennemgang af Regnecentralens modifikationer

Ud af alle 84 filer i kernekilderne er der kun foretaget ændringer i **7 filer**. Nedenfor er hver eneste ændring dokumenteret i detaljer.

---

### A. Serienummer og forfattersignatur

#### 1. `INIT.SUP` (Supervisor initialisering)
Flemming Kraglund erstattede DRI's standard dummyserie (`XXXX-0000-654321`) med RC's officielle OEM-serienummer og tilføjede sin personlige signatur i kernens copyright-streng:

* **Standard DRI CCP/M-86**:
  ```asm
  db 'COPYRIGHT (C) 1982,1983,1984 DIGITAL RESEARCH '
  db 'XXXX-0000-654321'
  ```
* **Regnecentralen (`INIT.SUP` linje 28)**:
  ```asm
  db 'COPYRIGHT (C) 1982,1983,1984 DIGITAL RESEARCH '
  db '1034-0261-007041 Modifyed by Flemming Kraglund Rc-Computer Denmark '
  ```

#### 2. Øvrige modulers serienummer-headers
DRI's kernelmoduler verificerer hinanden ved opstart via serienumre i funktionsinterfacene. Flemming Kraglund har indsat RC's OEM-serienummer `1034-0261-007041` i alle interface-definitioner:
* **`RTMIF.RTM`** (linje 28): `db '1034-0261-007041'` (i stedet for `XXXX-0000-654321`)
* **`MEMIF.MEM`** (linje 35): `db '1034-0261-007041'` (i stedet for `XXXX-0000-654321`)
* **`CIOIF.CIO`** (linje 37): `db '1034-0261-007041'` (i stedet for `XXXX-0000-654321`)
* **`BDOSIF.BDO`** (linje 31): `db '1034-0261-007041'` (i stedet for `XXXX-0000-654321`)

---

### B. Funktionalitetsændringer i `COMMAND.SUP` (CLI / Kommandofortolker)

Flemming Kraglund fandt flere uhensigtsmæssigheder i DRI's standard kommandofortolker og implementerede specifikke forbedringer:

#### 1. Password-omgåelse ved tom adgangskode (`COMMAND.SUP`)
Når en `.CMD`-fil eksekveres, undersøger standard DRI-koden ubetinget password-strukturen i FCB'en. Kraglund tilføjede en test, der springer password-validering over, hvis der ikke er angivet et password (`fcb_pwd` er tomt):
```asm
; Flemming Kraglund fix:
cmp byte ptr 1ah[si], 0
jz  cli_nopwd
; [DRI standard password håndtering fortsætter her hvis password er sat]
cli_nopwd:
```

#### 2. Udvidet fejlrapportering ved åbning af `.CMD`-filer (`cli_bo`)
I standard DRI CCP/M-86 resulterede enhver fejl ved åbning af et program i en generisk fejl (`e_bad_open`). Kraglund udvidede fejlrutinen til at læse BDOS' udvidede fejlkode (`BH`-registret) og mappe den til specifikke fejlbeskeder via en lookup-tabel:
```asm
cli_bo:
    ; Kraglund fejltabel der mapper BDOS status i BH til præcise fejlkoder:
    ; BH == 1 -> Fejl 0017h
    ; BH == 2 -> Fejl 0026h
    ; BH == 3 -> Fejl 0018h
    ; BH == 7 -> Fejl 001dh
    ; BH == 8 -> Fejl 0028h
    ; Dette gav RC Partner-brugeren præcis besked (f.eks. "File in use",
    ; "Password error", "Read only" i stedet for et intetsigende nedbrud).
```
Fordi denne ekstra tabel flyttede koden længere frem, overskred det betingede hop `jne cli_gopen` 128 bytes grænsen; Kraglund indskød derfor en trampoline-jump:
```asm
cli_go:
    jmps cli_gopen
```

#### 3. Beskyttelse mod Ctrl-C under fil-lukning (`flclse`)
Hvis en bruger trykkede Ctrl-C mens CLI'en lukkede en fil under programoprydning, kunne DRI's standardkerne afbryde lukningen midt i processen, hvilket efterlod åbne filer og låste ressourcer. Kraglund maskerede midlertidigt Ctrl-C flaget (`pf_ctlc`) under kaldet til `f_fclose`:
```asm
flclse:
    ; Maskér pf_ctlc i p_flag så filen med garanti lukkes rent:
    and byte ptr p_flag[si], not pf_ctlc
    call fo1                        ; Kald BDOS fclose
    ; Gendan derefter eventuelt afbrudsflag
```

---

### C. Build- og assembler-tilpasninger

#### 1. `EQU.BDO` (BDOS Record Locking Equate)
I DRI's officielle kilde distribution for CCP/M-86 v3.1 manglede definitionen af `u_nameitem` i `EQU.BDO`, selvom DRI's egen "3.1M" record locking patch i `FILE3.BDO` refererede den. Kraglund tilføjede den manglende ækvivalens:
```asm
u_nameitem equ es:word ptr .0054h
```

#### 2. `PARSE.SUP` (Instruktionsenkodning)
Ved linje 122 ville `ASM86` som udgangspunkt generere en 5-byte instruktion for `cmp cs:[di], al` (`2E 38 85 00 00` med 16-bit displacement). For at tvinge assembleren til den kompakte 3-byte form, indlejrede Kraglund de rå bytes:
```asm
db 02eh, 038h, 005h
```

#### 3. `SUP.A86` (Patch-tabel udeladelse)
I kilden `SUP.A86` var linjen:
```asm
; include patch.cod
```
udkommenteret, fordi distributionsversionen af `SUP.CON` var bygget uden DRI's 128-byte NOP-patchtabel for at holde supervisor-størrelsen præcis på 5.632 bytes (0x0156 paragraffer).

---

## Opsummering
Regnecentralens tilpasninger af DRI-kernen er kendetegnet ved:
1. **Høj håndværksmæssig præcision**: Kraglund har ikke blot ændret strenge, men rettet reelle race-conditions og ressource-læk i CLI'en (Ctrl-C under fil-lukning).
2. **Bedre brugeroplevelse**: Differentierede fejlkoder ved fejlslagne programstarter.
3. **100% binær ækvivalens**: Ved at fastholde disse tilpasninger genererer det samlede build i dag et komplet `CCPM1.SYS`, der er **100% byte-for-byte identisk** med de originale distributionsdisketter fra Regnecentralen.
