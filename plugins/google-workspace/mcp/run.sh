#!/usr/bin/env bash
# google-workspace plugin: универсальный лаунчер mcp-remote для официальных
# MCP-серверов Google. Вызывается ZCode как stdio MCP-сервер:
#   run.sh <service>   где service = gmail|drive|calendar|docs|sheets|slides|chat|tasks|people
#
# Креды OAuth приходят из настроек плагина (env GW_CLIENT_ID / GW_CLIENT_SECRET),
# выключенные тулзы — GW_DISABLED_TOOLS (маски через запятую).
set -euo pipefail

SERVICE="${1:-}"
[ -n "$SERVICE" ] || { echo "google-workspace: usage: run.sh <service>" >&2; exit 1; }

# Без readlink -f: BSD/macOS его не поддерживает; установленные плагины — реальные каталоги.
PLUGIN_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# --- реестр сервисов: endpoint + фиксированный порт OAuth-callback.
# Redirect URI для Google Cloud Console: http://localhost:<PORT>/oauth/callback
case "$SERVICE" in
  gmail)    URL="https://gmailmcp.googleapis.com/mcp/v1";    PORT=3334 ;;
  drive)    URL="https://drivemcp.googleapis.com/mcp/v1";    PORT=3335 ;;
  calendar) URL="https://calendarmcp.googleapis.com/mcp/v1"; PORT=3336 ;;
  docs)     URL="https://docsmcp.googleapis.com/mcp/v1";     PORT=3337 ;;
  sheets)   URL="https://sheetsmcp.googleapis.com/mcp/v1";   PORT=3338 ;;
  tasks)    URL="https://tasksmcp.googleapis.com/mcp/v1";    PORT=3339 ;;
  slides)   URL="https://slidesmcp.googleapis.com/mcp/v1";   PORT=3340 ;;
  chat)     URL="https://chatmcp.googleapis.com/mcp/v1";     PORT=3341 ;;
  people)   URL="https://people.googleapis.com/mcp/v1";      PORT=3342 ;;
  *) echo "google-workspace: неизвестный сервис: $SERVICE" >&2; exit 1 ;;
esac

# --- креды обязательны; только безопасные символы (иначе сломают client.json)
[ -n "${GW_CLIENT_ID:-}" ] && [ -n "${GW_CLIENT_SECRET:-}" ] || {
  echo "google-workspace: не заданы GW_CLIENT_ID/GW_CLIENT_SECRET — заполни настройки плагина (Plugin Management → advanced settings)" >&2
  exit 1
}
case "${GW_CLIENT_ID}${GW_CLIENT_SECRET}" in
  *[!A-Za-z0-9._-]*) echo "google-workspace: недопустимые символы в GW_CLIENT_ID/GW_CLIENT_SECRET (ожидается [A-Za-z0-9._-])" >&2; exit 1 ;;
esac

# --- node: переопределение → standalone установка → PATH → ZCode/Electron как node
NODE=""
ELECTRON_AS_NODE=""
node_ok() { [ -f "$1" ] && [ -x "$1" ] && "$1" --version >/dev/null 2>&1; }
for cand in "${GW_NODE:-}" "$HOME/.zcode/mcp-gmail/node/bin/node"; do
  if [ -n "$cand" ] && node_ok "$cand"; then NODE="$cand"; break; fi
done
if [ -z "$NODE" ]; then
  NODE="$(command -v node 2>/dev/null || true)"
fi
if [ -z "$NODE" ]; then
  # Зондировать --version здесь нельзя: кандидат — desktop-бинарник, без
  # ELECTRON_RUN_AS_NODE он откроет GUI. Просто верим на [ -x ].
  for e in /opt/ZCode/zcode /usr/bin/zcode "/Applications/ZCode.app/Contents/MacOS/zcode"; do
    if [ -x "$e" ]; then NODE="$e"; ELECTRON_AS_NODE=1; break; fi
  done
fi
[ -n "$NODE" ] || { echo "google-workspace: не найден node runtime (см. скилл google-workspace-setup)" >&2; exit 1; }

# --- mcp-remote: вендоренный в плагин, иначе npx-cli.js из PATH.
# Шим `npx` (bash-скрипт с shebang) под $NODE запускать нельзя — нужен именно .js.
VENDORED="$PLUGIN_ROOT/vendor/node_modules/mcp-remote/dist/proxy.js"
if [ -f "$VENDORED" ]; then
  PROXY=( "$VENDORED" )
else
  NPX_CLI=""
  NPX_BIN="$(command -v npx 2>/dev/null || true)"
  if [ -n "$NPX_BIN" ]; then
    for cand in "$(dirname "$NPX_BIN")/npx-cli.js" \
                "$(dirname "$(dirname "$NPX_BIN")")/lib/node_modules/npm/bin/npx-cli.js"; do
      [ -f "$cand" ] && { NPX_CLI="$cand"; break; }
    done
  fi
  [ -n "$NPX_CLI" ] || {
    echo "google-workspace: vendor/node_modules отсутствует и npx-cli.js не найден — выполни 'npm install --prefix vendor mcp-remote@0.17.2' или установи Node.js" >&2
    exit 1
  }
  PROXY=( "$NPX_CLI" "-y" "mcp-remote@0.17.2" )
fi

# --- аргументы моста; файл кредов указывается как @path, сам файл пишется ниже
CONF_DIR="${GW_CONF_DIR:-$HOME/.zcode/google-workspace}"
CLIENT_FILE="$CONF_DIR/$SERVICE-client.json"

ARGS=(
  "$URL"
  "$PORT"
  "--callback-path" "/oauth/callback"
  "--static-oauth-client-info" "@$CLIENT_FILE"
  # Без этих двух параметров Google не выдаёт refresh_token — вход слетал бы каждый час.
  "--authorize-param" "access_type=offline"
  "--authorize-param" "prompt=consent"
)

# --- выключенные тулзы: маски через запятую, wildcard *
# ${DISABLED[@]+...} — совместимость с bash 3.2/macOS: пустой массив под set -u
IFS=',' read -ra DISABLED <<< "${GW_DISABLED_TOOLS:-}"
for pat in ${DISABLED[@]+"${DISABLED[@]}"}; do
  pat="$(printf '%s' "$pat" | tr -d ' \t\r')"
  [ -n "$pat" ] && ARGS+=( "--ignore-tool" "$pat" )
done

# --- dry-run до любых записей на диск: печатает команду и выходит
if [ "${GW_DRY_RUN:-0}" = "1" ]; then
  if [ -n "$ELECTRON_AS_NODE" ]; then printf 'ELECTRON_RUN_AS_NODE=1 '; fi
  printf '%q ' "${PROXY[@]}" "${ARGS[@]}"
  echo
  exit 0
fi

# --- client.json в пользовательском каталоге: секрет не светится в process list.
# Атомарная запись, права 0600 независимо от предыдущего состояния файла.
mkdir -p "$CONF_DIR"
chmod 700 "$CONF_DIR" 2>/dev/null || true
# Каталог токен-кэша mcp-remote создаём заранее с 700: сам он делает 755,
# а там лежат refresh-токены.
mkdir -p "$HOME/.mcp-auth/mcp-remote-v1"
chmod 700 "$HOME/.mcp-auth" "$HOME/.mcp-auth/mcp-remote-v1" 2>/dev/null || true
OLD_UMASK="$(umask)"
umask 177
printf '{"client_id":"%s","client_secret":"%s"}\n' "$GW_CLIENT_ID" "$GW_CLIENT_SECRET" > "$CLIENT_FILE.tmp.$$"
mv -f "$CLIENT_FILE.tmp.$$" "$CLIENT_FILE"
umask "$OLD_UMASK"
# Восстановили пользовательский umask перед exec: под 177 каталоги, которые
# создаёт mcp-remote для token-cache (там refresh_token), теряют бит execute
# и становятся непроходимыми; под 022 — наоборот, слишком широкими.

if [ -n "$ELECTRON_AS_NODE" ]; then
  ELECTRON_RUN_AS_NODE=1 exec "$NODE" "${PROXY[@]}" "${ARGS[@]}"
else
  exec "$NODE" "${PROXY[@]}" "${ARGS[@]}"
fi
