#!/usr/bin/env python3
"""map_v43_v60.py -- source-level mapping of shared/hidden blocks between
the RC750 v4.3 and v6.0 uasm modules (2026-12-18).

Three views per module pair:
  1. strict normalized-line equality (comments stripped, whitespace
     collapsed) -- what is literally the same source text;
  2. masked equality (4-hex-digit +h tokens and Lxxxx labels replaced) --
     "same source, new link" relined lines;
  3. opcode listing mapped to original line numbers, nearest labels, and
     ROM offsets (from provenance comments), plus line ranges for the
     big shared blocks of variants/rc750-4.3-extraction.md section 12.11.

Since the merge (section 12.14) the per-version module files are thin
INCLUDE drivers around shared base modules with IF RC750_V60/ELSE/ENDIF
regions; load() therefore expands INCLUDEs recursively and evaluates the
regions for the requested version ('v43'/'v60') before diffing.
"""
import difflib
import re
import sys
from bisect import bisect_right
from pathlib import Path

UASM = Path(__file__).resolve().parents[1] / "uasm"

# two provenance formats, per module kind:
#   code: "[F51C6: 74 E6]" -- F + FLAT rom offset, colon+space
#   data: "[0078h]"        -- FLAT offset + h + bracket
# NOTE: "[xxxxh]" comments inside the CODE module are segment offsets
# (CODE_F951:2626h = flat 3B36h), NOT flat -- mixing them in corrupts
# the block map, so each module only accepts its own format.
PROV_F = re.compile(r"\[F([0-9A-F]{4,5}):")
PROV_H = re.compile(r"\[(?:F)?([0-9A-F]{4,5})h\]")
MASK_HEX = re.compile(r"\b[0-9A-F]{4,5}h\b")
MASK_LBL = re.compile(r"\bL[0-9A-F]{4}\b")
LABEL = re.compile(r"^([A-Za-z_][A-Za-z0-9_]*)\s*:")

# merged-base structure (gen_rc750_base.py): the per-version module files
# are thin INCLUDE drivers around a shared base whose differences live in
# non-nested "IF RC750_V60 / ELSE / ENDIF" regions.
IF_V60 = re.compile(r"^IF\s+RC750_V60\s*$", re.IGNORECASE)
ELSE_KW = re.compile(r"^ELSE\s*$", re.IGNORECASE)
ENDIF_KW = re.compile(r"^ENDIF\s*$", re.IGNORECASE)
INCLUDE_KW = re.compile(r"^INCLUDE\s+(\S+)\s*$", re.IGNORECASE)


def eval_if_v60(lines, version):
    """Drop IF RC750_V60/ELSE/ENDIF regions not taken by `version`.

    v60 keeps the IF-side, v43 keeps the ELSE-side; lines outside regions
    are shared and always kept. Regions are never nested in generated
    bases, so a flat three-state scan suffices."""
    keep, side = [], "out"  # side: out | if | else
    for ln in lines:
        s = ln.strip()
        if side == "out":
            if IF_V60.match(s):
                side = "if"
                continue
        elif side == "if":
            if ELSE_KW.match(s):
                side = "else"
                continue
            if ENDIF_KW.match(s):
                side = "out"
                continue
        elif side == "else":
            if ENDIF_KW.match(s):
                side = "out"
                continue
        if side == "out" or (side == "if" and version == "v60") \
                or (side == "else" and version == "v43"):
            keep.append(ln)
    return keep


def expand(raw, base_dir, version):
    """Resolve INCLUDE drivers (recursively) and evaluate the version's
    IF regions; `version` is 'v43' or 'v60'."""
    out = []
    for ln in raw:
        m = INCLUDE_KW.match(ln.strip())
        if m:
            inc = (base_dir / m.group(1)).resolve()
            out.extend(expand(inc.read_text().splitlines(),
                              inc.parent, version))
            continue
        out.append(ln)
    return eval_if_v60(out, version)


def load(path, prov, version=None):
    raw = Path(path).read_text().splitlines()
    if version is not None:
        raw = expand(raw, Path(path).parent, version)
    norm, mask, offs = [], [], []
    for ln in raw:
        code = ln.split(";", 1)[0]
        n = " ".join(code.split())
        norm.append(n)
        mask.append(MASK_LBL.sub("L####", MASK_HEX.sub("H####", n)))
        # provenance lives only in the comment part -- code operands like
        # "BYTE PTR [00030h]" must not be mistaken for a [Fxxxx:] marker
        comment = ln.split(";", 1)[1] if ";" in ln else ""
        m = prov.search(comment)
        offs.append(int(m.group(1), 16) if m else None)
    # label lines carry no provenance: inherit the offset of the next
    # instruction line (a label sits at the address of its first target)
    nxt = None
    for i in range(len(offs) - 1, -1, -1):
        if offs[i] is None and LABEL.match(raw[i]):
            offs[i] = nxt
        elif offs[i] is not None:
            nxt = offs[i]
    return raw, norm, mask, offs


def labeled(raw):
    out = []
    for i, ln in enumerate(raw):
        m = LABEL.match(ln)
        if m:
            out.append((i, m.group(1)))
    return out


def nearest_label(labs, idx):
    best = None
    for i, name in labs:
        if i <= idx:
            best = (i, name)
        else:
            break
    return best[1] if best else "?"


def region_range(raw, idx):
    lo = hi = idx
    while lo > 0 and raw[lo - 1].strip() == "":
        lo -= 1
    while hi < len(raw) - 1 and raw[hi + 1].strip() == "":
        hi += 1
    return lo, hi


def diff_pair(name_a, name_b):
    ra, na, ma, oa = load(UASM / name_a, PROV_F if "code" in name_a else PROV_H,
                          "v60" if "v60" in name_a else "v43")
    rb, nb, mb, ob = load(UASM / name_b, PROV_F if "code" in name_b else PROV_H,
                          "v60" if "v60" in name_b else "v43")
    la, lb = labeled(ra), labeled(rb)
    # drop blank normalized lines so SequenceMatcher aligns content
    ia = [i for i, x in enumerate(na) if x]
    ib = [i for i, x in enumerate(nb) if x]
    sa = [na[i] for i in ia]
    sb = [nb[i] for i in ib]
    sm = difflib.SequenceMatcher(None, sa, sb, autojunk=False)
    eq = sum(op[2] - op[1] for op in sm.get_opcodes() if op[0] == "equal")
    print(f"=== {name_a} vs {name_b} ===")
    print(f"norm linjer: {len(sa)} vs {len(sb)}; strict-identiske: {eq} "
          f"({100.0 * eq / max(len(sa), len(sb)):.1f} %)")
    real, relink = [], []
    for tag, i1, i2, j1, j2 in sm.get_opcodes():
        if tag == "equal":
            continue
        if tag == "replace" and (i2 - i1) == (j2 - j1):
            masked_same = sum(1 for k in range(i2 - i1)
                              if ma[ia[i1 + k]] == mb[ib[j1 + k]])
            if masked_same == (i2 - i1):
                relink.append((ia[i1], ia[i2 - 1], ib[j1], ib[j2 - 1], i2 - i1))
                continue
        real.append((tag, ia[i1] if i1 < len(ia) else len(ra) - 1,
                     ia[i2 - 1] if i2 > i1 and i2 - 1 < len(ia) else None,
                     ib[j1] if j1 < len(ib) else len(rb) - 1,
                     ib[j2 - 1] if j2 > j1 and j2 - 1 < len(ib) else None))
    print(f"relink-regioner (samme kilde, kun adresser/labels anderledes): "
          f"{len(relink)}, {sum(r[4] for r in relink)} linjer")
    for r in relink[:12]:
        print(f"  {name_a[:12]} L{r[0]+1}-{r[1]+1} <-> {name_b[:12]} "
              f"L{r[2]+1}-{r[3]+1}  ({r[4]} linjer) ved "
              f"{oa[r[0]] if oa[r[0]] is not None else '?'}/"
              f"{ob[r[2]] if ob[r[2]] is not None else '?'}")
    if len(relink) > 12:
        print(f"  ... +{len(relink)-12} flere")
    # merge adjacent real regions into contiguous spans for readability
    print(f"reelle regioner (indhold/funktion/DB): {len(real)}")
    shown = 0
    for tag, a1, a2, b1, b2 in real:
        alab = nearest_label(la, a1)
        blab = nearest_label(lb, b1)
        aoff = next((oa[i] for i in range(a1, min(a1 + 6, len(oa)))
                     if oa[i] is not None), None)
        boff = next((ob[i] for i in range(b1, min(b1 + 6, len(ob)))
                     if ob[i] is not None), None)
        na_ = (a2 - a1 + 1) if a2 is not None else 0
        nb_ = (b2 - b1 + 1) if b2 is not None else 0
        print(f"  {tag:7s} {name_a[:12]} L{a1+1}"
              f"{'-'+str(a2+1) if a2 is not None and a2 != a1 else ''} "
              f"({na_} linjer, @{aoff if aoff else '?'}, label {alab}) <-> "
              f"{name_b[:12]} L{b1+1}"
              f"{'-'+str(b2+1) if b2 is not None and b2 != b1 else ''} "
              f"({nb_} linjer, @{boff if boff else '?'}, label {blab})")
        shown += 1
        if shown >= 40:
            print("  ... (afkortet)")
            break
    print()
    return ra, rb, oa, ob, la, lb


def block_map(raw, offs, labels, ranges, name):
    idxs = sorted((o, i) for i, o in enumerate(offs) if o is not None)
    pos = [p for p, _ in idxs]
    lines = [l for _, l in idxs]
    print(f"-- {name}: blokke fra 12.11 -> linjer/labels --")
    for start, size in ranges:
        end = start + size - 1
        i = bisect_right(pos, start)
        lo = lines[i - 1] if i > 0 else 0
        j = bisect_right(pos, end)
        hi = lines[j - 1] if j > 0 else len(raw) - 1
        lab = nearest_label(labels, lo)
        print(f"  ROM {start:04X}h-{end:04X}h ({size} B) -> L{lo+1}-L{hi+1} "
              f"(label {lab})")


if __name__ == "__main__":
    diff_pair("rc750v43_code.a86", "rc750v60_code.a86")
    diff_pair("rc750v43_data.a86", "rc750v60_data.a86")
    # 12.11 big blocks (v4.3 offsets); code-side ones mapped in both modules
    code_blocks_43 = [(0x150F, 5159), (0x2938, 1574), (0x2F60, 1947)]
    low_blocks = [(0x0002, 1285), (0x068C, 845), (0x09DA, 682),
                  (0x0CA1, 318), (0x0DE2, 535)]
    ra, rb, oa, ob, la, lb = (None,) * 6
    ra, na, ma, oa2 = load(UASM / "rc750v43_code.a86", PROV_F, "v43")
    rb, nb, mb, ob2 = load(UASM / "rc750v60_code.a86", PROV_F, "v60")
    la, lb = labeled(ra), labeled(rb)
    block_map(ra, oa2, la, code_blocks_43, "v4.3 kode")
    block_map(rb, ob2, lb, [(s + 0x100, n) for s, n in code_blocks_43],
              "v6.0 kode (+0x100)")
    ra2, _, _, oa3 = load(UASM / "rc750v43_data.a86", PROV_H, "v43")
    block_map(ra2, oa3, labeled(ra2), low_blocks, "v4.3 data (delta 0)")