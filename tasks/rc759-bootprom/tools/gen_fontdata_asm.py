#!/usr/bin/env python3
"""
Generer fontdata.asm -- ren DR ASM86 (ingen preprocesser).
Henter data fra rc759_bootloader_v2.1.asm og font-inc-filerne.
Producerer et linkbart DSEG-modul: 009Eh-2161h (8388 bytes).
"""
import re, sys
from pathlib import Path

ROOT = Path(__file__).parent.parent

def read_data_section(path, start_label, end_comment_or_label=None):
    """Udtræk DB/DW-linjer + kommentarer fra en sektion i en .asm/.inc-fil."""
    lines = Path(path).read_text(encoding='utf-8').splitlines()
    in_section = False
    result = []
    for line in lines:
        stripped = line.strip()
        if not in_section:
            if re.match(r'^' + re.escape(start_label) + r'\s*:', stripped) or \
               stripped == start_label + ':':
                in_section = True
                result.append(line)
                continue
        else:
            # Stop ved naeste major label (ikke loc_ eller bitmap-kommentar)
            if end_comment_or_label and end_comment_or_label in stripped:
                break
            if re.match(r'^[A-Za-z_]\w*:\s*$', stripped) and \
               not stripped.startswith('loc_') and \
               'font_table' not in stripped and \
               'special_glyphs' not in stripped and \
               stripped not in ('font_table_50hz:', 'font_table_60hz:',
                                'special_glyphs_01_to_1f:'):
                break
            result.append(line)
    return result

# Hent special glyphs fra .asm
def get_special_glyphs():
    lines = Path(ROOT / 'rc759_bootloader_v2.1.asm').read_text(encoding='utf-8').splitlines()
    result = []
    in_sec = False
    for line in lines:
        s = line.strip()
        if s == 'special_glyphs_01_to_1f:':
            in_sec = True
            continue
        if in_sec:
            # Stop ved %include (font_50hz_dk710.inc følger direkte efter)
            if s.startswith('%include') or s.startswith('%'):
                break
            if re.match(r'^; ---\s+REGNECENTRALEN', s) or \
               'REGNECENTRALEN RC759' in s or \
               s.startswith('font_table_50hz') or \
               (re.match(r'^[A-Za-z_]\w*:', s) and 'glyf' not in s.lower() and
                'table' not in s.lower()):
                break
            # Medtag kommentarer og DB-linjer
            result.append(line)
    return result

def get_font_inc(path):
    """Hent al indhold fra en font .inc fil (uden header-kommentarer)."""
    lines = Path(path).read_text(encoding='utf-8').splitlines()
    result = []
    past_header = False
    for line in lines:
        s = line.strip()
        if not past_header:
            # Spring over header-blokken (=== linjer + fil-beskrivelse)
            if s.startswith('font_table_') or s.startswith('font_60hz_') or \
               re.match(r'font_\w+:', s):
                past_header = True
                result.append(line)
            elif s and not s.startswith(';') and not s.startswith('%'):
                past_header = True
                result.append(line)
        else:
            # Stop ikke-ASM86 direktiver
            if s.startswith('%'):
                continue
            result.append(line)
    return result

# Bemærk: GAP 0B7Dh-0B8Ch er allerede i slutningen af font_50hz_dk710.inc
# (slutmarkør + 15 padding-bytes). GAP_COMMENT er derfor fjernet.

HEADER = """\
;=============================================================================
; FONTDATA.ASM -- RC759 Piccoline font-tabeller
; Assembler: DR ASM86 v1.1 (CP/M-86)
; Linkes med: LINK86 FONTDATA.OBJ, ...
;
; Daekning: F800:009Eh-2161h (8388 bytes)
;   009Eh-01DCh  Special-glyffer (29 poster, stride 11)
;   01DDh-0B7Ch  50 Hz skærmfont DK710 (224 poster, stride 11)
;   0B7Dh-0B8Ch  Padding (16 nul-bytes)
;   0B8Dh-2161h  60 Hz skærmfont DK914 (stride 15 + stride 29)
;
; CRC32 kilde-PROM: 3a777d56 (rc759-1-2.1.rom)
;
; Bemærk: ASM86 v1.1 understøtter ikke NAME/PUBLIC/EXTRN.
; Labels herunder er lokale (dokumentation); adresser som koden
; refererer til er absolut indkodet i den kodende kilde.
;=============================================================================

        DSEG

; ============ Special-glyffer 009Eh-01DCh ============
special_glyphs:
"""

FOOTER = """\

        END
"""

def clean_line(line):
    """Fjern NASM-specifikt præfiks og normaliser til ren ASM86."""
    # Fjern '%include' linjer
    if line.strip().startswith('%'):
        return None
    return line

out_lines = [HEADER]

# 1. Special glyphs fra .asm
sg = get_special_glyphs()
for l in sg:
    c = clean_line(l)
    if c is not None:
        out_lines.append(c)

# 2. 50Hz font
out_lines.append('\n; ============ 50 Hz font DK710 01DDh-0B7Ch ============\n')
f50 = get_font_inc(ROOT / 'font_50hz_dk710.inc')
for l in f50:
    c = clean_line(l)
    if c is not None:
        out_lines.append(c)

# 3. 60Hz font (GAP er allerede i slutningen af font_50hz_dk710.inc)
out_lines.append('; ============ 60 Hz font DK914 0B8Dh-2161h ============\n')
f60 = get_font_inc(ROOT / 'font_60hz_dk914.inc')
for l in f60:
    c = clean_line(l)
    if c is not None:
        out_lines.append(c)

out_lines.append(FOOTER)

result = '\n'.join(str(l) if not isinstance(l, str) else l
                  for l in out_lines
                  if l is not None)

# Normaliser linjeskift
result = re.sub(r'\n{3,}', '\n\n', result)

out_path = ROOT / 'fontdata.asm'
out_path.write_text(result, encoding='utf-8')

lines = result.splitlines()
db_lines = sum(1 for l in lines if l.strip().upper().startswith('DB'))
cmt_lines = sum(1 for l in lines if l.strip().startswith(';'))
print(f"Skrevet: {out_path}")
print(f"Linjer total: {len(lines)}")
print(f"  DB-linjer: {db_lines}")
print(f"  Kommentarer: {cmt_lines}")
