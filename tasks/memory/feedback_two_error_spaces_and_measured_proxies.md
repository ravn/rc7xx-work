---
name: two-error-spaces-and-measured-proxies
description: For generator/orakel-arbejde: adskil de to fejlrum (kan vaerketojet skrive formen? er vaerdierne rigtige?), validér status-praemisser foer du bygger paa dem, og brug ikke vaerketojets eget nej som bevis for at formen er umulig
metadata:
  type: feedback
---

To læring fra RC759-boot-PROM-porten (2026-11-30), da brugeren spurgte "hvorfor var
dette svært, hvordan skulle jeg have instrueret dig".

**1. Der var to adskilte fejlrum, og det ene skjulte det andet.** (a) kan ASM86 i det
hele tage formen? (b) er de vaerdier min generator slår op (labeler, EQU) korrekte?
Et `DB`-fald kopierer PROM-bytene direkte og gør derfor fejl i (b) **fuldstaendigt
usynlige**. Da jeg endelig lavede et fald om til en rigtig instruktion, eksploderede
(b): 21 DATA-labeler havde adresser fra en drivende tæller, og
`diag_test_jump_table` stod som 2374h mod det korrekte 262Dh.

Regel: **kræv at oraklet kan skille de to fejlrum, foer du fjerner et fald.** Hvis
et fald kan maskere en hel klasse, er oraklet ikke et orakel for den klasse.

**2. Et talt tal er en proxy, ikke et maal.** "Faerre DB-saetninger" var en darlig
proxy, fordi DB er den *korrekte* løsning for data. Den meningsfulde præmis er per
byte: `DB` skal vaere **data** ELLER have en **maalt** begrundelse for at
vaerketojet ikke kan skrive den (ERROR NO fra den faktiske assembler).

**3. Et modtilbud er ikke en dommer.** Capstone (uafhængig dekoder) brugte jeg
korrekt til at falsificere min egen tese — men forkert til at forkaste ASM86s eget
svar. At ASM86 giver E21 paa `FF /3` betyder ikke at ASM86 er forkert; det betyder
at formen ikke findes i den, og PROM skal genereres af ASM86.

**4. Validér status-praemissen foer du bygger videre paa den.** Memory-noden paastod
"kun eet DB-fald tilbage"; det var falsificeret (11 fald, 133 byte). Jeg brugte tid
paa at forklare de 10 "nye" fald i stedet for at maale dem foerst.

**Saaledes instruerer du det bedre (én linje pr. punkt):**
- "For hver DB-byte: begrad den som data ELLER vis ERROR NO der beviser at ASM86 ikke
  kan skrive den. Ingen fald uden bevis."
- "Oraklet skal kunne fange en forkert label-vaerdi — vis mig at det kan, foer du
  omskriver noget."
- "Mal vaerketojets dialekt faerdig (tabel over PROMs instruktionssynder mod hvad det
  magter) foer du aendrer enkoderen."
- "Den assembler der skal generere produktet er dommeren; capstone er kun modtilbud."
- "Genmal de tal og paastande du bygger videre paa — incl. dem i memory."
