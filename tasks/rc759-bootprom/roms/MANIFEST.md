# ROM-arkiv: rc700.dk's PROM-billeder (commiteret)

De fem PROM-billeder rc700.dk udgiver for RC759/RC750, gemt **med deres oprindelige
filnavn** — det er navnene, der baerer proveniens (EPROM-stempeldækningen staar i filnavnet).
`mame/roms/` er gitignored; dette arkiv er derfor den durable kopi, og alle vaerktoejer i
`../tools/` falder tilbage til det, hvis MAME-traenet ikke findes.

Hentet fra rc700.dk pr. **2026-11-30**. Indholdet er byte-identisk med filerne i
`mame/roms/rc759/`, dvs. ogsaa med det billede `rc759_bootloader_v2.1.asm` er dissekeret
fra (`RC759-ROM-v1-2.1_ROA956-ROA955.rom`). Detaljerne staar i `../reference_rom_variants.md`.

## Indhold

Tabellen er genereret fra `ROMS`-registret — den kan ikke drive, fordi filen skrives af:

    python3 ../tools/compare_roms.py manifest --skriv
| fil (rc700.dk's navn) | stoerrelse | crc32 | sha1 | EPROM-par |
|---|---|---|---|---|
| `RC759-ROM-v1-2.1_ROA956-ROA955.rom` | 32768 | 3a777d56 | `a8592d61d5e1f92651a6f5e41c4ba14c9b6cc39b` | ROA956 (hi) + ROA955 (lo) (noegle `rc759-1-2.1`) |
| `RC759_ROM_v1-5.1_ROB612-ROB611.rom` | 32768 | e1d53845 | `902dc5ce28efd26b4f9c631933e197c2c187a7f1` | ROB612 (hi) + ROB611 (lo) (noegle `rc759-1-5.1`) |
| `RC759_ROM_v2-4.0_ROB553-ROB552.rom` | 32768 | d3cb752a | `f50afe5dfa1b33a36a665d32d57c8c41d6685005` | ROB553 (hi) + ROB552 (lo) (noegle `rc759-2-4.0`) |
| `RC759_ROM_v2-5.1_ROB614-ROB613.rom` | 32768 | 00a31948 | `23c4473c641606a56473791773270411d1019248` | ROB614 (hi) + ROB613 (lo) (noegle `rc759-2-5.1`) |
| `RC750_ROM_v6.0-ROE114-ROE115.rom` | 32768 | 32d220c0 | `79bcb71f1ef56fd5b7ee0c89d62665a240d63248` | ROE114 + ROE115 (noegle `rc750-6.0`) |

## Verificér og genskab

    python3 ../tools/compare_roms.py ident        # crc32+sha1 for alle 6 noegler
    python3 ../tools/compare_roms.py provenans    # MAME-kopi mod arkiv-kopi, byte for byte
    python3 ../tools/compare_roms.py hent         # downloader manglende filer, verificerer foer skriv

`hent` skriver kun paa disk, naar crc32 og sha1 stemmer med registeret (via midlertidig
fil + `os.replace`), saa en oedlagt download aldrig efterlader en "arkivfil". `provenans`
melder bevidst `KUN ÉN KOPY` frem for `IDENTISK`, naar der kun findes én fysisk fil —
par-sammenligningen ville ellers vaere cirkulaer; i det tilfaelde er det kun SHA1 mod
registeret, der er et reelt bevis.

## Ikke i arkivet

`rc759-test.rom` (16 KB, noegle `rod398-test`) er **ikke** committet: det har ingen ekstern
kilde paa rc700.dk, saa dets herkomst er uverificeret, og `hent` kan alligevel ikke genskabe
det. Det ligger kun i `mame/roms/rc759/`.
