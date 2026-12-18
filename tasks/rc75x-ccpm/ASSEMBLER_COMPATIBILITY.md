# Assembler-kompatibilitet og Encoding-forskelle: RASM-86 vs. NASM / MASM / GAS

Dette dokument redegør for de tekniske og historiske forskelle mellem Digital Researchs **RASM-86** assembler (brugt af Flemming Kraglund ved Regnecentralen til udvikling af Piccoline CCP/M-86 og XIOS) og moderne assemblere som **NASM**, **GAS**, **FASM** og **MASM**.

---

## 1. Baggrund: Direction-bitten ($d$-bit) i Intel 8086

I Intel 8086-arkitekturens maskinkode har to-registers instruktioner (ALU-operationer og dataoverførsler) en **Direction-bit ($d$-bit)** i første opcode-byte:

$$\text{Opcode-format: } [\text{6 bit opcode}] \cdot [\mathbf{d}] \cdot [\mathbf{w}]$$

Hvor:
* $\mathbf{w}$ (Word-bit): $0 = 8\text{-bit}$, $1 = 16\text{-bit}$.
* $\mathbf{d}$ (Direction-bit):
  * $\mathbf{d = 0}$: `REG`-feltet i ModR/M er **source**, og `R/M`-feltet er **destination** (flow: `REG` $\rightarrow$ `R/M`).
  * $\mathbf{d = 1}$: `REG`-feltet i ModR/M er **destination**, og `R/M`-feltet er **source** (flow: `R/M` $\rightarrow$ `REG`).

### To ækvivalente repræsentationer af samme instruktion
Når begge operander er registre (fx `XOR CX, CX` eller `MOV AX, BX`), kan CPU'en udføre instruktionen via to forskellige gyldige binære encodings:

1. **Via $d = 0$** (source i `REG`, destination i `R/M`):
   * `xor cx, cx`: Opcode `0x31` (binært `001100 0 1`), ModR/M `0xC9` (`11 001 001` $\rightarrow$ reg=CX, r/m=CX)
   * Resultat: **`31 C9`**
2. **Via $d = 1$** (destination i `REG`, source i `R/M`):
   * `xor cx, cx`: Opcode `0x33` (binært `001100 1 1`), ModR/M `0xC9` (`11 001 001` $\rightarrow$ reg=CX, r/m=CX)
   * Resultat: **`33 C9`**

Begge instruktioner udfører nøjagtig samme logiske operation på 8086 CPU'en og tager nøjagtig samme antal clock-cykler (3 cykler for register-til-register ALU).

---

## 2. Assemblernes Konventioner og Historie

Forskellen i den genererede maskinkode skyldes assemblernes interne valg:

| Assembler | Standard for to-registers ALU/MOV ($d$-bit) | Bemærkninger |
|---|---|---|
| **Digital Research (ASM86, RASM-86, MAC86)** | **$d = 1$** | DRIs compiler/assembler-gruppe (1981–1983) standardiserede på $d=1$ for registerpar. |
| **Intel ASM86 (original)** | **$d = 1$** | Intels oprindelige reference-assembler brugte overvejende $d=1$. |
| **Microsoft MASM / TASM / JWasm / UASM** | **$d = 0$** (ubekræftet) | Microsoft valgte modsat DRI for to registre. **UASM er målt $d=1$ — se rettelse under tabellen.** |
| **NASM / Yasm** | **$d = 0$** | NASM genererer konsekvent $d=0$ for register-til-register instruktioner. |
| **GNU as (`gas`)** | **$d = 0$** (kan overstyres) | Default er $d=0$, men tillader `.d` suffix (fx `xor.d %cx, %cx`). |
| **A86 (Eric Isaacson)** | Egen optimeringsheuristik | Isaacson lavede sine egne regler; matcher hverken DRI eller MASM konsekvent. |

> **RETTELSE 2026-12-18 (målt):** UASM v2.60 genererer **$d=1$** for register-til-register
> (`xor ax,bx` -> `33 C3`, `mov ax,bx` -> `8B C3`, `add ax,bx` -> `03 C3`; probe:
> `scratch/tmp/asm-research/dprobe.asm`) — samme konvention som DRI og RC750-PROM'en
> (dest-in-REG, målt 1328:29 på variants/*.asm). $d=0$-påstandene for Microsoft MASM /
> TASM / NASM / gas er aldrig målt i dette projekt og skal behandles som ubekræftet.
> Den reelle UASM-vs-DRI-forskel ligger i imm-shortening-heuristikken (se §3.D), ikke
> i $d$-bitten.

---

## 3. Analyse af Alternativer til RASM-86

Findes der en moderne assembler, der opfører sig som RASM-86 ud af boksen?

### A. GNU as (`gas`)
* **Mulighed**: GNU as understøtter `.d`-instruktionssuffixer til at tvinge $d=1$:
  ```gas
  .code16
  xor.d %cx, %cx    /* genererer 0x33, 0xC9 */
  ```
* **Ulempe**: Kræver omskrivning til AT&T syntaks (`%cx, %cx`), mangler DRIs direktiver (`CSEG`, `DSEG`, sektionsstyring), og mangler nem direkte generering af rå formater uden store linker-scripts.

### B. FASM (Flat Assembler)
* **Mulighed**: FASM understøtter fuldstændig macro-overloading på instruktionsniveau. Man kan definere en global makro for `xor`, som fanger registerpar og automatisk genererer $d=1$.
* **Ulempe**: FASM har sin helt egen syntax for sektioner, macroer og binære billeder, som afviger væsentligt fra standardværktøjer.

### C. Den originale RASM-86 (Digital Research) under emulering
* Projektet råder i `tasks/rc75x-ccpm/dri/tools/` over de originale `RASM86.CMD` og `LINK86.CMD` afviklet via CP/M-86 emulatoren `emu2-cpm86/emu2`.
* Bruges fortsat til Digital Researchs egen kerne (`dri/` — `BDOS.A86`, mens `SUP`/`RTM`/`MEM`/`CIO`/`SYSDAT` bruger `ASM86.CMD`).

### D. Native UASM v2.60 + DRI LINK-86 v1.4 (kanonisk RC759 XIOS/RSP-byggekæde)
* **UASM** (`scratch/tools/uasm`, bygget af ren upstream) samler samtlige 11 XIOS-moduler og samtlige 7 RSP-processer til OMF `.OBJ`-filer (`-q -nomlib -omf`), som derefter linkes med DRIs originale `LINK86.CMD` (`[DATA[ORIGIN[0]]]`).
* **Encoding-noter (verificeret mod RC759-oraklerne):**
  * UASM genererer $d=1$ for register-til-register instruktioner (målt 2026-12-18: `xor ax,bx` -> `33 C3`) — samme konvention som DRI-kilderne, så de fleste RC759-kilder stemmer allerede 100%. (Tidligere her hævdede $d=0$; revideret efter måling — rettelse under §2's tabel.) De reelle afvigelser er imm-shortening (noterne nedenfor) og tvinges med `WORD PTR` / `OPTION NOSIGNEXTEND` / `db`.
  * `OPTION CASEMAP:NONE` bevarer case-sensitivitet for DRI/RC-symboler.
  * `OPTION NOSIGNEXTEND` får UASM til at kode `AND`/`OR`/`XOR` med imm16 (`81`) i stedet for sign-extended imm8 (`83`) i `netdrv.asm`.
  * `add ax, word ptr <imm>` tvinger 16-bit akkumulator-encoding (`05 imm16`) i stedet for `83 C0 imm8`.
  * **LINK-86 `THEADR`-krav:** `LINK86.CMD` fejler med `OBJECT FILE ERROR 10` på `THEADR`, hvis kildefilen gives til UASM som en absolut sti. Kør derfor altid UASM efter `cd` til kildemappen med relativt filnavn (`mod.asm`), mens `-Fo="<abs>/MOD.OBJ"` gerne må være absolut.

---

## 4. Historisk Udvikling: NASM -> RASM-86 -> Native UASM + LINK-86

1. **NASM-overgang:** Under reverse-engineering-fasen blev NASM + Docker brugt med `rasm86.inc`-makroer.
2. **Ren DRI RASM-86 (2026-11-28):** NASM og Docker blev udfaset; hele XIOS og alle 7 RSP'er blev porteret til `.A86` under `RASM86` + `LINK86`.
3. **Native UASM + LINK-86 (2026-12-09):** RC759 XIOS blev splittet fra én samlet fil til 11 selvstændige moduler i `rc/rc759/xios/` og migreret sammen med alle 7 RSP'er (`clock`, `scroll`, `vout`, `pin`, `tmp759`, `netdrv` med `-DNETDRV_REV=1|2`) til native `uasm -nomlib -omf` + `LINK86.CMD`. Hele bygningen køres med:
```bash
./tasks/rc75x-ccpm/build_all.sh
```
Dette bygger og verificerer:
1. Alle 6 DRI kerne-moduler (`dri/build_dri.sh`).
2. `XIOS1.CON` (25.728 B) og `XIOS4.CON` (29.440 B) via `UASM` + `LINK86`.
3. Alle 7 RSP'er via `UASM` + `LINK86 [DATA[ORIGIN[0]]]`.
4. `CCPM1.SYS` (77.568 B, SHA-256 `cff62227...`) via `GENCCPM.CMD`.
Alle XIOS- og RSP-moduler verificerer til **0 bytes diff (100% byte-match)** mod `dist/genccpm-kit/`.

---

## 5. Dybdegående Reference: RASM-86 v1.2 Syntaksregler og Parser-Egenskaber

Under migreringen af samtlige RSP-moduler og XIOS blev en række specifikke regler, begrænsninger og særheder i Digital Researchs `RASM-86 v1.2` (1982, 1983) afdækket og verificeret:

### A. Linjeafslutninger (CRLF-krav)
* **Regel**: RASM-86 v1.2 forventer Windows/CP/M-stil CRLF (`\r\n`).
* **Symptom ved ren LF (`\n`)**: Assembleren fejler med `ERROR NO: 10 (UNDEFINED ELEMENT OF EXPRESSION)` på linjen umiddelbart efter enhver labeldefinition.
* **Årsag**: Tokenizeren skipper ikke en ensom `\n` korrekt efter et kolon, så det første token på den efterfølgende linje tolkes som en del af labelen.

### B. Linjelængdebegrænsning (80 kolonner)
* **Regel**: Inputlinjer må maksimalt være ca. 80 tegn lange.
* **Symptom ved lange linjer**: Tekststrenge på en `db '...'` linje, der overstiger 80 kolonner, bliver afkortet uden advarsel eller med `ERROR NO: 20 (ILLEGAL EXPRESSION ELEMENT)` ved linjens afslutning.
* **Løsning**: Tekststrenge over 60 tegn skal opdeles på flere separate `db` linjer.

### C. Strenge og Citationstegn
* **Regel**: RASM-86 accepterer kun enkelt-citationstegn (`'tekst'`).
* **Symptom ved dobbelte anførselstegn (`"tekst"`)**: Assembleren kaster `ERROR NO: 20 (ILLEGAL EXPRESSION ELEMENT)`. Enkelt citationstegn inde i en streng escapes med to enkelte (`''`).

### D. Labels som Operander vs. Numeriske Adresser
* **Offset af labels**: `mov ax, label` afvises med `ERROR NO: 7 (OPERAND MISMATCH INSTRUCTION)`. For at hente en labels adresse skal nøgleordet `offset` anvendes eksplicit:
  ```asm
  mov ax, offset my_label
  ```
* **Numeriske adresser og EQU-adresser**: Når der refereres til absolutte numeriske adresser (fx interrupt-vektorer, UDA-kontekster eller I/O-porte defineret via `EQU`), skal adressen have punktum-operator (`.`):
  ```asm
  mov ds, word ptr .0          ; henvendelse til segment ved adresse 0
  callf dword ptr .28h         ; far call til vektor ved 0:0028h
  cmp al, byte ptr .port_data  ; henvendelse til EQU-defineret variabel
  ```

### E. Segment-overrides på Hukommelsesoperander
* **Regel**: Segment prefixet *skal* stå foran `byte ptr` / `word ptr`:
  ```asm
  mov al, es:byte ptr [di]     ; KORREKT
  push es:word ptr 16h[bx]     ; KORREKT
  ```
* **Symptom ved forkert rækkefølge**: `mov al, byte ptr es:[di]` eller `push word ptr es:16h[bx]` fejler med `ERROR NO: 6 (GARBAGE AT END OF LINE - IGNORED)` eller `ERROR NO: 8 (ILLEGAL INSTRUCTION OPERANDS)`.

### F. Displacement og Indeksering
* **Regel**: Displacement skal stå foran registrene:
  ```asm
  mov ax, 42h[bx+si]           ; KORREKT i RASM-86 (ikke [bx + si + 42h])
  mov dx, 4[bp]                ; KORREKT i RASM-86 (ikke [bp + 4])
  mov cl, byte ptr [bx+si]     ; Uden displacement: byte ptr [bx+si]
  ```

### G. Betingede og Ubetingede Hop
* **Betingede hop**: 8086 understøtter udelukkende 8-bit relative betingede hop. RASM-86 afviser ordet `short` på betingede hop:
  ```asm
  je loc_target                ; KORREKT (ikke "je short loc_target")
  jne loc_target               ; KORREKT
  ```
* **Ubetingede hop**: `jmp` genererer som standard et 16-bit near hop (`E9 xx xx`). For at tvinge et 8-bit short hop (`EB xx`) har RASM-86 en dedikeret mnemonik:
  ```asm
  jmps loc_target              ; Genererer 2-byte short jump (0xEB, disp8)
  jmp  loc_target              ; Genererer 3-byte near jump  (0xE9, disp16)
  ```

### H. Indirekte Far Jumps og Calls
* **Far Call**: Skrives som `callf`:
  ```asm
  callf cs:dword ptr .target_addr
  ```
* **Far Jump**: Skrives som `jmpf`:
  ```asm
  jmpf cs:dword ptr .saved_vector  ; Genererer 2E FF 2E xx xx
  ```

### I. 80186-Specifikke Instruktioner
* **Regel**: `pusha` (`0x60`) og `popa` (`0x61`) er 80186-instruktioner. Da RASM-86 v1.2 er en ren 8086-assembler, genkendes disse mnemonics ikke og udløser `ERROR NO: 1 (MISSING PSEUDO INSTRUCTION)`.
* **Løsning**: Emittes som eksplicitte bytes:
  ```asm
  db 060h ; pusha
  db 061h ; popa
  ```

### J. Dansk ISO-646-DK Tegnsæt
RC759 Piccoline bruger 7-bit ISO-646-DK i stedet for standard US-ASCII:
| Tegn | Unicode / UTF-8 | ISO-646-DK Kode | ASCII-repræsentation i RASM-86 |
|---|---|---|---|
| `æ` | U+00E6 | `0x7B` | `{` |
| `ø` | U+00F8 | `0x7C` | `\|` |
| `å` | U+00E5 | `0x7D` | `}` |
| `Æ` | U+00C6 | `0x5B` | `[` |
| `Ø` | U+00D8 | `0x5C` | `\` |
| `Å` | U+00C5 | `0x5D` | `]` |


---

## LINK-86 v1.4 (OMF -> CP/M-86 `.CON` / `.CMD` / `.RSP`)

DRI's linker `link86.cmd` (afviklet under `emu2-cpm86/emu2`) konverterer Intel OMF `.OBJ`-filer fra `UASM -omf` til eksekverbare CP/M-86 `.CMD`/`.CON`/`.RSP`-filer med 128-byte CMD-header, segmentgruppering og `WORD`-alignment:

```sh
"$EMU2" link86.cmd "XIOS1=XIOS1 [DATA[ORIGIN[0]]]"
"$EMU2" link86.cmd "BDOS.CON = BDOS [DATA[ORIGIN[0]]]"
"$EMU2" link86.cmd "CLOCK.RSP=CLOCK [DATA[ORIGIN[0]]]"
```

* **`[DATA[ORIGIN[0]]]`**: Placerer data-/kodegruppen på offset 0 i outputfilen.
* **Filendelser**: Som standard skriver `LINK-86` en `.CMD`-fil, medmindre outputnavnet eksplicit angiver `.CON` eller `.RSP` (eller scriptet omdøber `.cmd` bagefter).
* **Flere vs. ét objektmodul**: Når kilden er opdelt i flere separat assemblerede `.OBJ`-moduler (som tidligere i XIOS med 11 moduler), kræver `LINK-86` eksplicit `PUBLIC`/`EXTRN` for alle tværgående symboler (tidligere 341 `PUBLIC`, 435 `EXTRN` og 9 betingede `PUBLIC`/`EXTRN`-blokke). Ved i stedet at samle filerne med `INCLUDE` i én hovedfil (`xios.asm`) og linke én enkelt `XIOS1.OBJ`/`XIOS4.OBJ` bevares samme `XIOS_GRP`-gruppering og `WORD`-alignment af `XIOS_COMMAND_BLOCK` uden `PUBLIC`/`EXTRN`-boilerplate.
