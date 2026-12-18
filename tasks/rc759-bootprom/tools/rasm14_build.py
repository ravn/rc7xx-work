#!/usr/bin/env python3
"""Byg alle 6 RC759 v2.1-PROM-moduler med RASM-86 v1.4a (PC-DOS) under emu2
med $186-kontakten, parsk LST-filerne, og samanlign byte for byte med PROM.

Konvertering fra ASM86 v1.1-dialekt:
  - CSEG/DSEG med adresseargument -> bar CSEG/DSEG (RASM-86 fortolker
    foerste argument som <align type>; ORG beholder adressen)
  - LF -> CRLF (RASM-86 kraver CR som linje-terminator)

Linjekommentarer `[Fxxxx: bb bb]` i kilden bruger basen 0xF0000 +
ROM-forskydning (verificeret 6/6 mod PROM).

Byte-eksakt pipeline (32768/32768, alle moduler err=0, 2026-12-18):
  1. gen_rasm14_patched_code.py -> patched code.asm (25 PUSHA/POPA-mnemoniker
     via $186 + 5 CS:-quirk-liner som eksplicitte DB; RASM-86 kan ikke gengive
     ASM86 v1.1's CS:-quirk fra nogen syntaks).
  2. Sæt RASM14_SRC til mappen med den patched kopi (andre moduler læses fra
     ROOT); kør herefter this script.
Brug:  python3 tools/rasm14_build.py [module_navne...]
"""
import re, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from run14 import koer, RASM, BUILD
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]   # tools -> rc759-bootprom
# RASM14_SRC peger på en mappe med patched kopier af modularne; moduler der
# ikke findes der, laeses fra ROOT (brauges af PUSHA/POPA + CS:-quirk-eksperimentet).
SRC = Path(os.environ['RASM14_SRC']) if os.environ.get('RASM14_SRC') else ROOT
PROM = ROOT / 'roms' / 'RC759-ROM-v1-2.1_ROA956-ROA955.rom'
COMMENT_BASE = 0xF0000

MODULES = [
    ('display_init', 'DINIT',  0x0000, 0x009E),
    ('fontdata',     'FONT',   0x009E, 0x2162),
    ('tables',       'TABLES', 0x2162, 0x3840),
    ('code',         'CODE',   0x3840, 0x7F88),
    # reset_stub har ORG 07F88h -- 0x7F80-0x7F87 ejes af code (dens hale).
    ('reset_stub',   'RSTUB',  0x7F88, 0x7FF0),
    ('reset_vector', 'RVEC',   0x7FF0, 0x8000),
]

SEG_RE = re.compile(r'((?:CSEG|DSEG|ESEG|SSEG)\s+)[0-9A-Fa-f]{4,5}h\b')
LST_RE = re.compile(r'^ ([0-9A-F]{4}) ([0-9A-F]+)\s')
# LST-hexfeltet viser max 6 byte pr. linje; resten falder på continuation-linjer
# (præcis 6 melomrum + hex, ingen adresse) -- verificeret paa PSYN2/CODE 0x458F.
LST_CONT_RE = re.compile(r'^      ([0-9A-F]+)\s*$')
CMT_RE = re.compile(r'\[([Ff]?[0-9A-F]{4,5}):\s*([0-9A-F ]+)\]')

def _lines(text):
    # splitlines() splitter ogsaa på \x85, \v, \f, \x1c-.  Kilderne laeses som
    # latin-1; UTF-8-danske tegn (f.eks. AA = 0xC3 0x85) indeholder saa en 0x85-
    # byte, som ellers giver fantomlinjer uden ledende ';' (fontdata: 5 fake
    # ERRORs).  Split kun paa aegte CR/LF; latin-1 read/write round-tripper bytes.
    text = text.replace('\r\n', '\n').replace('\r', '\n')
    parts = text.split('\n')
    if parts and parts[-1] == '':
        parts.pop()
    return parts

def transform(text):
    return '\r\n'.join(SEG_RE.sub(r'\1', l) for l in _lines(text)) + '\r\n'

def parse_lst(path):
    img = {}
    addr = None
    n = 0  # bytes sofar placed at addr (main line + continuations)
    for line in path.read_text('latin-1').splitlines():
        m = LST_RE.match(line)
        if m:
            addr = int(m.group(1), 16)
            n = 0
            hexstr = m.group(2)
        else:
            c = LST_CONT_RE.match(line)
            if not (c and addr is not None):
                continue
            hexstr = c.group(1)
        for b in bytes.fromhex(hexstr):
            img[addr + n] = b
            n += 1
    return img

def check_comments(text, img, mod_start):
    """Sammenlign linjekommentarers forventede bytes med LST-billedet.

    To konventioner i kilderne:
      [Fxxxx:]  -> 0xF0000 + ROM-forskydning (code.asm, reset_stub, ...)
      [xxxx:]   -> module-relative (kun reset_vector.asm, 4 stk)
    """
    ok = bad = 0
    bads = []
    for lineno, line in enumerate(_lines(text), 1):
        for m in CMT_RE.finditer(line):
            tok = m.group(1)
            addr = int(tok, 16)
            want = bytes.fromhex(m.group(2).replace(' ', ''))
            off = (addr - COMMENT_BASE) if tok[0] in 'Ff' else (addr + mod_start)
            got = bytes(img.get(off + i, 0xFF) for i in range(len(want)))
            if got == want:
                ok += 1
            else:
                bad += 1
                if len(bads) < 10:
                    bads.append((lineno, hex(addr), want.hex(), got.hex()))
    return ok, bad, bads

def main():
    prom = PROM.read_bytes()
    only = sys.argv[1:] or None
    grand = {}
    for name, short, start, end in MODULES:
        if only and name not in only:
            continue
        src = SRC / f'{name}.asm'
        if not src.exists():
            src = ROOT / f'{name}.asm'
        text = src.read_text('latin-1')
        (BUILD / f'{short}.A86').write_bytes(transform(text).encode('latin-1'))
        for f in BUILD.glob(f'{short.lower()}.*'):
            if f.suffix.lower() in ('.obj', '.lst', '.sym', '.console'):
                f.unlink()
        stdout, rc = koer(RASM.name, [short, '$186'], [''] * 4, timeout=600)
        (BUILD / f'{short.lower()}.console').write_text(stdout)
        m = re.search(r'Number of errors:\s+(\d+)', stdout)
        n_err = int(m.group(1)) if m else -1
        lst = BUILD / f'{short.lower()}.lst'
        img = parse_lst(lst) if lst.exists() else {}
        errs = re.findall(r'\*\* ERROR NO:\s+(\d+)[^\n]*', stdout)
        # Sammenlign mod PROM-intervallet
        diffs, missing = [], []
        for a in range(start, end):
            if a in img:
                if img[a] != prom[a]:
                    diffs.append((a, prom[a], img[a]))
            else:
                missing.append(a)
        cok, cbad, bads = check_comments(text, img, start)
        grand.update(img)
        status = 'OK' if not diffs and not missing and n_err == 0 else 'FEJL'
        print(f'{name:14s} {short:6s} [{start:04X},{end:04X}) err={n_err} '
              f'lst={len(img)}B diffs={len(diffs)} mangler={len(missing)} '
              f'kommentar={cok}/{cok+cbad} {status}')
        if errs:
            from collections import Counter
            print('   error-typer:', dict(Counter(errs)))
        for a, p, g in diffs[:6]:
            print(f'   +{a:04X}: PROM={p:02X} RASM={g:02X}')
        if missing:
            print(f'   ikke i LST: {missing[:8]}{"..." if len(missing)>8 else ""}')
        for lineno, addr, want, got in bads:
            print(f'   line {lineno} @{addr}: ventet {want} fik {got}')
    # Samlet dækning
    if not only:
        cov = len(grand)
        alldiff = sum(1 for a, b in grand.items() if a < 0x8000 and b != prom[a])
        print(f'\nSamlet: {cov}/32768 bytes dækket, {alldiff} differenser mod PROM')

if __name__ == '__main__':
    main()