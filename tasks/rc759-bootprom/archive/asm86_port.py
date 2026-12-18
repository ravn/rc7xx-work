#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Port den haanddekodede RC759 boot-PROM-listen til DR ASM86 1.1-dialekt.

FORMAL: faa DR ASM86 (CP/M-86, koerer under emu2) til at godkende dekodningen
UDEN FEJL, saaN .H86'en kan dekodes og sammenlignes byte for byte med PROM'en.
Det er den starkeste uafhengige oracle vi kan faa: assemblerens EGEN indkoder
skal reproducere PROM-byterne. verify_asm_coverage.py tjekker kun hvad ASM'en
*paastaar* (DB/DW-tekst vs ROM); denne oracle tjekker hvad ASM86 *producerer*.

ALT nedenfor er maalt mod den rigtige assembler (tools/asm86_run.py + probe-
korpus i scratch/tmp/bp-probe3/); intet er gaettet. Reglerne er nummereret
R1-R12, hver anfort med den probe der beviser den.

  R1  SEGMENT/ENDS/ASSUME/LABEL/ALIGN/DUP/DD/HIGH/LOW/SHORT/FAR PTR afvises
      (ERROR 10/1/20, maalt i p1/p5/p8) -> ASM86 1.1 er en FLAD, ABSOLUT
      assembler. Derfor: hvert segment oversettes til ORG paa flad ROM-offset.
  R2  Bare tal er DECIMALT i ASM86 (IN AL,21 -> E415, maalt i p9). Dekodningen
      skriver hex uden suffiks (MOV BP,9000 med bytes BD 00 90, maalt). Derfor
      faar alle numeriske token i operand-position 0...h-form.
  R3  Minneoperand SKAL vaere  seg:SIZE PTR disp[reg]  (maalt i p9/p10).
      Parentes om et variabelnavn er ulovligt (MOV [VAR],AX -> ERROR 8); uden
      parentes er det OK (MOV VAR,AX -> 2EA30000). Displacement SKAL foran
      registrerne (DI+01h -> ERROR 8; 01h[DI] -> 894501).
  R4  Tom streng DB '' -> ERROR 20 (maalt i p9) -> slettes.
  R5  PUSHA/POPA er 80186-opsaetninger ASM86 ikke kender (ERROR 1, maalt i
      dekodningen) -> DB 060h / DB 061h.
  R6  Dobbelte anfoerelsestegn afvises (ERROR 20, maalt paa hello.a86) -> '.
  R7  EQU kan ikke referere fremad (ERROR 10/15, maalt i p10) -> alle
      EQU-vaerdier folder vi i Python og udskriver som tal.
  R8  TIMES/ALIGN findes ikke -> slaas op med maalte adresser fra dekodningens
      egen ; [XXXX]-kommentar (daekningen er verificeret af
      verify_asm_coverage.py: 99.91 %, 0 afvigelser).
  R9  DD findes ikke -> DW lav, hoej.
  R10 Far-hop (JMPF/CALLF seg:label) findes ikke (ERROR 7/10, maalt i p9)
      -> DB 0EAh/09Ah + DW offset, segment.
  R11 Label som VAERDI (DW label, OFFSET label) -> tal; label som SPRINGE-MAAL
      -> symbolisk (assembleren beregner relativ offset selv; JZ maalt til 740D).
  R12 Ikke-ROM-segmenter (RAM_0000) skriver ikke PROM-byter -> springes over,
      men deres labels bliver EQU-konstanter saaN kode der refererer dem kan
      loeses.

BRUG:
  python3 tools/asm86_port.py                  # skriv flad kilde + rapport
  python3 tools/asm86_port.py --vis 40         # udskriv de foerste linjer
  python3 tasks/rc759-bootprom/tools/asm86_run.py scratch/tmp/bp-port/rc759boo.asm
"""

import argparse
import os
import re
import sys
from pathlib import Path

HER = os.path.dirname(os.path.abspath(__file__))
ROD = os.path.dirname(HER)
KILDE = os.path.join(ROD, "rc759_bootloader_v2.1.asm")
UD = os.path.abspath(os.path.join(ROD, "..", "..", "scratch", "tmp", "bp-port"))

# Segmentbasis for PROM'en: flad offset = (segment - F800h) * 16. Maalt: data
# F800h -> 0000h, kode FB84h -> 3840h, reset-stub FFF8h -> 7F80h (+ORG 8 = 7F88h),
# reset-vektor FFFFh -> 7FF0h. Alle fire stemmer med filens egen overskrift.
PROM_SEG = 0xF800
PROM_STOERRELSE = 0x8000

REG = set("AX BX CX DX SP BP SI DI AL AH BL BH CL CH DL DH ES CS SS DS IP".split())
REG_8 = set("AL AH BL BH CL CH DL DH".split())
BRANCHE_OPS = set(("JMP JMPS JMPN JMPF CALL CALLF JC JNC JE JZ JNE JNZ JA JAE JB JBE "
                  "JG JGE JL JLE JP JNP JO JNO JCXZ LOOP LOOPE LOOPNE LOOPZ LOOPNZ").split())
PRAEFIKS = {"LOCK", "REP", "REPE", "REPNE", "REPZ", "NEPZ"}

RE_KOMMENTAR = re.compile(r"^(\s*)([%;])(.*)$")
RE_EQ = re.compile(r"^([A-Za-z_][A-Za-z0-9_]*)\s*EQU\s+(.+?)\s*$", re.I)
RE_SEG = re.compile(r"^(?:([A-Za-z_][A-Za-z0-9_]*)\s+)?SEGMENT\s+([A-Za-z_][A-Za-z0-9_]*)(?:\s+AT\s+(\S+))?\s*$", re.I)
RE_ENDS = re.compile(r"^(?:([A-Za-z_][A-Za-z0-9_]*)\s+)?ENDS\s*$", re.I)
RE_ORG = re.compile(r"^ORG\s+(\S+)\s*$", re.I)
RE_LABEL_ALENE = re.compile(r"^([A-Za-z_][A-Za-z0-9_]*):\s*$")
RE_LABEL_STAT = re.compile(r"^([A-Za-z_][A-Za-z0-9_]*):\s*(\S.*)$")
RE_INCLUDE = re.compile(r"^%?INCLUDE\s+[\"']?([A-Za-z0-9_.\-]+)[\"']?\s*$", re.I)


def cpm83(navn):
    """CP/M 8.3-filnavn: fjern ikke-alfanumeriske, begraens stamme til 8 og endelse til 3."""
    p = Path(navn)
    stamme  = re.sub(r"[^0-9A-Za-z]", "", p.stem).upper()[:8] or "INKL"
    endelse = re.sub(r"[^0-9A-Za-z]", "", p.suffix.lstrip(".")).upper()[:3] or "INC"
    return f"{stamme}.{endelse}".lower()
RE_TIMES = re.compile(r"^TIMES\s+(\S+)\s+(DB|DW|DD)\s+(.+?)\s*$", re.I)
RE_ALIGN = re.compile(r"^ALIGN\s+(\S+)(?:\s*,\s*(DB|DW)\s+(\S+))?\s*$", re.I)
RE_DATA = re.compile(r"^(DB|DW|DD)\b\s*(.*)$", re.I)
RE_ADRESSE = re.compile(r"\[\s*([0-9A-Fa-f]{2,5})\s*(?::|h\]|\])")
# Dekoderens blokkhovud over DATA-omraade: "; --- namn: skildring (262Dh - 264Bh) ---"
RE_BLOKKHODELSE = re.compile(
    r"^;\s*---\s*([A-Za-z_?@][\w?@]*)\s*:.*?\(\s*([0-9A-Fa-f]{1,5})h\s*-\s*([0-9A-Fa-f]{1,5})h\s*\)")
RE_TAL_TOKEN = re.compile(r"^[+-]?[0-9][0-9A-Fa-f]*$")
# Hex-token uden suffiks der ligner et ord ('F838', 'BE'); kendte symboler og
# registre sluges foer dette tjek.
RE_BARE_HEX = re.compile(r"^[0-9A-Fa-f]{1,4}$")


def laes(sti):
    with open(sti, "rb") as f:
        return f.read().decode("utf-8", "replace").replace("\r\n", "\n").split("\n")


def udenfor_streng(linje, fun, *arg):
    """Koer 'fun' paa en token uden for anfoerelsestegn. Bruges overalt hvor vi
    omskriver tal/labels, saa strengbogstaver (DB 'AB') aldrig roeres."""
    ud = []
    i = 0
    n = len(linje)
    while i < n:
        c = linje[i]
        if c == "'":
            j = i + 1
            while j < n and linje[j] != "'":
                j += 1
            ud.append(linje[i:j + 1])
            i = j + 1
        else:
            j = i
            while j < n and linje[j] != "'":
                j += 1
            ud.append(fun(linje[i:j], *arg))
            i = j
    return "".join(ud)


def del_kommentar(linje):
    """Split foerste ';' uden for strenge. Kommandoer kan indeholde ';' i
    kommentaren ('; Intel 82730 ... ; [0024: BA 40 02]'), saa adressen skal
    findes i HELE linjen, ikke i kodestumpen."""
    i = 0
    while i < len(linje):
        if linje[i] == "'":
            i += 1
            while i < len(linje) and linje[i] != "'":
                i += 1
        elif linje[i] == ";":
            return linje[:i], linje[i:]
        i += 1
    return linje, ""


def adresse(linje):
    """Adresse som dekodningen selv oplyser i ; [XXXX]-kommentaren. Ved flere
    kandidater tages den SIDSTE (instruktioner slutter med ; [0119: E9 00 00])."""
    k = RE_ADRESSE.findall(linje)
    if not k:
        return None
    return int(k[-1], 16)


def tal(udtryk, ekv):
    """Evaluer et assemblerudtryk i Python (R7). Returnerer int eller None."""
    t = udtryk.strip().rstrip(",")
    if not t:
        return None
    def hexskift(m):
        return str(int(m.group(1), 16))
    t = re.sub(r"([0-9][0-9A-Fa-f]*)[hH]", hexskift, t)
    t = re.sub(r"\bSHR\b", ">>", t, flags=re.I)
    t = re.sub(r"\bSHL\b", "<<", t, flags=re.I)
    t = re.sub(r"\bMOD\b", "%", t, flags=re.I)
    t = re.sub(r"\bNOT\b", "~", t, flags=re.I)
    # Bitvise operatorer MA vaere bitvise: 'AND'->'and' (Python logisk) gir gal
    # verdi og dessuten tegn som ikke er i tillatt-listen nedenfor
    # ('ROM_CODE_OFFSET EQU ((ROM_DATA_SIZE_BYTES + 15) & ~15)' blei da None).
    t = re.sub(r"\bAND\b", "&", t, flags=re.I)
    t = re.sub(r"\bOR\b", "|", t, flags=re.I)
    t = re.sub(r"\bXOR\b", "^", t, flags=re.I)
    t = re.sub(r"\b([A-Za-z_][A-Za-z0-9_]*)\b",
               lambda m: str(ekv[m.group(1)]) if m.group(1) in ekv else m.group(1), t)
    if not re.match(r"^[0-9+\-*/%()&|^<>~x a-fA-F]+$", t):
        return None
    try:
        return eval(t, {"__builtins__": {}}, {}) & 0xFFFFFFFF  # noqa: S307 - lukket udtryk
    except Exception:
        return None


def hexform(v, bredde=4):
    return "0%0*Xh" % (bredde, v & 0xFFFF if bredde == 4 else v)


def inkluder(linjer, rod):
    """Konverter %include til ASM86 INCLUDE med 8.3-navn.

    ASM86 understotter INCLUDE (§3.5 i manualen). Vi konverterer NASM's
    %include til ASM86's INCLUDE i stedet for at ekspandere inline — det
    giver en laesbar .a86 der afspejler den originale modul-struktur.
    """
    ud = []
    for l in linjer:
        k, _ = del_kommentar(l)
        m = RE_INCLUDE.match(k.strip())
        if m:
            fn  = m.group(1)
            p   = os.path.join(rod, fn)
            n83 = cpm83(fn)
            if os.path.exists(p):
                ud.append("    INCLUDE %s" % n83)
            else:
                ud.append("; [port] UDELADT: manglende include %s" % fn)
            continue
        ud.append(l)
    return ud


def folder_equ(linjer):
    """Forste pass:find alle EQU og beregn dem numerisk (R7). Korer til
    fixedpunkt fordi nogle EQU refererer en anden EQU."""
    ekv = {}
    ra = {}
    for l in linjer:
        k, _ = del_kommentar(l)
        m = RE_EQ.match(k.strip())
        if m:
            ra.setdefault(m.group(1).upper(), m.group(2).strip())
    for _ in range(12):
        for n, u in ra.items():
            if n in ekv:
                continue
            v = tal(u, ekv)
            if v is not None:
                ekv[n] = v
        if len(ekv) == len(ra):
            break
    return ekv


def klassificer_stoerrelse(operand, anden):
    """Hvad vejer minneoperanden? Dekodningen skriver BYTE/WORD eksplicit hvor
    det khevaentigt; ellers kan bredden aflaeses paa en registeroperanden."""
    m = re.match(r"^(BYTE|WORD)(\s+PTR)?\s+(.*)$", operand.strip(), re.I)
    if m:
        return m.group(1).upper(), m.group(3).strip()
    if anden:
        a = anden.strip().upper()
        if a in REG_8:
            return "BYTE", operand.strip()
        if a in REG:
            return "WORD", operand.strip()
    return None, operand.strip()


def minneoperand(indhold, stoerrelse, ekv, labels, variabler):
    """R3: omskriv [SEG:REG+disp] / [SYM] til den form ASM86 godkender.

    Eksempel (maalt fra dekodningen, linje 10051):
        indhold='ES:BX+01', stoerrelse='BYTE'  ->  'ES:BYTE PTR 01h[BX]'
    ASM86-indkoderen giver det 26 C6 47 01, identicalt med PROM-byterne.

    R13 (maalt p14/p16): i minne-posision.accepterer ASM86 kun
      - en ERKLAERET variabel (DB/DW-navn): 'CMP BYTE PTR TAB, 1' -> 2E 80 3E 01 00 01
      - et tal med punktum:                  'MOV AL, .0100h'     -> A0 00 01
    Almindelige labels ('MOV AL, LBL') og punktum-foran-label ('.LBL') gives E7/E8,
    saa alt der ikke er en DB/DW-variabel slaas op til tal og faar praefikset '.'.
    """
    t = indhold.strip()
    t = t.strip("[]").strip()
    override = ""
    m = re.match(r"^(ES|CS|DS|SS)\s*:\s*(.*)$", t, re.I)
    if m:
        override = m.group(1).upper()
        t = m.group(2).strip()
    t = udenfor_streng(t, lambda s: s)
    if not any(ch in t for ch in "[]"):
        dele = [p.strip() for p in t.split("+")] if "+" in t else [t]
    else:
        dele = [p.strip() for p in re.sub(r"[\[\]]", "", t).split("+")]
    dele = [d for d in dele if d]
    reg = []
    disp = 0
    fast = []
    for d in dele:
        if d.upper() in REG and d.upper() not in ("ES", "CS", "DS", "SS"):
            reg.append(d.upper())
        elif RE_TAL_TOKEN.match(d):
            disp += int(d, 16)
        else:
            fast.append(tal_token(d, ekv, labels))
    if reg:
        # Der ma ALDRIG sta et symbol i klammerne naar basen er et register.
        # ASM86 kan ikke skrive [SI+<label>], og tidligere versioner smed
        # symbolet stille: `IDIV WORD [CS:SI+decimal_divisor_table]` (annotert
        # 2E F7 BC 7F 03) blev 2E F7 BC 00 00 — gal kode uden varsel. Nu: None,
        # saa sætningen gaar paa DB-form fra annotasjonen i stedet.
        # Et symbol i klammerne mens basen er et register giver E8 (maalt p14/p16),
        # saa det slaas op til TAL og skrives FORAN klammerne -- manualens
        # `1[bx+si]`-form (s.69).  Maalt p20, PROM F3BD3:
        #   IDIV CS:WORD PTR 037Fh[SI]   ->  2E F7 BC 7F 03  (byte-eksakt)
        #   IDIV CS:WORD PTR [SI+037Fh]  ->  ERROR NO 8 ILLEGAL INSTRUCTION OPERANDS
        # Uloseligt symbol (fl=None) gir None -> setninga fell tilbake paa DB.
        for p in fast:
            v = tal_token(p, ekv, labels)
            if not re.match(r"^0[0-9A-Fa-f]+h$", v):
                return None          # uloest -> setninga fell tilbake paa DB
            disp += int(v.rstrip("hH"), 16)
        ind = "+".join(reg)
        if disp:
            ind = "%s[%s]" % (hexform(disp), ind)
        else:
            ind = "[%s]" % ind
    else:
        # Ingen registre = direkte adressering.  Kun DB/DW-variabler maaelles som
        # symbol; alt andet skal vaere tal med punktum (se R13-dokumentationen).
        dele = []
        for p in fast:
            if p.upper().lstrip(".") in variabler:
                dele.append(p.lstrip("."))
                if disp:
                    dele[-1] += "+" + hexform(disp)
                    disp = 0
                continue
            v = tal_token(p, ekv, labels)
            if v.lower().endswith("h"):
                dele.append("." + hexform((int(v.rstrip("hH"), 16) + disp) & 0xFFFF))
                disp = 0
            else:
                dele.append(p)
        ind = "+".join(dele)
        if not dele:
            # Kun en displacement (fx 'WORD [CS:0F86]'):  ellers blir 'ind'
            # til '+0F86h', som ASM86 avviser med ERROR 8.
            ind = "." + hexform(disp)
            disp = 0
        if disp:
            ind = "%s+%s" % (ind, hexform(disp))
    forelse = ""
    if override:
        forelse += override + ":"
    if stoerrelse:
        forelse += stoerrelse + " PTR "
    return forelse + ind


def tal_token(tok, ekv, labels):
    """R2/R11: etiketter som vaerdier bliver til tal; bare hex-tal faar suffiks."""
    t = tok.strip()
    if not t:
        return t
    if t.upper() in ekv:
        # Bevar EQU-navn som symbol; ASM86 loser det via sin EQU-tabel.
        return t
    if t.upper() in labels:
        fl, seg = labels[t.upper()]
        if fl is None:
            return t
        return hexform(fl & 0xFFFF)
    if RE_TAL_TOKEN.match(t):
        v = int(t.lstrip("+-"), 16)
        if t.startswith("-"):
            v = -v                     # hexform gir 16-bits to-komplement
        return hexform(v)
    # Dekodningen udelader suffikset paa hex-tal, ogsaa dem der starter med A-F
    # ('MOV AX, F838' -> ROM B8 38 F8).  Maalt: ASM86 kraever 0...h.
    if RE_BARE_HEX.match(t):
        return hexform(int(t, 16))
    return t


def normaliser_tal(tekst, ekv, labels, label_tal=False):
    """Værdipladser: tal skal ha 0-praefix og h-suffiks, og EQU-/label-navne
    skal faest som tal (ASM86 kender dem ikke — de blev slettet i porten).

    Kodenavne (erklærede DB/DW-variable) og prik-tal (.0012h) er vernet:
    lookbehind afviser token efter '.' og 'h', og en erklaret variabel staar
    ikke i ekv/labels.  Uden denne folding bliver 'MOV DX, io_ppi_portb'
    staaoende som et udefineret symbol (173 x ERROR 10).

    label_tal=True folder OGSAA label-navne til tal.  Det bruges KUN i
    DATA-erklæringer (DW): laa vi ASM86 selv beregne 'DW isr_default_trap',
    faar vi location counter-verdien — etter 'ORG 3840h' det flade tallet
    42F5h, mens PROM vil ha det segmentinterne 0AB5h (maalt: heile IVT-tabellen
    86 byte gale).  I instruksjonar ma labelen halde seg som symbol, for hopp
    til eit tal er ulovleg ('CALL 003ACh' gir ERROR 7)."""
    def fold(s):
        s = re.sub(r"(?<![A-Za-z0-9_?@.])([+-]?[0-9A-Fa-f]{1,5})(?![A-Za-z0-9_h])",
                   lambda m: tal_token(m.group(1), ekv, labels), s)
        # Hopp til eit tal er ulovleg i ASM86, så i instruksjonar ma namnet
        # sta att som symbol; i DATA er talet både lovleg og det PROM vil ha.
        tabell = labels if label_tal else {}
        return re.sub(r"(?<![A-Za-z0-9_.?@])([A-Za-z_][A-Za-z0-9_]*)(?![A-Za-z0-9_])",
                      lambda m: tal_token(m.group(1), ekv, tabell), s)
    return udenfor_streng(tekst, fold)


def del_operander(operand):
    """Split paa en kommaer uden for parenteser og strenge."""
    ud = []
    dybde = 0
    buf = ""
    i = 0
    while i < len(operand):
        c = operand[i]
        if c == "'":
            j = i + 1
            while j < len(operand) and operand[j] != "'":
                j += 1
            buf += operand[i:j + 1]
            i = j + 1
            continue
        if c in "[(":
            dybde += 1
        elif c in "])":
            dybde -= 1
        if c == "," and dybde == 0:
            ud.append(buf.strip())
            buf = ""
            i += 1
            continue
        buf += c
        i += 1
    if buf.strip():
        ud.append(buf.strip())
    return ud


RE_ANT = re.compile(r"\[\s*([0-9A-Fa-f]{1,5})\s*:\s*([0-9A-Fa-f ]+?)\s*\]")

# MODRM-reg-felt-kodar.  Målt (p18): ASM86 set den FØRSTE operanden i reg-feltet,
# Intel/8086 set den siste (`TEST DL, AL` -> ASM86 84 D0, Intel 84 C2).  For
# symmetriske instruks (TEST/XCHG) er begge stavingar semantisk like, så vi
# vel den som treffer PROM-byta.
KODE_8 = {"AL": 0, "CL": 1, "DL": 2, "BL": 3, "AH": 4, "CH": 5, "DH": 6, "BH": 7}
KODE_16 = {"AX": 0, "CX": 1, "DX": 2, "BX": 3, "SP": 4, "BP": 5, "SI": 6, "DI": 7}
SYMMETRISK = {"TEST": (0x84, 0x85), "XCHG": (0x86, 0x87)}


def symmetrisk_rekkjefoelge(m, nye, kom, fl, taeller):
    """Vel operandrekkjefølgje som treffer PROM sin modrm for symmetriske instruks.

    Worked example (målt, PROM 0x4A70): dekodninga skriv `TEST DL, AL` med
    annotasjon 84 C2.  C2 = mod 11, reg-felt 000 = AL, rm 010 = DL.  ASM86
    plasserer FØRSTE operand i reg-feltet, så tekst må vere `TEST AL, DL`
    (prøve p19 gav 84 C2).  Samme regel for `TEST BX, CX` med PROM 85 D9:
    reg-felt 011 = BX = første operand allereie -> ingen bytte.
    """
    op = SYMMETRISK.get(m)
    if not op or len(nye) != 2:
        return
    a, b = nye[0].strip().upper(), nye[1].strip().upper()
    tabell = KODE_8 if (a in KODE_8 and b in KODE_8) else KODE_16
    if a not in tabell or b not in tabell:
        return
    byte = annotasjon_byte(kom, fl)
    if not byte or len(byte) < 2 or byte[0] not in op:
        return
    modrm = byte[1]
    if (modrm & 0xC0) != 0xC0:
        return                       # minneoperand: ingen garanti for symmetri
    regfelt = (modrm >> 3) & 7
    rm = modrm & 7
    if regfelt != tabell[a] and rm == tabell[a] and regfelt == tabell[b]:
        nye[0], nye[1] = b, a
        taeller("%s operand-bytt (modrm)" % m)


def se_flad_adresse(kom, fl):
    """Gjer om dekodningens ; [OFFSET: byte]-annotasjonar til ; [F<flat>: byte].

    Dekodningen skriv adressa segmentinternt (DATA 0000h-, CODE 0000h-, reset-
    stubb 0000h-), så same tal kan tyda tre ulike stader i PROM.  Vi reknar om
    med segmentbasen (flat = (seg - F800h)*16 + ORG + offset) og får eintydige
    PROM-adressar.  Orakelet slår difor direkte opp i PROM- og .H86-bileta utan
    å kjenna segmenta.  Returner None om inget talbart annotasjon finst.
    """
    delar = []
    for m in RE_ANT.finditer(kom or ""):
        byte = m.group(2).split()
        if not byte:
            continue
        flat = fl + int(m.group(1), 16)
        if not 0 <= flat < PROM_STOERRELSE:
            return None
        delar.append("[F%04X: %s]" % (flat, " ".join(x.upper() for x in byte)))
    if not delar:
        return None
    return "; " + " ".join(delar)


def annotasjon_byte(kom, fl):
    """PROM-bytene for nuværende sætning, ud fra dekodningens ; [OFFSET: ..].

    Annotasjonen er dekodningens egen afskrift af PROM — den er derfor vores
    kilde naar ASM86 ikke magter en operand (maalt p18: `CALL WORD [DI]` giver
    FF 55 02, ikke FF 95 00 00; `CALL ES:WORD PTR [DI]` giver 26 FF 15). Der
    slaa vi op i byte direkte i stedet for at lade ASM86 gætte. Returner None
    hvis annotaton mangler eller lander uden for PROM — aldrig stille tavshed.
    """
    byte = []
    for m in RE_ANT.finditer(kom or ""):
        flat = fl + int(m.group(1), 16)
        if not 0 <= flat < PROM_STOERRELSE:
            return None
        byte.extend(int(x, 16) for x in m.group(2).split())
    return byte or None


def db_linjer(byte, merke):
    """DB-form af PROM-byte, 8 pr. linje. merke fortlaerer hvorfor ASM86 ikke encodete."""
    delar = ["    DB  " + ", ".join("0%02Xh" % b for b in byte[i:i + 8])
             for i in range(0, len(byte), 8)]
    if len(delar) == 1:
        delar[0] += "  ; %s" % merke
    return delar


def hop_asm86_form(mne, ops, ekv, labels, variabler):
    """ASM86-vennlig tekst for eit hop med minneoperand, eller None.

    Worked example (PROM FB84:299D, flat 061DD): dekodinga seier
    `CALL WORD [CS:BX+diag_test_handler_vector_table]`; variablen laugst til
    2935h og setninga blir `CALL CS:WORD PTR 2935h[BX]` — ASM86 gir
    2E FF 97 35 29, identisk med PROM (maalt p22).

    Vaer merksam paa at talet MA sta FORAN klammene; `WORD PTR [BX+2935h]`
    gir ERROR NO 8 (maalt p20).  For fjern-variantane (JMPF/CALLF) ma
    operanden vaere ein DWORD-pekar; ASM86 har ingen /3:/5-form med register
    i klammene (ERROR 7), saa da returnerar vi None og setninga fell
    tilbake paa DB-form.
    """
    if not ops:
        return None
    op = ops[0]
    stoerrelse, k = klassificer_stoerrelse(op, ops[1] if len(ops) == 2 else None)
    mm = re.search(r"\[([^\]]*)\]", k)
    if not mm:
        return None
    indhold = mm.group(1)
    med_reg = re.search(r"\b(BX|BP|SI|DI)\b", indhold, re.I)
    if mne in ("JMPF", "CALLF"):
        if med_reg:
            return None
        stoerrelse = "DWORD"
    else:
        stoerrelse = stoerrelse or "WORD"
    return minneoperand(indhold, stoerrelse, ekv, labels, variabler)


def db_utan_asm86(kom, fl, ventet, namn, grunn, taeller, telling):
    """DB-form for ein instruksjon ASM86 ikkje kan skrive.

    PROM-byta fraa annotasjonen styrast — `ventet` er berre ein kontroll, ikkje
    kjelda.  Worked example (flat 061DD-naering): `POPA` har kodinga 61h; er
    annotasjonen noko anna kopierer vi annotasjonen og tel avviket, slik at
    porten aldri kan shyde unna ei endra dekodning.
    """
    byte = annotasjon_byte(kom, fl)
    if byte is None:
        byte = ventet
    elif byte != ventet:
        taeller("%s: annotasjon %s skil fraa Forventet %s"
                % (namn, " ".join("%02X" % b for b in byte),
                   " ".join("%02X" % b for b in ventet)))
    taeller(telling)
    return db_linjer(byte, "%s: %s" % (namn, grunn))


def omskriv_instruktion(mne, operand, praef, ekv, labels, taeller, variabler,
                        kom=None, fl=0):
    """Returnerer liste af output-linjer (flere ved DB-fyld for far-hop)."""
    m = mne.upper()
    if m == "JMPN":
        m = "JMP"
        taeller("JMPN->JMP")
    if m == "PUSHA":
        return db_utan_asm86(kom, fl, [0x60], "PUSHA",
                             "80186-instruksjon; ASM86 (8086) kjenner han ikkje "
                             "— ERROR NO 1 (maalt p21)", taeller, "PUSHA->DB 060h")
    if m == "POPA":
        return db_utan_asm86(kom, fl, [0x61], "POPA",
                             "80186-instruksjon; ASM86 (8086) kjenner han ikkje "
                             "— ERROR NO 1 (maalt p21)", taeller, "POPA->DB 061h")
    ops = del_operander(operand)
    if m == "XLAT" and not ops:
        return db_utan_asm86(
            kom, fl, [0xD7], "XLAT",
            "`XLAT` aleine gir ERROR NO 7 og `XLAT BYTE PTR BX+AL` ERROR NO 8 "
            "(maalt p17/p21); ASM86s eiga listing viser likevel korrekt 0D7h for "
            "den siste formen, men felet taler imot å bruke han",
            taeller, "XLAT->DB 0D7h")
    if m in BRANCHE_OPS and any("[" in op for op in ops):
        # Maalt p22/p24/p25: ASM86 magter vel minne-indirekte hop, men berre
        # i former vi foerast forkasta (FF-gruppen er /2=CALL, /4=JMP, /5=JMPF,
        # krydstjekka mot capstone 5.0.7 — Intels /3:/5-namngjeving er ikkje
        # det ASM86 brukar):
        #     CALL CS:WORD PTR 2935h[BX]  -> 2E FF 97 35 29   (tal FORAN klammer)
        #     CALL ES:WORD PTR 262Dh[DI]  -> 26 FF 95 2D 26
        #     JMPF ES:DWORD PTR .4B79h    -> 26 FF 2E 79 4B   (DWORD PTR = fjern)
        #     JMPF DWORD PTR .001Ah       -> FF 2E 1A 00
        # `JMPF WORD PTR [BX]`, `JMP DWORD PTR [..]` og `JMPF [SI]` gir ERROR 7/8/21,
        # saa slike ma framleis i DB-form fraa annotasjonen.
        ny = hop_asm86_form(m, ops, ekv, labels, variabler)
        if ny:
            taeller("hop ->ASM86-form")
            return ["    %-8s %s" % (m, ny)]
        byte = annotasjon_byte(kom, fl)
        if byte:
            taeller("hop [reg]->DB (PROM)")
            return db_linjer(byte, "ASM86 magter ikke denne hop-formen (p22/p24)")
        taeller("hop [reg] UUDKAET utan annotasjon")
        return ["; [port] UUDKAET hop med klammer: %s %s" % (m, operand)]
    if m in ("JMPF", "CALLF"):
        # R10: EA/DD + DW off, seg.  Maalt: JMPF FFF8:label med [0001: EA 08 00 F8 FF]
        op = ops[0] if ops else ""
        mm = re.match(r"^(\S+?)\s*:\s*(\S+)$", op)
        if not mm:
            taeller("JMPF/CALLF UUDKAET")
            return ["; [port] UUDKAET far-hop: %s %s" % (m, operand)]
        seg = tal(mm.group(1), ekv)
        offn = tal_token(mm.group(2), ekv, labels)
        off = int(offn.rstrip("hH"), 16) if offn.lower().endswith("h") else None
        # Aldri stille 0: eit uloyst offset/segment ville gale vidt bort hoppen
        # utan at nokon såg det.  PROM-byta fraa annotasjonen er entydige;
        # elles ma setninga meldast som UUDKAET.
        if off is None or seg is None:
            byte = annotasjon_byte(kom, fl)
            if byte:
                taeller("%s->DB (PROM, uloyst operand)" % m)
                return db_linjer(byte, "ASM86 magter ikkje direkte fjern-hop "
                                       "— ERROR NO 7 for både `seg:off` og "
                                       "`seg, off` (maalt p21)")
            taeller("%s UUDKAET uloyst operand" % m)
            return ["; [port] UUDKAET %s %s (offset=%r segment=%r)"
                    % (m, operand, off, seg)]
        taeller("%s->DB" % m)
        return ["    DB  0%sh" % ("EA" if m == "JMPF" else "9A"),
                "    DW  %s, %s" % (hexform(off), hexform(seg))]
    nye = []
    for i, op in enumerate(ops):
        anden = ops[1 - i] if len(ops) == 2 else None
        stoerrelse = None
        k = op
        if "[" in op:
            stoerrelse, k = klassificer_stoerrelse(op, anden)
            if m == "LDS":
                # LDS antasaa ord-operand; ASM86 nekter stoerrelsesnoekkelord.
                # Maalt: 'LDS BX, WORD PTR 00016h[BP]' gir ERROR 7, men
                # 'LDS BX, 00016h[BP]' gir C5 5E 16 (probe bp-probe-lds).
                stoerrelse = None
            mm = re.search(r"\[([^\]]*)\]", k)
            if mm:
                ny = minneoperand(mm.group(1), stoerrelse, ekv, labels, variabler)
                if ny is None:
                    # Minneoperand ASM86 ikke kan skrive. PROM-byterne fra
                    # annotasjonen er entydige; ellers staar den som UUDKAET.
                    byte = annotasjon_byte(kom, fl)
                    if byte:
                        taeller("minneoperand ->DB (PROM)")
                        return db_linjer(byte, "ASM86 kan ikke skrive operanden")
                    taeller("minneoperand UUDKAET")
                    return ["; [port] UUDKAET minneoperand: %s %s" % (m, operand)]
                k = k[:mm.start()] + ny + k[mm.end():]
            taeller("minneoperand omskrevet")
        symbolic = m in BRANCHE_OPS and "[" not in op and i > 0
        if symbolic:
            k = normaliser_tal(k, {}, {})
        else:
            k = normaliser_tal(k, ekv, labels)
        nye.append(k)
    # Maalt (p17): 'MOV DI, label' gir ERROR 7.  LOSNA ER IKKJE OFFSET: målt
    # (p18) gir 'MOV DI, OFFSET lbl' labelens LOCATION-COUNTER-verdi, og etter
    # 'ORG 3840h' blir det 3840+off — PROM vil ha off.  Vi slår opp talet sjølv
    # (labels[] har allereie den segmentinterne adressen) og skriv det som
    # umiddelbarverdi; 'MOV BX, 0100h' er lovleg (målt p18).
    if m == "MOV" and len(nye) == 2:
        dest, kilde = nye[0].strip().upper(), nye[1].strip()
        if (dest in REG and dest not in REG_8 and dest not in ("ES", "CS", "DS", "SS")
                and re.match(r"^[A-Za-z_][A-Za-z0-9_]*$", kilde)
                and not kilde.upper().startswith("OFFSET")
                and kilde.upper() in labels and kilde.upper() not in REG):
            verdi = tal_token(kilde, ekv, labels)
            if verdi.lower().endswith("h"):
                nye[1] = verdi
                taeller("MOV->tall-verdi (label)")
            else:
                nye[1] = "OFFSET " + kilde
                taeller("MOV->OFFSET label")
    # TEST/XCHG: ASM86 si operandrekkjefølgje er motsett av Intel (målt p18/p19);
    # PROM-byta avgjer kva veg vi skriv dei.
    symmetrisk_rekkjefoelge(m, nye, kom, fl, taeller)
    linje = "    %s %s" % (m.ljust(8), ", ".join(nye)) if nye else "    %s" % m
    if praef:
        linje = "    %s %s" % (praef, linje.strip())
    return [linje.rstrip()]


def port(kilde, vis=0):
    linjer = inkluder(laes(kilde), os.path.dirname(kilde))
    ekv = folder_equ(linjer)
    labels = {}
    # Navne der er ERKLAERET med DB/DW.  Kun saadanne kan bruges som minneoperand
    # uden punktum (maalt p16: 'MOV AL, TAB' OK, 'MOV AL, LBL' -> E7).
    variabler = set()
    # Telet tidleg — førstelet brukar det òg (label-ankring i blokkhovud).
    taelling = {}

    def taeller(what):
        taelling[what] = taelling.get(what, 0) + 1

    def blokkadresse(linjer, i, navn):
        """Adresse fraa dekodningens eige blokkhovud rett over ein DATA-label:

            ; --- diag_test_jump_table: Tabel over ... (262Dh - 264Bh) ---

        Worked example: `diag_test_jump_table` (linje 595) fekk 2374h av den
        drivende teljaren — DW-linjene i tabellen har inga adresse-lapp, saa
        verken `adresse()` eller nabo-statementet kunne ankre.  Hovudet seier
        262Dh, og PROM-byta [14CB: 26 FF 95 2D 26] (CALL ES:[DI+262Dh])
        stadfestar 262Dh.  Utan dette hoppar porten tilbake til det drivande
        talet, som oraklet straks tar.
        """
        j = i - 1
        while j >= 0:
            t = linjer[j].strip()
            if not t:
                j -= 1
                continue
            m = RE_BLOKKHODELSE.match(t)
            if m and m.group(1).upper() == navn:
                return int(m.group(2), 16)
            return None
        return None

    def naeste_statement(lst, j):
        while j < len(lst):
            kk, _ = del_kommentar(lst[j])
            kk = kk.strip()
            if kk:
                return kk, j
            j += 1
        return None, None

    # ---- forstepass: segmenter, ORG, label-adresser --------------------
    def stoerrelse_paalinerie(l):
        '''Instruktionslaengde som dekodningen selv oplyser i byte-dumpen.'''
        m = re.search(r"\[\s*[0-9A-Fa-f]{2,5}\s*:\s*([0-9A-Fa-f ]+)]", l)
        if m:
            return len(m.group(1).split())
        return None

    def db_dal_stoerrelse(ks):
        md = RE_DATA.match(ks)
        if not md:
            mt = RE_TIMES.match(ks)
            if mt:
                n = tal(mt.group(1), ekv) or 0
                return n * (1 if mt.group(2).upper() == "DB" else 2)
            return None
        typ = md.group(1).upper()
        dele = [d.strip() for d in del_operander(md.group(2))]
        if typ == "DD":
            return 4 * max(1, len(dele))
        if typ == "DB":
            # Strengliteraler i DB bidrager med deres tegnlaengde (ikke 1 byte).
            # Uden dette driver `loeb` med 1 pr. streng, saa efterfoelgende labels
            # i fx str_boot_media_menu (320Bh..) faar forkerte DW-adresser.
            total = 0
            for d in dele:
                if len(d) >= 2 and d[0] == "'" and d[-1] == "'":
                    total += len(d[1:-1].replace("''", "'"))
                else:
                    total += 1
            return max(1, total)
        return 2 * max(1, len(dele))

    seg = PROM_SEG
    loeb = 0
    i = 0
    while i < len(linjer):
        k, _ = del_kommentar(linjer[i])
        k = k.strip()
        m = RE_SEG.match(k)
        if m:
            b = tal(m.group(3), ekv) if m.group(3) else seg
            seg = b if b is not None else seg
            i += 1
            continue
        m = RE_ENDS.match(k)
        if m:
            i += 1
            continue
        m = RE_ORG.match(k)
        if m:
            v = tal(m.group(1), ekv)
            if v is not None:
                loeb = v
            i += 1
            continue
        m = RE_LABEL_ALENE.match(k)
        if m:
            navn = m.group(1).upper()
            a = adresse(linjer[i])
            if a is None:
                # DATA-labelar har ingen adresse-lapp paa seg eller paa
                # naeste statement (DW-ane er utan).  Dekoderens blokkhovud
                # rett over har den målte startadressen; bruk han før den
                # drivande teljaren — elles får tabellen eit tal som oraklet
                # tar (diag_test_jump_table: 2374h mot rette 262Dh).
                a = blokkadresse(linjer, i, navn)
                if a is not None:
                    taeller("label ankret i blokhoved")
                    loeb = a
            if a is None:
                # Labelen staar paa sin egen linje uden adresse-lap. Tag den
                # adresse-lap dekodningen saetter paa *næste* statement — den er
                # maalt eksakt (coverage-oraklet: 0 afvigelser) og undgik den
                # drivende tæller (isr_default_trap blev 42F5h i stedet for
                # 0AB5h, og hele IVT-tabellen gal med 3840h).
                ns, ni = naeste_statement(linjer, i + 1)
                if ns is not None:
                    a = adresse(linjer[ni])
                    if a is not None:
                        loeb = a   # hold tæller i sync med maalt adresse
            labels.setdefault(navn, (a if a is not None else loeb, seg))
            # Foelger en DB/DW-erklaering paa naeste statement-linje, bliver labellet
            # en variabel-erklaering i output (R13) og skal kjennes som sådan.
            ns, _ni = naeste_statement(linjer, i + 1)
            if ns and RE_DATA.match(ns) and 0 <= (seg - PROM_SEG) * 16 < PROM_STOERRELSE:
                variabler.add(navn)
            i += 1
            continue
        m = RE_LABEL_STAT.match(k)
        if m:
            navn = m.group(1).upper()
            a = adresse(linjer[i])
            labels.setdefault(navn, (a if a is not None else loeb, seg))
            s = stoerrelse_paalinerie(linjer[i]) or db_dal_stoerrelse(m.group(2).strip())
            if s:
                loeb = (a if a is not None else loeb) + s
            if RE_DATA.match(m.group(2).strip()) and 0 <= (seg - PROM_SEG) * 16 < PROM_STOERRELSE:
                variabler.add(navn)
            i += 1
            continue
        a = adresse(linjer[i])
        if a is not None:
            # Baade instruktions- og DATA-stoerrelse maales; en DATA-linje med
            # offset-annotation maa stadig framrykkje loeb med DB-bytelengden.
            s = stoerrelse_paalinerie(linjer[i]) or db_dal_stoerrelse(k) or 0
            loeb = a + s
        else:
            s = db_dal_stoerrelse(k)
            if s:
                loeb += s
        i += 1
    ukendte = sorted(n for n, v in labels.items() if v[0] is None)
    labels = {n: v for n, v in labels.items() if v[0] is not None}

    # ---- hovedpass ------------------------------------------------------
    ud = []
    rom_backed = True
    fl = 0                              # flat PROM-adresse for noverande segment
    ud_equ_navne: set = set()           # undgaa dobbelt-output af samme EQU
    i = 0
    while i < len(linjer):
        orig = linjer[i]
        k, kom = del_kommentar(orig)
        ks = k.strip()
        if not ks:
            stripped = orig.strip()
            if not stripped:
                ud.append("")
            elif stripped.startswith(";"):
                ud.append(stripped)  # kommentar-linje: bevar som den er
            else:
                ud.append("; " + stripped)
            i += 1
            continue
        if ks.startswith(";"):
            ud.append(ks)
            i += 1
            continue
        if ks.startswith("%"):
            ud.append("; " + ks)
            i += 1
            continue
        m = RE_SEG.match(ks)
        if m:
            b = tal(m.group(3), ekv) if m.group(3) else None
            seg = b if b is not None else seg
            fl = (seg - PROM_SEG) * 16
            rom_backed = 0 <= fl < PROM_STOERRELSE
            taeller("SEGMENT fjernet")
            if rom_backed:
                seg_type = "DSEG" if "DATA" in m.group(2).upper() else "CSEG"
                ud.append("; [port] SEGMENT %s AT %s -> flad %04Xh (%s)" % (m.group(2), m.group(3), fl, seg_type))
                ud.append("    %s %s" % (seg_type, hexform(fl)))
                ud.append("    ORG  %s" % hexform(fl))
            else:
                ud.append("; [port] SEGMENT %s AT %s er ikke ROM (flad %d) -> springes over" %
                          (m.group(2), m.group(3), fl))
            i += 1
            continue
        m = RE_ENDS.match(ks)
        if m:
            taeller("ENDS fjernet")
            i += 1
            continue
        if not rom_backed:
            ml = RE_LABEL_STAT.match(ks) or RE_LABEL_ALENE.match(ks)
            if ml:
                navn = ml.group(1).upper()
                v = labels.get(navn, (None, seg))[0]
                ud.append("%s EQU %s" % (navn.lower(), hexform(v & 0xFFFF if v is not None else 0)))
            else:
                # EQU-definitioner i ikke-ROM-sektioner (IO-porte, hardware-
                # konstanter) skal ogsaa outputtes saa de kan bruges i koden.
                meq = RE_EQ.match(ks)
                if meq and meq.group(1).upper() not in ud_equ_navne:
                    v = ekv.get(meq.group(1).upper())
                    if v is not None:
                        ud.append("%s EQU %s" % (meq.group(1), hexform(v)))
                        ud_equ_navne.add(meq.group(1).upper())
            i += 1
            continue
        m = RE_EQ.match(ks)
        if m:
            v = ekv.get(m.group(1).upper())
            if v is None:
                taeller("EQU uden vaerdi")
                ud.append("; [port] EQU uden vaerdi: " + ks)
            elif m.group(1).upper() not in ud_equ_navne:
                ud.append("%s EQU %s" % (m.group(1), hexform(v)))
                ud_equ_navne.add(m.group(1).upper())
            i += 1
            continue
        m = RE_ORG.match(ks)
        if m:
            v = tal(m.group(1), ekv)
            if v is None:
                v2 = tal_token(m.group(1), ekv, labels)
                v = int(v2.rstrip("hH"), 16) if v2.lower().endswith("h") else None
            if v is None:
                taeller("ORG uklar")
                ud.append("; [port] ORG uklar: " + ks)
            else:
                # Annotasjonen i dekodninga er segmentabsolutt (allereie inkl.
                # ORG), så flat-adressen er berre segmentbasis — ellers teljes
                # ORG dobbelt (målt: reset-stubben vart stempla F7F90 i staden
                # for F7F88, og vector-tabellen i DATA feil med same).
                fl = (seg - PROM_SEG) * 16
                ud.append("    ORG %s" % hexform((fl + v) & 0xFFFF))
                taeller("ORG fladgjort")
            i += 1
            continue
        m = RE_ALIGN.match(ks)
        if m:
            # R8: antal padding-byter tages fra dekodningens egen adresseseddel.
            grad = tal(m.group(1), ekv) or 16
            fyld = m.group(3) or "0FFh"
            a = None
            j = i - 1
            while j >= 0 and a is None:
                a = adresse(linjer[j])
                j -= 1
            n = 0
            # Adresseseddel i kommentaren, fx '(0383Ch - 0383Fh)'.  1-5 heks-siffer:
            # dekodningen skriver 0383Ch (med indledende null), ikke 383Ch.
            rng = re.search(r"([0-9A-Fa-f]{1,5})h?\s*-\s*([0-9A-Fa-f]{1,5})h", kom)
            if rng:
                n = int(rng.group(2), 16) - int(rng.group(1), 16) + 1
            elif a is not None:
                n = (-((seg - PROM_SEG) * 16 + a)) % grad
            taeller("ALIGN -> %d x DB" % n)
            for d in range(0, n, 8):
                hold = ", ".join([fyld] * min(8, n - d))
                ud.append("    DB  %s" % hold)
            i += 1
            continue
        m = RE_TIMES.match(ks)
        if m:
            n = tal(m.group(1), ekv)
            if n is None:
                taeller("TIMES uklar")
                ud.append("; [port] TIMES uklar: " + ks)
                i += 1
                continue
            typ = m.group(2).upper()
            ind = m.group(3)
            taeller("TIMES -> %d x %s" % (n, typ))
            per = 8 if typ == "DB" else 4
            for d in range(0, n, per):
                hold = ", ".join([ind] * min(per, n - d))
                ud.append("    %s  %s" % (typ, hold))
            i += 1
            continue
        ml = RE_LABEL_ALENE.match(ks)
        if ml:
            ud.append(ml.group(1) + ":")
            i += 1
            continue
        ml = RE_LABEL_STAT.match(ks)
        if ml:
            # Label og statement paa samme linje ('var_x: TIMES 4 DB 0'): labellet
            # skrives alene, og statementet genbehandles som sin egen linje - ellers
            # springes TIMES/ALIGN/EQU-grenene over (maalt: TIMES forble uopdrullet).
            ud.append(ml.group(1) + ":")
            rest = orig.split(":", 1)[1] if ":" in orig else orig
            linjer[i] = " " * 8 + rest.lstrip()
            continue
        md = RE_DATA.match(ks)
        if md:
            typ = md.group(1).upper()
            ind = md.group(2)
            # Et label umiddelbart for en DB/DW blir til en ERKLAERET variabel
            # ('TAB DB 1,2'), for ASM86 ikke godtek labellet som minneoperand (p16).
            fornavn = None
            if ud:
                mlab = re.match(r"^([A-Za-z_][A-Za-z0-9_]*):$", ud[-1])
                if mlab and mlab.group(1).upper() in variabler:
                    fornavn = mlab.group(1)
                    ud.pop()
            if typ == "DD":
                # R9: DD findes ikke i ASM86 (maalt ERROR 20) -> to DW.
                dele = del_operander(ind)
                nye = []
                for d in dele:
                    v = tal(d, ekv)
                    v2 = tal_token(d, ekv, {k.upper(): val for k, val in labels.items() if val})
                    if v is None and v2.lower().endswith("h"):
                        v = int(v2.rstrip("hH"), 16)
                    if v is None:
                        taeller("DD uklar")
                        nye.append("; [port] DD uklar: " + d)
                    else:
                        nye.append("%s, %s" % (hexform(v & 0xFFFF), hexform((v >> 16) & 0xFFFF)))
                taeller("DD -> DW")
                for nr, d in enumerate(nye):
                    if d.startswith(";"):
                        ud.append(d)
                    elif nr == 0 and fornavn:
                        ud.append("%s DW  %s" % (fornavn, d))
                    else:
                        ud.append("    DW  " + d)
                i += 1
                continue
            ind = udenfor_streng(ind, lambda s: re.sub(r"\b''\b", "", s))
            # Tømte streng-item ('' ) er ulovlige i ASM86: ERROR 20 ILLEGAL
            # EXPRESSION ELEMENT, og gir i tillegg ERROR 0 ILLEGAL FIRST ITEM.
            # Ein tom streng bidreg 0 byte, så å droppa han er byte-nøytralt.
            delte = [d for d in del_operander(ind) if d.strip() not in ("''", '""')]
            ind = ", ".join(delte)
            ind = re.sub(r",\s*,", ",", ind).strip().strip(",")
            if not ind:
                taeller("tom DB/-DW slettet")
                i += 1
                continue
            ind = normaliser_tal(ind, ekv, labels, True)
            ind = ind.replace('"', "'")
            linje = "%s %s  %s" % (fornavn.ljust(4) if fornavn else "   ", typ, ind)
            # Bevar inline kommentar (feltbeskrivelse, adresse) — men IKKE rene
            # scanline-bitmap-moenstre (.; #. 8 chars): de fremgaar allerede af
            # den samlede bitmap-blok over glyph/tegn-headeren.
            if kom:
                kom_s = kom.strip()
                import re as _re
                er_bitmap = bool(_re.match(r'^;\s*[.#]{6,8}\s*$', kom_s))
                if kom_s and not er_bitmap and not any(c in kom_s for c in ('"',)):
                    linje = linje.rstrip() + "  " + kom_s
            ud.append(linje)
            i += 1
            continue
        mp = re.match(r"^(LOCK|REP|REPE|REPNE|REPZ|NEPZ)\s+(\S+)\s*(.*)$", ks, re.I)
        if mp:
            praef, mne, operand = mp.group(1).upper(), mp.group(2), mp.group(3)
        else:
            mi = re.match(r"^([A-Za-z][A-Za-z0-9_]*)\s*(.*)$", ks)
            if not mi:
                taeller("ingen mneonic: " + ks[:20])
                ud.append("; [port] " + ks)
                i += 1
                continue
            praef, mne, operand = "", mi.group(1), mi.group(2)
        nye = omskriv_instruktion(mne, operand, praef, ekv,
                                  labels, taeller, variabler, kom, fl)
        # Byte-annotationen fra dekodningen følger med første output-linje, med
        # adressen skrevet om til FLAD PROM-adresse (segmentbase + offset).
        # asm86_stmt_diff.py bruger den som orakel: ASM86s egne maskinbyte SKAL
        # være identiske med annotationen for hver eneste sætning. Uden den har
        # oraklet intet at måle imod (maalt: 10 af 15529 linjer overlevede).
        if kom and nye and "; [" in kom:
            fast = se_flad_adresse(kom, fl)
            if fast:
                nye[0] = nye[0].rstrip() + "  " + fast
                taeller("annotasjon teken med")
        ud.extend(nye)
        i += 1

    # ASM86 kraever et END-direktiv (dekodningen har intet): uden faar vi
    # ERROR 0 ILLEGAL FIRST ITEM helt til sidst i filen. Maalt (p17): 'END
    # start' giver ERROR 6 GARBAGE AT END OF LINE, saa direktivet skal sta uden
    # operand — startadressen finder vi under alle omstændigheder i .H86-posterne.
    ud.append("        END")
    taeller("END tilfoejet")

    if vis:
        for l in ud[:vis]:
            print(l)
    return ud, taelling, ukendte, ekv


def hoved():
    ap = argparse.ArgumentParser()
    ap.add_argument("kilde", nargs="?", default=KILDE)
    ap.add_argument("--vis", type=int, default=0)
    ap.add_argument("--output", default="rc759boo.asm",
                    help="outputfilnavn under scratch/tmp/bp-port/ "
                         "(default rc759boo.asm = v4.3; v6.0 bruker rc750v60.asm)")
    a = ap.parse_args()
    os.makedirs(UD, exist_ok=True)
    ud, taelling, ukendte, ekv = port(a.kilde, a.vis)
    maalt = os.path.join(UD, a.output)
    with open(maalt, "wb") as f:
        f.write("\n".join(ud).encode("utf-8"))
    # Kopiér .inc-filer til output-mappen saa asm86_run.py kan finde dem
    import shutil
    kilde_dir = os.path.dirname(os.path.abspath(a.kilde))
    for inc in sorted(Path(kilde_dir).glob("*.inc")):
        shutil.copy(inc, os.path.join(UD, inc.name))
    print("=== PORT ===")
    print("  kilde:   %s" % a.kilde)
    print("  output:  %s  (%d linjer)" % (maalt, len(ud)))
    for k in sorted(taelling, key=lambda x: -taelling[x]):
        print("  %5d  %s" % (taelling[k], k))
    if ukendte:
        print("  labels uden maalt adresse (%d): %s" % (len(ukendte), ", ".join(ukendte[:12])))
    print("  EQU foldt: %d/%d" % (len(ekv), len([1 for l in laes(a.kilde) if RE_EQ.match(del_kommentar(l)[0].strip())])))


if __name__ == "__main__":
    hoved()
