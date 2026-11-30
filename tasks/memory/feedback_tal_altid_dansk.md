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
