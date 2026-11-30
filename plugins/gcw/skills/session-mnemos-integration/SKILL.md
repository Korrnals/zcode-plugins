---
name: session-mnemos-integration
description: "(GCW Session) Conditional integration: use Mnemos MCP when available, otherwise degrade to file-mode checkpoints."

---

# Session and Mnemos integration

This skill decides whether the session workflow uses Mnemos MCP tools or local checkpoint files.

## Mode detection

1. Check whether `gcw-mnemos` is installed:
  - `~/.copilot/installed-plugins/_local/gcw-mnemos/`
1. If present, prefer MCP tools:
  - `mnemos*recall*context`
  - `mnemos*save*context`
1. If absent or unavailable, use file mode:
  - `.github/memories/checkpoint-*.md`
  - `.github/memories/checkpoint-latest.md`

## Behavior contract

- Mnemos mode and file mode must produce the same user-facing checkpoint summary structure.
- Failures in Mnemos mode should degrade to file mode without blocking user workflow.
