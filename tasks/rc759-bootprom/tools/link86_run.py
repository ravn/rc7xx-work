#!/usr/bin/env python3
"""Koer DR LINK86 under emu2 for at linke RC759 PROM-moduler.

LINK86 tager en komma-separeret liste af .H86 OMF-objektfiler og sammensætter
dem til ét samlet .H86 output. Modulerne er absolutte (DSEG/CSEG med faste
adresser), saa LINK86 resolver ingen symbols — den placerer dem blot ved
de angivne adresser.

LINK86-syntaks (DR CP/M-86 ASM86-kompatibel):
  LINK86 file1.H86, file2.H86 [, ...] TO output.H86 [NOMAP]

Brug:
  python3 tools/link86_run.py              # linker alle 6 moduler -> bootprom.h86
  python3 tools/link86_run.py --keep       # behold build-mappen bagefter
  python3 tools/link86_run.py --verify     # sammenlign output mod PROM
"""
from __future__ import annotations

import fcntl
import functools
import os
import pty
import re
import select
import shutil
import signal
import subprocess
import sys
import time
from pathlib import Path

HER    = Path(__file__).resolve().parent
ROT    = HER.parents[2]
EMU2   = ROT / "emu2-cpm86" / "emu2"
LINK86 = ROT / "scratch/tmp/test-clone/cpm86-assembler-plus-november-1983/LINK86.CMD"
BYG    = ROT / "scratch/tmp/bp-link86"

MODULER = [
    "display_init",
    "fontdata",
    "tables",
    "code",
    "reset_stub",
    "reset_vector",
]

PROM_FIL = HER.parent / "roms" / "RC759-ROM-v1-2.1_ROA956-ROA955.rom"


def cpm83(navn: str) -> str:
    p = Path(navn)
    stamme  = re.sub(r"[^0-9A-Za-z]", "", p.stem).upper()[:8] or "INPUT"
    endelse = re.sub(r"[^0-9A-Za-z]", "", p.suffix.lstrip(".")).upper()[:3] or "H86"
    return f"{stamme}.{endelse}".lower()


def _tty(sfd: int) -> None:
    os.setsid()
    fcntl.ioctl(sfd, termios.TIOCSCTTY, 0)


import termios


def koer(build: Path, kommando: str, timeout: float) -> tuple[str, int]:
    """Koer LINK86 under emu2 med kommandolinjen som eneste argument."""
    mfd, sfd = pty.openpty()
    miljo = dict(os.environ,
                 EMU2_DRIVE_D=str(build),
                 EMU2_DEFAULT_DRIVE="d",
                 EMU2_PROGNAME="d:\\" + LINK86.name,
                 TERM="dumb")
    # LINK86 kaldes med kommandoen som et enkelt argument (hele linknings-strengen)
    proc = subprocess.Popen(
        [str(EMU2), "-P", "255", str(build / LINK86.name), kommando],
        cwd=str(build), stdin=sfd, stdout=sfd, stderr=sfd,
        close_fds=True, preexec_fn=functools.partial(_tty, sfd),
        env=miljo)
    os.close(sfd)
    out = bytearray()
    t0  = time.time()
    toemt = False
    while True:
        laes, _, _ = select.select([mfd], [], [], 0.4)
        if laes:
            try:
                chunk = os.read(mfd, 65536)
            except OSError:
                chunk = b""
            if not chunk:
                toemt = True
            else:
                out += chunk
                # LINK86 kan spørge om overwrite — svar Y
                if chunk.rstrip(b"\r\n ").endswith(b"?"):
                    os.write(mfd, b"Y\r")
        if proc.poll() is not None and (toemt or not laes):
            break
        if time.time() - t0 > timeout:
            try:
                os.killpg(os.getpgid(proc.pid), signal.SIGKILL)
            except (ProcessLookupError, PermissionError):
                pass
            out += b"\n[TIMEOUT]\n"
            break
    try:
        os.close(mfd)
    except OSError:
        pass
    kode = proc.poll()
    return out.decode("latin-1", "replace").replace("\r\n", "\n"), (
        kode if kode is not None else -1)


def assembler_modul(navn: str, build: Path) -> Path | None:
    """Assembler et modul med asm86_run.py og returner stien til H86-filen."""
    import subprocess as sp
    src = HER.parent / f"{navn}.asm"
    if not src.exists():
        print(f"  MANGLER: {src}")
        return None
    content = src.read_text(encoding="utf-8")
    crlf = build / f"{navn}_crlf.a86"
    crlf.write_bytes(content.replace("\n", "\r\n").encode("latin-1", "replace"))
    # Assembler via asm86_run.py (bruger bp-a86 som build-mappe)
    result = sp.run(
        [sys.executable, str(HER / "asm86_run.py"),
         str(crlf), "--timeout", "420", "--keep"],
        capture_output=True, text=True,
        cwd=str(ROT)
    )
    bp_a86 = ROT / "scratch" / "tmp" / "bp-a86"
    h86s = sorted(bp_a86.glob("*.h86")) if bp_a86.exists() else []
    if not h86s:
        print(f"  {navn}: ingen H86 — {result.stdout[-200:]}")
        return None
    # Gem med 8.3-navn saa CP/M (emu2) kan finde den
    out_h86 = build / cpm83(f"{navn}.h86")
    shutil.copy(h86s[0], out_h86)
    errors = re.search(r"NUMBER OF ERRORS:\s*(\d+)", result.stdout)
    n = int(errors.group(1)) if errors else -1
    return out_h86 if n == 0 else None


def parse_h86(path: Path) -> dict[int, int]:
    POST_RE = re.compile(r":([0-9A-Fa-f]{2})([0-9A-Fa-f]{4})([0-9A-Fa-f]{2})([0-9A-Fa-f]*)")
    rad = path.read_text("latin-1")
    if ":00000001FF" in rad:
        rad = rad.split(":00000001FF")[0]
    rad = rad.replace("\r", "").replace("\n", "")
    bilde: dict[int, int] = {}
    for cnt_s, adr_s, typ_s, data in POST_RE.findall(rad):
        adresse = int(adr_s, 16)
        typ     = int(typ_s, 16)
        bytes_  = bytearray.fromhex(data)
        if bytes_: bytes_.pop()
        if typ in (0x81, 0x82):
            for i, b in enumerate(bytes_):
                bilde[adresse + i] = b
    return bilde


def main() -> int:
    argv = sys.argv[1:]
    behold  = "--keep"   in argv
    verify  = "--verify" in argv
    timeout = 120.0

    if not EMU2.exists():
        sys.exit(f"FEJL: mangler emu2: {EMU2}")
    if not LINK86.exists():
        sys.exit(f"FEJL: mangler link86: {LINK86}")

    if BYG.exists():
        shutil.rmtree(BYG)
    BYG.mkdir(parents=True)
    shutil.copy(LINK86, BYG / LINK86.name)

    # 1. Assembler alle moduler
    print("=== ASSEMBLER ===")
    h86_filer: list[Path] = []
    for navn in MODULER:
        h86 = assembler_modul(navn, BYG)
        if h86 is None:
            print(f"  FEJL: {navn} assemblerede ikke")
            return 1
        h86_filer.append(h86)
        print(f"  {navn}: OK ({h86.stat().st_size} B)")

    # 2. Byg LINK86-kommando
    # Syntaks: LINK86 d:file1.h86, d:file2.h86 TO d:output.h86 NOMAP
    h86_navne = ", ".join(f"d:{cpm83(h.name)}" for h in h86_filer)
    output_navn = "bootprom.h86"
    kommando = f"d:{h86_navne.replace('d:', '')}"
    # Korrekt LINK86-kommando: alle input-filer komma-separeret TO output
    input_del = ", ".join(f"d:{cpm83(h.name)}" for h in h86_filer)
    link_cmd  = f"{input_del} TO d:{output_navn} NOMAP"

    print(f"\n=== LINK86 ===")
    print(f"  kommando: {link_cmd[:80]}...")

    konsol, _exit = koer(BYG, link_cmd, timeout)
    print("  output:")
    for ln in [l for l in konsol.splitlines() if l.strip()][-20:]:
        print(f"    {ln}")

    output_h86 = BYG / output_navn
    if not output_h86.exists():
        # Prøv case-insensitivt
        matches = list(BYG.glob("*.h86"))
        output_h86 = next((m for m in matches if m.name.lower() == output_navn), None)

    if output_h86 is None or not output_h86.exists():
        print(f"\n  FEJL: {output_navn} ikke produceret")
        artefakter = sorted(BYG.iterdir())
        print("  Filer i build:", [p.name for p in artefakter])
        return 1

    print(f"\n  output: {output_h86.name} ({output_h86.stat().st_size} B)")

    # 3. Verificer mod PROM
    if verify or True:  # altid verificer
        if not PROM_FIL.exists():
            print(f"  ADVARSEL: PROM ikke fundet: {PROM_FIL}")
        else:
            prom   = PROM_FIL.read_bytes()
            bilde  = parse_h86(output_h86)
            diffs  = [(a, b, prom[a]) for a, b in bilde.items()
                      if a < len(prom) and b != prom[a]]
            covered = sum(1 for a in bilde if a < len(prom))
            print(f"\n=== VERIFIKATION ===")
            print(f"  Daekket: {covered}/{len(prom)} bytes")
            if not diffs and covered == len(prom):
                print("  BYTE-EKSAKT: output matcher PROM CRC32 3a777d56")
            else:
                print(f"  {len(diffs)} afvigelser")
                for a, got, want in diffs[:8]:
                    print(f"    {a:04X}h: output={got:02X} prom={want:02X}")

    if behold:
        print(f"\n  build-map beholdt: {BYG}")
    else:
        shutil.rmtree(BYG, ignore_errors=True)

    return 0


if __name__ == "__main__":
    sys.exit(main())
