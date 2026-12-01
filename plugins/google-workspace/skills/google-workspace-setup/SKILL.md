---
name: google-workspace-setup
description: Setup and operation guide for the google-workspace plugin in ZCode - creating the Google Cloud OAuth client, redirect URIs per service, enabling extra services (Drive, Calendar, Docs...), toggling tools on/off, and diagnosing OAuth problems (expired sign-in, access denied). Use on first plugin setup, when enabling another Google service, on auth failures, or when changing which tools the agent can use.
---

# Google Workspace MCP in ZCode

This plugin connects Google's official remote MCP servers (GA: Gmail, Drive, Calendar, Docs, Sheets, Slides, Chat, Tasks, People) through an mcp-remote bridge that handles OAuth and automatic token refresh. Destructive tools are disabled by the `--ignore-tool` filter: a disabled tool disappears from the agent's toolset and its calls are blocked.

## First-time setup (once)

1. **Google Cloud Console** → pick or create a project (one project serves all services).
2. Enable both APIs (one click each, deep links into your project):
   - https://console.cloud.google.com/apis/library/gmail.googleapis.com?project=PROJECT_ID
   - https://console.cloud.google.com/apis/library/gmailmcp.googleapis.com?project=PROJECT_ID
   Note: the OAuth consent screen lives in a separate product now - **Google Auth Platform** (not in the dashboard Quick access tiles).
3. **OAuth consent screen** = Google Auth Platform: https://console.cloud.google.com/auth?project=PROJECT_ID - Get started, type External, app name + your email, Create; add your account under Audience - Test users. (Google Auth Platform → Branding): app name, support email, type External; add your account under Audience → Test users.
4. **Clients → Create Client**: type **Web application**, enable **"Use this client for an AI-powered agent"** — required, Google rejects requests without it. One client works for all services.
5. **Redirect URI**: add one row per service you plan to enable (adding all nine at once is fine).

| Service | Redirect URI | Server status |
|---|---|---|
| gmail | `http://localhost:3334/oauth/callback` | GA |
| drive | `http://localhost:3335/oauth/callback` | GA |
| calendar | `http://localhost:3336/oauth/callback` | GA |
| docs | `http://localhost:3337/oauth/callback` | GA |
| sheets | `http://localhost:3338/oauth/callback` | GA |
| tasks | `http://localhost:3339/oauth/callback` | GA |
| slides | `http://localhost:3340/oauth/callback` | GA |
| chat | `http://localhost:3341/oauth/callback` | GA |
| people | `http://localhost:3342/oauth/callback` | GA (no form elicitation) |

6. Paste **Client ID** and **Client Secret** into the plugin configuration: **Settings → Plugins → Google Workspace MCP → Configuration** (fields `clientId`, `clientSecret`; the secret is stored as a sensitive value).
7. Restart the session. **The Google sign-in opens in your browser automatically** when the bridge starts → sign in → grant scopes. After that the token refreshes itself (`access_type=offline` + `prompt=consent` are baked into the launcher).
8. Re-auth without restarting the session: the **`/google-workspace-auth`** command (the `mcp/auth.sh` script reads credentials from the plugin configuration, opens the browser and waits for the token).

## Enabling additional services

Only `gmail` is enabled by default; the other eight servers are declared with `"enabled": false`. To enable one, redefine the server in your user config `~/.zcode/cli/config.json` — an explicit user-scope entry overrides the plugin's declaration:

```json
{
  "mcp": {
    "servers": {
      "drive": {
        "type": "stdio",
        "command": "bash",
        "args": ["/PATH/TO/PLUGIN/mcp/run.sh", "drive"],
        "env": {
          "GW_CLIENT_ID": "…same client id…",
          "GW_CLIENT_SECRET": "…same secret…",
          "GW_DISABLED_TOOLS": "trash_*,mark_*_spam,create_filter"
        },
        "timeoutMs": 120000
      }
    }
  }
}
```

Plugin path: `~/.zcode/cli/plugins/cache/korrnals-community/google-workspace/<version>/`. Restart the session after editing.

## Disabling / enabling tools

The plugin's `disabledTools` setting takes comma-separated wildcard masks and applies to every service in the plugin (a mask that matches nothing simply does nothing). Changes apply on the next session start.

- **Deleting mail:** `trash_*` (restore via `untrash_*` stays available)
- **Spam:** `mark_*_spam`
- **Inbox filters:** `create_filter`
- **Outbound mail:** `send_message`, `reply`, `forward`
- **Read-only Gmail:** `label_*`, `unlabel_*`, `update_*`, `create_*`, `trash*`, `mark_*_spam`, `unmark_*_spam`, `untrash_*`, `apply_*`, `send_message`, `reply`, `forward`

Exact tool names after connecting: ask the agent for the server's `tools/list`. Google adds tools over time — wildcard patterns keep covering them automatically.

## Diagnostics

- **What exactly runs** — `GW_DRY_RUN=1 GW_CLIENT_ID=… GW_CLIENT_SECRET=… mcp/run.sh gmail` prints the full command and exits without writing anything.
- **Sign-in expires every hour** — Google did not issue a refresh token. The launcher always sends `access_type=offline` + `prompt=consent`; if a session is still single-use, delete the token cache `~/.mcp-auth/` and sign in again.
- **Requests rejected / invalid client** — check the "Use this client for an AI-powered agent" toggle on the OAuth client and that the redirect URI matches the table.
- **Timeout at session start** — that's the first sign-in: complete it in the browser; the server timeoutMs is 120 s and reconnects are fast once tokens are cached.
- **Tools missing** — Settings → MCP: the `gmail` server should be connected; for mcp-remote logs add a `--debug` flag in `run.sh` (log lands in `~/.mcp-auth/`).
- **OAuth never completes / EADDRINUSE** — during sign-in the service port (3334–3342) must be free: two different services can sign in simultaneously, two sign-ins of the same service cannot.

## Security

Google warns about **indirect prompt injection**: email/file content may contain instructions the agent could take as commands. Practices: keep destructive tools disabled; Gmail's sensitive operations are confirmed by server-side form elicitation (a confirmation dialog in ZCode); People does not use elicitation (Classroom is not part of this plugin). Do not connect your mailbox to sessions running untrusted code.
