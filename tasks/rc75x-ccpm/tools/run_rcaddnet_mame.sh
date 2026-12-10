#!/bin/sh
# Route-B: boot NETDRV-resident CCPM on MAME rc759, START0 auto-runs NETVEDL->RCADDNET
set -e
MAME_DIR=/Users/ravn/z80/mame
DISK=${1:-/Users/ravn/z80/scratch/tmp/cpgennet-probe/bd41-net.img}
LUA=${2:-/Users/ravn/z80/scratch/tmp/cpgennet-probe/rcaddnet_probe.lua}
LOG=/Users/ravn/z80/scratch/tmp/cpgennet-probe/mame_out.txt

rm -f "$MAME_DIR/nvram/rc759/nvram"
echo "NVRAM ryddet — tvinger autoboot; disk=$DISK"

cd "$MAME_DIR"
./regnecentralend rc759 \
    -bios 0 \
    -skip_gameinfo \
    -rompath roms \
    -flop1 "$DISK" \
    -autoboot_script "$LUA" \
    -seconds_to_run "${SEC:-240}" \
    -nothrottle \
    -sound none \
    -window \
    -nomax \
    2>&1 | tee "$LOG"
echo "Done. Log: $LOG ; Lua: /Users/ravn/z80/scratch/tmp/cpgennet-probe/mame_lua.log"
