#!/usr/bin/env bash
# Byg XIOS1.CON og XIOS4.CON fra xios.asm (samler 11 INCLUDE-filer) + DRI LINK-86 v1.4
# og verificér byte-identitet mod distributionsoraklerne.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CCPM_DIR="$(cd "$SCRIPT_DIR/../../.." && pwd)"
ROOT_DIR="$(cd "$CCPM_DIR/../.." && pwd)"

UASM_SRC="$CCPM_DIR/tools/uasm"
if [ "$(uname -s)" = "Darwin" ]; then
    UASM_DEF="$UASM_SRC/ClangUnixR/uasm"
else
    UASM_DEF="$UASM_SRC/GccUnixR/uasm"
fi
UASM_BIN="${UASM_BIN:-$UASM_DEF}"
if [ ! -x "$UASM_BIN" ]; then
    if [ -x "$ROOT_DIR/scratch/tools/uasm" ]; then
        UASM_BIN="$ROOT_DIR/scratch/tools/uasm"
    elif command -v uasm >/dev/null 2>&1; then
        UASM_BIN="$(command -v uasm)"
    fi
fi
EMU2="${EMU2:-$ROOT_DIR/emu2-cpm86/emu2}"
LINK86="$CCPM_DIR/dri/tools/link86.cmd"
DIST_KIT="$CCPM_DIR/dist/genccpm-kit"

if [ ! -x "$UASM_BIN" ]; then
    echo "FEJL: uasm ikke fundet ved $UASM_BIN" >&2
    exit 1
fi
if [ ! -x "$EMU2" ]; then
    echo "FEJL: emu2 ikke fundet ved $EMU2" >&2
    exit 1
fi

TMP_DIR="$ROOT_DIR/scratch/tmp/rc759_xios_uasm_$$"
mkdir -p "$TMP_DIR"
trap 'rm -rf "$TMP_DIR"' EXIT

cp "$LINK86" "$TMP_DIR/link86.cmd"
FAIL=0

build_variant() {
    local ver="$1"
    local ncons="$2"
    local outname="$3"
    local oracle="$4"
    local vdir="$TMP_DIR/v${ver}"
    mkdir -p "$vdir"
    cp "$LINK86" "$vdir/link86.cmd"

    echo "=== Bygger ${outname}.CON (XIOS_VER=${ver}, NUM_VIR_CONS=${ncons}) via xios.asm + LINK-86 ==="
    (
        cd "$SCRIPT_DIR"
        "$UASM_BIN" -q -nomlib -omf -DXIOS_VER="$ver" -DNUM_VIR_CONS="$ncons" -I. \
            -Fo="$vdir/${outname}.OBJ" "xios.asm"
    )

    (
        cd "$vdir"
        "$EMU2" link86.cmd "${outname}=${outname} [DATA[ORIGIN[0]]]" > /dev/null
        local lower
        lower="$(echo "$outname" | tr '[:upper:]' '[:lower:]')"
        for f in [xX][iI][oO][sS]"$ncons".[cC][mM][dD]; do
            if [ -f "$f" ] && [ "$f" != "${lower}.cmd" ]; then
                mv -f "$f" "${lower}.cmd"
            fi
            break
        done
    )

    local built="$vdir/$(echo "$outname" | tr '[:upper:]' '[:lower:]').cmd"
    local sz sha
    sz=$(wc -c < "$built" | tr -d ' ')
    sha=$(shasum -a 256 "$built" | awk '{print $1}')

    if [ ! -f "$oracle" ]; then
        echo "  [OK] ${outname}.CON ($sz bytes, sha256=$sha) — bygget (intet lokalt orakel ved $oracle)"
    elif cmp -s "$built" "$oracle"; then
        echo "  [OK] ${outname}.CON ($sz bytes, sha256=$sha) — 100% byte-identisk!"
    else
        local ndiff sz_o
        sz_o=$(wc -c < "$oracle" | tr -d ' ')
        if [ "$sz_o" -gt "$sz" ] && head -c "$sz" "$oracle" | cmp -s "$built" - && [ "$(tail -c +$((sz + 1)) "$oracle" | tr -d '\0' | wc -c | tr -d ' ')" = "0" ]; then
            echo "  [OK] ${outname}.CON ($sz bytes, sha256=$sha) — 100% byte-identisk! (+$((sz_o - sz))B trailing 0-padding i dist-fil)"
        else
            ndiff=$(cmp -l "$built" "$oracle" 2>/dev/null | wc -l | tr -d ' ' || true)
            echo "  [FEJL] ${outname}.CON afviger! built=${sz}B oracle=${sz_o}B diffs=${ndiff}" >&2
            cmp -l "$built" "$oracle" 2>/dev/null | head -n 15 >&2 || true
            FAIL=1
        fi
    fi
}

V22_DIR="$ROOT_DIR/scratch/tmp/sw1400-v2.2"
V31_DIR="$CCPM_DIR/dist/sw1400r3.1-d2"

build_variant 100 1 "XIOS1" "$CCPM_DIR/dist/sw1400-v1.2/xios.con"
build_variant 220 1 "XIOS1" "$V22_DIR/XIOS1.CON"
build_variant 220 4 "XIOS4" "$V22_DIR/XIOS4.CON"
build_variant 230 1 "XIOS1" "$DIST_KIT/xios1.con"
build_variant 230 4 "XIOS4" "$DIST_KIT/xios4.con"
build_variant 310 1 "XIOS1" "$V31_DIR/XIOS1.CON"
build_variant 310 4 "XIOS4" "$V31_DIR/XIOS4.CON"

exit "$FAIL"
