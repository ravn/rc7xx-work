#!/usr/bin/env python3
"""
Generer de tre kode-moduler fra rc759_bootloader_v2.1.a86:
  code.asm        CSEG 3840h: primær kode (3840h-7F87h, 18240 bytes)
  reset_stub.asm  CSEG 7F80h: reset-entry (7F88h-7FDFh, 104 bytes)
  reset_vector.asm CSEG 7FF0h: CPU-reset + 82730 SCP (7FF0h-7FFFh, 16 bytes)
"""
import re
from pathlib import Path

ROOT = Path(__file__).parent.parent
A86  = ROOT / 'rc759_bootloader_v2.1.a86'

SECTIONS = [
    {
        'out':   ROOT / 'code.asm',
        'start': 'SECTION 3: PRIMARY CODE SEGMENT',
        'stop':  'SECTION 4: 80186 RESET ENTRY STUB',
        'cseg':  '03840h',
        'org':   '03840h',
        'title': 'CODE.ASM -- RC759 Piccoline primær kode',
        'cover': 'FB84:0000h-3F47h (3840h-7F87h, 18240 bytes)',
    },
    {
        'out':   ROOT / 'reset_stub.asm',
        'start': 'SECTION 4: 80186 RESET ENTRY STUB',
        'stop':  'SECTION 5: 80186 RESET VECTOR',
        'cseg':  '07F80h',
        'org':   '07F88h',
        'title': 'RESET_STUB.ASM -- RC759 Piccoline 80186 reset-entry',
        'cover': 'FFF8:0008h (7F88h-7FEFh, ~104 bytes)',
    },
    {
        'out':   ROOT / 'reset_vector.asm',
        'start': 'SECTION 5: 80186 RESET VECTOR',
        'stop':  None,  # slut af fil
        'cseg':  '07FF0h',
        'org':   '07FF0h',
        'title': 'RESET_VECTOR.ASM -- RC759 Piccoline CPU-reset + 82730 SCP',
        'cover': 'FFFF:0000h (7FF0h-7FFFh, 16 bytes)',
    },
]

lines = A86.read_text(encoding='utf-8').splitlines()

def extract_section(start_marker, stop_marker):
    in_sec = False
    result = []
    for line in lines:
        s = line.strip()
        if start_marker in s:
            in_sec = True
            continue
        if in_sec:
            if stop_marker and stop_marker in s:
                break
            # Ryd port-kommentarer og segment-direktiver op
            cleaned = re.sub(r'^(; ); ', r'\1', line)
            s2 = cleaned.strip()
            if s2.startswith('DSEG') or s2.startswith('CSEG') or s2.startswith('ORG '):
                continue
            if s2.startswith('; [port] SEGMENT'):
                continue
            result.append(cleaned)
    # Fjern ledende/efterfølgende blanke linjer
    while result and not result[0].strip():
        result.pop(0)
    while result and not result[-1].strip():
        result.pop()
    return result

for sec in SECTIONS:
    body = extract_section(sec['start'], sec['stop'])
    header = f"""\
;=============================================================================
; {sec['title']}
; Assembler: DR ASM86 v1.1 (CP/M-86)
;
; Daekning: {sec['cover']}
;
; CRC32 kilde-PROM: 3a777d56 (rc759-1-2.1.rom)
;=============================================================================

        CSEG    {sec['cseg']}
        ORG     {sec['org']}

"""
    footer = "\n\n        END\n"
    result = header + '\n'.join(body) + footer
    sec['out'].write_text(result, encoding='utf-8')
    print(f"Skrevet: {sec['out'].name}  ({len(result.splitlines())} linjer)")

print("Fardigt.")
