#!/usr/bin/env bash
# Byg XIOS1.CON og XIOS4.CON fra 11 selvstændige UASM-moduler + DRI LINK-86 v1.4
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
UASM="${UASM:-$UASM_DEF}"
if [ ! -x "$UASM" ]; then
    if [ -x "$ROOT_DIR/scratch/tools/uasm" ]; then
        UASM="$ROOT_DIR/scratch/tools/uasm"
    elif command -v uasm >/dev/null 2>&1; then
        UASM="$(command -v uasm)"
    fi
fi
EMU2="${EMU2:-$ROOT_DIR/emu2-cpm86/emu2}"
LINK86="$CCPM_DIR/dri/tools/link86.cmd"
DIST_KIT="$CCPM_DIR/dist/genccpm-kit"

MODULES=(header keyboard display window mouse disk serial rtc init cassette crtdata)

if [ ! -x "$UASM" ]; then
    echo "FEJL: uasm ikke fundet ved $UASM" >&2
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
    local ncons="$1"
    local outname="$2"
    local oracle="$3"

    echo "=== Bygger ${outname}.CON (NUM_VIR_CONS=${ncons}) af ${#MODULES[@]} UASM-moduler + LINK-86 ==="
    local objs=()
    for mod in "${MODULES[@]}"; do
        local up
        up="$(echo "$mod" | tr '[:lower:]' '[:upper:]')"
        (
            cd "$SCRIPT_DIR"
            "$UASM" -q -nomlib -omf -DNUM_VIR_CONS="$ncons" -I. \
                -Fo="$TMP_DIR/${up}.OBJ" "${mod}.asm"
        )
        objs+=("$up")
    done

    local link_list
    link_list="$(IFS=,; echo "${objs[*]}")"

    (
        cd "$TMP_DIR"
        "$EMU2" link86.cmd "${outname}=${link_list} [DATA[ORIGIN[0]]]" > /dev/null
        local lower
        lower="$(echo "$outname" | tr '[:upper:]' '[:lower:]')"
        for f in [xX][iI][oO][sS]"$ncons".[cC][mM][dD]; do
            if [ -f "$f" ] && [ "$f" != "${lower}.cmd" ]; then
                mv -f "$f" "${lower}.cmd"
            fi
            break
        done
    )

    local built="$TMP_DIR/$(echo "$outname" | tr '[:upper:]' '[:lower:]').cmd"
    if cmp -s "$built" "$oracle"; then
        local sz sha
        sz=$(wc -c < "$built" | tr -d ' ')
        sha=$(shasum -a 256 "$built" | awk '{print $1}')
        echo "  [OK] ${outname}.CON ($sz bytes, sha256=$sha) — 100% byte-identisk!"
    else
        local ndiff sz_b sz_o
        sz_b=$(wc -c < "$built" | tr -d ' ')
        sz_o=$(wc -c < "$oracle" | tr -d ' ')
        ndiff=$(cmp -l "$built" "$oracle" 2>/dev/null | wc -l | tr -d ' ' || true)
        echo "  [FEJL] ${outname}.CON afviger! built=${sz_b}B oracle=${sz_o}B diffs=${ndiff}" >&2
        cmp -l "$built" "$oracle" 2>/dev/null | head -n 15 >&2 || true
        FAIL=1
    fi
}

build_variant 1 "XIOS1" "$DIST_KIT/xios1.con"
build_variant 4 "XIOS4" "$DIST_KIT/xios4.con"

exit "$FAIL"
