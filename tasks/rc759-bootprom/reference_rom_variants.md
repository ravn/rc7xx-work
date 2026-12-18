# RC759/RC750 PROM-varianter — slægtskab, identitet og genotype

Referencedokument for de PROM-billeder, rc700.dk/software.php udgiver, med henblik
på at gentage det reverse-engineering-arbejde, der allerede er gjort for
RC759 Boot PROM v2.1 (`reference_piccoline_bootprom.md`).

Kilder til værktøj: `tools/compare_roms.py` (identitet, diff, strenge, regioner)
og `tools/disassemble_rom.py` (generisk 8086-dekodning med data/code-klassifikator).
Alle tal nedenfor er **målt** med disse værktøjer 2026-11-30, ikke estimeret.

Mærkning: **[V]** = verificeret ved måling/kørsel i denne omgang.
**[G]** = gæt/hipotese, endnu ikke efterprøvet.

---

## 1. Inventar og identitet [V]

CRC og størrelser er verificeret ved indlæsning (`compare_roms.py load()` afviser
ved afvigelse), og filerne er downloadet fra rc700.dk. `mame/roms/` er gitignored,
så tabellen HER er den durable reference — uden den kan billederne ikke genskabes.

| Nøgle | Fil | B | crc32 | EPROM-par | Bemærkning |
|---|---|---|---|---|---|
| `rc759-1-2.1` | `rc759-1-2.1.rom` | 32768 | `3a777d56` | ROA956 (hi) + ROA955 (lo) | Allerede RE (Piccoline I, v2.1) |
| `rc759-1-5.1` | `rc759-1-5.1.rom` | 32768 | `e1d53845` | ROB612 + ROB611 | Piccoline I, nyeste |
| `rc759-2-4.0` | `rc759-2-4.0.rom` | 32768 | `d3cb752a` | ROB553 + ROB552 | Piccoline II (8 MHz) |
| `rc759-2-5.1` | `rc759-2-5.1.rom` | 32768 | `00a31948` | ROB614 + ROB613 | Piccoline II, nyeste |
| `rc750-6.0` | `RC750_ROM_v6.0-ROE114-ROE115.rom` | 32768 | `32d220c0` | ROE114 + ROE115 | RC750 forgænger; MAME-romdef `rc750v6` tilføjet 2026-12-16 (lineær 32 KB, ikke byte-plane-par) |
| `rod398-test` | `rc759-test.rom` | **16384** | `37bb9bf8` | ROD398 | Kun den ene halvdel; ubrugelig alene; ikke committet, men genskabelig fra `ROD398.bin` |
| `rod398` | `ROD398.bin` | **16384** | `37bb9bf8` | ROD398 (lige/lav plan) | RC750 v4.3-diagnostik; committet 2026-12-17 (herkomst ikke dokumenteret) |
| `rod399` | `ROD399.bin` | **16384** | `53c8b085` | ROD399 (ulige/høj plan) | Som rod398; fandtes i én kopi paa disk foer arkivering |
| `rc750-4.3` | `RC750_V4.3-linear_ROD398-ROD399.rom` | 32768 | `731d2f46` | ROD398 + ROD399 (interleave) | Lineær rekonstruktion; grundlag for `variants/rc750-4.3.asm` + extraction-doc |

Hentestier: `https://rc700.dk/software` under `RC759_ROM_v1-2.1_ROA956-ROA955/`,
`RC759_ROM_v1-5.1_ROB612-ROB611/`, `RC759_ROM_v2-4.0_ROB553-ROB552/`,
`RC759_ROM_v2-5.1_ROB614-ROB613/`, `RC750_ROM_v6.0_ROE114-ROE115/`.

**Provenans [V], målt 2026-11-30**: alle fire RC759-billeder er genhentet fra
rc700.dk og er **byte-identiske** med filerne i `mame/roms/rc759/` — parvis
SHA1-tjek: `a8592d61…` (1-2.1), `902dc5ce…` (1-5.1), `f50afe5d…` (2-4.0),
`23c4473c…` (2-5.1). Konsekvens: **rc700.dk's `RC759_ROM_v1-2.1_ROA956-ROA955`
ER netop det billede, `rc759_bootloader_v2.1.asm` er dissekteret fra**. Ingen af
de øvrige PROM'e er identiske med det; alle seks billeder har indbyrdes
forskellig SHA1. RC750 v6.0's SHA1 er nu også målt:
`79bcb71f1ef56fd5b7ee0c89d62665a240d63248` (var ukendt i registeret).
Oraklet er `compare_roms.py provenans`, som sammenligner MAME-kopien med arkiv-kopien
byte for byte og bevidst melder `KUN ÉN KOPY` frem for `IDENTISK`, når der kun findes
én fysisk fil (par-tjekket ville være cirkulært) — så checkses den ene kopi mod
registerets SHA1 i stedet.

**Arkiv [V]**: downloadene er commitet under `roms/` med rc700.dk's egne filnavne
(5 × 32 KB), så corpus'et følger git og ikke afhænger af det gitignored `mame/roms/`.
`roms/MANIFEST.md` er genereret fra registret (`compare_roms.py manifest --skriv`), og
alle værktøjer falder tilbage til arkivet, når MAME-træet mangler (verificeret med en
falsk workspacerod, `RC7XX_ROOT`). `compare_roms.py hent` downloader manglende filer og
verificerer crc32+sha1 før skriv. Siden 2026-12-17 er også de tre lokale v4.3-artefakter
(`ROD398.bin`, `ROD399.bin`, den lineære rekonstruktion) committet under `roms/` —
`locate_download` faldt tilbage på `entry["file"]` for kilde-/løse entries, så de også findes
på en frisk clone.

**Advarsel om `rod398-test`** [V]: billedet er 16 KB, ikke 32 KB. ethvert
sammenligningsudtryk, der skiver på et interval over 0x4000, får en TOM skive.
Det fik regionværktøjet til at melde "0 byte afviger" for hele det øverste 16 KB
— en vakuum-sandhed af samme type som en cirkulær oracle. Værktøjet rapporterer
nu `UDENFOR` i stedet. Påstanden i ROM-registeret om at filen er "identisk med
RC750 lav-byte EPROM" er nu **[V]** (2026-12-17): `rc759-test.rom` er byte-identisk
med `ROD398.bin` (crc32 `37bb9bf8` + SHA1 `bc9ea2fa…` ens). At den aldrig matchede
`rc750-6.0` (hvken af `[:0x4000]`, `[0x4000:]`, `[0::2]`, `[1::2]`) er forventet:
v6.0 er et andet EPROM-sæt (ROE114/115), ikke ROD398/399's.

**RC750 v4.3 [V]**: `ROD398.bin` (lige plan) + `ROD399.bin` (ulige plan) er
diagnostik-ROM'en "RC750 *** TEST, V.4.3 ***" med snooper — den booter dog helt til
CP/M `A>` (snapshot-bevist, `project_rc750_partner_boot_bringup.md`). Den lineære
32 KB-rekonstruktion `rc750-4.3` opfylder `linear[0::2] == ROD398` og
`linear[1::2] == ROD399` (verificeret 2026-12-17); reset-vektor @0x7FF0 =
`FA EA 00 00 F8 FF`. RE-status: statistisk dekoding `variants/rc750-4.3.asm`
(14524 linjer, 52,2 % dækning) + `variants/rc750-4.3-extraction.md` (§1-12:
NVM-protokol, to-checksum, FDC/DMA, backend-chip, 8259A, alle 69 regioner deodet);
ikke byte-eksakt. Produktions-boot-ROM'en for RC750 findes ikke i corpus'et
(dokumenteret gap — `tasks/rc75x-ccpm/plan-partner-hardware-re-2026-12-16.md`:118).

---

## 2. Parvis byte-diff (32 KB = 0x8000 byte) [V]

| Par | forskellige byte | % |
|---|---|---|
| `rc759-1-5.1` vs `rc759-2-5.1` | **5** | 0.02 |
| `rc759-2-4.0` vs `rc759-2-5.1` | 685 | 2.09 |
| `rc759-1-5.1` vs `rc759-2-4.0` | 689 | 2.10 |
| `rc759-1-2.1` vs alle RC759-5.1/4.0 | 30147–30166 | ~92.0 |
| `rc759-1-2.1` vs `rc750-6.0` | 30705 | 93.70 |
| 5.1/4.0-familien vs `rc750-6.0` | 32020 | 97.72 |

**Tolking [V]**: der er to slægtslinjer. (1) 5.1/4.0-familien er næsten identisk
indbyrdes — 1-5.1 og 2-5.1 adskilles af 5 byte. (2) v2.1 står alene: 92% af
billedet er forskelligt fra resten, på trods af at v2.1 er samme maskinfamilie.

---

## 3. Region-genfinding: hvad der faktisk er arvet [V]

`compare_roms.py regions` tager de 22 håndverificerede v2.1-regioner og søger
deres indhold i alle andre PROM'e **uanset offset** (256-byte chunk, hele ROMmen
gennem søges). Rapport gemt i `variants/regions-vs-v2.1.txt`.

Resultat pr. PROM (af 22 regioner; TRIVIEL = tom region, tælles ikke):

| PROM | IDENT | FORSKYD | DELVIS | FRAVAER |
|---|---|---|---|---|
| `rc759-1-5.1` | 1 | 3 | 3 | 12 |
| `rc759-2-4.0` | 1 | 3 | 3 | 12 |
| `rc759-2-5.1` | 1 | 3 | 3 | 12 |
| `rc750-6.0` | 0 | 2 | 0 | 17 |
| `rod398-test` | 0 | 0 | 0 | 16 |

Enkeltresultater der betyder noget:

* **Ikon-defs (009Eh-01DCh)** og **60 Hz-tegnekort (0B8Dh-2161h)**: byte-identiske
  i hele 5.1/4.0-familien, men **forskydt -3 byte** (-> 009Bh og 0B8Ah). Alle
  chunk findes altså, de ligger bare 3 byte tidligere.
* **50 Hz-tegnekort (01DDh-0B8Ch)**: **10/10 chunk identisk**, forskydning -3 B
  (-> 01DAh). Omraadet faaettes kun til 21/22 chunk for 60 Hz-delen, og de manglende
  chunk er IKKE strukturelle: byte-for-byte maaling viser at hele regionen 0B8Dh-2161h
  afviger med **ialt 9 byte** ved -3 B forskydning. Alle ni sidder i **post 6, kode 07h**,
  hvor v2.1 har en tom glyf og familien en hul kasse (`7E 42 42 42 42 42 42 42 7E`).
  Styrtegnspaefikset (01h-1Fh) er til stede i alle fire PROM'e. De to tidligere "DELVIS"-
  meldinger (11/12 og 21/22) var altsaa en folge af de *forkerte* regionsgraenser i
  `V21_REGIONS` plus een enkelt glyf, ikke af at fonte er udskiftet.
* **Glyf 07h løst med betinget assembler** (2026-12-18): den ene glyf er nu
  `IF RC759_NEWER_FONT / ELSE / ENDIF` i `uasm/fontdata.a86` (EQU-flag, default
  **0** = v2.1's tomme glyf). Begge grene målt mod rigtige PROM-bytes [V]:
  default = orakel BYTE-EKSAK (3a777d56); EQU **1** = hele fontregionen
  009Eh-2161h (8388 B) **byte-identisk** med alle tre nyere PROMs ved -3 B
  forskydning -- glyfen var altså den eneste font-afvigelse i hele regionen.
  Bemærk: denne UASM v2.60-build lader hverken `IFDEF` se `-D`-makroer eller
  `-Fi`-tvingede includes (begge testet ineffective); flaget er derfor en
  in-file EQU.
* **KODE (3844h-7A2Ch)**: **0/66 chunk genfindes nogen steder** i nogen PROM.
  16517 af 16873 byte afviger på samme offset.
* **82730-initblokke, scancode-tabel, IVT-prototype, bannere, selftest-menu,
  net-konfig**: intet chunk genfundet i 5.1/4.0 — indholdet er skiftet eller
  omnummereret, ikke blot flyttet.
* **RC750 v6.0**: `POST-beskeder` (118 B) og `snooper-tekster` (193 B) findes
  byte-identiske andre steder i billedet (hhv. 048Fh og 0595h) — de to linjer
  deler altså tekst-indhold, selv om hele layoutet er forskelligt.
* **RC750's tegntabel** (2026-12-18): v4.3 og v6.0 har **byte-identiske
  tabeller på samme offset** (ROM 007Fh-0426h, 936 B; 55 glyph-poster
  `[tegnkode][16 rækkebytes]` + 00h-terminator; 26 store bogstaver, 10
  cifre, 11 interpunktions-, 8 special-tegn 80h-93h, ingen små bogstaver)
  -- udtrukket til den fælles include `uasm/rc750_font_table.a86`.
  Designet er **anderledes** end RC759's DK710/DK914: 0 af 47 fælles
  tegnkoder mod v2.1's 60 Hz-tabel matcher ved nogen lodret forskydning
  (-6..+6 rækker), og 48-byte-vinduessøgningen finder ingen vinduer af
  nogen af de to v2.1-fonte i RC750-ROM'erne. Font-data kan altså **ikke**
  deles på tværs af maskinfamilierne -- heller ikke logisk. [V]

**Konklusion [V]**: brugeren havde ret i at PROM'erne ligner hinanden, men
ligheden sidder i *data-assets* (fonte, ikoner, POST-/snooper-tekster), ikke i
koden. Mellem v2.1 og 5.1-familien er data genbrugt (med -3 byte forskubning),
mens koden er skrevet om så grundigt, at ikke ét 256-byte-afsnit er genbrugt
uændret.

### 3.1 "Hvilken PROM ligner v2.1 mest?" — indholds-overlap [V], målt 2026-11-30

Rå byte-diff på samme offset er et **forkert mål** til det spørgsmål: de arvede
data-regioner ligger forskudt -3 B (og -4 B for snooper-tekster), så ethvert
fast offset tæller identisk indhold som forskelligt. Det rigtige mål er
*indholds-overlap*: hvor mange af v2.1's vinduer genfindes i det andet billede,
uanset offset. Vinduer hvor alle byte er ens (00/FF-padding) er fratrukket, ellers
består målingen af sig selv.

| PROM | DATA 0000h-3843h | KODE 3844h-7A2Ch |
|---|---|---|
| `rc759-1-5.1` | **163/225 (72,4%)** | 17/263 (6,5%) |
| `rc759-2-4.0` | **163/225 (72,4%)** | 17/263 (6,5%) |
| `rc759-2-5.1` | **163/225 (72,4%)** | 17/263 (6,5%) |
| `rc750-6.0` | 16/225 (7,1%) | 10/263 (3,8%) |

Svar: **de tre RC759-søskende er nøjagtig lige nære** — ingen af dem er "den
mest lignende". Rå-diff'en udpeger `rc759-2-4.0` med 30147 mod 30166 byte (19 byte
bedre), men den margin er ren støj: ved indholdsmålet er alle tre identiske på
både data og kode. `rc750-6.0` er entydigt fjernest (7,1% / 3,8%).

Målingen er et værktøj: `compare_roms.py overlap`. Den udskriver selv en positiv
kontrol — `TJEK-50Hz` er 50 Hz-tegnekortet, som vi VED er genbrugt, og som derfor
SKAL måles til 100%. Målt: **38/38 vinduer = 100,0%** for alle tre søskende,
**0/38** for `rc750-6.0` og `rod398-test`. Kontrollens diskrimination er det, der
gør de to andre kolonner tolkbare; uden den kunne 72,4% være et mål der bare slog
op i det meste.

Præcisering af "0/66 chunk" ovenfor [V]: målt med **256-byte** vinduer findes intet,
men med **64-byte** vinduer genfindes 17 kodevinduer (~1 KB, 6,5%). Fællesmængden af
kode eksisterer altså, kun i striber under 256 B — [G] korte fælles undertrutiner,
ikke genbrugte moduler.

**Praktisk følge [V]**: spørgsmålet "hvilken søskend-PROM skal dissekeres?" er galt
stillet — de tre er én familie (`1-5.1` vs `2-5.1` = **5 byte**, mod `2-4.0` = 689
byte), så ét dissekeringsarbejde dækker næsten alle tre. Familien er desuden
*ubeværet* af v2.1's omskrivning: kun 6,5% af v2.1's kodevinduer optræder i dem, så
det eksisterende `rc759_bootloader_v2.1.asm` overfører **ikke** på familien. Valgt
representant: `rc759-2-5.1` (nyest i det 5-byte-par; `2-4.0`'s 689-byte delta kan
gennemgås bagefter).

**Hvorfor det er det nyttige fund**: en region der er byte-identisk med en
håndverificeret v2.1-region, arver navnet gratis. Det er billigere og mere
pålideligt end statistik, og det er samtidig en konsistens-orakel for
klassifikatoren: en v2.1-DATA-region der er identisk et andet sted, må også være
DATA dér.

---

## 4. Piccoline I vs II [V for deltas, G for betydning]

De 5 byte der adskiller `rc759-1-5.1` (Piccoline I) fra `rc759-2-5.1`
(Piccoline II):

* fil 0x0001: `1e` -> `5e`
* fil 0x3D53-0x3D59: `90 00 50 00 b0 00 30` -> `c0 00 90 00 c0 00 70`
  = fire 16-bit konstanter: 0090/0050/00B0/0030 -> 00C0/0090/00C0/0070

**[G]** De fire konstanter er formodentlig CPU-/CRT-tidsgiverværdier
(8 MHz vs den langsommere Piccoline I), fordi netop PICCOLINE II ifølge
rc700.dk er 8 MHz-udgaven. Ikke bekræftet: ingen af konstanterne er endnu
sporet til den kode, der skriver dem til en port. *Det er den åbnede
nøste at followe* — find skrive-adressen, og betydningen er aflåst.

---

## 5. RC750 v6.0 [V for struktur, G for indhold]

* Resetvektor i filens sidste 16 byte: `FA EA 00 00 F8 FF 01 FF ...` = CLI,
  JMPF F800:0000. RC759's v2.1 har `FA EA 08 00 F8 FF` (CLI, JMPF FFF8:0008).
  Samme skabelon, anden entry — [V].
* Filen er et lineært 32 KB-billede (ikke byte-interleaved): [V] via
  resetvektoren, den sammenhængende dekodning og læsbare strenge. MAME's
  `rc750.cpp` bruger derimod `ROM_LOAD16_BYTE` på EPROM-parret i rom-definitionen
  — det gælder de to separate 16 KB-EPROMe, ikke denne fil. At filen er
  deinterleveret fra fabrikken er **[G]** (intet kildedokument er læst).
* Klassifikatorens profil: KODE 19360 B, DATA 6000 B, TOM 5808 B, UKLAR 1600 B
  — dvs. RC750-billedet er langt fra fuldt brændt. [V]
* Indeholder en snooper-monitor og NET/NDOS-fejltekster (41–47 strenge) og
  unikke tekster som `$BAD FILE HEADER`, `$V24 DOWNLINE LOAD ABORTED`,
  `LOADMEDIUM: DRIVE BAD FILE HEADER IN FILE: CCPM.SYS`. [V for strengene]
  **[G]** at de tre nævnte hører til en downline-load-bootloader.
* **2026-12-16:** billedet har nu en MAME-definition: `rc750v6` (ny `ROM_START` +
  `COMP` i rc750.cpp, almindelig `ROM_LOAD` 0x8000 med CRC(32d220c0) — modsat
  v4.3-parrets `ROM_LOAD16_BYTE`). Boot-testet A/B mod v4.3 (sam disk, frisk og
  rig NVM): alle grene stopper i POST med error_code 0x48 — halten er altså
  hverken ROM-version- eller NVM-tilstandsspecifik. Detaljer i
  `project_rc750_partner_boot_bringup.md` (2026-12-16) og PROGRESS #27.

---

## 6. Klassifikatorens målte præcision (v2.1 som oracle) [V]

`disassemble_rom.py --selftest rc759-1-2.1` (krav i `V21_ORACLE`):

| Område | Forventet | Målt | Farlig fejl |
|---|---|---|---|
| 0000h-383Fh | DATA | 95.3% | 2.4% som KODE |
| 3844h-7A2Ch | KODE | 90.7% | 2.4% som DATA |
| 7A2Dh-7F7Fh | TOM | 99.8% | 0.2% |
| 7F88h-7FDFh | KODE (reset-stub) | 100.0% | 0.0% |

Delområder: PAL-font 89.6%, NTSC-font 95.0%, IVT-prototype 92.9%,
periferi-/FDC-tabeller 99.3% DATA.

Reset-stubbens dekodning er linje-for-linje identisk med den håndskrevne
`rc759_bootloader_v2.1.asm` (samme mnemonics og raw bytes; kun symbolske navne
som `io_i186_umcs` mangler, fordi det generiske værktøj ingen symboltabel har).

De resterende ~2,4% "farlige" tilfælde pr. vej er bevidst **overladt til
mennesket**: `map.txt` udskriver dem med alle statistikker, så en læser kan
afgøre dem. Eksempel: øer midt i koden med `MOV=48-68% CTRL=0%` — det kan være
hop-tabeller eller straight-line initialisering, og ingen måling skilt dem
adskilt uden at kende svaret på forhånd.

---

## 7. Målt-metoden (genopskrift)

```sh
# Kbarer fra enhver cwd (roden udledes fra filplaceringen; RC7XX_ROOT overstyrer).
# Dekoderen libdis86.dylib ligger i tools/ (DIS86_LIB kan overstyre).
python3 tasks/rc759-bootprom/tools/compare_roms.py ident
python3 tasks/rc759-bootprom/tools/compare_roms.py matrix
python3 tasks/rc759-bootprom/tools/compare_roms.py regions          # slægtskab
python3 tasks/rc759-bootprom/tools/compare_roms.py overlap          # "hvem ligner v2.1 mest?" (§3.1)
python3 tasks/rc759-bootprom/tools/compare_roms.py diff rc759-1-5.1 rc759-2-5.1
python3 tasks/rc759-bootprom/tools/disassemble_rom.py --selftest rc759-1-2.1
for k in rc759-1-2.1 rc759-1-5.1 rc759-2-4.0 rc759-2-5.1 rc750-6.0; do
  python3 tasks/rc759-bootprom/tools/disassemble_rom.py $k
done
```

Output i `variants/*.asm` (fuld dekodning med `R`/`P`-mærkning og hexdump for
DATA) og `variants/*.map.txt` (domfordeling + kandidatrækker til håndgængelse).
Kørsel er deterministisk: genkørsel gav byte-identiske filer [V].

---

## 8. Åbne punkter

1. **[G]** Betydningen af de fire Piccoline-konstanter (afsnit 4) — spor
   skrive-adressen i 5.1's kode.
2. **[G]** Om de 5.1/4.0's kodeområder overhovedet er "samme program, ny
   version" eller et andet firmware-træ. Næste skridt: lav `regions`-søgning
   *mellem* 4.0 og 5.1 (ikke mod v2.1) for at se hvilke regioner der er stabile
   i familien.
3. **Indirekte spring** (`CALL [CS:BX+table]`) følges ikke af nåbarhedsscannen.
   Derfor kun 67 `R`-instruktioner i v2.1 (80 i 5.1). Det er den største
   enkeltstående mangel i dekoderen: tabelstyrede entry points forbliver `P`.
4. **ASM86-godkendelse: OPNÅET — byte-eksakt.** `tools/asm86_port.py` skriver
   dekodningen om til DR ASM86s dialekt, og DR ASM86 v1.1 under emu2 (via
   `tools/asm86_run.py`) assemblerer den uden fejl: `NUMBER OF ERRORS: 0`.
   Den `.H86`-fil ASM86 selv producerer, er **identisk med PROM-billedet i alle
   32768 byte** (32768/32768, 0 afvigelser, 1214 dataposter dækket) målt med
   `tools/asm86_h86_verify.py` mod `roms/RC759-ROM-v1-2.1_ROA956-ROA955.rom`
   (CRC32 3a777d56). Derved er kilden godkendt af *samme assembler* som lavede
   originalen, og ASM86s egen enkoder er den uafhængige oracle for hele
   dekodingen. Målte dialektlove og de fire fixe der skulle til:
   `tasks/memory/reference_asm86_emu2_dialect.md`; manualen
   (CP/M-86 Programmer's Guide, jun 1981) ligger i
   `cpm86-crossdev/docs/manuals/CPM-86_Programmers_Guide_Jun81.{pdf,txt}`.
   Fejl-traektoriet undervejs var 2205 -> 771 -> 211 -> 491 -> 38 -> 1 -> 0.
   *Fortolkning af de gamle tal:* den tidligere måling (204 fejl på den
   tilpassede kilde `scratch/tmp/bp-probe/RC759BL.A86`) og listingens 2204
   fejl-linjer modsiges ikke — ASM86 melder kun **første** fejl pr. linje og
   tæller ikke alt, hvad listingens markeringer registrerer: ved 491 fejl viste
   listingén 1491 markeringer, og ved 0 fejl viste den stadig 47 markeringer
   (advarsler/kædede meldinger). ASM86s egen `NUMBER OF ERRORS` er den
   autoritative tæller, og naiv tælling af markeringer blåser tallene op.
   Kildens segmentsarithmetik
   (`ROM_DATA_SIZE_BYTES EQU 0383Ch` -> `CODE_SEGMENT_BASE EQU 0FB84h`) er
   forenelig med det målte (segmentbase FB84h ved fil-offset 3840h), men dens
   kommentar "Datasektion (0000h - 383Bh)" er 4 byte for tidlig: datasektionen
   slutter målt 383Fh, de 4 byte 3840h-3843h er segmenthoved, og selve koden
   går fra **3844h**.
5. **MAME BIOS-slot**: se `reference_rc759_bootprom_re.md` — "fast"-slotten ser
   ud til at være den upatchede i-ROM, ikke den patchede `rc759-fast.rom`.
