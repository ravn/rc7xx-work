#!/usr/bin/env python3
"""Genkorer GENCCPM offline i work2/ under emu2-cpm86 med de fabrik-formede
svar (se reference-netvedl-offline-emu2-chain-noden). Emulator:
/Users/ravn/z80/emu2-cpm86/emu2. Skriver ccpm.sys i work2/."""
import subprocess, sys, os

EMU = "/Users/ravn/z80/emu2-cpm86/emu2"
WORK = os.path.join(os.path.dirname(__file__), "..", "work2")
ANSWERS = "\n".join([
    "y",          # verbose?
    "a:",         # destination drive
    "y",          # delete existing partitions
    "",           # (menu: systemparams-valg)
    "a:",         # system drive
    "a:",         # temp drive
    "n",          # command-driven?
    "3000",       # mem
    "30",         # nq
    "800",        # qb
    "ff",         # nf
    "48",         # osstart
    "",           # (viderediger oslabel?)
    "Netbruger-system med 1 konsol",  # oslabel (noegle: eksakt tekst fra oraklet 0x1620)
    "",           # (rsps-side)
    "*",          # exclude alle RSPs
    "tmp759.rsp,pin759.rsp,vout.rsp,netdrv.rsp",  # include (naeste trin: +clock.rsp,scroll.rsp)
    "",           # (mem-side)
    "1",          # d=
    "2000,d000,400",  # a= (SKAL vaere separat linje!)
    "",           # gensys-valg
    "y",          # confirm generate
])
# Bemærk: historisk koereliste incl. foerst "verb=y" foer "dest=a:" — juster
# efter gen.log-historikken i work2/ hvis svar-strommen driver forkert.
r = subprocess.run([EMU, "genccpm.cmd"], cwd=WORK, input=ANSWERS + "\n\n\n\n\n",
                   capture_output=True, text=True, timeout=90)
print(r.stdout[-4000:])
print("STDERR:", r.stderr[-500:], file=sys.stderr)
