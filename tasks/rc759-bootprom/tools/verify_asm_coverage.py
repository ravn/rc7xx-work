#!/usr/bin/env python3
"""
verify_asm_coverage.py — Er rc759_bootloader_v2.1.asm byte-eksakt med PROMmen?

ASM'en er en TEKST-dekodning (10102 linjer) og kan aldrig vaere byte-identisk med et
binariae. Det målbare spoergsmaal er: hvor mange af PROM'ens 32768 byte der er
repraesenteret af en eksplicit vaerdi i ASM (eller i de to font-.inc), og om de
repraesenterede byte ER PROM'ens byte.

Byte-kilder i ASM, i prioritet:
  1. Byte-annotation:   ; [IP: BA 76 00] ...      (generatorens original-byte)
  2. Offset-annotation: DB 034h, 0FAh ; [01DAh]   (vaerdier laeses som litteraler)
  3. Uden offset:       DB ' Prom checksum e'     (placeres loebende via `cur`)
  4. SYMBOLSK:          DW isr_default_trap, CODE_SEGMENT_BASE
                        Navnet slaas op i EQU-konstanter eller i dekodningens egne
                        etiket-adresser (se LABELS). Kan det ikke slaas op, bliver
                        byte'et et hul — det er den aegte "ikke repræsenteret"-mængde.
  5. %include font_*.inc pa deres opmaalte intervaller

Offset-tolking (verificeret i reference_piccoline_bootprom.md): ROM_off =
SEGMENT_BASE + annoteret offset. Annotationer er SEGMENT-relative; kommentarernes
blokrange "(2162h - 21D2h)" er derimod ABSOLUTE ROM-offsets og bruges kun til at
saette den loebende placeringspointer. RAM_0000 (AT 0000h) er deklarerede
RAM-variable med pladsholdervaerdier — de er IKKE PROM-indhold og holdes uden for,
ellers male oraklet pladsholdere som PROM-byte og lyver om baade daekning og lighed.

Koer fra workspace-roden:
    python3 tasks/rc759-bootprom/tools/verify_asm_coverage.py [--detalje]
"""
import ast
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import compare_roms as C

TASK = os.path.dirname(HERE)
ASM = os.environ.get("RC759_ASM") or os.path.join(TASK, "rc759_bootloader_v2.1.asm")

# Segmentbase -> ROM-offset. RAM_0000 er bevidst udeladt (pladsholdere, ej brændt ind).
SEG_ROM = {"DATA_F800": 0x0000, "CODE_FB84": 0x3840,
           "RESET_FFF8": 0x7F80, "RESET_FFFF": 0x7FF0}

# WP1-override: RC759_SEG_ROM="NAVN=HEXOFF,..." udvider/retter SEG_ROM, saa
# checkeren kan bruges paanynet RC750-profiler (CODE_F951) og v2.1's
# VECT_FFF8/STUB_FFF8 uden at røre hardcoded-defaulten.
_seg_rom_env = os.environ.get("RC759_SEG_ROM", "")
for _pair in _seg_rom_env.split(","):
    _pair = _pair.strip()
    if not _pair:
        continue
    _name, _, _off = _pair.partition("=")
    SEG_ROM[_name.strip().upper()] = int(_off.strip(), 16)

RE_SEG = re.compile(r"^\s*SEGMENT\s+(\w+)\s+AT\b", re.I)
RE_ORG = re.compile(r"^\s*ORG\s+0?([0-9A-Fa-f]+)h\s*$", re.I)
RE_BLOCK = re.compile(r"^\s*;\s*(?:---|SECTION).*?\(\s*(?:ROM offset\s+|ROM\s+)?"
                      r"([0-9A-Fa-f]{4})h\s*-\s*([0-9A-Fa-f]{4})h[^)]*\)", re.I)
RE_ANNOT = re.compile(r"\[\s*([0-9A-Fa-f]{4})\s*:\s*((?:[0-9A-F]{2}[ ]?)+)\]", re.I)
RE_DATAOFF = re.compile(r"\[\s*([0-9A-Fa-f]{4})h\s*\]")
RE_TIMES = re.compile(r"^\s*(?:[\w.]+\s*:\s*)?TIMES\s+(\d+)\s+(DB|DW|DD)\s+(.+?)\s*$", re.I)
RE_ALIGN = re.compile(r"^\s*(?:[\w.]+\s*:\s*)?ALIGN\s+(\d+)\s*(?:,\s*(?:DB|DW)\s+(.+?)\s*)?$", re.I)
RE_DIR = re.compile(r"^\s*(?:[\w.]+\s*:\s*)?(DB|DW|DD)\s+(.+?)\s*$", re.I)
RE_ANYDIR = re.compile(r"^\s*(?:[\w.]+\s*:\s*)?(?:DB|DW|DD|TIMES|ALIGN)\b", re.I)
RE_EQU = re.compile(r"^\s*([A-Za-z_]\w*)\s+EQU\s+(\S.*?)\s*(?:;.*)?$", re.I)
RE_LABELS = re.compile(r"(?:^|[\s,])([A-Za-z_][\w.]*)\s*:(?![\w:])")
RE_HEX_IN_EXPR = re.compile(r"(?<![\w.])(\d[0-9A-Fa-f]*)[hH](?![\w])")
RE_INC_DB = re.compile(r"^\s*DB\s+0([0-9A-Fa-f]{2})h")
RE_INC_DW = re.compile(r"^\s*DW\s+0([0-9A-Fa-f]{4})h")
WIDTH = {"DB": 1, "DW": 2, "DD": 4}

# Font-intervallerne er opmaalet og oraklet i verify_font_incs.py; de gentages her
# kun som PLACERING — den oracle tjekker fortsat at .inc-indhold er PROM's byte.
FONT_INTERVALS = [("font_50hz_dk710.inc", 0x01DD, 0x0B8D),
                  ("font_60hz_dk914.inc", 0x0B8D, 0x12C3),
                  # Ubenyttet post (tegnkode 5Fh), fylt 1:1 fra PROM-biletet i .inc
                  # og stadfestet av alle tre systerkjernene; tidlegare rekna som hol.
                  ("font_60hz_dk914.inc", 0x12C3, 0x12E0),
                  ("font_60hz_dk914.inc", 0x12E0, 0x2162)]


def const_eval(expr, env):
    """Evaluerer en EQU-hoejre side: kun heltal, navne fra env, + - * / & | ^ ~ << >>."""
    py = RE_HEX_IN_EXPR.sub(lambda m: str(int(m.group(1), 16)), expr)
    node = ast.parse(py, mode="eval").body

    def ev(n):
        if isinstance(n, ast.Constant) and isinstance(n.value, int):
            return n.value
        if isinstance(n, ast.Name):
            return env[n.id]
        if isinstance(n, ast.UnaryOp):
            v = ev(n.operand)
            if isinstance(n.op, ast.USub):
                return -v
            if isinstance(n.op, ast.Invert):
                return ~v
        if isinstance(n, ast.BinOp):
            l, r = ev(n.left), ev(n.right)
            op = n.op
            if isinstance(op, ast.Add):
                return l + r
            if isinstance(op, ast.Sub):
                return l - r
            if isinstance(op, ast.Mult):
                return l * r
            if isinstance(op, ast.BitAnd):
                return l & r
            if isinstance(op, ast.BitOr):
                return l | r
            if isinstance(op, ast.BitXor):
                return l ^ r
            if isinstance(op, ast.LShift):
                return l << r
            if isinstance(op, ast.RShift):
                return l >> r
        raise ValueError(expr)

    return ev(node)


def num_value(tok, env):
    """En literal eller et navn -> heltal, eller None hvis uoploeseligt symbol."""
    t = tok.strip()
    if not t:
        return None
    try:
        # Raekkefoelgen vaesentelig: 0B000h er hex (0xB000), IKKEn binær — en
        # 0b-foer-test laeser det som binært og giver None, som males som et hul.
        # Hex-literaler starter med et ciffer (0-9). Symboler der slutter paa 'h'
        # (fx '..._refresh') er etiketter og skal slaaes op i env.
        if t[-1] in "hH" and t[0].isdigit():
            return int(t[:-1], 16)
        if t.lower().startswith("0b") and t[2:].isdigit():
            return int(t, 2)
        if t.isdigit():
            return int(t)
    except ValueError:
        pass
    return env.get(t)          # EQU-konstant eller dekodningens etiket-adresse


def data_items(text, width, env):
    """'0ABh, 0, 'Prom', label' -> [(bytes|None, bredde), ...].

    Bredde followes med for at et uoploeseligt symbol (None) skal besaeette sine
    byte alligevel — ellers forskydes alle efterfoelgende linjer og oraklet male
    uskyldige linjer som afvigelser.
    """
    out, i, n = [], 0, len(text)
    while i < n:
        while i < n and text[i] in " ,\t":
            i += 1
        if i >= n:
            break
        q = text[i]
        if q in "'\"":
            j = text.find(q, i + 1)
            if j < 0:
                out.append((None, width))
                break
            try:
                out.append((text[i + 1:j].encode("latin-1"), j - i - 1))
            except UnicodeEncodeError:
                out.append((None, width))
            i = j + 1
            continue
        j = i
        while j < n and text[j] != ",":
            j += 1
        v = num_value(text[i:j], env)
        out.append((None if v is None else v.to_bytes(width, "little"), width))
        i = j
    return out


def line_shape(code, env):
    """(items, naeste_forskydning) for en data-linje, eller (None, None).

    items er pr. element (None = symbol uden byte); for ALIGN er items det pafyldte
    vaerdieoen, og for TIMES gentages elementet n gange.
    """
    m = RE_TIMES.match(code)
    if m:
        w = WIDTH[m.group(2).upper()]
        items = data_items(m.group(3), w, env)
        if len(items) != 1:
            return None
        return items * int(m.group(1))
    m = RE_ALIGN.match(code)
    if m:
        n = int(m.group(1))
        fill = 0
        if m.group(2):
            v = num_value(m.group(2), env)
            if v is None:
                return None
            fill = v
        return ("ALIGN", n, bytes([fill]) if fill <= 0xFF else None)
    m = RE_DIR.match(code)
    if not m:
        return None
    return data_items(m.group(2), WIDTH[m.group(1).upper()], env)


def inc_bytes(name):
    out = []
    with open(os.path.join(TASK, name), encoding="utf-8") as f:
        for line in f:
            m = RE_INC_DB.match(line)
            if m:
                out.append(int(m.group(1), 16))
                continue
            m = RE_INC_DW.match(line)
            if m:
                out.extend(int(m.group(1), 16).to_bytes(2, "little"))
    return bytes(out)


def items_size(items):
    if isinstance(items, tuple):           # ALIGN: pafyldning beregnes af caller
        return None
    return sum(len(b) if b is not None else w for b, w in items)


def absolut(base, off, n=1):
    """Annoteret offset -> ROM-offset.

    Generatorens annotationer er SEGMENT-relative, men to haandskrevne DW-linjer i
    CODE_FB84 (de to farpointere ved 7F80h) anfører ABSOLUT ROM-offset. Begge kan
    ikke være rigtige samtidig, og kun den fortolkning der ligger inden for billedet
    er mulig — PROM-sammenligningen er den endelige dommer.
    """
    return base + off if 0 <= base + off <= ROM_SIZE - n else off


def walk(lines, env, labels=None, on_place=None):
    """En sekventiel gennemloeb: holder styr paa segment, ORG, blokrange og cur.

    on_place(off, items, kilde, lineno) kaldes for hvert dataelement; returns True
    hvis placeringen skal rykke `cur`. returneres (labels, taelinger, problemer).
    """
    seg, cur = None, None
    tally = {"annot": 0, "offset": 0, "sekvens": 0, "align": 0}
    probs = {"symbol": [], "unplaced": [], "outside": [], "lit_vs_ann": []}
    pending = []

    def advance(off, items, kilde, lineno):
        nonlocal cur
        if isinstance(items, tuple):
            return
        if on_place is None:
            cur = off + items_size(items)
            return
        if off < 0 or off + items_size(items) > ROM_SIZE:
            probs["outside"].append((lineno, off, items_size(items), kilde))
            return
        if on_place(off, items, kilde, lineno):
            tally[kilde] += 1
            cur = off + items_size(items)

    for lineno, line in enumerate(lines, 1):
        m = RE_SEG.match(line)
        if m:
            seg = m.group(1).upper()
            cur = None
            continue
        if seg not in SEG_ROM:
            continue                       # RAM_0000 og segment-loese linjer
        base = SEG_ROM[seg]
        m = RE_EQU.match(line)
        if m:
            continue                       # EQU er deklaration, ingen PROM-byte
        m = RE_ORG.match(line)
        if m:
            cur = base + int(m.group(1), 16)
            continue
        m = RE_BLOCK.match(line)
        if m:
            cur = int(m.group(1), 16)      # kommentarrange er ABSOLUT ROM-offset
            continue
        code = line.split(";", 1)[0]
        if not code.strip():
            continue
        names = RE_LABELS.findall(code)
        ann = RE_ANNOT.search(line)
        if ann:                            # byte-annotation er autoriteten for indhold
            bs = bytes.fromhex(ann.group(2).replace(" ", ""))
            off = base + int(ann.group(1), 16)
            for nm in names:
                if labels is not None:
                    labels.setdefault(nm, off - base)
            items = [(bs, len(bs))]
            lit = line_shape(code, env)
            if isinstance(lit, list) and items_size(lit) and b"".join(
                    b for b, _ in lit if b) != bs:
                probs["lit_vs_ann"].append((lineno, off,
                                            b"".join(b for b, _ in lit if b).hex(" "),
                                            bs.hex(" ")))
            advance(off, items, "annot", lineno)
            continue
        comment = line.split(";", 1)[1] if ";" in line else ""
        m = RE_DATAOFF.search(comment)
        shape = line_shape(code, env)
        if m:
            off = absolut(base, int(m.group(1), 16))
            for nm in names:
                if labels is not None:
                    labels.setdefault(nm, off - base)
            if shape is None:
                if RE_ANYDIR.match(code):
                    probs["symbol"].append((lineno, line.strip()[:70]))
                continue
            if any(b is None for b, _ in shape):
                probs["symbol"].append((lineno, line.strip()[:70]))
            advance(off, shape, "offset", lineno)
            continue
        # Ingen annotation: loebende placering, eller etiket uden byte.
        if names and shape is None:
            for nm in names:
                if labels is not None and cur is not None:
                    labels.setdefault(nm, cur - base)
            continue
        if shape is None:
            if RE_ANYDIR.match(code):
                probs["symbol"].append((lineno, line.strip()[:70]))
            continue
        if isinstance(shape, tuple):       # ALIGN: fyld op til naeste grænse
            _, n, fill = shape
            if cur is None or fill is None:
                probs["unplaced"].append((lineno, line.strip()[:70]))
                continue
            pad = (-cur) % n
            if pad:
                advance(cur, [(fill, 1)] * pad, "align", lineno)
            continue
        if any(b is None for b, _ in shape):
            probs["symbol"].append((lineno, line.strip()[:70]))
        if cur is None:
            probs["unplaced"].append((lineno, line.strip()[:70]))
            continue
        advance(cur, shape, "sekvens", lineno)
    return tally, probs


ROM_SIZE = 0x8000


def main():
    detail = "--detalje" in sys.argv
    # WP1-override: RC759_ROM peger paanynet en vilkårlig 32 KB ROM (f.eks.
    # RC750 v4.3/v6.0) i stedet for den hardcodede v2.1-arkivkop.
    rom_path = os.environ.get("RC759_ROM")
    if rom_path:
        rom = open(rom_path, "rb").read()
        if len(rom) != 0x8000:
            sys.exit(f"RC759_ROM {rom_path} er {len(rom)} byte, forventede 32768")
    else:
        _, rom = C.load("rc759-1-2.1")
    size = len(rom)
    lines = open(ASM, encoding="utf-8").read().splitlines()

    # 1) EQU-konstanter (rekursivt, i filets orden) og 2) etiket-adresser fra
    #    dekodningens egne byte-annotationer — begge dele bruges til at laese
    #    symbolske DW-indgange som fx `DW isr_default_trap, CODE_SEGMENT_BASE`.
    consts = {}
    for line in lines:
        m = RE_EQU.match(line)
        if not m:
            continue
        try:
            consts[m.group(1)] = const_eval(m.group(2), consts)
        except Exception:
            pass                           # uopsaetelig formular forbliver ukendt
    labels = {}
    walk(lines, dict(consts), labels=labels)
    env = dict(consts)
    env.update({k: v for k, v in labels.items() if k not in env})

    image = bytearray(size)
    filled = bytearray(size)

    def place(off, items, kilde, lineno):
        p = off
        for b, w in items:
            if b is None:
                p += w                     # symbol: besaeetter byte uden at kende dem
                continue
            for c in b:
                if filled[p] and image[p] != c:
                    conflicts.append((p, image[p], c, kilde, lineno))
                image[p] = c
                filled[p] = 1
                p += 1
        return True

    conflicts = []
    tally, probs = walk(lines, env, labels=None, on_place=place)

    # Font-.inc laegges pa deres opmaalte intervaller, sekventielt pr. fil (del 2
    # foerst efter del 1 — ellers genbruges filens foerste byte og oraklet lyver).
    # WP1: kun ved default v2.1-ROM — RC750-ROMs har ikke disse fonts, og
    # placeringen ville overskrive lovlige RC750-byte med v2.1-font og paa-
    # kyndigt give ~7800 falske afvigelser i 01DDh-2161h.
    cursor, inc_trunc = {}, False
    font_intervals = [] if rom_path else FONT_INTERVALS
    for name, lo, hi in font_intervals:
        all_b = inc_bytes(name)
        lo_i = cursor.get(name, 0)
        want = hi - lo
        chunk = all_b[lo_i:lo_i + want]
        if len(chunk) != want:
            inc_trunc = True
            print(f"FEJL: {name} har kun {len(chunk)} byte tilbage til interval "
                  f"{lo:04X}h-{hi - 1:04X}h")
        for i, c in enumerate(chunk):
            p = lo + i
            if filled[p] and image[p] != c:
                conflicts.append((p, image[p], c, "inc", 0))
            image[p] = c
            filled[p] = 1
        cursor[name] = lo_i + want

    covered = sum(filled)
    bad = [i for i in range(size) if filled[i] and image[i] != rom[i]]
    gaps, start = [], None
    for i in range(size):
        if not filled[i] and start is None:
            start = i
        elif filled[i] and start is not None:
            gaps.append((start, i - start))
            start = None
    if start is not None:
        gaps.append((start, size - start))

    print(f"ASM: {os.path.relpath(ASM, os.getcwd())}  mod PROM rc759-1-2.1 ({size} B)")
    print(f"  symboltabeller: {len(consts)} EQU, {len(labels)} etiket-adresser")
    print(f"  placerede linjer: byte-annotation {tally['annot']}, "
          f"offset-annotation {tally['offset']}, loebende {tally['sekvens']}, "
          f"ALIGN {tally['align']}")
    print(f"  daekning: {covered}/{size} byte = {100.0 * covered / size:.1f}%")
    print(f"  byte-afvigelser mod PROM: {len(bad)}"
          + ("" if not bad else "  (foerste: "
             + ", ".join(f"{i:04X}h asm={image[i]:02X}h rom={rom[i]:02X}h"
                         for i in bad[:8]) + ")"))
    if probs["lit_vs_ann"]:
        print(f"  LITTERALER I MODSTRID MED EGEN BYTE-ANNOTATION: "
              f"{len(probs['lit_vs_ann'])}")
        for ln, off, l, a in probs["lit_vs_ann"][:5]:
            print(f"    linje {ln} @{off:04X}h: litteral {l} vs annotation {a}")
    for label, items in [("MODSIGENSKRIVELSER (samme offset, to vaerdier)", conflicts),
                         ("UOPLOESELIGE SYMBOLER paa data-linjer", probs["symbol"]),
                         ("PLACERINGSLOSE DATA-LINJER", probs["unplaced"]),
                         ("UDEN FOR BILLEDET", probs["outside"])]:
        if items:
            print(f"  {label}: {len(items)}" + ("" if detail else " (foerste 5)"))
            for it in items[:5 if not detail else 100]:
                print(f"    {it}")
    shown = gaps if detail else sorted(gaps, key=lambda g: -g[1])[:10]
    print(f"  huller (ej eksplicit repraesenteret): {size - covered} byte i {len(gaps)} "
          f"intervaller" + ("" if detail else f", stoerste: "
          + ", ".join(f"{s:04X}h+{n}" for s, n in shown)))

    ok = not (bad or conflicts or probs["outside"] or inc_trunc)
    for lo, hi, label in [(0x7FF0, 0x8000, "reset-vektor + SCP"),
                          (0x01DD, 0x0B8D, "50 Hz-font via .inc"),
                          (0x3844, 0x3944, "foerste 256 B kode"),
                          (0x21D2, 0x2248, "POST-strenge (Pascal)"),
                          (0x2248, 0x22B8, "IVT-prototypen (symboliske adresser)")]:
        c = sum(filled[lo:hi])
        good = c == hi - lo and not any(filled[i] and image[i] != rom[i]
                                        for i in range(lo, hi))
        ok &= good
        print(f"  kontrol {label} ({lo:04X}h-{hi - 1:04X}h): {c}/{hi - lo} "
              f"{'OK' if good else 'FEJL'}")
    print("RESULTAT:", "byte-eksakt for alt daecket indhold" if ok else "FEJL")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
