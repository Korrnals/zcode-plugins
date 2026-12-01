#!/usr/bin/env bash
# Авторизация Google для плагина google-workspace (ручной триггер OAuth).
# Читает креды из настроек плагина (advanced settings → config.json),
# запускает мост, дожидается токена в ~/.mcp-auth, глушит мост.
# Токен кэшируется — запущенный ZCode-сервером мост переиспользует его сам.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$HOME/.zcode/cli/config.json"
NODE=""
for cand in "$HOME/.zcode/mcp-gmail/node/bin/node" "$(command -v node 2>/dev/null || true)"; do
  [ -n "$cand" ] && [ -x "$cand" ] && { NODE="$cand"; break; }
done
[ -n "$NODE" ] || { echo "google-workspace: node не найден" >&2; exit 1; }
[ -f "$CONFIG" ] || { echo "google-workspace: нет $CONFIG" >&2; exit 1; }

# Креды из настроек плагина (advanced settings)
read -r CID CSEC < <("$NODE" -e "
const c=JSON.parse(require('fs').readFileSync('$CONFIG','utf8'));
const o=(c.plugins.options||{})['google-workspace@korrnals-community']||{};
let secret=o.clientSecret;
if(!secret){ try{
  const sp=JSON.parse(fs.readFileSync(process.env.HOME+'/.zcode/cli/plugin-secrets.json','utf8'));
  secret=((sp.user||{})['google-workspace@korrnals-community']||{}).clientSecret;
}catch{} }
console.log((o.clientId||'-')+' '+(secret||'-'));
" 2>/dev/null) || true
if [ "${CID:-}" = "-" ] || [ -z "${CID:-}" ] || [ "$CID" = "-" ]; then
  cat >&2 <<'EOF'
google-workspace: креды не заполнены.
Заполни в ZCode: Настройки → Плагины → Google Workspace MCP → advanced settings
  clientId     — из Google Cloud Console (OAuth client, Web application)
  clientSecret — той же пары
Redirect URI клиента: http://localhost:3334/oauth/callback
Галка «Use this client for an AI-powered agent» должна быть включена.
После заполнения — перезапусти сессию (браузер откроется сам) или запусти этот скрипт снова.
EOF
  exit 1
fi

echo "google-workspace: запускаю OAuth — откроется браузер Google, заверши вход…"
GW_CLIENT_ID="$CID" GW_CLIENT_SECRET="$CSEC" bash "$SCRIPT_DIR/run.sh" gmail &
BRIDGE=$!
sleep 4
AUTHED=0
for i in $(seq 1 120); do
  if [ -n "$(find "$HOME/.mcp-auth/mcp-remote-v1" -type f -newermt '-10 minutes' 2>/dev/null | head -1)" ]; then
    AUTHED=1; echo "google-workspace: токен получен ✓ (кэш ~/.mcp-auth)"; break
  fi
  kill -0 "$BRIDGE" 2>/dev/null || break
  sleep 5
done
kill "$BRIDGE" 2>/dev/null || true
if [ "$AUTHED" != "1" ]; then
  echo "google-workspace: токен не получен за 5 минут — проверь, что вход в браузере завершён, и redirect URI http://localhost:3334/oauth/callback зарегистрирован" >&2
  exit 1
fi
echo "google-workspace: готово. Тулзы gmail доступны агенту (текущая и новые сессии)."
