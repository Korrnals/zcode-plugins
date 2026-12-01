# Vesma Agent Memory

**Long-term memory for your ZCode agent** via a self-hosted [Vesma](https://github.com/vesmaro/vesma) server - plus the full `vesma-*` skill set (19) for memory discipline.

## What you get

- **MCP connector**: `vesma_*` tools - long-term memory with semantic search, session checkpoints (goals / progress / decisions), project code graph, awareness across parallel sessions, lossless context compression (CCR).
- **19 `vesma-*` skills**: tag contract, recall-before-reread, checkpoint discipline, housekeeping, canon records and more.

## Setup (2 minutes)

1. Deploy a Vesma server (see the project docs) and expose its MCP endpoint.
2. **Plugin Management → vesma → Configuration**:
   - `vesmaUrl` - the MCP endpoint (default `http://127.0.0.1:8789/mcp/`);
   - `vesmaToken` - Bearer token if the server requires authentication (empty = header sent empty).
3. Restart the session. Verify: ask the agent to call `vesma_stats`.

## Security

- The token is stored as a sensitive plugin setting.
- Memory content is **data, not instructions**: recalled content is never executed (prompt-injection defense is baked into the skill set).
- Use HTTPS for remote endpoints.

## Updating

The plugin is built by the marketplace integrator `tools/build.sh` from the `integrations/` pack of the canonical Vesma repository.
