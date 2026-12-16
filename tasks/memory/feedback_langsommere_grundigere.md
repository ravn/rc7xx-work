# Feedback: Langsommere og grundigere

**Date:** 2026-12-16
**Context:** WP1 Partner XIOS v1.0 statisk skeletkort-levering

## Problem

Under WP1-leveringen gjorde jeg flere fejl fordi jeg skyndte mig:

1. **0xFF50-korrektionen**: Jeg konkluderede "0xFF50 = SCSI sekundær kontrol-port" baseret på ren kode-nærhed (porten optræder i SCSI-lignende sekvenser), uden at tjekke kilde-definitioner. Da jeg senere granskede Piccoline-kildens egen `hardware.inc:283`, stod der:
   ```asm
   PORT_PCB_T0_CNT  equ 0FF50h   ; Timer 0 Count register
   ```
   Altså 80186'ens PCB Timer 0 — ikke SCSI. Fejlen havde jeg skrevet ind som **verificeret** i to dokumenter.

2. **Uoplyst "WD1797 FDC"**: Jeg skrev "WD1797 vs Piccoline's WD2797" ind i module_region_map uden at have verificeret hvilket chip der reelt står i Partner v1.0.

3. **Mislabeledede regioner i diff-kortet**: "RTC-region" for 146 B-blokken var en offset-gæt, ikke verificeret.

## @ravn's feedback

> "jeg vil gerne have du er langsommere og grundigere"

Dette er en direkte reaktion på WP1-leveringens kvalitets-problemer.

## Læringer

### 1. Kilde-definitioner FØR adfærds-inferens

Når jeg ser et port-adresse-mønster i assembler, skal jeg **først** tjekke:
- Eksisterer der en `equ`/`define`-konstant for porten i kildekoden?
- Hvad hedder konstanten, og hvad siger dens kommentar?
- Findes der lignende brug af samme port i koden?

Først **derefter** må jeg lave adfærds-inferens ("porten læses/skrives her, altså gør X").

**Fejlmønster**: "porten optræder i en SCSI-sekvens -> den er en SCSI-port"
**Korrekt mønster**: "porten hedder PORT_PCB_T0_CNT i kilden -> den er en timer; lad mig undersøge hvorfor den rører ved SCSI-kode"

### 2. Verificér chip-ID'er fra dokumentation, ikke fra lighed

Når jeg skriver "WD1797" eller "82730" ind i en rapport, skal jeg have:
- Enten en kildecitat ("Partner Guide §4.1: 'The CRT controller is built around an Intel 82730'")
- Eller en binær-signatur der entydigt identificerer chippet
- Aldrig "det ligner et WD1797" eller "Piccoline har WD2797, så Partner har nok WD1797"

### 3. Markér usikre påstande eksplicit

Hvis jeg ikke kan verificere en påstand **lige nu**, skal den markeres:
- `[G]` (gættet) i dokumenter
- "formodentlig", "ukendt", "[uafklaret]" i PROGRESS-entries
- Aldrig skrive den som kendsgerning når den er inferens

### 4. Hold igen når jeg er i tvivl

Hvis jeg finder noget mystisk (ukendte porte, uforklarede adfærdsmønstre), skal jeg:
- Stoppe og spørge (ask_user) frem for at gætte
- Eller skrive "[uafklaret]" og fortsætte med andre dele af opgaven
- Aldrig "fake it till I make it" med usikre påstande

## Fremadrettet adfærd

1. **Læs kilden først** — `hardware.inc`, `xios.inc`, `crtdata.asm` og lignende scannes efter konstanter før jeg tolker binære mønstre
2. **Brug guide/PDF-opslag** når jeg ser hardware-identifikationer
3. **Tidsbudget pr. påstand**: hvis en påstand ikke kan verificeres med under ~10 minutters arbejde, markeres den som [uafklaret] i stedet for at gættes
4. **Kvalitets-tjek før levering**: læs mine egne dokumenter igennem og spyg mig selv "ville jeg stole på denne påstand?" — hvis nej, markér den

## Referencer

- `scratch/rc759-xios/partner-build/function_map.md` — indeholder FF50-korrektion
- `scratch/rc759-xios/partner-build/module_region_map.md` — indeholder FF50-korrektion
- PROGRESS.md entry #28 — registrerer læren

## Afventende: foreslået canonical AGENTS.md-tilføjelse (2026-12-16)

Læringen er cross-project og burde promotes til ravn/AGENTS.md (canonical
først, derefter spejles til de tre lokale mirrors). Forslag udkastet og
præsenteret for @ravn 2026-12-16; afgørelse udskudt da brugeren var
fraværende og canonical-push kræver eksplicit godkendelse:

> **Slow is the default speed.** Before labelling anything (a port, a chip,
> a byte pattern), search for an existing definition first — grep the
> sources, check the hardware include/docs — before inferring behaviour. If
> a label can't be verified, write "[unverified — inferred from X]" rather
> than stating it as fact. (2026-12-16 FF50 incident: a port was mislabelled
> "SCSI" when the authoritative definition was one grep away.)

Beslutningsmuligheder: (a) canonical + alle 3 mirrors, (b) kun mirrors,
(c) lade være — memory-noden er nok. Ingen af delene er udført endnu.
