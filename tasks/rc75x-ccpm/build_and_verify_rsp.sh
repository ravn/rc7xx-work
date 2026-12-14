#!/usr/bin/env bash
# =============================================================================
# build_and_verify_rsp.sh — RC759 Resident System Processes (.RSP) Byggestyring
#
# Bygger og verificerer samtlige 7 RSP-moduler med UASM + DRI LINK-86 v1.4
# 100% byte-match mod distributionsoraklerne i dist/genccpm-kit/
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

EMU2="${EMU2:-$ROOT_DIR/emu2-cpm86/emu2}"
UASM_SRC="$SCRIPT_DIR/tools/uasm"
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

if [ ! -x "$UASM_BIN" ]; then
    echo "FEJL: uasm ikke fundet eller ikke eksekverbar ved $UASM_BIN" >&2
    exit 1
fi
if [ ! -x "$EMU2" ]; then
    echo "FEJL: emu2 ikke fundet ved $EMU2" >&2
    exit 1
fi

LINK86="$SCRIPT_DIR/dri/tools/link86.cmd"
DIST_KIT="$SCRIPT_DIR/dist/genccpm-kit"

TMP_DIR="$ROOT_DIR/scratch/tmp/rc75x_rsp_build_$$"
mkdir -p "$TMP_DIR"
trap 'rm -rf "$TMP_DIR"' EXIT

cp "$LINK86" "$TMP_DIR/link86.cmd"

fail=0
for item in \
    "clock:CLOCK:clock:clock.asm:" \
    "scroll:SCROLL:scroll:scroll.asm:" \
    "vout:VOUT:vout:vout.asm:" \
    "pin:PIN:pin:pin.asm:" \
    "tmp759:TMP759:tmp759:tmp759.asm:" \
    "netdrv:NETDRV:netdrv:netdrv.asm:-DNETDRV_REV=1" \
    "netdrvb:NETDRVB:netdrv:netdrv.asm:-DNETDRV_REV=2"
do
    IFS=":" read -r name modname subdir src def <<< "$item"
    rsp_dir="$SCRIPT_DIR/rc/rc759/rsp/${subdir}"
    (
        cd "$rsp_dir"
        if [ -n "$def" ]; then
            "$UASM_BIN" -q -nomlib -omf "$def" -I. -Fo="$TMP_DIR/${modname}.OBJ" "$src"
        else
            "$UASM_BIN" -q -nomlib -omf -I. -Fo="$TMP_DIR/${modname}.OBJ" "$src"
        fi
    )

    (
        cd "$TMP_DIR"
        "$EMU2" link86.cmd "${modname}.RSP=${modname} [DATA[ORIGIN[0]]]" > /dev/null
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
        fail=1
    fi
done

exit "$fail"
