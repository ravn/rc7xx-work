---
name: copilot-tgrep-daemon
description: "tgrep = Copilot CLI shared search-index daemon; the multi-core CPU burn is its background workspace indexing, kill the worker and set USE_TGREP=false to stop it"
metadata:
  node_type: memory
  type: reference
---

`~/.copilot/pkg/*/tgrep/bin/*/tgrep serve --shared /Users/ravn/z80 ...` is
Copilot CLI's built-in indexed-search daemon (spawned by the `copilot`
process, PPID = copilot — NOT a shell command any agent ran). Auto-starts
when the workspace exceeds `TGREP_FILE_COUNT_THRESHOLD` files (default
50,000 on macOS — this z80 tree qualifies: llvm fork + build dirs + z88dk).
Index objects are written under `~/Library/Caches/copilot/tgrep-shared/
tgrep-managed-v2/` (that path is blocked by the repo preToolUse hook; do not
du/ls it).

**Symptom (observed 2026-11-29):** one worker pinned 160-530% CPU for 10+
min with RSS growing to ~5.9 GB while indexing the full tree; a second idle
tgrep (8 MB) coexists as the resident server. Top CPU ≠ something I ran:
verify with `ps axc -o pid,ppid,pcpu,etime,comm | grep tgrep` and check the
PPID before accusing the agent's greps.

**Kill is only a reprieve:** `kill <worker-PID>` frees CPU now, but copilot
respawned a fresh 400%-CPU worker ~1 min after my kill (observed
2026-11-29, same PPID 9148; trigger was either supervision or the next
search tool call — not distinguished). **Real off-switch** (env of the
copilot process itself, then restart copilot): `export USE_TGREP=false`, or
raise `TGREP_FILE_COUNT_THRESHOLD` above this workspace's file count.
The settings.json `env` block does NOT cover it: it applies to processes
copilot *starts for you* (shell/MCP/hooks), not to copilot's own tgrep
spawn decision.
`/index status|refresh|release` inspects/manages the shared index.
Trade-off: disabling makes my `grep`/`glob` tool calls fall back to plain
scanning (slower on this tree, no daemon CPU).
