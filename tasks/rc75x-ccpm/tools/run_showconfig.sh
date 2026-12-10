#!/bin/sh
# Wrapper: udskriver gyldig MAME-config (booter ikke emulator)
cd /Users/ravn/z80/mame
./regnecentralend rc759 -showconfig 2>&1
cd - >/dev/null
