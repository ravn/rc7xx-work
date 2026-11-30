#!/usr/bin/env python3
"""Sætningsvis byte-orakel for ASM86-porten.

Hver kørbar sætning i den porterede kilde baerer en byte-annotation fra
dekodningen, skrevet om til flad PROM-adresse af asm86_port.py:

    MOV      DX, 00076h  ; [F0004: BA 76 00]

Oraklet stiller to sammenhaengende spoergsmaal:

  1. Moeder annotationen PROM-billedet?  (Dekodningens eget krav, allerede
     verificeret af verify_asm_coverage.py. Brud her betyder at porten har
     FLYTTET annotationen, f.eks. gal segmentbase.)
  2. Moeder ASM86s egne maskinkodede byte (fra .H86) annotationen paa samme
     adresse?  Brud her er en PORTFEJL: ASM86 indkodede noget andet end
     dekodningen siger -- f.eks. en operand ASM86 misforstaar (`[DI]` uden
     displacement bliver FF 15 i stedet for FF 95 00 00).

Daecklingstaellingen finder vi i asm86_h86_verify.py; dette vaerktojet gaar ett
trin ned og peger paa den enkelte saetning som er aarsag til forskudningen.
Krever at ASM86 gikk feilfritt (0 errorer); ellers er NOP-fyll fra feilaktige
linjer ikke meiningsfullt.

Kjoer:
  python3 tools/asm86_port.py
  python3 tools/asm86_run.py scratch/tmp/bp-port/rc759boo.asm --keep
  python3 tools/asm86_stmt_diff.py [--max N]
"""

import argparse
import collections
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import asm86_h86_verify as H86

RE_FLAT_ANT = re.compile(r";\s*\[F([0-9A-Fa-f]{4})\s*:\s*([0-9A-Fa-f ]+?)\]")
VIS_BYTE = 12


def les_annotasjoner(sti):
    """[(linjenummer, kildeetekst, [(flat, [byte,...]), ...]), ...] for maerkede linjer."""
    ut = []
    for nr, rad in enumerate(open(sti, encoding="latin-1").read().splitlines(), 1):
        funnet = [(int(m.group(1), 16), [int(x, 16) for x in m.group(2).split()])
                  for m in RE_FLAT_ANT.finditer(rad)]
        if funnet:
            ut.append((nr, rad.strip(), funnet))
    return ut


def hoved():
    ap = argparse.ArgumentParser()
    ap.add_argument("--kilde", default="scratch/tmp/bp-port/rc759boo.asm")
    ap.add_argument("--h86", default="scratch/tmp/bp-a86/rc759boo.h86")
    ap.add_argument("--rom", default=H86.PROM_FIL)
    ap.add_argument("--max", type=int, default=25)
    args = ap.parse_args()
    for sti in (args.kilde, args.h86):
        if not os.path.exists(sti):
            print("FINDES IKKE: %s" % sti)
            return 2

    rom, romsti, crc = H86.finn_rom(args.rom)
    bilde, poster, start, advarsler = H86.les_h86(args.h86)
    ann = les_annotasjoner(args.kilde)
    print("=== ASM86 setningsorakel ===")
    print("  maerkede saetninger: %d  .H86-poster: %d  PROM %s CRC32=%08x"
          % (len(ann), len(poster), args.rom, crc))

    feil_annotasjon = 0                 # annotationen moeder ikke PROM
    feil_asm86 = 0                      # ASM86 indkodede noget andet
    ikke_maskinet = 0
    gruppert = collections.Counter()
    for nr, rad, funnet in ann:
        mnemonikk = rad.split()[0].upper() if rad.split() else "?"
        for flat, byte in funnet:
            for i, forventet in enumerate(byte):
                a = flat + i
                if rom[a] != forventet:
                    feil_annotasjon += 1
                    gruppert["annotation mod PROM | %s" % mnemonikk] += 1
                elif a not in bilde:
                    ikke_maskinet += 1
                    gruppert["ikke maskinkodet af ASM86 | %s" % mnemonikk] += 1
                elif bilde[a] != forventet:
                    feil_asm86 += 1
                    gruppert["ASM86 afviger | %s" % mnemonikk] += 1

    annoterte = sum(len(b) for _, _, funnet in ann for _, b in funnet)
    print("  annoterede byte:  %d" % annoterte)
    print("  annotationsfejl:  %d  (annotationen moeder ikke PROM)" % feil_annotasjon)
    print("  ASM86-afvigelser: %d  (ASM86 indkodede noget andet)" % feil_asm86)
    print("  ikke maskinkodet: %d  (ADI uden for .H86)" % ikke_maskinet)
    foraarsak, antall = None, None
    for aarsak, antall in gruppert.most_common(10):
        print("    %5d x %s" % (antall, aarsak))

    viste = 0
    for nr, rad, funnet in ann:
        if viste >= args.max:
            break
        for flat, byte in funnet:
            ussel = any(rom[flat + i] != byte[i]
                        or (flat + i) not in bilde
                        or bilde[flat + i] != byte[i] for i in range(len(byte)))
            if ussel:
                viste += 1
                print("\n  %s:%d" % (os.path.basename(args.kilde), nr))
                print("    %s" % rad[:112])
                print("    PROM/annot: %s" % " ".join("%02X" % b for b in byte[:VIS_BYTE]))
                print("    ASM86 ga:   %s" % " ".join(
                    ("%02X" % bilde[flat + i]) if (flat + i) in bilde else "--"
                    for i in range(min(len(byte), VIS_BYTE))))
                break
    totalt = feil_annotasjon + feil_asm86 + ikke_maskinet
    print("\n=== %s ===" % ("OK" if totalt == 0 else "AVVIK"))
    return 0 if totalt == 0 else 1


if __name__ == "__main__":
    sys.exit(hoved())
