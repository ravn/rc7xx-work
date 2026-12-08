---
name: feedback_emu2_missing_functionality_issues
description: Når manglende funktionalitet opdages i emu2, laves der issues på ravn/emu2-cpm86 fork — ikke bare et notat
metadata:
  type: feedback
---

Når der opdages manglende funktionalitet i emu2 under arbejdet (manglende BDOS-funktioner, forkert emulering, cp/m-86-gaps o.l.), laves der straks et issue på **ravn/emu2-cpm86** (branch `cpm86-drc-headless`).

**Why:** Gaps ellers bliver glemt i noter; et issue er sporbart og letter fremtidig upstream-coordination.

**How to apply:** Opdaget gap → `gh issue create -R ravn/emu2-cpm86 --title "..." --body "..."` med beskrivelse af den manglende funktion + den kontekst der afslørede det. Brug [[feedback_issues_own_repo_first]] — ravn/* fork er åben uden yderligere go-ahead.

Relaterede filer: [[reference_emu2_variants]], [[reference_cpm86_emu2_unicorn_bdos_gaps]]
