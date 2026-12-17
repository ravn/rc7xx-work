---
name: rc750-asm86-dialekt
description: ASM86 1.1-dialekt målt for RC750-bootprom-port (WP3) - probresultater, label-diagnose, fix-sti
type: reference
originDate: 2026-12-18
---

# RC750 bootprom -> ASM86 1.1-dialekt (WP3-målinger)

Målt 2026-12-18 med emu2 + ASM86 v1.1 via `tools/asm86_run.py` (PTY,
`--timeout`). Komplement til `reference_rc750_bootprom_re.md` (status) og
planens §2-dialekt-inventory. Reglen "mål værktøjets dialekt FØR enkoder-
ændring" (CLAUDE.md) er opfyldt for spring/logik former; PUSHA/POPA/LOCK
havde allerede målte ERROR NO fra v2.1-arbejde og er bekræftet her.

## Værktøjskæde [V]

- emu2 + ASM86 v1.1-kæden virker: rygeprøve (`ORG 00000h` + `MOV AX,1` +
  `ADD AX,2` + `END`) -> "END OF ASSEMBLY. NUMBER OF ERRORS: 0",
  artefakter .asm/.h86/.lst/.sym produceret i `scratch/tmp/bp-a86`.
- `archive/asm86_port.py` processor v4.3 rich-listingen **som den er**
  (formatkontrakt fra `disassemble_bootrom.py` holder): 10077 linjer flat
  output. Porter-tælling: PUSHA->DB 060h (18), POPA->DB 061h (22),
  minneoperand-omskrivninger (1510), JMPN->JMP (108), XCHG operand-bytt (23),
  SEGMENT->ORG (4), XLAT->DB 0D7h (4), TIMES->7387 DB (1), EQU foldet 14/14.
- Montering af den portede v4.3 [V, genmålt 2026-12-18]: **.lst har 1647
  fejlmarkører** = 1629 x ENO 7 (OPERAND MISMATCH) + 16 x ENO 8 + 1 x ENO 0 +
  1 x ENO 1. ASM86's egen tæller skriver 'NUMBER OF ERRORS: 647' -- det er
  inkonsistent med markørerne (tallene afviger med 1000; årsag uafklaret),
  så brug .lst-markørerne som målepunkt, ikke tælleren. ENO 7 er dominerende
  (~99%) og matcher kilden: ~1621 gren-instruktioner med rå hex-operand
  (652 CALL, 255 JNZ, 243 JZ, 125 JMPS, 122 LOOP, 108 JMP, 49 JC, 46 JNC,
  4 JA, 1 JCXZ, 1 JBE). Advarsel: kilden indeholder 45 x 'ERROR NO' som
  DATA (RC750's fejlbesked-strenge ligger i PROM'et), så naive 'error'-grep
  på kilden er kontamineret; .lst-ekkoet klipper dem væk (80-kolonne).

## Probe-resultater (hver konstruktion isoleret, målt)

| Konstruktion | Resultat | ERROR NO |
|---|---|---|
| `PUSHA` / `POPA` | afvist | 1 "MISSING PSEUDO INSTRUCTION" |
| `LOCK MOV AL, BYTE [BX]` | **accepteret** | 0 |
| `LOCK XCHG BYTE [ES:BX], AL` | afvist (ES-form) | 8 "NEAR: ES ILLEGAL INSTRUCTION OPERANDS" |
| `INT 29h` | accepteret | 0 |
| `REP MOVSW` / `REP STOSB` | accepteret | 0 |
| `JMP/CALL/Jcc/LOOP/JCXZ/JBE` + **rå hex** | afvist | 7 "OPERAND(S) MISMATCH" |
| `JMP/CALL/...` + **label** (baglæns og fremad) | accepteret | 0 |
| `JMP` + EQU-værdi | afvist | 7 |
| `JMP DI` (register), `LOOP $` | accepteret | 0 |

Nota:
- **LOCK-præfiks i sig selv er ikke et problem** (`LOCK MOV AL, BYTE [BX]`
  accepteret). v2.1-porterens R6 "LOCK MOV -> DB" var **uasm-specifikt**
  (uasm afviste `LOCK MOV` med A2028), ikke en ASM86-begrænsning. Vigtigt:
  undgå at bære uasm-regler over i ASM86-porten.
- Porteren skriver `LOCK XCHG ES:BYTE PTR [BX], AL` (segment-override FØR
  SIZE PTR) -- en anden form end proben. Om den monteres er uafprøvet
  (en kandidat blandt de 16 ERROR 8).

## Primær diagnose: labels kræves for springmål [V]

- **1629/1647** fejl i v4.3-monteringen er ERROR 7 på direkte grene med rå
  hex-mål: `JMP 02492h`, `CALL 048C5h`, `JNC 04D6Fh`, `LOOP 00040h`, `JZ ...`.
- **Rodårsag:** ASM86 1.1 kræver **symbolike labels** for direkte
  spring-/call-mål. Rå hex og EQU-værdier afvises (ERROR 7); labels virker
  både baglæns og fremad (to-passed resolution) -- assembleren beregner
  den relative offset selv. Register-indirekte (`JMP DI`) og `$` virker.
- v4.3 har kun **6 labels** (profil), men hundredvis af direkte grenmål er
  ulabelt -> porteren writer rå hex -> ERROR 7.
- Porteren ved det allerede (`asm86_port.py` ~l.377: "'CALL 003ACh' gir
  ERROR 7") og holder labels symbolike (R11); den hardcoder ikke tal i
  instruktions-positioner. Disassembleren skriver allerede label-navne for
  de 6 labelede mål (fx `CALL alloc_list_op`), men rå hex for alt andet.

## Fix-sti (implementeret ENDNU IKKE)

Generalisér den eksisterende label-mekanik: **ethvert direkte grenmål får
et label.** To kandidater til hvor:
- **(a) Disassembleren** (`tools/disassemble_bootrom.py`): indsamle alle
  direkte grenmål under decode, tilføj auto-labels (fx `T1792` = flat
  offset), og skriv dem som target-navne. Renest (værktøjet kender allerede
  alle mål + har label-mekanik via `emit_label_at`), men ÆNDRED WP1-værktøj
  + dets output-format (flere label-linjer i listingen).
- **(b) En labelizer** som post-pass på den portede flat output
  (`scratch/tmp/bp-port/rc759boo.asm`) eller rich-listingen: spor adresse
  (ORG + kumulative byte eller annotationer), indsæt labels ved mål,
  omskriv rå-hex-mål til label-navne. Isoleret (rører ikke WP1/WP3-værktøj)
  men genafleder grenmål fra teksten.

Efter fix: kør disassembler -> porter -> montering igen; de 1629 ERROR 7
bør forsvinde. Verificér med `asm86_h86_verify.py` (crc32 731d2f46).

## Resterende gap (efter label-fix)

- **16 ERROR 8** "ILLEGAL INSTRUCTION OPERANDS" -- kandidater: LOCK XCHG-
  form, LDS (`LDS BX, WORD [BP+16]` / `LDS DI, WORD [ES:0037]`), uvanlige
  minneoperand-former. Verificér porterens write-form per konstruktion.
- **1 ERROR 0** "ILLEGAL FIRST ITEM" -- en linje starter med et ulovligt
  token (sandsynligvis en porterings-fejl).
- **1 ERROR 1** "MISSING PSEUDO INSTRUCTION" -- portoren konverterede 40
  PUSHA/POPA til DB; denne ene er muligvis en misset konvertering eller en
  anden 80186-instruktion. Undersøg.

## Orakel-løkke (WP3, ikke nået endnu)

`asm86_run.py <kilde>` -> `asm86_h86_verify.py` (v4.3 crc32 731d2f46) ->
`asm86_stmt_diff.py` -> gentag til 0 fejl + 32768/32768 byte-eksakt. Kør
oraklerne efter ET fjernet DB-fald OG på den færdige kilde (CLAUDE.md:
"den assembler der skal generere produktet er dommeren").

## Rygeprøver + probes (artefakter)

- `scratch/tmp/bp-wp3/smoke.asm` + `scratch/tmp/bp-wp3/probes/*.asm`
  (11 konstruktions-prober + 5 spring-form-prober). Midlertidige;
  resultaterne er målt og registreret herin.