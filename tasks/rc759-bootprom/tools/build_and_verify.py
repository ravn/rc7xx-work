#!/usr/bin/env python3
"""
build_and_verify.py -- assembler alle 6 RC759 PROM-moduler og verificer
byte-eksakt mod CRC-bekraeftet PROM.

Koes fra workspace-rod eller fra tasks/rc759-bootprom/:
  python3 tasks/rc759-bootprom/tools/build_and_verify.py
  python3 tools/build_and_verify.py           (fra tasks/rc759-bootprom/)

Moduler (linknings-raekkefoelge):
  display_init.asm  DSEG 0000h    158 B  ROM-signatur, i82730 blokke
  fontdata.asm      DSEG 009Eh   8388 B  50/60 Hz skærmfonte
  tables.asm        DSEG 2162h   5854 B  Tabeller, strenge, IVT-prototype
  code.asm          CSEG 3840h  18248 B  Primær kode (FB84:0000h-)
  reset_stub.asm    CSEG 7F80h    104 B  80186 reset-entry (FFF8:0008h)
  reset_vector.asm  CSEG 7FF0h     16 B  CPU-reset + 82730 SCP (FFFF:0000h)
"""
import re, shutil, sys, tempfile
from pathlib import Path

HERE  = Path(__file__).parent
ROOT  = HERE.parent
ROMS  = ROOT / 'roms'
PROM  = ROMS / 'RC759-ROM-v1-2.1_ROA956-ROA955.rom'

MODULES = [
    ('display_init', 0x0000, 0x009E),
    ('fontdata',     0x009E, 0x2162),
    ('tables',       0x2162, 0x3840),
    ('code',         0x3840, 0x7F88),
    ('reset_stub',   0x7F80, 0x7FF0),  # CSEG starter 7F80h, data fra 7F88h
    ('reset_vector', 0x7FF0, 0x8000),
]

POST_RE = re.compile(r":([0-9A-Fa-f]{2})([0-9A-Fa-f]{4})([0-9A-Fa-f]{2})([0-9A-Fa-f]*)")

def parse_h86(path):
    rad = Path(path).read_text('latin-1')
    if ':00000001FF' in rad:
        rad = rad.split(':00000001FF')[0]
    rad = rad.replace('\r','').replace('\n','')
    bilde = {}
    for cnt_s, adr_s, typ_s, data in POST_RE.findall(rad):
        adresse = int(adr_s, 16)
        typ     = int(typ_s, 16)
        bytes_  = bytearray.fromhex(data)
        if bytes_: bytes_.pop()
        if typ in (0x81, 0x82):
            for i, b in enumerate(bytes_):
                bilde[adresse + i] = b
    return bilde

def run_asm86(src_asm, tmpdir, timeout=420):
    """Konverter til CRLF og assembler med asm86_run.py; returner H86-sti."""
    import subprocess, os
    src_crlf = Path(tmpdir) / (src_asm.stem + '_crlf.a86')
    content = src_asm.read_text(encoding='utf-8')
    src_crlf.write_bytes(content.replace('\n', '\r\n').encode('latin-1', 'replace'))

    workspace = Path(HERE).parent.parent.parent
    result = subprocess.run(
        [sys.executable, str(HERE / 'asm86_run.py'),
         str(src_crlf), '--timeout', str(timeout), '--keep'],
        capture_output=True, text=True, cwd=str(workspace)
    )
    # asm86_run.py skriver altid til scratch/tmp/bp-a86/ (absolut sti)
    bp_a86 = workspace / 'scratch' / 'tmp' / 'bp-a86'
    h86s = sorted(bp_a86.glob('*.h86')) if bp_a86.exists() else []
    return result.returncode, result.stdout + result.stderr, h86s[0] if h86s else None

def main():
    if not PROM.exists():
        sys.exit(f"PROM ikke fundet: {PROM}")
    prom = PROM.read_bytes()
    print(f"PROM: {PROM.name}  ({len(prom)} bytes)")

    all_ok = True
    combined = {}

    with tempfile.TemporaryDirectory(prefix='rc759-build-') as tmpdir:
        for name, start, end in MODULES:
            src = ROOT / f'{name}.asm'
            if not src.exists():
                print(f"  {name}: MANGLER {src}")
                all_ok = False
                continue

            rc, out, h86 = run_asm86(src, tmpdir)
            errors = re.search(r'NUMBER OF ERRORS:\s+(\d+)', out)
            n_errors = int(errors.group(1)) if errors else -1

            if n_errors != 0 or h86 is None:
                print(f"  {name}: FEJL ({n_errors} ASM86-fejl)")
                all_ok = False
                continue

            bilde = parse_h86(h86)

            # Verificer mod PROM (brug de bytes der faktisk er i PROM-intervallets adresser)
            prom_start = max(start, min(bilde.keys()) if bilde else start)
            prom_end   = end
            seg_len    = prom_end - prom_start
            diffs = [(i, prom[prom_start+i], bilde.get(prom_start+i, 0xFF))
                     for i in range(seg_len)
                     if prom[prom_start+i] != bilde.get(prom_start+i)]

            status = "OK" if not diffs else f"{len(diffs)} FORSKELLE"
            print(f"  {name:20s}  DSEG/CSEG {start:04X}h  {len(bilde):5d} B  [{status}]")
            if diffs:
                for off, p, a in diffs[:4]:
                    print(f"    +{off:04X} ({prom_start+off:04X}h): PROM={p:02X} ASM={a:02X}")
                all_ok = False
            else:
                combined.update(bilde)

    # Samlet daekning
    total_covered = len(combined)
    prom_diffs = sum(1 for a, b in combined.items() if a < 0x8000 and b != prom[a])
    print(f"\nSamlet dækning: {total_covered}/{len(prom)} bytes")
    if prom_diffs == 0 and total_covered == len(prom):
        print("ALLE 32768 BYTES BYTE-EKSAKTE mod PROM CRC32 3a777d56")
    elif all_ok:
        print(f"Bemærk: {len(prom) - total_covered} bytes ikke dækket af modulerne")
    return 0 if all_ok else 1

if __name__ == '__main__':
    sys.exit(main())
