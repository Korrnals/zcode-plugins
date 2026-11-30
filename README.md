# Korrnals Community — маркетплейс плагинов ZCode

Комьюнити-маркетплейс для [ZCode](https://z.ai). Содержит плагины, которые подключают к агенту внешние сервисы через MCP.

## Требования

- ZCode Desktop (Linux/macOS; Windows — только через WSL/Git Bash для bash-лаунчера).
- bash и любой Node.js-рантайм. Node не обязателен: лаунчер ищет его в порядке `GW_NODE` → встроенный запасной путь → PATH → Electron-бинарник ZCode (ELECTRON_RUN_AS_NODE); если не нашлось ничего — установите [Node.js](https://nodejs.org).
- Браузер для первого OAuth-входа в Google и свободные порты 3334–3342 (только на момент входа).

## Установка

1. Склонируйте репозиторий (или укажите его URL / локальный путь напрямую):
   ```bash
   git clone <repo-url>
   ```
2. В ZCode: **Settings → Plugin Management → вкладка Discover → «+» → Add Plugin Marketplace** → вставьте путь к папке `plugins/` (или URL репозитория).
3. **Personal → Korrnals Community → плагин → Install**.
4. Заполните настройки плагина: **Plugin Management → плагин → advanced settings**.

## Плагины

### [Google Workspace MCP](plugins/google-workspace/)

Официальные remote MCP-серверы Google: **Gmail** (включён), Drive, Calendar, Docs, Sheets, Slides, Chat, Tasks, People (объявлены, включаются переопределением в `~/.zcode/cli/config.json`).

- OAuth и авто-refresh токенов — встроенный мост `mcp-remote` (вендоренный; node ищется автоматически, см. «Требования»).
- Деструктивные тулзы выключены по умолчанию (`trash_*, mark_*_spam, create_filter`); любой набор тулзов настраивается масками в настройках плагина.
- Нужен OAuth-клиент Google с галкой «Use this client for an AI-powered agent» и redirect URI для каждого сервиса — полная инструкция в скилле `google-workspace-setup` после установки.

### [Vesma Connector](plugins/vesma-connector/)

Подключает самостоятельно развёрнутый сервер памяти Vesma: долгосрочная память с семантическим поиском, чекпоинты сессий, граф кода проекта, awareness параллельных сессий, lossless-сжатие контекста.

## Для контрибьюторов

Структура:

```
plugins/
  marketplace.json      # каталог маркетплейса (имя, версии, отображение)
  google-workspace/     # .zcode-plugin/plugin.json + mcp/run.sh + vendor/ + skills/
  vesma-connector/      # .zcode-plugin/plugin.json + skills/
```

Добавление/обновление плагина:

1. Внесите изменения в каталог плагина; поднимите `version` в `.zcode-plugin/plugin.json`.
2. Синхронизируйте `version`/`description` записи в `plugins/marketplace.json`.
3. Закоммитьте и запушьте. Установившие пользователи обновляются через **Plugin Management → Refresh / Update**.

## Лицензия

MIT — см. [LICENSE](LICENSE).
