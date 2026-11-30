# Google Workspace MCP

**Gmail, Drive, Calendar, Docs, Sheets, Slides, Chat, Tasks и People — прямо в ZCode** через официальные remote MCP-серверы Google.

## Что вы получаете

- Gmail (включён по умолчанию): чтение/поиск тредов, черновики, ярлыки, ответы — с **form-подтверждениями** чувствительных действий.
- Drive, Calendar, Docs, Sheets, Slides, Chat, Tasks, People — объявлены в комплекте, включаются одной записью в конфиг (см. скилл `google-workspace-setup` после установки).

## Безопасность по умолчанию

Деструктивные инструменты **выключены из коробки**: `trash_*` (удаление писем), `mark_*_spam`, `create_filter` (автоправила входящих). Агент физически не видит и не может вызвать выключенный инструмент. Любой набор настраивается масками в настройках плагина — например, запретить отправку: `send_message,reply,forward`.

## Настройка (5 минут)

1. [Google Cloud Console](https://console.cloud.google.com) → проект → **Quick setup (Personal mode)** — создаст OAuth-клиент автоматически.
2. Redirect URI для Gmail: `http://localhost:3334/oauth/callback`; для остальных сервисов — порты 3335–3342 (таблица в скилле `google-workspace-setup`).
3. У клиента включите галку **«Use this client for an AI-powered agent»**.
4. **Plugin Management → Google Workspace MCP → advanced settings** → `clientId` и `clientSecret`.
5. Перезапустите сессию → первый вызов откроет браузер для входа Google → дальше токен обновляется сам.

## Требования

- bash + любой Node-рантайм (если Node нет — плагин использует Electron-рантайм ZCode).
- Браузер для первого OAuth-входа; свободные порты 3334–3342 на момент входа.
- Windows — через WSL/Git Bash.

## Обновление

Мост `mcp-remote` вендорится в плагин (версия зафиксирована) — обновления приходят вместе с релизами маркета.
