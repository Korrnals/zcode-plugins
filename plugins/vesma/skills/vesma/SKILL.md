---
name: vesma
description: Connect and operate a Vesma memory server in ZCode through the vesma plugin - URL/token configuration, connection check, and an overview of what the tools provide (long-term memory, session checkpoints, knowledge search, project graph). Use on first plugin setup, when changing the server or token, or when you need to know which vesma_* tools the agent has.
---

# Vesma - memory for agents

Vesma is a self-hosted agent memory server: long-term memory with semantic search, session context checkpoints, a knowledge pipeline (raw, processing, published), a project code graph, awareness across parallel sessions, and lossless context compression (CCR).

The `vesma` plugin connects your Vesma instance to ZCode over HTTP (Streamable MCP).

## Setup

1. **Settings - Plugins - vesma - Configuration**:
   - `vesmaUrl` - the server MCP endpoint, default `http://127.0.0.1:8789/mcp/`;
   - `vesmaToken` - Bearer token (sensitive) if the server requires authentication.
2. Restart the session. In Settings - MCP the `vesma` server should show `connected`.
3. Verify: ask the agent to call `vesma_stats` - it returns server health and memory counters.

## What the agent gets

- **Long-term memory**: `vesma_add` / `vesma_search` / `vesma_list_recent` - tagged records (`project:`, `agent:`, `vesma:`), hybrid search (FTS5 + vectors, RRF).
- **Session context**: `vesma_save_context` / `vesma_recall_context` - checkpoints of goals, progress, decisions; recall at session start and after significant steps.
- **Knowledge pipeline**: `vesma_ingest_url` / `vesma_ingest_document`, `vesma_reprocess`, `vesma_export` / `vesma_import`.
- **Project graph**: `vesma_register_project`, `vesma_index_project`, `vesma_search_graph`, `vesma_trace_path`, `vesma_get_code_snippet` - symbols, relations, freshness-checked line reads.
- **Context compression (CCR)**: `vesma_compress` / `vesma_retrieve` - huge outputs become markers with full recovery.
- **Awareness**: `vesma_ambient_brief`, `vesma_awareness` - what parallel sessions of the same project are doing.
- **Automation knowledge**: `vesma_workflow` (memo-task statuses), `vesma_tags` (bulk tag operations).

Exact signatures are visible to the agent at call time; `vesma_stats` gives server health and memory counters.

## Self-hosting

The Vesma server is distributed separately from this connector - the plugin only connects to a running instance. Deployment, threat model and authentication setup are covered by your Vesma instance documentation (project homepage: https://github.com/vesmaro/vesma).

## Operations

- **Token rotation**: if your instance rotates tokens on a schedule (the default installation does so twice a day), paste the fresh value into the plugin settings **and restart the session** (the Authorization header is fixed at session start); or keep a dedicated long-lived agent token on the server.
- **Multiple projects**: Vesma is scoped by project slugs - pass `project:` on every call so different projects never mix.
- **Secrets**: `vesmaToken` is stored as a sensitive plugin setting and never reaches config files or logs. Never put the token in the URL - only in the token field.
- **Local vs remote server**: the endpoint may be `127.0.0.1` (same host) or remote - use HTTPS for anything off-host.
