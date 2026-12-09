#!/bin/sh
# Interactive MAME session for the user (hard-rule compliant wrapper).
set -e
MAME_DIR=/Users/ravn/z80/mame
DISK=${1:-/Users/ravn/z80/scratch/tmp/cpgennet-probe/bd66.img}
LUA=${2:-/Users/ravn/z80/scratch/tmp/cpgennet-probe/passive_rec.lua}
LOG=/Users/ravn/z80/scratch/tmp/cpgennet-probe/mame_out.txt
rm -f "$MAME_DIR/nvram/rc759/nvram"
cd "$MAME_DIR"
./regnecentralend rc759 \
    -bios 0 -skip_gameinfo -rompath roms \
    -flop1 "$DISK" \
    -autoboot_script "$LUA" \
    -seconds_to_run 900 \
    -sound none -window -nomax \
    2>&1 | tee "$LOG"
