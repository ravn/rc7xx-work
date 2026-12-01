#!/usr/bin/env python3
"""
Generer tables.asm -- DR ASM86 DSEG-modul for SECTION 2:
Lookup-tabeller, system-strenge og IVT-prototype (2162h-383Fh, 5854 bytes).
Udtraekker linjerne direkte fra rc759_bootloader_v2.1.a86.
"""
import re
from pathlib import Path

ROOT = Path(__file__).parent.parent
A86  = ROOT / 'rc759_bootloader_v2.1.a86'
OUT  = ROOT / 'tables.asm'

HEADER = """\
;=============================================================================
; TABLES.ASM -- RC759 Piccoline lookup-tabeller, system-strenge, IVT-prototype
; Assembler: DR ASM86 v1.1 (CP/M-86)
; Linkes med: LINK86 DISPLAY_INIT.OBJ, FONTDATA.OBJ, TABLES.OBJ, ...
;
; Daekning: F800:2162h-383Fh (5854 bytes)
;   2162h-21D0h  Scancode-til-ASCII konverteringstabel (111 bytes)
;   21D1h-2247h  Selftest/POST fejlbeskeder (Pascal-strenge)
;   2248h-22B7h  IVT-prototype (Interrupt Vector Table, 112 bytes)
;   22B8h-383Bh  System-strenge, tabeller, net-konfig mm.
;   383Ch-383Fh  Paragraf-justering (4 x 0FFh)
;
; CRC32 kilde-PROM: 3a777d56 (rc759-1-2.1.rom)
;
; Bemærk: ASM86 v1.1 understøtter ikke NAME/PUBLIC/EXTRN.
;=============================================================================

        DSEG    02162h
        ORG     02162h

"""

FOOTER = """\

        END
"""

# Find linjer i .a86 fra "SECTION 2" til "SECTION 3"
lines = A86.read_text(encoding='utf-8').splitlines()
in_sec = False
out_lines = []

for lineno, line in enumerate(lines, 1):
    s = line.strip()
    # Start ved SECTION 2
    if 'SECTION 2: LOOKUP TABLES' in s:
        in_sec = True
        continue
    # Stop ved SECTION 3 (kode)
    if in_sec and 'SECTION 3: PRIMARY CODE SEGMENT' in s:
        break
    if in_sec:
        # Fjern dobbelt semikolon fra port-kommentarer
        cleaned = re.sub(r'^(; ); ', r'\1', line)
        # Fjern CSEG/DSEG/ORG-direktiver (de er ikke relevante her)
        s2 = cleaned.strip()
        if s2.startswith('DSEG') or s2.startswith('CSEG') or s2.startswith('ORG'):
            continue
        # Fjern port-kommenteringer der beskriver segment-skift
        if s2.startswith('; [port] SEGMENT'):
            continue
        out_lines.append(cleaned)

# Fjern ledende/efterfølgende blanke linjer
while out_lines and not out_lines[0].strip():
    out_lines.pop(0)
while out_lines and not out_lines[-1].strip():
    out_lines.pop()

result = HEADER + '\n'.join(out_lines) + FOOTER
OUT.write_text(result, encoding='utf-8')

# Tæl bytes
db_bytes = 0
dw_bytes = 0
for l in result.splitlines():
    s = l.strip()
    if s.upper().startswith('DB'):
        after = s[2:].strip()
        if ';' in after: after = after[:after.index(';')].strip()
        db_bytes += len([p for p in after.split(',') if p.strip()])
    elif s.upper().startswith('DW'):
        after = s[2:].strip()
        if ';' in after: after = after[:after.index(';')].strip()
        # Håndter label+DW form: "label DW val"
        parts = after.split()
        if parts and not any(c in parts[0] for c in '0123456789'):
            after = ' '.join(parts[1:]) if len(parts) > 1 else ''
        dw_bytes += len([p for p in after.split(',') if p.strip()]) * 2

print(f"Skrevet: {OUT}")
print(f"Linjer: {len(result.splitlines())}")
print(f"DB bytes: {db_bytes}, DW bytes: {dw_bytes}, total: {db_bytes + dw_bytes}")
print(f"Forventet: 5854 bytes (2162h-383Fh)")
