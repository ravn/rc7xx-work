#!/usr/bin/env python3
"""Generer uasm-dialekt-moduler fra ASM86 v1.1-kilderne.

Koeert hoejt staar de genererede *_uasm.asm-filer; scriptet er kommitteret
som proveniens (samme Princip som archive/asm86_port.py for NASM-lineagen).

Regler (afproevet mod uasm v2.60, 2026-12-17, 80186-tilstand -1):
  R1  DSEG/CSEG-segmentdklarations-linjer droppes. uasm kender ikke ASM86's
      DSEG/CSEG; porten koerer alt i en enkelt SEGMENT-blok (master-filen)
      hvor ORG alene placerer bytes paa flade ROM-offsetter.
  R2  Module-enders END-linjer droppes (master-filen har det ene END).
      Fjerner også reset_vector.asm's dubberede END.
  R3  'JMPS <label>' -> 'JMP SHORT <label>'  (ASM86's kort-hop = EB xx;
      uasm/MASM kraever SHORT-noegleordet. 98 forekomster, alle code.asm).
  R4  '.NNNNh' -> '[NNNNh]' i instruktions-operander  (ASM86's prikkete
      direkte adresse-operand, f.eks. 'CS:WORD PTR .00000h' = 2E A1 00 00;
      uasm/MASM kraever brakket memoform. 663 linjer, alle code.asm, alle
      instruktions-operander -- 0 som DB/DW-data. Samme notation (673 incl.
      kommentarer) findes i .a86, sa ASM86 v1.1 accepterede den. Kun
      kodedelen (for semikolon) konverteres; kommentar-range som
      '00E0h..0103h' rores ikke).
  R5  'JMPF ...' -> 'JMP ...'  (ASM86's far-hop; uasm kender ikke JMPF.
      MASM-formen 'JMP DWORD PTR [mem]' giver samme FF /5-encoding --
      verificeret: FF 2E 1A 00 / 26 FF 2E 1A 00. 3 linjer, code.asm).
  R6  'LOCK MOV ...' -> native mnemonic (R13-mekanismen fra RC750-porteren:
      uasm-binaryen er patchet med AP_LOCK paa MOVs mem-former (0x8A/0x88 i
      H/instruct.h -- dokumenteret i ../../rc75x-ccpm/tools/uasm/UPSTREAM.md)
      og koeres med -1 (80186), sa F0 8A/F0 88 paa de 8 linjer i code.asm
      kodet nativt. De 4 former valideres mod en whitelist, sa en ukendt
      form fejler hoejt her i porteren i stedet for at na uasm som DB).
  R8  'JMP <label>' -> 'JMP NEAR PTR <label>'  (uasm optimerer et almin-
      delig JMP til kort EB xx naar target er i range; PROM'en har E9 xx xx
      (near) paa alle 101 label-JMPs -- kun JMPS-grenen (R3) giver EB.
      NEAR PTR tvinger near-formen; verificeret: JMP NEAR PTR NEXTL ->
      E9 0F 00. Reg-operander (JMP DI, 3 stk) rores ikke).
  R9  Grupo-instruktioner (ADD/ADC/SUB/SBB/CMP/AND/OR/XOR) med 16-bit
      operand (register eller WORD PTR mem) + hex-immediate: tving WORD
      PTR foran immediatet hvor uasm ellers ville forkorte, men ASM86
      ikke goer. ASM86's regler kortlagt med probe 7-9 (ASM86 under emu2
      er dommeren, ikke PROM-gaat):
        - AX (16-bit akkumulator): ALTID acc-imm16 (05/0D/1D/25/2D/35/
          3D iw), aldrig kortet, ikke engang for 0 (CMP AX,0 -> 3D 00 00;
          probe 9: ADD AX,0007Fh -> 05 7F 00). uasm derimod korter til
          83 /r ib for signed [-128,127] -> tving for det interval
          (29 AX-linjer i v2.1: 13x CMP AX,0 + diverse smaa ADD/SUB/CMP).
        - Andre 16-bit regs (BX/CX/DX/SP/BP/SI/DI) og WORD PTR mem:
          ADD/ADC/SUB/SBB/CMP forkorter signed [-128,127] (83 /r ib) --
          probe 8+9: -128 og +127 forkortes, +128 goer ikke (ADD DX,
          0007Fh -> 83 C2 7F; ADD DX,00080h -> 81 C2 80 00; CMP WORD PTR
          mem +127 -> 83 3E ... 7F). uasm's default matcher praecist ->
          tving ALDRIG.
          AND/OR/XOR forkorter ALDRI (altid 81 /r iw) -- probe 8: samtlige
          -1..-128 forblev imm16; probe 7/9: +1..+127 imm16 (AND DX,
          00001h -> 81 E2 01 00; OR/XOR WORD PTR mem +127 -> 81). uasm
          korter signed -> tving for [-128,127]. Reelle linjer: AND DX,
          0FFF0h (L2244), OR CX,08000h (L6158 -- uden for interval,
          uasm korter ikke alligevel), 3x OR WORD PTR .000E2h,0
          (L6806/6814/6818 -- imm16 selv for 0; L2756 .0012Dh,02000h
          er uden for interval).
        - 8-bit regs og BYTE PTR mem: altid imm8 (04/../80 ib) -- begge
          assemblere enige, intet tvingebehov.
      Verificeret (probe 5+6): 'OP reg, WORD PTR imm' og
      'OR WORD PTR [x], WORD PTR 0' giver praecist PROM-formerne
      (05 02 00 / 3D FF FF / 81 E2 F0 FF / 81 0E E2 00 00 00).
  R10 'CS:<size> PTR [reg]' (bar register-indirect, ingen eksplit
      displacement) -> 'CS:<size> PTR [reg+ZERO_DISP]'  (ASM86 koder CS-
      override med eksplicit disp16=0 -- mod=10 -- f.eks. CS:WORD PTR [BX]
      -> 2E 8B 97 00 00 og CALL CS:WORD PTR [DI] -> 2E FF 95 00 00; ES/DS
      med samme former giver mod=00 uden disp, sa det er CS-specific.
      uasm folder alle former for literal +0 (probe 10), men R13-mekanikken
      (RC750-porteren) tvinger PROM-formen: en ZERO_DISP-anker ('LABEL
      WORD', vaerdi 0, udgiver ingen bytes) indsat i display_init umiddel-
      bart efter ORG 00000h. LABEL-displacements folder uasm ikke, sa
      CS:[BX+ZERO_DISP] faar mod=10+disp16=0000 -- praecist PROM-byteformen
      (maalt paa RC750: 2E 8A 8F 00 00 etc.). 5 linjer i code.asm (L1507,
      L2250, L2890, L5243, L5920); byteliste-annoteringen bevares som
      revisionsrecord).
  R11 'DB <byte>' med mnemonic-i-kommentar -> native mnemonic (PUSHA/POPA/
      XLAT -- de 1-byte-instruktioner ASM86 v1.1 ikke kunne kode: ERROR NO
      1 / 7 / 8, maalt p17/p21/p21). uasm -1 kender dem alle (verificeret
      med prober 2026-12-18: pusha/popa -> 60 61, xlat -> D7). 25 PUSHA/
      POPA + 2 XLAT-linjer i code.asm; operand/mnemonic-par valideres mod
      DB_TO_MNEMONIC. Kun linjer hvis kommentar naevner mnemonikken ramme;
      rene data-DB med samme byte (fontdata etc.) rores aldrig).
  R7  Alt andet voeres uenderet: ORG, EQU, DB/DW med h-suffiks-hex,
      enkelt-citerede ASCII-strenge, segment-overskrivninger (ES:/DS:),
      hex-displacement foer brakiet (00001h[BX]), LOCK XCHG (native i
      uasm), RETN/RETF, kommentarer (UTF-8). PUSHA/POPA/XLAT-DB behandles
      af R11.
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SRC = HERE.parent  # tasks/rc759-bootprom/

MODULES = [
    "display_init.asm",
    "fontdata.asm",
    "tables.asm",
    "code.asm",
    "reset_stub.asm",
    "reset_vector.asm",
]

# Master-filen som uasm assemblerer (én SEGMENT-blok, ORG = flad
# ROM-offset; modulerne dækker kontinuert 0000h-7FFFh). Genereres her
# så pipelinen er deterministisk og filen kan genopbygges hvis den
# går tabt (iCloud-eviction-hændelse 2026-12-17).
MASTER = """\
;=============================================================================
; BOOTPROM_UASM.ASM -- RC759 Piccoline Boot PROM v2.1 (32 KB)
; Assembler: uasm v2.60 (MASM-kompatibel), 80186-tilstand (-1)
;
; GENERERET AF port_from_asm86.py -- rediger ikke; transformations-
; regler R1-R11 er dokumenteret i scriptets docstring.
;
; Layout: enkelt segment, ORG = flad ROM-offset. Modulerne dækker
; kontinuert 0000h-7FFFh (ingen huller), sa -bin-output er et fladt
; 32768-byte-billede der skal vaere byte-identisk med PROM CRC32 3a777d56.
;
; Moduler (dækning):
;   display_init_uasm  ORG 0000h    158 B  ROM-signatur, i82730-blokke
;   fontdata_uasm      ORG 009Eh   8388 B  50/60 Hz skaermfonte
;   tables_uasm        ORG 2162h   5854 B  Tabeller, strenge, IVT-prototype
;   code_uasm          ORG 3840h  18248 B  Primaer kode (FB84:0000h-)
;   reset_stub_uasm    ORG 7F88h    104 B  80186 reset-entry (FFF8:0008h)
;   reset_vector_uasm  ORG 7FF0h     16 B  CPU-reset + 82730 SCP
;
; Build+verificer:  python3 build_and_verify.py
;=============================================================================

PROMSEG SEGMENT PARA PUBLIC 'CODE'
        ASSUME CS:PROMSEG

{includes}

PROMSEG ENDS

        END"""

RE_SEGDECL = re.compile(r"^\s*(DSEG|CSEG)\s")
RE_END = re.compile(r"^\s*END\s*$")
RE_JMPS = re.compile(r"^(\s*)JMPS(\s+)")
RE_JMPF = re.compile(r"^(\s*)JMPF(\s+)")
RE_DOTADDR = re.compile(r"\.([0-9A-Fa-f]+)h")
# R6 (R13): whitelist over de 4 LOCK MOV-former i code.asm. Formerne kodet
# nu nativt (patchet uasm + -1); tabelvaerdiernes bytes er kun dokumentation.
LOCK_MOV_BYTES = {
    "AL, BYTE PTR [BX]": "0F0h, 08Ah, 007h",
    "AH, BYTE PTR 00001h[BX]": "0F0h, 08Ah, 067h, 001h",
    "BYTE PTR [BX], AL": "0F0h, 088h, 007h",
    "BYTE PTR 00001h[BX], AH": "0F0h, 088h, 067h, 001h",
}
RE_LOCK_MOV = re.compile(r"^\s*LOCK\s+MOV\s+(\S.*?)(\s{2,};.*)?$")
# R8: 'JMP <label>' -> 'JMP NEAR PTR <label>'; label MAA ikke vaere et register
RE_JMP_LABEL = re.compile(r"^(\s*JMP\s+)([A-Za-z_?@][A-Za-z0-9_?@]*)(\s*(?:;.*)?)$")
REG_NAMES = frozenset({
    "AX", "BX", "CX", "DX", "SP", "BP", "SI", "DI",
    "AL", "BL", "CL", "DL", "AH", "BH", "CH", "DH",
})
# R9: grupo-instruktion med 16-bit reg-operand + hex-immediate
RE_GRP_IMM = re.compile(
    r"^(\s*)(ADD|ADC|SUB|SBB|CMP|AND|OR|XOR)(\s+)"
    r"(AX|BX|CX|DX|SP|BP|SI|DI)"
    r"(\s*,\s*)(\.?[0-9A-F]+h\b)(.*)$")
# R9c: logisk op + WORD PTR mem + hex-immediate (efter R4: mem = [NNNNh])
RE_LOG_WORDMEM = re.compile(
    r"^(\s*)(AND|OR|XOR)(\s+WORD PTR\s+)(\S+)"
    r"(\s*,\s*)(\.?[0-9A-F]+h\b)(.*)$")
# R10: CS:-override med bar register-indirect operand (kun [A-Z+] inde i
# braketterne -- eksplit disp som 00000h[reg] eller .addr-form er ikke med)
RE_CS_BARE_MEM = re.compile(r"\bCS:(?:BYTE|WORD)? PTR \[([A-Za-z+]+)\]")
# R10: bytelisten i kildekomentaren, f.eks. '; [F40C4: 2E 8B 97 00 00]'
RE_BYTE_COMMENT = re.compile(r";\s*\[[0-9A-F]+:\s*([0-9A-F ]+)\]")
# R10-anker: foerste ORG 00000h-linje (display_init) -- placementspunkt for
# ZERO_DISP (vaerdi 0). LABEL WORD udgiver ingen bytes.
RE_ORG_ZERO = re.compile(r"^\s*ORG\s+00000h\b")
# R11: DB-linjer hvor kildekomentaren identifierer en 1-byte-instruktion
# som ASM86 v1.1 ikke kunne kode (PUSHA/POPA: ERROR NO 1; XLAT: ERROR NO
# 7/8) -> native mnemonic. uasm -1 (80186) kender dem alle (prober
# 2026-12-18: pusha/popa -> 60 61, xlat -> D7). Mapping operand->mnemonic;
# kommentaren skal naevne mnemonikken, og parret valideres. Data-DBs
# (fontdata etc.) rores aldrig -- kun linjer med netop disse operander
# OG mnemonic i kommentaren.
DB_TO_MNEMONIC = {"060h": "PUSHA", "061h": "POPA", "0D7h": "XLAT"}
RE_DB_MNEMONIC = re.compile(
    r"^\s*DB\s+(060h|061h|0D7h)\s*;.*\b(PUSHA|POPA|XLAT)\b", re.IGNORECASE)


def _signed16(v: int) -> int:
    return v - 0x10000 if v >= 0x8000 else v


def port_file(src_name: str) -> dict:
    text = (SRC / src_name).read_text(encoding="utf-8")
    out_lines = []
    anchor_done = False  # R10: ZERO_DISP placeres efter foerste ORG 00000h
    counts = dict(seg=0, end=0, jmps=0, jmpf=0, jmpnear=0, dot=0, lockmov=0,
                  wordptr=0, cszero=0, dbmnem=0)
    for lineno, line in enumerate(text.splitlines(), 1):
        if RE_SEGDECL.match(line):
            counts["seg"] += 1
            continue
        if RE_END.match(line):
            counts["end"] += 1
            continue
        line, n = RE_JMPS.subn(r"\1JMP SHORT\2", line, count=1)
        counts["jmps"] += n
        line, n = RE_JMPF.subn(r"\1JMP\2", line, count=1)
        counts["jmpf"] += n
        # R8: JMP <label> -> JMP NEAR PTR <label>. Reg-operander (JMP DI),
        # R3's 'JMP SHORT x' og R5's 'JMP DWORD PTR [x]' falder natural
        # ud af regexet (label-gruppen kan ikke rumme mellemrum/PTR/[]).
        m = RE_JMP_LABEL.match(line)
        if m and m.group(2).upper() not in REG_NAMES:
            line = f"{m.group(1)}NEAR PTR {m.group(2)}{m.group(3)}"
            counts["jmpnear"] += 1
        # R6 (R13): LOCK MOV -> native mnemonic. uasm-binaryen er patchet
        # (AP_LOCK paa MOVs mem-former 0x8A/0x88, se UPSTREAM.md) og koeres
        # med -1, sa F0 8A/F0 88 kodet nativt. Linjen voeres uenderet;
        # whitelist-valideringen bevares sa en ukendt form fejler hoejt.
        m = RE_LOCK_MOV.match(line)
        if m and not line.lstrip().startswith(";"):
            operands = re.sub(r"\s+", " ", m.group(1)).strip()
            if operands not in LOCK_MOV_BYTES:
                sys.exit(f"Ukendt LOCK MOV-form {src_name}:{lineno}: {operands!r}")
            counts["lockmov"] += 1
        # R4: kun kodedelen (for semikolon) -- kommentarer roeres ikke
        head, sep, tail = line.partition(";")
        head, n = RE_DOTADDR.subn(r"[\1h]", head)
        counts["dot"] += n
        line = head + sep + tail
        # R9: tving WORD PTR naar uasm ellers ville forkorte immediatet,
        # men ASM86 ikke goer (regler kortlagt med probe 7-9, se docstring).
        # Koeres efter R4 sa mem-operander har [NNNNh]-formen.
        m = RE_GRP_IMM.match(line)
        if m:
            op, dst = m.group(2), m.group(4)
            sv = _signed16(int(m.group(6).rstrip("h").lstrip("."), 16))
            # AX: aldrig kortet af ASM86 (altid acc-imm16) -> tving i det
            # interval uasm ellers korter. AND/OR/XOR: aldrig kortet ->
            # tving. ADD/ADC/SUB/SBB/CMP: uasm's signed [-128,127] matcher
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
                    counts["wordptr"] += 1
        # R10 (R13): CS: + bar [reg] -> CS:[reg+ZERO_DISP]. uasm folder en
        # literal +0, men ikke en LABEL-displacement -- ZERO_DISP-ankeren
        # (display_init, vaerdi 0) tvinger mod=10+disp16=0000, praecist
        # PROM-formen. Kommentaren (bl.a. bytelisten) bevares uenderet.
        # Soeger i kodedelen (foer semikolon) saa kommentarers indhold
        # ikke kan udloese en omskrivning.
        head = line.partition(";")[0]
        m = RE_CS_BARE_MEM.search(head)
        if m and re.fullmatch(r"[A-Za-z+]+", m.group(1)):
            e = m.end(1)
            new_head = head[:e] + "+ZERO_DISP" + head[e:]
            line = new_head + line[len(head):]  # bevar det originale kommentarspor
            counts["cszero"] += 1
        # R11: DB <byte> med mnemonic-i-kommentar -> native mnemonic.
        m = RE_DB_MNEMONIC.match(line)
        if m:
            operand, mnemonic = m.group(1), m.group(2).upper()
            if DB_TO_MNEMONIC.get(operand) != mnemonic:
                sys.exit(f"Inkonsistent DB-mnemonic {src_name}:{lineno}: {line!r}")
            comment = line[line.index(";"):] if ";" in line else ""
            line = f"    {mnemonic}" + (f"  {comment}" if comment else "")
            counts["dbmnem"] += 1
        out_lines.append(line)
        # R10-anker: ZERO_DISP (vaerdi 0) skal ligge praecist efter foerste
        # ORG 00000h i display_init -- symbolet er globalt paa tvaeers af
        # master-filens INCLUDEs, sa code_uasm kan referere det.
        if (src_name == "display_init.asm" and not anchor_done
                and RE_ORG_ZERO.match(line)):
            out_lines.append("ZERO_DISP LABEL WORD"
                             "  ; R13: anker vaerdi 0 -- CS:[reg+ZERO_DISP]"
                             " giver disp16=0000")
            anchor_done = True
    if src_name == "display_init.asm" and not anchor_done:
        sys.exit(f"ZERO_DISP-anker ikke placeret: ORG 00000h mangler i {src_name}")
    dst_name = src_name.replace(".asm", "_uasm.asm")
    (HERE / dst_name).write_text("\n".join(out_lines) + "\n", encoding="utf-8")
    return counts


def main() -> int:
    total = dict(seg=0, end=0, jmps=0, jmpf=0, jmpnear=0, dot=0, lockmov=0,
                 wordptr=0, cszero=0, dbmnem=0)
    for name in MODULES:
        c = port_file(name)
        for k in total:
            total[k] += c[k]
        print(f"  {name:20s} -> {name.replace('.asm', '_uasm.asm'):26s} "
              f"segdecl:-{c['seg']} end:-{c['end']} jmps:{c['jmps']} "
              f"jmpf:{c['jmpf']} jmpnear:{c['jmpnear']} dotaddr:{c['dot']} "
              f"lockmov:{c['lockmov']} wordptr:{c['wordptr']} "
              f"cszero:{c['cszero']} dbmnem:{c['dbmnem']}")
    # Master-filen skrives deterministisk (se MASTER-templatet) sa
    # pipelinen kan genopbygge den hvis filen gaar tabt.
    includes = "\n".join(f"        INCLUDE {m.replace('.asm', '_uasm.asm')}"
                         for m in MODULES)
    (HERE / "bootrom_uasm.asm").write_text(
        MASTER.format(includes=includes), encoding="utf-8")
    print(f"Totalt: {total['seg']} segdecl droppet, {total['end']} END droppet, "
          f"{total['jmps']} JMPS, {total['jmpf']} JMPF, "
          f"{total['jmpnear']} JMP->JMP NEAR PTR, {total['dot']} .addr->[addr], "
          f"{total['lockmov']} LOCK MOV native, {total['wordptr']} WORD PTR tvunget, "
          f"{total['cszero']} CS:[reg]->+ZERO_DISP, "
          f"{total['dbmnem']} DB->mnemonic native")
    return 0


if __name__ == "__main__":
    sys.exit(main())