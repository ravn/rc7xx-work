---
name: Verify a constant's definition before attributing behaviour to it
description: Before reading meaning into a byte/constant in a gate or compare, look up its definition (equ/#define/STRUCT field). ASCII/printable-code coincidence is a trap. A plausible hardware story is not evidence. When two independent artifacts agree and a doc disagrees, the doc is the suspect.
type: feedback
---

# Verify a constant's definition before attributing behaviour

**Incident (2026-12-16, rc75x-ccpm 0x593d):** I attributed the 24 KB
low-memory reservation (`mov word [cs:0x593d],0x18`) to the **RC750 Partner**
by reading its gate `cmp byte [bx+0x17],0x50` as ASCII `'P'` = Partner, wrote
that into the plan/PROGRESS/screen-doc as a *verified* resolution
("Screen-dokumentets Partner-tilskrivning er bekræftet"), committed and pushed
it. It was **wrong**. `0x50` is `AUTOCONF_SYS_RC759` (`xios.inc:161`, comment
"RC759 Piccoline") — the reservation is gated on **Piccoline**. `0x50` merely
coincides with ASCII `'P'`. Our own `init.asm` gates the *same* reservation on
`sys_type == AUTOCONF_SYS_RC759`, exactly mirroring the disassembly; the two
artifacts agreed, and the screen-doc was the outlier I had wrongly "confirmed".

**How to apply:**
1. **Look up the constant before reading meaning into it.** A `cmp`/`and`
   against a magic byte is not self-describing. `grep` for the `equ` /
   `#define` / STRUCT-field definition and read *its* comment. `0x50` could be
   'P', or a system-type enum, or a bitfield — only the definition says.
2. **ASCII/printable-code coincidence is a trap.** `0x50`='P', `0x41`='A',
   `0x20`=' '. A value that *looks like* a character code is **not** evidence
   that it is one. Treat "this byte spells something" as a hypothesis to
   falsify, never as the reading.
3. **A plausible hardware story is not evidence.** "24 KB = a Partner frame
   buffer", "0x50 = 'P' for Partner" — both *sounded* right and both were
   wrong. Verify the gate condition (which value actually triggers the branch,
   and which way the `jne` falls) before attaching a purpose.
4. **Agreement between independent artifacts is the evidence.** The
   disassembly (mod4) and the reconstructed source (init.asm) gate the
   reservation identically. When a *doc/node* disagrees with two agreeing
   artifacts, the doc is the suspect — do not "confirm" the doc against the
   code; re-read the code.
5. **Mark it known vs guessed before writing "bekræftet/verified".** I had a
   guess (0x50='P') and wrote it up as a verified resolution. If the meaning of
   a constant was not looked up, it is a guess — say so, or go look it up.

Related: [[feedback_verify_machine_specific_before_concluding]],
[[feedback_state_certainty]], [[feedback_revalidate_historical_compiler_claims]].