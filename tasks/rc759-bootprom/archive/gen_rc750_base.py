#!/usr/bin/env python3
"""gen_rc750_base.py -- engangskørsel: flet RC750 v4.3/v6.0-modulparene
til fælles basismoduler med IF RC750_V60-regioner (2026-12-19).

Baggrund: rc750v43_code.a86 / rc750v60_code.a86 (og data-, reset_stub- og
reset_vector-parrene) eksisterede hver for sig med ~93 % fælles tekst.
v6.0-koden er v4.3-koden relinket (ORG 01510h->01610h, CSEG F951h->F961h;
udgangspunkt +0x100 -- v6.0-ejede blokke forskyder den følgende kode
yderligere, §12.12/12.13). Begge build-view (v4.3 = delte linjer + ELSE-grene,
v6.0 = delte linjer + IF-grene) genskaber deres originals instruktionsstrøm,
så v4.3-labelnavne i delte linjer løses korrekt i begge builds; SHORT-jumps
er PC-relative og forbliver byte-identiske uanset labelnavn.

Regler per linjepar (masket lighed = 4-5-cifrede hex + h og Lxxxx-labels
masked væk, jf. map_v43_v60.py):
  * rå-identisk                     -> delt linje (v4.3-tekst)
  * kun L-labelnavne afviger        -> delt linje (v4.3-navn; v6.0-buildet
                                         løser labelen på +0x100-adressen)
  * ellers                          -> IF RC750_V60 (v6.0) ELSE (v4.3) ENDIF;
                                         nabo-linjer slås sammen til én region
  * insert (kun v6.0)               -> IF RC750_V60 ... ENDIF
  * delete (kun v4.3)               -> IF RC750_V60 (tom) ELSE ... ENDIF

UASM v2.60 verificeret: IF uden ELSE, tom IF-gren, og EQU defineret i
den inkluderende fil er synlig i IF i den inkluderte fil (allerede brugt
af RC759_NEWER_FONT i fontdata.a86). Flaget RC750_V60 sættes af hovedfilen
(rc750v43.a86: EQU 0 / rc750v60.a86: EQU 1) -- aldrig i wrapperne, som
ellers ville definere EQU-en to gange i samme assembler-unit.

Forbehold for v6.0-buildet (dokumenteret i base-headerne):
  * adresse-labels beholder v4.3-navne (L155A ligger mindst på 0x165A i v6.0)
  * provenar-kommentarer [Fxxxx:] viser v4.3-flade-offsetter; v6.0-kode er
    forskudt mindst +0x100 (IKKE rullet ind i kommentarerne -- de påvirker
    kun bytes).
  * data-modulerne er delta-0 (samme offsets i begge PROM).
  * v6.0-grene hvis labelnavne kolliderer med delte v4.3-navne (samme Lxxxx
    peger på anden kode) får _V60-suffiks på definition OG reference i
    v6.0-grenen -- ellers Error A2056 (Symbol already defined).

Kørsel:  python3 gen_rc750_base.py            # kun statistik
         python3 gen_rc750_base.py --write    # skriv *_base.a86 + wrappers
Inputfiliene læses fra git (PRE_MERGE_REF -- commit'tet før fletningen) og
ERSTATTES i working tree af wrapperne med --write, så kørslen er reproducerbar
og idempotent også efter merge-committet.
"""
import difflib
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from map_v43_v60 import MASK_HEX, MASK_LBL  # noqa: E402

UASM = HERE.parent / "uasm"
FLAG = "RC750_V60"
IND = "        "  # 8 mellemrum, samme som fontdata.a86's IF-linjer

# Commit med præ-merge-originalerne af de 8 modulfiler. read_original() læser
# fra git (ikke working tree), så --write forbliver reproducerbart også efter
# at wrapperne erstattede filerne i working tree.
PRE_MERGE_REF = "c0950b6b773911a6f6853f81de5a8ee63fbfe4bd"
REPO_ROOT = HERE.parent.parent.parent


def read_original(name):
    """Læs én præ-merge-modulfil fra git (PRE_MERGE_REF)."""
    rel = f"tasks/rc759-bootprom/uasm/{name}"
    r = subprocess.run(["git", "show", f"{PRE_MERGE_REF}:{rel}"],
                       capture_output=True, text=True, cwd=REPO_ROOT)
    if r.returncode != 0:
        sys.exit(f"git show fejlede for {rel}: {r.stderr.strip()}")
    return r.stdout.splitlines()

PAIRS = [
    # (type, v43-fil, v60-fil, base-fil)
    ("code", "rc750v43_code.a86", "rc750v60_code.a86", "rc750_code_base.a86"),
    ("data", "rc750v43_data.a86", "rc750v60_data.a86", "rc750_data_base.a86"),
    ("stub", "rc750v43_reset_stub.a86", "rc750v60_reset_stub.a86",
     "rc750_reset_stub_base.a86"),
    ("vector", "rc750v43_reset_vector.a86", "rc750v60_reset_vector.a86",
     "rc750_reset_vector_base.a86"),
]


def norm_code(line):
    return " ".join(line.split(";", 1)[0].split())


def mask_of(norm):
    return MASK_LBL.sub("L####", MASK_HEX.sub("H####", norm))


def label_only_diff(c43, c60):
    """True hvis de to normaliserede kode-dele kun afviger i Lxxxx-navne."""
    return MASK_LBL.sub("L####", c43) == MASK_LBL.sub("L####", c60)


def strip_header(raw):
    """ Indeks til første linje med ikke-tom kode-del (header = før den)."""
    for i, ln in enumerate(raw):
        if norm_code(ln):
            return i
    return len(raw)


DEF_LINE = re.compile(r"^\s*(L[0-9A-F]{4}):")
DEF_BARE = re.compile(r"^(L[0-9A-F]{4}):$")


def _def_alias(n43, n60, aliases):
    """Registrer et def-par der bliver delt: v6.0-navn -> v4.3-navn.

    n43/n60 er normaliserede linjer (norm_code). En bar def-linje masker
    til 'L####:' uanset navn, så to versioners def-linjer for samme
    routine masker ens og den delte linje bærer v4.3-navnet -- v6.0-grenens
    referencer til v6.0-navnet skal derfor omskrives (A2102 ellers)."""
    m43, m60 = DEF_BARE.match(n43), DEF_BARE.match(n60)
    if m43 and m60 and m43.group(1) != m60.group(1):
        aliases[m60.group(1)] = m43.group(1)


def _bare_def_name(norm):
    """Labelnavn hvis den normaliserede linje er en bar def ('Lxxxx:'), ellers None."""
    m = DEF_BARE.match(norm)
    return m.group(1) if m else None


def rebind_def_inserts(ops, body43, body60, aliases, stats):
    """Ret falsk-ven-paring af bare defs mellem en equal- og en insert-blok.

    SequenceMatcher masker alle bare def-linjer til 'L####:' og kan parre
    v4.3-def'en D43 med v6.0-def'en D60, hvor D60 i virkeligheden er def'en
    for et v6.0-only-blok (insert), mens insert's SIDSTE def D60' er D43's
    sande modstykke -- begge står umiddelbart før den samme mask-ejede
    brødtekst (NÆSTE equal-blok). Uden rebind havner den delte def D43 på
    D60's v6.0-position, og delte v4.3-tekst-referencer (CALL D43) binder
    til forkert adresse i v6.0-viewet.

    Worked example (RC750 v6.0 forsinkelses-routine -- 4 af de 5 mismatch-
    bytes, 0x575D/0x57B2/0x5802; samme mønster ved 0x68AA):
      v4.3:  RETN / L5672: / PUSH AX ...
      v6.0:  RETN / L57EE: / POP AX / CLC / RETN / L57F1: / PUSH AX ...
    Opcodes: equal[..., (L5672:<->L57EE:)], insert[POP AX, CLC, RETN,
    L57F1:], equal[PUSH AX, ...]. Rebind: equal krymper (def-paret ud),
    IF-region bliver [L57EE:, POP AX, CLC, RETN], delt L5672: efter ENDIF,
    alias L57F1->L5672. v60-view: L57EE: på 0x57EE, L5672: på 0x57F1
    (= v6.0's L57F1-position) -- CALL/JNZ L5672 i delte linjer løser så
    rigtigt i begge view; v43-view er uændret (IF springes).

    Transformationen er positionsbevarende i begge view: D60 flytter til
    IF-regionens start (samme stream-position som før), D43 efter ENDIF
    præcis hvor D60' stod (begge 0-byte def-linjer). Den gamle parings
    alias (D60->D43) registreres IKKE længere -- D60 får sin egen IF-def
    og skal bevare navnet. Returner ny opcode-liste; alias D60'->D43
    lægges i aliases.
    """
    out = []
    for k, (tag, i1, i2, j1, j2) in enumerate(ops):
        if tag == "insert" and k > 0 and ops[k - 1][0] == "equal":
            _, pi1, pi2, pj1, pj2 = ops[k - 1]
            d43 = _bare_def_name(norm_code(body43[pi2 - 1]))
            d60 = _bare_def_name(norm_code(body60[pj2 - 1]))
            d60p = _bare_def_name(norm_code(body60[j2 - 1]))
            if d43 and d60 and d60p and d43 != d60:
                # equal krymper: def-paret (D43<->D60) ud af den delte blok.
                out[-1] = ("equal", pi1, pi2 - 1, pj1, pj2 - 1)
                # IF-region = D60's def-line + insert without D60'.
                out.append(("insert", pj2 - 1, pj2 - 1, pj2 - 1, j2 - 1))
                # D43 deles efter ENDIF -- exactly where D60' stood in v6.0.
                out.append(("shared_def", pi2 - 1, pi2, 0, 0))
                if d60p != d43:
                    aliases[d60p] = d43
                stats["def_rebinds"] += 1
                stats["rebind_detail"].append((d43, d60, d60p))
                continue
        out.append((tag, i1, i2, j1, j2))
    return out


def _if_state(lines):
    """Track IF-depth/ELSE-state pr. niveau; giv (linje, side) pr. linje.

    side er 'shared' (uden for alle IF), 'if' (inde i IF RC750_V60-gren) eller
    'else' (inde i ELSE-gren). Generatoren laver flade regions, men koden
    håndterer også indlejringer.
    """
    depth = 0
    in_else = []
    for ln in lines:
        s = ln.strip()
        if s == f"IF {FLAG}":
            depth += 1
            in_else.append(False)
        elif s == "ELSE" and depth:
            in_else[-1] = True
        elif s == "ENDIF" and depth:
            depth -= 1
            in_else.pop()
        side = "shared"
        if depth:
            side = "else" if in_else[-1] else "if"
        yield ln, side


def rename_v60_collisions(lines):
    """Sæt _V60-på v6.0-grene labels der kolliderer med delte v4.3-navne.

    v6.0-ejede blokke definerer some gange labels med samme Lxxxx-navn som
    delte v4.3-labels, men peget på anden kode. Begge skal findes i v6.0-
    buildet, ellers Error A2056 (Symbol already defined). Kun kode-delen
    omdøbes -- kommentarer bevarer det oprindelige disassembler-listings navn.
    Returner (linjer, set_af_omdøbte_navne).
    """
    v43defs, v60defs = set(), set()
    for ln, side in _if_state(lines):
        m = DEF_LINE.match(ln.split(";", 1)[0])
        if m:
            (v60defs if side == "if" else v43defs).add(m.group(1))
    coll = v43defs & v60defs
    if not coll:
        return lines, coll
    out = []
    for ln, side in _if_state(lines):
        if side == "if":
            code, sep, comment = ln.partition(";")
            for n in sorted(coll):
                code = re.sub(r"\b" + n + r"\b", n + "_V60", code)
            ln = code + sep + comment
        out.append(ln)
    return out, coll


def rename_v60_aliases(lines, aliases):
    """Skriv v6.0-labelnavne om til deres v4.3-modstykker på v6.0-grenen.

    En v6.0-def-linje masker ens med v4.3-def-linjen for samme routine
    (begge er bare 'L####:' uanset navn) og bliver derfor delt under
    v4.3-navnet. Referencer på v6.0-grenen til v6.0-navnet ville så være
    undefined (Error A2102) i v6.0-buildet; de skrives om til v4.3-navnet,
    som løser til samme stream-position i begge builds. Kun kode-delen
    omskrives -- kommentarer bevarer det oprindelige navn.

    Kald EFTER rename_v60_collisions: et alias-mål M der også er
    kollisions-navn (fx L65C0->L5FAE hvor L5FAE også er _V60-navn) er
    allerede omdøbt M->M_V60 på v6.0-grenen, og de nye M-referencer
    (betydning: den delte def) skal ikke rammes af det pass.

    Erstatningen sker i ÉT pass med én alternativ-regex: aliaskæder
    (L1F3D->L1E3D->L1D3D) giver ellers forkert resultat hvis et mellem-
    trin-navn omskrives efter at et tidligere trin har produceret det."""
    if not aliases:
        return lines
    pat = re.compile(r"\b(" + "|".join(sorted(aliases)) + r")\b")
    out = []
    for ln, side in _if_state(lines):
        if side == "if":
            code, sep, comment = ln.partition(";")
            code = pat.sub(lambda m: aliases[m.group(1)], code)
            ln = code + sep + comment
        out.append(ln)
    return out


def gen_pair(f43, f60):
    raw43 = read_original(f43)
    raw60 = read_original(f60)
    h43, h60 = strip_header(raw43), strip_header(raw60)
    body43, body60 = raw43[h43:], raw60[h60:]
    mask43 = [mask_of(norm_code(l)) for l in body43]
    mask60 = [mask_of(norm_code(l)) for l in body60]

    out = []          # udskrevne linjer
    pending = []      # [(linje43, linje60)] venter på én fælles IF/ELSE
    stats = dict(shared_raw=0, shared_label=0, pending_lines=0,
                 ifelse_regions=0, insert_regions=0, delete_regions=0,
                 block_regions=0, def_rebinds=0, rebind_detail=[])
    aliases = {}   # v6.0 def-navn -> v4.3 def-navn (def-par der bliver delt)

    def flush():
        if not pending:
            return
        out.append(f"{IND}IF {FLAG}")
        out.extend(l60 for _, l60 in pending)
        out.append(f"{IND}ELSE")
        out.extend(l43 for l43, _ in pending)
        out.append(f"{IND}ENDIF")
        stats["ifelse_regions"] += 1
        pending.clear()

    sm = difflib.SequenceMatcher(None, mask43, mask60, autojunk=False)
    ops = rebind_def_inserts(sm.get_opcodes(), body43, body60, aliases, stats)
    for tag, i1, i2, j1, j2 in ops:
        if tag == "equal":
            for k in range(i2 - i1):
                l43, l60 = body43[i1 + k], body60[j1 + k]
                if l43 == l60:
                    flush()
                    out.append(l43)
                    stats["shared_raw"] += 1
                elif label_only_diff(norm_code(l43), norm_code(l60)):
                    _def_alias(norm_code(l43), norm_code(l60), aliases)
                    flush()
                    out.append(l43)
                    stats["shared_label"] += 1
                else:
                    pending.append((l43, l60))
                    stats["pending_lines"] += 1
        elif tag == "shared_def":
            # rebind_def_inserts: D43's def-line, delt efter IF-regionen.
            flush()
            out.append(body43[i1])
            stats["shared_label"] += 1
        elif tag == "replace":
            if (i2 - i1) == (j2 - j1):
                # Positionsparring: hver linje uafhængig -> slår sig sammen
                # til én region; linjer der allerede er mask-ens, deles på
                # linjeniveau.
                for k in range(i2 - i1):
                    l43, l60 = body43[i1 + k], body60[j1 + k]
                    if l43 == l60 or label_only_diff(norm_code(l43),
                                                     norm_code(l60)):
                        if l43 != l60:
                            _def_alias(norm_code(l43), norm_code(l60), aliases)
                        flush()
                        out.append(l43)
                        stats["shared_raw"] += 1
                    else:
                        pending.append((l43, l60))
                        stats["pending_lines"] += 1
            else:
                flush()
                out.append(f"{IND}IF {FLAG}")
                out.extend(body60[j1:j2])
                out.append(f"{IND}ELSE")
                out.extend(body43[i1:i2])
                out.append(f"{IND}ENDIF")
                stats["block_regions"] += 1
        elif tag == "insert":
            flush()
            out.append(f"{IND}IF {FLAG}")
            out.extend(body60[j1:j2])
            out.append(f"{IND}ENDIF")
            stats["insert_regions"] += 1
        elif tag == "delete":
            flush()
            out.append(f"{IND}IF {FLAG}")
            out.append(f"{IND}; (kun v4.3 -- v6.0 har ikke modstykke)")
            out.append(f"{IND}ELSE")
            out.extend(body43[i1:i2])
            out.append(f"{IND}ENDIF")
            stats["delete_regions"] += 1
    flush()
    out, coll = rename_v60_collisions(out)
    out = rename_v60_aliases(out, aliases)
    stats["renamed_v60"] = sorted(coll)
    stats["aliased_v60"] = dict(aliases)
    stats["n43"], stats["n60"] = len(raw43), len(raw60)
    return out, stats


BASE_HEADERS = {
    "code": """\
;=============================================================================
; RC750_CODE_BASE.A86 -- Fælles basismodul for RC750 boot PROM v4.3 og v6.0,
; kode (+indlejrede datatabeller). INCLUDEet via rc750v43_code.a86 /
; rc750v60_code.a86; regioner styres af flaget RC750_V60 (EQU i hovedfilen:
; v4.3 = 0, v6.0 = 1). Begge varianter forbliver byte-eksakte mod deres PROM
; (CRC32 731d2f46 / 32d220c0) -- verificeret af build_and_verify_rc750.py.
;
; STRUKTUR: v6.0-koden er v4.3-koden relinket (ORG 01510h -> 01610h,
; CSEG F951h -> F961h; udgangspunkt +0x100 -- v6.0-ejede blokke forskyder
; den følgende kode yderligere, se §12.12/12.13). Derfor gælder:
;   * Adresse-labels bærer v4.3-navne (L155A): i v6.0-buildet ligger de
;     mindst +0x100 højere; referencer løses af assembleren på ny for hvert
;     ORG, så label-referencer i delte linjer løses korrekt i begge
;     builds.
;   * Provenar-kommentarer [Fxxxx:] viser v4.3-flade-offsetter; i v6.0-teksten
;     svarer de til en tilsvarende forskydning (udgangspunkt +0x100; IKKE
;     rullet ind i kommentarerne -- de påvirker kun bytes).
;   * Linjer der faktisk afviger ud over relinkingen (deviations-regionerne
;     + den store v6.0-blok) står som IF RC750_V60 / ELSE / ENDIF med begge
;     versioners tekst, hver med sin egen provenar-kommentar.
;   * v6.0-grene hvor et labelnavn kolliderer med et delt v4.3-navn (samme
;     Lxxxx, men anden kode) har _V60-suffiks på definition og reference i
;     v6.0-grenen -- ellers Error A2056 (Symbol already defined).
;   * v6.0-def-linjer der masker ens med en v4.3-def-linje for samme
;     routine, men bærer andet navn, er delt under v4.3-navnet; v6.0-
;     grenens referencer til det v6.0-navn er derfor overskrevet til
;     v4.3-navnet -- ellers Error A2102 (Symbol not defined).
;
; GENERERET 2026-12-19 af tools/gen_rc750_base.py fra modulene før fletningen
; (git-historik). Redigeres direkte herefter -- hold begge grene i sync
; ved endringer, der gælder begge varianter.
;=============================================================================
""",
    "data": """\
;=============================================================================
; RC750_DATA_BASE.A86 -- Fælles basismodul for RC750 boot PROM v4.3 og v6.0,
; dataområde. INCLUDEet via rc750v43_data.a86 / rc750v60_data.a86; regioner
; styres af flaget RC750_V60 (EQU i hovedfilen: v4.3 = 0, v6.0 = 1).
; CRC32 731d2f46 / 32d220c0 -- verificeret af build_and_verify_rc750.py.
;
; DATA er delta-0: samme flade-offsetter i begge PROM (v6.0 ender på 160Fh
; mod v4.3's 150Fh -- de ekstra 256 B er v6.0-ejede strenge/data-regioner).
; Provenar-kommentarer [xxxxh] er derfor gyldige i begge varianter.
; Afvigelser (v6.0-omforankrede beskeder m.m.) står som
; IF RC750_V60 / ELSE / ENDIF. Fælles tegntabel: rc750_font_table.a86.
;
; GENERERET 2026-12-19 af tools/gen_rc750_base.py fra modulene før fletningen
; (git-historik). Redigeres direkte herefter.
;=============================================================================
""",
    "stub": """\
;=============================================================================
; RC750_RESET_STUB_BASE.A86 -- Fælles basismodul for RC750 boot PROM v4.3
; og v6.0, 80186 reset-stub (ROM 7F80h, 112 B). INCLUDEet via
; rc750v43_reset_stub.a86 / rc750v60_reset_stub.a86; flag RC750_V60 (EQU i
; hovedfilen). CRC32 731d2f46 / 32d220c0 -- build_and_verify_rc750.py.
;
; Den eneste reelle (byte-påvirkende) forskel: JMPF-målet i det sidste
; DB-ord (F951:0004 i v4.3, F961:0004 i v6.0) + provenar-kommentar.
; Adresse-labelet reset_stub: (v4.3) er ubrugt i v6.0-builds (ingen
; referencer til det).
;
; GENERERET 2026-12-19 af tools/gen_rc750_base.py (git-historik for input).
;=============================================================================
""",
    "vector": """\
;=============================================================================
; RC750_RESET_VECTOR_BASE.A86 -- Fælles basismodul for RC750 boot PROM v4.3
; og v6.0, CPU-resetvektor (ROM 7FF0h, 16 B). INCLUDEet via
; rc750v43_reset_vector.a86 / rc750v60_reset_vector.a86; flag RC750_V60.
; Identisk indhold i begge PROM (CRC32 731d2f46 / 32d220c0).
;
; GENERERET 2026-12-19 af tools/gen_rc750_base.py (git-historik for input).
;=============================================================================
""",
}

WRAPPER_TMPL = """\
;=============================================================================
; {name} -- RC750 boot PROM {ver}, {desc}
; Tynd INCLUDE-driver: indholdet ligger i fælles basismodulen {base}
; (IF {flag}-regioner per afvigelse). Flaget sættes af hovedfilen
; rc750{tag}.a86 -- ikke definér det her (dobbelt-EQU i samme unit).
; Dækning: {coverage} CRC32-PROM: {crc}
;=============================================================================
        INCLUDE {base}
"""

WRAPPERS = {
    "code": {
        "v43": ("RC750V43_CODE.A86", "v4.3", "kode (+indlejrede datatabeller)",
                "ROM 1510h-7F7Fh (27248 B), CSEG F951h", "731d2f46", "43"),
        "v60": ("RC750V60_CODE.A86", "v6.0", "kode (+indlejrede datatabeller)",
                "ROM 1610h-7F7Fh (27008 B), CSEG F961h", "32d220c0", "60"),
    },
    "data": {
        "v43": ("RC750V43_DATA.A86", "v4.3", "dataområde",
                "ROM 0000h-150Fh (5392 B), DSEG F800h", "731d2f46", "43"),
        "v60": ("RC750V60_DATA.A86", "v6.0", "dataområde",
                "ROM 0000h-160Fh (5648 B), DSEG F800h", "32d220c0", "60"),
    },
    "stub": {
        "v43": ("RC750V43_RESET_STUB.A86", "v4.3", "80186 reset-stub",
                "ROM 7F80h (112 B)", "731d2f46", "43"),
        "v60": ("RC750V60_RESET_STUB.A86", "v6.0", "80186 reset-stub",
                "ROM 7F80h (112 B)", "32d220c0", "60"),
    },
    "vector": {
        "v43": ("RC750V43_RESET_VECTOR.A86", "v4.3", "CPU-resetvektor",
                "ROM 7FF0h (16 B)", "731d2f46", "43"),
        "v60": ("RC750V60_RESET_VECTOR.A86", "v6.0", "CPU-resetvektor",
                "ROM 7FF0h (16 B)", "32d220c0", "60"),
    },
}


def main():
    write = "--write" in sys.argv
    for kind, f43, f60, fbase in PAIRS:
        body, st = gen_pair(f43, f60)
        header = BASE_HEADERS[kind]
        base_lines = header.rstrip("\n").split("\n") + [""] + body
        n_v43, n_v60 = st["n43"], st["n60"]
        shared = st["shared_raw"] + st["shared_label"]
        regions = (st["ifelse_regions"] + st["insert_regions"]
                   + st["delete_regions"] + st["block_regions"])
        print(f"== {kind}: {f43} ({n_v43} linjer) + {f60} ({n_v60}) "
              f"-> {fbase} ({len(base_lines)} linjer)")
        print(f"   delt: {shared} ({st['shared_raw']} rå-identiske + "
              f"{st['shared_label']} label-navne), avvikelseslinjer: "
              f"{st['pending_lines']}")
        print(f"   regioner: {regions} (IF/ELSE {st['ifelse_regions']}, "
              f"insert {st['insert_regions']}, delete {st['delete_regions']}, "
              f"blokke {st['block_regions']})")
        if st["rebind_detail"]:
            print(f"   def-rebinds (equal+insert falsk-ven-paring rettet): "
                  + ", ".join(f"delt {d43}, IF [{d60}+insert], "
                              f"alias {d60p}->{d43}"
                              for d43, d60, d60p in st["rebind_detail"]))
        if st["renamed_v60"]:
            print(f"   omdøbt v6.0-labels (kollisionsbeskyttelse mod A2056): "
                  f"{', '.join(st['renamed_v60'])}")
        if st["aliased_v60"]:
            print(f"   v6.0-navne omskrevet til v4.3-modstykke "
                  f"(beskyttelse mod A2102): "
                  + ", ".join(f"{k}->{v}"
                              for k, v in sorted(st["aliased_v60"].items())))
        if write:
            (UASM / fbase).write_text("\n".join(base_lines) + "\n")
            for ver, fname in (("v43", f43), ("v60", f60)):
                nm, v, desc, cov, crc, tag = WRAPPERS[kind][ver]
                w = WRAPPER_TMPL.format(name=nm, ver=v, desc=desc, base=fbase,
                                        flag=FLAG, coverage=cov, crc=crc,
                                        tag=tag)
                (UASM / fname).write_text(w)
            print(f"   skrev {fbase} + wrappers {f43}, {f60}")
    if not write:
        print("\n(tør-kørsel -- brug --write for at skrive filer)")


if __name__ == "__main__":
    main()