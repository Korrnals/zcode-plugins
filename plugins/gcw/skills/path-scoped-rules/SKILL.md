---
name: path-scoped-rules
description: (GCW) Persist path-scoped guidance as VS Code .github/instructions/*.instructions.md with applyTo globs.

user-invocable: false
---

# Path-scoped rules

`mnemos:rule` entries that should fire automatically when working on certain paths get materialised as VS Code instruction
files.

## When to use

- A rule applies only to certain folders/files (e.g. "in `api/handlers/*`, always validate request body before use").
- You want the rule active without the user having to invoke any agent.

## File layout

```text
/.github/instructions/<rule-slug>.instructions.md
```

## Frontmatter

```yaml
---
applyTo: 'api/handlers/**/*.{ts,js}'   # one glob or array of globs
description: <one-line summary>
---
```

(VS Code Copilot reads `.github/instructions/*.instructions.md` and applies the body when files matching `applyTo` are
in scope.)

## Body

Short, imperative rule text. One concept per file. Reference the originating `mnemos:rule` key in a footer line.

## Steps

1. From a `mnemos:rule` entry whose body identifies a path scope, derive `applyTo`.
2. Write the instruction file (idempotent — overwrite by `<slug>.instructions.md`).
3. Record back in the memory entry: `materialized: .github/instructions/<slug>.instructions.md`.

> **File watcher:** `mnemos_watch_start(paths=[...], include_rules=true)`
> can auto-index `.github/instructions/*.instructions.md` and create
> `mnemos:rule` entries with `applyTo` glob matching — useful for long-running
> sessions that want continuous rule ingest.

## Discipline

- Keep instructions concise — they live in every prompt for matching files.
- Don't materialise rules that are project-global; those go in `.github/copilot-instructions.md` instead.
- Removing a `mnemos:rule` should also remove its instruction file.
