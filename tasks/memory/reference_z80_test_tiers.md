---
name: reference-z80-test-tiers
description: De to test-lag for llvm-z80 SOM DE SER UD I DAG (lit + z80-test e2e/torture via z80-run); det Rust-baserede test-runner er fjernet af upstream — canonical commands og kendt gæld
metadata:
  node_type: memory
  type: reference
---

**Formål**: CLAUDE.md's "kør begge test-lag" er skrevet mod et test-setup der
ikke længere findes. This node is the measured, current invocation (verified
2026-11-30 på park-HEAD `8c496ca6d6f4`).

## Tier 1 — codegen lit (det CI-gated bevis)

```
cd /Users/ravn/z80/llvm-z80
build-macos-asserts/bin/llvm-lit -q llvm/test/CodeGen/Z80/
# 2026-11-30: 192 discovered, EXIT=0 (alle som forventet)
```

CLAUDE.md's "164 PASS + 6 XFAIL" er STALE — tallet er 192 tests.

Kør først `ninja -C build-macos-asserts bin/clang bin/llc bin/lld bin/z80-run
bin/FileCheck` — stale binærer giver forkerte tal (se
`reference_build_default_target_breaks.md`).

## Tier 2 — runtime/e2e: `z80-test/` (IKKE test-runner)

```
cd /Users/ravn/z80/llvm-z80
PATH="/Users/ravn/z80/z88dk/bin:$PATH" \
  build-macos-asserts/bin/llvm-lit build-macos-asserts/tools/z80-test/e2e/z80-Os-elf
# 2026-11-30: 148 discovered / 79 PASS / 10 FAIL / 59 UNSUPPORTED (EXIT=1)
```

Sammende kører `ninja -C build check-z80` e2e + Z80-testene i `llvm/` og
`clang/`. Konfigureres per ark/opt: `.../e2e/z80-Os-elf`, `z80-O0-sdcc`,
`torture/...` (sm83-* er irrelevant for RC702). Runner er
`build-macos-asserts/bin/z80-run` (z88dk-ticks-kernen); `z88dk-ticks` skal
være på PATH, ellers fejler kørselssiden.

## VIGTIGT: test-runner-cratet findes ikke mere

Upstream `b1f93c6d521c "[Z80] Migrate the test-runner to lit (#121)"`
(2026-10-19, zlfn) slettede det Rust-baserede test-runner og erstattede det
med `z80-test/`. Konsekvens (all of these were re-derived from scratch before
this node existed):

- `cd z80-utils/test-runner && cargo run -- clang` (CLAUDE.md) → **fejler**;
  `llvm-z80/z80-utils/` indeholder kun `elf2rel/`, `rel2elf/`,
  `scripts/make-release.sh`.
- `z80-utils/test-runner/scripts/verify-production.sh` (CLAUDE.md) → findes ikke.
- `/Users/ravn/z80/z80-utils/test-runner/testcases/` er forældede fixtures
  (ikke git-tracket) — de er IKKE oraklet.
- `cargo run` i `llvm-z80/z80-utils` fejler med "could not determine which
  binary" (binaries: elf2rel, rel2elf).

Led altså ALDRIG efter test-runner — tier 2 er `z80-test/`.

## Kendt gæld: 10 røde e2e-tests på park-HEAD (ubehandlet)

De stammer fra upstream `5b3c9ba986d6 "[Z80] Add FileCheck codegen
verification to e2e C tests"` — CHECK-linjer som forkens codegen ikke længere
opfylder. 2026-11-30, config `z80-Os-elf`: `c/lsr-djnz`, `c/i16-signed`,
`c/compare-widths`, `c/mixed-width`, `c/tail-call-stack-args`, `c/i32-bitwise`,
`c/i64-bitwise`, `c/compare-unsigned`, `c/sort-search`, `c/type-conversion`.

Eksempel `c/lsr-djnz.c:7` forventer `ld a,(bc)`; forken emitterer `ex de,hl` +
`ld a,(de)` plus static-frame spills (`ld (L_cmp_blocks.frame),hl`). Altså
**codegen-drift mod upstream-CHECK, ikke en kørselsfejl** — men uventet: de er
hverken opdateret eller XFAIL'et, så lag 2 er rødt.

CI fanger dem ikke: for workflowen **"Z80 tests"** (`check-z80`) i
`ravn/llvm-z80-codedensity` er sidste *completed* run **2026-06-06**, og 11 runs
står `queued` fra 2026-06-07 til 2026-11-14 (ingen tilgængelig runner).
`check-z80` er altså en død gate har været det siden juni — ikke en ny tilstand.
Bemærk pagineringfælden: `gh run list --limit 10` viser kun de nyeste queued runs
og får det til at se ud som om køen startede 11-14; brug `--limit 100` og filtrér
på `status`. (Sidste *completed* run på tværs af ALLE workflows var 2026-10-06,
men det var "Copilot"/"Copilot cloud agent", ikke Z80 tests.)

## Kilder

- 2026-11-30: målt direkte (lit 192/EXIT=0; e2e 79/10/59; `gh run list`), efter
  at to forgæves lead (CLAUDE.md's test-runner-sti og `cargo run` i z80-utils)
  brugte tid på at lokalisere oraklet.
