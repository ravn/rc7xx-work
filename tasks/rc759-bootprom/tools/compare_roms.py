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

'regions' tager de haendtverificerede v2.1-regioner (reference_piccoline_bootprom.md)
og genfinder dem pr. indhold i alle andre PROM'e, uanset offset — den hurtigste
vej til at symbolisere en ukendt PROM, og en konsistens-orakel for klassifikatoren.

'provenans' sammenligner MAME-kopien med den genhentede rc700.dk-download byte for
byte og besvarer dermed 'er den PROM vi dissekerede, ogsa den rc700.dk udgiver?'.

ROM-filerne er IKKE i git (mame/roms/ er gitignored); tabellen nedenfor er den
durable reference: fil, kilde-URL og forventet checksum, sa de kan genskabes.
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
        "dirs": ["scratch/tmp/romdl", "mame/roms/rc750", "mame/roms/rc759"],
        "size": 32768,
        "crc": 0x32D220C0,
        "sha1": "79bcb71f1ef56fd5b7ee0c89d62665a240d63248",
        "eprom": "ROE114 + ROE115",
        "source": f"{SITE}/RC750_ROM_v6.0_ROE114-ROE115/files/RC750_ROM_v6.0-ROE114-ROE115.rom",
        "note": "RC750 ( forgænger); ikke i nogen MAME rom-definition",
    },
    "rod398-test": {
        "file": "rc759-test.rom",
        "dirs": ["mame/roms/rc759", "mame/roms/rc750"],
        "size": 16384,
        "crc": 0x37BB9BF8,
        "sha1": "bc9ea2faf38bcff7b0cf6cd4382908758a187938",
        "eprom": "ROD398 (den ene halvdel af RC750-parret ROD398/ROD399)",
        "source": None,
        "note": ("UVERIFICT [G]: registeret paastaar 'identisk med RC750 lav-byte "
                 "EPROM', men ingen af 6 skive/interleave-hypoteser matcher "
                 "rc750-6.0 (ROE114/115; andet EPROM-saet end ROD398/99). Alene "
                 "ubrugelig (every-other-byte)."),
    },
}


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


def locate(entry):
    for d in entry["dirs"]:
        p = os.path.join(workspace_root(), d, entry["file"])
        if os.path.isfile(p):
            return p
    return None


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


# Download-mappen holder de filer der er hentet fra rc700.dk med deres oprindelige
# (anderledes) filnavn. Den holdes adskilt fra entry["dirs"], sa 'provenans' kan
# sammenligne to uafhaengige kopier i stedet for en fil med sig selv.
DOWNLOAD_DIRS = ["scratch/tmp/romdl"]


def locate_download(entry):
    """Finder den lokalt gemte rc700.dk-download (opkaldt efter URL-basenavnet).

    Eksempel: rc759-1-2.1 -> entry['file'] = 'rc759-1-2.1.rom' i mame/roms/rc759,
    mens download'en hedder 'RC759-ROM-v1-2.1_ROA956-ROA955.rom' i scratch/tmp/romdl.
    De to er forskellige filer paa disken og sammenlignes derfor som sa'danne."""
    if not entry.get("source"):
        return None
    base = entry["source"].rsplit("/", 1)[-1]
    for d in entry["dirs"] + DOWNLOAD_DIRS:
        p = os.path.join(workspace_root(), d, base)
        if os.path.isfile(p):
            return p
    return None


def cmd_provenans():
    """Byte-sammenligning: MAME-kopi mod rc700.dk-download, pr. PROM med ekstern kilde."""
    print(f"{'nøgle':14s} {'afgørelse':34s} download")
    fejl = 0
    for k, e in ROMS.items():
        if not e.get("source"):
            print(f"{k:14s} {'INGEN EKSTERN KILDE':34s} -")
            continue
        prim, dl = locate(e), locate_download(e)
        if prim and dl and os.path.samefile(prim, dl):
            # entry['file'] er identisk med URL-basenavnet (rc750-6.0): der findes
            # kun EN kopi paa disken, sa 'IDENTISK' vaere en cirkulaer paastand.
            print(f"{k:14s} {'KUN ÉN KOPY (ej provenstjek)':34s} "
                  f"{os.path.relpath(dl, workspace_root())}")
            continue
        if not prim:
            print(f"{k:14s} {'PRIMAR FIL MANGLER':34s} {dl or '-'}")
            fejl += 1
            continue
        if not dl:
            print(f"{k:14s} {'DOWNLOAD MANGLER':34s} hent: {e['source']}")
            fejl += 1
            continue
        a, b = open(prim, "rb").read(), open(dl, "rb").read()
        # Laengden tjekkes FOERT: zip() over to ulange skiver giver 0 diff i det
        # mindste og ville dermed vaere en vakuum-sandhed (se memory om klassifikatorer).
        if len(a) != len(b):
            dom = f"STOERRELSE {len(a)} vs {len(b)}"
            fejl += 1
        else:
            ndiff = sum(1 for x, y in zip(a, b) if x != y)
            dom = "IDENTISK" if ndiff == 0 else f"AFVIGER {ndiff} byte"
            fejl += (ndiff != 0)
        # SHA1-traaden fanger det tilfaelde at de to kopier er enige med hinanden
        # men begge afviger fra registerets haendtverificerede vaerdi.
        sha = hashlib.sha1(b).hexdigest()
        if e.get("sha1") and sha != e["sha1"]:
            dom += f" (SHA1 != register: {sha[:12]})"
            fejl += 1
        print(f"{k:14s} {dom:34s} {os.path.relpath(dl, workspace_root())}")
    print(f"\nSAMLET: {'OK' if fejl == 0 else f'FEJL ({fejl})'}")
    return 0 if fejl == 0 else 1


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


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    cmd = sys.argv[1]
    args = sys.argv[2:]
    if cmd == "ident":
        cmd_ident()
    elif cmd == "provenans":
        sys.exit(cmd_provenans())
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
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
