#!/usr/bin/env python3
"""
asm86_h86_verify.py — Er ASM86s egne .H86-maskinposter identiske med PROM'en?

ORAKLET. Vi assemblerer den porterede dekodningen med DR ASM86 under emu2
(tools/asm86_run.py) og laeser maskinposterne i .H86 tilbage. ASM86s encoder
er en uafhaengig implementering af 8086-kodningen — hvis byte overensstemmer
100 %, staar baade dekodningen og porten over for en part der ikke deler
fejltilfaelde med dekodningen. (Modstykket verify_asm_coverage.py laeser
ASM-TEKSTEN og er derfor cirkulaert for instruktionskodning; det er dette
vaerktoj ikke.)

.H86-formatet (maalt paa rc759boo.h86, verificeret post for post):
    :<antal 2><adresse 4><type 2><data ...><checksum 2>   (ASCII-hex)
  type 81 = data, placeres paa 16-bit adresse (flat model: ROM-offset)
  type 03 = start CS:IP (4 data-byte)    type 01 = EOF
Efter EOF-posten skriver ASM86 en raekke 0FFh som IKKE er objektdata og skal
klippes vaek — ellers bliver filen 81280 byte for en 32768 byte PROM.

Vigtigt: en ERROR-linje i ASM86 fyldes med 90h (NOP) i forkert laengde. En
byte-diff har derfor kun mening naar ASM86 melder NUMBER OF ERRORS: 0
(vaerktojet naegter at konkludere hvis nogen post ligner NOP-fyld).

Koer fra workspace-roden:
    python3 tasks/rc759-bootprom/tools/asm86_h86_verify.py
    python3 tasks/rc759-bootprom/tools/asm86_h86_verify.py --detalje
"""
import argparse
import os
import re
import sys
import zlib

HER = os.path.dirname(os.path.abspath(__file__))
ROT = os.path.abspath(os.path.join(HER, "..", "..", ".."))
ROM_KATALOG = os.path.join(ROT, "tasks", "rc759-bootprom", "roms")
PROM_FIL = "RC759-ROM-v1-2.1_ROA956-ROA955.rom"
PROM_CRC32 = 0x3A777D56
PROM_STOERRELSE = 0x8000
POST_RE = re.compile(r":([0-9A-Fa-f]{2})([0-9A-Fa-f]{4})([0-9A-Fa-f]{2})([0-9A-Fa-f]*)")
EOF_POST = ":00000001FF"

# Regioner — graenserne er ikke gættede: de er de flade ORG-adresser porten
# selv skriver ud (jf. SEGMENT ... AT ... i dekodningen).
REGIONER = [
    (0x0000, 0x383C, "DATA  (i82730-vektorer, tabeller, POST-tekster)"),
    (0x383C, 0x3840, "PADDING (ALIGN 16)"),
    (0x3840, 0x7F80, "KODE  (FB84:0000 ...)"),
    (0x7F80, 0x7FF0, "RESET-STUBB (FFF8:0008)"),
    (0x7FF0, 0x8000, "RESET-/IRQ-VEKTORER (FFFF)"),
]


def les_h86(sti):
    """Returner (byteordning dict, postliste, start-CS:IP, advarsler)."""
    rad = open(sti, encoding="latin-1").read()
    if EOF_POST not in rad:
        raise SystemExit("INNLESING NEKTA: ingen EOF-post (%s) i %s — fila er "
                         "truleg delt av ASM86 eller ufullstendig" % (EOF_POST, sti))
    rad = rad.split(EOF_POST)[0]
    rad = rad.replace("\r", "").replace("\n", "")
    bilde = {}
    poster = []
    advarslar = []
    start = None
    for cnt_s, adr_s, typ_s, data in POST_RE.findall(rad):
        antal = int(cnt_s, 16)
        adresse = int(adr_s, 16)
        typ = int(typ_s, 16)
        bytes_ = bytearray.fromhex(data)
        postsum = bytes_.pop() if bytes_ else 0
        # Sjekksum: to-komplement av summen av alle byte unntatt sjekken selbst
        innhold = bytearray.fromhex(cnt_s + adr_s + typ_s + data[:-2])
        rekna = ((~ (sum(innhold) & 0xFF)) + 1) & 0xFF
        if rekna != postsum:
            advarslar.append("FEIL SJEEKKSUM ved %04X type %02X: post seier "
                             "%02X, rekna %02X" % (adresse, typ, postsum, rekna))
        if antal != len(bytes_):
            advarslar.append("FEIL ANTALL ved %04X type %02X: post seier %02X, "
                             "data %02X byte" % (adresse, typ, antal, len(bytes_)))
        poster.append((adresse, typ, bytes(bytes_), int(postsum)))
        if typ == 0x03:
            start = "CS=%04X IP=%04X" % (
                (bytes_[3] << 8) | bytes_[2], (bytes_[1] << 8) | bytes_[0])
        elif typ in (0x81, 0x82):
            # 0x81 = CSEG data, 0x82 = DSEG data — begge giver absolutte ROM-offsets
            # naar kilden bruger CSEG/DSEG med absolutte adresser + ORG
            for i, b in enumerate(bytes_):
                adresse_ = (adresse + i) & 0xFFFF
                if adresse_ in bilde and bilde[adresse_] != b:
                    advarslar.append("MOTSEIENDE BYTE ved %04X: %02X vs %02X"
                                     % (adresse_, bilde[adresse_], b))
                bilde[adresse_] = b
        elif typ in (0x03, 0x85, 0x86):
            pass  # CS:IP, seg-switch, seg-def: metadata, ikke PROM-bytes
        else:
            advarslar.append("UKJEND POSTTYPE %02X ved %04X" % (typ, adresse))
    return bilde, poster, start, advarslar


def sammenlign(bilde, rom):
    """Returner rapport over overensstemmelse mellem .H86-poster og PROM-byte."""
    linjer = []
    dekk = sum(1 for a in bilde if a < PROM_STOERRELSE)
    riktige = sum(1 for a, b in bilde.items() if a < PROM_STOERRELSE and b == rom[a])
    feil = sorted(a for a, b in bilde.items()
                  if a < PROM_STOERRELSE and b != rom[a])
    manglar = [a for a in range(PROM_STOERRELSE) if a not in bilde]
    linjer.append("  .H86-poster uden for PROM: %d" %
                  sum(1 for a in bilde if a >= PROM_STOERRELSE))
    linjer.append("  Daeckede byte: %d / %d  (%.3f %%)" %
                  (dekk, PROM_STOERRELSE, 100.0 * dekk / PROM_STOERRELSE))
    linjer.append("  Korrekte byte: %d / %d  (%.3f %%)" %
                  (riktige, PROM_STOERRELSE, 100.0 * riktige / PROM_STOERRELSE))
    linjer.append("  Fejl byte:     %d" % len(feil))
    linjer.append("  Mangler:       %d" % len(manglar))
    linjer.append("")
    for lo, hi, namn in REGIONER:
        n = hi - lo
        d = sum(1 for a in range(lo, hi) if a in bilde)
        r = sum(1 for a in range(lo, hi) if bilde.get(a) == rom[a])
        linjer.append("  %-46s %5d/%5d daecket, %5d/%5d korrekt%s"
                      % (namn, d, n, r, n, "" if d == r == n else "  <-- AVVIK"))
    return linjer, feil, manglar, (dekk == PROM_STOERRELSE and riktige == PROM_STOERRELSE)


def finn_rom(romnavn):
    """Find PROM-filen og befraeft at CRC32 er den forventede — ellers lyver oraklet."""
    sti = os.path.join(ROM_KATALOG, romnavn)
    if not os.path.isfile(sti):
        raise SystemExit("Finder ikke PROM-filen: %s" % sti)
    rom = open(sti, "rb").read()
    crc = zlib.crc32(rom) & 0xFFFFFFFF
    if len(rom) != PROM_STOERRELSE:
        raise SystemExit("PROM'en er %d byte, forventer %d" % (len(rom), PROM_STOERRELSE))
    if crc != PROM_CRC32:
        raise SystemExit("CRC32 paa %s er %08x, forventar %08x — feil PROM eller "
                         "korrupt fil, samanlikninga ville vore meiningslaus"
                         % (romnavn, crc, PROM_CRC32))
    return rom, sti, crc


def hoved():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[1])
    ap.add_argument("--h86", default=os.path.join(ROT, "scratch", "tmp", "bp-a86",
                                                  "rc759boo.h86"))
    ap.add_argument("--rom", default=PROM_FIL)
    ap.add_argument("--detalje", action="store_true", help="skriv de 40 foerste afviks-byte")
    args = ap.parse_args()

    if not os.path.isfile(args.h86):
        raise SystemExit("Finder ikke .H86-filen: %s\nKoer foerst:  python3 "
                         "tasks/rc759-bootprom/tools/asm86_run.py "
                         "scratch/tmp/bp-port/rc759boo.asm --keep" % args.h86)
    rom, romsti, crc = finn_rom(args.rom)
    bilde, poster, start, advarslar = les_h86(args.h86)
    nop = sum(1 for a, t, d, c in poster if t == 0x81 and d and set(d) == {0x90})

    print("=== ASM86 .H86 mod PROM (uafhaengigt indkodnings-orakel) ===")
    print("  .H86:     %s" % args.h86)
    print("  PROM:     %s  CRC32=%08x" % (os.path.relpath(romsti, ROT), crc))
    print("  Poster:    %d (typ 81), start %s" %
          (sum(1 for p in poster if p[1] == 0x81), start or "ingen"))
    if advarslar:
        print("  --- POSTADVARSEL (sandsynligvis ERROR-fyld fra ASM86) ---")
        for a in advarslar[:12]:
            print("    " + a)
        if len(advarslar) > 12:
            print("    ... og %d flere" % (len(advarslar) - 12))
    if nop:
        print("  OBS: %d poster er rene 90h (NOP) — ligner ASM86s"
              " ERROR-fyld. Resultatet er kun til at stole paa med 0 ERRORER." % nop)

    linjer, feil, manglar, heilt_riktig = sammenlign(bilde, rom)
    for l in linjer:
        print(l)
    if args.detalje and (feil or manglar):
        print("  --- Foerste 40 afvigelser ---")
        for a in (feil + manglar)[:40]:
            print("    %04X  PROM=%02X  .H86=%s" %
                  (a, rom[a], ("%02X" % bilde[a]) if a in bilde else "—"))
    print("=== KONKLUSION ===")
    if heilt_riktig:
        print("  BYTE-EKSAKT: ASM86s indkodning giver alle 32768 PROM-byte "
              "identiske. (V)erificeret mod CRC-bekraeftet PROM.")
        return 0
    print("  IKKE byte-eksakt endnu: %d fejl, %d mangler. (G)æt: se "
          "afvikslisten ovenfor." % (len(feil), len(manglar)))
    return 1


if __name__ == "__main__":
    sys.exit(hoved())
