#!/usr/bin/env python3
"""rom_overlap_scan.py — byte-overlap scan: v4.3 linear vs sibling PROM-arkivet.

Finder alle unikke maksimale fælles"bytes >= MINLEN (standard 16) mellem
scratch/rc750_v43_linear.rom og hver ROM i tasks/rc759-bootprom/roms/.
Filtrerer repetitive grams (>=13/16 ens byte) og blokke med entropi < 3.0
(tabel-fyld som FF/0-løb), og verificerer hver blok med direkte byte-lighed.

Anvendelse:
    python3 tools/rom_overlap_scan.py            # resumé + top-12 blokke pr. ROM
    python3 tools/rom_overlap_scan.py --fuld     # alle blokke

Resultat 2026-12-16 (MINLEN=16): se §12.11 i variants/rc750-4.3-extraction.md.
"""
import math
import sys
import os
from collections import Counter, defaultdict

MINLEN = 16
ENTROPY_MIN = 3.0
BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))  # rc759-bootprom/
ROOT = os.path.dirname(os.path.dirname(BASE))                        # workspace root

ROMS = {
    "759-1-2.1": "RC759-ROM-v1-2.1_ROA956-ROA955.rom",
    "759-1-5.1": "RC759_ROM_v1-5.1_ROB612-ROB611.rom",
    "759-2-4.0": "RC759_ROM_v2-4.0_ROB553-ROB552.rom",
    "759-2-5.1": "RC759_ROM_v2-5.1_ROB614-ROB613.rom",
    "750-6.0":   "RC750_ROM_v6.0-ROE114-ROE115.rom",
}


def entropy(bs):
    if not bs:
        return 0.0
    c = Counter(bs)
    n = len(bs)
    return -sum(v / n * math.log2(v / n) for v in c.values())


def is_boring(gram):
    # >= 13/16 ens byte -> tabel-fyld, spring over
    return max(Counter(gram).values()) >= len(gram) - 3


def scan(a, b, minlen=MINLEN):
    """Unikke maksimale fællesbytes: keyed på a-offset, længste vindue vinder."""
    idx = defaultdict(list)
    for i in range(len(a) - minlen + 1):
        g = a[i:i + minlen]
        if not is_boring(g):
            idx[g].append(i)
    found = {}
    for i in range(len(b) - minlen + 1):
        for j in idx.get(b[i:i + minlen], ()):
            l = minlen
            while j + l < len(a) and i + l < len(b) and a[j + l] == b[i + l]:
                l += 1
            sa, sb = j, i
            while sa > 0 and sb > 0 and a[sa - 1] == b[sb - 1]:
                sa -= 1
                sb -= 1
                l += 1
            if sa not in found or l > found[sa][1]:
                found[sa] = (sb, l)
    out = []
    for sa, (sb, l) in sorted(found.items()):
        chunk = a[sa:sa + l]
        if entropy(chunk) < ENTROPY_MIN:
            continue
        assert chunk == b[sb:sb + l]  # verificeret per konstruktion
        out.append((sa, sb, l))
    return out


def main():
    full = "--fuld" in sys.argv
    v43 = open(os.path.join(ROOT, "scratch", "rc750_v43_linear.rom"), "rb").read()
    for name, fn in ROMS.items():
        path = os.path.join(BASE, "roms", fn)
        if not os.path.exists(path):
            print(f"=== vs {name}: FIL MANGLER ({fn}) — springet over")
            continue
        b = open(path, "rb").read()
        ms = scan(v43, b)
        total = sum(l for _, _, l in ms)
        print(f"\n=== v4.3 vs {name}: {len(ms)} blokke >= {MINLEN}B, "
              f"{total} B ({100.0 * total / len(v43):.1f}% af 32 KB) ===")
        show = ms if full else sorted(ms, key=lambda m: -m[2])[:12]
        for sa, sb, l in show:
            print(f"  v4.3 0x{sa:04X} == {name} 0x{sb:04X}  {l:5d} B  "
                  f"H={entropy(v43[sa:sa + l]):.1f}")


if __name__ == "__main__":
    main()