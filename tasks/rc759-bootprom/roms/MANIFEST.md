# ROM-arkiv: PROM-billeder for RC759/RC750 (commiteret)

`mame/roms/` er gitignored; dette arkiv er derfor den durable kopi, og alle vaerktoejer i
`../tools/` falder tilbage til det, hvis MAME-traenet ikke findes.

De fem rc700.dk-downloade er gemt **med deres oprindelige filnavn** — det er navnene, der
baerer proveniens (EPROM-stempeldækningen staar i filnavnet). Hentet fra rc700.dk pr.
**2026-11-30**; indholdet er byte-identisk med filerne i `mame/roms/rc759/`, dvs. ogsaa med
det billede `rc759_bootloader_v2.1.asm` er dissekeret fra. Lokale artefakter uden ekstern
kilde (RC750 v4.3-diagnostik) er listet separat forneden. Detaljerne staar i
`../reference_rom_variants.md`.

## Indhold (rc700.dk)

Tabellerne er genereret fra `ROMS`-registret — den kan ikke drive, fordi filen skrives af:

    python3 ../tools/compare_roms.py manifest --skriv
| fil (rc700.dk's navn) | stoerrelse | crc32 | sha1 | EPROM-par |
|---|---|---|---|---|
| `RC759-ROM-v1-2.1_ROA956-ROA955.rom` | 32768 | 3a777d56 | `a8592d61d5e1f92651a6f5e41c4ba14c9b6cc39b` | ROA956 (hi) + ROA955 (lo) (noegle `rc759-1-2.1`) |
| `RC759_ROM_v1-5.1_ROB612-ROB611.rom` | 32768 | e1d53845 | `902dc5ce28efd26b4f9c631933e197c2c187a7f1` | ROB612 (hi) + ROB611 (lo) (noegle `rc759-1-5.1`) |
| `RC759_ROM_v2-4.0_ROB553-ROB552.rom` | 32768 | d3cb752a | `f50afe5dfa1b33a36a665d32d57c8c41d6685005` | ROB553 (hi) + ROB552 (lo) (noegle `rc759-2-4.0`) |
| `RC759_ROM_v2-5.1_ROB614-ROB613.rom` | 32768 | 00a31948 | `23c4473c641606a56473791773270411d1019248` | ROB614 (hi) + ROB613 (lo) (noegle `rc759-2-5.1`) |
| `RC750_ROM_v6.0-ROE114-ROE115.rom` | 32768 | 32d220c0 | `79bcb71f1ef56fd5b7ee0c89d62665a240d63248` | ROE114 + ROE115 (noegle `rc750-6.0`) |

## Lokale artefakter (ingen ekstern kilde)

| fil | stoerrelse | crc32 | sha1 | EPROM-par |
|---|---|---|---|---|
| `rc759-test.rom` | 16384 | 37bb9bf8 | `bc9ea2faf38bcff7b0cf6cd4382908758a187938` | ROD398 (den ene halvdel af RC750-parret ROD398/ROD399) (noegle `rod398-test`) **[MANGLER]** |
| `ROD398.bin` | 16384 | 37bb9bf8 | `bc9ea2faf38bcff7b0cf6cd4382908758a187938` | ROD398 (lige/lav byte-plan i v4.3-parret) (noegle `rod398`) |
| `ROD399.bin` | 16384 | 53c8b085 | `53bfa9d77549281aa8266cb3a20b0aa84a0e6dc4` | ROD399 (ulige/hoej byte-plan i v4.3-parret) (noegle `rod399`) |
| `RC750_V4.3-linear_ROD398-ROD399.rom` | 32768 | 731d2f46 | `9f609c6bfd6ce050c9ede54157898e4200303912` | ROD398 (lige) + ROD399 (ulige), interleave (noegle `rc750-4.3`) |

## Verificér og genskab

    python3 ../tools/compare_roms.py ident        # crc32+sha1 for alle noegler
    python3 ../tools/compare_roms.py provenans    # MAME-kopi mod arkiv-kopi, byte for byte
    python3 ../tools/compare_roms.py hent         # downloader manglende rc700.dk-filer, verificerer foer skriv

`hent` skriver kun paa disk, naar crc32 og sha1 stemmer med registeret (via midlertidig
fil + `os.replace`), saa en oedlagt download aldrig efterlader en "arkivfil". `provenans`
melder bevidst `KUN ÉN KOPY` frem for `IDENTISK`, naar der kun findes én fysisk fil —
par-sammenligningen ville ellers vaere cirkulaer; i det tilfaelde er det kun SHA1 mod
registeret, der er et reelt bevis. Poster uden ekstern kilde kan `hent` ikke genskabe —
arkivkopien ER den eneste durable kopi, derfor er de committet.

## Ikke i arkivet

`rc759-test.rom` (16 KB, noegle `rod398-test`) er **ikke** committet — men den er byte-
identisk med den committede `ROD398.bin` [verificeret 2026-12-17], sa den er genskabelig
med en `cp`.

## Provenans for de lokale artefakter

`ROD398.bin`/`ROD399.bin` (RC750 v4.3-diagnostik, "TEST, V.4.3") er committet 2026-12-17
pa @ravn's instruks om at bevare alt relevant i projektet. Deres herkomst er ikke
dokumenteret (dumps "kom" sept. 2026; leverandoer ikke optegnet) og de fandt indtil da kun
i gitignede mapper — `ROD399.bin` praecist i een kopi paa disk. Repoet er public; filerne
er af RegneCentralen-typen som rc700.dk's, men udgivelsesretten for dem er ikke undersoegt.
