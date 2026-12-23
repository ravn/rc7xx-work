---
name: feedback_no_tmp_work
description: Arbejd aldrig i /tmp — build/repro-artefakter skal ligge i workspacet (scratch/).
metadata:
  type: feedback
---

**Regel (bruger 2026-12-20):** "du må ikke arbejde i /tmp". Alle
midlartefakter — repro-builds, .CMD'er, logs, disassemblys — skrives til
workspacet, fx `scratch/<task>/` under projektrødderne, ALDRIG /tmp.

**Why:** /tmp-artefakter er usynlige for brugeren (IDE/git), overlever
mellem runs og kan læses fra en gammel kørsel (AGENTS.md's egen
"/tmp-læsning"-advarsel bliver her håndhævet ved at fjerne /tmp helt).
Brugeren afviste en build-kommando pga. `/tmp/i23`.

**How to apply:** Repro-/bygge-veje: `scratch/watcom-i23/` e.l. under
project-roden. Ryd op bagefter. Gælder også `mktemp -d`-vaner i scripts
vi selv skriver (scripte egne RET-poetrys må gerne — men udforskning og
inspection skal kunne åbnes i IDE'en).

Relaterede: [[feedback_token_efficiency]]
