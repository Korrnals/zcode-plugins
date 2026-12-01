---
name: google-workspace-setup
description: Настройка и эксплуатация официальных MCP-серверов Google Workspace в ZCode через плагин google-workspace: создание OAuth-клиента в Google Cloud, redirect URI, включение сервисов, выключение деструктивных тулзов, диагностика OAuth (слетающий вход, отказ в доступе). Используется при первой настройке плагина, при добавлении нового сервиса Google (drive, calendar, docs...), при проблемах авторизации или когда нужно изменить список доступных агенту тулзов.
---

# Google Workspace MCP в ZCode

Плагин подключает официальные remote MCP-серверы Google (GA: Gmail, Drive, Calendar, Docs, Sheets, Slides, Chat, Tasks, People) через мост mcp-remote, который делает OAuth и авто-refresh токенов. Деструктивные тулзы выключаются фильтром `--ignore-tool` — выключенная тулза исчезает из набора агента и её вызов блокируется.

## Первая настройка (один раз)

1. **Google Cloud Console** → проект (можно один на все сервисы).
2. Включите API нужных сервисов. Быстро — через консоль:
   `APIs & Services → Library` → включите `Google Mail API`, `Google Drive API`, `Google Calendar API` и т.д. по мере надобности. Плюс включите MCP-API сервисов (`gmailmcp.googleapis.com`, `drivemcp.googleapis.com`, ...) — обычно достаточно Quick setup / личного onboarding'а. Через gcloud:
   ```bash
   gcloud services enable gmail.googleapis.com gmailmcp.googleapis.com \
     drive.googleapis.com drivemcp.googleapis.com --project=PROJECT_ID
   ```
3. **OAuth consent screen** (Google Auth Platform → Branding): имя приложения, support email, тип External; в Audience добавьте свой аккаунт в Test users.
4. **Clients → Create Client**: тип **Web application**, галка **«Use this client for an AI-powered agent»** — обязательна, без неё Google отклоняет запросы. Один клиент — на все сервисы.
5. **Redirect URI**: добавьте для каждого включаемого сервиса строку из таблицы ниже (все сразу можно — лимита на 9 хватит).

| Сервис | Redirect URI | Статус сервера |
|---|---|---|
| gmail | `http://localhost:3334/oauth/callback` | GA |
| drive | `http://localhost:3335/oauth/callback` | GA |
| calendar | `http://localhost:3336/oauth/callback` | GA |
| docs | `http://localhost:3337/oauth/callback` | GA |
| sheets | `http://localhost:3338/oauth/callback` | GA |
| tasks | `http://localhost:3339/oauth/callback` | GA |
| slides | `http://localhost:3340/oauth/callback` | GA |
| chat | `http://localhost:3341/oauth/callback` | GA |
| people | `http://localhost:3342/oauth/callback` | GA (без form elicitation) |

6. Скопируйте **Client ID** и **Client Secret** в настройки плагина: **Settings → Plugin Management → google-workspace → advanced settings** (поля `clientId`, `clientSecret`; secret хранится как sensitive-значение).
7. Перезапустите сессию. **Браузер Google откроется автоматически** при старте моста → вход → согласие на scopes. Дальше токен обновляется сам (`access_type=offline` + `prompt=consent` уже прошиты в лаунчере).
8. Повторный вход без перезапуска сессии — команда **`/google-workspace-auth`** (скрипт `mcp/auth.sh` читает креды из настроек плагина, открывает браузер, ждёт токен).

## Включение дополнительных сервисов

По умолчанию включён только `gmail`; остальные серверы объявлены с `"enabled": false`. Включить любой из них можно, определив сервер заново в пользовательском конфиге `~/.zcode/cli/config.json` — явный user-scope перекрывает объявления плагина:

```json
{
  "mcp": {
    "servers": {
      "drive": {
        "type": "stdio",
        "command": "bash",
        "args": ["/ПУТЬ/К/ПЛАГИНУ/mcp/run.sh", "drive"],
        "env": {
          "GW_CLIENT_ID": "…тот же client id…",
          "GW_CLIENT_SECRET": "…тот же secret…",
          "GW_DISABLED_TOOLS": "trash_*,mark_*_spam,create_filter"
        },
        "timeoutMs": 120000
      }
    }
  }
}
```

Путь к плагину: `~/.zcode/cli/plugins/cache/<marketplace>/<plugin>/<версия>/`. После правки перезапустить сессию.

## Выключение/включение тулзов

Настройка плагина `disabledTools` — список wildcard-масок через запятую, применяется ко всем сервисам плагина (где маска не совпадает с именем тулзы — просто не срабатывает). Изменения вступают в силу после перезапуска сессии.

- **Удаление писем:** `trash_*` (восстановление `untrash_*` остаётся доступным)
- **Спам:** `mark_*_spam`
- **Фильтры входящих:** `create_filter`
- **Отправка наружу:** `send_message`, `reply`, `forward`
- **Только чтение Gmail:** `label_*`, `unlabel_*`, `update_*`, `create_*`, `trash*`, `mark_*_spam`, `unmark_*_spam`, `untrash_*`, `apply_*`, `send_message`, `reply`, `forward`

Точные имена тулзов после подключения: спросить у агента список tools соответствующего сервера (или `tools/list`). Новые тулзы Google добавляет периодически — паттерны с wildcard продолжают покрывать их автоматически.

## Диагностика

- **Что именно запускается** — `GW_DRY_RUN=1 GW_CLIENT_ID=… GW_CLIENT_SECRET=… mcp/run.sh gmail` печатает полную команду и выходит, ничего не записывая.
- **Вход слетает каждый час** — Google не выдал refresh token. Лаунчер всегда передаёт `access_type=offline` + `prompt=consent`; если сессия всё равно одноразовая, удалите кэш токенов `~/.mcp-auth/` и пройдите вход заново.
- **Запросы отклоняются / invalid client** — проверьте галку «Use this client for an AI-powered agent» у OAuth-клиента и совпадение redirect URI из таблицы.
- **timeout при старте сессии** — первый вход: откройте браузер и завершите consent; `timeoutMs` сервера 120 секунд, после сохранения токенов коннект быстрый.
- **Тулзы не появились** — Settings → MCP: сервер `gmail` должен быть connected; логи mcp-remote: добавьте в `run.sh` флаг `--debug` (лог в `~/.mcp-auth/`).
- **OAuth-вход не завершается / EADDRINUSE** — во время входа порт сервиса (3334–3342) должен быть свободен: два сервиса могут проходить вход одновременно, два входа одного сервиса — нет.
- **Windows** — лаунчеру нужен bash (WSL/Git Bash) и node; путь к node можно задать через переопределение сервера (`env: {"GW_NODE": "C:\\…\\node.exe"}`).

## Безопасность

Google предупреждает о риске **indirect prompt injection**: содержимое писем/файлов может содержать инструкции, которые агент воспримет как команду. Практика: держите деструктивные тулзы выключенными; чувствительные операции Gmail-сервер подтверждает form elicitation (диалог подтверждения в ZCode); People elicitation не использует (Classroom в этот плагин не входит). Не подключайте почту к сессиям с недоверенным кодом.
