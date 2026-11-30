"""verify_hent_gate.py — negativ-kontrol for compare_roms's download-port (verify_entry).

En download med forkert indhold eller forkert laengde SKAL afvises; en korrekt fil
SKAL accepteres. Dette er porten cmd_hent bruger foer den skriver i arkivet.
"""
import os
import sys

ROOT = os.getcwd()
TOOLS = os.path.join(ROOT, "tasks", "rc759-bootprom", "tools")
sys.path.insert(0, TOOLS)
import compare_roms as C  # noqa: E402

ARK = os.path.join(ROOT, C.ARCHIVE_DIR)
rc750 = C.ROMS["rc750-6.0"]
god = open(os.path.join(ARK, "RC750_ROM_v6.0-ROE114-ROE115.rom"), "rb").read()
anden = open(os.path.join(ARK, "RC759_ROM_v2-5.1_ROB614-ROB613.rom"), "rb").read()

t1 = C.verify_entry(anden, rc750)                     # ret stoerrelse, forkert indhold
t2 = C.verify_entry(god[:16384], rc750)               # halveret laengde
t3 = C.verify_entry(god, rc750)                       # positiv kontrol: skal vaere None
t4 = C.verify_entry(god[:16384] + god[16384:][::-1], rc750)  # ret laengde, rod i halvdelen

print("1) forkert indhold  ->", ("AFVIST  " + str(t1)) if t1 else "SLUPPET IGENNOM")
print("2) halveret laengde ->", ("AFVIST  " + str(t2)) if t2 else "SLUPPET IGENNOM")
print("3) korrekt fil      ->", "ACCEPTERET" if t3 is None else "AFVIST (FORKERT!) " + str(t3))
print("4) rod i halvdelen  ->", ("AFVIST  " + str(t4)) if t4 else "SLUPPET IGENNOM")

ok = bool(t1 and t2 and t3 is None and t4)
print("\nKONTROL:", "OK" if ok else "FEJL")
sys.exit(0 if ok else 1)
