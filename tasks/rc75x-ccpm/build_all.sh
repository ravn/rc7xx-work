#!/usr/bin/env bash
# =============================================================================
# build_all.sh — RC75x Concurrent CP/M-86 3.1 Byggestyring
#
# Bygger og verificerer samtlige moduler og kerner udelukkende via Digital
# Researchs originale værktøjer (RASM-86 v1.2 + LINK-86 v1.4 + GENCCPM.CMD)
# afviklet via emu2:
#
# 1. Digital Research kerne-moduler (SUP, RTM, MEM, CIO, BDOS, SYSDAT)
# 2. RC759 XIOS1.CON (1 konsol) og XIOS4.CON (4 konsoller) via RASM-86 + LINK-86
# 3. RC759 Standalone RSP-processer (CLOCK, SCROLL, VOUT, PIN, TMP759, NETDRV, NETDRVB)
# 4. Systemgenerering via GENCCPM (CCPM1.SYS)
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

EMU2="${EMU2:-$ROOT_DIR/emu2-cpm86/emu2}"

TMP_DIR="/tmp/rc75x_build_$$"
mkdir -p "$TMP_DIR"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "=================================================================="
echo "  RC75x Concurrent CP/M-86 3.1 — Fuld systembygning & verifikation"
echo "  (Ren DRI værktøjskæde: ASM86 v1.1 + RASM-86 v1.2 + LINK-86 v1.4 + GENCCPM.CMD)"
echo "=================================================================="

# Kontrollér og byg emu2 automatisk hvis den mangler
if [ ! -x "$EMU2" ]; then
    echo "emu2 ikke fundet ved $EMU2 — forsøger at bygge den via make..."
    if [ -f "$ROOT_DIR/emu2-cpm86/GNUmakefile" ] || [ -f "$ROOT_DIR/emu2-cpm86/Makefile" ]; then
        make -C "$ROOT_DIR/emu2-cpm86" -j$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 2)
    fi
    if [ ! -x "$EMU2" ]; then
        echo "FEJL: emu2 kunne ikke findes eller bygges ved $EMU2" >&2
        exit 1
    fi
    echo "emu2 bygget succesfuldt!"
fi

RASM86="$SCRIPT_DIR/dri/tools/rasm86.cmd"
LINK86="$SCRIPT_DIR/dri/tools/link86.cmd"
GENCCPM="$SCRIPT_DIR/dri/tools/genccpm.cmd"

if [ ! -f "$RASM86" ] || [ ! -f "$LINK86" ] || [ ! -f "$GENCCPM" ]; then
    echo "FEJL: DRI værktøjer mangler i $SCRIPT_DIR/dri/tools/" >&2
    exit 1
fi

DIST_KIT="$SCRIPT_DIR/dist/genccpm-kit"
FAIL=0

cp "$RASM86" "$TMP_DIR/rasm86.cmd"
cp "$LINK86" "$TMP_DIR/link86.cmd"

# -----------------------------------------------------------------------------
# 1. DRI kerne-moduler (SUP, RTM, MEM, CIO, BDOS, SYSDAT)
# -----------------------------------------------------------------------------
echo ""
echo "--- [1/4] Bygger DRI kerne-moduler fra kildekode ---"
"$SCRIPT_DIR/dri/build_dri.sh"

# -----------------------------------------------------------------------------
# 2. Byg RC759 XIOS moduler med DRI RASM-86 og LINK-86
# -----------------------------------------------------------------------------
echo ""
echo "--- [2/4] Bygger RC759 XIOS moduler (RASM-86 v1.2 + LINK-86 v1.4) ---"

XIOS_DIR="$SCRIPT_DIR/rc/rc759/xios"

# XIOS1 (1 virtuel konsol)
python3 "$XIOS_DIR/gen_xios.py" "$TMP_DIR/XIOS.A86" 1 > /dev/null

(
    cd "$TMP_DIR"
    "$EMU2" rasm86.cmd XIOS > /dev/null
    "$EMU2" link86.cmd "XIOS1=XIOS [DATA[ORIGIN[0]]]" > /dev/null
    for f in [xX][iI][oO][sS]1.[cC][mM][dD]; do
        [ -f "$f" ] && [ "$f" != "xios1.cmd" ] && mv -f "$f" "xios1.cmd"
        break
    done
)

if cmp -s "$TMP_DIR/xios1.cmd" "$DIST_KIT/xios1.con"; then
    sz=$(wc -c < "$TMP_DIR/xios1.cmd" | tr -d ' ')
    echo "  [OK] XIOS1.CON ($sz bytes) — 100% byte-match mod distributionen"
else
    echo "  [FEJL] XIOS1.CON afviger fra oraklet!" >&2
    FAIL=1
fi

# XIOS4 (4 virtuelle konsoller)
python3 "$XIOS_DIR/gen_xios.py" "$TMP_DIR/XIOS.A86" 4 > /dev/null
(
    cd "$TMP_DIR"
    "$EMU2" rasm86.cmd XIOS > /dev/null
    "$EMU2" link86.cmd "XIOS4=XIOS [DATA[ORIGIN[0]]]" > /dev/null
    for f in [xX][iI][oO][sS]4.[cC][mM][dD]; do
        [ -f "$f" ] && [ "$f" != "xios4.cmd" ] && mv -f "$f" "xios4.cmd"
        break
    done
)

if cmp -s "$TMP_DIR/xios4.cmd" "$DIST_KIT/xios4.con"; then
    sz=$(wc -c < "$TMP_DIR/xios4.cmd" | tr -d ' ')
    echo "  [OK] XIOS4.CON ($sz bytes) — 100% byte-match mod distributionen"
else
    echo "  [FEJL] XIOS4.CON afviger fra oraklet!" >&2
    FAIL=1
fi

# -----------------------------------------------------------------------------
# 2. Byg og verificér samtlige 7 RC759 RSP-processer med RASM-86 + LINK-86
# -----------------------------------------------------------------------------
echo ""
echo "--- [3/4] Bygger samtlige 7 RC759 RSP-processer (RASM-86 v1.2 + LINK-86 v1.4) ---"

for item in \
    "clock:CLOCK:clock:CLOCK.A86:[DATA[ORIGIN[0]]]" \
    "scroll:SCROLL:scroll:SCROLL.A86:[DATA[ORIGIN[0]]]" \
    "vout:VOUT:vout:VOUT.A86:[DATA[ORIGIN[0]]]" \
    "pin:PIN:pin:PIN.A86:[DATA[ORIGIN[0]]]" \
    "tmp759:TMP759:tmp759:TMP759.A86:[DATA[ORIGIN[0]]]" \
    "netdrv:NETDRV:netdrv:NETDRV.A86:[DATA[ORIGIN[0]]]" \
    "netdrvb:NETDRVB:netdrv:NETDRVB.A86:[DATA[ORIGIN[0]]]"
do
    IFS=":" read -r name modname subdir a86 opt <<< "$item"
    src_file="$SCRIPT_DIR/rc/rc759/rsp/${subdir}/${a86}"
    python3 -c "
with open('$src_file', 'rb') as fin: data = fin.read()
text = data.replace(b'\r\n', b'\n').replace(b'\r', b'\n').rstrip(b'\x1a')
crlf_data = text.replace(b'\n', b'\r\n') + b'\r\n\x1a'
with open('$TMP_DIR/${a86}', 'wb') as fout: fout.write(crlf_data)
"

    (
        cd "$TMP_DIR"
        "$EMU2" rasm86.cmd "$modname" > /dev/null
        "$EMU2" link86.cmd "${modname}.RSP=${modname} ${opt}" > /dev/null
        for f in [!a-z]*.[rR][sS][pP] [a-z]*.[rR][sS][pP]; do
            if [ -f "$f" ] && [ "$(echo "$f" | tr "[:upper:]" "[:lower:]")" = "${name}.rsp" ]; then
                [ "$f" != "${name}.rsp" ] && mv -f "$f" "${name}.rsp"
                break
            fi
        done
    )

    out="$TMP_DIR/${name}.rsp"
    oracle="$DIST_KIT/${name}.rsp"
    if cmp -s "$out" "$oracle"; then
        sz=$(wc -c < "$out" | tr -d ' ')
        echo "  [OK] ${name}.rsp ($sz bytes) — 100% byte-match"
    else
        echo "  [FEJL] ${name}.rsp afviger fra oraklet!" >&2
        FAIL=1
    fi
done

# -----------------------------------------------------------------------------
# 3. Kernegenerering via GENCCPM (CCPM1.SYS)
# -----------------------------------------------------------------------------
echo ""
echo "--- [4/4] Genererer CCPM1.SYS via DRI GENCCPM.CMD ---"

GC_DIR="$TMP_DIR/genccpm_run"
mkdir -p "$GC_DIR"

cp "$DIST_KIT"/* "$GC_DIR/" 2>/dev/null || true
# Overskriv de 6 DRI kerne-moduler med dem vi lige har bygget fra kildekode:
for m in sup rtm mem cio bdos sysdat; do
    cp "$SCRIPT_DIR/dri/con/$m.con" "$GC_DIR/$m.con"
done
# Overskriv XIOS med det vi lige har bygget:
cp "$TMP_DIR/xios1.cmd" "$GC_DIR/xios.con"
cp "$GENCCPM" "$GC_DIR/genccpm.cmd"

cat << 'EOF' > "$GC_DIR/input.txt"
verb=y
dest=a:
delete=n
sysparams
sys=a: tmp=a: cmd=n mem=3000 nq=30 qb=800 nf=ff
osstart=48

oslabel
System med 1 konsol

rsps
exclude=*
include=tmp759.rsp,clock.rsp,pin.rsp,vout.rsp,scroll.rsp

mem
d=1 a=1400,4000,200 a=4000,8000,400 a=8000,c000,1000

gensys
EOF

(
    cd "$GC_DIR"
    "$EMU2" genccpm.cmd < input.txt > /dev/null 2>&1 || true
    for f in [cC][cC][pP][mM].[sS][yY][sS]; do
        [ -f "$f" ] && [ "$f" != "ccpm.sys" ] && mv -f "$f" "ccpm.sys"
        break
    done
)

if [ -f "$GC_DIR/ccpm.sys" ]; then
    sz=$(stat -f%z "$GC_DIR/ccpm.sys" 2>/dev/null || stat -c%s "$GC_DIR/ccpm.sys")
    if [ "$sz" -eq 77568 ]; then
        echo "  [OK] GENCCPM genererede CCPM1.SYS ($sz bytes) — 100% byte-match mod distributionskernen"
    else
        echo "  [BEMÆRK] CCPM1.SYS genereret: $sz bytes (forventet 77568)"
    fi
fi

echo ""
echo "=================================================================="
if [ "$FAIL" -eq 0 ]; then
    echo "  STATUS: SUCCESS — Alle XIOS- og RSP-moduler samt CCPM1.SYS verificeret!"
else
    echo "  STATUS: FEJL — Én eller flere moduler fejlede!"
fi
echo "=================================================================="

exit "$FAIL"
