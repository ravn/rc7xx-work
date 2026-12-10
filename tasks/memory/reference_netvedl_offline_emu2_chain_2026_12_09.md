---
name: netvedl-offline-emu2-chain-2026-12-09
description: HELE NETVEDL-kæden (rcgennet/rcaddnet/GENCCPM) kører OFFLINE under emu2-cpm86; præcise opskrifter, RCADDNET's 5-region-merge-struktur; +6656-delta = forkerte modul-revisioner — fabriks-basen 100% dækket af dist-blokke; work2-recept + næste skridt mod byte-exact ccpm1r.sys
metadata:
  type: reference
---

# NETVEDL-chain offline under emu2 (2026-12-09)

**Arbetsdir**: `scratch/tmp/cpgennet-probe/work/` — indeholder genccpm.cmd + alle .con (xios.con = kopi af xios1.con!), stdkonf/netkonf, rcgennet.cmd, rcaddnet.cmd, netvedl.cmd, rcgennet.def (128 B tekst udtrukket fra NETVEDL.RES-blobben; indholder password-feltet), snet/rnet/rsnet/net/rcnios.cmd, netdrv/pin759/clock/scroll/tmp759/vout.rsp, pip/submit.cmd, base.sys (=bd67 CCPM.SYS), fabrikken ccpm1.sys/ccpm1s.sys, og kandidater b_plain/b_1cons/b_net1.sys.

**Kørsel**: `EMU2_DEBUG=dos,int /Users/ravn/z80/emu2-cpm86/emu2 prog.cmd [args]` fra work/-dir; stdin via pipe = konsolsvar; EMU2_DRIVE_n/<kb> for drev/TPA. Logger: `<exe>-dos.0.log`, `<exe>-int.0.log`. **rcaddnet/rcgennet kører nu RENEST i emu2** (ældre memory-node sagde OVLY-blok — gælder ikke denne version/denne binarier).

**RCGENNET**: kræver DEF som ARGV (`emu2 rcgennet.cmd RCGENNET.DEF`); læser SNET/RNET/RSNET/RCNIOS.CMD (mangler → "Kan ikke åbne inddata netfilen: X" i NETVEDL.RES); **skriver DRNET.CMD = 21760 B binær net modul** + NETVEDL.RES (OK). Fejl uden arg: "Intern fejl: ... Invalid command line syntax."

**RCADDNET**: `emu2 rcaddnet.cmd <base.sys> <out.sys>`; krav: base skal indeholde NETDRV.RSP og være U-konfigureret (fejltekster: "NETDRV.RSP mangler i styresystemet, kald GENCCPM igen og inkluder...", "Styreystemet er allerede indstillet i X.sys"). **MERGE = 5 punkt-redigeringer + EOF-append** (verificeret på både bd67-base og min egen b_net1-base):
1. header [0x00:0x10] (EXE-header: pages b1->b3, 05/0a/0c/0e-0f, 86, c7-ca)
2. 64 B region ~0x6bb0 (NETDRV-deskriptor-område; indholder "netdrv"-navn/stempel — rcaddnet Tjekker NETDRV her)
3. 16 B ~0x77c0, 16-80 B ~0xe880 (pointer/tabeller)
4. sidste 32 B før EOF erstattes + **payload append ved EOF** (DRNET-indhold + RCNIOS; 21152 B for bd67-base)
Resten af basen KOPIERES VERBATIM. Res for bd67-base: OK, output 123136 B = ORAKEL-STØRRELSE (md5 afvig 196df2f5).

**GENCCPM offline**: fuld menu via pipede svar (se [[reference_netvedl_screen_drive_2026_12_09]] for svar-rækken; xios.con MÅ eksistere). Resultater: b_plain (stdkonf-RSP'er) 75904 ≈ fabrik ccpm1.sys 77568; b_net1 (+6 RSP incl netdrv, label "Netbruger-system med 1 konsol") 95360; bd67 CCPM.SYS/factory-base 102016 (=+6656/13 sider).

**+6656-deltaet — LØST som modul-revisioner (2026-12-10)**: block-diff b_net1 vs bd67-base viste 164 spredte diffs = FORKERTE MODUL-REVISIONER i work/, ikke menu-svar. Nøglefacit: **fabriks-basen (orc[:0x18e80]) er 100% dækket af 256-B-blokke fra dist-filer (398/398 blokke, 452 kandidater)** — den er rekonstruerbar fra eksisterende filer.

**Tilskrivning (blok-match-count, work2/ bygget i scratch/tmp/cpgennet-probe/work2/)**: `sup.con` = **sw1400-v1.2/ (7936 B)** IKKE genccpm-kit's 5632 B (51 blk vs 20); `bdos.con`/`cio.con`/`mem.con` = sw1400-v2.3/disk2 (99/63/65 blk, +1 over kit/rr3.1 — næsten identiske revisioner); `xios1.con` = genccpm-kit (132 blk, 25728 B); `netdrv.rsp` = **genccpm-kit 17664 B** (79 blk) IKKE rr3.1-d2's 17792 B (56 blk); `tmp759.rsp` kit (25); `rtm.con` (70) `sysdat.con` (55) `vout.rsp` (55) kit==rr3.1; `pin759.rsp` rr3.1-d2 (6 blk); `pin.rsp` kit (9 blk). clock/scroll (640 B) usynlige i 256-B-histogrammen, men oraklets hale-region 0x16800-0x18f00 (~7936 B) indeholder 'SCROLL  ' + 'MXdma0  ' = **scroll.rsp's rr3.1-d2-revision bærer MXdma0** — scroll/clock hører sandsynligvis til i fabriks-basen; 640 B fylder ~7936 pga. RSP-partitionspadding.

**work2-kørsel (2026-12-10)**: svar = verb=y / dest=a: / delete=y / sysparams (standard) / osstart=48 / blank / oslabel / "Netbruger-system med 1 konsol" / blank / rsps / exclude=* / include=tmp759.rsp,pin759.rsp,vout.rsp,netdrv.rsp / blank / mem / d=1 / a=2000,d000,400 (SEPARAT linje) / blank / gensys → ccpm.sys **93696 B** (load map: Code 48, Data 6CC, Tables CFF, RSPs FAA, XIOS-buf 1719, End 190D). Mod factory base 102016 mangler netop ~7936-B hale-regionen (scroll/padding) — kørsel MED clock+scroll er næste trin.

**Præcis oslabel fra oraklet** (0x1620): `Netbruger-system med 1 konsol` (CRLF, derefter "$").

**Næste skridt (konkret)**: (1) work2-kørsel med include=...,clock.rsp,scroll.rsp (rr3.1-d2) og sammenlign md5(base) vs orc[:0x18e80]; (2) `emu2 rcaddnet.cmd <base> out.sys` → md5 vs oraklet; (3) præg: sammenlign md5 mod præbyggede .SYS i rr3.1-d2 (ccpm/ccpm1/ccpm4) og sw1400r3.1-d3 (ccpm1r/1s/1rs/4s/4rs) FØR own gen-build.

**Aritmetik (var delvist tilfældig — brug den ikke som sandhed)**: 102016 = 95360 − 640(clock) − 640(scroll) + 7936(sup v1.2) passede, men den reelle størrelse bestemmes af revisions-sæt + RSP-liste + partitions-padding, jf. work2.

**Invertering af oraklet (vejslutter)**: fjern payload (orc[:0x18e80]) alene → "allerede indstillet"; genopret 4 in-place-regioner fra bd67-base → "NETDRV.RSP mangler" (NETDRV-check læser de regioner, og bd67's NETDRV-revision skiller). "Allerede indstillet"-flagets placering er ukendt — VEJ LUKKET; GENCCPM-reproduktion er den eneste vej.

**LØST 2026-12-10 (`sw1400-v2.3/disk3/ccpm1r.sys`)**: det tidligere `+6656`/`sup.con v1.2`/`0x18e80`-spor blandede `rr3.1`'s `rcaddnet.cmd` sammen med `sw1400-v2.3`'s `ccpm1r.sys`. I virkeligheden er `sw1400-v2.3/disk3/ccpm1r.sys` (123136 B) bygget med `sw1400-v2.3/disk2`-modulerne (`GENCCPM.CMD` + `CPADDNET.CMD` + `drnet.cmd`). Årsagen til det tidligere `+640`-B-delta mod `disk2/ccpm1.sys` (95104 B) var antallet af hukommelsespartitioner: `disk2/ccpm1.sys` har 41 partitioner, mens oraklets 94464-B base har **35** (`a=2220,2420,200`, `a=2420,2830,410`, `a=2830,4430,200`, `a=4430,8030,400`, `a=8030,c030,1000`), hvilket giver `-656 B` i `mfl`/`mdul`/`pul` (`rspseg=0x1731`). `tasks/rc75x-ccpm/build_all.sh` bygger og verificerer nu `disk3/ccpm1r.sys` = **123136 B**, 100% byte-identisk på alle **122965 definerede bytes** (`0x00000..0x1e054`); de sidste 171 bytes (`0x1e055..0x1e0ff`) er verificeret som uinitialiseret RAM-slack (`genccpm.cmd`-rester + `55 AA` BIOS-mønster i oraklet).

**Relateret**: [[reference_cpaddnet_merge_trace_state_2026_12_09]] (DR cpaddnet-spor), [[reference_netvedl_screen_drive_2026_12_09]] (menu-model), plan `tasks/rc75x-ccpm/plan-cpaddnet-byte-exact-2026-12-09.md`.
