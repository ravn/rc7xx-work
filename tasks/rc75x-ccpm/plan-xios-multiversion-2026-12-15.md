# Plan: Én samlet RC759 XIOS-kildetekst til alle versioner

**Dato:** 2026-12-15
**Status:** Undersøgelse og etapeplan (ingen kodeændringer endnu)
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
| **SW1400 v1.2** (`30004536`) | `PICCOLINE XIOS Version 1.0 Maj 1984` | `xios.con` (`25.216 B`, kun 1-konsol) | `47a7ad82be2d` | Cachet i `tasks/rc75x-ccpm/dist/sw1400-v1.2/xios.con` |
| **Piccoline v1.40** (`30004324`) | `PICCOLINE XIOS version 2.3 - Marts 1985` | Indlejret i `Piccoline_v1.40.imd` | *(v2.3-familien)* | Cachet i `ddhf-cache/` — ikke ny XIOS-version |
| **SW1400 r2.2** (`30004537`) | *Ukendt (ikke hentet endnu)* | `SW1400_r2.2.zip` i Bitarkivet | — | **Ikke cachet lokalt endnu** (hentes i Fase 0) |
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

---

## 4. Etapeplan

### Fase 0 — Komplet orakelsæt (CCP/M-86 3.1)
1. Hent `SW1400_r2.2.zip` (`30004537`) fra DDHF Bitarkivet til `scratch/rc759-xios/ddhf-cache/`, udpak `xios*.con` og tjek om `v2.2` adskiller sig fra `v2.3`.
2. Saml en entydig `SHA256SUMS`-oversigt over alle unikke `XIOS*.CON`-orakler (`v1.0`, evt. `v2.2`, `v2.3_1`, `v2.3_4`, `v3.1_1`, `v3.1_4`).

### Fase 1 — Automatiseret funktions- og fixup-diff
1. Skriv et adresse-normaliseret Python-diffværktøj, der matcher alle rutiner i `v1.0` og `v3.1` mod vores nuværende `v2.3`-kildetekst og klassificerer dem i: *(a) 100 % identiske*, *(b) mindre patch-diffs*, *(c) nye eller fjernede rutiner*.
2. Kortlæg `LINK-86`-fixups i `v1.0` (0 B non-zero tail-fixups) og `v3.1` (`24 B` / `55 B` non-zero tail-fixups) samt header-udvidelsen i `v3.1` (`+0x88` B).

### Fase 2 — Integrér `v1.0` (SW1400 v1.2) og evt. `v2.2`
1. Indfør `XIOS_VER` + første sæt feature-flags i `xios.asm` / `xios.inc`.
2. Tilpas de berørte moduler i `tasks/rc75x-ccpm/rc/rc759/xios/` til `v1.0` (og `v2.2`, hvis forskellig fra `v2.3`).
3. Udvid `build_uasm.sh` til at bygge og byte-verificere både `v1.0` (`25.216 B`) og `v2.3` (`25.728 B` / `29.440 B`).

### Fase 3 — Integrér `v3.1` (`XIOS1.CON` 32.256 B & `XIOS4.CON` 36.224 B)
1. Udskil nye `v3.1`-undersystemer (Multi-iSBX, modem-skriver, illegal Int-28/XIOS trap) i egne `INCLUDE`-filer under `IF HAS_...`.
2. Indfør `v3.1`-ændringerne i eksisterende moduler ét modul ad gangen, så `v1.0` og `v2.3` holdes grønne i hele forløbet.
3. Udvid `build_uasm.sh` til at bygge og byte-verificere **samtlige** `XIOS*.CON`-varianter i CCP/M-86 3.1-familien fra samme kildetekst.

### Fase 4 — Fuld `ccpm*.sys`-bygning & CI-matrix
1. Kontrollér om DRI-kernemodulerne og de 7 RSP'er i `SW1400 v1.2` og `r3.1`/`r3.1a` er identiske med `v2.3`, eller om dele af dem også kræver versionsparametre.
2. Udvid `tasks/rc75x-ccpm/build_all.sh` og GitHub Actions til at bygge og verificere hele CCP/M-86 3.1-versionsmatricen automatisk.

### Fase 5 (senere — parkeret) — Concurrent DOS (`SW1458` 4.0 / 4.1 / 5.0)
- **Hvorfor den gemmes til sidst:** Concurrent DOS (`CDOS.SYS` / `CCPM v5.0`) indfører MS-DOS-kompatibilitet og større arkitekturændringer i både kerne-interface og XIOS (`XIOS version 3.0/4.0/5.0`), som ligger ud over CCP/M-86 3.1.
- **Forarbejde når Fase 0–4 er i mål:**
  1. Hent `SW1458` 4.0 (`30002696`–`30002698`) og `5.0` (`30004361`) fra Bitarkivet og udtræk `XIOS*.CON` fra dem samt fra den allerede cachede `CDOS-systemdisk.bin` (`v5.0 August 1988`).
  2. Mål funktions-overlap mod den samlede `v1.0..v3.1` XIOS og afgør på det grundlag, om Concurrent DOS bør integreres via udvidede feature-flags i samme `xios.asm` eller som en separat CDOS-topfil, der deler de fælles hardware-/driver-`INCLUDE`-moduler.
