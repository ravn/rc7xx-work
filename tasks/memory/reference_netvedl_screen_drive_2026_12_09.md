---
name: netvedl-screen-drive-2026-12-09
description: MAME rc759 sande skaerm-laesning via display-buffer 0x1A000; NETVEDL menu-model (bogstav=marker, CR=aktiver); Lua-API fakta; i82730 blok-laede
metadata:
  type: reference
---

# NETVEDL driverbar via sand skaerm-laesning (2026-12-09)

**Display-buffer (VERIFICERET, det vaesentlige gennembrud):** fysisk `0x1A000`,
24+ raekker a `320 byte` raekke-stride (160 ord). Ordets LO-byte = ASCII,
HI-byte = attrit (0x18 = normal, 0x10/0x08/0x01 = markoer/highlight-varianter).
Laes i Lua: `mem:read_u8(0x1A000 + row*320 + col*2)`. Blokkene around 0x4D000/0x4D400
er NETVEDLs EGEN render-buffer/datatemplate — de opdateres IKKE live og er
IKKE skaermen. (fundet af scan_disp.lua: stride-2 ASCII-soegning, "netparametre"
traeffede 0x1A400/0x1A53E/0x1A686.)

**NETVEDL menu-model (VERIFICERET):** menu-side 1 = A Hent / B Gem / C Udskriv /
D Indstilling netbrugersystem / E Indstilling netv{rtsystem / F netbruger-/netv{rtsystem,
fod "Tryk ESC for at returnere". G/H ("Ukonfigureret styresystem fra", "Generering
af netsystem til") pa side 2. **Bogstaver flytter kun markoeren; CR aktiverer**
('h' alene = ingen effekt x3; 'h'+CR gav dialog). Men markeren reagerede ikke pa
seq_pressed DOWN/UP/PGUP/PGDN — piletaster via `inp:seq_from_tokens/seq_pressed`
accepteres men UI ser dem ikke (endnu uafklaret; manual-session i gang).

**Lua-API i denne regnecentralend-build (VERIFICERET):**
- `manager.machine.devices[":maincpu"].spaces["program"]` -> `read_u8/read_u16` (IKKE read_byte).
- `emu.register_start` FINDES IKKE; `register_frame_done`/`register_periodic` virker.
- `manager.machine.screens[":screen"]` (560x261), `scr:snapshot("name")` -> PNG i `mame/snap/`
  (men denne model har ingen billed-input, ingen tesseract -> screenshot-vejen død for agenten).
- `inp:seq_from_tokens(name)` + `inp:seq_pressed(seq)` — **`seq_released` FINDES IKKE**
  (kald derpaa giver LUA ERROR og draeber den-periodiske callback -> run-away-lokke hvis
  dump-forst-post-kaeden ikke er fejltaalet).
- `manager.machine.natkeyboard:post("text")` og `post(string.char(13))` for CR.
- Lua-fejl = tavshed hvis `_o:flush()` udelades; syntaxfejl kun synlig i mame_out.txt
  ("Error loading autoboot script").

**NETVEDL-strenge (VERIFICERET):** eksekverer `RCGENNET RCGENNET.DEF` derefter `ADDNET`
(NOT RCADDNET som kommandonavn — ADDNET.CMD = rcaddnet-indhold virker); kraever
NETVEDL.RES; baerer NAVNENE `NETKONF.CNF` (512B parameterfil, skrives af B; indeholder
0xAD 'NETPARAM' 0xAD, "CCPM.SYS", "CCPMNET.SYS") — ORAKLET ccpm1r.sys indeholder IKKE
NETPARAM (ingen genvej). Dist-forskjelle: `dist/rr3.1-d2/netkonf` (128B) og `stdkonf`
(256B) er TEMPLATES med linjer `sys=a: tmp=a: cmd=n mem=3000 nq=30 qb=800 nf=ff`,
`osstart=48`, `a=1800,d000,400`, `e=netdrv.rsp` — Naermeste kilde til NETKONF-parametre.
`geninst.sub` er script-indhold.

**KØRT/FALSIFICERET:** SNET/RNET/RSNET/GENCCPM/NETDRV.RSP/ADDNET.CMD paa imagen
er ikke nok; a-h rækkefoelge irrelevant; flere CR'er løser ikke "Koerer".
Efter h+CR stod CCP-buffer 0x0D80/0x7000 stadig "NETVEDL CMDC" — kommandoen naaede
ALDRIG CCP. t=41 dump viste "NETK" ved A-linjen (filnavns-field paa Hent-rækken).

**i82730 (src/devices/video/i82730.cpp, laest men ikke udnyttet):** IBP ved 0xFFFFC/E,
CBP=IBP+2/4, LP=CBP+6/8 (list switch 0), naeste-CBP +14/16, m_sptr=(rw(lptr+2)<<16)|rw(lptr).
Ingen STATE_-eksponering; VERBOSE COMMENTERET ud (linje 18). Runtime laesning af
laeden fejlede (XIOS genbruger RAM efter init; brute-scan fandt kun foeld FLOPPY LOADER).

**Udstyr:** `tasks/rc75x-ccpm/tools/run_rc759_manual.sh [DISK] [LUA]` = interaktiv
wrapper (samme retningslinjer, 900 s, uden auto-tastning). Passive scripts i
`scratch/tmp/cpgennet-probe/` (nav4..nav8, passive_rec, scan_disp). Test-sandkasse:
bd66.img = bd46.orig + SNET/RNET/RSNET/GENCCPM/NETDRV.RSP/ADDNET.CMD.
