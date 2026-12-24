---
name: reference_infozip_cpm86_corner_oracle
description: CP/M-86 Info-ZIP corner-test, filnavneoversættelse og uafhængigt byte-orakel
metadata:
  type: reference
---

# CP/M-86 Info-ZIP corner-orakel

Den 2026-12-24 blev `infozip-av`'s CP/M-86-port merget til forkens
standardgren `pkav`. En frisk `UNZIP.CMD` blev bygget med `build-cpm86.sh`
i en isoleret worktree og kørt under `emu2-cpm86`.

`UNZIP -t CORNER.ZIP` rapporterede ingen fejl, og `UNZIP -o CORNER.ZIP`
udpakkede alle 16 filer. De udtrukne bytes blev sammenlignet med Python
`zipfile` som uafhængigt dekompressionsorakel. Filnavnet `W8K+1.DAT` i ZIP
oversættes af `unzip60/cpm86/cpm86.c` til `W8K_1.DAT`; sammenlign bytes
mod dette navn, ikke mod det oprindelige navn. Den første kontrol forventede
fejlagtigt det oprindelige navn.

Headless emu2 advarede om manglende `/dev/tty`, men gæsten afsluttede med
status 0. Se `reference_emu2_tty_fatal_headless.md`. CP/M-86-portens
tidsstempelbevarelse blev ikke testet; se `infozip-av/tests/corner/PLAN.md`.
Søg efter `corner-orakel`, `W8K_1.DAT` eller `CP/M-86 Info-ZIP` i
`tasks/memory/` for at finde denne note.
