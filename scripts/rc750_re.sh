#!/bin/sh
# rc750_re.sh -- launch MAME rc750 (RC750/SW1500 "Partner") for hardware RE.
#
# Sibling of rc759_boot_cpm.sh.  Hard-rule flags: -window -skip_gameinfo
# -sound none -- never invoke the MAME binaries raw (fullscreen SDL
# input-grab freeze incident 2026-10-19); this wrapper is the dedicated
# launcher for rc750 work.
#
# Disks: MAME writes back to floppy images (CP/M updates directories etc.),
# so the wrapper boots WORKING COPIES under mame/rc750_re/ and leaves the
# source images pristine.  RC750_FRESH=1 recreates the copies from source.
#
# Run from anywhere in the workspace:
#   sh scripts/rc750_re.sh                              # A: SW1500_2.0.imd
#   A_DISK=/path/disk1.imd B_DISK=/path/disk2.imd sh scripts/rc750_re.sh
#   MACHINE=rc750v6 sh scripts/rc750_re.sh              # v6.0 boot-PROM variant
#   sh scripts/rc750_re.sh -autoboot_script /abs/path/probe.lua
# Extra arguments are forwarded to MAME (probes, -verbose, ...).
set -e

WORKSPACE="$(cd "$(dirname "$0")/.." && pwd)"
MAME_DIR="$WORKSPACE/mame"
DISKDIR="$MAME_DIR/rc750_re"
A_DISK="${A_DISK:-$MAME_DIR/floppies/SW1500_2.0.imd}"
B_DISK="${B_DISK:-}"
# Machine to boot: rc750 (v4.3 boot PROM) or rc750v6 (v6.0 boot PROM variant).
MACHINE="${MACHINE:-rc750}"

mkdir -p "$DISKDIR"

# Binary selection: newest-mtime validating binary, same rule as
# rc759_boot_cpm.sh -- a stale binary built BEFORE a source fix still
# passes -validate (it only checks machine-config validity), so "first
# that validates" could silently shadow a fixed newer build.  Newest wins.
MAME_BIN="${MAME_BIN:-}"
if [ -z "$MAME_BIN" ]; then
    newest=0
    for cand in "$MAME_DIR/regnecentralend" "$MAME_DIR/regnecentralen" "$MAME_DIR/mame"; do
        if [ -x "$cand" ] && "$cand" -validate "$MACHINE" >/dev/null 2>&1; then
            mtime=$(stat -f %m "$cand" 2>/dev/null || stat -c %Y "$cand" 2>/dev/null || echo 0)
            if [ "$mtime" -ge "$newest" ]; then
                newest="$mtime"
                MAME_BIN="$cand"
            fi
        fi
    done
fi
if [ -z "$MAME_BIN" ]; then
    echo "ERROR: no MAME binary with the rc750 driver found in $MAME_DIR." >&2
    echo "Build one with:" >&2
    echo "  cd $MAME_DIR && make SUBTARGET=regnecentralen REGENIE=1 DEBUG=1 \\" >&2
    echo "    SOURCES=\"src/mame/regnecentralen/rc759.cpp,src/mame/regnecentralen/rc750.cpp\" \\" >&2
    echo "    TOOLS=1 SYMLEVEL=3 SYMBOLS=1 OSD=sdl -j10" >&2
    exit 1
fi

# Copy a source image to the working dir (idempotent unless RC750_FRESH=1).
# Images already living in DISKDIR are used in place.
prepare_disk() {
    _src="$1"
    case "$_src" in
        "$DISKDIR"/*) printf '%s\n' "$_src"; return ;;
    esac
    if [ ! -f "$_src" ]; then
        echo "ERROR: disk image not found: $_src" >&2
        exit 1
    fi
    _dst="$DISKDIR/$(basename "$_src")"
    if [ "${RC750_FRESH:-0}" = 1 ] || [ ! -f "$_dst" ]; then
        cp -f "$_src" "$_dst"
    fi
    printf '%s\n' "$_dst"
}

A_IMG=$(prepare_disk "$A_DISK")
if [ -n "$B_DISK" ]; then
    B_IMG=$(prepare_disk "$B_DISK")
fi

if [ -n "$B_IMG" ]; then
    exec "$MAME_BIN" "$MACHINE" \
        -rompath "$MAME_DIR/roms" \
        -flop1 "$A_IMG" \
        -flop2 "$B_IMG" \
        -window \
        -skip_gameinfo \
        -sound none \
        "$@"
else
    exec "$MAME_BIN" "$MACHINE" \
        -rompath "$MAME_DIR/roms" \
        -flop1 "$A_IMG" \
        -window \
        -skip_gameinfo \
        -sound none \
        "$@"
fi