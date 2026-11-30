---
name: skill-creator
description: (GCW) Capture a long prompt or multi-step workflow and turn it into a reusable named skill (slash command).
user-invocable: true

argument-hint: "[args]"
---

# Skill Creator

Purpose

- Convert repetitive prompts and complex multi-step instructions into a small,

  documented skill that you can call later with a slash command (for example
  `/review-pr 1234`).

When to use

- You often re-run the same multi-step prompt across repos or projects.

How to use

1. Prepare a tested prompt/workflow in chat or in a file.
2. Ask Copilot: "Turn this workflow into a reusable skill `/name` that accepts

   [args] and documents any required environment variables or tools." Copy the
   generated `SKILL.md`into`.github/skills//SKILL.md` or
   `~/.copilot/skills//SKILL.md`.

1. Commit the skill directory to your repo if you want team-wide access.

Hints

- Use `argument-hint` in the frontmatter to guide users when they type the

  slash command.

- Keep skills focused and idempotent. If a workflow is long, set `context:

  fork` to run it in a subagent and keep the parent conversation clean.

Example

```text

/skill-creator create /review-pr --args pr-number

```
