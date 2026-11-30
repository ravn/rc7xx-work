# Tal ALTID dansk — aldrig norsk/nynorsk

**Regel:** Alle svar til @ravn skrives på **dansk**. Tekniske termer må gerne
stå på engelsk; sætningsprosaen skal være dansk.

**Hvorfor:** Brugeren skrev 2026-11-25: `fakta:  Altid tale dansk`. Sprogfejl
koster lesetid og tillit, og hele workspacen (ordrer, filnavn, dokumenter) er
dansk, så svarene hører hjemme i samme sprog.

**Fejlen der skete:** Under RC759-bootprom-arbejdet (asm86-porten) gled
svarene over i nynorsk: *ikkje, difor, måle, ulikt, fylgjer, kjelde,
føresetnad, systerkjernene, køyr*.

**Mekanisme (vigtig for at undgå gentagelse):** kodeidentifikatorer og
kommentarer i netop disse filer er skrevet med norske ord (`kjelde`, `taeller`,
`ikkje`, `setning`), og prosaen følger efter identifikatorerne. Modgift: skriv
prosaen uafhængigt af identifikatorerne — tjæk særlig for `ikkje`, `difor`,
`måle`/`meir`, `kjelde`, `køyr`, `fylgjer`, `ulikt` i sætninger uden for
kodeblokke.

**Korrekt dansk:** ikke, derfor, måle, kilde, forudsætning, søster-PROM'er,
kør, følger, forskellige.

**Anvendelse:** hver eneste besked i denne workspace. Eksisterende
kodeidentifikatorer og -kommentarer ændres ikke retroaktivt — reglen gælder
prosaen.

**Udvidelse 2026-11-30 — reglen gælder også den prosa jeg SKRIVER ned, ikke kun
svarene.** En egenforfattet minnenode blev committet med norske ord og to
utilsigtede CJK-tegn midt i brødteksten. Modgift — kør skannen før commit af
enhver dansk prosa-fil:

```
python3 -c "import re,sys; s=open(sys.argv[1],encoding='utf-8').read();
print('ikke-latin:',sorted({c for c in s if ord(c)>0x24F}));
[print('nynorsk:',w) for w in ['ikkje','frå','difor','kjelde','køyr','fylgjer','ulikt','meir'] if w in s]" \
  tasks/memory/<noden>.md
```
