#!/usr/bin/env python3
"""Byg RC750 v4.3/v6.0 uasm-kilder med uasm og verificer byte-eksakt mod PROM.

Oracle-logik (spejler build_and_verify.py for v2.1): uasm er en UAFHAENGIG
8086/80186-koderimplementering -- separat baade ASM86 (oprindelses-oraklet)
og den libdis86-baserede disassembler. Matcher uasm-output paa PROM'en byte
for byte, proves den porterede kilde genskaber afbildningen -- og
kryds-validerer en fjerde implementation mod det fysiske artefakt.

Forudsaetninger:
  * uasm koeres med -1 (80186): kilderne bruger PUSHA/POPA/LOCK.
  * -bin producerer flad binær fra laveste til hoejste udlagte offset;
    tomme huller fyldes med 00. Kilderne dækker 0000h-7FFFh kontinuert,
    sa output stoerrelse skal vaere 32768 byte.

Anvendelse:
    python3 build_and_verify_rc750.py          # verificeer baade v4.3 og v6.0
    python3 build_and_verify_rc750.py v60      # kun v6.0
    python3 build_and_verify_rc750.py v43 v60  # kun de naevnte
"""
import subprocess
import sys
import zlib
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]  # /Users/ravn/z80
UASM = ROOT / "tasks/rc75x-ccpm/tools/uasm/ClangUnixR/uasm"
WLINK = ROOT / "open-watcom-v2/rel/armo64/wlink"
BUILD = HERE / "build"
EXPECTED_SIZE = 32768

# tag -> (uasm-kilde, PROM-sti, forventet CRC32)
VERSIONS = {
    "v43": ("rc750v43.a86",
            HERE.parent / "roms/RC750_V4.3-linear_ROD398-ROD399.rom",
            0x731D2F46),
    "v60": ("rc750v60.a86",
            HERE.parent / "roms/RC750_ROM_v6.0-ROE114-ROE115.rom",
            0x32D220C0),
}


def verify(tag: str, patch_checksum: bool = False) -> bool:
    src_name, prom, expected_crc = VERSIONS[tag]
    src = HERE / src_name
    if not src.exists():
        print(f"[{tag}] VERDICT: kilde ikke fundet: {src} "
              "(kanonisk kilde -- genskab fra git)")
        return False
    if not prom.exists():
        print(f"[{tag}] VERDICT: PROM ikke fundet: {prom}")
        return False
    BUILD.mkdir(exist_ok=True)
    stem = Path(src_name).stem
    obj = BUILD / f"{stem}.obj"
    lnk = BUILD / f"{stem}.lnk"
    map_file = BUILD / f"{stem}.map"
    out = BUILD / f"{stem}.bin"
    for f in (obj, lnk, map_file, out):
        f.unlink(missing_ok=True)
    cmd = [str(UASM), "-q", "-1", "-omf", f"-Fo{obj}", src_name]
    r = subprocess.run(cmd, cwd=HERE, capture_output=True, text=True)
    if r.stdout.strip():
        print(r.stdout, end="")
    if r.stderr.strip():
        print(r.stderr, end="", file=sys.stderr)
    if r.returncode != 0:
        print(f"[{tag}] VERDICT: UASM FEJLEDE (se fejl ovenfor)")
        return False
    lnk.write_text(
        f"output raw offset=0xf8000\n"
        f"option quiet\n"
        f"option fillchar=0xff\n"
        f"option map={map_file}\n"
        f"disable 1014, 1023\n"
        f"order\n"
        f"  clname DATA segaddr=0xf800\n"
        f"  clname CODE\n"
        f"  clname RESET segaddr=0xfff8\n"
        f"  clname VEC segaddr=0xffff\n"
        f"file {obj}\n"
        f"name {out}\n",
        encoding="utf-8",
    )
    rw = subprocess.run([str(WLINK), f"@{lnk}"], cwd=HERE, capture_output=True, text=True)
    if rw.stdout.strip():
        print(rw.stdout, end="")
    if rw.stderr.strip():
        print(rw.stderr, end="", file=sys.stderr)
    if rw.returncode != 0:
        print(f"[{tag}] VERDICT: WLINK FEJLEDE (se fejl ovenfor)")
        return False
    if not out.exists():
        print(f"[{tag}] VERDICT: outputfil ikke fundet")
        return False
    got = out.read_bytes()
    if patch_checksum and len(got) >= 2:
        c_even = (-sum(got[2::2])) & 0xFF
        c_odd = (-sum(got[3::2])) & 0xFF
        buf = bytearray(got)
        buf[0], buf[1] = c_even, c_odd
        got = bytes(buf)
        out.write_bytes(got)
        print(f"[{tag}] Patched EPROM checksum @0000h: even=0x{c_even:02X}, odd=0x{c_odd:02X}")
    even_sum = sum(got[0::2]) & 0xFF
    odd_sum = sum(got[1::2]) & 0xFF
    want = prom.read_bytes()
    crc_got = zlib.crc32(got) & 0xFFFFFFFF
    crc_want = zlib.crc32(want) & 0xFFFFFFFF
    print(f"[{tag}] PROM  : {len(want):6d} bytes  CRC32 {crc_want:08x}  "
          f"(forventet {expected_crc:08x})")
    print(f"[{tag}] uasm  : {len(got):6d} bytes  CRC32 {crc_got:08x}  "
          f"EPROM sum even={even_sum:02x}h odd={odd_sum:02x}h")
    if crc_want != expected_crc:
        print(f"[{tag}] ADVARSEL: PROM-CRC afviger fra forventet "
              f"{expected_crc:08x} -- forkert PROM-fil?")
    if len(got) != EXPECTED_SIZE or len(want) != EXPECTED_SIZE:
        print(f"[{tag}] VERDICT: STORRELSEVIGELSE -- forventede "
              f"{EXPECTED_SIZE} byte")
        return False
    if got == want:
        print(f"[{tag}] VERDICT: BYTE-EKSAK MATCH -- alle {EXPECTED_SIZE} "
              f"byte identisk med PROM")
        return True
    n = min(len(got), len(want))
    diffs = [i for i in range(n) if got[i] != want[i]]
    print(f"[{tag}] VERDICT: MISMATCH -- {len(diffs)} byte af viger"
          + (f" ({abs(len(got) - len(want))} bytes stoerrelseforskel)"
             if len(got) != len(want) else ""))
    for i in diffs[:24]:
        lo = max(0, i - 4)
        ctx_g = " ".join(f"{b:02X}" for b in got[lo:i + 5])
        ctx_w = " ".join(f"{b:02X}" for b in want[lo:i + 5])
        print(f"  @{i:05X}: got  [{ctx_g}]")
        print(f"          want [{ctx_w}]")
    return False


def main() -> int:
    args = sys.argv[1:]
    patch_checksum = "--patch-checksum" in args
    tags = [a for a in args if a != "--patch-checksum"]
    if not tags:
        tags = list(VERSIONS.keys())
    for tag in tags:
        if tag not in VERSIONS:
            print(f"Ukendt version: {tag} (forventet v43 eller v60)")
            return 2
    ok = True
    for tag in tags:
        ok = verify(tag, patch_checksum=patch_checksum) and ok
        print()
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())