#!/usr/bin/env python3
"""Generér en RASM-86-v1.4a-venlig kopi af code.asm (byte-eksakt build).

To deterministiske linjetransformationer (verificeret at ramme præcis 30 linjer,
ingen andre):

  1. PUSHA/POPA (25 linjer): `DB 060h/061h ; ...` -> rigtige mnemoniker `PUSHA`/
     `POPA`.  RASM-86 v1.4a med `$186`-switch encoder disse til 0x60/0x61 — de
     80186-instruktioner ASM86 v1.1 ikke kender (ERROR NO 1).  Beholder den
     oprindelige `[Fxxxx: 60/61]`-kommentar.

  2. CS:-quirk (5 linjer): `MOV/CALL ... CS:WORD/BYTE PTR [base/index]` ->
     `DB 02Eh, <op>, <modrm>, 000h, 000h`.  ASM86 v1.1 har en CS:-specifik quirk:
     CS: + base/index-memory-operand giver altid disp16=0000 (5 byte).  RASM-86
     v1.4a kan ikke gengive den fra nogen syntaks (den folder +0 -> 3 byte;
     PSYN3-probe), så disse 5 linjer skal være eksplicitte DB.  Kun base/index-
     former ramme; `CS:WORD PTR .00000h` (direkte adresse, linje 843) encodes
     korrekt af RASM-86 og røres ikke.

Brug:
    python3 tools/gen_rasm14_patched_code.py [--out patched/code.asm]
Læser tasks/rc759-bootprom/code.asm, skriver den patchede kopi.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

HER = Path(__file__).resolve().parent
ROOT = HER.parent                           # tools -> rc759-bootprom
SRC = ROOT / "code.asm"

# PUSHA/POPA: "    DB  060h  ; PUSHA: ...  ; [F5026: 60]"
PUSHA_RE = re.compile(
    r'^(\s*)DB\s+060h\s*;.*?(\[F[0-9A-F]+:\s*60\])\s*$')
POPA_RE = re.compile(
    r'^(\s*)DB\s+061h\s*;.*?(\[F[0-9A-F]+:\s*61\])\s*$')

# CS:-quirk: "    MOV      DX, CS:WORD PTR [BX]  ; [F40C4: 2E 8B 97 00 00]"
# Fanger hele instruktionen (grp 2) + komentar (grp 3).  Kun base/index-former
# (CS:...PTR med Åbn bracket) er quirk; direkte adresse (.00000h, linje 843)
# encodes korrekt af RASM-86 og filtreres fra af CS_QUIRK_RE i patch_line.
CS_RE = re.compile(
    r'^(\s*)(\S.*?)\s*;\s*(\[F[0-9A-F]+:\s*[0-9A-F ]+\])\s*$')
CS_QUIRK_RE = re.compile(r'CS:(?:WORD|BYTE) PTR \[')


def db_from_hex(hexstr: str) -> str:
    """'2E 8B 97 00 00' -> '02Eh, 08Bh, 097h, 000h, 000h' (hver byte 0-prefixed +h)."""
    parts = []
    for tok in hexstr.split():
        parts.append("0" + tok + "h")     # '2E' -> '02Eh', '00' -> '000h'
    return ", ".join(parts)


def patch_line(line: str):
    """Returnér (ny_linje, kategori) eller (None, None) hvis linjen røres ikke."""
    m = PUSHA_RE.match(line)
    if m:
        return f"{m.group(1)}PUSHA  ; 80186; $186 -> 60h  ; {m.group(2)}", "pusha"
    m = POPA_RE.match(line)
    if m:
        return f"{m.group(1)}POPA  ; 80186; $186 -> 61h  ; {m.group(2)}", "popa"
    m = CS_RE.match(line)
    if m:
        indent, instr, comment = m.groups()
        # Kun base/index-CS:-former er quirk; direkte adresse (.00000h) filtreras fra.
        if not CS_QUIRK_RE.search(instr):
            return None, None
        # Kommentar indeholder de præcise 5 PROM-byte: [Fxxxx: 2E 8B 97 00 00]
        hexbytes = re.search(r':\s*([0-9A-F ]+)\]$', comment).group(1)
        db = db_from_hex(hexbytes)
        var = " ".join(instr.split())         # normaliser whitespace i "var:"-del
        new = (f"{indent}DB  {db}  ; var: {var} -- ASM86 v1.1 CS:-quirk "
               f"(disp16=0); RASM-86 kan ikke gjengi den  ; {comment}")
        return new, "cs"
    return None, None


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=str(HER.parent / "uasm" / "patched" / "code.asm"))
    ap.add_argument("--src", default=str(SRC))
    args = ap.parse_args()

    text = Path(args.src).read_text("latin-1")
    # Split kun på ægte CR/LF (splitlines ville splitte på 0x85 i UTF-8-læsning).
    lines = text.replace("\r\n", "\n").replace("\r", "\n").split("\n")
    trailing_nl = bool(lines) and lines[-1] == ""
    if trailing_nl:
        lines.pop()

    counts = {"pusha": 0, "popa": 0, "cs": 0}
    out = []
    for line in lines:
        new, cat = patch_line(line)
        if cat:
            counts[cat] += 1
            out.append(new)
        else:
            out.append(line)

    total = sum(counts.values())
    if total != 30:
        print(f"FEJL: ventede 30 transformationer (25 PUSHA/POPA + 5 CS), fik {total}: {counts}",
              file=sys.stderr)
        return 1

    outpath = Path(args.out)
    outpath.parent.mkdir(parents=True, exist_ok=True)
    # LF — matcher originalen; builderens transform() konverterer til CRLF til RASM-86.
    outpath.write_text("\n".join(out) + ("\n" if trailing_nl else ""), encoding="latin-1")
    print(f"patched {total} linjer ({counts['pusha']} PUSHA + {counts['popa']} POPA, "
          f"{counts['cs']} CS:-quirk) -> {outpath}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())