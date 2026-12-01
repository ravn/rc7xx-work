#!/usr/bin/env python3
"""
Tilfoej samlede bitmap-blokke til alle glyph/tegn-sektioner i .asm og .inc filer.
Bitmap (ASCII-art af karakteren) indsaettes som kommentarblok EFTER header-linjen.
Skriver enten til samme fil (inplace) eller stdout.
"""
import re, sys, argparse

def byte_to_row(b):
    return ''.join('#' if (b >> (7-i)) & 1 else '.' for i in range(8))

def lines_to_bitmap_block(scanlines):
    return [f";   {byte_to_row(b)}\n" for b in scanlines]

# Regexes
RE_GLYPH_HDR  = re.compile(r'^(; ---\s+(?:Glyf|Tegn)\s+[0-9A-Fa-f]+h.*---)\s*$')
RE_DB_BYTE    = re.compile(r'^\s+DB\s+([0-9A-Fa-f]+)h\s*(?:;.*)?$', re.I)
RE_BITMAP_LINE = re.compile(r'^;   [.#]{8}\s*$')
RE_SECTION    = re.compile(r'^(?:;|[A-Za-z_])')  # naeste sektion eller label

def collect_scanlines(lines, start):
    """
    Saml scanline-bytes fra 'start'-index.
    Foerste DB = tegnkode (springes over).
    Stop naar:
      - vi har set <= 14 scanlines og naeste linje er en ny glyph-header
      - vi rammer en linje der ikke er DB, tom eller kommentar
    Returnerer (scanlines, naeste_i).
    """
    scanlines = []
    tegnkode_set = False
    j = start
    while j < len(lines):
        stripped = lines[j].strip()
        if not stripped:
            j += 1
            continue
        if stripped.startswith(';'):
            # Er det en ny glyph-header? Stop da.
            if RE_GLYPH_HDR.match(stripped):
                break
            # Anden kommentar: spring over
            j += 1
            continue
        mm = RE_DB_BYTE.match(lines[j])
        if mm:
            b = int(mm.group(1), 16)
            if not tegnkode_set:
                tegnkode_set = True  # foerste byte = tegnkode
            else:
                scanlines.append(b)
                # Glyph-tabeller har normalt 10 scanlinjer (spx 50Hz/special)
                # eller 14 (60Hz-60Hz-streger). Stop naar vi har 10+ og
                # naeste linje er en ny header eller ikke-DB
                if len(scanlines) >= 10:
                    # Peak: er naeste ikke-tomme linje en ny header?
                    k = j + 1
                    while k < len(lines) and not lines[k].strip():
                        k += 1
                    if k >= len(lines) or not RE_DB_BYTE.match(lines[k]):
                        j += 1
                        break
            j += 1
        else:
            break
    return scanlines, j

def process(text):
    lines = text.splitlines(keepends=True)
    out   = []
    i     = 0
    changes = 0

    while i < len(lines):
        line = lines[i]
        m = RE_GLYPH_HDR.match(line.rstrip())
        if m:
            out.append(line)
            i += 1
            # Tjek: er der ALLEREDE en bitmap-blok?
            if i < len(lines) and RE_BITMAP_LINE.match(lines[i].rstrip()):
                while i < len(lines) and RE_BITMAP_LINE.match(lines[i].rstrip()):
                    out.append(lines[i])
                    i += 1
                continue
            # Saml scanlines
            scanlines, _ = collect_scanlines(lines, i)
            if scanlines:
                for bline in lines_to_bitmap_block(scanlines):
                    out.append(bline)
                changes += 1
            continue
        out.append(line)
        i += 1

    return ''.join(out), changes

def main():
    p = argparse.ArgumentParser()
    p.add_argument('filer', nargs='+')
    p.add_argument('--dry-run', action='store_true')
    args = p.parse_args()
    for path in args.filer:
        with open(path, encoding='utf-8') as f:
            orig = f.read()
        result, n = process(orig)
        if n == 0:
            print(f'{path}: ingen aendringer')
            continue
        print(f'{path}: {n} bitmap-blokke tilfoejt')
        if not args.dry_run:
            with open(path, 'w', encoding='utf-8') as f:
                f.write(result)

if __name__ == '__main__':
    main()
