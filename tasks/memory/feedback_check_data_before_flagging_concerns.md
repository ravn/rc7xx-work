---
name: feedback_check_data_before_flagging_concerns
description: Flag ikke en bekymring som "udestående" uden først at have tjekket de konkrete tal eller fakta der gør den (u)gyldig.
metadata:
  type: feedback
---

**Regel:** Når jeg overvejer at flagge noget som "dette kan blive
diskuteret" eller "dette kræver forsvar" i en plan, så TJEK dataene
FØRST. Hvis dataene viser at bekymringen er grundløs, så nævn den slet
ikke — ikke engang som "se, jeg tjekkede og det var fint". Skriv kun
om reelle udeståender.

**Why:** 2026-12-06 flaggede jeg `cstartcpm.asm` (120 linjer) som
mulig diskussionspunkt i upstream-planen, med henvisning til at
jmalak foretrækker C over asm. Brugeren spurgte: "hvorfor synes du
den er for stor?". Jeg kiggede for første gang på faktiske peer-tal:
cstartcpm er 3.-mindste af 10 crt0'er i træet (os2_32=63, wnt=66,
cpm=120, os2_16=173, qnx=191, win16=338, win32=426, dos386=433,
dos086=542, rdos=611). Den sidder i konventionel sti med konventionelt
navn. Der var intet at forsvare — flagget var baseret på
overgeneralisering af en jmalak-kommentar der handlede om NY
funktionalitet i C, ikke om målspecifik startup-asm.

**How to apply:**
- Før jeg skriver "udestående uvished", "kan blive diskuteret",
  "kræver forsvar": kør det konkrete tjek (grep peer-størrelser, læs
  præcedens-PR'en, tjek om filen matcher convention).
- Hvis tjekket viser grundløshed: slet flagget, ikke nedtone det.
  Overforsigtig retorik stjæler reviewer-opmærksomhed fra reelle
  risici.
- Grænsetilfældet "data er tvetydig" er OK at flagge — men nævn
  dataen eksplicit så læser kan vurdere.
- Særligt relevant i upstream-planer hvor "sikker at flagge alt" kan
  virke ansvarligt men faktisk sænker kvaliteten af risikoanalysen.
