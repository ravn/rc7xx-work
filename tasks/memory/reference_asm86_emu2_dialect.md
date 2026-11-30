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
* **`DD`** er det dokumenterede far-pointer-direktiv: offset i de to niedre
  byte, segment i de to øverste (§3.10).
* **`!`** er linjeafslutter og kan adskille flere sætninger på én linje (§2.8).
* **Hakede udtryk** (§2.7): base BX/BP, index DI/SI, dokumenterede former er
  `variable[bx]`, `[BX+DI]`, `[SI]` — altså ingen dokumenteret form for
  `symbol[SI]`, hvilket er præcis det tilfælde porten sender på `DB`-form.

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

## Status 2026-11-30

ASM86 fejl-trajectory: 2205 (rå dekodning) -> 771 -> 211 -> 491 (regression) ->
38 -> 1 -> **0**, og `.H86` mod PROM: **32768/32768 byte-eksakt** med 0
fejlmarkeringer i listingen. `rc759_bootloader_v2.1.asm` + to font-`.inc`-filer
+ porten giver altså det samme PROM-billede som maskinkoden, assembleret af
samme assembler som lavede originalen.

Relateret: `reference_rc759_bootprom_re`, `reference_rc759_rom_variants_2026_11_30`,
`feedback_verdict_after_real_pass_output`, `feedback_tal_altid_dansk`.
