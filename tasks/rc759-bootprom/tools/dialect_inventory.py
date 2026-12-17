#!/usr/bin/env python3
"""
dialect_inventory.py -- inventar af instruktionssynder i en disassemble_rom.py-listing.

Maalsaetning (CLAUDE.md RE-regel): "Mål værktøjets dialekt færdig (tabel over
kildens instruktionssynder -> hvad værktøjet magter) FØR du ændrer enkoderen."
For RC750 v4.3/v6.0 parity med RC759 v2.1 er dialekt-risikoen operand-formerne:
ASM86 1.1 kan ikke alt (se reference_asm86_emu2_dialect.md, regler R1-R12).
Denne script UDBEDØMMER ikke -- den lister formerne, så porten kan målrettes.

Brug:
  python3 tools/dialect_inventory.py variants/rc750-4.3.asm
  python3 tools/dialect_inventory.py --diff variants/rc759-1-2.1.asm \
      variants/rc750-4.3.asm variants/rc750-6.0.asm

Output per fil:
  - mnemonic-hyppighed (top),
  - operand-form-klasser med eksempler (register/imm/minne/far/etc.),
  - "uvanlige" former: dem som ikke findes i reference-listen (-default: v2.1).
"""
import re
import sys
from collections import Counter
from pathlib import Path

# Instruktionslinje: offset  bytes  seg:off  naamarkoerke  [?]  mnemonic + operander.
# MAALT: byte-kolonnen er lowercase hex (fe, ec, ba); offset/seg-kolonner UPPERCASE.
# Some linjer har et ekstra '?'-daomaelke mellem naaelsesaerket og mnonemonicsen
# (lav dekodnings-saerkelse), og uldbaare bytes staar som "DB FE"-linjer i KODE.
RE_INSTR = re.compile(
    r"^([0-9A-F]{4})h  ((?:[0-9A-Fa-f]{2} ){1,6})\s+([0-9A-F]{4}h:[0-9A-F]{4}h)\s+"
    r"([RP]? ?;?\??)\s*(.*)$")
# Data-/hexdump-linje ( ignoreres til formaalet ): offset  bytes  |ascii|
RE_DATA = re.compile(r"^([0-9A-F]{4})h  ([0-9A-Fa-f]{2} )*[^|]*\|")
RE_REGION = re.compile(r"^; --- \[(\w+)\]")

# Operand-form-klassifikation (raa, bevidst grov -- formernaal er malet, ikke tolket).
# Dekoderen skriver stoerrelsespraefikser "BYTE "/"WORD " foran minde-operander
# (ADD BYTE [BX+SI], BL) -- de skal strippes foer klassifikation, ellers ender
# real-former som "andra:BYTE [BX" i hyppighedstabellen.
RE_SIZE = re.compile(r"^(BYTE|WORD) (.*)$")
RE_HEX = re.compile(r"[0-9A-Fa-f]{1,4}$")

def _norm_mem_inner(inner):
    """Normalisér indholdet i [ ... ] til en FORM (ikke adresse-specifik)."""
    inner = inner.strip()
    if re.fullmatch(r"0?[0-9A-F]+h", inner):
        return "mem[abs-h]"
    if re.fullmatch(r"[0-9A-F]{1,4}", inner):
        return "mem[abs-bare-hex]"      # dekoder without h-suffix
    if re.fullmatch(r"(ES|CS|SS|DS):[0-9A-F]{1,4}", inner):
        return "mem[abs-segovr]"        #MOV AX, CS:0002  (ASM86 '.'-form)
    if re.fullmatch(r"(ES|CS|SS|DS):0?[0-9A-F]+h", inner):
        return "mem[abs-segovr]"
    if re.search(r"\b(BX|BP)\b.*\b(SI|DI)\b|\b(SI|DI)\b.*\b(BX|BP)\b", inner):
        return "mem[bx+idx]"
    if re.search(r"\bBX\b", inner):
        return "mem[bx]" + ("+disp" if re.search(r"[+-]", inner.replace("BX", "", 1)) else "")
    if re.search(r"\bBP\b", inner):
        return "mem[bp]" + ("+disp" if re.search(r"[+-]", inner.replace("BP", "", 1)) else "")
    if re.search(r"\b(SI|DI)\b", inner):
        return "mem[si/di]" + ("+disp" if re.search(r"[+-]", inner.replace("SI", "", 1).replace("DI", "", 1)) else "")
    return "mem[andra:" + inner[:16] + "]"

def operand_forms(ops_text):
    """Returner saet af form-klasser for en operandstreng (former, ikke adresser)."""
    forms = set()
    if not ops_text.strip():
        forms.add("ingen")
        return forms
    for op in split_ops(ops_text):
        op = op.strip()
        m = RE_SIZE.match(op)
        if m:
            forms.add("size:" + m.group(1))
            op = m.group(2).strip()
        if re.fullmatch(r"(AX|BX|CX|DX|SP|BP|SI|DI|AL|BL|CL|DL|AH|BH|CH|DH)", op):
            forms.add("reg16/8")
        elif re.fullmatch(r"(ES|CS|SS|DS)", op):
            forms.add("segreg")
        elif re.fullmatch(r"0?[0-9A-F]+h", op):
            forms.add("imm-h")
        elif re.fullmatch(r"-?[0-9]+", op):
            forms.add("imm-dec")
        elif re.fullmatch(r"[+-][0-9A-F]{1,4}", op):
            forms.add("rel-target")       # JMP +02 / DEC-relative former
        elif re.fullmatch(r"[0-9A-F]{1,4}:[0-9A-F]{1,4}", op):
            forms.add("far seg:off")      # CALL 0606:0600 -- findes ikke i ASM86 (R10)
        elif re.fullmatch(r"[0-9A-F]{1,4}", op):
            forms.add("bare-hex")         # port til IN/OUT ELLER address -- dekoder uden suffiks
        elif re.fullmatch(r"[A-Z_][A-Z0-9_]*", op):
            forms.add("symbol")
        elif op.startswith("[") and op.endswith("]"):
            forms.add(_norm_mem_inner(op[1:-1]))
        elif ":" in op or "PTR" in op:
            forms.add("seg/ptr:" + op[:20])
        else:
            forms.add("andra:" + op[:16])
    return forms

def split_ops(text):
    """Split paa komma paa topniveau (respekter [ ] og <>)."""
    out, depth, cur = [], 0, ""
    for ch in text:
        if ch in "[<":
            depth += 1
        elif ch in "]>":
            depth -= 1
        if ch == "," and depth == 0:
            out.append(cur)
            cur = ""
        else:
            cur += ch
    if cur.strip():
        out.append(cur)
    return out

def inventory(path):
    mnem = Counter()
    forms = Counter()
    form_examples = {}
    reach = Counter()
    n_instr = 0
    n_db_fallback = 0   # "DB FE"-linjer = uldbare bytes i KODE/UKLAR-rækker
    for line in Path(path).read_text(encoding="utf-8", errors="replace").splitlines():
        m = RE_INSTR.match(line)
        if not m:
            continue
        _off, _bytes, _segoff, rk, rest = m.groups()
        rest = rest.strip()
        if not rest or rest.startswith(";"):
            continue
        parts = rest.split(None, 1)
        mn = parts[0].upper()
        if mn == "DB":
            n_db_fallback += 1
            continue
        ops = parts[1] if len(parts) > 1 else ""
        mnem[mn] += 1
        reach[rk.strip() or "-"] += 1
        n_instr += 1
        for f in operand_forms(ops):
            forms[f] += 1
            if f not in form_examples:
                form_examples[f] = f"{mn} {ops}  [{_off}h bytes {_bytes.strip()}]".strip()
    return {
        "path": path, "n": n_instr, "mnem": mnem, "forms": forms,
        "examples": form_examples, "reach": reach, "db": n_db_fallback,
    }

def main():
    args = sys.argv[1:]
    diff_mode = "--diff" in args
    if diff_mode:
        args.remove("--diff")
    if not args:
        print(__doc__)
        sys.exit(1)
    invs = [inventory(p) for p in args]
    ref_forms = set(invs[0]["forms"]) if diff_mode else None
    ref_mnem = set(invs[0]["mnem"]) if diff_mode else None

    for inv in invs:
        print(f"\n=== {inv['path']}  ({inv['n']} instruktioner, "
              f"{inv['db']} DB-fald-linjer) ===")
        print(f"naaelse: {dict(inv['reach'])}")
        print("mnemoniker (top 25):")
        for mn, c in inv["mnem"].most_common(25):
            print(f"  {c:6d}  {mn}")
        print("operand-former:")
        for f, c in sorted(inv["forms"].items(), key=lambda kv: -kv[1]):
            tag = ""
            if diff_mode and ref_forms is not None and f not in ref_forms:
                tag = "  <<< NY vs reference"
            print(f"  {c:6d}  {f}{tag}")
            if tag:
                print(f"          fx: {inv['examples'][f]}")
        if diff_mode and ref_mnem is not None:
            new_mn = sorted(set(inv["mnem"]) - ref_mnem)
            if new_mn:
                print("mnemoniker der IKKE findes i reference: " + ", ".join(new_mn))
            else:
                print("mnemoniker: alle findes i reference")

if __name__ == "__main__":
    main()