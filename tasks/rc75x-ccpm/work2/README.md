# work2 — GENCCPM offline-arbejdsdir (emu2-cpm86), verifikation af fabriks-ccpm.sys

Indholder de ORAKEL-VERIFICEREDE modul-revisioner (se
`../../tasks/memory/reference_netvedl_offline_emu2_chain_2026_12_09.md`
— den noden er den autoritative beskrivelse):

- sup.con = sw1400-v1.2 (7936 B), netdrv.rsp = genccpm-kit (17664 B),
  bdos/cio/mem.con = sw1400-v2.3/disk2, xios1.con = genccpm-kit,
  pin759.rsp = rr3.1-d2, tmp759/vout/pin.rsp = genccpm-kit, rtm/sysdat = kit.
- Runner-filer: genccpm.cmd, rcgennet.cmd/.def, rcaddnet.cmd, netvedl.cmd,
  snet/rnet/rsnet/net/rcnios.cmd, pip/submit, stdkonf/netkonf.

Koersel (fra denne mappe): `python3 ../tools/run_genccpm_work2.py`
(giver ccpm.sys, pt. 93696 B — MANGLER endnu clock.rsp + scroll.rsp
fra dist/rr3.1-d2 i include-listen; naeste trin ifoere todo
`byte-exact-ccpm1r`).

KOPIERET FRA scratch/tmp/cpgennet-probe/work2 2026-12-10 for handoff.
