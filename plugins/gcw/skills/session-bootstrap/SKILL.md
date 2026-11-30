---
name: session-bootstrap
description: (GCW Session) Bootstrap a new chat with prior context and a short status brief, then continue with the user
 ## request

---

# Session bootstrap

Use this skill when the user starts a new chat and asks where work stopped, or starts a new task without explicit
project context.

## Steps

1. Try to restore context from `gcw-mnemos` first:
  - Use `session-mnemos-integration` to detect Mnemos mode.
  - If Mnemos is available, recall latest project context.
1. If Mnemos is unavailable, read file-based checkpoints from `.github/memories/`:
  - Prefer `checkpoint-latest.md` when present.
  - Otherwise use the newest `checkpoint-*.md`.
1. Produce a concise status brief:
  - last known checkpoint
  - what was done
  - in-progress work
  - immediate next 1-3 actions
1. Continue directly with the user's actual request.

## Rules

- Do not force a slash-command ritual.
- Keep the brief short and actionable.
- If no prior context exists, state that clearly and proceed.
