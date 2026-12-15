# Plan: Én samlet RC759 XIOS-kildetekst til alle versioner

**Dato:** 2026-12-15
**Status:** Fase 0–4 udført (v1.0, v2.2, v2.3 og v3.1 — alle 7 XIOS-varianter bygger 100 % byte-eksakt fra fælles kildekode, verificeret med `build_uasm.sh` 2026-12-15); Fase 5 (ccpm*.sys + CI-matrix) ikke påbegyndt; Fase 6 parkeret
**Udgangspunkt:** `tasks/rc75x-ccpm/rc/rc759/xios/` (bygger i dag SW1400 v2.3 `XIOS1.CON` og `XIOS4.CON` 100 % byte-eksakt med UASM + LINK-86 v1.4)

---

## 1. Formål

Målet er at samle alle frigivne RC759 Piccoline XIOS-versioner fra DDHF Bitarkivet og projektets cache i **én samlet, læsbar UASM-kildetekst** med veldefinerede feature-flags (`IF` / `ELSE` / `ENDIF`), så en vilkårlig historisk version kan bygges **100 % byte-eksakt fra kildetekst**.

- **Primært fokus (Fase 0–4):** Alle udgaver i **CCP/M-86 3.1-familien (SW1400)**: `v1.0` (`v1.2`), evt. `v2.2`, `v2.3` og `v3.1`/`v3.1a`.
- **Senere udvidelse (Fase 5 — gemt til sidst):** **Concurrent DOS (SW1458 4.0 / 4.1 / 5.0)**, som parkeres til efter CCP/M-86 3.1-familien er færdig, da DOS-understøttelse forventes at medføre større strukturelle ændringer.

---

## 2. Verificeret overblik over versioner (Bitarkiv & lokal cache)

Kortlagt ud fra `scratch/rc759-xios/ddhf-cache/catalog.json` og SHA256-hashes af alle lokale `.con`- og diskimage-filer i `tasks/rc75x-ccpm/dist/` og `scratch/rc759-xios/ddhf-cache/`:

### 2.1 CCP/M-86 3.1-familien (SW1400)

| Release (Bitarkiv-ID) | XIOS-banner i binær | Filer & størrelser | SHA256 (kort) | Status i repoet |
|---|---|---|---|---|
| **SW1400 v1.2** (`30004536`) | `PICCOLINE XIOS Version 1.0 Maj 1984` *(CCP/M-86 2.0)* | `xios.con` (`25.216 B`, kun 1-konsol) | `47a7ad82be2d` | Cachet i `tasks/rc75x-ccpm/dist/sw1400-v1.2/xios.con` |
| **Piccoline v1.40** (`30004324`) | `PICCOLINE XIOS version 2.3 - Marts 1985` | Indlejret i `Piccoline_v1.40.imd` | *(v2.3-familien)* | Cachet i `ddhf-cache/` — ikke ny XIOS-version |
| **SW1400 r2.2** (`30004537`) | `PICCOLINE XIOS version 2.2 - Januar 1985` | `XIOS1.CON` (`25.472 B`)<br>`XIOS4.CON` (`29.056 B`) | `91e0053ed63e`<br>`5ad68f6811e3` | Cachet i `ddhf-cache/SW1400_r2.2.zip` (`disk2.imd`) |
| **SW1400 r2.3 / SW1400-10 r2.3** (`30004925`, `30004538`) | `PICCOLINE XIOS version 2.3 - Marts 1985` | `XIOS1.CON` (`25.728 B`)<br>`XIOS4.CON` (`29.440 B`) | `6e52c1cac382`<br>`7ac3a6b99254` | **Bygges allerede 100 % byte-eksakt** fra `tasks/rc75x-ccpm/rc/rc759/xios/` |
| **SW1400 r3.0** (`30010548`) | *Kun release-notes PDF i kataloget* | Ingen diskimages i `catalog.json` | — | Ingen binær fundet i Bitarkivet |
| **SW1400 r3.1 & r3.1a** (`30004107`, `30004229`) | `PICCOLINE XIOS version 3.1   Januar 1987` | `xios1.con` (`32.256 B`)<br>`xios4.con` (`36.224 B`) | `d29edbd7bc72`<br>`2caa56f69f13` | Cachet i `rr3.1-d2/`, `rr3.1a-d2/`, `sw1400r3.1-d2/`, `sw1400r3.1a-d2/` — **100 % identisk XIOS i r3.1 og r3.1a** |

*Note om lokale mapper:* `tasks/rc75x-ccpm/dist/sw1400r3.1_d2/` og `sw1400r3.1a_d2/` (med underscore) indeholder trunkerede `3.391 B` / `125 B` filer fra et tidligere udtræk; de komplette orakler ligger i mapperne med bindestreg (`rr3.1-d2/`, `rr3.1a-d2/`, `sw1400r3.1-d2/`, `sw1400r3.1a-d2/`).

### 2.2 Concurrent DOS-familien (SW1458 — gemt til Fase 5)

| Release (Bitarkiv-ID) | Observeret XIOS-/system-banner | Status i repoet |
|---|---|---|
| **SW1458 Concurrent DOS 4.0** (`30002696`–`30002698`) | *Ikke cachet lokalt* | Findes i DDHF Bitarkivet (disk 1/3..3/3) |
| **CDOS 4.1** (`30005382` release notes + `30002654` `CDOS-systemdisk.bin`) | `PICCOLINE XIOS version 5.0. August 1988.`, `CCPM v5.0 [04/01/86] RC Version 870127`, `XIOS version 3.0 eller senere` / `4.0` | Cachet i `scratch/rc759-xios/ddhf-cache/CDOS-systemdisk.bin` |
| **SW1458 Concurrent DOS 5.0** (`30004361`) | *Ikke cachet lokalt* | Findes i DDHF Bitarkivet (`SW1458_r5.0.zip`) |

### 2.3 Dækningsaudit 2026-12-15 (hvad vi mangler)

Fuld gennemgang af alle 192 Bitarkiv-katalogposter + alle lokale orakler
(banner-strengs + sha256). Detaljer: `tasks/memory/reference_rc759_xios_version_audit_2026-12-15.md`.

- **Afgrænsningsbeslutning (@ravn 2026-12-15):** *vi er ligeglade med versioner der ikke findes diskettebilleder for.* Samleplanens versionmatrice er derfor kun **v1.0, v2.2, v2.3, v3.1** — fire versioner med reale diskettebilleder/orakler. v3.0/v4.0/v5.0 er uden for scope (begunder herunder) og kræver ingen yderligere indsamling.
- **Dækket:** v1.0 (Maj 1984), v2.2 (Januar 1985), v2.3 (Marts 1985), v3.1 (Januar 1987) — henholdsvis XIOS1/XIOS4-varianter. v2.2-oraklet ligger i `scratch/tmp/sw1400-v2.2/` (**tmp — flyt til `dist/`**).
- **Uden for scope (ingen diskettebilleder med standalone XIOS.CON):**
  - **v3.0** — kun release-notes-PDF i kataloget (30010548/30010547); ingen disk i Bitarkivet.
  - **v4.0** — *rettet 2026-12-15 (live-gennemgang, se §2.4): der FINDES notes* — `30005382` = "Concurrent DOS 4.1 PICCOLINE XIOS Release 4.0 - 10.02.1987" PDF, allerede cachet under det vildledende navn `CDOS_v4.1_releasenotes.pdf`. Ingen standalone-binær (CDOS-æraen shipper CCPM.SYS), men udsagnet "ingen notes" var forkert.
  - **v5.0 (August 1988)** — strenge inde i `CDOS-systemdisk.bin`'s CCPM.SYS; ingen standalone XIOS.CON på nogen cachet disk. CDOS-æraen hører under Fase 5 (CCPM.SYS-arkitektur) — ikke en ".CON-mangel" for denne plan.
- **Ikke-fund (ubiceret mistanke):** "PICCOLINE XIOS Version 1.2"-strengene på `SW1400_Piccoline_v1.2.imd` er CCPM.SYS-config-beskeder — diskens XIOS.CON er **byte-identisk** med v1.0-oraklet (sha256 `47a7ad82be2d`). De "to XIOS CON-mappeposter" er to extents af én fil. Der findes ingen "XIOS v1.2".
- **CDOS-æraen (1987-1990) shipper CCPM.SYS + DD\*.SYS-drivere**, ikke standalone XIOS.CON — Fase 5 skal derfor planlægges som CCPM.SYS-arkitektur, ikke ".CON-udvidelse".

### 2.4 Live-arkiv-gennemgang 2026-12-15 (Bitarkiv + rc700.dk)

Efter @ravn's spørgsmål om vi havde tjekket Bitarkivet *direkte* og rc700.dk (ikke kun den lokale 192-poste katalog): ja — gennemgang foretaget 2026-12-15. Metoder og fulde fund: `tasks/memory/reference_rc759_xios_version_audit_2026-12-15.md` §"Live".

**Bitarkiv (datamuseum.dk):**
- **RC759-keyword-siden = præcis de 192 katalogposter** (live-diff tom begge veje) → den lokale cache er komplet som RC759-mærket sæt. Piccoline/SW1400-matricen i §2.1-2.3 står altså uændret.
- **RC750 (Partner)-keyword-siden: 154 poster, 131 uden for den lokale katalog** → hele SW1500/Partner-distriptionslinien er ukcachet. @ravn pegede på RC750 som relevant ("piccolinens business model") — om Partner-linien skal ind i samleplanen er en scope-beslutning for @ravn; planen omfatter fortsat udelukkende SW1400.
- `Bits:Keyword/OS/CONCURRENT-DOS`-siderne (24 poster) + REST-søgninger dækket; nye id'er verificeret en ad gangen.
- **Nedhentet + banner-scannet** (18 filer, `scratch/rc759-xios/ddhf-cache/new-2026-12/`, indtil videre *ikke* indlagt i catalog.json):

| XIOS-version | Banner (verificeret) | Disk | Kilde-id |
|---|---|---|---|
| **1.0** (April 1984) | `RC750 XIOS Version 1.0 April 1984` | SW1500 CCP/M-86 v2.0 r1.0 | 30009620 |
| **2.1** (November 1984) | `Partner XIOS version 2.1 November 1984` | SW1500 r2.1 | 30007364 |
| **2.2** (Februar 1985) | `Partner XIOS version 2.2 Februar 1985` | SW1500 r2.2 | 30007365 |
| **3.2** (September 1985) | `XIOS Version 3.2 September 1985` (dansk) | RC750 r3.2 Disk 1/2 | rc700.dk |
| **3.3** (November 1985) | `XIOS Udgave 3.3 November 1985` (dansk) | SW1500 r3.3 + r3.3.1 | 30007366, 30002782/83 |
| **4.1** (1986) | `CR16 XIOS vers 4.1 : 0.54` | Concurrent DOS 4.11 | 30004193 |
| 4.2/5.0/5.2/6.0 | `Partner Version 4.2/5.0/5.2/6.0` (produkt-banner); krav-strenge `kræver XIOS version 3.0/4.0/5.0 eller senere` | SW1500 CD 4.2/5.0/5.2/XM | 30007367/68, 30009621, 30004760 |
| **6.0.1 + 386-variant** | `** VERSION 6.0.1 **`; GENSYS `[15-Feb-88]` med `XIOS386.CON`/`CDOS386.CON`/`XIOSXM.CON`/`CDOSXM.CON` | SW1500-6 CD XM 6.01 | 30004760 |

- **CR Diplomat 16 ("CR16")** — **UDE AF SCOPE pr. @ravn 2026-12-15: Rovsing-maskiner, ikke interessant.** Faktaposten bevaret af dokumentationshensyn: GN Netcom A/S' egen maskine med own XIOS-gren: `Concurrent CP/M-86 for CR16, XIOS version 2.1 Date: 850125` (30005830), `2.2 Date: 850214` (30005832 + sysgen 30005829), `CCPM_System_000031/32/34.imd` (30005830-32; 30005831 banner `for CR Diplomat 16`). Tredje maskinfamilie i økosystemet ud over SW1400/SW1500. Identifikationen stammer fra banner-scans af diskindhold — Bitarkiv-metadata er generisk. Bitarkivet har desuden en **egen keyword-gren `CR/CR16`** (15 poster): foruden de kendte system-discs 10 ukcachede app-discs (GSX driver sourcer, LISTAID, TextMaster-86/16, WordStar/dBaseII/SuperCalc2, COMPAS Pascal) og manualen `CR8_CR16_USER_REFERENCE_MANUAL.pdf` (30009384, 1983, "THE CR8/16 MICROCOMPUTER") — CR8/CR16-familien predaterer CCP/M-86 softwaren på disco.
- **Partner-diskettebillederne indeholder `Kan ikke køre på PICCOLINE`**-strenge — SW1500-distributionerne bærer eksplicit PICCOLINE-afvisning (hardware-differentiering mellem de to linier).
- 30002685-91 (SW1400/SW1400-10 r2.3 enkeltdiske) ER i katalog (allerede dækket af r2.3-zippene).

**rc700.dk (Peter & Søren Haagerup, 2012-2026):**
- `software.php`: **`RC750_Concurrent_CPM86_v3.1_r3.2_Disk1/2.img.bz2`** (båndere ovenfor — den danske r3.2-distribution, unliket i Bitarkiv-kataloget), `RC759_ConcurrentDOS5-Disk3.img.bz2` (kun disk 3/3), `RC759_Distributionssystem_v2.3/v3.1` disks (svarende til katalog-zippene 30004538/30004925/30004107/30004229), + ~60 applikations-/undervisningsdisketter.
- `documentation.php`: original-manualer (PDF + multipage TIFF) til PICCOLINE/ACP750 — dokumentation, ikke XIOS.
- Sidst nævnt: rb700.dk's RC759-materiale komplementerer Bitarkivet men tilføjer ingen ny *Piccoline*-XIOS-version; til gengæld den eneste kilde til r3.2.

**Konklusion:** For Piccoline/SW1400-linien (planens scope) er svaret nej — kataloget er live-verificeret komplet, og matricen v1.0/v2.2/v2.3/v3.1 står ved magt (med v4.0-notes-korrektionen ovenfor). For økosystemet som helhed er svaret ja: Partner-linien har XIOS 1.0→3.3 med diskettebilleder (herunder r3.2 fra rc700.dk), CDOS-æraen 4.x-6.x inkl. 386-varianter, og CR Diplomat 16 er en helt tredje XIOS-gren. Alle fundne diske ligger i `new-2026-12/` og kan banner-scannes/yderligere analyseres uden ny download.

---

## 3. Verificeret binær sammenligning & teknisk vurdering

Måling på kode/data efter `0x0C00` SYSDAT-præfikset viser, at hele CCP/M-86 3.1-familien (`v1.0`, `v2.3`, `v3.1`) deler samme grundarkitektur, opcode-profil og `LINK-86` `.CON`-struktur:

| Sammenligning | Kode/data-størrelser (delta) | Rå 16B-blokmatch | Rå 8B-blokmatch |
|---|---:|---:|---:|
| `v2.3 XIOS1` -> `v2.3 XIOS4` *(allerede forenet)* | 22.528 B vs 26.240 B (`+3.712 B`) | **48,9 %** | **62,2 %** |
| `v1.0 (SW1400 v1.2)` -> `v2.3 XIOS1` | 22.016 B vs 22.528 B (`+512 B`) | **45,5 %** | **52,9 %** |
| `v2.3 XIOS1` -> `v3.1 XIOS1` | 22.528 B vs 29.056 B (`+6.528 B`) | **34,3 %** | **47,8 %** |
| `v2.3 XIOS4` -> `v3.1 XIOS4` | 26.240 B vs 33.024 B (`+6.784 B`) | **41,6 %** | **53,8 %** |
| `r3.1 XIOS1` -> `r3.1 XIOS4` | 29.056 B vs 33.024 B (`+3.968 B`) | **43,7 %** | **58,3 %** |

*(Da selv 1 bytes adresseforskydning ændrer rå `call`/`jmp`-operander, svarer ~45 % rå 16-byte match i praksis til ca. 90–98 % fælles kildetekst, som allerede bevist af `v2.3 XIOS1` vs `XIOS4`.)*

### Fælles fundament & afgrænsede forskelle
- **Identisk indgangsheader (`@0C00`):** Alle 5 binærer har `jmp init`, `jmp +0x34` og `xt_ticks_per_sec = 60` (`0x3C00` i header-ord).
- **Samme assembler & linker:** RASM-86 `89h`/`8Bh`-forholdet (~1:3,5) og DRI `LINK-86` `.CON`-formatet er ens på tværs af alle versioner, så vores eksisterende UASM + `LINK-86 v1.4`-toolchain kan genbruges direkte.
- **`v1.0 -> v2.3` (`+512 B` for 1-konsol):** Tilføjer VMenu (farve/skærmsluk), DR Net-banner, delt printer/diskette-dialog, `1=gentag,2=afbryd,3=ignorer` og valgfri `NUM_VIR_CONS=4`.
- **`v2.3 -> v3.1` (`+6,5–6,8 KB`):** Tilføjer Multi-iSBX (`iSBX351`, `iSBX488`, `PICCOLINE ADAM-modul`, `PICCOLINE BBC-interface`), `Modem installeret som skriver`, `Illegal Int-28/Xios funktion`-diagnostik, `Tryk ESC for at afbryde` på delt skriver og udvidede dispatch-tabeller (`+0x88` B i XIOS-headeren).

### Arkitekturprincip for én ren kildetekst
For at undgå uoverskuelig `IF`-spaghetti styres kildeteksten af:
1. Én version-parameter (`XIOS_VER`, f.eks. `100`, `220`, `230`, `310`) + `NUM_VIR_CONS` (`1` / `4`).
2. Navngivne **feature-flags** afledt i `xios.inc` (f.eks. `HAS_VMENU`, `HAS_DRNET_STR`, `HAS_MULTI_ISBX`, `HAS_MODEM_PRN`, `HAS_ILLEGAL_TRAP`), så koden tester egenskaber frem for rå versionsnumre.
3. Større helt nye `v3.1`-undersystemer (Multi-iSBX, modem-skriver, illegal-trap) placeres i separate `INCLUDE`-filer under `IF HAS_...` frem for at blive flettet ind midt i `v2.3`-rutiner.

### Partner (SW1500/RC750) vs. Piccoline (SW1400): giver én fælles kildetekst mening? (2026-12-15)

**Spørgsmål (@ravn):** "jeg vil gerne undersøge om partner xios ligner piccoline xios nok til at det giver mening med en enkelt samlet kildetekst".

**Materiale (udtrukket denne session, shas registreret her fordi impls' erne ligger i gitignored `scratch/`):** 5 Partner-`XIOS.CON` fra disk2-afbildninger — v2.0 (`30009620`, 29.184 B, `4abd0f51544c`), r2.1 (`30007364`, 33.280 B, `c021e8fce082`), r2.2 (`30007365`, 33.280 B, `a155598636af`), r3.2 (rc700.dk, 38.656 B, `3add6a1f16e0`), r3.3 (`30007366`, 38.784 B, `38c6cc7e5de9`) + Partner r3.3 `CCPM.SYS` (150.528 B, `c0f5e8cc2470`). Bitarkiv-"r3.3.1" (`30002783`) XIOS.CON er **byte-identisk** med r3.3's (samme sha) — r3.3.1 ændrede ikke XIOS. Piccoline r2.2-orakler genudtrukket med shas matchende Fase 0-posterne. Alle 12 XIOS-binærer deler identical .CON-struktur (128 B-mappeheader, SYSDAT-præfiks, entry-header @`0x0C80`: `jmp init`, `jmp +0x34`, `xt_ticks=60`).

**Metodisk korrektion (berørger §3's rå tal):** §3's rå 16B-blokmatch er inflation fra degenerate zero-/periodisk-fyld-blocks (andel 14–33 %; v1.2 har 33,4 %). Matricen er genberegnet uden degenerate blocks (periodisk mønster med periode ≤ bloklængde, inkl. ren0). Mere fundamentalt: blokmatch måler **byte-identitet, ikke kilde-identitet** — en identisk kildrutine med andre absolute adresseoperander (RAM-layout forskes pr. maskine/version) fejler på blokniveau. Demonstration: probe/IVT-backup-rutinen (punkt 1 herunder) er strukturelt byte-identisk i alle 15 binærer og afviger kun i `mov di/bx`-operander — og alligevel lav blok-score.

**Korrigeret 16B-matrix (uden fyld, "findable at any offset", mindre → større):**

| Par | Rå (§3-metode) | Korrigeret |
|---|---|---|
| par r2.1→r2.2 (samme linje, naboversioner) | 62,3 % | **55,6 %** |
| par r3.2→r3.3 (samme linje, naboversioner) | 60,6 % | **54,1 %** |
| pic v2.3 XIOS1→XIOS4 (samme kilde, -D-flag) | 48,9 % | **40,6 %** |
| CROSS pic v2.2_4→par r2.1 (samme periode) | 44,8 % | **27,8 %** |
| CROSS pic v2.2_1→par r2.1 | 36,1 % | **25,5 %** |
| CROSS pic v1.2→par v2.0 (begge v1.0-æra) | 50,3 % | **25,4 %** |
| CROSS pic v2.3_4→par r3.3 | 38,4 % | **19,4 %** |
| CROSS pic r3.1_4→par r3.3 | 31,6 % | **15,7 %** |

Læsbars: cross-linje ligger i samme **rå** bånd som den *beviste* samme-kilde-forskel (XIOS1 vs XIOS4: 48,9 % rå); korrigeret er cross ~2/3 af samme-kilde-anden-konfig. Både rå og korrigeret tal undervurderer kilde-fællesskabet af samme årsag (adresseoperander).

**Hård evidencia for fælles kilde (uafhængig af blokmetrik):**

> **Proveniens for `mod4_xios.asm` (@ravn 2026-12-16):** den oprindelige **rå** db-drevne disassemblering af ccpm.sys-modul 4, fra *før* læseligheds-arbejdet (ikke "en gammel version"); den læselige kilde er `rc/rc759/xios/`. Header: "RC759 Hardware XIOS" = Piccoline, ikke Partner. mod4's linjenumre matcher ikke den læselige kilde (kilden er dommer), og mod4 er ikke Partner-bevis. Evidensen her er byte-verificeret i binærerne selv, ikke mod4-aafhængig. Se `tasks/memory/reference_rc759_xios_re_2026-11-20.md`.
1. **Maskine-probe + IVT-backup-skelettet er strukturelt byte-identisk i alle 15 binærer** (begge linjer, v1.0→r3.3, incl. begge ccpm.sys): `cmp byte [bx+0x17],0x50` (0x50 = AUTOCONF_SYS_RC759 = Piccoline-systemtype, **ikke** 'P' = Partner) → `jne` → `xor ax,ax` → `push ds/pop es` → `mov di,<RAM-backup-dest>` → **`mov cx,3`** (præcis 3 vektorer: INT 1, INT 3, INT 0xE1) → `mov bx,<ROM-tabel>` → `mov si,[bx]` → `movsw;movsw` → `loop`. Kun adresse-operanderne differer. Dette er den rutine screen-arkitektur-dokumentet §2.3 beskriver (citeret mod4_xios.asm:16823-16892) — verificeret i binærerna selv. *[kendt]*
2. **Identisk dansk meddeleelseskatalog med de samme tegnkorruptioner:** "Grafiksk{rm reserveret" (æ→{), "Tryk p} en tast" (å→}), "Skriver ikke klar", "DynamiskBufferet", "MXdma", "QWERTY" i alle 12 XIOS-binærer. Korruptions-fingerprint = samme ophav, ikke uafhængige tekststykker. 11/12 har "Winchester disk" + "Katalog buffer" (man kun pic r3.1).
3. **Fælles feature-evolution:** "Illegal Int-28" kun i r3-era binærer fra BEGGE linjer (pic r3.1 + par r3.2/r3.3); "1=gentag,2=afbryd,3=ignorer" i pic v2.2/v2.3 + par r2.1/r2.2; identiske tastatur-layout-strenge (v1.2↔par v2.0 deler 33 af 39/95 strenge, herunder QWERTYUIOP[], ASDFGHJKL+, / ZXCVBNM<>?).
4. **Parallel versions-/banner-vokabular:** Piccoline 1.0 Maj 1984 → 2.2 Januar 1985 → 2.3 Marts 1985 → 3.1 Januar 1987; Partner 1.0 April 1984 → 2.1 November 1984 → 2.2 Februar 1985 → 3.2 September 1985 → 3.3 November 1985. Ikke et fælles release-tog (Piccoline har hul Mar 1985→Jan 1987, hvor par r3.x blev udviklet) — men samme versionings-vokabular ("Version"/"Udgave" + samme numrering).
5. **Projektauens kalibrering (linjen over her):** samme kildetekst med forskellige -D-flags (XIOS1 vs XIOS4, byte-identisk-genbygning bevist i Fase 2-4) giver kun 48,9 % rå / 40,6 % korrigeret blokmatch. Blokmatch er derfor en svag proxy for kilde-identitet; de cross-linje-tal (44,8 % rå / 27,8 % korrigeret for samme-perioder) er kompatible med fælles kilde + maskinkonditionerede sektioner + adresse-relokering.

**Maskinkonditionerede forskelle (strukturerede, ikke tilfældige):**
- Partner-XIOS er konsekvent 1,1–2,5 KB større (yderligere hardware-veje).
- Maskinnavne er kompilerings-tid: PICCOLINE-strenge kun i Piccoline-binærer, RC750/"Partner XIOS" kun i Partner-binærer; Partner-discs bærer "Kan ikke køre på PICCOLINE". → **Én kildetekst kompileret pr. maskine — ikke ét universelt binær.** (Screen-dokumentets og memory-nodens "ét samlet XIOS-binær"-formulering holdes ikke i binærerna ved de distribuerede filer; den holdes på kildenniveau.)
- Hardware: Piccoline = 82730 display-lister + 32 KB dedikeret CRT-RAM + blød rulning; Partner = 82730 + 32 KB pixel-RAM @`0xF0000` (9×14-font) — **[RETTELSE 2026-12-16: stod tidligere "6845 CRTC + 24 KB frame-buffer i system-RAM + hard rulning" (screen-arkitektur-dokument §2, *[vurderet]*). 6845-tilskrivningen er forkert: Partner Programmer's Guide v3 §4.1 ("The CRT controller is built around an Intel 82730 text processor", nul hits af "6845") + MAME rc750 (pixmem @0xF0000, ægte font-rendering). Se `plan-partner-hardware-re-2026-12-16.md` §1]**.
- **Tidligere "uafklaret modstrid" om `mov word [0x593d],0x18` [AFKLARET 2026-12-16 — og korrigeret samme dag efter gate-verifikation]:** Byte-scannen fandt 24 KB-reservationen kun i pic v2.3 XIOS1.CON + v2.3 ccpm.sys (ikke i Partner-XIOS.CON'erne). Den citerede disassembly blev midlertidigt antaget tabt, men findes: `scratch/tmp/mod4_xios.asm` (32.007 linjer; header "ccpm.sys — Modul 4: RC759 Hardware XIOS & SYSDAT", offset 0x03AD0-0x12F00). **Korrigeret konklusion [verificeret]:** write'et 0BFD8 `mov word [cs:0x593d],0x18` gates af 0BFD2 `cmp byte [bx+0x17],0x50` — og 0x50 er `AUTOCONF_SYS_RC759` (xios.inc:161; AUTOCONF-feltet `sys_type` ligger på +0x17, variant-bit 5 nulstilles af `and byte [bx+0x17],0xDF`), altså **RC759/Piccoline — ikke Partner**. 0x50 falder tilfældigvis sammen med ASCII 'P', hvilket fristede en Partner-læsning. Vores egen kilde gør det samme: init.asm gater `xios_mx_low_mem_reserve = 0x18` på `sys_type == AUTOCONF_SYS_RC759` (både HAS_V31_EXT- og ELSE-grenen) og fratrækker den fra total-RAM-KB (init.asm 610-615) — præcis som mod4 0C0C0-0C0C9. mod4 og kilden er **enige**; 24 KB-reservationen er **Piccoline-specifik**. **Screen-dokumentets tilskrivning (Piccoline 0 KB / Partner 24 KB) er vendt mod koden** — dennes Partner-gate er en mislæsning af 0x50. Byte-scan-asymmetrien forklares derfor anderledes: reservationen er i pic-binærerne fordi det er en pic-funktion, og fraværer i Partner-XIOS.CON fordi Partner ikke har den. **Læren:** en overbevisende hardware-fortælling (Partner-frame-buffer) blev antaget uden at læse gate-betingelsen — 0x50 = RC759 er nu verificeret tre uafhængige veje (konstant-definition, mod4-gate-struktur, byte-scan-placering).

**Vurdering: JA — én samlet kildetekst er berettiget, og binærvinduet viser at originalerne blev bygget på den måde.** Samme skelet (probe + IVT-backup + meddeleelseskatalog + .CON-struktur + dispatch), maskinkonditionerede hardware-sektioner (82730 vs CRTC/frame-buffer, FDC, SIO), kompilerings-tid maskine-/versions-/konfig-flags. Det er præcis §3's "Arkitekturprincip" (XIOS_VER + feature-flags + INCLUDE-filer) udvidet med en maskine-akse (SW1400/SW1500) ud over den allerede indførte konsol-akse (NUM_VIR_CONS). Blokmålingerne alene undervurderer dette (fyld + adresse-operander-effekt) — instruktionsstruktur- og streng-fingerprint-evidensen er afgørende.

**Maskin-akse introduceret (2026-12-16):** `xios.inc` har nu en `MACHINE`-parameter (`IFNDEF MACHINE / MACHINE EQU 0 / ENDIF` + validering), parallel med `XIOS_VER`/`NUM_VIR_CONS`: `0` = SW1400/Piccoline (default), `1` = SW1500/Partner. Bagudkompatibel — alle 7 Piccoline-orakler forbliver byte-identiske (verificeret med `build_uasm.sh` efter ændringen). Afledte flags (`IS_PARTNER`, `HAS_6845_CRTC` [flavenavn korrigeret 2026-12-16: Partner kører 82730, ikke 6845 — see `plan-partner-hardware-re-2026-12-16.md` §1; endeligt navn sættes i WP2], …) tilføjes når de første Partner-moduler lander.

**Hardware-inventar (grundlag for maskinkonditionel opsplitning):**

| Lag | Indhold | Status |
|---|---|---|
| **Fælles skelet** (byte-strukturelt identisk i alle 15 binærer) | maskine-probe (`sys_type`-tjek mod `0x50`=RC759) + IVT-backup (INT 1/3/0xE1) + dansk meddeleelseskatalog + .CON-struktur (128 B header, SYSDAT-præfiks, entry-header @`0x0C80`) + int28h-dispatch | Allerede i kilde |
| **Piccoline-hardware** (MACHINE=0) | 82730 text-coproc (display.asm), 32 KB dedikeret CRT-RAM @`0xD0000`, PPI 8255 (cassette/iSBX/mem-id/lyd, `0x70-0x76`), WD2797 FDC, iSBX-8251 serial, RTC (`0x5A/0x5C`), palette (`0x180-0x1BE`), blød rulning | Færdig (7 orakler) |
| **Partner-hardware** (MACHINE=1) | 82730 + 32 KB pixel-RAM @`0xF0000` (9×14 DK914-font; hard/soft rulning uafklaret), WD1797-FDC, 8274 MPSC serial, Partner-tastatur/RTC — **[RETTELSE 2026-12-16: stod "6845-CRTC + frame-buffer i system-RAM (hård rulning)" — 6845-forkert, see `plan-partner-hardware-re-2026-12-16.md` §1-§2]** | **Ikke påbegyndt** — egen plan: `plan-partner-hardware-re-2026-12-16.md` |

Partner-XIOS er konsekvent 1,1-2,5 KB større end Piccoline (yderligere hardware-veje).

**Arbejdsplan for Partner-integration (afhængighedsorden):**
1. ✅ Maskin-akse (`MACHINE`-flag) — introduceret 2026-12-16, bagudkompatibel, 7 Piccoline-orakler grønne.
2. Maskine-probe / hukommelses-reservation: 24 KB-reservationen (`xios_mx_low_mem_reserve = 0x18`) gates allerede korrekt i kilden på `sys_type == AUTOCONF_SYS_RC759` (init.asm) — den er Piccoline-for-RC759, **ikke** Partner. for-Partner skal det kortlægges om Partner slet ikke fratrækker hukommelse (byte-scan: reservationen fraværer i Partner-XIOS.CON) + INT 1/3/0xE1-backup pr. maskine. Referencer: `mod4_xios.asm` 0BFD2-0BFD8 (RC759-gate) + 0C0C0-0C0C9 (RAM-KB-fradrag).
3. Partner-display: **[RETTELSE 2026-12-16: ikke en 6845-driver — Partner kører 82730; trinnet bliver en maskine-konfig-udvidelse af den eksisterende 82730-driver (Partner-geometri/timing/CB-tabeller), ikke en ny driver-klasse]**. Referencer: `plan-partner-hardware-re-2026-12-16.md` WP2 + de 5 Partner XIOS.CON-orakler.
4. Partner-FDC + serial (8274) + tastatur + RTC.
5. Byg + byte-verificér mod de 5 Partner XIOS.CON + Partner r3.3 CCPM.SYS (shas logger over).
6. **Scope-beslutning (@ravn):** om SW1500 ind i planens CI-matrice er hans beslutning (planens scope = SW1400; §2.4 registrerer Partner-linien som fundet). Trin 1-2 er non-committal (lægger ikke SW1500 til matricen); trin 3+ forudsætter et eksplicit_go.

**Partner v1.0 (eldste) integrationsforsøg (2026-12-16):** @ravn: prøv at få den ældste Partner-XIOS ind i den fælles kilde ("den ældste … er nok den enkleste").Præcisering: filnavigationen "v2.0" (id `30009620`) bærer banneren **"RC750 XIOS Version 1.0 April 1984"** — den er XIOS **v1.0** (ikke at forveksle med CCP/M-86 v2.0). Piccoline v1.0 bærer **"PICCOLINE XIOS Version 1.0 Maj 1984"**. Samme XIOS-generation, en måned fra hinanden.

*Verificeret denne session (build + binæranalyse — ikke gættet):*
- **Baseline grøn:** alle 7 Piccoline-orakler forbliver byte-identiske (`build_uasm.sh`). `MACHINE=1` producerer i dag **identisk** output med `MACHINE=0` (24.960 B) — ingen MACHINE=1-kodestier endnu.
- **Delt v1.0-rammeværk:** Partner v1.0's entry-header @`0x0C80` matcher kildens `IF NOT HAS_CCPM31`-gren præcise: `xt_xpcns=0`, `xt_nvcns=4`, `xt_nccbs=6`, dispatch-entry `jmp +0x34`. Maskine-probe/IVT-backup-skelettet (`cmp byte [bx+0x17],0x50`) verificeret i **begge** (pic @`0x58b7`, par @`0x668e`).
- **Delt strengkatalog:** 33 af 39 Piccoline-strenge (85 %) genfindes i Partner — dansk meddeleelseskatalog ("Tryk på en tast", "Winchester disk X er ikke initialiseret" …) + tastatur-layoutsstrenge (QWERTYUIOP[], ASDFGHJKL+ …).
- **Maskinkonditionerede forskelle (verificerede):** `xt_nlcbs` pic=3 vs par=1; `xt_dphtab` pic=2 drev (A/B @`0x37CA/0x37DE`, 0 bagefter) vs par=4+ drev (A/B/C/D @`0x3D1A/0x3D2E/0x3D42/0x3D56`, 20 B interval); Piccoline har kassette ("MXcass") + skærmtrim-menu, Partner ikke.
- **Partner-specifik data:** 67 Partner-only "strenge" — **[RETTELSE 2026-12-16 (senere scan): karakteriseringen "6845-glyf-data (8×8)" er forkert. De pågældende områder (f.eks. @`0xCBA`+) er 8086-maskinkode, og Partner XIOS v1.0 indeholder ingen indlejret font-data (9×14-struktur-scan over hele binæret: nul truf ud over tilfældige nul-regioner). Fonten loader boot-ROM'en ved POST (MAME-verificeret); begge maskiner kører 82730]**.
- 16B-blok-overlap kun 3 % — genbekræfter §3's advarsel: blokmatch er en støj-proxy for kilde-identitet (adresse-operander bryder blokke). Stol ikke på den.

**Scope-insight (relevant for beslutningen):** "Den ældste er den enkleste" holder kun delvist. Det **lette** lag (rammeværk + meddeleelseskatalog + tastatur + core-logik) er allerede delt/genskabt — og alligevel mindst i v1.0. Men **dominerende omkostning — hardware-driver-RE (82730-display-konfig + font-sti, WD1797-FDC, 8274 MPSC serial, tastatur/RTC) — er version-uafhængig** (samme maskine-hardware på tværs af alle Partner-XIOS-versioner 1.0→r3.3) [RETTELSE 2026-12-16: stod "6845-CRTC display + font" — 6845-forkert; korrektionen sænker estimatet, da display bliver delt 82730-driver + maskine-konfig i stedet for ny driver-klasse]. At sigte v1.0 minimerer kun logik-/konfig-laget; det undgår ikke hovedarbejdet. Byte-identisk v1.0-integration er derfor et **fler-sessioners RE-arbejde** (mindre end en fra bunden, men reelt), ikke ét session.

**Landing denne session:** analyse + baseline + iterations-harness (`scratch/rc759-xios/partner-build/build_and_diff.sh` bygger MACHINE=1 og diff'er mod Partner v1.0-oraklet). Ingen spekulativ kildeændring — hardware-RE kræver binæret som dommer i fokuserede sessioner. **Scope-fork til @ravn (trin 6):** (a) fuld hardware-driver-RE (fler-session), (b) integrer kun konfig-niveau-forskelle nu, (c) parker Partner-linien.

**Status 2026-12-16 (senere):** @ravn bad om en plan for (a) — fuld hardware-RE, med MAME som redskab til at kortlægge hardwareforskellene. Planen er skrevet som selvstændigt dokument: `plan-partner-hardware-re-2026-12-16.md` (WP0-WP7; MAME rc750 som dynamisk orakel; indeholder 6845->82730-korrektionen med evidens). Samme korrektion er indsat ovenfor som [RETTELSE 2026-12-16]-noten. PROGRESS #26.

---

## 4. Etapeplan

### Fase 0 — Komplet orakelsæt (udført)
1. Hentet `SW1400_r2.2.zip` (`30004537`) til `scratch/rc759-xios/ddhf-cache/` og udtrukket `XIOS1.CON` (`25.472 B`, `91e0053ed63e`) og `XIOS4.CON` (`29.056 B`, `5ad68f6811e3`).
2. Kortlagt alle 7 unikke `XIOS*.CON`-orakler og verificeret at `SW1400 v1.2` (`XIOS v1.0`) er **Concurrent CP/M-86 2.0** (`xt_nvcns=4`, `xt_nccbs=6`, 264 B CCB-tabel uden vinduesstyring, `INT 28h 0..32`, 0 B tail-fixups).

### Fase 1 — Automatiseret funktions- og fixup-diff (udført)
1. Kørt rutine-diff på 429 koderutiner i `v2.3_1`: `v2.2_1` har **93,7 %** (`402/429`) eksakt/relok/patchet match og kun 5 lokaliserede delta-vinduer; `v3.1_1` har **82,8 %** (`355/429`) og udvider `INT 28h` fra `0..53` til `0..76`.
2. Verificeret at `v2.2`, `v2.3` og `v3.1` alle bruger samme `LINK-86` `.CON`-fixup-struktur (2 segment-relokeringer til `xios_hook_timer_seg` / `xios_hook_sec_seg`).

### Fase 2 — Integrér `v2.2` (`SW1400 r2.2` `XIOS1.CON` & `XIOS4.CON`) (udført)
1. Indfør `XIOS_VER` (default `230`, `220` for r2.2) i `xios.asm` / `xios.inc`.
2. Indsæt `IF XIOS_VER GE 230` / `ELSE` / `ENDIF` i de 5 forskelsområder + `int28_fn_53_version`.
3. Udvid `build_uasm.sh` til at bygge og byte-verificere både `v2.2` (`25.472 B` / `29.056 B`) og `v2.3` (`25.728 B` / `29.440 B`).

### Fase 3 — Integrér `v3.1` (`XIOS1.CON` 32.256 B & `XIOS4.CON` 36.224 B) (udført)
1. Udskil nye `v3.1`-undersystemer (Multi-iSBX, modem-skriver, illegal Int-28/XIOS trap) i egne `INCLUDE`-filer under `IF HAS_...`.
2. Indfør `v3.1`-ændringerne i eksisterende moduler ét modul ad gangen, så `v2.2` og `v2.3` holdes grønne i hele forløbet.
3. Udvid `build_uasm.sh` til at bygge og byte-verificere `v2.2`, `v2.3` og `v3.1` (`XIOS1` + `XIOS4`).

### Fase 4 — Integrér `v1.0` (`SW1400 v1.2`, Concurrent CP/M-86 2.0) (udført)
1. Tilpas header/CCB (`xt_nvcns=4`, `xt_nccbs=6`, 264 B CCB uden vinduesstyring, `INT 28h 0..32`, ingen far-hooks) under `IF HAS_CCPM31` samt `crtdata.asm` (`IF NOT HAS_CCPM31`).
2. Indført 5 `*_v10.asm`-moduler (`display_v10.asm`, `disk_v10.asm`, `serial_v10.asm`, `rtc_v10.asm`, `init_v10.asm`) i `v1.0`'s eksakte modullayout med symbolske labels, danske kommentarer og `hardware.inc`/`RTM_MX_*`-symboler.
3. Verificeret via `build_uasm.sh`: `v1.0 XIOS1.CON` (`24.960 B` + `256 B` trailing `00`-padding i dist-fil) samt alle 6 `v2.2`/`v2.3`/`v3.1`-varianter er 100 % byte-identiske.

### Fase 5 — Fuld `ccpm*.sys`-bygning & CI-matrix
1. Kontrollér om DRI-kernemodulerne og de 7 RSP'er i `SW1400 v1.2`, `r2.2` og `r3.1`/`r3.1a` afviger fra `v2.3`, eller om dele af dem også kræver versionsparametre.
2. Udvid `tasks/rc75x-ccpm/build_all.sh` og GitHub Actions til at bygge og verificere hele CCP/M-86-versionsmatricen automatisk.

### Fase 6 (senere — parkeret) — Concurrent DOS (`SW1458` 4.0 / 4.1 / 5.0)
- **Hvorfor den gemmes til sidst:** Concurrent DOS (`CDOS.SYS` / `CCPM v5.0`) indfører MS-DOS-kompatibilitet og større arkitekturændringer i både kerne-interface og XIOS (`XIOS version 3.0/4.0/5.0`), som ligger ud over CCP/M-86 3.1.
- **Forarbejde når Fase 0–4 er i mål:**
  1. Hent `SW1458` 4.0 (`30002696`–`30002698`) og `5.0` (`30004361`) fra Bitarkivet og udtræk `XIOS*.CON` fra dem samt fra den allerede cachede `CDOS-systemdisk.bin` (`v5.0 August 1988`).
  2. Mål funktions-overlap mod den samlede `v1.0..v3.1` XIOS og afgør på det grundlag, om Concurrent DOS bør integreres via udvidede feature-flags i samme `xios.asm` eller som en separat CDOS-topfil, der deler de fælles hardware-/driver-`INCLUDE`-moduler.
