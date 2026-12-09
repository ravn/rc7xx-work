#!/bin/bash
# =============================================================================
# build_dri.sh - Bygger Digital Research Concurrent CP/M-86 v3.1 kerne-moduler
#
# Genererer de 6 .CON moduler fra kildekode i tasks/rc75x-ccpm/dri/src/:
#   - SUP.CON    (ASM86 + filter_h86 + GENCMD)
#   - RTM.CON    (ASM86 + GENCMD)
#   - MEM.CON    (ASM86 + GENCMD)
#   - CIO.CON    (ASM86 + GENCMD)
#   - BDOS.CON   (RASM86 + LINK86)
#   - SYSDAT.CON (ASM86 + GENCMD)
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../../.." && pwd)"

EMU2="${EMU2:-$ROOT_DIR/emu2-cpm86/emu2}"
DRI_SRC="$SCRIPT_DIR/src"
DRI_TOOLS="$SCRIPT_DIR/tools"
DRI_CON="$SCRIPT_DIR/con"
DRI_V23="${DRI_V23:-0}"
DRI_OUT_DIR="${DRI_OUT_DIR:-$DRI_CON}"
if [ "$DRI_V23" = "1" ]; then
    DIST_ORACLE="$SCRIPT_DIR/../dist/sw1400-v2.3/disk2"
else
    DIST_ORACLE="$SCRIPT_DIR/../dist/genccpm-kit"
fi
mkdir -p "$DRI_OUT_DIR"

if [ ! -x "$EMU2" ]; then
    echo "emu2 ikke fundet ved $EMU2 — forsøger at bygge den via make..."
    if [ -f "$ROOT_DIR/emu2-cpm86/GNUmakefile" ] || [ -f "$ROOT_DIR/emu2-cpm86/Makefile" ]; then
        make -C "$ROOT_DIR/emu2-cpm86" -j$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 2)
    fi
    if [ ! -x "$EMU2" ]; then
        echo "FEJL: emu2 ikke fundet eller ikke eksekverbar: $EMU2" >&2
        exit 1
    fi
fi

BUILD_DIR="$ROOT_DIR/scratch/tmp/build_dri_kern_$$"
mkdir -p "$BUILD_DIR"
trap 'rm -rf "$BUILD_DIR"' EXIT

echo "=== Bygger 6 DRI kerne-moduler fra kildekode ==="
echo "Arbejdsmappe: $BUILD_DIR"

# Kopiér alle kilder og inkludefiler med sikring af CP/M CRLF + ^Z format
python3 -c "
import os, glob
src_dir = '$DRI_SRC'
dst_dir = '$BUILD_DIR'
for f in glob.glob(os.path.join(src_dir, '*')):
    if not os.path.isfile(f): continue
    bn = os.path.basename(f)
    with open(f, 'rb') as fin:
        data = fin.read()
    # Normalisér linjeskift til CRLF og afslut med CP/M EOF (^Z)
    text = data.replace(b'\r\n', b'\n').replace(b'\r', b'\n').rstrip(b'\x1a')
    crlf_data = text.replace(b'\n', b'\r\n') + b'\r\n\x1a'
    with open(os.path.join(dst_dir, bn), 'wb') as fout:
        fout.write(crlf_data)
"

export EMU2_DRIVE_A="$BUILD_DIR"
export EMU2_DEFAULT_DRIVE="A"

if [ "$DRI_V23" = "1" ]; then
    printf 'V23\tequ\t0ffffh\r\n\x1a' > "$BUILD_DIR/V23.EQU"
fi

cd "$BUILD_DIR"

# 1. RTM
echo "  [1/6] Assembling RTM..."
"$EMU2" "$DRI_TOOLS/asm86.cmd" "RTM.A86 \$SZPZ" >/dev/null
"$EMU2" "$DRI_TOOLS/gencmd.cmd" "RTM" >/dev/null
cp [rR][tT][mM].[cC][mM][dD] "$DRI_OUT_DIR/rtm.con"

# 2. MEM
echo "  [2/6] Assembling MEM..."
"$EMU2" "$DRI_TOOLS/asm86.cmd" "MEM.A86 \$SZPZ" >/dev/null
"$EMU2" "$DRI_TOOLS/gencmd.cmd" "MEM" >/dev/null
cp [mM][eE][mM].[cC][mM][dD] "$DRI_OUT_DIR/mem.con"

# 3. CIO
echo "  [3/6] Assembling CIO..."
"$EMU2" "$DRI_TOOLS/asm86.cmd" "CIO.A86 \$SZPZ" >/dev/null
"$EMU2" "$DRI_TOOLS/gencmd.cmd" "CIO" >/dev/null
cp [cC][iI][oO].[cC][mM][dD] "$DRI_OUT_DIR/cio.con"

# 4. BDOS (RASM-86 v1.2 + LINK-86 v1.4)
echo "  [4/6] Assembling og linking BDOS..."
"$EMU2" "$DRI_TOOLS/rasm86.cmd" BDOS >/dev/null
"$EMU2" "$DRI_TOOLS/link86.cmd" "BDOS.CON = BDOS [DATA[ORIGIN[0]]]" >/dev/null
if [ -f "BDOS.CON" ]; then
    cp BDOS.CON "$DRI_OUT_DIR/bdos.con"
elif [ -f "bdos.con" ]; then
    cp bdos.con "$DRI_OUT_DIR/bdos.con"
fi

# 5. SYSDAT
echo "  [5/6] Assembling SYSDAT..."
"$EMU2" "$DRI_TOOLS/asm86.cmd" "SYSDAT.A86 \$SZPZ" >/dev/null
"$EMU2" "$DRI_TOOLS/gencmd.cmd" "SYSDAT" >/dev/null
cp [sS][yY][sS][dD][aA][tT].[cC][mM][dD] "$DRI_OUT_DIR/sysdat.con"

# 6. SUP (ASM-86 v1.1 + udelad type 82 DSEG records + GENCMD)
echo "  [6/6] Assembling SUP..."
"$EMU2" "$DRI_TOOLS/asm86.cmd" "SUP.A86 \$SZPZ" >/dev/null
python3 -c "
import glob
h86_file = glob.glob('[sS][uU][pP].[hH]86')[0]
with open(h86_file, 'r', errors='ignore') as f:
    lines = [line.strip() for line in f if line.strip().startswith(':')]
kept = [l for l in lines if int(l[7:9], 16) != 0x82]
with open(h86_file, 'wb') as f:
    for l in kept:
        f.write((l + '\r\n').encode('ascii'))
    f.write(b'\x1a')
"
"$EMU2" "$DRI_TOOLS/gencmd.cmd" "SUP" >/dev/null
cp [sS][uU][pP].[cC][mM][dD] "$DRI_OUT_DIR/sup.con"

echo "=== Verificerer de 6 byggede DRI moduler mod $(basename "$DIST_ORACLE")/ oraklerne ==="
FAIL=0
for mod in rtm mem cio bdos sysdat sup; do
    gen="$DRI_OUT_DIR/$mod.con"
    oracle="$DIST_ORACLE/$mod.con"
    if cmp -s "$gen" "$oracle"; then
        echo "  OK: $mod.con matcher oraklet 100% byte-for-byte ($(wc -c < "$gen" | tr -d ' ') bytes)"
    else
        echo "  FEJL: $mod.con afviger fra oraklet!" >&2
        FAIL=1
    fi
done

if [ "$FAIL" -ne 0 ]; then
    echo "FEJL: Verifikation af DRI moduler mislykkedes!" >&2
    exit 1
fi

echo "=== Alle 6 DRI kerne-moduler bygget og verificeret! ==="
