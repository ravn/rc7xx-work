#!/usr/bin/env python3
"""Port RC750 boot-PROM ASM86 kilde til en enkelt uasm-16fil.

Input er den porterede ASM86-kilde (archive/asm86_port.py-output, f.eks.
rc750v60.asm) -- IKKE den rene disassembler-listing.  Den porterede kilde er
dialekten porten forventer: prikkede adresser (.0013Ch), bytelister i
kommentarer ('; [F1A40: 2E F7 BC 1C 04]'), JMPS/JMPF-mnemoniker og CS:-overrides.

Transformations-regler R1-R10 er identiske med port_from_asm86.py (RC759 v2.1)
og der dokumenteret udførligt; her er kun et resumé.  Nøgleforskel i modsætning
til v2.1-porteren: DB-faldene (R6 LOCK MOV, R10 CS:[reg]) udvælser bytes fra
linjens '; [Fxxxxx: bb bb]'-byteliste i stedet for en hardcodet tabel --
bytelisten er disassemblerens optegnelse over de præcise PROM-bytes, sa DB bliver
eksakt per konstruktion og porteren ikke skal kende PROM'en på forhånd.

  R1  DSEG/CSEG-segmentdklarations-linjer droppes (uasm: én SEGMENT + ORG).
  R2  kilde END-linjer droppes (wrappern tilføjer det ene END).
  R3  'JMPS lbl'    -> 'JMP SHORT lbl'    (uasm optimerer ellers til kort; tving).
  R4  '.NNNNh'      -> '[NNNNh]'          (prikket direkte adresse -> moffs/bracket,
                                           kun i kodedelen før semikolon).
  R5  'JMPF ...'    -> 'JMP ...'          (uasm kender ikke JMPF; MASM-formen
                                           'JMP DWORD PTR [mem]' giver FF /5).
  R6  'LOCK MOV ..' -> 'DB <bytes>'       (uasm afviser LOCK MOV med A2028;
                                           LOCK XCHG er tilladt og røres ikke).
  R8  'JMP lbl'     -> 'JMP NEAR PTR lbl' (uasm optimerer ellers til kort EB;
                                           PROM'en har E9.  Reg-operander røres ikke).
  R9  tving WORD PTR foran et lille immediate hvor ASM86 bruger imm16 men uasm
      ville forkorte til imm8: kun når dest er AX (akkumulator, aldrig kortet af
      ASM86) eller op er AND/OR/XOR (aldrig kortet).  ADD/ADC/SUB/SBB/CMP med
      ikke-AX dest: uasm's signed [-128,127] matcher ASM86 -> tving ALDRIG.
  R10 'CS:<size> PTR [bar-reg]' -> 'DB <bytes>'  (ASM86 koder CS register-indirect
      med eksplicit disp16=0 / mod=10; uasm folder +0 og har ingen flag imod).
      Kun BARE [reg]-former; CS: + prikket/direkte adresse eller eksplit disp
      (.00000h, 0261Eh[BX]) klarer uasm native (verificeret) og røres ikke.
R11 rene 0FFh-DB-linjer (ubrugt PROM-plads) -> 'DB n DUP(0FFh)'.  uasm accepterer
      MASM-DUP (verificeret v2.60); ORG-huller fyldes med 00h ikke FFh, sa padding
      skal være eksplicit -- men én DUP-linje erstatter hundredvis af identiske
      DB-linjer.  Kun hele, kommentarløse rene-0FFh-linjer udløser dette, sa
      data-/kode-byte aldrig røres.  (Ny i RC750-porteren; findes ikke i v2.1.)

R12 PUSHA/POPA/XLAT-DB-fald -> native 80186-mnemoniker.  ASM86 (8086) kendte
      dem ikke (ERROR NO 1/7/8, maalt), sa disassembleren skrev dem som
      standalone enkelt-byte DB-linjer med '; PUSHA:'-lignende annotering.
      uasm -1 (80186-tilstand) koder dem native til de samme bytes (60/61/D7,
      maalt 2026-12-18), sa vi genopretter den læsbare mnemonic og bevarer
      byteliste-annoteringen '; [Fxxxx: bb]'.  Kun linjer hvor bytten matcher
      mnemonic-annoteringen konverteres (uenighed = hard fejl); flerbyttede
      data-linjer og '; [addr]'-annoteringer matcher aldrig.

R7: alt andet føres uændret videre (ORG, EQU, DB/DW hex, ES:/DS:-overrides,
    hex-displacement før bracket, LOCK XCHG, betingede short-hop, RETN/RETF,
    kommentarer).

Forventede counts for RC750 v6.0 (til sanity-tjek): R3=125, R5=4, R6=4, R10=6,
R8=132 (4 JMP reg røres ikke), R4=~1000 prikkede adresser i kode, R12=59
(24 PUSHA + 31 POPA + 4 XLAT), R11=1 (5809 byte 0FFh-padding -> én DUP-linje).

Forbrug:
    python3 port_rc750_to_uasm.py --input <ported.asm> [--output <out.uasm.asm>]
    python3 port_rc750_to_uasm.py --input rc750v60.asm --output rc750v60.uasm.asm
"""
import argparse
import re
import sys
from pathlib import Path

# --- Regexe: identiske med port_from_asm86.py (v2.1).  Holdt synkron manuelt. ---
RE_SEGDECL = re.compile(r"^\s*(DSEG|CSEG)\s")
RE_END = re.compile(r"^\s*END\s*$")
RE_JMPS = re.compile(r"^(\s*)JMPS(\s+)")
RE_JMPF = re.compile(r"^(\s*)JMPF(\s+)")
RE_DOTADDR = re.compile(r"\.([0-9A-Fa-f]+)h")
# R6: LOCK MOV -> DB.  Operanderne fanges men bruges kun til 'was:'-kommentar;
# bytesene kommer fra bytelisten (generaliseret i modsætning til v2.1).
RE_LOCK_MOV = re.compile(r"^\s*LOCK\s+MOV\s+(\S.*?)(\s{2,};.*)?$")
# R8: 'JMP <label>' -> 'JMP NEAR PTR <label>'; label MAA ikke vaere et register.
RE_JMP_LABEL = re.compile(r"^(\s*JMP\s+)([A-Za-z_?@][A-Za-z0-9_?@]*)(\s*(?:;.*)?)$")
REG_NAMES = frozenset({
    "AX", "BX", "CX", "DX", "SP", "BP", "SI", "DI",
    "AL", "BL", "CL", "DL", "AH", "BH", "CH", "DH",
})
# R9: grupo-instruktion med 16-bit reg-operand + hex-immediate.
RE_GRP_IMM = re.compile(
    r"^(\s*)(ADD|ADC|SUB|SBB|CMP|AND|OR|XOR)(\s+)"
    r"(AX|BX|CX|DX|SP|BP|SI|DI)"
    r"(\s*,\s*)(\.?[0-9A-F]+h\b)(.*)$")
# R9c: logisk op + WORD PTR mem + hex-immediate (efter R4: mem = [NNNNh]).
RE_LOG_WORDMEM = re.compile(
    r"^(\s*)(AND|OR|XOR)(\s+WORD PTR\s+)(\S+)"
    r"(\s*,\s*)(\.?[0-9A-F]+h\b)(.*)$")
# R10: CS:-override med bar register-indirect operand (kun [A-Z+] inde i
# braketterne -- eksplit disp som 00000h[reg] eller .addr-form er ikke med).
RE_CS_BARE_MEM = re.compile(r"\bCS:(?:BYTE|WORD)? PTR \[([A-Za-z+]+)\]")
# Bytelisten i kildekomentaren, f.eks. '; [F40C4: 2E 8B 97 00 00]'.
RE_BYTE_COMMENT = re.compile(r";\s*\[[0-9A-F]+:\s*([0-9A-F ]+)\]")
# R11: en hel DB-linje med kun 0FFh-byte og ingen kommentar = kandidat for
# padding-kompaktering.  Fanger indent + DB-whitespace + bydelist, sa DUP-linjen
# kan reproducere oprindelig formatering.
RE_FF_DB_LINE = re.compile(
    r"^(\s*)DB(\s+)(0FFh(?:\s*,\s*0FFh)*)\s*$", re.IGNORECASE)
# Løb under 16 byte sparkes ikke -- DUP sparer ikke noget på små løb.
FF_PADDING_MIN_BYTES = 16

# R12: PUSHA/POPA/XLAT -- 80186-instruktioner som ASM86 (8086) ikke kendte
# (ERROR NO 1/7/8, maalt), og disassembleren derfor skrev som standalone
# enkelt-byte DB-fald med '; PUSHA:'-lignende annotering.  uasm -1 (80186)
# koder dem native til de samme bytes (60/61/D7, maalt 2026-12-18), sa vi
# genopretter den læsbare mnemonic.  Kun standalone enkelt-byte-linjer hvor
# bytten matcher mnemonic-annoteringen konverteres; byteliste-annoteringen
# '; [Fxxxx: bb]' bevares.  Flerbyttede data-linjer matcher aldrig.
RE_80186_DB = re.compile(
    r"^(\s*)DB(\s+)(060h|061h|0D7h)(\s+);\s*(PUSHA|POPA|XLAT):",
    re.IGNORECASE)
# Native encodning pr. mnemonic -- defense in depth: byte og mnemonic skal
# være enige, ellers hard fejl (aldrig gætte).
_80186_BYTE = {"PUSHA": "060", "POPA": "061", "XLAT": "0D7"}
# Byteliste-annotering i linjens slutning '; [Fxxxx: bb bb]' -- disassemblerens
# nøjagtige PROM-byte-record, fanget så det bevares på mnemonic-linjen.
RE_80186_ANNOT = re.compile(r";\s*(\[[0-9A-F]+:\s*[0-9A-F ]+\])\s*$")


def _signed16(v: int) -> int:
    return v - 0x10000 if v >= 0x8000 else v


def _db_from_comment(line: str):
    """PROM-bytes fra '; [Fxxxxx: bb bb]' -> DB-operatorliste, ellers None.

    Bytelisten er disassemblerens nøyaktige optegnelse af PROM-indholdet, sa
    DB-fald (R6/R10) blir byte-eksakte per konstruktion i stedet for via en
    vedligeholdt tabel (v2.1's LOCK_MOV_BYTES-tilgang).
    """
    bm = RE_BYTE_COMMENT.search(line)
    if not bm:
        return None
    return ", ".join(f"{int(b, 16):03X}h" for b in bm.group(1).split())


def collapse_ff_padding(lines):
    """R11: kolaps løb af rene 0FFh-DB-linjer til én 'DB n DUP(0FFh)'.

    Returnerer (linjer, n_løb, n_bytes).  Løb under FF_PADDING_MIN_BYTES røres
    ikke.  Kun kommentarløse, helt rene 0FFh-linjer matches, sa data-/kode-
    segmenter (blandede bytes eller med kommentar) aldrig påvirkes.
    """
    out = []
    i, n = 0, len(lines)
    n_runs = n_bytes = 0
    while i < n:
        m = RE_FF_DB_LINE.match(lines[i])
        if not m:
            out.append(lines[i])
            i += 1
            continue
        # Start af et rene-0FFh-løb: saml indtil første linje der ikke matcher.
        indent, dbws = m.group(1), m.group(2)
        total, j = 0, i
        while j < n:
            mm = RE_FF_DB_LINE.match(lines[j])
            if not mm:
                break
            total += len(mm.group(3).split(","))
            j += 1
        if total >= FF_PADDING_MIN_BYTES:
            out.append(f"{indent}DB{dbws}{total} DUP(0FFh)")
            n_runs += 1
            n_bytes += total
        else:
            out.extend(lines[i:j])
        i = j
    return out, n_runs, n_bytes


def port_text(text: str, src_label: str):
    out_lines = []
    counts = dict(seg=0, end=0, jmps=0, jmpf=0, jmpnear=0, dot=0, lockmov=0,
                  wordptr=0, logmem=0, csdb=0, i80186=0)
    for lineno, line in enumerate(text.splitlines(), 1):
        # R1: DSEG/CSEG-segmentdklaration droppes (én SEGMENT + ORG i uasm).
        if RE_SEGDECL.match(line):
            counts["seg"] += 1
            continue
        # R2: kilde END droppes (wrappern har det ene END).
        if RE_END.match(line):
            counts["end"] += 1
            continue
        # R3: JMPS -> JMP SHORT.
        line, n = RE_JMPS.subn(r"\1JMP SHORT\2", line, count=1)
        counts["jmps"] += n
        # R5: JMPF -> JMP (MASM 'JMP DWORD PTR [mem]' giver samme FF /5).
        line, n = RE_JMPF.subn(r"\1JMP\2", line, count=1)
        counts["jmpf"] += n
        # R8: JMP <label> -> JMP NEAR PTR <label>.  Reg-operander (JMP DI),
        # R3's 'JMP SHORT x' og R5's 'JMP DWORD PTR [x]' falder natural ud af
        # regexet (label-gruppen kan ikke rumme mellemrum/PTR/[]).
        m = RE_JMP_LABEL.match(line)
        if m and m.group(2).upper() not in REG_NAMES:
            line = f"{m.group(1)}NEAR PTR {m.group(2)}{m.group(3)}"
            counts["jmpnear"] += 1
        # R6: LOCK MOV -> DB (uasm A2028).  Bytes fra bytelisten; mnemonic
        # bevaret i 'was:'-kommentar.  Kun kodedelen (for semikolon) erstattes.
        m = RE_LOCK_MOV.match(line)
        if m and not line.lstrip().startswith(";"):
            db = _db_from_comment(line)
            if db is None:
                sys.exit(f"LOCK MOV uden byteliste {src_label}:{lineno}: {line!r}")
            was = re.sub(r"\s+", " ", line.partition(";")[0]).strip()
            comment = line[line.index(";"):] if ";" in line else ""
            line = f"    DB  {db}  {comment} -- was: {was}".rstrip()
            counts["lockmov"] += 1
        # R4: kun kodedelen (for semikolon) -- kommentarers indhold røres ikke.
        head, sep, tail = line.partition(";")
        head, n = RE_DOTADDR.subn(r"[\1h]", head)
        counts["dot"] += n
        line = head + sep + tail
        # R9: tving WORD PTR naar uasm ellers ville forkorte, men ASM86 ikke.
        # Koeres efter R4 sa mem-operander har [NNNNh]-formen.
        m = RE_GRP_IMM.match(line)
        if m:
            op, dst = m.group(2), m.group(4)
            sv = _signed16(int(m.group(6).rstrip("h").lstrip("."), 16))
            # AX: aldrig kortet af ASM86 (altid acc-imm16) -> tving i det
            # interval uasm ellers korter.  AND/OR/XOR: aldrig kortet -> tving.
            # ADD/ADC/SUB/SBB/CMP med ikke-AX: uasm's [-128,127] matcher
            # ASM86 praecist -> tving ALDRIG.
            if -128 <= sv <= 127 and (dst == "AX" or op in ("AND", "OR", "XOR")):
                line = (f"{m.group(1)}{op}{m.group(3)}{dst}{m.group(5)}"
                        f"WORD PTR {m.group(6)}{m.group(7)}")
                counts["wordptr"] += 1
        else:
            m = RE_LOG_WORDMEM.match(line)
            if m:
                sv = _signed16(int(m.group(6).rstrip("h").lstrip("."), 16))
                if -128 <= sv <= 127:
                    line = (f"{m.group(1)}{m.group(2)}{m.group(3)}{m.group(4)}"
                            f"{m.group(5)}WORD PTR {m.group(6)}{m.group(7)}")
                    counts["logmem"] += 1
        # R10: CS: + bar [reg] -> DB (uasm folder +0).  Soeg i kodedelen saa
        # kommentarers indhold ikke kan udløse en konvertering.
        head = line.partition(";")[0]
        m = RE_CS_BARE_MEM.search(head)
        if m and re.fullmatch(r"[A-Za-z+]+", m.group(1)):
            db = _db_from_comment(line)
            if db is None:
                sys.exit(f"CS:[reg] uden byteliste {src_label}:{lineno}: {line!r}")
            was = re.sub(r"\s+", " ", head).strip()
            comment = line[line.index(";"):] if ";" in line else ""
            line = f"    DB  {db}  {comment} -- was: {was}".rstrip()
            counts["csdb"] += 1
        # R12: PUSHA/POPA/XLAT DB-fald -> native 80186-mnemonic (uasm -1).
        # Kun standalone enkelt-byte-linjer med '; PUSHA:'-lignende annotering;
        # byte og mnemonic skal være enige (defense in depth), og byteliste-
        # annoteringen '; [Fxxxx: bb]' bevares.  Flerbyttede data-linjer når
        # aldrig hertil med denne form (de har komma og '; [addr]'-annotering).
        m = RE_80186_DB.match(line)
        if m and not line.lstrip().startswith(";"):
            byte = m.group(3).upper().rstrip("H")
            mnem = m.group(5).upper()
            if _80186_BYTE[mnem] != byte:
                sys.exit(f"R12 byte/mnemonic-mismatch {src_label}:{lineno}: {line!r}")
            am = RE_80186_ANNOT.search(line)
            if am is None:
                sys.exit(f"R12 uden byte-annotering {src_label}:{lineno}: {line!r}")
            line = f"{m.group(1)}{mnem}  ; {am.group(1)}"
            counts["i80186"] += 1
        out_lines.append(line)
    # R11: kolapse rene 0FFh-DB-løb (ubrugt PROM-plads) til én DUP-linje.  Sker
    # efter alle linjetransformationer; R6/R10's DB-linjer baerer en kommentar
    # og matches derfor ikke af RE_FF_DB_LINE, sa de røres aldrig.
    out_lines, ff_runs, ff_bytes = collapse_ff_padding(out_lines)
    counts["ffruns"] = ff_runs
    counts["ffbytes"] = ff_bytes
    return out_lines, counts


WRAPPER_HEAD = """\
;=============================================================================
; {stem} -- RC750 boot PROM, portet af port_rc750_to_uasm.py fra {src}.
; REDIGER IK -- regenerer med porteren.
;
; Assembler: uasm (MASM-kompatibel), 80186-tilstand (-1).
; Build:     uasm -q -1 -bin -Fo{stem}.bin {name}
; Det flade -bin-image skal vaere byte-identisk med RC750-PROM'en.
; Enkelt segment; ORG = flad ROM-offset (regioner dækker 0000h-7FFFh).
;=============================================================================
PROMSEG SEGMENT PARA PUBLIC 'CODE'
        ASSUME  CS:PROMSEG
"""

WRAPPER_TAIL = """\

PROMSEG ENDS

        END
"""


def main() -> int:
    ap = argparse.ArgumentParser(description="Port RC750 boot-PROM ASM86 -> uasm")
    ap.add_argument("--input", required=True,
                    help="porteret ASM86-kilde (f.eks. rc750v60.asm)")
    ap.add_argument("--output", default=None,
                    help="uasm-målfil (default: <input-stem>.uasm.asm)")
    args = ap.parse_args()

    src = Path(args.input)
    if not src.is_file():
        sys.exit(f"Input ikke fundet: {src}")
    if args.output:
        dst = Path(args.output)
    else:
        dst = src.parent / (src.stem + ".uasm.asm")

    text = src.read_text(encoding="utf-8")
    body, counts = port_text(text, src.name)

    stem = dst.stem
    header = WRAPPER_HEAD.format(stem=stem, name=dst.name, src=src.name)
    dst.write_text(header + "\n".join(body) + WRAPPER_TAIL, encoding="utf-8")

    print(f"  {src.name} -> {dst.name}")
    print(f"    R1 segdecl droppet:  {counts['seg']}")
    print(f"    R2 END droppet:      {counts['end']}")
    print(f"    R3 JMPS->JMP SHORT:  {counts['jmps']}")
    print(f"    R5 JMPF->JMP:        {counts['jmpf']}")
    print(f"    R8 JMP->NEAR PTR:    {counts['jmpnear']}")
    print(f"    R4 .addr->[addr]:    {counts['dot']}")
    print(f"    R6 LOCK MOV->DB:     {counts['lockmov']}")
    print(f"    R9 WORD PTR tvunget: {counts['wordptr']} (+{counts['logmem']} log-mem)")
    print(f"    R10 CS:[reg]->DB:    {counts['csdb']}")
    print(f"    R12 PUSHA/POPA/XLAT->mnemonic: {counts['i80186']}")
    print(f"    R11 0FFh-padding->DUP: {counts['ffruns']} løb "
          f"({counts['ffbytes']} byte)")
    return 0


if __name__ == "__main__":
    sys.exit(main())