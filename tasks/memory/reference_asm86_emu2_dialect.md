# DR ASM86 under emu2: dialektlove, kørsel og byte-orakel

Målt (prober p11-p19) mod PROM-billedet `RC759-ROM-v1-2.1_ROA956-ROA955.rom`
(CRC32 3a777d56). Alt nedenunder er **observation af ASM86 v1.1**, ikke gæt —
hver enkelt regel har en probe der giver samme byte som PROM, eller en
navngiven fejlkode.

## Kørsel (kald aldrig emu2/ASM86 manuelt — brug harnessen)

`python3 tasks/rc759-bootprom/tools/asm86_run.py <kilde.a86> --timeout 420 --keep`

* ASM86 kræver **PTY + egen procesgruppe**: `os.setsid()` og
  `fcntl.ioctl(sfd, termios.TIOCSCTTY, 0)` i `preexec_fn`. Uden TIOCSCTTY:
  `error in init_keyboard[649] at open TTY`.
* Programargument = værtss Sti til `asm86.cmd`; kildeargument = `d:<8.3>`.
  Miljø: `EMU2_DRIVE_D`, `EMU2_DEFAULT_DRIVE=d`, `EMU2_PROGNAME='d:\asm86.cmd'`,
  `TERM=dumb`.
* Kildeleden skal være **CRLF** og 8.3-navn (harnessen ordner begge).
* Timeout dræber hele procesgruppen (`os.killpg(..., SIGKILL)`); et enkelt
  `proc.kill()` efterlader emu2 hængende.
* `NUMBER OF ERRORS` i ASM86s egen udskrift er autoritativ. Naiv tælling af
  fejlmarkeringer blaser op ved højt fejl-niveau (1491 markeringer for 491
  fejl; 47 markeringer ved 0 fejl). Tæl markeringer kun nar fejl-tælleren er 0.
* `DB ?` og `RESB` **hænger ASM86 pa stdin** — undga dem helt.

## Dialektlove (målt)

| Skriveform | Resultat |
|---|---|
| `MOV BYTE PTR .0100h, 1` | OK — minneoperander skal være erklarede DB/DW-navne eller `.`-præfiksede tal |
| `DIV CS:WORD PTR .00F86h` | `2E F7 36 86 0F` — segmentoverskrift før størrelse er lovlig |
| `LEA r, WORD PTR .00400h` | `8D 1E 00 04` |
| `CALL 003ACh` | **E7** — grentarget SKAL være label; `MOV BX, 0100h` er omvendt lovligt |
| `MOV DI, lbl` | **E7**; `MOV DI, OFFSET lbl` giver **location counter**-værdien (efter `ORG 3840h`: +0x3840) |
| `MOV DI, OFFSET lbl - 3840h` | lovligt (`BF 01 00`), men simplere: skriv tallet selv |
| `DW lbl` | ASM86 beregner location counter-værdien (+ORG) — **gal** for far-pointer-tabeller |
| `XCHG`/`TEST` | ASM86 sætter **første** operand i modrm's reg-felt (modsat Intel) |
| `CALL/JMP` med `[DI]`, `[BX]` | ødelagte: `FF 55 02`, `FF 67 02`; `[SI+2]` giver **E8** |
| `CALL ES:WORD PTR [DI]` | `26 FF 15` (diskarimerer uden displacement) |
| `lbl: DB ...` på een linje | **E5 + E0** — label skal sta alene |
| `DB ''` | E20 (tom streng); drop den, den bidrager 0 byte |
| `END <label>` | E6 — brug `END` uden operand |
| `SEGMENT`/`ASSUME`/`ENDS` | E1 MISSING PSEUDO — ASM86 har dem ikke |
| `NAME <modulnavn>` | **E1** MISSING PSEUDO — ASM86 v1.1 understøtter det ikke [V 2026-12-01] |
| `PUBLIC <label>` | **E1** MISSING PSEUDO — ASM86 v1.1 understøtter det ikke [V 2026-12-01] |
| `EXTRN` | 0 forekomster i manualen; understøttes ikke (se NAME/PUBLIC) |
| Tal med bogstav foran | kræver ledende `0`: `0F838h` |
| Nakne tal i ASM86 | **decimale**; dekodningens nakne tal er **hex** |
| `DB`/`DW` med negativt tal | ASM86 håndterer fortegn korrekt: `CMP DI, -2` -> `83 FF FE` |
| Ikke-ASCII (å/æ/ø) i **identifikatorer** | ødelægger parsing; i kommentarer/strenge er det fint |

## Portens fire regler der gav byte-eksakt

`tools/asm86_port.py` skriver dekodningen om til ASM86-dialekt. De fire sidste
fixe (2026-11-30) tog `.H86`-diffen fra 65,1 % til **100,000 %**:

1. **Intet stille tab i klammer.** `minneoperand()` skal returnere `None` når
   noget tilbage i klammerne ikke kan udtrykkes (f.eks. `[CS:SI+<label>]`).
   Sætningen går da på `DB`-form direkte fra annotasjonen. Tidligere blev
   displacementen smidt: `IDIV WORD [CS:SI+decimal_divisor_table]` (PROM
   `2E F7 BC 7F 03`) blev `2E F7 BC 00 00`.
2. **Flad PROM-adresse i annotasjonen.** `; [055B: 83 FF FE]` -> `; [F3D9B: ...]`
   med `flat = (seg - 0F800h)*16 + annoteret_adresse`. `ORG` ma **IKKE**
   lægges til: annotasjonen i dekodningen er allerede segmentabsolut. Med ORG
   lagt til blev reset-stubben stemplet `F7F90` i stedet for `F7F88`, og 84
   byte så forkerte ud.
3. **Label-værdier som tal, ikke som symbol.** I DATA-erklæringer
   (`DW isr_default_trap, 0FB84h`) skal porten selv skyde tallet ind
   (`DW 00AB5h, 0FB84h`), ellers beregner ASM86 location counter-væerdien
   `42F5h` — hele IVT-tabellen (86 byte) blev forkert med nøjagtig 0x3840 for
   meget. Label-adressen tages fra annotasjonen på **næste** statement-linje,
   ikke fra den løbende tæller (den driver og rammer ikke).
4. **Symmetriske instrukser følger PROM's modrm.** For `TEST`/`XCHG` med to
   registre: læs modrm (reg-felt, rm) af annotasjonen og vælg den
   operand-rækkefølge ASM86 skal skrive for at ramme den. Eksempel (PROM
   0x4A70): dekodningen skriver `TEST DL, AL` med annotasjon `84 C2`; C2 har
   reg=AL, rm=DL; ASM86 sætter første operand i reg-feltet, så teksten skal
   være `TEST AL, DL` (målt p19: `84 C2`). Samme regel for `XCHG` (PROM
   `86 E0` kræver `XCHG AH, AL`). Valget er frit: XCHG/TEST er semantisk
   symmetriske, så begge stavemåder er korrekte — PROM afgøer hvad der står.

## Manualen (CP/M-86 Programmer's Guide, jun 1981)

`cpm86-crossdev/docs/manuals/CPM-86_Programmers_Guide_Jun81.{pdf,txt}` (131
sider, `.txt` ekstraheret med PyMuPDF; hurtigreferat i `ASM86_Quick_Reference.md`
sammesteds). Den bekræfter de målte E-koder (tabel H-1, s. 101-102: 0 ILLEGAL
FIRST ITEM, 1 MISSING PSEUDO INSTRUCTION, 5 UNDEFINED INSTRUCTION, 7 OPERAND(S)
MISMATCH, 8 ILLEGAL INSTRUCTION OPERANDS, 10 UNDEFINED ELEMENT OF EXPRESSION)
og forklarer flere af målingerne:

* **Ingen `SEGMENT`/`ASSUME`/`ENDS`** — ASM-86 bruger `CSEG`/`DSEG`/`SSEG`/`ESEG`
  (§3.2), og alle instruktionssætninger SKAL ligge i code segment (fejl 17).
* **`DB`/`DW` kender ikke `?`** — operanden er et numerisk udtryk eller en
  strengkonstant (§3.8-3.9). Uerklæret lagring er `RB`/`RW`/`RS` med et antal
  (§3.11-3.13). Det er derfor `DB ?` hænger.
* **Directive-navnet må ikke have kolon** (§2.8: "the name field of a directive
  is never terminated with a colon") — det er årsagen til E5+E0 på
  `lbl: DB ...` på én linje, ikke en vilkårlig ASM86-lunke.
* **`.`-operatoren** er den dokumenterede måde at adressere absolut på:
  `MOV BX, ES:.4000H` (§2.6) — stemmer med den målte `DIV CS:WORD PTR .00F86h`.
* **`DD`** er det dokumenterede far-pointer-direktiv: offset i de to nederste
  byte, segment i de to øverste (§3.10).
* **`!`** er linjeafslutter og kan adskille flere sætninger på én linje (§2.8).
* **Hakede udtryk** (§2.7): base BX/BP, index DI/SI, dokumenterede former er
  `variable[bx]`, `[BX+DI]`, `[SI]` — altså ingen dokumenteret form for
  `symbol[SI]`, hvilket er præcis det tilfælde porten sender på `DB`-form.

### Yderligere manualregler (alle citater genfundet med grep i `.txt`'en)

* **Tall er desimal som standard** (§2.4.1, s. 7, ordret: "any numeric constant
  not terminated with a radix indicator is a decimal constant"); radixtegn
  `B O Q D H`. Og: "the leading character of a hexadecimal constant must be
  either a leading `0` or a decimal digit" — **`0F838h` er altså et krav fra
  manualen**, ikke et workaround vi faldt over.
* **De fire segmentdirektiver har tre former** (§3.2.1, s. 21): bart `CSEG` =
  relocerbart, `CSEG <numeric expression>` = absolut ("the code generated is
  not relocatable"), `CSEG $` = fortsæt efter `DSEG`/`SSEG`/`ESEG` med samme
  adresse og instruction pointer. **Vor port skriver slet ingen
  segmentdirektiver** — den oversætter hvert segment til `ORG <flad
  ROM-offset>` (målt i `scratch/tmp/bp-port/rc759boo.asm`: `ORG 00000h`,
  `03840h`, `07F80h`/`07F88h`, `07FF0h`), og ASM86 godkender det med 0 fejl.
  Fejl 23 (MISSING SEGMENT INFORMATION) er altså aldrig udløst i vores tilfælde;
  CSEG-formene er registreret her fordi en kilde skrevet fra manualen ville
  bruge dem.
* **Fjern/nær er mnemonika, ikke operatorer**: `JMPS JMPF CALLF RETF` findes;
  `FAR PTR`/`NEAR PTR` findes ikke (verificeret: 0 forekomster). `END` har
  **ingen** operand (forklarer den målte E6 på `END <label>`). `?` optræder
  aldrig som operand — alle 38 forekomster af tegnet i tekst-laget er OCR-støj
  midt i ord ("out?ut", "Prol?rietary", "O?eration"); `RESB`/`RESW`/`EXTRN` = 0
  forekomster — `RS`/`RB`/`RW` med et antal er den dokumenterede vej til
  uerklæret lagring.
* **`DW label` giver kun offsetten** (trykte eksempelbytes `63C1 66C1 69C1`),
  mens **`DD label`** giver offset i de to nederste og segment i de to øverste
  byte (`DD ROUT1` → `6CC1 3412` under `CSEG 1234h`). Det er hele forklaringen
  på at IVT-tavlen krævede `DD`.
* **Den eneste trykte form med numerisk forskydning har tallet FORAN klappen**:
  §6.5 (s. 69–70) viser ASM-86's egen v1.1-kilde `cmp al, 1[bx+si]` → `3A 40 01`
  og `xchg al, 1[bx+si]` → `86 40 01`, assembleret med 0 fejl. **Korrigeret
  2026-11-30:** tidligere stod der her at der fandtes fire `[SI]+label`-fald
  (`PUSH [SI]`, `POP [DI]`, `INC [SI]`, `DEC [SI]`) — det er FALSKT målt på den
  nuværende kilde. Der er præcis **ét** `DB`-fald tilbage, 5 byte, PROM `F3BD3`:
  `DB 02Eh,0F7h,0BCh,07Fh,003h` = `DIV CS:WORD PTR [SI+037Fh]` (modrm `BC` =
  mod=10, reg=7 DIV, rm=100 → `[SI]+disp16`). Da `SI` kun er **index** (base er
  BX/BP), dækker manualens `1[bx+si]`-vidne ikke formen; en probe af
  `037Fh[SI]` ville være uomskrevet og er IKKE kørt.
* **ASM-86 findes i to versioner** (§1.1, s. 1): en kryds-assembler der kører
  under CP/M på en 8080/Z80 (**ASM86.COM — det er den vi kører under emu2**) og
  en CP/M-86-version (`ASM86.CMD`). Appendix F's hoved "CP/M ASM86 1.1 SOURCE"
  bekræfter at manualen dækker **v1.1** — samme version som lavede PROM'et.
* **Kun den FØRSTE fejl på en linje rapporteres** (App. H, s. 101, ordret "only
  the first one is reported") — den dokumenterede begrundelse for at kun
  `NUMBER OF ERRORS` er autoritativ. Tabel H-1 går fra 0 til **24** (20 ILLEGAL
  EXPRESSION ELEMENT, 21 MISSING TYPE INFORMATION IN OPERAND(S), 22 LABEL OUT OF
  RANGE, 23 MISSING SEGMENT INFORMATION IN OPERAND, 24 ERROR IN CODE MACRO
  BUILDING); fire af kodene er selvmarkeret "IGNORED/NEGLECTED/TREATED AS
  UNDEFINED", så fejlnummeret alene afgør ikke om genereringen blev fortsat.

### Rettelsesbilaget overstyrer §2–§5 (vigtigst for os)

Samme PDF har et dateret DR-bilag, **"Corrections to the First Printing – 1981 /
Clarification of ASM-86 Changes"** (sider 124–126, egen paginering ss. 1–3,
"Compiled February 1982"). Det modsigere brødteksten flere steder og er let at
overse. De punkter der vedrører os (citeret fra bilaget):

1. **Forward-referencer i `EQU` er fejl** — stemmer med at vi altid skal definere
   label/EQU før brug (fejl 15 SYMBOL ILLEGALLY FORWARD REFERENCED — NEGLECTED).
2. **`!` i en kommentar ignoreres**; kommentarer løber til linjens fysiske ende —
   altså: `!`-sætningsskilleren gælder IKKE når der allerede står en kommentar.
3. `IF` må **nestedes fem niveauer** og de nye direktiver `IFLIST`/`NOIFLIST`
   findes — fejl 12 (NESTED "IF" ILLEGAL) er derfor overhalet af v1.1.
4. **Nye mnemonika**: `JC JNC CMPSB CMPSW LODSB LODSW MOVSB MOVSW SCASB SCASW
   STOSB STOSW`, og `JNBE` er rettet. Det er derfor `JAE` maa omskrives til `JNC`
   (målt i probe 5) — de gamle `JAE`-former er ikke i v1.1's ordbog.
5. **Segmentpræfiks er tilladt i strenginstruktioners KILDE-operand** — det er
   netop den målte `ES:[SI]`-adfærd (probe 14: `PUSH ES:[SI]` → `26 FF 36 ...`).
6. **Relationale operatorer giver `0FFFFh` ved sand** — bekræfter den målte
   `LT`/`GE`-værdi (probe 10).
7. **Ufuldstændig streng (manglende afsluttende anførselstegn) er fejl**; fejl
   udskrives også under `NOLIST`; `.LST`-formatet har **ingen mellemrum mellem
   hex-byte** og absolut adressefelt for relokverbare instruktioner (vigtigt for
   listing-parsere som `asm86_h86_verify.py`/`asm86_stmt_diff.py`).
8. **`INCLUDE`s standardfiltype er `.AS6`** i bilaget, mens §3.5 siger `.A86` —
   uafklaret modsigelse. Vi er immune fordi porten skriver den eksplicitte
   filtype, men proben er ikke kørt.

### OCR-fælder i tekst-laget (hold for øje ved læsning)

`?` for `O` ("Prol?rietary"), `~` for apostrof, `l` for `1`, `EO` for `EQ`,
`OW`/`DO` for `DD`, `8I` for `SI`, `RP` for `BP`, `I RET` for `IRET`. Trykt side
= ekstraheret side **minus 11**. Tabel H-1 er trykt som "Table B-1", og
indholdsfortegnelsens nr. afviger fra brødteksten (§2.9/§2.8) — henvis derfor
altid til both §-nummer og trykt side.

### Krydstjek af manual mod proberne

Ingen manualudsagn modsiger en måling. Tre målinger er nu **forklaret** af
manualen (tal som label → E7, `END <label>` → E6, decimal-standard/`0F838h`),
tre er **styrket** (`DD`, kolon-paa-directive, `?`/`RESB` fravær), og to
forbliver **manual-stille** og derfor alene målt: hvilken operand der havner i
modrm'ets reg-felt ved `XCHG`/`TEST`, og den indre forskydning `[SI]+label`.

## Hvad de 32768 byte faktisk beviser (målt 2026-11-30)

Oraklet er kun så stærkt som sin uafhængighed, så opdelingen er målt:

* **9336 byte** kommer fra 5434 `DB`-sætninger. Heraf er 9331 ren **data**
  (i82730-vektorer, tabeller, POST-tekster, font) — for data er `DB`-værdierne
  læst fra PROM-annotationen, så her er oraklet **daekning** (at hvert PROM-data
  er forklaret) og ikke genindkodning.
* **5 byte** er det ene instruktions-`DB`-fald (se ovenfor) — direkte PROM-kopier.
* **~23400 byte** (32768 minus DB) er instruktions-byte som **ASM86s egen
  indkoder** har produceret fra mnemonic + operand. Det er denne del der er det
  uafhaengige bevis: dekoderen (min) og indkoderen (DR's) deler ikke
  fejltilfaelde, og de 23400 byte stemmer alle.

## Oraklene (kør alle efter ændringer)

Kør **alle** kommandoer fra workspacets rod: `asm86_run.py` løser sit
kildeargument relativt fra cwd, og porten skriver til `scratch/tmp/bp-port/`
(altså IKKE under `tasks/rc759-bootprom/`):

```
cd /Users/ravn/z80
T=tasks/rc759-bootprom/tools
python3 $T/asm86_port.py
python3 $T/asm86_run.py scratch/tmp/bp-port/rc759boo.asm --timeout 420 --keep
python3 $T/asm86_h86_verify.py --detalje   # 32768/32768, 0 fejl
python3 $T/asm86_stmt_diff.py              # 0/0/0
python3 $T/verify_asm_coverage.py          # byte-eksakt for alt dæcket
python3 $T/verify_font_incs.py             # SAMLET: OK
```

Setningsoraklet (`asm86_stmt_diff.py`) er det som skiller **porten selv**
(annotasjonen mod PROM) fra **ASM86s indkodning** (annotasjonen mod `.H86`) —
uden det ser man ikke om en 11 283-bytes afvigelse er een fejl med drift eller
11 000 uafhængige. Parl kilde og listing via **adresse**, aldrig via tekst:
ens lautende sætningstekster driver tekstgenkendelsen ud af kurs.

## Hop og gruppe-3/FF: hvad ASM86 faktisk magter (målt 2026-11-30, prober p20–p25)

Alt her er målt på ASM86 selv (emu2) og krydstjekket med **capstone 5.0.7**
(`CS_ARCH_X86/CS_MODE_16`) som uafhængig dekoder. [V] = verificeret denne session.

* **`F7 /7` er almindelig 8086, ikke 80186.** Spørgsmålet fra @ravn om
  `2E F7 BC 7F 03`: det er `IDIV WORD PTR CS:[SI+037Fh]`. Målt:
  `IDIV CS:WORD PTR 037Fh[SI]` → `2E F7 BC 7F 03` [V] og
  `DIV CS:WORD PTR 037Fh[SI]` → `2E F7 B4 7F 03` (DIV = /6, IDIV = /7).
  De eneste sande 80186-instruktioner i PROM er `PUSHA`/`POPA` — Intel 80186
  HRM side 29: *"The 80186 family executes PUSHA, POPA, INS, OUTS, BOUND,
  ENTER, and LEAVE"*. PDF'en ligger i `scratch/tmp/270788-001_..._1990.pdf`
  (175 sider) og det ekstraherede tekstlag i `scratch/80186_hrm.txt`. HRM har
  **ingen byte-opcode-tabel** (0 forekomster af `F6`/`F7` som opcode), så den
  kan ikke bruges som enkoder-orakel — målingen på ASM86 er oraklet.
* **Tallet SKAL stå FORAN klammerne**: `037Fh[SI]` virker, `[SI+037Fh]` giver
  ERROR NO 8 [V]. Manuallignende `1[bx+si]`-form, altså.
* **ASM86s FF-gruppe** (målt, capstone er enig): `CALL r/m` = **/2**,
  `JMP r/m` = **/4**, `JMPF` minnedirekte = **/5**. Intels `/3:/5`-navne
  (JMPF/CALLF) nås **ikke** for registerindirekte operand — alle
  `DWORD PTR [reg]`-former giver ERROR 7/8/21 [V].
* Registerindirekte hop som virker (brug dem, ikke DB):
  `CALL CS:WORD PTR 2935h[BX]` → `2E FF 97 35 29` [V] ·
  `CALL ES:WORD PTR 262Dh[DI]` → `26 FF 95 2D 26` [V] ·
  `CALL CS:WORD PTR 0000h[DI]` → `2E FF 95 00 00` [V] ·
  `JMP WORD PTR [BX]` → `FF 27` [V].
* Fjern hop/call via minneoperand kræver **`DWORD PTR`** og et punktum-tal:
  `JMPF DWORD PTR .001Ah` → `FF 2E 1A 00` [V] ·
  `JMPF ES:DWORD PTR .4B79h` → `26 FF 2E 79 4B` [V] ·
  `CALLF DWORD PTR .4B79h` → `FF 1E 79 4B` [V]. `WORD PTR`-varianterne giver
  ERROR 7/8 [V].
* **Reelt umulige** for ASM86 (forbliver DB fra annotasjonen, målte fejlgrunde):
  `PUSHA`/`POPA` → ERROR NO 1 [V]; `XLAT` alene → ERROR 7,
  `XLAT BYTE PTR BX+AL` → ERROR 8 (viser korrekt D7 i listingen, men kan ej
  bruges — fejlantal skal være 0) [V]; direkte fjernhop `JMPF seg:off` **og**
  `JMPF seg, off` → ERROR 7 for begge former, så `DB 0EAh` + `DW off,seg` er
  den eneste vej [V].
* **16-bit-undtagelse**: mod=00/rm=110 er **disp16 direkte adresse**, ikke
  `[SI]`. Min egen tese om at `FF 2E` var `[SI]` blev falsificeret af capstone.

## Portens label-ankring i dekodningens blokkhoved (fundet 2026-11-30)

Første-passets label-scanner brugte den **drivende tæller** som udvej, når
hverken label-linjen eller næste statement havde adresse-lap. DW-tabeller har
ingen adresse-lapper, så **21 DATA-labeler** (alle 21 blokhoveder) fik et
driftet tal. Det usynlige holdt fordi DB-fald kopierede PROM-bytene.

Beviset kom da DB-faldet blev erstattet med en rigtig instruktion:
`diag_test_jump_table` blev oplagt til `2374h` (drift), men dekodningens eget
hoved (linje 594) siger `(262Dh - 264Bh)` og PROM-bytene
`[14CB: 26 FF 95 2D 26]` bekræfter `262Dh`. Retningen: `blokkadresse()` læser
dekodningens hoved `; --- navn: beskrivelse (AAAAh - BBBBh) ---` og ankrer
både label og tæller.

**Lære:** når et DB-fald erstattes af en rigtig instruktion, eksponeres de
label-værdier DB-falten skjulte. Kør oraklerne bagefter — det var
sætningsoraklet der fangede det (`ASM86 ga: 26 FF 95 74 23`).

## H86 OMF record-typer (målt 2026-12-01)

`.H86`-formatet er Intel Object Module Format for 8086. Record-type afgør
indholdsfortolkningen:

| Type | Navn | Indhold |
|---|---|---|
| `0x81` | CSEG-data | kode-segment bytes; addr-felt = absolut ROM-offset ved `CSEG <abs> + ORG <abs>` |
| `0x82` | DSEG-data | data-segment bytes; addr-felt = absolut ROM-offset ved `DSEG <abs> + ORG <abs>` |
| `0x03` | CS:IP | entry point (4 bytes: IP lo, IP hi, CS lo, CS hi) |
| `0x85` | seg-switch | skift til andet segment; payload = segment-base |
| `0x86` | seg-def | segment-definition (DSEG/CSEG deklaration) |
| `0x01` | EOF | slut; efterfølges af `0xFF`-fyld (klip væk ved parsing) |

**INCLUDE-filer SKAL slutte med `END`** (uden operand) [V 2026-12-02]:
uden `END` returnerer ASM86 fra included fil og giver ERROR 0 "ILLEGAL FIRST
ITEM" på den "tomme" linje ved fil-EOF. Med `END` som sidst linje: 0 fejl.
`bootprom.asm` master-fil inkluderer `.asm`-moduler — disse har alle `END`.
Font-`.inc`-filer skal tilsvarende have `END` som allersidte linje.

**Absolutte adresser i H86 kræver `CSEG/DSEG <abs> + ORG <abs>`** — `CSEG 03840h`
alene giver relative offsets (addr=0, 1, 2 …); tilføj `ORG 03840h` for at H86
addr-feltet skal afspejle det absolutte ROM-offset `03840h, 03841h, …` [V].

**Konsekvens for `asm86_h86_verify.py`**: verificering af DSEG-sektioner kræver
at type `0x82` læses på linje med `0x81`; type `0x85`/`0x86` ignoreres (metadata).

**NAME/PUBLIC/EXTRN mangler** → linkede moduler deler IKKE labels. Cross-modul
referencer skal bruge absolutte adresser (EQU-konstanter). `fontdata.asm` er et
korrekt linkbart DSEG-modul (bare `DSEG`, ingen NAME/PUBLIC) — byte-eksakt mod
PROM 009Eh-2161h (8388 bytes) [V 2026-12-01].

## ASM86 vs RASM-86 + LINK86 (målt 2026-12-01)

**ASM86 v1.1 er en ABSOLUT assembler** — output er ASCII hex `.H86` klar til
eksekvering. Der er INGEN linking-trin. Multi-modul sker via `INCLUDE`-direktivet
(én master-fil inkluderer de andre kildefiler). `bootprom.asm` er eksemplet:
```
INCLUDE displayi.asm
INCLUDE fontdata.asm
...
        END
```
ASM86 assemblerer det hele som én sammenhængende kilde → 0 fejl, 32768/32768
byte-eksakt [V 2026-12-01].

**LINK86 (version 1.2 + 1.4, begge verificerede) forstår KUN RASM-86's binære
`.OBJ`** — ASM86's `.H86` giver `OBJECT FILE ERROR 09` (record #0001):
- LINK86 v1.2: "LINK-86 Linkage Editor 1982,1983" (cpm86-assembler-plus-november-1983)
- LINK86 v1.4: "LINK-86 Linkage Editor 1982-1984" (tasks/rc75x-ccpm/dri/tools/)
- Begge forventer enten `OUTPUT = INPUT [opts]`-syntaks (RASM-86-stil) ELLER
  `.H86`-fil-indgange der starter med type `0x03` CS:IP — men afviser ASM86's
  type `0x86`/`0x82` records med ERROR 09.
- RASM-86's `.OBJ` er BINÆR Intel OMF-86 (starter med `0x80` THEADR-record,
  IKKE ASCII hex). LINK86 linker `.OBJ` → `.CMD`.

**Konklusion**: ASM86 `.H86` ≠ RASM-86 `.OBJ`. De er uafhængige toolchains:
- **ASM86-vej**: absolutte adresser, INCLUDE, ingen linker, output = `.H86`
- **RASM-86-vej**: relocerbare segmenter, PUBLIC/EXTRN, LINK86, output = `.CMD`

## Status 2026-11-30 → 2026-12-01

ASM86 fejl-trajectory: 2205 (rå dekodning) -> 771 -> 211 -> 491 (regression) ->
38 -> 1 -> **0**, og `.H86` mod PROM: **32768/32768 byte-eksakt** med 0
fejlmarkeringer i listingen. `rc759_bootloader_v2.1.asm` + to font-`.inc`-filer
+ porten giver altså det samme PROM-billede som maskinkoden, assembleret af
samme assembler som lavede originalen.

**2026-12-01**: `.a86` opdateret med `DSEG`/`CSEG` direktiver i stedet for dobbelte
`ORG`-par; `asm86_port.py` genererer `DSEG`/`CSEG + ORG` for ROM-backed segmenter;
`fontdata.asm` genereret som separat linkbart DSEG-modul (8388 bytes, byte-eksakt).
Alle 6 orakler: 32768/32768 byte-eksakt.

Relateret: `reference_rc759_bootprom_re`, `reference_rc759_rom_variants_2026_11_30`,
`feedback_verdict_after_real_pass_output`, `feedback_tal_altid_dansk`.

## Proveniens (målt 2026-11-30, definition: linjer der matcher `^\s+DB\s`)

* DB-sætninger **5425**, DB-byte **9055**.
* Blindt kopierede PROM-byte for instruktioner ASM86 ikke magter: **31
  enkeltbyte-sætninger** — 13 × `DB 060h` (PUSHA), 12 × `DB 061h` (POPA),
  2 × `DB 0D7h` (XLAT), 4 × `DB 0EAh` ( direkte fjernhop). Alle er bevist
  umulige at få ASM86 til at skrive (fejlgrund i sætningskommentaren).
* De otte tidligere hop-DB'er er nu rigtige instruktioner (5 × `CALL` og
  3 × `JMPF DWORD PTR`); `hop ->ASM86-form` tæller 8, og
  `label ankret i blokhoved` tæller 21.
* Resten af DB-indholdet er reelle data (tabeller, POST-tekster, fonte,
  IVT-prototype, ALIGN/TIMES-padding).
