#!/usr/bin/env python3
"""Byg bootrom_uasm.asm med uasm og verificer byte-eksakt mod v2.1-PROM.

Oracle-logik (spejler asm86_h86_verify.py): uasm er en UAFHAENGIG
8086/80186-koderimplementering -- separat baade ASM86 (oprindelses-oraklet)
og den libdis86-baserede disassembler. Matcher uasm-output paa PROM'en
byte for byte, proves den portede kilde genskaber afbildningen -- og
kryds-validerer tre implementeringer mod det fysiske artefakt.

Forudsaetninger:
  * uasm koeres med -1 (80186): code.asm bruger PUSHA/POPA/LOCK.
  * -bin producerer flad binær fra laveste til hoejste udlagte offset;
    tomme huller fyldes med 00. Modulerne dækker 0000h-7FFFh kontinuert,
    sa output stoerrelse skal vaere 32768 byte.
"""
import subprocess
import sys
import zlib
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]  # /Users/ravn/z80
UASM = ROOT / "tasks/rc75x-ccpm/tools/uasm/ClangUnixR/uasm"
PROM = HERE.parent / "roms/RC759-ROM-v1-2.1_ROA956-ROA955.rom"
BUILD = HERE / "build"
SRC = HERE / "bootrom_uasm.asm"
EXPECTED_SIZE = 32768


def main() -> int:
    BUILD.mkdir(exist_ok=True)
    out = BUILD / "bootrom_uasm.bin"
    out.unlink(missing_ok=True)
    # iCloud-provveren kan goere en nyligt (gen)oprettet fil midlertidigt
    # usynlig for aabning (observeret eviction-haendelse 2026-12-17);
    # kort retry som forsikringen mod det. NOTE: den her build'en gaar
    # ikke vaerre ENOENT skyldes provveren, men et filnavn-mismatch
    # (bootrom vs bootprom) -- rettet 2026-12-17, se README.
    import time
    for _ in range(5):
        if SRC.exists():
            break
        time.sleep(1.0)
    else:
        print(f"VERDICT: master-fil ikke fundet: {SRC} "
              "(kanonisk kilde -- genskab fra git)")
        return 1
    cmd = [str(UASM), "-q", "-1", "-bin", f"-Fo{out}", str(SRC.name)]
    r = subprocess.run(cmd, cwd=HERE, capture_output=True, text=True)
    if r.stdout.strip():
        print(r.stdout, end="")
    if r.stderr.strip():
        print(r.stderr, end="", file=sys.stderr)
    if r.returncode != 0:
        print("VERDICT: UASM FEJLEDE (se fejl ovenfor)")
        return 1
    if not out.exists():
        # -Fo styrer possibly kun OMF-navnet; -bin kan have skrevet default-navn
        alt = HERE / (SRC.stem + ".bin")
        if alt.exists():
            alt.replace(out)
        else:
            print("VERDICT: outputfil ikke fundet")
            return 1
    got = out.read_bytes()
    want = PROM.read_bytes()
    crc_got = zlib.crc32(got) & 0xFFFFFFFF
    crc_want = zlib.crc32(want) & 0xFFFFFFFF
    print(f"PROM  : {len(want):6d} bytes  CRC32 {crc_want:08x}  "
          f"(forventet 3a777d56)")
    print(f"uasm  : {len(got):6d} bytes  CRC32 {crc_got:08x}")
    if len(got) != EXPECTED_SIZE or len(want) != EXPECTED_SIZE:
        print(f"VERDICT: STORRELSEVIGELSE -- forventede {EXPECTED_SIZE} byte")
    if got == want:
        print("VERDICT: BYTE-EKSAK MATCH -- alle 32768 byte identisk med PROM")
        return 0
    n = min(len(got), len(want))
    diffs = [i for i in range(n) if got[i] != want[i]]
    print(f"VERDICT: MISMATCH -- {len(diffs)} byte af viger"
          + (f" ({abs(len(got) - len(want))} bytes stoerrelseforskel)"
             if len(got) != len(want) else ""))
    for i in diffs[:24]:
        lo = max(0, i - 4)
        ctx_g = " ".join(f"{b:02X}" for b in got[lo:i + 5])
        ctx_w = " ".join(f"{b:02X}" for b in want[lo:i + 5])
        print(f"  @{i:05X}: got [{ctx_g}]")
        print(f"          want [{ctx_w}]")
    return 1


if __name__ == "__main__":
    sys.exit(main())