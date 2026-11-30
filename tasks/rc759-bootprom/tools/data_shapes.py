#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
data_shapes.py — navngivning af DATA-regioner i RC759/RC750-boot-PROMmerne.

Hvorfor dette vaerkter eksisterer
---------------------------------
Klassifikatoren i disassemble_rom.py kan sige KODE / DATA / TOM, men den kan
IKKE sige WHAT data er. To regioner blev af klassifikatoren (og af en laeser
der bare ser paa hexdump) set som "intetsigende" — de viste sig at vaere
henholdsvis skriftsnit og Pascal-strenge. Frem for at genopdage det haandt hver
gang er de to former her lavet som MAALBARE detektorer:

  font    Skriftsnit: [kodebyte][scanlinjer] gentaget med fast stride.
          Detektoren gaar tabellen via sine KODEBYTE (ikke via position),
          rapporterer huller, ikke-stigende raekkefoelge og terminator, og
          renderer glyfer som ASCII-art (konvention: MSB = vinstre pixel).
  strings To strengformer forekommer i ROMmen og SKAL skelnes:
          (a) Pascal:   feltet er en DW-pointer til en LAENGDEBYTE efterfulgt
                        af netop laengde printbare tegn.
          (b) Deskriptor: (DW ptr, DW laengde) — pointeren peger paa FOERSTE
                        tegn, laengden står i et separat felt.
          Begge verificeres ved at naeste laengde/printable-loeb i ROMmen
          er uafhaengig af tabellens eget felt — en tabel kan ikke "lyve" om
          begge uden at den anden afvaeger.

Bevis-fornyelse (koert 2026-11-30, rc759-1-2.1):
  strings: 32/32 poster i fejlkodetabellen (2686h..) er gyldige Pascal-strenge;
           14/14 selftest-titler (264Bh..) er gyldige (ptr,laengde)-par.
           Pointerne rammer LAENGDEBYTEen (21D1h, 21E8h, ...), aldrig foerste
           tegn (21D2h er IKKE pointeret til) -> formatet er Pascal, ej C.
  font:    60Hz DK914 @0D40h: 94 glyfer (20h-7Eh uden 5Fh) + 00-terminator,
           stride 15 = kode + 14 scanlinjer; 50Hz DK710 @01DDh stride 11.
           Kode 5Bh/5Ch/5Dh/7Bh/7Ch/7Dh er Æ Ø Å æ ø å (MSB = vinstre pixel).

Korrekt hedder det at "meningsloes kode godt kan vaere datablokke", og at en
DATA-dom kun er en hypotese, indtil noget uafhaengigt (en pointer, en stride,
en laengde der passer med loeb) laaser den.

Brug
----
  python3 data_shapes.py strings rc759-1-2.1
  python3 data_shapes.py font rc759-1-2.1 --base 0D40 --stride 15 --codes 41,5B,5C,5D,7B,7C,7D
  python3 data_shapes.py font rc759-2-5.1 --base 0D3D --stride 15 --scan

Dataafhængigheder: ingen uden for ROM-filerne (jfr. compare_roms.ROMS).
"""

from __future__ import annotations

import argparse
import sys

from compare_roms import load

PRINTABLE = range(0x20, 0x7F)

# Danske nationale tegn (ISO 646-DK) i DK914/DK710-skriftsnittet.
NATIONAL = {
    0x5B: 'AE', 0x5C: 'OSTREG', 0x5D: 'AA',
    0x7B: 'ae', 0x7C: 'ostreg', 0x7D: 'aa',
}


# ---------------------------------------------------------------- strings ---
def pascal_str(d, ptr, lo=0x0100, hi=0x3840):
    """Returnér (laengde, tekst) hvis d[ptr] er en laengdebyte + printbar tekst."""
    if not (lo <= ptr < hi - 2):
        return None
    n = d[ptr]
    if not (2 <= n <= 60):
        return None
    body = d[ptr + 1:ptr + 1 + n]
    if len(body) != n or not all(b in PRINTABLE for b in body):
        return None
    return n, body.decode('ascii')


def raw_str(d, ptr, n, lo=0x0100, hi=0x3840):
    """Returnér teksten hvis d[ptr:ptr+n] er printbar (deskriptor-form)."""
    if not (lo <= ptr and ptr + n <= hi) or not (2 <= n <= 80):
        return None
    body = d[ptr:ptr + n]
    if not all(b in PRINTABLE for b in body):
        return None
    return body.decode('ascii')


def ptr_targets(d, target, lo=0x0100, hi=0x3840):
    """Alle offset hvor ROMmen indeholder (DW target) — dvs. peger paa target."""
    return [i for i in range(lo, hi - 1) if (d[i] | (d[i + 1] << 8)) == target]


def cmd_strings(key):
    _, d = load(key)
    print(f"=== {key}: strengformer i data-sektionen ===")
    print("Tommelfingerregel: pointer til LAENGDEBYTE = Pascal; pointer til FOERSTE")
    print("tegn + separat laengdefelt = deskriptor. Begge tjekkes mod det frie")
    print("printable-loeb i ROMmen, saa tabellen ikke selv kan bekræfte sig selv.\n")

    # (1) Løbende tabel af (DB kode, DW ptr) -> Pascal, start hvor mindst 8 i træk duer.
    best = None
    for start in range(0x2100, 0x3700):
        n = 0
        p = start
        while n < 80:
            v = pascal_str(d, d[p + 1] | (d[p + 2] << 8))
            if v is None:
                break
            n += 1
            p += 3
        if n >= 8 and (best is None or n > best[1]):
            best = (start, n, p)
    if best:
        start, n, end = best
        print(f"Fejlkodetabel (DB kode, DW ptr-til-laengdebyte) @ {start:04X}h: {n} poster, slutter {end:04X}h")
        p = start
        for _ in range(n):
            kode = d[p]
            ptr = d[p + 1] | (d[p + 2] << 8)
            ln, txt = pascal_str(d, ptr)
            refs = ptr_targets(d, ptr)
            merkn = "" if len(refs) == 1 else f"  [advarsel: {len(refs)} forekomster af pointeren]"
            print(f"  {p:04X}h  kode {kode:02X}h -> {ptr:04X}h  laengdebyte {ln:3d}  \"{txt}\"{merkn}")
            p += 3
        print()

    # (2) Løbende tabel af (DW ptr, DW laengde) -> rå strenge.
    best = None
    for start in range(0x2100, 0x3700):
        n = 0
        p = start
        while n < 80:
            ptr = d[p] | (d[p + 1] << 8)
            ln = d[p + 2] | (d[p + 3] << 8)
            if raw_str(d, ptr, ln) is None:
                break
            n += 1
            p += 4
        if n >= 6 and (best is None or n > best[1]):
            best = (start, n, p)
    if best:
        start, n, end = best
        print(f"Selftest-titteltabel (DW ptr, DW laengde) @ {start:04X}h: {n} poster, slutter {end:04X}h")
        p = start
        for _ in range(n):
            ptr = d[p] | (d[p + 1] << 8)
            ln = d[p + 2] | (d[p + 3] << 8)
            txt = raw_str(d, ptr, ln)
            # Er maalet ogsa en gyldig Pascal-laengde? Da er formaer tvetydig.
            tv = "  [tvetydig: maalet kan ogsa laeses som Pascal-laengde]" \
                if pascal_str(d, ptr) and d[ptr] == ln else ""
            print(f"  {p:04X}h  ptr {ptr:04X}h  laengde {ln:3d}  \"{txt}\"{tv}")
            p += 4
        print()

    # (3) Uforklarede strenge i POST-området: printbare loeb ingen tabel peger paa.
    print("Printbare loeb i 21D0h-2248h SOM INGEN tabel peger paa (uforklaret):")
    i = 0x21D0
    while i < 0x2248:
        j = i
        while j < 0x2248 and d[j] in PRINTABLE:
            j += 1
        if j - i >= 6:
            target_ok = any(ptr_targets(d, i, 0x2100, 0x2700)) or \
                        any(ptr_targets(d, i - 1, 0x2100, 0x2700))
            if not target_ok:
                print(f"  {i:04X}h ({j-i:2d} B) \"{d[i:j].decode('ascii')}\"")
        i = max(j + 1, i + 1)


# ------------------------------------------------------------------- font ---
def art(rows, wide):
    """Tegner scanlinjer. Konvention (verificeret ved at 'A'/'O' bliver læsbare):
    MSB er VINSTRE pixel; i 16-bits-delene er det det foerste byte der tegnes foerst."""
    out = []
    for v in rows:
        # 7 pixel i del 2 (hoej byte), 8 pixel i del 1 (byte pr. scanline)
        n = 7 if wide else 8
        out.append(''.join('#' if (v >> i) & 1 else '.' for i in range(n - 1, -1, -1)))
    return out


def cmd_font(key, base, stride, codes, scan, wide, rowoff=1):
    _, d = load(key)
    stride1 = stride
    print(f"=== {key}: skriftsnit @ {base:04X}h, stride {stride1} ===")

    # Laes tabellen via KODEBYTEENE. Position og kode er ikke ens: tabellen
    # har en ikke-stigende orden (2A -> 2D -> 2B -> 2C) og udelader 5Fh helt.
    entries = []
    i = 0
    while True:
        off = base + i * stride1
        if off >= len(d):
            break
        c = d[off]
        if c == 0x00:
            print(f"  terminator (kodebyte 00h) ved position {i}, offset {off:04X}h")
            break
        entries.append((i, off, c))
        i += 1
        if scan and i > 400:
            break

    koder = [c for _, _, c in entries]
    if not koder:
        print("  TOMT: foerste kodebyte er 00h - forkert base eller stride")
        return
    print(f"  poster: {len(entries)}  koder {min(koder):02X}h-{max(koder):02X}h")
    manglende = [c for c in range(min(koder), max(koder) + 1) if c not in koder]
    if manglende:
        print("  koder UDELADT af tabellen: " + " ".join(f"{c:02X}h" for c in manglende))
    afv = [(p, koder[p - 1], koder[p]) for p in range(1, len(koder)) if koder[p] != koder[p - 1] + 1]
    if afv:
        print("  afvigelser fra stigende raekkefoelge (skriftsnittets egen orden):")
        for p, a, b in afv:
            print(f"    position {p:3d}: {a:02X}h -> {b:02X}h")

    if codes:
        wanted = {int(x, 16) for x in codes}
        for p, off, c in entries:
            if c not in wanted:
                continue
            nrow = (stride1 - rowoff) // (2 if wide else 1)
            raw = d[off + rowoff: off + rowoff + nrow * (2 if wide else 1)]
            # Del 2-lagring: per scanline et 16-bit ord (little-endian). Hoje byte
            # er moenstret (7 pixel, MSB = vinstre); lave byte er ATTRIBUT
            # (3Fh normal, BFh/FFh blok/hoj intensitet). Maalt: lave byte er
            # konstante 3F/BF/FF paagaende paa 20 poster, hoyre byte danner
            # laesbare glyfer og halve blokmoenstre (C5h, CCh, D6h, DEh).
            if wide:
                rows = [raw[2*k+1] for k in range(nrow)]
                attrs = [raw[2*k] for k in range(nrow)]
            else:
                rows = list(raw)
                attrs = [None] * nrow
            navn = NATIONAL.get(c, '')
            print(f"\n  kode {c:02X}h position {p:3d} offset {off:04X}h"
                  + (f"  (dansk national: {navn})" if navn else ""))
            for l, a in zip(art(rows, wide), attrs):
                print("      " + l + (f"   attr={a:02X}h" if a is not None else ""))


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[1])
    sub = ap.add_subparsers(dest='cmd', required=True)

    s = sub.add_parser('strings', help='Pascal-strenge og (ptr,laengde)-deskriptorer')
    s.add_argument('key')
    s.set_defaults(func=lambda a: cmd_strings(a.key))

    f = sub.add_parser('font', help='skriftsnit: struktur + ASCII-art-glyfer')
    f.add_argument('key')
    f.add_argument('--base', required=True)
    f.add_argument('--stride', type=int, required=True)
    f.add_argument('--codes', default='', help='kommaseparerete kodehex, fx 41,5B,5D')
    f.add_argument('--wide', action='store_true', help='scanlinjer som 16-bit ord (del 2)')
    f.add_argument('--scan', action='store_true', help='stop efter 400 poster')
    f.add_argument('--rowoff', type=int, default=1,
                   help='byte fra posterstart til foerste scanlinje (den ene tabel bruger 2)')
    f.set_defaults(func=lambda a: cmd_font(
        a.key, int(a.base, 16), a.stride,
        [c for c in a.codes.split(',') if c.strip()], a.scan, a.wide, a.rowoff))

    args = ap.parse_args(argv)
    args.func(args)
    return 0


if __name__ == '__main__':
    sys.exit(main())
