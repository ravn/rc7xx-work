#!/usr/bin/env python3
"""
gen_common_includes.py — generér fælles include-filer der dokumenterer delte
byte-blokke mellem RC759 v2.1 og RC750 v4.3/v6.0 boot-PROMs.

Metode: rom_overlap_scan.scan() finder maksimale byte-identiske blokke (>=16 B,
Shannon-entropi-filter H>=3.0) mellem RC759 v2.1 og hver RC750-PROM. Dette
værktøj beholder de blokke der deles med BEGGE RC750-versioner (trevejs-
"fælles kerne") og skriver dem til assembly-syntax include-filer.

Output (tasks/rc759-bootprom/common/):
  shared-data.inc  — delte blokke fra DATA-regionen (0x0000-0x3843):
                     læsbare diagnostik-strenge + binær data, med text-kommentar
  shared-code.inc  — delte blokke fra KODE-regionen (0x3844-0x7A2C)
  README.md        — metode + fuld blok-inventar + verifikation

Disse filer er STANDALONE DOKUMENTATION. De inkluderes IKKE af build-oraklerne
(uasm/bootrom.a86, uasm/rc750v43.a86, uasm/rc750v60.a86), som forbliver
byte-eksakte og urørte. Hver emitérde blok assertes byte-identisk mod hver PROM
den dokumenteres delt med, så include-filerne ikke kan driven fra binærerne.

Blokke er position-uafhængige: de er byte-identiske på FORSKELLIGE offsets i de
tre PROMs, og indeholder derfor kun relative spring + faste immediates (I/O-
porte, hardware-konstanter) — ingen PROM-relative absolute adresser.

Brug:  python3 tools/gen_common_includes.py
"""
import os
import sys
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
BASE = os.path.dirname(HERE)                      # tasks/rc759-bootprom
sys.path.insert(0, HERE)
from rom_overlap_scan import scan                 # noqa: E402

ROMS = [
    ("v2.1", "RC759-ROM-v1-2.1_ROA956-ROA955.rom"),
    ("v4.3", "RC750_V4.3-linear_ROD398-ROD399.rom"),
    ("v6.0", "RC750_ROM_v6.0-ROE114-ROE115.rom"),
]
DATA_END = 0x3844   # DATA-region: 0x0000-0x3843
CODE_END = 0x7A2C   # KODE-region: 0x3844-0x7A2C  (0x7A2D-0x7F7F = ubrant 0xFF-hul)


def load(fname):
    with open(os.path.join(BASE, "roms", fname), "rb") as f:
        return f.read()


def region(off):
    if off < DATA_END:
        return "DATA"
    if off < CODE_END:
        return "KODE"
    return "RES"   # reset-stub / vektor-område


def crc32(data):
    return format(zlib.crc32(data) & 0xFFFFFFFF, "08x")


def db_lines(chunk, per_line):
    out = []
    for i in range(0, len(chunk), per_line):
        g = chunk[i:i + per_line]
        out.append("    DB  " + ", ".join(format(b, "02X") + "h" for b in g))
    return out


def text_lines(chunk, width=72):
    """Læsbar gengivelse: printbar ASCII bevaret, alt andet -> '.'."""
    s = "".join(chr(c) if 32 <= c < 127 else "." for c in chunk)
    out = []
    while s:
        out.append(";   " + s[:width])
        s = s[width:]
    return out or [";   (tom)"]


def printable_ratio(chunk):
    if not chunk:
        return 0.0
    n = sum(1 for c in chunk if 32 <= c < 127 or c in (9, 10, 13))
    return n / len(chunk)


def first_words(chunk, n=8):
    """De første faaqige læsbare ord (til inventar-kommentar)."""
    words = []
    cur = []
    for c in chunk:
        if 32 <= c < 127:
            cur.append(chr(c))
        else:
            if cur:
                words.append("".join(cur))
                cur = []
            if len(words) >= n:
                break
    if cur and len(words) < n:
        words.append("".join(cur))
    return " ".join(words)[:60]


def main():
    roms = {k: load(f) for k, f in ROMS}
    v21, v43, v60 = roms["v2.1"], roms["v4.3"], roms["v6.0"]

    m43 = {sa: (sb, l) for sa, sb, l in scan(v21, v43, 16)}
    m60 = {sa: (sb, l) for sa, sb, l in scan(v21, v60, 16)}

    three_way = sorted(sa for sa in m43 if sa in m60)

    blocks = []
    for sa in three_way:
        sb43, l43 = m43[sa]
        sb60, l60 = m60[sa]
        l = min(l43, l60)
        chunk = v21[sa:sa + l]
        assert v43[sb43:sb43 + l] == chunk, f"v4.3 mismatch @ v2.1 {sa:#x}"
        assert v60[sb60:sb60 + l] == chunk, f"v6.0 mismatch @ v2.1 {sa:#x}"
        blocks.append({
            "v21": sa, "v43": sb43, "v60": sb60, "len": l,
            "chunk": chunk, "region": region(sa),
            "pr": printable_ratio(chunk),
        })

    data_blocks = [b for b in blocks if b["region"] == "DATA"]
    # KODE + RES (reset-stub-regionen) Goes into the code file: both are code.
    code_blocks = [b for b in blocks if b["region"] in ("KODE", "RES")]
    res_blocks = [b for b in blocks if b["region"] == "RES"]

    outdir = os.path.join(BASE, "common")
    os.makedirs(outdir, exist_ok=True)

    crcs = {k: crc32(v) for k, v in roms.items()}

    # ------------------------------------------------------------------ #
    # shared-data.inc
    # ------------------------------------------------------------------ #
    data_path = os.path.join(outdir, "shared-data.inc")
    with open(data_path, "w") as f:
        f.write("""\
; ============================================================================
; FELLES DATA-BLOKKE — RC759 v2.1  <->  RC750 v4.3 / v6.0
;
; Dokumentations-artfakt: blokke byte-identiske på tværs af alle tre PROMs,
; fra DATA-regionen (0x0000-0x3843). Indholdet er iAPX186-diagnostik-meddelelser
; (snooper-menu, 8259/Timer/DMA-test, diskfejl) plus binær data.
;
; STANDALONE: inkluderes IKKE af build-oraklerne (bootrom.a86 / rc750v43.a86 /
; rc750v60.a86 forbliver byte-eksakte). Formaalet er at dokumentere den delte
; herkomst af de eksterne binære artifakter.
;
; Provenans-format:  v2.1 0xXXXX = v4.3 0xYYYY = v6.0 0xZZZZ  (længde B)
; Blokkene er position-uafhængige (relative spring + faste immediates).
;
; Genereret af tools/gen_common_includes.py — ikke-redigerbar.
; PROMs (roms/):
;   RC759 v2.1  ROA956/ROA955  crc32 %s
;   RC750 v4.3  ROD398/ROD399  crc32 %s
;   RC750 v6.0  ROE114/ROE115  crc32 %s
; ============================================================================

""" % (crcs["v2.1"], crcs["v4.3"], crcs["v6.0"]))

        for i, b in enumerate(data_blocks, 1):
            f.write("; ----------------------------------------------------------------------------\n")
            f.write("; DATA-BLOK %03d:  v2.1 0x%04X = v4.3 0x%04X = v6.0 0x%04X  (%d B)\n"
                    % (i, b["v21"], b["v43"], b["v60"], b["len"]))
            kind = "streng" if b["pr"] > 0.85 else "binær data"
            f.write(";   [%s]  %s\n" % (kind, first_words(b["chunk"])))
            if b["pr"] > 0.5:
                f.write(";   læsbart:\n")
                for tl in text_lines(b["chunk"]):
                    f.write(tl + "\n")
            f.write("shared_data_%04X:\n" % b["v21"])
            for dl in db_lines(b["chunk"], 8):
                f.write(dl + "\n")
            f.write("\n")

        f.write("; --- fælles data-blokke: %d ---\n" % len(data_blocks))
        f.write("END\n")

    # ------------------------------------------------------------------ #
    # shared-code.inc
    # ------------------------------------------------------------------ #
    code_path = os.path.join(outdir, "shared-code.inc")
    with open(code_path, "w") as f:
        f.write("""\
; ============================================================================
; FELLES KODE-BLOKKE — RC759 v2.1  <->  RC750 v4.3 / v6.0
;
; Dokumentations-artfakt: blokke byte-identiske på tværs af alle tre PROMs,
; fra KODE-regionen (0x3844-0x7A2C). Blokkene er position-uafhængige
; (relative spring + faste immediates) og indeholder ingen PROM-relative
; absolute adresser — ellers ville de ikke være byte-identiske på forskellige
; offsets.
;
; STANDALONE: inkluderes IKKE af build-oraklerne. Formaalet er at dokumentere
; den delte herkomst af de eksterne binære artifakter.
;
; Provenans-format:  v2.1 0xXXXX = v4.3 0xYYYY = v6.0 0xZZZZ  (længde B)
;
; NB: variants-disassembleringen er regionsbaseret (statistik, ikke et fuldt
; listings-niveau), saa blokkeerne her er dokumenteret som bytes + provenans,
; ikke decode dem. Byte-direktiverne er ground truth.
;
; Genereret af tools/gen_common_includes.py — ikke-redigerbar.
; PROMs (roms/):
;   RC759 v2.1  ROA956/ROA955  crc32 %s
;   RC750 v4.3  ROD398/ROD399  crc32 %s
;   RC750 v6.0  ROE114/ROE115  crc32 %s
; ============================================================================

""" % (crcs["v2.1"], crcs["v4.3"], crcs["v6.0"]))

        for i, b in enumerate(code_blocks, 1):
            f.write("; ----------------------------------------------------------------------------\n")
            reg_tag = "" if b["region"] == "KODE" else "  [reset-stub-region]"
            f.write("; KODE-BLOK %03d:  v2.1 0x%04X = v4.3 0x%04X = v6.0 0x%04X  (%d B)%s\n"
                    % (i, b["v21"], b["v43"], b["v60"], b["len"], reg_tag))
            f.write("shared_code_%04X:\n" % b["v21"])
            for dl in db_lines(b["chunk"], 16):
                f.write(dl + "\n")
            f.write("\n")

        f.write("; --- fælles kode-blokke: %d ---\n" % len(code_blocks))
        f.write("END\n")

    # ------------------------------------------------------------------ #
    # README.md
    # ------------------------------------------------------------------ #
    total_bytes = sum(b["len"] for b in blocks)
    readme_path = os.path.join(outdir, "README.md")
    with open(readme_path, "w") as f:
        f.write("""\
# Fælles include-filer — RC759 v2.1 <-> RC750 v4.3/v6.0

Dokumentations-artfakter, der identicerer og fastholder det indhold (kode +
data) som er **byte-identisk på tværs af** RC759 v2.1 og begge RC750 boot-PROMs.

## formål

RC759- og RC750-boot-PROMs deler et betydeligt fælles indhold — et
diagnostik-/test-rammeværk (snooper, 8259/Timer/DMA/RAM-test, diskfejl-
meddelelser) + fælles kode-blokke. Disse include-filer dokumenterer det fælles
indhold i assembly-syntax, med provenans (hvilken blok ligger hvor i hver PROM).

**Standalone:** filerne inkluderes *ikke* af build-oraklerne
(`uasm/bootrom.a86`, `uasm/rc750v43.a86`, `uasm/rc750v60.a86`), som forbliver
byte-eksakte og urørte. De er et parallelt dokumentations-lag, ikke en
produktionsændring.

## filer

| fil | indhold |
|---|---|
| `shared-data.inc` | %d delte blokke fra DATA-regionen (0x0000-0x3843): strenge + binær data |
| `shared-code.inc` | %d delte blokke fra KODE-regionen (0x3844-0x7A2C) + reset-stub-regionen |

## metode

`tools/gen_common_includes.py` bruger `tools/rom_overlap_scan.py`'s `scan()`:
maksimale byte-identiske undertekster >=16 B med Shannon-entropi-filter (H>=3.0,
fravælser 0xFF-huller o.l.). Vi beholder kun blokke der forekommer i **begge**
RC750-sammenligninger (trevejs-fælles kerne: v2.1 == v4.3 == v6.0). Hver emitérde
blok assertes byte-identisk mod alle tre PROMs under generering.

**Position-uafhængighed:** blokkene er byte-identiske på forskellige offsets, så
de kan kun indeholde relative spring + faste immediates (I/O-porte som 0xFFC0,
hardware-konstanter) — ingen PROM-relative absolute adresser (dem ville bryde
byte-identiteten). Derfor kan de deles trygt.

## kilde-PROMs

| PROM | fil | crc32 | rolle |
|---|---|---|---|
| RC759 v1-2.1 | `roms/RC759-ROM-v1-2.1_ROA956-ROA955.rom` | `%s` | den rekonstruerede (bootrom.a86) |
| RC750 v4.3 | `roms/RC750_V4.3-linear_ROD398-ROD399.rom` | `%s` | RC750 partner |
| RC750 v6.0 | `roms/RC750_ROM_v6.0-ROE114-ROE115.rom` | `%s` | RC750 senior |

## inventar

- **Trevejs-blokke (i alle tre):** %d blokke, %d byte i alt.
- **Største fordeling:** de største blokke udgør en væsentlig del af
  bytemængden; de mange små (16-31 B) er typisk korte fælles sekvenser
  (error-koder, små strenge).

### fuldt inventar (trevejs-blokke)

| # | v2.1 | v4.3 | v6.0 | længde | region | type | indhold |
|---:|---|---|---|---:|---|---|---|
""" % (len(data_blocks), len(code_blocks),
       crcs["v2.1"], crcs["v4.3"], crcs["v6.0"],
       len(blocks), total_bytes))

        for i, b in enumerate(blocks, 1):
            kind = "streng" if b["pr"] > 0.85 else ("data" if b["region"] == "DATA" else "kode")
            f.write("| %d | 0x%04X | 0x%04X | 0x%04X | %d | %s | %s | %s |\n"
                    % (i, b["v21"], b["v43"], b["v60"], b["len"], b["region"],
                       kind, first_words(b["chunk"])))

        f.write("""

## verifikation

Generatoren verificer'er byte-identitet mod alle tre PROMs under kørsel (asserts). For håndverifikation:

```bash
python3 tools/gen_common_includes.py   # regenerér + verificér (asserts)
```

Hver `shared_data_XXXX:` / `shared_code_XXXX:`-label i .inc-filerne svarer til
v2.1-offset 0xXXXX; provenans-kommentaren over hver blok angiver de matchende
v4.3/v6.0-offsets.

## regenerering

```bash
python3 tools/gen_common_includes.py
```

Skriver `shared-data.inc`, `shared-code.inc` og dette README. Filernes
indholdsord er deterministiske (kørt kørsel -> identisk output).
""")

    print(f"trevejs-blokke: {len(blocks)}  (DATA {len(data_blocks)}, "
          f"KODE+RES {len(code_blocks)} [heraf RES {len(res_blocks)}])")
    print(f"i alt: {total_bytes} byte")
    print(f"skrevet: {data_path}")
    print(f"skrevet: {code_path}")
    print(f"skrevet: {readme_path}")


if __name__ == "__main__":
    main()