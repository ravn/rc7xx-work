#!/usr/bin/env python3
"""
disassemble_bootrom.py — JSON-profil-drevet lineær disassembler for 8086/80186
boot-PROMs (32768 byte pr. profil).

Læser en profil-JSON (segmenter, labels, data-regioner, header) og producerer
et assembly-listing i det format, som forbruges af:
  - tools/verify_asm_coverage.py  (læses via env RC759_ASM)
  - archive/asm86_port.py         (senere, WP3)

FormatKontrakt (verificeret mod v2.1-baseline, som scorer 100% dækning):
  SEGMENT <NAVN> AT <EQU>      + ORG 0000h
  instruktionslinje: 4 spaces indent, lap til sidst  ; [IP:04X: BB BB ...]
                      hvor IP er SEGMENT-relative (rom_off - romFra + org)
  DB-linjer:         grupperet, max 8 byte, lap  ; [XXXXh] (first-byte-offset)
  TIMES <n> DB 0FFh: FF-lob med n >= ff_terskel, foregået af --- banner ---
  Labels:            <navn>: på egen linje ( ingen bytes )
  Blokkommentarer:   ; ---- / ; label (ROM: ..) / kommentar / ; ---- / label:

Self-coverage: hvert udsendte byte markeres i et mask over [0,32768); mangler
eller dubletmarkering -> exit 2 med de præcise intervaller.

Koer (fra tasks/rc759-bootprom/):
    python3 tools/disassemble_bootrom.py --profile profiles/rc750-4.3.json
"""

import argparse
import ctypes
import json
import os
import re
import sys

# Decode-kernen er genbrugt ordret fra den genfundne v2.1-værktøj
# (/tmp/disassemble_bootrom_recovered.py, linje 12-24) — DisOp skal være
# binær-kompatibel med libdis86.dylib's e86_disasm.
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

# Branch-mnemoniker hvis arg1 kan være et 4-heks-digit segment-IP-mål.
# Udgangspunktet er det genfundne værktøjs sæt, men libdis86's stavemåder
# afviger: den skriver JPO (ikke JNP) for opcode 7B og LOOPNZ (ikke LOOPNE)
# for E0, så begge former er tagget med. JMPF er bevidst udeladt: dets
# operand er enten indirekte memory (WORD [...]) eller langt seg:off, og
# int(arg1, 16) ville give en ValueError på dem.
BRANCH_OPS = {'CALL', 'JMP', 'JMPS', 'JMPN',
              'JO', 'JNO', 'JZ', 'JE', 'JNZ', 'JNE', 'JC', 'JB', 'JNAE',
              'JNC', 'JAE', 'JNB', 'JBE', 'JNA', 'JA', 'JNBE', 'JS', 'JNS',
              'JP', 'JPE', 'JNP', 'JPO', 'JL', 'JNGE', 'JGE', 'JNL', 'JLE',
              'JNG', 'JG', 'JNLE', 'LOOP', 'LOOPE', 'LOOPZ', 'LOOPNE',
              'LOOPNZ', 'JCXZ'}

ROM_SIZE = 0x8000
DB_PER_LINE = 8
DASH = "; " + "-" * 76

RE_LABEL_NAME = re.compile(r"^[A-Za-z_][\w.]*$")


def fail(msg):
    print("FEJL: " + msg, file=sys.stderr)
    sys.exit(1)


def coalesce(mask):
    """mask -> sorted list af (start, lengde) for de ulagte (0-)byte."""
    ranges, start = [], None
    for i, v in enumerate(mask):
        if not v and start is None:
            start = i
        elif v and start is not None:
            ranges.append((start, i - start))
            start = None
    if start is not None:
        ranges.append((start, len(mask) - start))
    return ranges


class Emitter:
    """Bygger output-linjer + map-linjer og fører self-coverage-masket."""

    def __init__(self, rom):
        self.rom = rom
        self.lines = []
        self.map_lines = []
        self.mask = bytearray(ROM_SIZE)
        # Tællere til slutrapporten
        self.n_insn = self.n_db = self.n_times = self.n_labels = 0
        self.n_regions = 0
        # Offsets med auto-genererede labels (--auto-label). Fås en
        # letvægts-emission (kun 'navn:'-linjen) i label() i stedet for det
        # tunge banner, saa ~1600 labels goer listingen laeselig.
        self.generated = set()

    def mark(self, start, end, what):
        """Markér dækkede byte; dublet =-fejler med det konkrete offset."""
        for i in range(start, end):
            if self.mask[i]:
                fail(f"dublet byte-dækning @ {i:04X}h ({what}) — "
                     f"decode-anomali? Undersøg ROM-byte'ene der.")
            self.mask[i] = 1

    def assert_rom(self, start, end, values):
        """Konsistens-assert: udsendte værdier == ROM'ets bytes (skulle altid
        være tilfældet, da alt genereres fra rom — men vi differer alligevel,
        så en senere refactor ikke kan indføje stille forkerte værdier)."""
        if list(self.rom[start:end]) != list(values):
            fail(f"udsendte værdier afviger fra ROM @ {start:04X}h")

    # --- linje-emittere ----------------------------------------------------

    def raw(self, text):
        self.lines.append(text)

    def map_add(self, off, segnavn, ip, hexbytes, kind):
        self.map_lines.append(
            f"{off:04X}  {segnavn}:{ip:04X}  {hexbytes}  {kind}")

    def insn(self, off, segnavn, ip, mnemonic, args, n):
        data = self.rom[off:off + n]
        self.assert_rom(off, off + n, data)
        hexbytes = " ".join(f"{b:02X}" for b in data)
        body = f"    {mnemonic:<7} {args:<28}"
        self.lines.append(f"{body:<60} ; [{ip:04X}: {hexbytes}]")
        self.map_add(off, segnavn, ip, hexbytes, mnemonic)
        self.mark(off, off + n, f"instruktion {mnemonic}")
        self.n_insn += 1

    def db_line(self, off, segnavn, ip, values, tail=""):
        """Én DB-linje: '    DB  0XXh, ...  ; [XXXXh] <tail>' (lap = første
        byte på linjen, segment-relative — oraklet læser base+lap)."""
        self.assert_rom(off, off + len(values), values)
        vals = ", ".join(f"0{b:02X}h" for b in values)
        body = f"    DB  {vals}"
        if len(body) < 40:
            body = body.ljust(40)
        hexbytes = " ".join(f"{b:02X}" for b in values)
        lap = f"; [{ip:04X}h]"
        self.lines.append(f"{body}{lap}" + (f" {tail}" if tail else ""))
        self.map_add(off, segnavn, ip, hexbytes, f"DB x{len(values)}")
        self.mark(off, off + len(values), "DB")
        self.n_db += 1

    def times(self, off, segnavn, ip, count):
        self.raw(f"; --- Padding: ubrugt PROM-plads, {count} byte 0FFh "
                 f"({off:04X}h - {off + count:04X}h) ---")
        self.raw(f"    TIMES {count} DB 0FFh")
        self.map_add(off, segnavn, ip, "FF", f"TIMES x{count}")
        self.mark(off, off + count, "TIMES")
        self.n_times += 1

    def label(self, off, segnavn, ip, name, comment_lines):
        if off in self.generated:
            # Auto-genereret label (--auto-label): kun navne-linjen, intet
            # banner. Map-sporbarhed bevaret (map_add) som semantiske labels.
            self.raw(f"{name}:")
            self.map_add(off, segnavn, ip, "", f"LABEL {name}")
            self.n_labels += 1
            return
        self.raw(DASH)
        self.raw(f"; {name} (ROM: {off:04X}h, {segnavn}:{ip:04X}h)")
        for c in comment_lines:
            self.raw(c)
        self.raw(DASH)
        self.raw(f"{name}:")
        self.map_add(off, segnavn, ip, "", f"LABEL {name}")
        self.n_labels += 1


class _CollectEmitter:
    """Null-emitter til --auto-label's indsamlings-pas.

    Goerpraekcis samme sweep_kode-traversering som Emitter (samme decode,
    samme pos-progression), men kasserer al output. Har derfor kun brug for
    .rom (sweep_kode laeser em.rom) + no-op-metoder. Coverage-mask og
    ROM-assert springes over - output-passen foerer dem allerede."""

    def __init__(self, rom):
        self.rom = rom
        self.n_insn = self.n_db = self.n_times = self.n_labels = 0
        self.n_regions = 0

    def raw(self, *args):
        pass

    def map_add(self, *args):
        pass

    def mark(self, *args):
        pass

    def assert_rom(self, *args):
        pass

    def insn(self, *args):
        pass

    def db_line(self, *args):
        pass

    def times(self, *args):
        pass

    def label(self, *args):
        pass


def parse_org(org_str):
    """'0000h' -> 0. Org er altid hex med h-suffiks i profilerne."""
    try:
        return int(org_str.rstrip("hH"), 16)
    except ValueError:
        fail(f"ulovlig org-værdi: {org_str!r}")


def load_profile(path):
    with open(path, encoding="utf-8") as f:
        prof = json.load(f)
    for key in ("navn", "rom", "header", "segmenter"):
        if key not in prof:
            fail(f"profil mangler nøglen {key!r}: {path}")
    prof.setdefault("labels", {})
    prof.setdefault("blokkommentarer", {})
    prof.setdefault("data_regioner", [])
    prof.setdefault("ff_terskel", 64)
    return prof


def resolve_rom(prof_path, prof, rom_override):
    """ROM-sti: --rom vinder; ellers relativ profilekatalog, taskrod, eller
    absolut. Fejler højt med alle forsøgte stier."""
    if rom_override:
        if not os.path.isfile(rom_override):
            fail(f"ROM ikke fundet: {rom_override}")
        return rom_override
    rel = prof["rom"]
    pdir = os.path.dirname(os.path.abspath(prof_path))
    cands = [rel if os.path.isabs(rel) else None,
             os.path.join(pdir, rel),
             os.path.join(os.path.dirname(pdir), rel)]
    tried = []
    for c in cands:
        if c and os.path.isfile(c):
            return c
        if c:
            tried.append(c)
    fail("ROM ikke fundet: " + rel + " (prøvede: " + ", ".join(tried) + ")")


def validate_segments(prof):
    """Segmenterne skal flise [0,32768) præcist — ingen huller, ingen
    overlap. Fejler præcist med de manglende/overdækkede intervaller."""
    segs = prof["segmenter"]
    if not segs:
        fail("profilen har ingen segmenter")
    seen = set()
    for s in segs:
        for key in ("navn", "at", "org", "romFra", "romTil", "mode"):
            if key not in s:
                fail(f"segment {s.get('navn', '?')} mangler felt {key!r}")
        if s["navn"] in seen:
            fail(f"dobbelt segmentnavn: {s['navn']}")
        seen.add(s["navn"])
        if s["mode"] not in ("data", "kode"):
            fail(f"segment {s['navn']}: mode skal være 'data' eller "
                 f"'kode', ikke {s['mode']!r}")
        if not (0 <= s["romFra"] < s["romTil"] <= ROM_SIZE):
            fail(f"segment {s['navn']}: romFra/romTil uden for [0,{ROM_SIZE:X}h]")
    # Dækning som maske giver både overlap- og hul-rapport i ét løb
    cover = bytearray(ROM_SIZE)
    overlaps = []
    for s in segs:
        for i in range(s["romFra"], s["romTil"]):
            if cover[i]:
                overlaps.append(i)
            cover[i] = 1
    if overlaps:
        # Sammenhængende overlap-intervaller, præcise og sorterede
        runs = []
        start = prev = overlaps[0]
        for i in overlaps[1:]:
            if i == prev + 1:
                prev = i
            else:
                runs.append((start, prev - start + 1))
                start = prev = i
        runs.append((start, prev - start + 1))
        fail("segmenter overlapper: "
             + ", ".join(f"{a:04X}h+{n}" for a, n in runs))
    holes = coalesce(cover)
    if holes:
        fail("segmenter dækker ikke hele ROMmet — huller: "
             + ", ".join(f"{a:04X}h+{n}" for a, n in holes)
             + " (flisning af [0000h - 8000h) påkrævet)")


def validate_extras(prof):
    """Labels, blokkommentarer og data-regioner: range- og navnevalidering."""
    labels = {}
    for k, name in prof["labels"].items():
        off = int(k, 0) if isinstance(k, str) else int(k)
        if not (0 <= off < ROM_SIZE):
            fail(f"label-offset uden for ROM: {k}")
        if not RE_LABEL_NAME.match(name):
            fail(f"ulovligt labelnavn {name!r} (kræver "
                 f"[A-Za-z_][\\w.]*)")
        if off in labels:
            fail(f"to labels på samme offset {off:04X}h: "
                 f"{labels[off]} og {name}")
        labels[off] = name
    comments = {}
    for k, lines_ in prof["blokkommentarer"].items():
        off = int(k, 0) if isinstance(k, str) else int(k)
        if not (0 <= off < ROM_SIZE):
            fail(f"blokkommentar-offset uden for ROM: {k}")
        if not isinstance(lines_, list) or not lines_:
            fail(f"blokkommentar @ {k} skal være en ikke-tom liste")
        for c in lines_:
            # Oraklet (verify_asm_coverage) tolker kun ';'-linjer som tekst;
            # en linje uden ';' kan blive fortolket som kode.
            if not c.lstrip().startswith(";"):
                fail(f"blokkommentar-linje starter ikke med ';': {c!r}")
        comments[off] = list(lines_)
    unknown = set(comments) - set(labels)
    if unknown:
        fail("blokkommentarer uden label på samme offset: "
             + ", ".join(f"{o:04X}h" for o in sorted(unknown)))
    regions = []
    for r in prof["data_regioner"]:
        for key in ("fra", "til"):
            if key not in r:
                fail(f"data_region mangler {key!r}: {r}")
        # Accepter både JSON-int og "0x.."-streng (int(x, 0) kræver streng)
        _i = lambda v: int(v, 0) if isinstance(v, str) else int(v)
        fra, til = _i(r["fra"]), _i(r["til"])
        if not (0 <= fra < til <= ROM_SIZE):
            fail(f"data_region uden for ROM: {r}")
        regions.append({"fra": fra, "til": til,
                        "kommentar": r.get("kommentar", "")})
    # Ingen indbyrdes overlap i data-regioner
    regions.sort(key=lambda r: r["fra"])
    for a, b in zip(regions, regions[1:]):
        if b["fra"] < a["til"]:
            fail(f"data_regioner overlapper: {a['fra']:04X}h-{a['til']:04X}h "
                 f"og {b['fra']:04X}h-{b['til']:04X}h")
    # Hver region skal ligge i ét og samme segment (validate segments sikrer
    # at segmenter fliserer ROMmet, så "eget segment" er entydigt)
    segs = prof["segmenter"]
    for r in regions:
        ok = any(s["romFra"] <= r["fra"] and r["til"] <= s["romTil"]
                 for s in segs)
        if not ok:
            fail(f"data_region {r['fra']:04X}h-{r['til']:04X}h ligger ikke "
                 f"inden i ét segment (eller spænder over segmentgrænser)")
    return labels, comments, regions


def segment_of(segs, off):
    for s in segs:
        if s["romFra"] <= off < s["romTil"]:
            return s
    fail(f"offset {off:04X}h ligger i ingen segment")


def ip_of(seg, off):
    """Segment-relative IP: org + (off - romFra)."""
    return seg["_org"] + (off - seg["romFra"])


def emit_label_at(em, segs, labels, comments, off, emitted):
    """Udsend label (+evt. blokkommentar) hvis ét findes på off. Returnerer
    True hvis noget blev sendt (og off så er 'forbrugt' som positionsmarker)."""
    if off not in labels or off in emitted:
        return False
    seg = segment_of(segs, off)
    em.label(off, seg["navn"], ip_of(seg, off), labels[off],
             comments.get(off, []))
    emitted.add(off)
    return True


def emit_db_block(em, segs, labels, comments, fra, til, emitted,
                  tail_first="", banner_navn=None):
    """Udsend [fra,til) som DB-linjer, max 8 byte pr. linje. Labels inde i
    blokken deler linjen (label-linjen bærer ingen bytes)."""
    if banner_navn is not None:
        em.raw(f"; --- {banner_navn}: dataomraade "
               f"({fra:04X}h - {til:04X}h) ---")
    off = fra
    first = True
    while off < til:
        # Del linjen ved et label, der falder inden for denne linjes interval
        line_end = min(off + DB_PER_LINE, til)
        split = None
        for lo in range(off + 1, line_end):
            if lo in labels and lo not in emitted:
                split = lo
                break
        tail = tail_first if first else ""
        seg = segment_of(segs, off)
        stop = line_end if split is None else split
        em.db_line(off, seg["navn"], ip_of(seg, off), em.rom[off:stop], tail)
        first = False
        if split is not None:
            emit_label_at(em, segs, labels, comments, split, emitted)
            off = split
        else:
            off = line_end
    return


def sweep_data(em, prof, seg, labels, comments, regions, emitted):
    """mode 'data': alle byte udsendes som DB-linjer. Data-regioner tilføjer
    kun banner + komentar (bytes er allerede DB)."""
    segs = prof["_segs"]
    fra, til = seg["romFra"], seg["romTil"]
    off = fra
    while off < til:
        emit_label_at(em, segs, labels, comments, off, emitted)
        reg = region_at(regions, off)
        if reg and reg["fra"] == off:
            emit_db_block(em, segs, labels, comments,
                          off, min(reg["til"], til), emitted,
                          tail_first=reg["kommentar"],
                          banner_navn="Dataomraade")
            em.n_regions += 1
            off = reg["til"]
            continue
        line_end = min(off + DB_PER_LINE, til)
        emit_db_block(em, segs, labels, comments, off, line_end, emitted)
        off = line_end


def region_at(regions, off):
    for r in regions:
        if r["fra"] <= off < r["til"]:
            return r
    return None


def sweep_kode(em, prof, seg, labels, comments, regions, emitted, lib, op,
               collect=None, visited=None):
    """mode 'kode': lineær sweep romFra->romTil med e86_disasm.

    Prioritet pr. position: label (positionsmarker, ingen byte) ->
    data_region -> FF-run >= ff_terskel -> decode. Decoderens DB-mode
    (mnemonik 'DB' = data-lignende byte) samles i pending-buffer og
    flushes som rigtige DB-linjer, når ikke-DB kommer."""
    rom = em.rom
    ff_terskel = prof["ff_terskel"]
    segs = prof["_segs"]
    pos = seg["romFra"]
    end = seg["romTil"]
    pending = []          # [(start, byte)] — DB-kæde der bygges op

    def flush_pending():
        if pending:
            # Bufferen er per konstruktion kontante (pos går +1 pr. DB-Enhed);
            # split ved labels er håndteret af main-løkket før hver decode.
            start = pending[0][0]
            vals = [b for _, b in pending]
            em.db_line(start, seg["navn"], ip_of(seg, start), vals)
            pending.clear()

    while pos < end:
        # --auto-label indsamlings-pas: pos er netop ankommet til en
        # instruktions-/DB-enheds-start. Optegnes til placeability-tjekket.
        if visited is not None:
            visited.add(pos)
        if emit_label_at(em, segs, labels, comments, pos, emitted):
            flush_pending()
            continue
        reg = region_at(regions, pos)
        if reg:
            if reg["fra"] != pos:
                # En foregående enhed er løbet ind i regionen — decode-
                # anomali. Fail højt i stedet for at dække to gange.
                fail(f"position {pos:04X}h ligger INDVENDIG i data_region "
                     f"{reg['fra']:04X}h-{reg['til']:04X}h — en foregående "
                     f"decode har opslugt regionens first-byte(s). "
                     f"Overvej data_region justeret til instruktionsgrænsen.")
            flush_pending()
            emit_db_block(em, segs, labels, comments, pos, reg["til"],
                          emitted, tail_first=reg["kommentar"],
                          banner_navn="Dataomraade")
            em.n_regions += 1
            pos = reg["til"]
            continue
        # FF-run >= terskel -> TIMES (kun hvis runnen STARTER her)
        if rom[pos] == 0xFF:
            run = pos
            while run < end and rom[run] == 0xFF:
                run += 1
            if run - pos >= ff_terskel:
                flush_pending()
                em.times(pos, seg["navn"], ip_of(seg, pos), run - pos)
                pos = run
                continue
        # Decode
        raw_slice = rom[pos:min(pos + 16, len(rom))]
        buf = raw_slice + b"\x90" * (16 - len(raw_slice))
        lib.e86_disasm(ctypes.byref(op), buf, ip_of(seg, pos))
        n = min(op.dat_n if op.dat_n > 0 else 1, len(raw_slice))
        if n <= 0:
            fail(f"decode-anomali @ {pos:04X}h: n={n} (dat_n={op.dat_n})")
        mnemonic = op.op.decode("latin1", errors="replace").strip()
        if not mnemonic:
            fail(f"decode-anomali @ {pos:04X}h: tomt mnemonik "
                 f"(dat_n={op.dat_n})")
        if pos + n > end:
            fail(f"instruktion @ {pos:04X}h (n={n}) løber ind i næste "
                 f"segment (slutter på {pos + n:04X}h > {end:04X}h)")
        if mnemonic == "DB":
            # Decoderens data-fallback: 1 byte pr. enhed; samles og flushes
            # som DB-linje når næste unit ikke-DB er (eller segment-slut).
            if pending and pending[-1][0] != pos - 1:
                flush_pending()
            pending.append((pos, rom[pos]))
            pos += n
            continue
        flush_pending()
        arg1 = op.arg1.decode("latin1", errors="replace")
        arg2 = op.arg2.decode("latin1", errors="replace")
        # Gamle arg-felter overstår kaldet —arg_n er autoriteten
        if op.arg_n == 1:
            args = arg1
        elif op.arg_n >= 2:
            args = f"{arg1}, {arg2}"
        else:
            args = ""
        # Branch-mål -> labelnavn hvis målet er labelt (lap-byttes uændret)
        if mnemonic in BRANCH_OPS and len(arg1) == 4:
            try:
                target_ip = int(arg1, 16)
            except ValueError:
                target_ip = None
            if target_ip is not None:
                target_abs = target_ip - seg["_org"] + seg["romFra"]
                # --auto-label: optegn grene-malet (kun indsamlings-passen;
                # i output-passen er collect=None)
                if collect is not None:
                    collect.add(target_abs)
                if target_abs in labels:
                    args = labels[target_abs]
        em.insn(pos, seg["navn"], ip_of(seg, pos), mnemonic, args, n)
        pos += n
    flush_pending()


def auto_label_pass(rom, prof, labels, regions, lib, op):
    """--auto-label: indaml grene-maal og labelsat de placeable.

    ASM86 1.1 afviser rad hex som gren-maal (ENO 7) og kraever et symbolisk
    label ved hvert direkte CALL/JMP-maal. Passen goer en sweep over alle
    kode-segmenter med _CollectEmitter for at optegne (a) alle gren-maal og
    (b) alle instruktions-/DB-graenser (de boegte positioner). Derefter
    labelsatjes hvert maal der er *placeable*: falder det paa en graense (i
    `visited`), eller ligger det i en data-region / et data-segment, hvor
    emit_db_block/sweep_data kan splitte en DB-linje ved et label.

    Maal midt i en enhed kan ikke labelsatjes (sweeppen naar aldrig pos ==
    der) og lades som hex - de forbliver ENO 7, men det er et
    disassembler-recovery-problem, ikke et label-problem.

    Mutaterer `labels` in-place; returnerer {offset} af genererede labels
    (bruges af Emitter.generated for letvaegts-emission)."""
    collect, visited = set(), set()
    col_em = _CollectEmitter(rom)
    emitted = set()
    for seg in prof["_segs"]:
        if seg["mode"] == "kode":
            sweep_kode(col_em, prof, seg, labels, {}, regions, emitted,
                       lib, op, collect=collect, visited=visited)

    def placeable(off):
        if off in visited:
            return True
        for r in regions:
            if r["fra"] <= off < r["til"]:
                return True
        for s in prof["_segs"]:
            if s["mode"] == "data" and s["romFra"] <= off < s["romTil"]:
                return True
        return False

    generated = set()
    midunit = []
    for target in sorted(collect):
        if target in labels:
            continue                      # allerede semantisk labelt
        if placeable(target):
            labels[target] = f"L{target:04X}"
            generated.add(target)
        else:
            midunit.append(target)
    print(f"Auto-label: {len(generated)} placeable gren-maal labelsat som "
          f"L<off>; {len(midunit)} maal midt i en enhed forbliver hex: "
          + (", ".join(f"{o:04X}h" for o in midunit) if midunit else "ingen"))
    return generated


def main():
    ap = argparse.ArgumentParser(description="JSON-profil-drevet lineær "
                                 "disassembler for 8086/80186 boot-PROMs")
    ap.add_argument("--profile", required=True)
    ap.add_argument("--out")
    ap.add_argument("--map", dest="mapfile")
    ap.add_argument("--rom")
    ap.add_argument("--auto-label", dest="auto_label", action="store_true",
                    help="Generer et label for hvert gren-maal der falder paa "
                         "en instruktions-/DB-graense (ASM86 kraever symbolisk "
                         "gren-maal; rad hex giver ENO 7). Maal midt i en enhed "
                         "kan ikke labelsatjes og forbliver hex.")
    args = ap.parse_args()

    prof = load_profile(args.profile)
    navn = prof["navn"]
    rom_path = resolve_rom(args.profile, prof, args.rom)
    rom = open(rom_path, "rb").read()
    if len(rom) != ROM_SIZE:
        fail(f"ROM har {len(rom)} byte, forventede {ROM_SIZE}")

    validate_segments(prof)
    labels, comments, regions = validate_extras(prof)

    # Forhåndsudregnet org pr. segment (private_felt undgår at mangle i JSON)
    segs = prof["segmenter"]
    for s in segs:
        s["_org"] = parse_org(s["org"])
    prof["_segs"] = segs

    # Decode-bibliotek ligger ved siden af værktøjet (verificeret kopi)
    here = os.path.dirname(os.path.abspath(__file__))
    libpath = os.environ.get("DIS86_LIB") or os.path.join(here, "libdis86.dylib")
    if not os.path.isfile(libpath):
        fail(f"libdis86.dylib ikke fundet: {libpath}")
    lib = ctypes.CDLL(libpath)
    lib.e86_disasm.argtypes = [ctypes.POINTER(DisOp), ctypes.c_char_p,
                               ctypes.c_ushort]
    lib.e86_disasm.restype = None
    op = DisOp()

    # --auto-label: indaml gren-maal + graenser og labelsat de placeable,
    # FOER output-passen (ellers ville et label aldrig blive sendt, fordi
    # sweeppen allerede er passeret dets position).
    generated = set()
    if args.auto_label:
        generated = auto_label_pass(rom, prof, labels, regions, lib, op)

    em = Emitter(rom)
    em.generated = generated
    emitted = set()          # labels allerede udsendt (forhindrer loop)

    for line in prof["header"]:
        em.raw(line)
    em.raw("")

    for seg in segs:
        em.raw(f"SEGMENT {seg['navn']} AT {seg['at']}")
        em.raw(f"ORG {seg['org']}")
        em.raw("")
        if seg["mode"] == "data":
            sweep_data(em, prof, seg, labels, comments, regions, emitted)
        else:
            sweep_kode(em, prof, seg, labels, comments, regions, emitted,
                       lib, op)

    # ---- Self-coverage: alt i [0,32768) skal dækkes præcis én gang ----
    holes = coalesce(em.mask)
    covered = sum(em.mask)
    if holes:
        print("FEJL: ufuldstændig byte-dækning — udsendte intervaller "
              "dækker ikke:", file=sys.stderr)
        for a, n in holes:
            print(f"  {a:04X}h + {n} byte", file=sys.stderr)
        sys.exit(2)

    # Default u-dir: workspace scratch/tmp (ALDRIG /tmp — triggerer
    # security-prompt, feedback_temp_files_in_scratch.md). Skriptet ligger
    # i <root>/tasks/rc759-bootprom/tools/, saa root er 3 niveauer op.
    _root = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                         "..", "..", ".."))
    _defdir = os.path.join(_root, "scratch", "tmp", "rc750-wp1")
    out = args.out or os.path.join(_defdir, f"{navn}.asm")
    mapfile = args.mapfile or os.path.join(_defdir, f"{navn}.map")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    mapdir = os.path.dirname(mapfile)
    if mapdir:
        os.makedirs(mapdir, exist_ok=True)
    with open(out, "w", encoding="utf-8") as f:
        f.write("\n".join(em.lines) + "\n")
    with open(mapfile, "w", encoding="utf-8") as f:
        f.write("\n".join(em.map_lines) + "\n")

    segdesc = ", ".join(f"{s['navn']} {s['romFra']:04X}h-{s['romTil']:04X}h "
                        f"{s['mode']}" for s in segs)
    print(f"Profil   : {navn}")
    print(f"ROM      : {rom_path} ({len(rom)} byte)")
    print(f"ASM      : {out}")
    print(f"MAP      : {mapfile}")
    print(f"Segmenter: {len(segs)} behandlet ({segdesc})")
    print(f"Dækning  : {covered}/{ROM_SIZE} byte "
          f"({100.0 * covered / ROM_SIZE:.1f}%)")
    print(f"Linjer   : {em.n_insn} instruktionslinjer, {em.n_db} DB-linjer, "
          f"{em.n_times} TIMES-linjer, {em.n_labels} labels, "
          f"{em.n_regions} data-regioner")
    print("OK")


if __name__ == "__main__":
    main()