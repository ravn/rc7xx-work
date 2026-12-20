---
name: feedback_rc750_bootprom_not_ours
description: RC750 boot-PROM RE/assembly-arbejdet i tasks/rc759-bootprom/ hører under en ANDEN AI — vi rører det ikke.
metadata:
  type: feedback
---

**Regel (bruger 2026-12-20):** "en anden ai roder med rc750 bootprom. det
skal vi ikke." — RC750 boot-PROM-RE og tilhørende `.a86`-arbejde
(fx `tasks/rc759-bootprom/uasm/rc750_*.a86`) er overladt til en anden
agent. Vi redigerer, planlægger og "hjælper" ikke på den gren.

**Why:** To agenter på samme RE-spor kontaminerer hinanden (se
`agent_mistralvibe_*` for den parallelle agent). RC750 Partner-boot-linjen
i MEMORY_PARKED stod "afventer @ravn A/B-valg" — det valg er nu givet til
den anden agent.

**How to apply:** Hvis en opgave krydser `tasks/rc759-bootprom/` med
RC750-delen, så stop og spørg. RC759-delen (v2.1 PROM, XIOS) er berøring
af andre regler — denne regel gælder specifikt RC750 boot-PROM.

Relaterede: [[project_rc750_partner_boot_bringup]],
[[reference_rc759_bootprom_re]]
