#!/usr/bin/env bash
# =============================================================================
# build_and_verify_rsp.sh — RC759 Resident System Processes (.RSP) Byggestyring
#
# Bygger og verificerer samtlige 7 RSP-moduler med DRI RASM-86 v1.2 + LINK-86 v1.4
# 100% byte-match mod distributionsoraklerne i dist/genccpm-kit/
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

EMU2="${EMU2:-$ROOT_DIR/emu2-cpm86/emu2}"
if [ ! -x "$EMU2" ]; then
    echo "FEJL: emu2 ikke fundet ved $EMU2" >&2
    exit 1
fi

RASM86="$SCRIPT_DIR/dri/tools/rasm86.cmd"
LINK86="$SCRIPT_DIR/dri/tools/link86.cmd"
DIST_KIT="$SCRIPT_DIR/dist/genccpm-kit"

TMP_DIR="/tmp/rc75x_rsp_build_$$"
mkdir -p "$TMP_DIR"
trap "rm -rf \"$TMP_DIR\"" EXIT

cp "$RASM86" "$TMP_DIR/rasm86.cmd"
cp "$LINK86" "$TMP_DIR/link86.cmd"

fail=0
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
    cp "$src_file" "$TMP_DIR/${a86}"
    
    (
        cd "$TMP_DIR"
        "$EMU2" rasm86.cmd "$modname" > /dev/null
        "$EMU2" link86.cmd "${modname}.RSP=${modname} ${opt}" > /dev/null
    )
    
    out="$TMP_DIR/${name}.rsp"
    oracle="$DIST_KIT/${name}.rsp"
    if cmp -s "$out" "$oracle"; then
        sz=$(wc -c < "$out" | tr -d " ")
        echo "  [OK] ${name}.rsp ($sz bytes) — 100% byte-match"
    else
        echo "  [FEJL] ${name}.rsp afviger fra oraklet!" >&2
        fail=1
    fi
done

exit $fail
