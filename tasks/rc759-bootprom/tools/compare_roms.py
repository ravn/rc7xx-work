#!/usr/bin/env python3
"""
compare_roms.py — Inventar, identitet og byte-delta for RC759/RC759 PROM-billeder.

Sammenligner PROM-versionerne fra rc700.dk/software.php (Boot PROM og RC750 ROM)
og producerer: identitetstabel (crc32/sha1), parvis diff-matrix, klyngede
byte-delta mellem to valgte ROMs, og streng-inventar (version-/feature-strenge).

Kør fra workspace-roden:
    python3 tasks/rc759-bootprom/tools/compare_roms.py ident
    python3 tasks/rc759-bootprom/tools/compare_roms.py matrix
    python3 tasks/rc759-bootprom/tools/compare_roms.py diff rc759-1-5.1 rc759-2-5.1
    python3 tasks/rc759-bootprom/tools/compare_roms.py strings rc759-2-4.0 --min 6
    python3 tasks/rc759-bootprom/tools/compare_roms.py regions
    python3 tasks/rc759-bootprom/tools/compare_roms.py provenans
    python3 tasks/rc759-bootprom/tools/compare_roms.py hent
    python3 tasks/rc759-bootprom/tools/compare_roms.py manifest
    python3 tasks/rc759-bootprom/tools/compare_roms.py overlap

'overlap' maaler INDHOLTS-overlap (andel af v2.1's 64-byte vinduer der genfindes
andra steder i de andre PROM'e) og er det korrekte svar pa 'hvilken PROM ligner den
dissekerede mest?' — 'matrix' teller nemligt forskudt men identisk indhold som
forskelligt. Kolumen TJEK-50Hz er en positiv kontrol: den SKAL vaere ~100% for
5.1/4.0-familien, ellers er maalingen i stykker.

'regions' tager de haendtverificerede v2.1-regioner (reference_piccoline_bootprom.md)
og genfinder dem pr. indhold i alle andre PROM'e, uanset offset — den hurtigste
vej til at symbolisere en ukendt PROM, og en konsistens-orakel for klassifikatoren.

'provenans' sammenligner MAME-kopien med den commiterede rc700.dk-arkivkopi byte for
byte og besvarer dermed 'er den PROM vi dissekerede, ogsa den rc700.dk udgiver?'.
Naar der kun findes EN fysisk kopi, meldes bevidst 'KUN ÉN KOPY' (par-tjekket ville
vaere cirkulaert) og filen checkes alene mod registerets SHA1.

'hent' downloader de manglende PROM'e fra rc700.dk ned i roms/arkivet og verificerer
crc32+sha1 foer filen laegges pa disk. 'manifest' udskriver arkivets indhold; med
--skriv skriver det roms/MANIFEST.md, saa tabellen er genereret og ikke kan drive.

ROM-filerne ligger i git under tasks/rc759-bootprom/roms/ (arkivet, med rc700.dk's
egne filnavne); mame/roms/ er gitignored. ROMS-tabellen nedenfor er den ene sande
kilde for filnavn, kilde-URL og forventet checksum.
"""

import os
import re
import sys
import zlib
import hashlib
import itertools

# --- ROM-register -----------------------------------------------------------
# Alle CRC-felter er verifieret mod MAME's rom-definition (rc759.cpp/rc750.cpp)
# eller mod den downloadede fil foer første brug. "source" er rc700.dk-stien.
SITE = "https://rc700.dk/software"
ROMS = {
    "rc759-1-2.1": {
        "file": "rc759-1-2.1.rom",
        "dirs": ["mame/roms/rc759"],
        "size": 32768,
        "crc": 0x3A777D56,
        "sha1": "a8592d61d5e1f92651a6f5e41c4ba14c9b6cc39b",
        "eprom": "ROA956 (hi) + ROA955 (lo)",
        "source": f"{SITE}/RC759_ROM_v1-2.1_ROA956-ROA955/files/RC759-ROM-v1-2.1_ROA956-ROA955.rom",
        "note": "Allerede reverse-engineeret (reference_piccoline_bootprom.md)",
    },
    "rc759-1-5.1": {
        "file": "rc759-1-5.1.rom",
        "dirs": ["mame/roms/rc759"],
        "size": 32768,
        "crc": 0xE1D53845,
        "sha1": "902dc5ce28efd26b4f9c631933e197c2c187a7f1",
        "eprom": "ROB612 (hi) + ROB611 (lo)",
        "source": f"{SITE}/RC759_ROM_v1-5.1_ROB612-ROB611/files/RC759_ROM_v1-5.1_ROB612-ROB611.rom",
        "note": "Nyeste RC759-ROM, Piccoline I",
    },
    "rc759-2-4.0": {
        "file": "rc759-2-4.0.rom",
        "dirs": ["mame/roms/rc759"],
        "size": 32768,
        "crc": 0xD3CB752A,
        "sha1": "f50afe5dfa1b33a36a665d32d57c8c41d6685005",
        "eprom": "ROB553 (hi) + ROB552 (lo)",
        "source": f"{SITE}/RC759_ROM_v2-4.0_ROB553-ROB552/files/RC759_ROM_v2-4.0_ROB553-ROB552.rom",
        "note": "Ifoelge rc700.dk fundet i PICCOLINE II (8 MHz-udgave)",
    },
    "rc759-2-5.1": {
        "file": "rc759-2-5.1.rom",
        "dirs": ["mame/roms/rc759"],
        "size": 32768,
        "crc": 0x00A31948,
        "sha1": "23c4473c641606a56473791773270411d1019248",
        "eprom": "ROB614 (hi) + ROB613 (lo)",
        "source": f"{SITE}/RC759_ROM_v2-5.1_ROB614-ROB613/files/RC759_ROM_v2-5.1_ROB614-ROB613.rom",
        "note": "Nyeste ROM, Piccoline II",
    },
    "rc750-6.0": {
        "file": "RC750_ROM_v6.0-ROE114-ROE115.rom",
        "dirs": ["mame/roms/rc750", "mame/roms/rc759"],
        "size": 32768,
        "crc": 0x32D220C0,
        "sha1": "79bcb71f1ef56fd5b7ee0c89d62665a240d63248",
        "eprom": "ROE114 + ROE115",
        "source": f"{SITE}/RC750_ROM_v6.0_ROE114-ROE115/files/RC750_ROM_v6.0-ROE114-ROE115.rom",
        "note": ("RC750 ( forgænger); MAME-def rom_start(rc750v6) tiloejer den "
                 "(2026-12, upcommitted i mame-gren), INDEN var den i ingen def."),
    },
    "rod398-test": {
        "file": "rc759-test.rom",
        "dirs": ["mame/roms/rc759", "mame/roms/rc750"],
        "size": 16384,
        "crc": 0x37BB9BF8,
        "sha1": "bc9ea2faf38bcff7b0cf6cd4382908758a187938",
        "eprom": "ROD398 (den ene halvdel af RC750-parret ROD398/ROD399)",
        "source": None,
        "note": ("IDENTISK med ROD398.bin [V 2026-12-17: crc32+sha1 ens]. Matchede "
                 "aldrig rc750-6.0 (ROE114/115; andet EPROM-saet) — forventet. "
                 "Ikke committet, men genskabelig: byte-identisk med den "
                 "committede ROD398.bin."),
    },
    "rod398": {
        "file": "ROD398.bin",
        "dirs": ["mame/roms/rc750"],
        "size": 16384,
        "crc": 0x37BB9BF8,
        "sha1": "bc9ea2faf38bcff7b0cf6cd4382908758a187938",
        "eprom": "ROD398 (lige/lav byte-plan i v4.3-parret)",
        "source": None,
        "note": ("RC750 diagnostik-ROM V.4.3 'TEST, V.4.3' med snooper (booter "
                 "alligevel til CP/M A> — snapshot-bevist). Herkomst ikke "
                 "dokumenteret (dumps ankom sept. 2026). Arkiveret 2026-12-17 — "
                 "fandtes kun i gitignede mapper."),
    },
    "rod399": {
        "file": "ROD399.bin",
        "dirs": ["mame/roms/rc750"],
        "size": 16384,
        "crc": 0x53C8B085,
        "sha1": "53bfa9d77549281aa8266cb3a20b0aa84a0e6dc4",
        "eprom": "ROD399 (ulige/hoej byte-plan i v4.3-parret)",
        "source": None,
        "note": ("Hoj byte-plan i RC750 v4.3. fandtes praecis i ÉN kopi paa disk "
                 "foer arkivering 2026-12-17; ingen anden kilde kendes."),
    },
    "rc750-4.3": {
        "file": "RC750_V4.3-linear_ROD398-ROD399.rom",
        "dirs": ["scratch"],
        "size": 32768,
        "crc": 0x731D2F46,
        "sha1": "9f609c6bfd6ce050c9ede54157898e4200303912",
        "eprom": "ROD398 (lige) + ROD399 (ulige), interleave",
        "source": None,
        "note": ("Lineær rekonstruktion af v4.3-parret: linear[0::2]==ROD398 og "
                 "linear[1::2]==ROD399 [V 2026-12-17]. Grundlag for "
                 "variants/rc750-4.3.asm (14524 linjer) + "
                 "rc750-4.3-extraction.md. Reset-vektor FA EA 00 00 F8 FF "
                 "@0x7FF0. Regenerérbar fra parret, men arkiveres saa korpuset "
                 "er selvstaendigt."),
    },
}


# Arkivet er den commiterede samling af rc700.dk-downloadene, gemt med DERES
# oprindelige (anderledes) filnavn. Det holdes adskilt fra entry["dirs"] (MAME's
# navne), sa 'provenans' kan sammenligne to fysiske kopier i stedet for en fil med
# sig selv. Checksums styres entydigt af ROMS; 'hent' verifikation tjekker crc+sha1.
ARCHIVE_DIR = "tasks/rc759-bootprom/roms"
DOWNLOAD_DIRS = [ARCHIVE_DIR, "scratch/tmp/romdl"]


def workspace_root():
    # Workspaceroden er 3 niveau over tools/ (tasks/rc759-bootprom/tools). Den
    # udledes fra filplaceringen, så værktøjerne kan køre fra enhver cwd; RC7XX_ROOT
    # overstyrer (f.eks. hvis workspacet er checked ud et andet sted).
    env = os.environ.get("RC7XX_ROOT")
    if env:
        return env
    guess = os.path.dirname(os.path.dirname(os.path.dirname(
        os.path.dirname(os.path.abspath(__file__)))))
    if os.path.isdir(os.path.join(guess, "mame", "roms")):
        return guess
    return os.getcwd()


def url_base(entry):
    """rc700.dk'ens eget filnavn (URL-basenavnet), fx
    'RC759-ROM-v1-2.1_ROA956-ROA955.rom' — anderledes end MAME-navnet."""
    src = entry.get("source")
    return src.rsplit("/", 1)[-1] if src else None


def locate_in(dirs, name):
    for d in dirs:
        p = os.path.join(workspace_root(), d, name)
        if os.path.isfile(p):
            return p
    return None


def locate_mame(entry):
    """Den kopi MAME bruger (entry['file'] i mame/roms/...)."""
    return locate_in(entry["dirs"], entry["file"])


def locate_download(entry):
    """Arkiv-kopien: rc700.dk-downloaden med sit oprindelige filnavn.

    Findes i tasks/rc759-bootprom/roms/ (committet); scratch/tmp/romdl/ søges ogsaa
    af historiske aarsager. Eksempel: rc759-1-2.1 har MAME-navnet 'rc759-1-2.1.rom'
    og arkiv-navnet 'RC759-ROM-v1-2.1_ROA956-ROA955.rom' — to fysiske filer, derfor
    kan 'provenans' sammenligne dem som uafhaengige kopier.

    Lokale artefakter uden ekstern kilde (source=None, fx ROD398/399) hedder i
    arkivet det samme som i MAME (entry['file']), sa fallbacken paa entry['file']
    faar dem fundet paa en frisk clone uden mame/roms-trae."""
    base = url_base(entry) or entry["file"]
    return locate_in(DOWNLOAD_DIRS, base)


def locate(entry):
    # MAME-kopien foretraekkes (det er den, MAME booter med); ellers bruges
    # arkiv-kopien, sa alle underkommandoer ogsaa virker paa en frisk clone uden
    # mame/roms/. Indholdet er det samme (crc32+sha1 haandhaeves i load()).
    return locate_mame(entry) or locate_download(entry)


def load(key):
    entry = ROMS[key]
    path = locate(entry)
    if not path:
        sys.exit(f"FEJL: {key}: fil {entry['file']} ikke fundet i {entry['dirs']}\n"
                 f"      hent fra: {entry['source']}")
    data = open(path, "rb").read()
    if len(data) != entry["size"]:
        sys.exit(f"FEJL: {key}: {len(data)} bytes, forventede {entry['size']}")
    crc = zlib.crc32(data) & 0xFFFFFFFF
    if crc != entry["crc"]:
        sys.exit(f"FEJL: {key}: crc32 {crc:08x} != forventet {entry['crc']:08x}")
    return path, data


def cmd_ident():
    print(f"{'nøgle':14s} {'status':6s} {'size':>6s} {'crc32':>9s}  {'sha1 (12)':12s} fil")
    for k, e in ROMS.items():
        p = locate(e)
        if not p:
            print(f"{k:14s} {'MANGLER':6s} {e['size']:6d} {e['crc']:09x}  {'-':12s} {e['file']}")
            continue
        data = open(p, "rb").read()
        crc = zlib.crc32(data) & 0xFFFFFFFF
        ok = "OK" if (crc == e["crc"] and len(data) == e["size"]) else "FEJL"
        print(f"{k:14s} {ok:6s} {len(data):6d} {crc:09x}  {hashlib.sha1(data).hexdigest()[:12]:12s} {p}")
    print("\nEPROM-par og kilder:")
    for k, e in ROMS.items():
        print(f"  {k:14s} {e['eprom']}")
        print(f"  {'':14s} {e['source'] or '(lokalt MAME-artefakt)'}")
        print(f"  {'':14s} {e['note']}")


def cmd_provenans():
    """Byte-sammenligning: MAME-kopi mod commiteret rc700.dk-arkivkopi, pr. PROM.

    'IDENTISK' kraever TO fysiske filer; med kun én meldes 'KUN ÉN KOPY' og filen
    checkes alene mod registerets haendtverificerede SHA1 (cirkularitets-vagt)."""
    print(f"{'nøgle':14s} {'par-sammenligning':24s} {'SHA1 mod register':20s} kopier")
    fejl = 0
    for k, e in ROMS.items():
        kopier = []
        for p in (locate_mame(e), locate_download(e)):
            if p and not any(os.path.samefile(p, q) for q in kopier):
                kopier.append(p)
        if not e.get("source"):
            par = "INGEN EKSTERN KILDE"
        elif len(kopier) < 2:
            par = "KUN ÉN KOPY"
        else:
            a, b = open(kopier[0], "rb").read(), open(kopier[1], "rb").read()
            # Laengden tjekkes FOER zip(): to ulange skiver giver 0 diff i det
            # mindste, hvilket ville vaere en vakuum-sandhed (se memory-klassifikator).
            if len(a) != len(b):
                par = f"STOERRELSE {len(a)} vs {len(b)}"
            else:
                ndiff = sum(1 for x, y in zip(a, b) if x != y)
                par = "IDENTISK" if ndiff == 0 else f"AFVIGER {ndiff} byte"
        # SHA1-traaden er det eneste reelle bevis naar der kun findes én kopi, og
        # fanger tillige to indbyrdes enige kopier der begge er forkerte.
        shas = [hashlib.sha1(open(p, "rb").read()).hexdigest() for p in kopier]
        if not kopier:
            # 'hent' kan ikke redde en PROM uden ekstern kilde (rod398-test lever
            # alene i mame/roms/). Manglen skal ses, men den er ingen provenans-fejl.
            reg = "MANGLER (internt artefakt)" if not e.get("source") else "MANGLER FIL"
        elif not e.get("sha1"):
            reg = "IKKE I REGISTERET"
        elif all(s == e["sha1"] for s in shas):
            reg = f"OK {shas[0][:12]}"
        else:
            reg = "AFVIGER " + ",".join(s[:12] for s in shas if s != e["sha1"])
        intern_mangler = (not kopier) and (not e.get("source"))
        if not intern_mangler and not (
                par in ("IDENTISK", "KUN ÉN KOPY", "INGEN EKSTERN KILDE")
                and reg.startswith(("OK", "IKKE"))):
            fejl += 1
        rel = " + ".join(os.path.relpath(p, workspace_root()) for p in kopier) or "-"
        print(f"{k:14s} {par:24s} {reg:20s} {rel}")
    print(f"\nSAMLET: {'OK' if fejl == 0 else f'FEJL ({fejl})'}")
    return 0 if fejl == 0 else 1


def verify_entry(data, e):
    """Returnerer None hvis data matcher registeret, ellers en fejlbesked."""
    if len(data) != e["size"]:
        return f"stoerrelse {len(data)} != {e['size']}"
    crc = zlib.crc32(data) & 0xFFFFFFFF
    if crc != e["crc"]:
        return f"crc32 {crc:08x} != {e['crc']:08x}"
    sha = hashlib.sha1(data).hexdigest()
    if e.get("sha1") and sha != e["sha1"]:
        return f"sha1 {sha[:12]} != {e['sha1'][:12]}"
    return None


def cmd_hent():
    """Henter manglende PROM'e fra rc700.dk ned i arkivet, crc+sha1-verificeret.

    Der skrives kun paa disk naar checksums stemmer — en beskadiget download
    efterlader altså ingen fil. Eksisterende arkivfiler gen-tjekkes (ikke gen-hentet)."""
    import urllib.request
    fejl = 0
    for k, e in ROMS.items():
        if not e.get("source"):
            print(f"{k:14s} {'INGEN EKSTERN KILDE':26s} -")
            continue
        target = os.path.join(workspace_root(), ARCHIVE_DIR, url_base(e))
        if os.path.isfile(target):
            bad = verify_entry(open(target, "rb").read(), e)
            print(f"{k:14s} {'ALLEREDE TIL STEDSE' if not bad else 'ARKIV FEJLER':26s} "
                  f"{os.path.relpath(target, workspace_root())}"
                  + (f"  {bad}" if bad else ""))
            fejl += bool(bad)
            continue
        try:
            with urllib.request.urlopen(e["source"], timeout=60) as r:
                data = r.read()
        except Exception as ex:
            print(f"{k:14s} {'DOWNLOAD FEJLEDE':26s} {e['source']}  {ex}")
            fejl += 1
            continue
        bad = verify_entry(data, e)
        if bad:
            print(f"{k:14s} {'DOWNLOAD FORKASTET':26s} {e['source']}  {bad}")
            fejl += 1
            continue
        os.makedirs(os.path.dirname(target), exist_ok=True)
        # Skriver via midlertidig fil: en halvgent fil skal aldrig ligne et arkiv.
        tmp = target + ".part"
        with open(tmp, "wb") as f:
            f.write(data)
        os.replace(tmp, target)
        print(f"{k:14s} {'HENTET (verificeret)':26s} {os.path.relpath(target, workspace_root())}")
    print(f"\nSAMLET: {'OK' if fejl == 0 else f'FEJL ({fejl})'}")
    return 0 if fejl == 0 else 1


MANIFEST_PROSE = """# ROM-arkiv: PROM-billeder for RC759/RC750 (commiteret)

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

"""

MANIFEST_EFTER = """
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
"""


def manifest_lines():
    """Samlet indhold af roms/MANIFEST.md. Genereret — haandskrevne tabeller driver."""
    out = MANIFEST_PROSE.rstrip("\n").split("\n")
    out += ["| fil (rc700.dk's navn) | stoerrelse | crc32 | sha1 | EPROM-par |",
            "|---|---|---|---|---|"]
    for k, e in ROMS.items():
        if not e.get("source"):
            continue
        mangler = "" if locate_download(e) else " **[MANGLER]**"
        out.append(f"| `{url_base(e)}` | {e['size']} | {e['crc']:08x} | `{e['sha1']}` | "
                   f"{e['eprom']} (noegle `{k}`){mangler} |")
    lokale = [(k, e) for k, e in ROMS.items() if not e.get("source")]
    if lokale:
        out += ["", "## Lokale artefakter (ingen ekstern kilde)", "",
                "| fil | stoerrelse | crc32 | sha1 | EPROM-par |",
                "|---|---|---|---|---|"]
        for k, e in lokale:
            mangler = "" if locate_download(e) else " **[MANGLER]**"
            out.append(f"| `{e['file']}` | {e['size']} | {e['crc']:08x} | `{e['sha1']}` | "
                       f"{e['eprom']} (noegle `{k}`){mangler} |")
    out += MANIFEST_EFTER.split("\n")
    return out


def cmd_manifest(skriv=False):
    """Udskriver (eller med --skriv: skriver) roms/MANIFEST.md fra ROMS."""
    lines = manifest_lines()
    if not skriv:
        print("\n".join(lines).rstrip("\n"))
        return 0
    target = os.path.join(workspace_root(), ARCHIVE_DIR, "MANIFEST.md")
    with open(target, "w", encoding="utf-8") as f:
        f.write("\n".join(lines).rstrip("\n") + "\n")
    print(f"skrev {os.path.relpath(target, workspace_root())} "
          f"({sum(1 for l in lines if l.startswith('| `'))} filer)")
    return 0


def cmd_matrix():
    keys = [k for k in ROMS if locate(ROMS[k]) and ROMS[k]["size"] == 32768]
    print("Parvist antal forskellige bytes (32 KB ROMs):")
    for a, b in itertools.combinations(keys, 2):
        da, db = load(a)[1], load(b)[1]
        n = sum(1 for i in range(len(da)) if da[i] != db[i])
        print(f"  {a:14s} vs {b:14s}  {n:6d}  ({100.0 * n / len(da):5.2f}%)")


def clusters(diff_offsets, gap):
    """Slå diff-offsets sammen til klynger; ny klynge ved hul > gap."""
    if not diff_offsets:
        return []
    out, start, prev = [], diff_offsets[0], diff_offsets[0]
    for o in diff_offsets[1:]:
        if o - prev > gap:
            out.append((start, prev))
            start = o
        prev = o
    out.append((start, prev))
    return out


def hexrun(data, s, e, limit=48):
    b = data[s:e + 1]
    if len(b) > limit:
        b = b[:limit]
    return b.hex(" ")


def cmd_diff(a, b, gap=8, ctx=True):
    if a not in ROMS or b not in ROMS:
        sys.exit(f"Ukendt ROM-nøgle. Gyldige: {', '.join(ROMS)}")
    da, db = load(a)[1], load(b)[1]
    if len(da) != len(db):
        sys.exit("Forskellig størrelse — sammenlign kun samstora ROMs")
    offs = [i for i in range(len(da)) if da[i] != db[i]]
    print(f"{a} vs {b}: {len(offs)} forskellige bytes "
          f"({100.0 * len(offs) / len(da):.3f}%) i {len(clusters(offs, gap))} klynge(r)")
    for s, e in clusters(offs, gap):
        print(f"\n  offset {s:04X}-{e:04X}  ({e - s + 1} bytes, fysisk {0xF8000 + s:05X}-{0xF8000 + e:05X})")
        print(f"    {a}: {hexrun(da, s, e)}")
        print(f"    {b}: {hexrun(db, s, e)}")
        if ctx:
            ta = printable(da[max(0, s - 24):min(len(da), e + 25)])
            tb = printable(db[max(0, s - 24):min(len(db), e + 25)])
            if ta or tb:
                print(f"    tekst {a}: {ta}")
                print(f"    tekst {b}: {tb}")


def printable(b):
    s = "".join(chr(c) if 32 <= c < 127 else "." for c in b)
    s = s.strip(".")
    return s if len(s) >= 3 else ""


def cmd_strings(key, minlen=5):
    _, data = load(key)
    print(f"{key}: strenge på mindst {minlen} bogstavelige tegn")
    for m in re.finditer(rb"[\x20-\x7e]{%d,}" % minlen, data):
        print(f"  {m.start():04X}  {m.group().decode('ascii')}")


def strings_of(key, minlen=5):
    _, data = load(key)
    return set(m.group().decode("ascii") for m in
               re.finditer(rb"[\x20-\x7e]{%d,}" % minlen, data))


def is_text(s):
    """Filtrér glyph-bitmaps fra.

    ROMmen indeholder to tegnsæt som rå bitmaps; de ser ud som printbare runs
    ("?c?$?$?" / "8D@@8DD8") men er ikke tekst. Ekte besked-strenge indeholder
    mindst 3 bogstaver efterfollow af mellemrum eller tegnsætning — tærsklen er
    valgt så "CRC error", "Seek error" og "---- MENU ----" består, mens bitmaps
    (få bogstaver, mange symboler) ryger ud.
    """
    letters = sum(1 for c in s if c.isalpha())
    return letters >= 3 and (len(s) - letters) <= max(2, len(s) * 0.6)


def cmd_sdiff(a, b, minlen=5):
    """Hvad er nyt i b vs a, og hvad er forsvundet? Kun ægte tekst-strenge."""
    if a not in ROMS or b not in ROMS:
        sys.exit(f"Ukendt ROM-nøgle. Gyldige: {', '.join(ROMS)}")
    sa, sb = strings_of(a, minlen), strings_of(b, minlen)
    ta, tb = {s for s in sa if is_text(s)}, {s for s in sb if is_text(s)}
    print(f"{a}: {len(sa)} runs / {len(ta)} tekststrenge")
    print(f"{b}: {len(sb)} runs / {len(tb)} tekststrenge")
    print(f"fælles: {len(ta & tb)}")
    print(f"\n=== kun i {b} ({len(tb - ta)}) — nyt i denne version ===")
    for s in sorted(tb - ta):
        print(f"  + {s.strip()[:76]}")
    print(f"\n=== kun i {a} ({len(ta - tb)}) — fraværende i {b} ===")
    for s in sorted(ta - tb):
        print(f"  - {s.strip()[:76]}")


# --- Regionsmodus: genfind indhold på tvers af PROM'erne -------------------
#
# Formål (brugerens indicatie 'de forskellige prommer minder formentligt om
# hinanden'): de haendtverificerede v2.1-regioner er det eneste sted, hvor
# indholdet er læst af et menneske. En region der optræder byte-identisk i en
# ukendt PROM, arver derfor navnet gratis — det er billigere og mere pålideligt
# end at gætte fra statistik. Samtidig er det en konsistens-orakel for
# klassifikatoren: en v2.1-DATA-region der er identisk i en anden PROM må også
# være DATA dér.
#
# Regionerne er fil-offsets (ikke fysiske adresser) fra reference_piccoline_-
# bootprom.md §3, med den målte rettelse at kodeområdet slutter 7A2Ch — resten
# frem til 7F87h er ikke-brændt EPROM (0xFF-run 7A2Dh-7F7Fh, målt).
V21 = "rc759-1-2.1"
V21_REGIONS = [
    (0x0000, 0x009D, "82730-initblokke"),
    (0x009E, 0x01DC, "ikon-defs"),
    (0x01DD, 0x0B8C, "PAL-tegnekort"),
    (0x0B8D, 0x2161, "NTSC-tegnekort"),
    (0x2162, 0x21D1, "scancode-tabel"),
    (0x21D2, 0x2247, "POST-beskeder"),
    (0x2248, 0x22B7, "IVT-prototype"),
    (0x22B8, 0x2378, "snooper-tekster"),
    (0x2379, 0x2479, "bannere"),
    (0x247A, 0x2608, "selftest-menu"),
    (0x2609, 0x26E6, "diag-tabeller"),
    (0x26E7, 0x28AF, "subsystem-diag"),
    (0x28B0, 0x3179, "periferi/FDC-tabeller"),
    (0x317A, 0x3347, "bootloader-menu"),
    (0x3348, 0x35DF, "'CCPM SYS' + net-fejl"),
    (0x35E0, 0x383F, "net-konfig"),
    (0x3840, 0x3843, "segmenthoved"),
    (0x3844, 0x7A2C, "KODE"),
    (0x7A2D, 0x7F7F, "ikke-brændt EPROM"),
    (0x7F88, 0x7FDF, "reset-entry stub"),
    (0x7FE0, 0x7FEF, "FF-padding"),
    (0x7FF0, 0x7FFF, "resetvektor"),
]


def _find_all(hay, needle, limit=4):
    """Alle forekomster af needle i hay (op til `limit`)."""
    hits, i = [], hay.find(needle)
    while i >= 0 and len(hits) < limit:
        hits.append(i)
        i = hay.find(needle, i + 1)
    return hits


def cmd_regions(ref=V21, chunk=256):
    """Genfind hver verificerede v2.1-region i de andre PROM'e, uanset offset.

    Afgørelserne er (målt 2026-11-30):
      IDENT       alt indhold byte-identisk på samme offset
      FORSKYD     alt indhold byte-identisk, men flyttet (typisk +/-3 byte;
                  dataafsnittet i 5.1/4.0-familien ligger 3 byte tidligere)
      DELVIS      en del af chunkene genfundet — indhold er delvist arvet
      FRAVAER     intet chunk genfundet — regionen eksisterer ikke i denne PROM
    Chunk-søgningen går gennem HELE den anden PROM, saa et forskudt dataafsnit
    ikke fejlcategoriseres som 'afvigende': indholdet er der, det står bare et
    andet sted. Forskydningen rapporteres, fordi den fortæller hvor meget der er
    indsat/slettet før regionen — den bedste ledetråd til, hvad-versionerne
    reelt ændrer.
    """
    rb = load(ref)[1]
    keys = [k for k in ROMS if k != ref]
    data = {k: load(k)[1] for k in keys}
    print(f"Regioner verificeret i {ref} — genfundet i de andre PROM'e pr. indhold")
    print("(IDENT = identisk på samme offset; FORSKYD = identisk men flyttet; "
          "DELVIS = nogle chunk genfundet; FRAVAER = intet genfundet; "
          "UDENFOR = regionen ligger uden for dette billede; TRIVIEL = tom region)\n")
    tally = {k: {"IDENT": 0, "FORSKYD": 0, "DELVIS": 0, "FRAVAER": 0, "UDENFOR": 0,
                 "TRIVIEL": 0} for k in keys}
    for a, b, name in V21_REGIONS:
        seg = rb[a:b + 1]
        # TRIVIEL: regioner uden indhold (FF-padding, 4-byte segmenthoved) findes
        # overalt og giver meningsløse IDENT-udsagn. Krav til forskelligartethed
        # er målt: FF-padding har 1 distinkt byte, segmenthovedet 3 byte i alt.
        if len(seg) < 16 or len(set(seg)) <= 2:
            print(f"{a:04X}h-{b:04X}h {name}  ({len(seg)} B) — TRIVIEL, springes over")
            for k in keys:
                tally[k]["TRIVIEL"] += 1
            print()
            continue
        offs = list(range(0, max(len(seg) - 15, 1), chunk))
        nch = len(offs)
        print(f"{a:04X}h-{b:04X}h {name}  ({len(seg)} B, {nch} chunk)")
        for k in keys:
            d = data[k]
            if b >= len(d):
                # Tom skive af en for lille ROM må ALDRIG give '0 byte afviger':
                # zip() afkorter tavse, og 16 KB-billedet rod398-test fik derfor
                # meldt 'identisk' for hele det øverste 16 KB. Sammenlign eksplicit.
                tally[k]["UDENFOR"] += 1
                print(f"    {k:12s} {'UDENFOR':8s} region uden for billedet "
                      f"({len(d)} B)")
                continue
            shifts, found = [], 0
            for c in offs:
                sub = seg[c:c + chunk]
                h = _find_all(d, sub, 1)
                if h:
                    found += 1
                    shifts.append(h[0] - (a + c))
            same = sum(1 for x, y in zip(seg, d[a:b + 1]) if x != y)
            if found == 0:
                tally[k]["FRAVAER"] += 1
                print(f"    {k:12s} {'FRAVAER':8s} intet chunk genfundet "
                      f"({same} byte af {len(seg)} afviger på samme offset)")
            elif found == nch and shifts and min(shifts) == max(shifts) == 0:
                tally[k]["IDENT"] += 1
                print(f"    {k:12s} {'IDENT':8s} {nch}/{nch} chunk identisk på samme offset")
            elif found == nch and shifts and min(shifts) == max(shifts):
                tally[k]["FORSKYD"] += 1
                print(f"    {k:12s} {'FORSKYD':8s} {nch}/{nch} chunk identisk, "
                      f"forskydning {shifts[0]:+d} B (→ {a + shifts[0]:04X}h)")
            else:
                tally[k]["DELVIS"] += 1
                sh = f", mest forekommende forskydning {max(set(shifts), key=shifts.count):+d} B" if shifts else ""
                print(f"    {k:12s} {'DELVIS':8s} {found}/{nch} chunk genfundet "
                      f"({100.0 * found / nch:.0f}%){sh}; {same} byte af {len(seg)} "
                      f"afviger på samme offset")
        print()
    print("=== summer pr. PROM (22 regioner) ===")
    for k in keys:
        t = tally[k]
        print(f"  {k:12s} IDENT {t['IDENT']:2d}  FORSKYD {t['FORSKYD']:2d}  "
              f"DELVIS {t['DELVIS']:2d}  FRAVAER {t['FRAVAER']:2d}")


# Haandverificerede skel i v2.1. TJEK er en region vi VED er genbrugt (50 Hz-fonten,
# reference_rom_variants.md 3): den SKAL vaere ~100% for 5.1/4.0-familien. Er den
# ikke det, er maalingen i stykker — positiv kontrol, ikke et spoergsmaal.
OVERLAP_SPANS = [("DATA", 0x0000, 0x3844), ("KODE", 0x3844, 0x7A2D),
                 ("TJEK-50Hz", 0x01DD, 0x0B8D)]


def sig_windows(data, lo, hi, w):
    """Vinduer i [lo,hi) med mere end 1 distinkt byte.
    Ensartede blokke (00/FF-padding) taelles IKKE med: de genfindes i alle ROMs og
    ville faa overlap-procenten til at bestaa af sig selv — en cirkulaer oracle."""
    return [data[i:i + w] for i in range(lo, max(hi - w + 1, lo), w)
            if len(set(data[i:i + w])) > 1]


def cmd_overlap(ref=V21, w=64):
    """Indholds-overlap: hvor mange af ref's vinduer der genfindes i de andre PROM'e,
    uanset offset. Ra byte-diff duer ikke til spoergsmaalet 'hvilken PROM ligner
    mest?', for de arvede data-regioner ligger forskudt -3/-4 B, saa fast offset
    taeller identisk indhold som forskelligt (matrix siger 92% for alle RC759)."""
    if ref not in ROMS:
        sys.exit(f"FEJL: ukendt noekkel {ref}")
    rd = load(ref)[1]
    print(f"Indholds-overlap mod {ref}: andel af vinduer der genfindes et eller andet "
          f"sted\n(vinduestoerrelse {w} B, ensartede vinduer fratrukket)")
    print(f"  {'PROM':14s} " + "".join(f"{n:>18s}" for n, _, _ in OVERLAP_SPANS))
    for key, e in ROMS.items():
        if key == ref or not locate(e):
            continue
        od = load(key)[1]
        idx = {od[i:i + w] for i in range(max(len(od) - w + 1, 0))}
        cell = []
        for name, lo, hi in OVERLAP_SPANS:
            if hi > len(od):
                cell.append("UDENFOR".rjust(18))
                continue
            ws = sig_windows(rd, lo, hi, w)
            hit = sum(1 for x in ws if x in idx)
            pct = 100.0 * hit / len(ws) if ws else 0.0
            cell.append(f"{hit}/{len(ws)} {pct:5.1f}%".rjust(18))
        print(f"  {key:14s} " + "".join(cell))


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    cmd = sys.argv[1]
    args = sys.argv[2:]
    if cmd == "ident":
        cmd_ident()
    elif cmd == "provenans":
        sys.exit(cmd_provenans())
    elif cmd == "hent":
        sys.exit(cmd_hent())
    elif cmd == "manifest":
        sys.exit(cmd_manifest("--skriv" in args))
    elif cmd == "matrix":
        cmd_matrix()
    elif cmd == "diff" and len(args) >= 2:
        gap = 8
        if "--gap" in args:
            gap = int(args[args.index("--gap") + 1])
        cmd_diff(args[0], args[1], gap)
    elif cmd == "strings" and len(args) >= 1:
        minlen = 5
        if "--min" in args:
            minlen = int(args[args.index("--min") + 1])
        cmd_strings(args[0], minlen)
    elif cmd == "sdiff" and len(args) >= 2:
        minlen = 5
        if "--min" in args:
            minlen = int(args[args.index("--min") + 1])
        cmd_sdiff(args[0], args[1], minlen)
    elif cmd == "regions":
        ref = V21
        if args:
            ref = args[0]
        cmd_regions(ref)
    elif cmd == "overlap":
        cmd_overlap(args[0] if args else V21)
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
