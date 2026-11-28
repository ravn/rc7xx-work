#!/usr/bin/env bash
# Byg de standalone .RSP-moduler (CLOCK, PIN, SCROLL, TMP759, VOUT, NETDRV, NETDRVB) fra
# kilderne i rc/rc759/rsp/ og verificér byte-identitet mod SW1400-disk-oraklerne i
# dist/genccpm-kit/ (ekstraheret fra scratch/rc759-pce/images/disk2.img).
# Afslutter med exit 1 ved enhver fejl.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

DOCKER_BIN="${DOCKER_BIN:-docker}"
if [ -x "/Users/ravn/.docker/bin/docker" ]; then
    DOCKER_BIN="/Users/ravn/.docker/bin/docker"
fi
if [ -e "$HOME/.docker/run/docker.sock" ]; then
    export DOCKER_HOST="unix://$HOME/.docker/run/docker.sock"
fi

KIT="$SCRIPT_DIR/dist/genccpm-kit"
if [ ! -d "$KIT" ]; then
    echo "FEJL: Orakel-mappe mangler: $KIT" >&2
    exit 1
fi

fail=0
# Format: modul-navn:undermappe:kildefil
for item in \
    "clock:clock:clock_rsp.asm" \
    "pin:pin:pin_rsp.asm" \
    "scroll:scroll:scroll_rsp.asm" \
    "tmp759:tmp759:tmp759_rsp.asm" \
    "vout:vout:vout_rsp.asm" \
    "netdrv:netdrv:netdrv.asm" \
    "netdrvb:netdrv:netdrvb.asm"
do
    IFS=":" read -r m subdir src <<< "$item"
    out="$ROOT_DIR/scratch/tmp/${m}_built.rsp"
    mkdir -p "$ROOT_DIR/scratch/tmp"
    "$DOCKER_BIN" run --rm \
        -v "$ROOT_DIR:/work" \
        -w "/work/tasks/rc75x-ccpm/rc/rc759/rsp/${subdir}" \
        rc759-nasm \
        nasm -f bin -I. -I/work/tasks/rc75x-ccpm/rc/rc759/xios/ \
        -o "/work/scratch/tmp/${m}_built.rsp" "$src" > /dev/null

    if cmp -s "$out" "$KIT/${m}.rsp"; then
        echo "PASS ${m}.rsp ($(wc -c < "$out" | tr -d ' ') B)"
    else
        echo "FAIL ${m}.rsp"
        cmp "$out" "$KIT/${m}.rsp" || true
        fail=1
    fi
done
exit $fail
