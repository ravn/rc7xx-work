---
name: netvedl-offline-emu2-chain-2026-12-09
description: HELE NETVEDL-kæden (rcgennet/rcaddnet/GENCCPM) kører OFFLINE under emu2-cpm86; præcise opskrifter, RCADDNET's 5-region-merge-struktur, +6656-B-delta-anatomi, og hvad der mangler for byte-exact ccpm1r.sys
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

**Invertering af oraklet** (forsøg): orc[:0x18e80] = factory-base minus payload; men de 4 in-place-regioner indeholder rcaddnet's SKREVN — gendannelse fra bd67-base giver "NETDRV.RSP mangler" (forskellig NETDRV-revision), fra oraklet "allerede indstillet". Ægte factory-base kræver GENCCPM-reproduktion.

**GENCCPM offline**: fuld menu via pipede svar (se [[reference_netvedl_screen_drive_2026_12_09]] for svar-rækken; xios.con MÅ eksistere). Resultater: b_plain (stdkonf-RSP'er) 75904 ≈ fabrik ccpm1.sys 77568; b_net1 (+6 RSP incl netdrv, label "Netbruger-system med 1 konsol") 95360; bd67 CCPM.SYS/factory-base 102016 (=+6656/13 sider).

**+6656-deltaet (ikke løst)**: block-diff b_net1 vs bd67-base = 164 spredte 16-B-replaces mods 164 equal-runs — IKKE ét kontigt +6656-insert; indholdet afviger overalt (modul-revisioner?). DVs.: orakel vs bd67-base pre-merge = STORE equal-regions → **GENCCPM er byte-deterministisk fra modulerne**, og bd67's base deler 0x100-0x6b00 byte-identisk med oraklet. Næste skridt = enumerér oraklets RSP-liste (navnetabel) + genfind hvilke RSP/moduler der fylder de manglende 13 sider. Diskbuffers-undermenuen (A/B/M "fixed" i XIOS) er IKKE kilden.

**Relateret**: [[reference_cpaddnet_merge_trace_state_2026_12_09]] (DR cpaddnet-spor), [[reference_netvedl_screen_drive_2026_12_09]] (menu-model), plan `tasks/rc75x-ccpm/plan-cpaddnet-byte-exact-2026-12-09.md`.
