---
name: context-compression
description: (GCW) Patterns for compressing context before it enters the model — extract, summarize, cache-align
user-invocable: false
---

# Context compression

Patterns for reducing token count before content enters the model context window.
Inspired by headroom (github.com/headroomlabs-ai/headroom) — 60-95% token savings
with same answers.

## When to use

- Before reading a large file (>500 lines)
- Before forwarding tool output to a subagent
- Before pasting command output into a response
- When context window feels heavy
- Before delegating to a subagent (compress the prompt)

## Patterns

### 1. Extract-only-relevant

Don't read entire files. Use `grep`/`awk`/`sed` to extract the lines you need.

```bash
# Bad: read entire 3000-line file
read_file("big_module.go", 1, 3000)

# Good: extract only the function you need
grep -n 'func HandleRequest' big_module.go
# then read just that range
read_file("big_module.go", 145, 210)
```

### 2. Summarize-tool-outputs

Pipe large outputs through `head`, `tail`, `grep`, `wc`:

| Output type | Pattern | Savings |
|-------------|---------|---------|
| Test output | `grep -E 'FAIL\|PASS\|---\|^ok' \| tail -30` | ~20x |
| Build logs | `grep -E 'error\|warning\|failed' \| tail -20` | ~15x |
| File lists | `wc -l` then `head -20` if <50, else `grep` for pattern | ~10x |
| JSON arrays | `jq '. \| length'` then `jq '.[0:5]'` for sample | ~20x |

### 3. Drop-ceremony

Strip from output:

- Preambles ("Great question!", "I'd be happy to...")
- Restated context (code the user just showed)
- Echoed questions
- Ceremony in tool output ("I have successfully completed...")

### 4. Cache-align (prefix stabilization)

Keep system prompts stable. Move dynamic content (dates, session tokens)
to the end so provider KV caches hit.

- Agent bodies must be stable — no `{{date}}`, `{{random}}` in system prompts
- Instructions must be stable — no dynamic content
- Dynamic context goes last — stable rules first, dynamic context last

### 5. Structured-summary (for subagent results)

5-bullet max summary, not raw trace:

```text
Completed via @GCW: Senior System Engineer:
- Fixed memory leak in pool.go:142 — added defer conn.Close()
- Added test TestPoolClosesConnections — passes
- Verified: go test ./... -run Pool → ok
- Blockers: none
- Next: merge PR #143
```

### 6. Reversible compression (native CCR)

Mnemos provides **native CCR (Compressed Content Retrieval)**
via the `mnemos_compress` and `mnemos_retrieve` MCP tools. This is the
**preferred** path for reversible compression — purpose-built, 70-90%
token reduction, zero data loss.

```text
# Compress a large output and get a recoverable marker
mnemos_compress(text=<large content>, profile="log"|"terminal"|"code"|"docs"|"web"|"default")

# Retrieve the full original later (or FTS5-ranked snippets from it)
mnemos_retrieve(hash=<hash from compress marker>, query={optional snippet query})
```

The `mnemos_compress` response embeds a `[compressed: <hash> | ...]` marker
that the LLM can pass to `mnemos_retrieve` to fetch the full original back
with zero data loss. The original is cached in a dedicated `ccr_cache`
SQLite table keyed by SHA-256 (configurable TTL + LRU eviction).

**When to use native CCR:**

- Tool output > 500 lines (logs, test runs, build output)
- Large file reads that must be referenced across turns
- Subagent traces that would pollute parent context

### 7. Reversible compression (manual fallback)

When `mnemos_compress` is unavailable (older mnemos install or MCP
server down), fall back to the manual pattern: store the original in
mnemos and reference it by key.

1. **Compress** — extract signal (5-bullet summary, grep'd lines)
2. **Cache original** — `mnemos_add(content=<full original>, tags=[..., "mnemos:legacy"], title="<descriptive-key>")`
3. **Reference in context** — "Full output cached in mnemos: `<key>`"
4. **Retrieve on demand** — `mnemos_search(query="<key>")` if needed

This gives 70-90% context savings with zero data loss. Prefer native CCR
(§6) when available.

## Discipline

- Files > 500 lines: do NOT read entirely — use grep + read range
- Outputs > 200 lines: pipe through head/tail/grep
- Subagent results: 5-bullet summary, not raw trace
- Large originals: cache in mnemos, reference by key
- System prompts: keep stable for provider cache hits

## See also

- `context-hygiene.instructions.md` — context rot/pollution prevention
- `token-economics.instructions.md` — why token efficiency matters
- The Vesma pack memory canon (`vesma integration setup`) — search/add mechanics
- `vesma_search` — narrow → broaden search protocol
