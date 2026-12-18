---
name: rc750-asm86-dialekt
description: ASM86 1.1-dialekt målt for RC750-bootprom-port (WP3) - probresultater, auto-label-fix, encodnings-valg-lektier, byte-eksakt v4.3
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

## Fix: auto-label alle grenmål (implementeret 2026-12-18)

Valgt variant **(a): disassembleren** (`tools/disassemble_bootrom.py`),
flagget `--auto-label`. Den indsamler alle direkte grenmål under decode og
tilføjer auto-labels (`L<off>` = flat offset, fx `L1AB7`) samt bruger dem
som target-navne. Renere end en post-pass labelizer (værktøjet kender
allerede alle mål + har label-mekanik via `emit_label_at`) og uden at
genaflede mål fra teksten.

Resultat [V]: de **1629 ERROR 7 forsvandt**; ASM86-monteringen gik til
**0 fejl**. v4.3-listingen har nu 879 labels og 0 grenmål forbliver hex
(rene dataområde-grænser).

## Resterende gap: LØST — end-resultat 0 fejl (2026-12-18) [V]

WP3-probefasens resterende ENO 8/0/1 forsvandt i den endelige pipeline.
Slutresultat (verificeret): ASM86 **0 fejl** + .H86 ≡ PROM **32768/32768**
(`asm86_h86_verify.py`, crc32 731d2f46) + stmt_diff 0/0/0. Mekanisme:
porterens DB-konverteringer (PUSHA/POPA/XLAT/JMPF/TIMES), LDS-fix, og
profil-dataområder (se "Encodnings-valg" nedenfor).

## Orakel-løkke: NÅET — to uafhængige orakler (2026-12-18) [V]

`asm86_run.py <kilde>` -> `asm86_h86_verify.py` (v4.3 crc32 731d2f46) ->
`asm86_stmt_diff.py`. Stoppet da .H86 ≡ PROM 32768/32768 (byte-orakel) OG
stmt_diff 0/0/0 (sætnings-orakel). Kør oraklerne efter ET fjernet DB-fald
OG på den færdige kilde (CLAUDE.md: "den assembler der skal generere
produktet er dommeren").

**Lektie [V]:** ASM86's "NUMBER OF ERRORS: 0" er KUN et syntaks-orakel —
det beviser ikke byte-eksakthed. Et program kan montere med 0 fejl og
alligevel give forkerte bytes (ASM86's encodning ≠ PROM). Det sande
korrektheds-orakel er .H86 ≡ PROM (byte) + stmt_diff (sætninger).

## Encodnings-valg: ASM86's genkodning ≠ PROM [V] (nøgle til byte-eksakthed)

ASM86 encoder en mnemonic med SIT eget opcode/modrm-valg, som ikke behøver
ligne PROM'ets — selv når operationen er identisk. To afvigelses-klasser,
begge målt på v4.3:

1. **Længdeændrende genkodning** (displacement-reduktion): ASM86 dropper en
   overflødig disp16 eller disp8=00. I v4.3's "døde blok" (dataområde
   6811-6839) gav tre sådanne reduktioner i alt en +3-byte-forskydning af
   resten af CODE. Løst med dataområde.

2. **Same længde, men andet byte-mønster** (opcode-valg): `ADD AL, BH` i
   PROM'en er `00 F8` (opcode 00 = ADD r/m8,r8; modrm F8: dest=rm=AL,
   src=reg=BH). ASM86's encodning af samme mnemonic er `02 C7` (opcode 02 =
   ADD r8,r/m8; modrm C7: dest=reg=AL, src=rm=BH). Samme operation, samme
   længde, men 2 andre bytes. INGEN kendt ASM86-syntaks tvinger opcode 00
   for `ADD AL, BH`. (v4.3 har præcis én `ADD AL, BH`, ved CODE-start
   0x1510; den var rest-affvigeren efter de første 9 dataområder.)

**Konsekvens for byte-eksakthed:** man kan ikke stole på at ASM86's
mnemonic-genkodning reproducerer PROM'ens bytes. Force-encodingen skal
beholdes præcist, så enhver mnemonic som ASM86 genkoder afvigende tvinges
via **DB**. Dataområde (profil: fra/til/kommentar) er adress-niveau-
værktøjet — det får disassembleren til at skrive `DB <bytes>` ved en
kode-adresse i stedet for at decode. v4.3-profilen har 10 sådanne regioner.
Porterens PUSHA/POPA/XLAT/JMPF/TIMES->DB er det linje-niveau-modstykke af
samme principe.

**Detektor-lesson:** de 2 rest-byte (0x1510-0x1511) var usynlige i
mnemonikken (både `00 F8` og `02 C7` disassemblerer til `ADD AL, BH`) —
kun byte-verifikatoren (.H86 mod PROM) afslørede dem. Lektie: for
byte-eksakthed skal oraklet sammenligne BYTES, ikke mnemoniquer.

## Rygeprøver + probes (artefakter)

- `scratch/tmp/bp-wp3/smoke.asm` + `scratch/tmp/bp-wp3/probes/*.asm`
  (11 konstruktions-prober + 5 spring-form-prober). Midlertidige;
  resultaterne er målt og registreret herin.