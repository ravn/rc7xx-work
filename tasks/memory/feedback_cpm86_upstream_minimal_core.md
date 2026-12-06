---
name: feedback_cpm86_upstream_minimal_core
description: Målet for CP/M-86 upstreaming er minimum nødvendig kernefunktionalitet; alt andet skal vurderes separat.
metadata:
  type: feedback
---

**Regel:** Det eneste erklærede mål for upstream-indsendelse til
`open-watcom/open-watcom-v2` er den **minimum nødvendige kernefunktionalitet
for at understøtte CP/M-86 som platform**. Alt derudover skal nøje
overvejes hvordan (eller om) det overhovedet submittes separat.

**Why:** Fra bruger 2026-12-06: dette rammer både (a) lavere risiko for
tilbagetrækning (små, letforståelige PRs øger chancen for at @jmalak og
øvrige maintainere kan reviewe), (b) renere scope (orakler, benchmarks,
sample-programmer, Siemens-manualer osv. er ikke nødvendige for at
"CP/M-86 virker som platform"), (c) matcher det feedback vi fik på
llvm-z80 #17 retraction — contributors skal kunne forklare hver
komponent og hvorfor den hører hjemme (`feedback_explain_before_filing`).

**How to apply:**
- Når emnet "upstream til Open Watcom" kommer op, antag at kun kernen
  flyttes: `.CMD` format support, `format cpm86` i wlink, nødvendige
  crt0/clib seams, minimum nødvendige target-makroer og headers.
- Hold **IKKE** med i et første upstream-forsøg (hver skal vurderes
  separat senere): `cpm86run_unicorn.py` (Unicorn-baseret runner er
  værktøj, ikke platform support), DR C bridges (`owc-drc/`,
  `owc-drlink/`, `pure-drc/`), Aztec C eksperimenter (`aztec-libc/`),
  benchmark-harness og `baseline.json`, PDF-manualer, RC759-specifikke
  samples (`echoarg`, `bigdata`), Siemens-manual.
- Drop ikke bare alt det ekstra — det har stadig værdi i fork'en som
  test/udviklingsværktøj. Men det er **ikke** upstream-materiale før hver
  del er separat forsvarbar overfor Open Watcom's maintainere.
- Før første upstream PR: lav en konkret inventarliste "dette er core,
  dette er værktøj, dette er eksperiment" som bruger kan se og godkende
  (parallel til `llvm-z80/tasks/upstream-filing-queue.md`).

Related: [[feedback_explain_before_filing]],
[[feedback_upstream_routing_two_targets]],
[[project_cpm86_release_notes_staging]],
[[project_owcc_cpm86_open_issues]]
