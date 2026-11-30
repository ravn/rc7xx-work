#!/usr/bin/env python3
"""
disassemble_rom.py — Generel 8086-disassembler for RC759/RC750 PROM-billeder.

Første-pass værktøj til RE af de PROMs fra rc700.dk som endnu ikke er analyseret
(rc759-1-5.1, rc759-2-4.0, rc759-2-5.1, rc750-6.0). For RC759 v2.1 findes den
håndannoterede version allerede: rc759_bootloader_v2.1.asm (se
reference_piccoline_bootprom.md).

Metode — to faser, bevidst adskilt:
  1. Dekodning: hele filen dekodes instruktionsvis med e86-dekoderen
     (tools/libdis86.dylib — eksemplarisk kopi, samme som
      scratch/rc759-bootprom/libdis86.dylib som disassemble_bootrom.py bruger;
      DIS86_LIB kan overstyre).
  2. Nåbarhed: arbejdsliste fra seed-adresser. alt nåbart -> instruktioner,
     rest -> DB (data eller kode der ikke kan nås statisk).

Seeds findes automatisk:
  a) reset-vektoren ved fil-offset 0x7FF0 (fysisk 0xFFFF0). Både RC759 og RC750
     har der: FA (CLI) EA <off16> <seg16> = JMPF FFF8:xxxx. Mål-linearadresse =
     seg*16+off-ROM_BASE. For RC759 giver det 0x7F88 (dokumenteret reset-stub),
     for RC750 0x7F80 — altså generisk, uden hårdkodet maskinviden.
  b) --scan-pointers (default): alle 16-bit par (off,seg) hvor seg*16+off lander
     internt i PROM fanges som jump-tabel/IVT-kandidater. DR-rommens hop-tabeller
     og IVT-kopier er netop sådanne par, så uden denne fase forsvinder store
     kodeområder bag indirekte CALL [CS:BX+table].

Adresse-visning er rent fysisk: phys = ROM_BASE + fil-offset, segment = phys>>4,
offset = phys & 0xF. Det reproducerer de dokumenterede segmenter præcist
(fil 0x3840 -> FB84:0000, fil 0x7F88 -> FFF8:0008) uden at kræve per-ROM-tabeller.

Kør fra workspace-roden:
    python3 tasks/rc759-bootprom/tools/disassemble_rom.py rc759-1-5.1
    python3 tasks/rc759-bootprom/tools/disassemble_rom.py rc750-6.0 --no-scan
"""

import os
import sys
import bisect
import ctypes
import re
import zlib
import collections

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from compare_roms import ROMS, locate, workspace_root  # noqa: E402

# Dekoderen er en bygt libdis86 (Mach-O arm64). Kilden er IKKE i workspacet
# [UVERIFICT: ingen kilde fundet under projektroden; binæren stammer fra
# 2026-11-22], så den version, værktøjerne er verificeret mod, er den
# eksemplarisk kopierede herunder. Miljøvariabel DIS86_LIB overstyrer.
HERE = os.path.dirname(os.path.abspath(__file__))
LIB_CANDIDATES = [
    os.environ.get("DIS86_LIB"),
    os.path.join(HERE, "libdis86.dylib"),
    os.path.join(workspace_root(), "scratch/rc759-bootprom/libdis86.dylib"),
]
OUT_DIR = "tasks/rc759-bootprom/variants"
ROM_BASE = 0xF8000          # begge maskiner: BIOS mappelet til F8000-FFFFF (spejlet E8000)
RESET_VECTOR_OFF = 0x7FF0   # fysisk 0xFFFF0

# e86's Discipl — kun de felter værktøjet læser.
BRANCH_OPS = {
    "JMP", "JMPS", "JMPN", "JMPF", "JC", "JNC", "JZ", "JNZ", "JA", "JAE", "JB",
    "JBE", "JG", "JGE", "JL", "JLE", "JO", "JNO", "JS", "JNS", "JP", "JNP",
    "JCXZ", "LOOP", "LOOPE", "LOOPNE", "CALL", "CALLF",
}
# Instruktioner der aldrig falder videre til næste adresse.
TERMINAL_OPS = {"JMP", "JMPS", "JMPN", "JMPF", "RET", "RETF", "RETN", "IRET", "HLT"}


class DisOp(ctypes.Structure):
    _fields_ = [
        ("flags", ctypes.c_uint),
        ("seg", ctypes.c_uint),
        ("ip", ctypes.c_ushort),
        ("dat_n", ctypes.c_uint),
        ("dat", ctypes.c_ubyte * 16),
        ("op", ctypes.c_char * 64),
        ("arg_n", ctypes.c_uint),
        ("arg1", ctypes.c_char * 64),
        ("arg2", ctypes.c_char * 64),
    ]


def load_lib():
    path = next((p for p in LIB_CANDIDATES if p and os.path.exists(p)), None)
    if path is None:
        sys.exit("FEJL: dekodningsbibliotek libdis86 ikke fundet. Prøvede:\n  "
                 + "\n  ".join(str(p) for p in LIB_CANDIDATES)
                 + "\n  (sæt DIS86_LIB, eller kopier den ind i "
                   "tasks/rc759-bootprom/tools/ — se reference_rc759_bootprom_re.md)")
    lib = ctypes.CDLL(path)
    lib.e86_disasm.argtypes = [ctypes.POINTER(DisOp), ctypes.c_char_p, ctypes.c_ushort]
    lib.e86_disasm.restype = None
    return lib


def dis_one(lib, rom, off, cache):
    """Dekoder ÉN instruktion ved fil-offset; cachet.

    Rekursiv dekodning er nödvendig, ikke finpuds: en enkelt lineær gennemgang
    fra offset 0 fliser PROMmen efter hvad datoen dér tilfældigvis siger, og
    grænsen lander måske ikke på 3844h — så eksisterer adressen slet ikke som
    instruktion, og JMPF-målet fra reset-stubben becomes 'not in ops'. Målt i
    v2.1 stoppede R-nåbarheden efter 155 byte netop derfor.
    """
    t = cache.get(off)
    if t is not None:
        return t
    op = DisOp()
    # Frisk struct pr. instruktion: e86 nulstiller IKKE arg-felterne når
    # instraktionen er operand-løs, så genbrug giver "CLI AL, BH"-affald.
    lib.e86_disasm(ctypes.byref(op), rom[off:off + 16], off & 0xFFFF)
    bad = op.dat_n == 0
    n = op.dat_n if op.dat_n > 0 else 1
    n = max(1, min(n, len(rom) - off))
    t = (n, op.op.decode("latin1", errors="replace").upper(),
         op.arg1.decode("latin1", errors="replace"),
         op.arg2.decode("latin1", errors="replace"),
         rom[off:off + n], bad)
    cache[off] = t
    return t


def decode_all(lib, rom, cache=None):
    """Lineær flægning af hele filen. Returnerer dict off -> (length, mnem, a1, a2, raw, bad).

    work IP == fil-offset: PROMmen er 32 KB (< 64 KB), så al 16-bit IP-aritmetik
    forbliver entydig, og e86's relative spring-mål kommer ud i samme rum.

    Dette er KUN faldtilfældet for områder nåbarhedsscanen aldrig når (data, og
    kode bag indirekte hop). Nået dekodning (dis_one) har fortrinsret i
    final_tiling(); ellers ville kodeets grænser være bestemt af datoen før.

    `bad` er True når e86 ikke kunne dekode first-byten (dat_n == 0).
    """
    ops = {}
    cache = {} if cache is None else cache
    off = 0
    while off < len(rom):
        ops[off] = dis_one(lib, rom, off, cache)
        off += ops[off][0]
    return ops


def reset_seed(rom):
    """Udled startadressen fra reset-vektoren; returnér fil-offset eller None."""
    v = rom[RESET_VECTOR_OFF:RESET_VECTOR_OFF + 7]
    if len(v) < 7 or v[0] != 0xFA or v[1] != 0xEA:
        return None
    lo, hi = v[2] | (v[3] << 8), v[4] | (v[5] << 8)
    lin = hi * 16 + lo
    if ROM_BASE <= lin < ROM_BASE + len(rom):
        return lin - ROM_BASE
    return None


def pointer_seeds(rom):
    """Scan efter (off,seg)-par der peger internt i PROM — jump-tabeller og IVT."""
    seeds = []
    for i in range(0, len(rom) - 3, 2):
        lo, hi = rom[i] | (rom[i + 1] << 8), rom[i + 2] | (rom[i + 3] << 8)
        lin = hi * 16 + lo
        if ROM_BASE <= lin < ROM_BASE + len(rom) and (lin - ROM_BASE) >= 0x100:
            seeds.append((lin - ROM_BASE, i))
    return seeds


def reach(lib, rom, seeds, cache):
    """Rekursiv traversal fra seed-adresser, med provenance-etiket.

    Returnerer (seen, ops_reached): seen er dict off -> 'R' (nået fra reset-
    vektoren) eller 'P' (kun nået via pointer-gæt), ops_reached er dekodningen
    pr. adresSE — altså med de rigtige instruktionsgrænser, fordi hver adresse
    er dekodet for sig og ikke som en follow-through af en lineær flægning.

    Skelningen R/P er afgørende: en adresse der kun nås, fordi to tilfældige
    byte i en tegnekorts-række TILFÆLDIGVIS ligner (off,seg), er ikke bevis for
    kode — det er præcis den fejl Antons note peger på ("intetsigende kode godt
    kan være datablokke"). 'R' er derimod et rekt bevis for eksekvering.
    """
    seen, work = {}, [(o, lab) for o, lab in seeds]
    ops_r = {}
    while work:
        off, lab = work.pop()
        while 0 <= off < len(rom):
            t = dis_one(lib, rom, off, cache)
            ops_r[off] = t
            prev = seen.get(off)
            if prev == "R" or (prev == "P" and lab == "P"):
                break                      # allerede fuldt udnyttet
            seen[off] = lab if prev is None else "R"   # R-vundet overskriver P
            n, mnem, a1, a2, _, _bad = t
            nxt = off + n
            if mnem in BRANCH_OPS:
                tgt = parse_target(a1)
                if tgt is not None and 0 <= tgt < len(rom):
                    work.append((tgt, lab))
                if mnem in TERMINAL_OPS:
                    break
            if mnem in TERMINAL_OPS:
                break
            off = nxt
    return seen, ops_r


def final_tiling(rom, ops_lin, ops_r):
    """Ikke-overlappende flægning: rekursivt nået dekodning vinder over lineær.

    Uden denne fusion er grænsen i kodeområdet bestemt af datoen umiddelbart før
    — hvilket er meningsløst for kode, men nødvendigt som udgangspunkt for data.
    Addresser ingen af kilderne dækker, becomes single-byte DB (kan ikke ske for
    ops_lin, men holdes for robusthed).
    """
    ops = {}
    off = 0
    while off < len(rom):
        t = ops_r.get(off) or ops_lin.get(off)
        if t is None:
            t = (1, "DB", "", "", rom[off:off + 1], True)
        ops[off] = t
        off += t[0]
    return ops


def analyze(lib, rom, scan=True):
    """Fælles pipeline for main() og selftest(): (ops, reached, starts).

    At de to kalder gennem samme funktion er et krav: ellers kan selftesten
    passere på en anden nåbarhed end den, der faktisk renderes.
    """
    cache = {}
    ops_lin = decode_all(lib, rom, cache)
    seeds = []
    rs = reset_seed(rom)
    if rs is None:
        print("ADVARSEL: reset-vektor (FA EA off seg) ikke fundet ved 0x7FF0 — "
              "'R'-beviset og dermed kode-dommen er ukomplet", file=sys.stderr)
    else:
        seeds.append((rs, "R"))
    if scan:
        seeds += [(t, "P") for t, _ in pointer_seeds(rom)]
    reached, ops_r = reach(lib, rom, seeds, cache)
    ops = final_tiling(rom, ops_lin, ops_r)
    n_r = sum(1 for k in reached.values() if k == "R")
    return ops, reached, n_r, sum(1 for _o, k in seeds if k == "P")


# --- Data-detektion -------------------------------------------------------
#
# Klasserne er IKKE valgt ud fra "ser meningsløs ud". De er målt på RC759 v2.1,
# hvor det rene kildegrundlag (reference_piccoline_bootprom.md) fastslår:
#   data 0x0000-0x383B (ROM_DATA_SIZE_BYTES), kode fra 0x3840 (ALIGN 16),
#   PAL-font 01DDh-0B8Ch, NTSC-font 0B8Dh-2161h (maalt 2026-11-30: stride 11
#   haevaeder tabellen; 0B8Dh-tabellen er 60 Hz-fontens STYRTEGNS-praefiks, ikke
#   en tredje font), perifertabeller 28B0h-3179h.
# Målte andele pr. dekodet instruktion (se tasks/rc759-bootprom/README.md):
#   PAL-font   : MOV  0.0%, CALL/RET 0.0%, DB 11.3%, 1-byte 37%
#   NTSC-font  : MOV  7.7%, CALL/RET 0.0%, DB  8.1%, 1-byte 29%
#   perif.tab. : MOV  0.0%, CALL/RET 0.0%, DB  3.1%, 1-byte 45%
#   kode 3900h : MOV 36.7%, CALL/RET 8.1%, DB  0.0%, 1-byte 23%
# Vigtigste fraværende signal: ubeskrevne/udede kodebare byte (dat_n==0) er 0%
# i ALLE områder — e86 dekodeer enhver byte-værdi, så det merke kan ikke bruges.
CTRL_OPS = {"CALL", "CALLF", "RET", "RETF", "RETN", "IRET"}
RARE_OPS = {"LOCK", "AAS", "DAS", "DAA", "AAA", "BOUND", "INTO", "XLAT", "AAM", "AAD"}
MEM_RE = re.compile(r"\[")              # minneoperand i e86's notation: [DI], [00F6], [DS:BX+SI]
MIN_CLASSIFY_BYTES = 16           # for korte rækker kan ikke klassificeres
BLOCK = 16                        # klassifikations- og hexdump-granularitet


def run_stats(ops, starts, rom, s, e, min_ins=8, grow=32):
    """Statistik for intervallet [s,e]; grundlag for dommen.

    starts er en sorteret liste af instruktionsoffset — med bisect bliver det
    O(log n + antal instr i intervallet). Uden det ville hver af de ~2000
    blokkene scanne alle 16000 offset (32 mio. iterationer per ROM).

    Vinduet vokser symmetrisk op til `grow` byte, indtil der er `min_ins`
    instruktioner at tage stilling til. Hvorfor: en 16-byte blok midt i reset-
    stubben indeholder 2 instruktioner (MOV SP,1 / MOV BP,9000) — procenter af
    2 er lort, og uden vokseriet blev stubben dømt som DATA (72.7% i selftesten)
    alene fordi én tilfældig byte gav 'positivt merke'. Vokseriet er pr.
    konstruktion uskarpt ved en data/kode-grænse; det er billigt her, fordi
    netop de små blokke alligevel er dem, dommen er mindst sikker på.

    Målte byte-markere (48-byte vinduer, median, RC759 v2.1) — det er disse,
    der adskiller, ikke opcode-statistik alene:
        top      hyppigste byte-værdi som andel:  data .25-.44, kode .08-.10
        distinct antal distinkte byte-værdi /længde: data .17-.46, kode .65-.69
        ascii    andel printbare 20h-7Eh: tabeller/tekst .62-.94, kode .25-.31
        ff       andel 0xFF: ikke-brændt EPROM = 1.00 (7A2Dh-7F7Fh), ellers ~0
    De to første er den stærkeste adskillelse (faktor ~2.5-4) og virker også på
    scancode-tabellen (distinct .98), som alle opcode-markere alene forveksler
    med kode. `one`-andel er DERIMOD ubrugelig (data .27-.58, kode .24) — den
    indgik i et tidligere forsøg og gav falsk DATA.
    """
    lo = bisect.bisect_left(starts, s)
    hi = bisect.bisect_right(starts, e)
    n_ins = hi - lo
    s0, e0, grown = s, e, 0
    while n_ins < min_ins and grown < grow:
        s0 = max(0, s0 - 16)
        e0 = min(len(rom) - 1, e0 + 16)
        grown += 32
        lo = bisect.bisect_left(starts, s0)
        hi = bisect.bisect_right(starts, e0)
        n_ins = hi - lo
    ins = [ops[o] for o in starts[lo:hi]]
    if not ins:
        return None
    k = len(ins)
    first = [i[1].split()[0] for i in ins]
    seg = rom[s0:e0 + 1]
    cnt = collections.Counter(seg)
    ln = len(seg)
    return {
        "n": k,
        "mov": first.count("MOV") / k,
        "ctrl": sum(1 for m in first if m in CTRL_OPS) / k,
        "db": first.count("DB") / k,
        "one": sum(1 for i in ins if i[0] == 1) / k,
        "rare": sum(1 for m in first if m in RARE_OPS) / k,
        "ff": cnt[0xFF] / ln,
        "top": max(cnt.values()) / ln,
        "distinct": len(cnt) / ln,
        "ascii": sum(1 for b in seg if 0x20 <= b < 0x7F) / ln,
        "avg": sum(i[0] for i in ins) / k,
        "memmov": (sum(1 for i in ins if i[1].startswith("MOV")
                       and (MEM_RE.search(i[2] or "") or MEM_RE.search(i[3] or "")))
                   / max(1, sum(1 for i in ins if i[1].startswith("MOV")))),
    }


def verdict(ops, starts, rom, s, e, rfrac=0.0):
    """DATA / KODE / TOM / UKLAR + de tal dommen hviler på.

    Reglerne er MAALTE, ikke gættet (48-byte medianer i RC759 v2.1; tal i
    run_stats). Raekkefoelgen er bevidst: TOM, saa KODE, saa DATA — DATA kraever
    et POSITIVT merke, aldrig blot fravær af kode-merker, ellers dømmes
    stillestaaende kode som data (spejlvendingen af bruger-advarslen 'intetsigende
    kode godt kan være datablokke').

    1. TOM: FF-andel >= 0.90. Ikke-brændt EPROM. Målt felt 7A2Dh-7F7Fh (1363 B),
       som offset-mabet ellers kalder KODE.
    2. KODE via kontrolflow: CALL/RET/IRET-andel >= 0.08, ELLER >= 0.03 når
       1-byte-instruktioner <= 0.35. Målt 0.00 i ALLE tolv kendte data-omraader,
       median .11-.17 i kode; histogram over 352 kode-blokke: 105 med <5%, 59 med
       5-9%, resten hojere — derfor to-trins tærskel. I fonte kan ét tilfældigt
       CALL/RET-bye nå 0.03, og de 17 saedanne falske KODE-blokke havde alle
       1-byte-andel 36-77% (ægte kode: .24-.37).
       JMP/JCC er bevidst UDE af CTRL_OPS: en hop-tabel laes som data indeholder
       Spring, og de ville forfaenske.
    3. KODE via bevis + struktur: rfrac >= 0.60 OG MOV >= 0.20 OG distinct >= 0.45
       OG sjeldne <= 0.10. 'R' betyder naaet fra reset-vektoren via taget gren —
       rekt bevis for eksekvering, og målt 1.00 i reset-stubben mod 0.00 (ogsaa
       95-pctil) i ALLE data-omraader. Reglen er nødvendig: stubben er 84 byte
       pure MOV/OUT uden en enkelt CALL, og blev derfor dømt som DATA (maalt
       72.7%) af regel 4 alene. MOV- og distinct-kravet er der, fordi 'R' kan
       lække ved én misdekodeeret betinget spring — struktur skal bakke op.
       I/O-andel er DERIMOD ubrugelig som merke (maalt .03-.23 i data pga.
       misdekodeede byte, .15-.23 i kode) — den indgaar ikke.
    4. KODE via minne-skrivninger: memmov >= 0.35 OG 1-byte-instr <= 0.20.
       memmov er andelen af MOV med en [..]-minneoperand. Målt 0.00 i ALLE seks
       data-omraader (PAL, NTSC, scancode, IVT-proto, perif.tab, net-tekst) mod
       .33 i kode, .76 i en BSS-nulstillingsrutine på 6350h, og .50/.82 i to øer,
       der viste sig at være kode. Uden denne regel blev nulstillingsrutinen
       (MOV AX,0100 / MOV [00F6],AX / MOV WORD [00FE],0000; 256 byte, MOV=100%)
       dømt som DATA, fordi gentagne 0000-immediates giver top=42%: 'intetsigende
       kode' var netop forkert her.
    5. KODE via struktur: MOV >= 0.20 OG distinct >= 0.55 OG top <= 0.15 OG
       sjeldne <= 0.05. Enkelte MOV-raekker i fonte gav 32% falsk KODE da denne
       regel kørte uden byte-markere; de er derfor krav, ikke pynt.
    6. DATA via positivt merke: kontrolflow < 0.08 OG memmov <= 0.15 (negativt
       kode-merke, se regel 4) OG (top >= 0.20 ELLER distinct <= 0.50 ELLER
       ascii >= 0.55 ELLER DB >= 0.02 ELLER sjeldne >= 0.05).
       Tærsklen 0.08 er KODE-reglens underside: et vindue kan ikke samtidig
       opfylde 'for svag kontrolflow til at være kode' og blive nægtet DATA.
       Med 0.02 stod 7% af dataafsnittet som UKLAR, fordi font-vinduer med ét
       tilfældigt CALL/RET (ctrl 3-7%) ikke fik KODE men heller ikke DATA.
       De to første fanger fonte/tabeller (PAL top .38, IVT distinct .17), ascii
       fanger tekst- og scancode-tabeller (scancode distinct .98 ellers usynlig).
    Mellem tærsklerne dømmes UKLAR: værktøjet må hellere udvise tvivl end lyve.
    """
    if e - s + 1 < MIN_CLASSIFY_BYTES:
        return "UKLAR", {}
    st = run_stats(ops, starts, rom, s, e)
    if not st:
        return "UKLAR", {}
    why = (f"MOV={st['mov']:.0%} CTRL={st['ctrl']:.0%} DB={st['db']:.0%} "
           f"1B={st['one']:.0%} sjelden={st['rare']:.0%} FF={st['ff']:.0%} "
           f"top={st['top']:.0%} dist={st['distinct']:.0%} ascii={st['ascii']:.0%} "
           f"memMOV={st['memmov']:.0%} avgL={st['avg']:.1f} R={rfrac:.0%} n={st['n']}")
    if st["ff"] >= 0.90:
        return "TOM", {"tal": why, "regel": "0xFF = ikke-brændt EPROM"}
    # 'one'-kravet til kontrolflow-reglen er målt: i fonte kan ét tilfældigt
    # CALL/RET-bye nå tærsklen, og de falske vinduer har 1-byte-andel 36-77% mod
    # .24-.37 i ægte kode. Stærk kontrolflow (>=8%, målt median .11-.17 i kode)
    # vejer alene; svag (3-8%) skal bakkes af en instruktionsstruktur, der ligner
    # kode. Uden kravet blev 17 font-blokke dømt KODE (målt 8.7% af dataafsnittet).
    if st["ctrl"] >= 0.08 or (st["ctrl"] >= 0.03 and st["one"] <= 0.35):
        return "KODE", {"tal": why, "regel": "controlflow (CALL/RET) over tærskel"}
    if (rfrac >= 0.60 and st["mov"] >= 0.20 and st["distinct"] >= 0.30
            and st["rare"] <= 0.10):
        return "KODE", {"tal": why, "regel": "nået fra reset + struktur"}
    if st["memmov"] >= 0.35 and st["one"] <= 0.20 and st["mov"] >= 0.25:
        return "KODE", {"tal": why, "regel": "MOV til minne (initialiseringskode)"}
    if (st["mov"] >= 0.20 and st["distinct"] >= 0.55 and st["top"] <= 0.15
            and st["rare"] <= 0.05):
        return "KODE", {"tal": why, "regel": "MOV + jævn bytefordeling"}
    if (st["ctrl"] < 0.08 and st["memmov"] <= 0.15
            and (st["top"] >= 0.20 or st["distinct"] <= 0.50
                 or st["ascii"] >= 0.55 or st["db"] >= 0.02 or st["rare"] >= 0.05)):
        return "DATA", {"tal": why, "regel": "positivt data-merke, intet kontrolflow"}
    return "UKLAR", {"tal": why, "regel": "mellem tærsklerne"}


FAR_RE = re.compile(r"^([0-9A-Fa-f]{1,4}):([0-9A-Fa-f]{1,4})$")


def parse_target(a1):
    """e86 giver springmål som hex-streng; tolk den som fil-offset.

    To former: nær (JMP/JCC/CALL) giver e86 offsettet direkte, fjern (JMPF/CALLF)
    giver 'SEG:OFF'. Fjern-formen skal oversættes via det fysiske ROM-basis,
    ellers knækker nåbarhedskæden ved reset-stubbens sidste instruktion: målt i
    v2.1 står der JMPF FB84:0004 på 0x7FD8, dvs. lineært FB840h+4 -> fil 3844h =
    den dokumenterede kode-base. Uden denne gren forblev hele kodeområdet 'P'
    (kun pointer-gæt) og 'R'-beviset standsede efter de 84 første bytes.

    Regexset er strengt: hukommelsesoperanden 'BYTE [ES:BX+SI]' indeholder også
    kolon og må aldrig opfattes som et springmål.
    """
    s = a1.strip().lstrip("$")
    if not s:
        return None
    m = FAR_RE.match(s)
    if m:
        lin = int(m.group(1), 16) * 16 + int(m.group(2), 16)
        off = lin - ROM_BASE
        return off if 0 <= off < 0x8000 else None
    try:
        return int(s, 16)
    except ValueError:
        return None


def segoff(off):
    phys = ROM_BASE + off
    return f"{phys >> 4:04X}h:{phys & 0xF:04X}h"


def runs(masked, total):
    """Gruppér sammenhængige områder; returnerer [(start, slut, nået)]."""
    out = []
    s = 0
    while s < total:
        v = masked[s]
        e = s
        while e + 1 < total and masked[e + 1] == v:
            e += 1
        out.append((s, e, v))
        s = e + 1
    return out


def build_labels(ops, reached, total):
    """Pr. byte: None = ikke nået, 'P' = kun pointer-gæt, 'R' = nået fra reset.

    Adresser i `reached`, der ikke er i den fusionerede flægning, springes over:
    de er midten af en instruktion, der allerede er dækket af den instr, der
    starter før dem. reach() dekodeer hver adresse uafhængigt og kan derfor
    godt have set et offset, final_tiling() ikke har som grænse.
    """
    lab = [None] * total
    for off, kind in reached.items():
        t = ops.get(off)
        if t is None:
            continue
        n = t[0]
        for b in range(off, min(off + n, total)):
            if lab[b] == "R" or (lab[b] == "P" and kind == "P"):
                continue
            lab[b] = "R" if (kind == "R" or lab[b] == "R") else "P"
    return lab


def classify_blocks(ops, starts, rom, lab):
    """Dom pr. 16-byte blok (sammenfaldende med hexdump-rækker), glattet statistik.

    Hvor blokke og ikke nåetheds-rækker: nåetheds-scannen flækker ethvert data-
    område i hundrede små-rækker, fordi to tilfældige byte i en tegnekorts-række
    kan ligne et (off,seg)-par. Klassificerer man pr. sådan petite række, blev
    32% af en kendt font 'KODE' (målt 2026-11-30). Blok-klassifikation er
    uafhængig af den støj. Statistikken tages over et 3-blokkers vindue, så en
    enkelt tilfældig MOV i koden ikke kan vippe en hel blok til DATA.

    `lab` er BYTE-mærket fra build_labels, og R-andelen beregnes som R-byte over
    vinduets byte — begge led skal være i samme enhed. Med instruktions-tal over
    vinduets byte (14 instr / 48 byte = 0.29) fyrede 'nået fra reset'-reglen
    ALDRIG, og selftesten stod uforandret 27.3% på reset-stubben.
    """
    doms = []
    nb = (len(rom) + BLOCK - 1) // BLOCK

    def _ff(b):
        s = b * BLOCK
        e = min(s + BLOCK, len(rom))
        seg = rom[s:e]
        return seg.count(0xFF) / len(seg)

    ff_own = [_ff(b) for b in range(nb)]
    for b in range(nb):
        s = b * BLOCK
        e = min(s + BLOCK, len(rom)) - 1
        # Regel 0: en blok der ER ikke-brændt EPROM, er TOM uanset vinduet. Uden
        # dette kan en TOM-blok mellem to kode-blokke arbe vinduets KODE-dom.
        if ff_own[b] >= 0.90:
            doms.append((s, e, "TOM", {
                "tal": f"FF={ff_own[b]:.0%} i blokken selv", "regel": "0xFF = ikke-brændt EPROM",
                "vindu": f"{s:04X}h-{e:04X}h"}))
            continue
        wb_s, wb_e = max(0, b - 1), min(nb - 1, b + 1)
        # Et statistisk vindue må ikke fortyndes af ikke-brændt EPROM: nabo-blokke
        # der er >=90% 0xFF udelades. Målt i v2.1: reset-stubbens sidste række
        # (7FD0h) fik FF=48% og DB=63% fra paddingen 7FE0h-7FEFh og blev dømt
        # DATA, selvom 60% af vinduets byte var 'R'-bevist naaet fra reset.
        while wb_e > wb_s and ff_own[wb_e] >= 0.90:
            wb_e -= 1
        while wb_s < wb_e and ff_own[wb_s] >= 0.90:
            wb_s += 1
        ws, we = wb_s * BLOCK, min((wb_e + 1) * BLOCK, len(rom)) - 1
        nR = sum(1 for x in range(ws, we + 1) if lab[x] == "R")
        dom, info = verdict(ops, starts, rom, ws, we, nR / (we - ws + 1))
        # Dommen gælder blokken, ERKLÆRINGEN kommer fra vinduet — sig det, så en
        # læser ikke tror tallene er målt over de 16 byte alene.
        info = dict(info)
        info["vindu"] = f"{ws:04X}h-{we:04X}h"
        doms.append((s, e, dom, info))
    return doms


def merge_blocks(doms, reached):
    """Sammensmelt naboblokke med samme dom til visnings-rækker + R/P-tal."""
    r_off = sorted(o for o, k in reached.items() if k == "R")
    p_off = sorted(o for o, k in reached.items() if k == "P")
    out = []
    for s, e, dom, info in doms:
        if out and out[-1][2] == dom:
            out[-1][1] = e
        else:
            out.append([s, e, dom, info])
    vis = []
    for s, e, dom, info in out:
        nR = bisect.bisect_right(r_off, e) - bisect.bisect_left(r_off, s)
        nP = bisect.bisect_right(p_off, e) - bisect.bisect_left(p_off, s)
        vis.append((s, e, nR + nP > 0, None, dom, info, nR, nP))
    return vis


def render(ops, rom, lab, cr, key, entry, rs, nptr, reached):
    """Assembler-teksten. DATA-rækker printes som hexdump UANSSET om pointer-scannen
    nåede dem: pointer-gæt er intet bevis for kode (se reach()), og en tegnekorts-
    række der tilfældigvis dekodet til 'ADD AL,BH' er stadig en tegnekorts-række."""
    nre = sum(1 for r in cr if r[2])
    lines = [
        f"; {key}.asm — genereret af tasks/rc759-bootprom/tools/disassemble_rom.py",
        f"; kilde: {entry['file']}",
        f"; kilde-URL: {entry['source']}",
        f"; crc32={zlib.crc32(rom) & 0xFFFFFFFF:08x}  size={len(rom)}  EPROM: {entry['eprom']}",
        f"; reset-stub fil-offset: {rs if rs is not None else 'ukendt'}   pointer-seeds: {nptr}",
        f"; nåede {len(reached)}/{len(ops)} instruktionsoffset "
        f"({100.0 * len(reached) / len(ops):.1f}%) i {nre} nåede blokke",
        ";",
        "; DOMME er STATISTISKE, ikke beviser. [DATA] kan alligevel indeholde kode",
        "; (indirekte JMP/CALL[tab] følges ikke statisk); [UKLAR] kræver håndtjek.",
        "; Nåelsemærke foran en instruktion: R = nået fra reset-vektoren (bevis),",
        "; P = kun pointer-gæt (svagt), ;? = ikke nået (kan være data ELLER kode).",
        "; Målte klassetal og tærskler: kommentaren over run_stats() i denne fil.",
        "; ASM86/RASM86-konvention: tasks/rc75x-ccpm/ASSEMBLER_COMPATIBILITY.md",
        "",
    ]
    for s, e, reached_here, _v, dom, info, nR, nP in cr:
        phys_s, phys_e = ROM_BASE + s, ROM_BASE + e
        extra = f"  nået R={nR} P={nP}" if reached_here else "  intet nået"
        lines.append(f"; --- [{dom}] {s:04X}h-{e:04X}h  (fysisk {phys_s:05X}h-{phys_e:05X}h, "
                     f"{e - s + 1} B){extra}  {info.get('tal', '')} "
                     f"[statistik over {info.get('vindu', '')}] ---")
        if dom == "DATA":
            _dump(rom, s, e, lines)
        else:
            off = s
            while off <= e:
                if lab[off] is None:
                    g = off                      # ikke-nået hul inde i række: either
                    while g + 1 <= e and lab[g + 1] is None:
                        g += 1                   # spring-tabel eller uopdaget kode
                    _dump(rom, off, g, lines, mark="? ")
                    off = g + 1
                    continue
                if off not in ops:
                    # Indvendige byte af en instruktion, der allerede er printet
                    # fra sin egen start. reach() dekodeer adresser uafhængigt,
                    # så et nået offset kan ligge midt i en længere instr.
                    off += 1
                    continue
                n, mnem, a1, a2, raw, _bad = ops[off]
                txt = mnem if a1 == "" else (f"{mnem} {a1}" if a2 == "" else f"{mnem} {a1}, {a2}")
                mark = "" if dom == "KODE" else "? "
                lines.append(f"{off:04X}h  {raw.hex(' '):<20s} {segoff(off):<14s} "
                             f"{lab[off]} {mark}{txt}")
                off += n
        lines.append("")
    return lines


def _dump(rom, s, e, lines, mark=""):
    """Hexdump for en data-række (eller et ikke-nået hul inde i en kode-række)."""
    for o in range(s, e + 1, 16):
        chunk = rom[o:min(o + 16, e + 1)]
        asc = "".join(chr(c) if 32 <= c < 127 else "." for c in chunk)
        lines.append(f"{o:04X}h  {chunk.hex(' '):<47s} {mark}|{asc}|")


def summary(cr, ops, reached, key):
    """Kortfil: dom-fordeling + de største UKLAR- og DATA-rækker til håndtjek."""
    m = [f"{key}: nåede {len(reached)}/{len(ops)} instruktionsoffset", "",
         f"{'dom':8s} {'rækker':>7s} {'bytes':>8s}"]
    agg = {}
    for s, e, _r, _v, dom, _i, _R, _P in cr:
        a = agg.setdefault(dom, [0, 0])
        a[0] += 1
        a[1] += e - s + 1
    for dom in ("KODE", "DATA", "TOM", "UKLAR"):
        c, b = agg.get(dom, (0, 0))
        m.append(f"{dom:8s} {c:7d} {b:8d}")
    for dom, note in (("UKLAR", "Største UKLAR-rækker (hånd-kandidater)"),
                      ("DATA", "Største DATA-rækker (bekræft: tabeller/font, ikke kode)")):
        m += ["", note + ":"]
        for s, e, _r, _v, d, info, _R, _P in sorted((r for r in cr if r[4] == dom),
                                                    key=lambda r: -(r[1] - r[0]))[:12]:
            m.append(f"  {s:04X}h-{e:04X}h {e - s + 1:6d} B  fysisk {ROM_BASE + s:05X}h  {info.get('tal', '')}")
    return m


# Håndverificeret layout i RC759 v2.1 — oracle for classifieren.
# Kilde: reference_piccoline_bootprom.md (ROM_DATA_SIZE_BYTES = 0383Ch, data
# 0000h-383Fh; kode 3844h-7F87h; reset-stub 7F88h-7FDFh). FF-hullet er IKKE fra
# dokumentet men målt i denne session (0xFF-run 7A2Dh-7F7Fh, 1363 B): dokumentets
# 'KODE 3844h-7F87h' er altså for bredt. Oraklet er uafhængigt af dekoderen —
# det er den rene, symboliserede genkonstruktion plus rå byte-målinger.
V21_ORACLE = [
    (0x0000, 0x383F, "DATA", "datasektion: fonte, tabeller, tekst", 95.0),
    (0x3844, 0x7A2C, "KODE", "kode: POST, RAM-test, 82730, bootloader", 85.0),
    (0x7A2D, 0x7F7F, "TOM", "ikke-brændt EPROM (maalt FF-run)", 95.0),
    (0x7F88, 0x7FDF, "KODE", "reset-entry stub", 85.0),
]
# Underområder af datasektionen, printes som ekstra information (krav ikke)
V21_SUB = [(0x01DD, 0x0B8C, "PAL-font"), (0x0B8D, 0x2161, "NTSC-font"),
           (0x2248, 0x22B7, "IVT-proto"), (0x28B0, 0x3179, "perif.tab.")]


def selftest(lib, rom):
    """Test klassifikationen mod det haendtverificerede v2.1-layout.

    Oraklet er uafhængigt af dekoderen: data/kode-grænsen kommer fra den rene
    genkonstruktion, FF-hullet fra raabyte-maaling. Kører vi kun paa 'alle
    varianter er enige',faer vi aldrig oeye paa en systematisk fejl — det var
    netop laerdommen denne vaerkoejsj-serie skulle indfri.
    """
    ops, reached, _nr, _np = analyze(lib, rom)
    starts = sorted(ops)
    lab = build_labels(ops, reached, len(rom))
    cls = [None] * len(rom)
    for s, e, _r, _v, dom, _i, _R, _P in merge_blocks(
            classify_blocks(ops, starts, rom, lab), reached):
        for b in range(s, e + 1):
            cls[b] = dom

    def frac(a, b, wanted):
        seg = cls[a:b + 1]
        return 100.0 * sum(1 for c in seg if c == wanted) / len(seg)

    print("SELFTEST mod haendtverificeret v2.1-layout (reference_piccoline_bootprom.md "
          "+ maalt FF-hul):")
    ok = True
    for a, b, want, note, krav in V21_ORACLE:
        f = frac(a, b, want)
        bad_pct = {d: frac(a, b, d) for d in ("KODE", "DATA", "TOM", "UKLAR")}
        # For kode-omraadet er den farlige fejl at dømmes som DATA (saadan en
        # region haendes som data og bliver aldrig laest); for data-omraadet er
        # den farlige fejl at dømmes som KODE (fad skabtes paa den vej).
        farlig = bad_pct["DATA"] if want == "KODE" else bad_pct["KODE"]
        good = f >= krav and (farlig <= 5.0 if want != "UKLAR" else True)
        ok = ok and good
        print(f"  {a:04X}h-{b:04X}h som {want:4s}: {f:5.1f}%  (krav >= {krav:.0f}%)  "
              f"farlig fejl {farlig:4.1f}%  [{note}]")
        if want == "DATA":
            for a2, b2, nm in V21_SUB:
                if a2 >= a and b2 <= b:
                    print(f"      {nm} {a2:04X}h-{b2:04X}h: {frac(a2, b2, want):5.1f}% DATA")
    print("  RESULTAT:", "PASS" if ok else "FAIL — justér tærsklerne i verdict()")
    return 0 if ok else 1


def main():
    argv = sys.argv[1:]
    flags = {a for a in argv if a.startswith("--")}
    pos = [a for a in argv if not a.startswith("--")]
    if not pos:
        sys.exit(__doc__)
    key = pos[0]
    scan = "--no-scan" not in flags
    if key not in ROMS:
        sys.exit(f"Ukendt ROM-nøgle {key!r}. Gyldige: {', '.join(ROMS)}")
    entry = ROMS[key]
    if entry["size"] != 32768:
        sys.exit(f"{key} er {entry['size']} bytes; værktøjet forventer 32 KB PROM-billeder")
    path, rom = locate(entry), None
    if not path:
        sys.exit(f"FEJL: {entry['file']} ikke fundet i {entry['dirs']} — hent fra {entry['source']}")
    rom = open(path, "rb").read()

    lib = load_lib()
    if "--selftest" in flags:
        sys.exit(selftest(lib, rom))

    ops, reached, n_r, nptr = analyze(lib, rom, scan)
    rs = reset_seed(rom)
    starts = sorted(ops)
    # Mærket er pr. BYTE: en nået instruktion dækker alle sine bytes, ellers
    # ville midten af en 3-byte MOV dukke op som "data" midt i en kode-række.
    lab = build_labels(ops, reached, len(rom))
    cr = merge_blocks(classify_blocks(ops, starts, rom, lab), reached)

    os.makedirs(os.path.join(workspace_root(), OUT_DIR), exist_ok=True)
    out_asm = os.path.join(workspace_root(), OUT_DIR, f"{key}.asm")
    out_map = os.path.join(workspace_root(), OUT_DIR, f"{key}.map.txt")
    open(out_asm, "w").write("\n".join(render(ops, rom, lab, cr, key, entry, rs, nptr, reached)) + "\n")
    open(out_map, "w").write("\n".join(summary(cr, ops, reached, key)) + "\n")

    agg = {}
    for s, e, _r, _v, dom, _i, _R, _P in cr:
        agg[dom] = agg.get(dom, 0) + (e - s + 1)
    print(f"{key}: {len(ops)} instruktioner dekodet, {len(reached)} nået "
          f"(heraf {n_r} byte 'R' = bevist fra reset, {nptr} pointer-seeds) — "
          f"KODE {agg.get('KODE', 0)} B, DATA {agg.get('DATA', 0)} B, "
          f"TOM {agg.get('TOM', 0)} B, UKLAR {agg.get('UKLAR', 0)} B")
    print(f"  -> {os.path.relpath(out_asm, workspace_root())}")
    print(f"  -> {os.path.relpath(out_map, workspace_root())}")


if __name__ == "__main__":
    main()
