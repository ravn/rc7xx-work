#!/usr/bin/env python3
"""Koer DR ASM86 (CP/M 8086 ASSEMBLER VER 1.1) under emu2 paa en PROM-dekodning.

Hvorfor netop ASM86 under emu2: dekodningen er ABSOLUT (PROM-billede med faste
segment-adresser), ikke relokerbar. RASM-86/LINK-86 producerer .CMD-relokations-
formater og er det forkerte vaerktoj her; ASM86 er DR's absolutte assembler og
kan godkende en PROM-kilde. emu2 er den eneste maade at koere .CMD-transienter.

emu2 kraever en TTY paa stdin (se tasks/memory/reference_emu2_workspace_location)
og hænger ellers uden output, derfor PTY-drift med svar pa de prompts ASM86
maatte stille.

Brug:
    python3 tools/asm86_run.py rc759_bootloader_v2.1.asm
    python3 tools/asm86_run.py fil.a86 --timeout 240 --sparg "|" --keep
"""
from __future__ import annotations

import fcntl
import functools
import os
import pty
import re
import termios
import select
import shutil
import signal
import subprocess
import sys
import time
from collections import Counter
from pathlib import Path

HER = Path(__file__).resolve().parent
ROT = HER.parents[2]                       # tools -> rc759-bootprom -> tasks -> rod
EMU2 = ROT / "emu2-cpm86" / "emu2"
ASM86 = ROT / "tasks/rc75x-ccpm/dri/tools/asm86.cmd"
BYG = ROT / "scratch/tmp/bp-a86"
KOLONNE_GRANSE = 80                        # ASM86 klipper over 80 kolonner

# ISO-646-DK: boegstaver uden US-ASCII-modstykker (se ASSEMBLER_COMPATIBILITY.md)
DK = {"\u00e6": "{", "\u00f8": "|", "\u00e5": "}",
      "\u00c6": "[", "\u00d8": "\\", "\u00c5": "]"}

RE_ANTAL = re.compile(r"NUMBER OF ERRORS\s*[:=]\s*(\d+)", re.I)


def cpm83(navn: str) -> str:
    """CP/M 8.3-navn: ASM86 ser kun 8+3 tegn og ellers bliver 'rc759_bootloader_v2.1.asm'
    til RC759_BO.1 - som saa ikke findes. Navnet sanitiseres og returneres lille."""
    p = Path(navn)
    stamme = re.sub(r"[^0-9A-Za-z]", "", p.stem).upper()[:8] or "KILDE"
    endelse = re.sub(r"[^0-9A-Za-z]", "", p.suffix.lstrip(".")).upper()[:3] or "ASM"
    return f"{stamme}.{endelse}".lower()


RE_DATA = re.compile(r"^(\s*)([A-Za-z_?@][A-Za-z0-9_?@.]*:?)?\s+(DB|DW|DD)\s+(.*?)\s*$",
                     re.I)
STRENG_GRANSE = 40                         # Sikrer at streng + '    label DB ' holdes under 80 kol.


def udenfor_streng(tekst: str, skilletegn: str) -> list[str]:
    """Del `tekst` ved `skilletegn`, men kun der hvor tegnet IKKE staar i en streng.

    Bruges baade til at skille en afsluttende '-kommentar fra en datalinje og til
    at dele en comma-liste. Anfoerelsestegn i en streng escapes med to ('').
    """
    dele, buf, i, i_streng, dybde = [], "", 0, False, 0
    while i < len(tekst):
        t = tekst[i]
        if i_streng:
            buf += t
            if t == "'":
                if i + 1 < len(tekst) and tekst[i + 1] == "'":
                    buf += tekst[i + 1]
                    i += 2
                    continue
                i_streng = False
            i += 1
            continue
        if t == "'":
            i_streng = True
        elif t in "([":
            dybde += 1
        elif t in ")]":
            dybde -= 1
        if t == skilletegn and dybde == 0 and not i_streng:
            dele.append(buf)
            buf = ""
            i += 1
            continue
        buf += t
        i += 1
    dele.append(buf)
    return dele


def lang_streng(item: str) -> list[str] | None:
    """Del en ungt quoted streng-literal i bider af max STRENG_GRANSE tegn.

    ASM86 klipper linjer ved 80 kolonner uden advarsel; en enkelt DB 'lang tekst'
    mister derefter byte STILLE. Stykker her gir flere DB-linjer med samme byte-
    indhold. Returnerer None hvis item ikke er en ren streng-literal.
    """
    m = re.match(r"^'((?:''|[^'])*)'(\s*,\s*)?$", item.strip())
    if not m:
        return None
    indhold = m.group(1).replace("''", "'")          # ungaendet indhold
    if len(indhold) <= STRENG_GRANSE:
        return None
    bidder = [indhold[i:i + STRENG_GRANSE] for i in range(0, len(indhold), STRENG_GRANSE)]
    return ["'" + b.replace("'", "''") + "'" for b in bidder]


def del_data_linje(indent: str, etiket: str, op: str, rest: str) -> list[str]:
    """En DB/DW/DD-linje over 80 kolonner -> flere linjer med SAMME byte-indhold.

    ASM86 klipper ved 80 kolonner UDEN advarsel, saa en lang datalinje mister byte
    stille og roligt. Eksempel fra dekodningen (DB 0C3h,0FFh,... ; [01DAh]): foerste
    output-linje faar etiket + kommentar, resten forsaetter med indryk, og INGEN
    byte tabes. Der flyttes hele items; strenge deles kun hvor det er trygt.
    """
    dele = udenfor_streng(rest, ";")
    data = dele[0]
    kommentar = (";" + ";".join(dele[1:])) if len(dele) > 1 else ""
    emner: list[str] = []
    for e in udenfor_streng(data, ","):
        e = e.strip()
        if e:
            bidder = lang_streng(e)
            emner.extend(bidder if bidder else [e])
    led_foerste = f"{indent}{etiket} {op} " if etiket else f"{indent}{op} "
    # Fortsaettelseslinjer SKAL gentage mnemonikken: ASM86/MASM-1.0 har ingen '&'-
    # fortsaettelse, saa en indrykket linje uden DB/DW/DD er enfejl, ikke en fortsaettelse.
    led_ved = f"{indent}{' ' * (len(etiket) + 1)}{op} "
    linjer: list[str] = []
    foerste = True
    while emner:
        led = led_foerste if foerste else led_ved
        valgte: list[str] = []
        while emner and len(led + ", ".join(valgte + [emner[0]])) <= KOLONNE_GRANSE:
            valgte.append(emner.pop(0))
        if not valgte:                      # eet item alene for langt -> behold det
            valgte.append(emner.pop(0))
        linje = led + ", ".join(valgte)
        if foerste and kommentar and len(linje) + 1 + len(kommentar) <= KOLONNE_GRANSE:
            linje += " " + kommentar
        linjer.append(linje.rstrip())
        foerste = False
    return linjer or [(led_foerste + data).rstrip()]



# ASM86 skriver fejlmaroerket saaladt (indhold af .LST, verificeret paa hello.a86):
#   ** ERROR NO:  7   OPERAND(S) MISMATCH INSTRUCTION
#   ** ERROR NO: 20 **  NEAR: "HELLO"   ILLEGAL EXPRESSION ELEMENT
# Klassen er sidst paa linjen; foran kan der staaje et '**  NEAR: "..."'-uddrag,
# som indeholder tegn, der ellers er tilladte i klassen -> klassen tages som den
# SIDSTE sammenhaengende fortaestning af store bogstaver.
RE_KLASSE = re.compile(r"\*\*\s*ERROR\s+NO:\s*(\d+).*?([A-Z][A-Z ()/,.'-]*)\s*$")
EOF_TEGN = "\x1a"                          # CP/M's fil-slut; efterfoelgende bytes er grov


def forbered(kilde: Path, ud: Path) -> list[str]:
    """Skriv kilden som CP/M-tekst: CRLF, ASCII, 8.3-navne i inklusioner, klip-sikret.

    CRLF'er FOERST og vigtigst: CP/M-forstaar ikke bare LF, saa en LF-fil opfattes som
    EN ENESTE LANG LINJE (bekraeftet af bruger 2026-11-30 og af ASSEMBLER_COMPATIBILITY.md
    §A: 'ERROR NO: 10' efter alle labels). Derefter: DK-tegn -> ISO-646-DK, inklusioner
    omskrevet til 8.3-navne, og DB/DW/DD-linjer over 80 kolonner delt sä de ikke klippes.
    """
    advarsler: list[str] = []
    txt = kilde.read_bytes().decode("latin-1")
    for fast, iso in DK.items():
        if fast in txt:
            advarsler.append(f"DK-tegn {fast!r} -> {iso!r} (ISO-646-DK)")
            txt = txt.replace(fast, iso)
    linjer = txt.replace("\r\n", "\n").replace("\r", "\n").split("\n")
    if linjer and linjer[-1] == "":
        linjer.pop()

    ud_linjer: list[str] = []
    lange, delte = 0, 0
    for s in linjer:
        if len(s) > KOLONNE_GRANSE:
            lange += 1
            m = RE_DATA.match(s)
            if m:
                ud_linjer.extend(del_data_linje(m.group(1), m.group(2) or "",
                                                m.group(3).upper(), m.group(4)))
                delte += 1
                continue
        m_inc = re.match(r"^(\s*%(?:include|incbin)|\s*INCLUDE(?:\s+DUP)?\s+)["
                         r'"]?([^"\'\s;]+)["\']?(.*)$', s, re.I)
        if m_inc:                                   # CP/M kender kun 8+3 tegn
            ud_linjer.append(f"{m_inc.group(1).strip()} {cpm83(m_inc.group(2))}"
                             f"{m_inc.group(3)}")
            continue
        ud_linjer.append(s)
    if lange:
        advarsler.append(f"{lange} linjer over {KOLONNE_GRANSE} kolonner; "
                         f"{delte} datalinjer delt sä byte ikke klaepes")
    ud.write_bytes(("\r\n".join(ud_linjer) + "\r\n").encode("latin-1"))
    return advarsler


def _tty(sfd: int) -> None:
    """Goer PTY-slaven til barnets KONTROLLERENDE terminal.

    Uden TIOCSCTTY faar vi 'error in init_keyboard[649] at open TTY': ASM86 aabner
    /dev/tty selv (ikke kun arvede stdin/stdout), og uden en styrende terminal
    fejler aabningen, assemblerens konsol-I/O doed, og den efterlader TOMME .LST/.H86
    - som ser ud som et vellykket loeb. therefore dette er kernepunkttet, ikke en
    detalje. Selve kjoeringen maales bagefter paa artefaktstoerrelser.
    """
    os.setsid()
    fcntl.ioctl(sfd, termios.TIOCSCTTY, 0)


def koer(build: Path, prog: str, sporg: list[str], timeout: float) -> tuple[str, int]:
    """Koer emu2 i en PTY og besvar ASM86's prompts. Returnerer (konsol, exit).

    Programmet angives som VAERDSSTI (emu2 aabner den paa vaerdsdisken); kilden
    angives med d:-drev, som EMU2_DRIVE_D peger paa, og EMU2_DEFAULT_DRIVE=d faar
    ASM86 til at lede der - ellers leder den after C: og melder 'NO FILE'.
    Prompt-detektion: seneste laeste tegn er '?'. Der skrives eet svar ad gangen,
    saa et svar ikke forsvinder ind i en ikke-laest buffer.
    """
    mfd, sfd = pty.openpty()
    miljo = dict(os.environ,
                 EMU2_DRIVE_D=str(build),
                 EMU2_DEFAULT_DRIVE="d",
                 EMU2_PROGNAME="d:\\" + ASM86.name,
                 TERM="dumb")
    proc = subprocess.Popen([str(EMU2), "-P", "255", str(build / ASM86.name),
                             "d:" + prog],
                            cwd=str(build), stdin=sfd, stdout=sfd, stderr=sfd,
                            close_fds=True, preexec_fn=functools.partial(_tty, sfd),
                            env=miljo)
    os.close(sfd)
    out = bytearray()
    svar = list(sporg)
    t0 = time.time()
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
                if chunk.rstrip(b"\r\n ").endswith(b"?") and svar:
                    os.write(mfd, (svar.pop(0) + "\r").encode())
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


def main() -> int:
    argv = sys.argv[1:]
    if not argv:
        print(__doc__)
        return 2
    kilde = Path(argv[0])
    if not kilde.is_file():
        #Relative kald kan komme fra bade workspacerod og fra bootprom-mappen
        alt = (Path.cwd() / kilde, HER.parent / kilde)
        kilde = next((p.resolve() for p in alt if p.is_file()), alt[0].resolve())
    timeout, sporg, behold = 300.0, ["", ""], False
    i = 1
    while i < len(argv):
        if argv[i] == "--timeout":
            timeout = float(argv[i + 1]); i += 2
        elif argv[i] == "--sparg":
            sporg = argv[i + 1].split("|") if argv[i + 1] else []; i += 2
        elif argv[i] == "--keep":
            behold = True; i += 1
        else:
            i += 1

    if not EMU2.exists() or not ASM86.exists():
        print(f"FEJL: mangler {EMU2} eller {ASM86}")
        return 2
    if BYG.exists():
        shutil.rmtree(BYG)
    BYG.mkdir(parents=True)
    shutil.copy(ASM86, BYG / ASM86.name)
    prog = cpm83(kilde.name)
    advarsler = forbered(kilde, BYG / prog)
    # Hjaelpefiler (.inc og .asm) ved siden af kilden kopieres til D:-drevet
    # med CRLF og 8.3-navne saa ASM86 kan finde dem via INCLUDE.
    for sidefiltype in ("*.inc", "*.asm"):
        for sidefil in sorted(kilde.parent.glob(sidefiltype)):
            if sidefil == kilde:
                continue  # spring kildefilen selv over
            forbered(sidefil, BYG / cpm83(sidefil.name))

    konsol, _exit = koer(BYG, prog, sporg, timeout)

    print("=== ASM86 under emu2 ===")
    for a in advarsler:
        print(f"  advarsel: {a}")
    for ln in [l for l in konsol.splitlines() if l.strip()][-40:]:
        print("  |", ln)

    lst = next(iter(sorted(BYG.glob("*.lst"))), None)
    optalt, listing_fejl, naiv = None, 0, 0
    klasser: Counter[str] = Counter()
    koder: Counter[str] = Counter()
    if lst:
        tekst = lst.read_text("latin-1", "replace")
        tekst = tekst.split(EOF_TEGN, 1)[0]     # grov efter CP/M's fil-slut tælles ikke med
        m = RE_ANTAL.search(tekst)
        optalt = int(m.group(1)) if m else None
        for ln in tekst.splitlines():
            # Naiv taelling (hvad 'grep -c ERROR' giver) talt med vilje: den
            # over-optaeller, fordi listingens EKHO af kildefilen indeholder
            # ordet 'error' i PROM'ens POST-tekster ("RAM memory error"). Skiller
            # de to tal, er det ekholinjerne - ikke assembleren - der fylder.
            if "error" in ln.lower():
                naiv += 1
            if "NUMBER OF ERRORS" in ln.upper():
                continue
            mm = RE_KLASSE.search(ln)
            if mm:
                listing_fejl += 1
                klasse = mm.group(2).strip().rstrip(".,")
                klasser[klasse] += 1
                koder[klasse] = mm.group(1)      # kode pr. klasse (klassen er navnet)
    print("=== RESULTAT ===")
    print(f"  kilde:              {kilde.name}")
    print(f"  listing:            {lst.name if lst else 'INGEN'}")
    print(f"  ASM86's optaelling: {optalt if optalt is not None else 'ikke fundet'}")
    print(f"  fejlmaerkninger i listing: {listing_fejl}  (naiv 'error'-taelling: {naiv})")
    for k, n in klasser.most_common(12):
        print(f"    {n:5d}  ERROR NO {koder[k]:>4}  {k}")
    artefakter = sorted(p for p in BYG.iterdir() if p.name != ASM86.name)
    print("  artefakter:         " + ", ".join(
        f"{p.name} ({p.stat().st_size} B)" for p in artefakter))
    # Tomme artefakter er det karakteristiske tegn paa at ASM86's konsol-I/O doede
    # (se _tty): loebet saa "lykkedes" uden at assemblerer noget som helst.
    if not artefakter or any(p.stat().st_size == 0 for p in artefakter):
        print("  ADVARSEL: ARTIFAKTER MANGLER ELLER ER TOMME -> loebet er ikke gyldigt")
    if behold:
        print(f"  build-map beholdt:  {BYG}")
    else:
        shutil.rmtree(BYG, ignore_errors=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
