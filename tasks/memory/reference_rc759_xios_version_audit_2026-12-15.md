---
name: reference_rc759_xios_version_audit_2026-12-15
description: XIOS-versioner i DDHF-cache vs. lokalt oracle-inventar — hvad mangler (v3.0/v4.0/v5.0), CDOS-arkitektur (CCPM.SYS+DD*.SYS), og IMD 1.18-dekodning med framing-byte-faldgruben
metadata:
  type: reference
---

# RC759 XIOS-versioner: audit 2026-12-15 (hvad vi har, hvad vi mangler)

Spørgsmål: "er der flere XIOS-versioner vi mangler?" — svar efter fuld
gennemgang af `scratch/rc759-xios/ddhf-cache/` (192 katalogposter) og alle lokale orakler.

## Lokalt oracle-inventar (verificeret med banner-strengs + sha256)

| Version | Banner | Filer | Placering |
|---|---|---|---|
| v1.0 | `PICCOLINE XIOS Version 1.0 Maj 1984` | `xios.con` 25.216 B, sha `47a7ad82be2d` | `dist/sw1400-v1.2/` |
| v2.2 | `version 2.2 - Januar 1985` | `XIOS1.CON` 25.472 B + `XIOS4.CON` 29.056 B | `scratch/tmp/sw1400-v2.2/` (**tmp — flyt til dist!**) |
| v2.3 | `version 2.3 - Marts 1985` | `XIOS1.CON` 25.728 B + `XIOS4.CON` 29.440 B | `dist/` rod + `genccpm-kit/` + `sw1400-v2.3/disk2/` |
| v3.1 | `version 3.1   Januar 1987` | `xios1.con` 32.256 B + `xios4.con` 36.224 B | `rr3.1-d2/`, `rr3.1a-d2/`, `sw1400r3.1*-d2/` |

XIOS1/XIOS4 = NUM_VIR_CONS 1/4 (1 vs. 4 virtuelle konsoller) — matcher
`XIOS_VER`-flag i `tasks/rc75x-ccpm/rc/rc759/xios/`.

## Afgrænsningsbeslutning (@ravn 2026-12-15)

**"Vi er ligeglade med versioner der ikke findes diskettebilleder derinde."**
Samleplanens matrice er kun v1.0/v2.2/v2.3/v3.1 (fire versioner med reale
diskettebilleder). v3.0/v4.0/v5.0 er uden for scope — ingen yderligere
indsamling behøves. (v5.0 hører under Fase 5/CDOS-arkitekturen alligevel.)

## Manglende versioner (historisk — nu uden for scope)

- **v3.0** (mellem Marts 1985 og Januar 1987): kun PDF-dokumentation i
  kataloget (`SW1400_CCP_M86_3_1_PICCOLINE_XIOS_Release_3_0.pdf`, id
  30010548/30010547) — ingen binær disk i Bitarkivet.
- **v4.0**: ingen binær, ingen release notes — kun app-tjek-streng
  "kræver mindst XIOS version 4.0" på CDOS-systemdisk.
- **v5.0 (August 1988)**: strenge i `CDOS-systemdisk.bin` (30002654) inde i
  CCPM.SYS (`PICCOLINE XIOS version 5.0. August 1988.\r\n$` @6109 i 172.032 B
  udtrukket CCPM.SYS + config-kopi @142288). **Ingen standalone XIOS.CON på
  nogen cachet disk.**

## CDOS-æraens arkitektur (målt, ikke gættet)

Diske fra 1987-1990 (CDOS-systemdisk, Piccoline_v1.40 undervisningsdisk,
Steffen_Jensen.zip-metadata) shipper **CCPM.SYS + DD\*.SYS-drivere**
(DD605H/DD605V/DD75XH/DD75XHM/DD75XM/DD604V/DD621/DD759H1/DD759M1/F1.SYS,
8-18 KB, 16-byte-header `01 ...`), ikke standalone XIOS.CON-filer.
"XIOS version N.N"-strengene i CCPM.SYS er config-/versionstjek-beskeder.
Standalone-XIOS-filformatet hører til SW1400/Piccoline-æraen v1.0→v3.1.

Kandidat for CDOS v5.0-system: `Dymos_II_CDOS_v5.0.bin` (30003050, **ikke
cachet**, 1.26 MB, "Dymos II fra 1990 ... CDOS v5.0"). Steffen_Jensen.zip
(30003931, ikke cachet): metadata læst — kun CCPM.SYS+DD*.SYS-discs, lav værdi.

## Løste mistanker (IKKE genundersøg)

- **"PICCOLINE XIOS Version 1.2" på SW1400_Piccoline_v1.2.imd** = CCPM.SYS-
  config-besked (@44669 i 77.312 B CCPM.SYS, omgivet af "Interrupt=",
  "K bytes hoved lager" osv.). Diskens XIOS.CON er **byte-identisk** med
  v1.0-oraklet (sha256 `47a7ad82be2d...`, 25.216 B). Der findes altså ikke
  en "XIOS v1.2".
- **"To XIOS CON-mappeposter"** (#101+#102) = to **extents af Én fil**
  (rc=128→16.384 B + rc=69→8.832 B = 25.216 B), ikke to filer.

## IMD 1.18-dekodning + framing-faldgruben (værktøjslektion)

- Format: header ASCII→0x1a; sporbeskrivelse 13 B `03 TR SIDE 08 03 M1..M8`
  (sektor-map er altid `02 03 04 05 06 07 08 01` — fysisk slot i gemmer
  logisk map[i]); slot-record `01`+1024 B data eller `02 XX` tom (2 B);
  `cc`-fyld. Sector-addr = `tr*16 + side*8 + (logical-1)`; raw = addr*1024.
- **Faldgrube 1 (kostede en falsk "+24 byte-diskrepans")**: man må ALDRIG
  sammenligne byte-span på tværs af IMD-offsets — der ligger framing-bytes
  (track/slot-record-header) mellem sektorerne. Rebuild altid en
  sector-lineær raw (tomme/ manglende sektorer = nuller) FØR filekstraktion
  og sammenligning. Værktøj: `scratch/rc759-xios/tools/imd_rebuild_extract.py`.
- **Faldgrube 2**: `imd_parse.py::parse()` returnerer `off_index` som LIST
  af 6-tuples, ikke en addr-dict — `(addr) in off_index` er altid False
  (tyst resultat!). Brug `by_addr = {tr*16+side*8+(log-1): off for ...}`.
- Mappepost: byte0=user (>15 spring over; 0xE5=slettet), 1-8 navn, 9-11
  ext, 15=rc (rc*128 = extent-størrelse), 16-31 = 8×LE16 block-pointere.
  Ext-high-bit-artefakter fra imager/bit-rot: `[53 d9 53]`="SYS",
  `[43 cd 44]`="CMD" — decode latin-1 + strip high bit ved matching.