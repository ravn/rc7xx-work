# Merge-differing: falsk-ven def-parring (lesson, 2026-12-18) [V]

**Kontekst:** RC750 v4.3+v6.0 mergede til fælles basismoduler med
`IF RC750_V60`/ELSE/ENDIF-regioner (§12.14 i
`tasks/rc759-bootprom/variants/rc750-4.3-extraction.md`). Generatoren
(`tools/gen_rc750_base.py`) differ'er de to versioners moduler via en
linjemaske (4-hex-offsets og `Lxxxx`-labels maskes væk) +
`SequenceMatcher(autojunk=False)`.

**Problemet:** Alle bare def-linjer (`Lxxxx:`) masker til samme token
`L####:` uanset labelnavn. Når en v6.0-only-blok starter med en def,
kan SequenceMatcher parre v4.3-def'en D43 med v6.0-def'en D60 for den
v6.0-only-blok — **falsk ven** — fordi de masker ens og står ved siden
af hinanden i mask-sekvensen. Den sande modstykke til D43 er insert-
blokkens **sidste** def D60': den står umiddelbart før den samme
mask-ejede brødtekst, præcis som D43 gør i v4.3.

**Symptomet:** Den delte def D43 lander på D60's v6.0-position, og
delte v4.3-tekst-referencer (`CALL D43` på en delt linje) binder til
forkert adresse i v6.0-viewet. Få byte — kun displacements —
divergerer fra PROM; alle instruktions-bytes og alle andre offsets er
identiske (streamen er alignet). Let at misline mod forkerte kandidater.

**Fix — `rebind_def_inserts` post-pass** (kører før emit-loopet, så
equal-grenen aldrig ser def-paret): når et `equal` slutter med et
bare-def-par (D43≠D60) og det følgende `insert` slutter med en bare
def D60':
1. `equal` krymper (def-paret ud af den delte blok),
2. D60 + insert-minus-D60' bliver en IF-region (v6.0-only-blokken),
3. D43 emits som delt def efter ENDIF — præcis hvor D60' stod
   (begge 0-byte def-linjer, så ingen adresse ændrer sig i noget view),
4. alias D60'->D43 registreres (v6.0-referencer til D60' omskrives),
5. det gamle parings-alias D60->D43 registreres **IKKE** (D60 beholder
   sin egen IF-def og skal bevare navnet).

Transformationen er positionsbevarende i begge view: v43-view springer
IF-regioner (D43 uændret), v60-view får D60 på IF-head (samme
stream-position som den oprindelige equal-slut) og D43 efter ENDIF.

**Generel regel:** Bare defs er ikke pålidelige ankerpunkter i
maske-baseret kilde-differing. Verificer eventuelle parrede defs mod
brødteksten (det næste equal skal starte umiddelbart efter i begge
versioner), og kør altid et byte-orakel per build-view — en maske-diff
alene er ikke nok.

**Verifikation [V]:** Fx to forekomster i RC750-code (L5672/L57EE/
L57F1 delay-trampoline + L5D55/L5F12/L6369 data-edit-routine); fix
fik de sidste 5 v6.0-mismatch-byte (displacements @0x575D/0x57B2/
0x5802 + CALL @0x68A9). Efter fix: v4.3 731d2f46 + v6.0 32d220c0
begge byte-eksakte; RC759 3a777d56 uændret.