"""Verificer at de to font-.inc-filer dækker ROM-menighederne byte-foer-byte.

Trækker DB/DW-værdierne i rækkefoelge ud af .inc og sammenligner med ROM-menigheden.
Dette er den uafhængige oracle: hvis .inc-indholdet er identisk med ROM'en paa det
pastaede interval, er genereren konsistent (kommentarer kan ikke lyve om data).
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, "tasks/rc759-bootprom/tools"))
import compare_roms as C

_path, rom = C.load("rc759-1-2.1")
TASK = os.path.join(ROOT, "tasks/rc759-bootprom")

RE_DB = re.compile(r"^\s*DB\s+0([0-9A-Fa-f]{2})h")
RE_DW = re.compile(r"^\s*DW\s+0([0-9A-Fa-f]{4})h")


def inc_bytes(name):
    out = []
    with open(os.path.join(TASK, name), encoding="utf-8") as f:
        for line in f:
            m = RE_DB.match(line)
            if m:
                out.append(int(m.group(1), 16))
                continue
            m = RE_DW.match(line)
            if m:
                w = int(m.group(1), 16)
                out.append(w & 0xFF)
                out.append(w >> 8)
    return out


_CURSOR = {}


def check(name, start, end, label=None):
    # Laeser .inc sekventielt: hvert ROM-interval skal svare til den naeste
    # ubehandlede bid af filen, saa der hverken mangler eller staaer for meget.
    lo = _CURSOR.get(name, 0)
    got = inc_bytes(name)[lo:lo + (end - start)]
    _CURSOR[name] = lo + (end - start)
    want = list(rom[start:end])
    ok = got == want
    print(f"{name}{' [' + label + ']' if label else ''}: {len(got)} byte fra .inc, "
          f"{len(want)} byte i ROM {start:04X}h-{end - 1:04X}h -> "
          f"{'IDENTISK' if ok else 'AFVIGELSE'}")
    if not ok:
        n = min(len(got), len(want))
        bad = [i for i in range(n) if got[i] != want[i]]
        print(f"  foerste afvigelser: " +
              ", ".join(f"{start + i:04X}h .inc={got[i]:02X}h rom={want[i]:02X}h"
                        for i in bad[:8]))
        print(f"  laengdeforskel: {len(got) - len(want)}")
    return ok


all_ok = True
# 50 Hz: hele tabellen inkl. terminator og 00h-padding frem til 60 Hz-tabellen.
all_ok &= check("font_50hz_dk710.inc", 0x01DD, 0x0B8D, "tabel + padding")
# 60 Hz: to segmenter. Den ubenyttede post 12C3h-12DFh springes bevidst over i
# genereren (dokumenteret i .inc-hovedet) og holdes derfor uden for oracle'en.
all_ok &= check("font_60hz_dk914.inc", 0x0B8D, 0x12C3, "del 1, koder 01h-7Eh")
# Den ubenyttede posten 12C3h-12DFh (tegnkode 5Fh, 29 byte) er no fylt 1:1 fraa
# PROM-biletet i .inc — med stadfesting fraa alle tre systerkjernene (same byte
# på 12C0h).  Han blir difor teken med i orakelet.
all_ok &= check("font_60hz_dk914.inc", 0x12C3, 0x12E0, "ubenyttet post (fylt)")
all_ok &= check("font_60hz_dk914.inc", 0x12E0, 0x2162, "del 2, koder 80h-FFh")

# Ingen rester: .inc maas ikke indeholde byte uden for de dækkede intervaller.
for name in ("font_50hz_dk710.inc", "font_60hz_dk914.inc"):
    rest = len(inc_bytes(name)) - _CURSOR.get(name, 0)
    print(f"{name}: {rest} byte i .inc uden for dækkede intervaller -> "
          f"{'OK' if rest == 0 else 'FEJL'}")
    all_ok &= (rest == 0)

print("SAMLET:", "OK" if all_ok else "FEJL")
sys.exit(0 if all_ok else 1)
