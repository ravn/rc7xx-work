---
name: reference_rc759_rom_variants_2026_11_30
description: RC759/RC750 PROM-varianter fra rc700.dk — hashes, slægtskab (5-byte Piccoline-delta, -3 byte data-forskubning), klassifikatorens målte præcision, hvor værktøjerne er.
metadata:
  type: reference
---

2026-11-30, macbook. Fuld detalje: `tasks/rc759-bootprom/reference_rom_variants.md`.
Alt herunder er MÅLT med `tasks/rc759-bootprom/tools/compare_roms.py` og
`disassemble_rom.py` — ikke estimeret.

## Inventar (crc32, 32 KB undtagen rod398)

`rc759-1-2.1` 3a777d56 (ROA956/955, RE'et) · `rc759-1-5.1` e1d53845 (ROB612/611)
· `rc759-2-4.0` d3cb752a (ROB553/552, Piccoline II 8 MHz) · `rc759-2-5.1`
00a31948 (ROB614/613) · `rc750-6.0` 32d220c0 (ROE114/115, ingen MAME-romdef) ·
`rod398-test` 37bb9bf8 (**16 KB**, kun den ene halvdel).
Filerne er i `mame/roms/` som er gitignored — registeret i `compare_roms.py`
ROMS (inkl. hentestier) er den durable reference.

**Provenans [V], genhentet og tjekt 2026-11-30**: alle fire RC759-billeder er
**byte-identiske** med rc700.dk's filer (SHA1-par a8592d61 / 902dc5ce / f50afe5d /
23c4473c). Alene **`RC759_ROM_v1-2.1_ROA956-ROA955`** svarer til den PROM der er
dissekteret i `rc759_bootloader_v2.1.asm`; de fem oevrige billeder er alle
indbyrdes forskellige. Orakel: `compare_roms.py provenans` (sammenligner MAME-
kopi mod download byte for byte; melder bevidst `KUN ÉN KOPY (ej provenstjek)`
naar filnavnene er ens, sa 'IDENTISK' aldrig blive cirkulaer). RC750 v6.0 SHA1
nu maalt: 79bcb71f1ef56fd5b7ee0c89d62665a240d63248.

**ROM-arkiv i git [V]**: de fem rc700.dk-downloadene ligger commitet i
`tasks/rc759-bootprom/roms/` MED rc700.dk's EGENE FILNAVNE (filnavnet baerer
EPROM-dækningen); `mame/roms/` er gitignored og kan slettes. `roms/MANIFEST.md` er
GENERERET (`compare_roms.py manifest --skriv`) — haandskrevne checksum-tabeller driver
(det gjorde de: `ROB614-613` mod virkelighedens `ROB614-ROB613`). Vaerktoejer falder
tilbage til arkivet via `locate()` (verificeret med RC7XX_ROOT-falsk rod). `hent`
downloader manglende filer og skriver kun naar crc32+sha1 stemmer. `rod398-test` er IKKE
arkiveret (ingen ekstern kilde, dus kan `hent` heller ikke genskabe det).

## Slægtskab [V]

* 1-5.1 vs 2-5.1: **5 byte** (fil 0x0001 `1e`->`5e`; 0x3D53-0x3D59 fire 16-bit
  konstanter 0090/0050/00B0/0030 -> 00C0/0090/00C0/0070 = Piccoline I vs II).
  Betydningen er **[G]** — spor skrive-adressen for at låse den.
* 4.0 vs 5.1: 685–689 byte. Hele 5.1/4.0-familien er én linje.
* v2.1 vs resten: ~92% forskellige byte. **Data er arvet, koden er skrevet om**:
  ikon-defs, 50 Hz- og 60 Hz-font er byte-identiske i 5.1/4.0 men **forskudt -3 byte**;
  KODE-området **0/66 chunk** genfindes. 60 Hz-regionen (0B8Dh-2161h) afviger ved -3 B
  med **9 byte ud af 5589** — hele afvigelsen er POST 6 / KODE 07h, som er en TOM glyf i
  v2.1 men en HUL KASSE (`7E 42 42 42 42 42 42 42 7E`) i familien. Styrtegnspaefikset
  (29 poster, 01h-1Fh) findes i alle fire. "DELVIS 21/22 chunk" var altsaa een glyf +
  for korts vedkommende en forkert regionsgraense i `V21_REGIONS` (den skar midt i en
  tabel); graenser er nu maalt til 01DDh-0B8Ch (stride 11) og 0B8Dh-2161h (stride 15/29).
* RC750 v6.0 deler POST-beskeder (118 B) og snooper-tekster (193 B) byte-identisk
  med RC759 v2.1 — fælles afstamning trods 97.7% forskelligt byte-billede.
* Resetvektor: RC759 `FA EA 08 00 F8 FF` (JMPF FFF8:0008); RC750 `FA EA 00 00
  F8 FF` (JMPF F800:0000).

## Klassifikatorens præcision (v2.1 som oracle) [V]

Selftest (krav i `V21_ORACLE`) består: data 0000h-383Fh 95.3% DATA (2.4% farlig
KODE), kode 3844h-7A2Ch 90.7% KODE (2.4% farlig DATA), FF-hul 99.8% TOM,
reset-stub 100% KODE. Genereret stub er linje-for-linje identisk med den
håndskrevne `rc759_bootloader_v2.1.asm`.

Layout-rettelse: kodeområdet slutter **7A2Ch**, ikke 7F87h — 7A2Dh-7F7Fh er et
1363 byte 0xFF-hul (ikke-brændt EPROM). Rettet i `reference_piccoline_bootprom.md`.

## Hvem ligner v2.1 mest? [V], maalt 2026-11-30

`compare_roms.py overlap` (indholds-overlap, 64-byte vinduer, ensartede fratrukket,
positiv kontrol-kolonne TJEK-50Hz = 38/38 = 100% for familien, 0% for rc750/rod398):

| mod v2.1 | DATA 0000h-3843h | KODE 3844h-7A2Ch |
|---|---|---|
| 1-5.1 / 2-4.0 / 2-5.1 | **163/225 (72,4%)** | 17/263 (6,5%) |
| rc750-6.0 | 16/225 (7,1%) | 10/263 (3,8%) |

* De tre RC759-soeskende er **noejagtig lige naere**; raa-diff'ens 19-byte-margin
  til 2-4.0 (30147 mod 30166) er stoej, ikke slægtskab. `rc750-6.0` er entydigt
  fjernest. Raa byte-diff paa fast offset er et GALT maal her: de arvede data-regioner
  ligger forskudt -3/-4 B, saa 'matrix' siger ~92% forskelligt for alle.
* Praecisering af '0/66 chunk'-paastanden: med 256-byte vinduer findes intet kode, med
  64-byte vinduer genfindes 17 vinduer (~1 KB). Faelles kode eksisterer altsaa, kun i
  striber under 256 B.
* Praktisk foelge: spoergsmaalet 'hvilken soeskend-PROM skal dissekeres?' er galt
  stillet — de tre er een familie (5 byte imellem 1-5.1/2-5.1, 689 til 2-4.0), saa eet
  arbejde daekker næsten alle tre. Omvendt overfoerer v2.1's ASM **ikke** paa familien
  (6,5% kode-overlap). Valgt representant: `rc759-2-5.1`.

## Kendte begrænsninger

* Indirekte spring (`CALL [CS:BX+table]`) følges ikke -> kun 67 `R`-instruktioner
  i v2.1. Største enkeltstående mangel.
* ~2.4% "farlige" tilfælde pr. vej er bevidst overladt til mennesket; `map.txt`
  printer dem med al statistik.
* ASM86-godkendelse af den genererede dekodning mangler endnu.

Relateret: `reference_rc759_bootprom_re`, `feedback_statistical_classifiers_and_vacuous_agreement`.
