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
| v2.2 | `version 2.2 - Januar 1985` | `XIOS1.CON` 25.472 B + `XIOS4.CON` 29.056 B | `tasks/rc75x-ccpm/dist/sw1400-v2.2/XIOS{1,4}.CON` (flyttet 2026-12-15; shas uændrede `91e0053ed63e`/`5ad68f6811e3`) |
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
## Live-gennemgang 2026-12-15 (Bitarkiv + rc700.dk) — efter @ravn's spørgsmål

**Metode (genbrugelig):**
- Bitarkiv-items = MediaWiki på `datamuseum.dk/wiki/`; WordPress-søgning
  (`?s=`) indexerer IKKE Bits-items. Brug REST:
  `https://datamuseum.dk/w/rest.php/v1/search/page?q=<term>&limit=30` (JSON).
- Keyword-træ: `/wiki/Bits:Keyword` → `/RC` → `/RC700`, `/RC750`, `/RC759`;
  + `/OS/CONCURRENT-DOS`. Keyword-sider har Metadata-tabel
  (Bits:ID/keywords/FORMAT/størrelse/dato/filnavn) — parse med regex-split
  på `<td...><a href="/wiki/Bits:\d{8}"`.
- **Download: `https://datamuseum.dk/bits/<id>`** (rustet fil, matcher
  katalogstørrelse eksakt).
- Formater: **BAGIT = BagIt-zip** (bag-info.txt + manifest-sha512 + data/
  med .imd); BINARY 1.261.568 B = raw floppy-image; IMAGEDISK = IMD 1.18.

**Verificerede fakta:**
- RC759-keyword-siden = præcis de 192 katalogposter (diff tom) → lokal
  cache komplet som RC759-sæt. SW1400-matricen uændret.
- RC750 (Partner)-side: 154 poster, 131 uden for katalog → hel SW1500-
  distributionlinie ukcachet (CCP/M-86 v2.0/r2.1/r2.2/r3.3/r3.3.1,
  CD 4.2/5.0/5.2/XM 5.12/6.01, Gymnasie Admin, PKArc/WordStar).
- **XIOS-version-tidslinje med disk-bevis** (banner-scans, filer i
  `scratch/rc759-xios/ddhf-cache/new-2026-12/`, IKKE i catalog.json):
  1.0 Apr-1984 (30009620) · 2.1 Nov-1984 (30007364) · 2.2 Feb-1985
  (30007365) · 3.2 Sep-1985 (rc700.dk r3.2) · 3.3 Nov-1985 (30007366,
  30002782/83) · `CR16 XIOS vers 4.1 : 0.54` 1986 (30004193 CD 4.11) ·
  CDOS 4.2/5.0/5.2 (`Partner Version X.Y`-bannere) · XM 6.01 =
  `** VERSION 6.0.1 **` + GENSYS 15-Feb-88 med **XIOS386.CON/XIOSXM.CON**
  (386-variant, 30004760). Krav-strenge på apps: "kræver XIOS version
  3.0/4.0/5.0 eller senere".
- **CR Diplomat 16 ("CR16") = Rovsing-maskiner — UDE AF SCOPE pr. @ravn
  2026-12-15** ("dem er jeg ikke interesseret i"). Faktaposten bevaret:
  GN Netcom A/S' egen maskine med own XIOS-gren: 2.1 Date 850125
  (30005830), 2.2 Date 850214 (30005832, sysgen
  30005829), CCPM_System_000031/32/34.imd (30005830-32). Tredje
  maskinfamilie ud over SW1400/SW1500. Identifikationen kom fra
  banner-scans af diskernes indhold — Bitarkiv-metadata er generisk
  (CCPM_System_0000xx.imd, "Concurrent CP/M-86 System"). Bevisstrenge på
  disco: `Concurrent CP/M-86 for CR Diplomat 16. Date: 840430`,
  `Copyright (C) GN Netcom, Nov 84`, `GN Netcom A/S ------ BLOCKOUT
  VERS 2.3D ------ 841218`.
- **Egen keyword-gren `Bits:Keyword/CR/CR16`** (opdaget 23:2x efter
  spørgsmål; 15 poster, ikke traverseret i første live-runde): 5 = de
  kendte system-discs + CD 4.11 (30004193); 10 ukcachede = app-discs
  (GSX driver sourcer, LISTAID, TextMaster-86/16, WordStar/dBaseII/
  SuperCalc2, COMPAS Pascal) + **`CR8_CR16_USER_REFERENCE_MANUAL.pdf`
  (30009384, 12.8 MB, "THE CR8/16 MICROCOMPUTER - USER REFERENCE
  MANUAL", 1983)** → maskinfamilien CR8/CR16 predaterer CCP/M-86-
  softwaren; GN Netcom distribuerede Concurrent CP/M-86 med egen XIOS
  til CR16 hw på samme måde som ACP750/RC759.
- **v4.0-notes FINDT** (rettelse af §2.3): 30005382 = "Concurrent DOS 4.1
  PICCOLINE XIOS Release 4.0 - 10.02.1987" — cachet som
  `CDOS_v4.1_releasenotes.pdf` (vildledende lokalt navn).
- Partner-discs indeholder `Kan ikke køre på PICCOLINE`-strenge —
  eksplicit hardware-afvisning imellem de to linier.
- 30002685-91 (r2.3 enkeltdiske) ER i katalog (dækket af zippene).
- **rc700.dk** (Peter & Søren Haagerup): `software.php?name=...` +
  `/software/<navn>/files/<fil>.img.bz2`. Eneste kilde til **r3.2**
  (RC750_Concurrent_CPM86_v3.1_r3.2_Disk1/2, dansk banner); desuden
  RC759_ConcurrentDOS5-Disk3 (kun 3/3), Distributionssystem v2.3/v3.1
  (duplikater af katalog-zippene), ~60 app-discs; `documentation.php` =
  original-manualer (PDF/TIFF). Ingen ny Piccoline-XIOS.
- @ravn's scope-regel ("kun versioner med diskettebilleder") giver nu
  modsat retning: SW1500/Partner- og CR16-versionerne HAR disketter —
  om de kommer i plan/scope er en beslutning for @ravn (planens scope = SW1400).

## Partner-XIOS sammenlignet med Piccoline (2026-12-15, efter @ravn's spørgsmål)

"jeg vil gerne undersøge om partner xios ligner piccoline xios nok til at det
giver mening med en enkelt samlet kildetekst" — **verdict: JA** (én fælles
kilde berettiget; kompileret pr. maskine, ikke ét universelt binær).

- **Partner-orakler** (`scratch/rc759-xios/partner-xios/`, gitignored; shas
  fastlagt): v2.0 30009620 `4abd0f51544c` (29.184 B), r2.1 30007364
  `c021e8fce082`, r2.2 30007365 `a155598636af`, r3.2 rc700.dk `3add6a1f16e0`
  (38.656 B), r3.3 30007366 `38c6cc7e5de9` + r3.3 CCPM.SYS `c0f5e8cc2470`.
  Bitarkiv-r3.3.1 (30002783) XIOS ≡ r3.3 byte-identisk (samme sha).
- **Metodisk læring (genbrugelig)**: rå 16B-blokmatch inflineres 1,5-2,6× af
  zero-/periodisk-fyld (14-33 % af blocks); korrigeret version kræver
  fyld-eksklusion (pas på `plen < n`-tautologifælden!). Og blokmatch måler
  byte-, ikke kilde-identitet — adresse-operander i call/jmp/mov bryder
  blokke ved 1 bytes forskydning; reference: samme-kilde XIOS1->XIOS4 (v2.3)
  er kun 48,9 % rå / 40,6 % korrigeret.
- **Bevis for fælles kilde (binært verificeret)**: (a) probe+IVT-backup-skel
  `807f1750` (cmp byte [bx+0x17],0x50; INT 1/3/0xE1; `mov cx,3`;
  `movsw;movsw;loop`) strukturelt identisk i alle 15 binærer på tværs af
  begge maskinlinjer — kun RAM-adresse-operanderne differer; (b) identisk
  meddeleelseskatalog med samme korruptioner ("Grafiksk{rm", "Tryk p} en
  tast", "Skriver ikke klar", "DynamiskBufferet", "MXdma") i alle 12;
  (c) "Illegal Int-28" kun r3-era på begge linjer, "1=gentag,2=afbryd,
  3=ignorer" i v2.2/v2.3 + par r2.1/r2.2, identiske keyboard-layouts
  v1.2<->par v2.0; (d) parallelt versions-vokabular uden fælles release-tog.
- **Ikke ét universelt binær**: maskinnavne er kompileret ind, Partner er
  konsekvent 1,1-2,5 KB større. "Kan ikke køre på PICCOLINE" på Partner-discs.
- **0x593d-modstrid [afklaret 2026-12-16]**: `mov word [0x593d],0x18` (24 KB-reservation;
  exhaustivt encodings-søgt: C7 06, CS/ES-præfiks, A3, register-medieret)
  findes KUN i pic v2.3 XIOS1 + v2.3 ccpm.sys — ikke i Partner-binærer.
  **Løsning:** gate-verifikationen (`cmp byte [bx+0x17],0x50` -> reservation)
  viser `0x50` = `AUTOCONF_SYS_RC759` = **Piccoline** — ikke 'P'=Partner.
  Reservationen er Piccoline-specifik; screen-arkitektur-nodeens
  "Partner 24 KB frame-buffer-reservation" var vendt og er rettet (se
  `reference_rc759_screen_architecture_piccoline_vs_partner.md` §1-2).
  Formålet for reservationen forbliver uafklaret.
- Detaljer + matrix: `tasks/rc75x-ccpm/plan-xios-multiversion-2026-12-15.md`
  §3 undersektion "Partner (SW1500/RC750) vs. Piccoline (SW1400)"; PROGRESS #21.

## Partner r3.3 vs. r3.3.1: verifieret diff + RC750 CP/M-86-diskformat (2026-12-15)

Spørgsmål: "v3.3.1 er formentligt en bugfix, hvis ikke i xios, så i nogen
brugerprogrammer. Måske netværktøjerne?" — svar: halv korrekt (brugerprogram
JA — backup-modulet WDVEDL; netværktøjer NEJ — kun serial-restamps; XIOS
NEJ — byte-identisk). Detaljer: PROGRESS #22.

### RC750 CP/M-86-diskformat [verificeret mod orakler]

- Geometri: 1232×1024 B-sektorer = 77 spor × 2 sider × 8 sektorer; .bin-raw
  er **track-outer sektor-lineær**: addr = tr·16 + side·8 + (log-1). IMD
  interleave-map (2,3,4,5,6,7,8,1) på alle 154 spor i begge Partner-IMD'er.
  `imd_parse.py --rebuild` skriver SIDE-OUTER-rækkefølge — forkert til
  .bin-sammenligning; brug track-outer-rebuild (sidx nøglet (tr, side, log)).
- Blad: 32 B-poster i sektor-addr 32-36 (23-24 poster/sektor, sidste halv).
  e[0]=bruger, e[1:9]=navn, e[9:12]=ext, e[12]=extent, **e[14:16]=rekordantal
  STORT-ENIAN** (antal×128 B; maks 128 poster = 16 KB/extent), e[16:32]=8 LE
  16-bits allokeringbloknumre.
- **1 blok = 2048 B**; blok L på fysiske sektorer (2L+32, 2L+33). Worked
  example: XIOS.CON ext0 blokke 547-554 -> sektorer 1126-1141 = fil-byte
  0-16383; hel fil kontant 1126..1163 (0 afvigende byte mod oracle).
- Volumemærkat: alle fire diske (r3.3 d1/d2 + r3.3.1 d1/d2) har identisk
  mærkat "Udgave 3.3 1" (dir-addr 32 rec 0) — skelner IKKE udgivelser.
- Værktøj: `scratch/rc759-xios/tools/partner_dir_extract.py` (parse_files /
  extract / --list). Oracle-valideret: reproducerer r3.3 XIOS.CON
  (`38c6cc7e5de9`, 38784 B) og r3.3 d2 CCPM.SYS (`c0f5e8cc2470`, 150528 B)
  eksakt.

### Lærdom: extraktor-validering før diff

Den første per-fil-diff i sessionen (12/13 filer "ændrede", herunder
XIOS.CON) var en parser-artefakt — bloksemantikken (2048 B-blokke, BE
rekordantal, track-outer) var ikke afklaret, og extraktoren gav plausible
men forkerte fil indhold. Den blev fanget fordi oracle-sha'erne ikke
matchede. **Regel: validér enhver diskekstraktor mod kendte oracle-shas
først; en diff bygger på extraktoren, ikke omvendt.** (Den forkerte liste
blev aldrig skrevet til nogen projekfil.)

### r3.3 -> r3.3.1 diff-verdict [verificeret]

- Ingen filer tilføjet/fjernet. d1: 3/62 ændrede; d2: 13/54 ændrede.
- **XIOS.CON byte-identisk** (`38c6cc7e5de9`, 38784 B).
- 15 filer med præcis 4-byte diff = serial-restamp `1034-0261-008287` ->
  `1034-0261-009900` (systemmoduler; net-værktøjer har præfiks `1029-`):
  CCPM.SYS ×2, GRAPHICS.CMD, BDOS/CIO/MEM/RTM/SUP.CON, GENCCPM.CMD,
  DRNET/LOGON/NETON/RNET/RSNET/SNET.CMD. Net-værktøjer: ingen kodeændringer.
- **VEDL-familien = "Vedligeholdelse"** [verificeret strenge, begge bags]:
  `System Vedligeholdelse` (SYSVEDL = launcher, "Programmet skal startes
  fra <SYSVEDL>"), `Diskettevedligeholdelse` (DISKVEDL),
  `Menuvedligeholdelse` (MENUVEDL); WDVEDL = winchesterdisk(harddisk)-
  vedligeholdelse; NETVEDL = netværks-vedligeholdelse.
- **Eneste reelle ændring: WDVEDL.CMD** (d1; backup/bånd-module,
  "Sikkerhedskopiering"-katalog): 71808 -> 72960 B (+1152), Version
  3.3 -> 3.5, ny `"Sikkerhedskopi fejlbeh{ftet. Tryk RETUR"`, typo
  Truk -> Tryk, fjernet `"L{se fejl p} b}nd. Tryk RETUR"`. Øvrige
  øvrige filer i VEDL-familien (DISKVEDL/MENUVEDL/WDINIT/NETVEDL/SYSVEDL m.fl.) alle
  "Version 3.3", uændrede.
- CCPM.SYS har XIOS-kode indlejret (36/38 af XIOS' 512 B-blokke i CCPM.SYS;
  GENCCPM fletter .CON-moduler) — "orphan"-region 78..111 = CCPM.SYS'
  blokke 23..39, ikke datafejl.
