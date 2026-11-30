---
name: feedback_statistical_classifiers_and_vacuous_agreement
description: Regler for data/code-klassifikation af ROM-billeder: "intetsigende kode" er ofte data, fravær af kode-markører er IKKE bevis for data, ureagerede måltal = død målevej, og zip() over en for kort skive giver falsk enighed.
metadata:
  type: feedback
---

2026-11-30. Opsamlet under RC759/RC750 PROM-arbejdet
(`tasks/rc759-bootprom/tools/disassemble_rom.py`, `reference_rc759_rom_variants_2026_11_30`).
De fire faldgruber kostede alle rework; hver har en konkret regel.

## 1. Intetsigende kode kan være datablokke (brugerens indsigelse)

**Symptom**: et dekodet DOM-område der ser ud som kode, men er en tabel.
**Årsag**: nåbarhedsscannen seedes af 16-bit pointer-gæt. Et dataord som
`0x7F88` PÅKALDER koden på EPROM-toppunktet — gættet ser perfekt ud og er forkert.
**Regel**: skeln altid mellem `R` (nået fra resetvektoren, bevis) og `P`
(nået fra et pointer-gæt, gæt). Et `P`-område er aldrig "kode" i rapporten; det er
UKLAR. Fjern DOM-sidens "kode"-tekst for P-dom.

## 2. Fravær af kode-markører er IKKE bevis for data

**Symptom**: `0x6350-0x644F` klassificeret som DATA med `CTRL=0%`. Det er en
BSS-nullingsrutine: `MOV AX,0100h / MOV [00F6h],AX / MOV WORD [00FEh],0000h`,
hvor den gentagne 0000-immediate giver `top=42%`.
**Årsag**: `CTRL`-betingelsen er ensidig — straight-line init-kode har ingen
grene. `distinct=0.77` modsagde allerede DATA-afgørelsen (reelle tabeller lå på
0.17-0.46).
**Regel**: en DATA-dom skal hvile på POSITIV data-adfærd (høj `ff`, `ascii`,
`top`, lav `mov`/`memMOV`), aldrig på "ingen grene". Den konkrete modvægt der
skilte dem ad var `memMOV` = andel MOV med minneoperand: **0.00 i alle seks
håndverificerede dataområder**, 0.33-0.82 i kode. Mål en markør før du regler på
den — `io` og `one` blev forkastet netop fordi de ikke skilte (0.03-0.23 data
mod 0.15-0.23 kode).

## 3. Ureagerede måltal = død målevej

**Symptom**: tre nye regler tilføjet; selftest-tallene ændrede sig **ikke med ét
ciffer** (86.5/6.5/7.0).
**Årsag**: `rfrac = instr/byte` — enhedsfejl (instruktioner pr. byte, aldrig over
~0.35), så `rfrac >= 0.45` var ubar. Reglen kunne aldrig fyre.
**Regel**: hvis tal ikke flytter sig efter en ændring, mistæ målingen før
modellen. Udskriv nøglen i `why`-strengen og verificér med én håndberegnet blok.
Enheds-tjek (tællinger vs byte, procenter vs frekvens) er det første sted at kigge.

## 4. `zip()` over en for kort skive = falsk enighed

**Symptom**: regionværktøjet meldte "0 byte afviger" (IDENT) for hele det øverste
16 KB i en PROM der kun er 16 KB — `d[0x4000:0x4400]` er en TOM skive, og
`zip(seg, b'')` afleverer nul sammenligninger, hvilket opfylder "ingen forskelle"
tomt.
**Årsag**: sammenligningen fik aldrig fat i virkeligheden; den var selvbekræftende.
Samme klasse som den cirkulære oracle i AGENTS.md ("alle builds EnIGE" beviser
ikke rigtighed).
**Regel**: sammenlign med eksplicitte grænser (`len(d) - start < size` ->
UDENFOR), og kræv at en region er ikke-triviel (>=16 byte, >2 distinkte byte)
før der identificeres som IDENT. Samme gælder "100% DATA"-meldinger over hele
16 KB FF-padding — det er reelt en TOM-region, ikke data.

## Generelt om klassifikatorer

Justér tærskler fra målte fordelinger (histogram af `ctrl` pr. 48-byte blok over
hele ROMmen), aldrig fra én enkelt blok du netop kigger på. Behold et oracle og
lad det fejlkode (`--selftest` returnerer exit 1); udskriv de tvivlsomme tilfælde
med deres statistik frem for at undertrykke dem — 2.4% menneskeligt arbejde er
billigere end en klassifikator der er 100% sikker og 97% rigtig.

Relateret: `reference_rc759_rom_variants_2026_11_30`, `reference_rc759_bootprom_re`.
