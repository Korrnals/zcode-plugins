# Korrnals Community — маркетплейс плагинов ZCode

Комьюнити-маркетплейс для [ZCode](https://z.ai). Содержит плагины, которые подключают к агенту внешние сервисы через MCP.

## Требования

- ZCode Desktop (Linux/macOS; Windows — только через WSL/Git Bash для bash-лаунчера).
- bash и любой Node.js-рантайм. Node не обязателен: лаунчер ищет его в порядке `GW_NODE` → встроенный запасной путь → PATH → Electron-бинарник ZCode (ELECTRON_RUN_AS_NODE); если не нашлось ничего — установите [Node.js](https://nodejs.org).
- Браузер для первого OAuth-входа в Google и свободные порты 3334–3342 (только на момент входа).

## Установка

1. В ZCode: **Settings → Plugin Management → вкладка Discover → «+» → Add Plugin Marketplace** → вставьте URL репозитория:
   ```
   https://github.com/Korrnals/zcode-plugins
   ```
   (или локальный путь к клону репо — каталог `marketplace.json` лежит в корне).
2. **Personal → Korrnals Community → плагин → Install**.
3. Заполните настройки плагина: **Plugin Management → плагин → advanced settings**.

## Плагины

### [Google Workspace MCP](plugins/google-workspace/)

Официальные remote MCP-серверы Google: **Gmail** (включён), Drive, Calendar, Docs, Sheets, Slides, Chat, Tasks, People (объявлены, включаются переопределением в `~/.zcode/cli/config.json`).

- OAuth and automatic token refresh via the bundled `mcp-remote` bridge (vendored; node is located automatically, see Requirements).
- Деструктивные тулзы выключены по умолчанию (`trash_*, mark_*_spam, create_filter`); любой набор тулзов настраивается масками в настройках плагина.
- Нужен OAuth-клиент Google с галкой «Use this client for an AI-powered agent» и redirect URI для каждого сервиса — полная инструкция в скилле `google-workspace-setup` после установки.

### [Vesma — память для агентов](plugins/vesma/)

MCP-коннектор к самостоятельно развёрнутому серверу памяти [Vesma](https://github.com/vesmaro/vesma) (долгосрочная память с семантическим поиском, чекпоинты сессий, граф кода проекта, awareness параллельных сессий, lossless-сжатие контекста) **плюс** полный набор скиллов `vesma-*` (19) — дисциплина работы с памятью: тег-контракт, чекпоинты, recall-before-reread, домкепинг и т.д. Always-on гейты в `AGENTS.md` ставятся серверным установщиком (`vesma integration setup`) отдельно.

### [GCW — IT-команда](plugins/gcw/)

[GCW](https://github.com/Korrnals/GCW) (General Coding Workflow) целиком в виде плагина: **46 субагентов** — специалисты 21 департамента (инженерия, фронтенд, QA, безопасность, ML, продукт, дизайн, исследование, SRE…), **124 скилла** рабочих процессов и **9 слэш-команд** (`/gcw-tasks`, `/gcw-review`, `/gcw-research`…). Заметка: канонический репозиторий GCW приватный — содержимое плагина публикуется этим маркетплейсом по решению владельца.

## Для контрибьюторов

Структура:

```
plugins/
  marketplace.json      # каталог маркетплейса (имя, версии, отображение)
  google-workspace/     # .zcode-plugin/plugin.json + mcp/run.sh + vendor/ + skills/
  gcw/                  # собранный из канонического GCW (skills + agents + commands)
  vesma/                # собранный из vesma/integrations + MCP-коннектор
tools/
  build.sh              # интегратор: пересборка gcw/vesma из канонических репо
```

**Обновление собранных плагинов** (gcw, vesma) — перезапусти интегратор, обнови версии в манифестах и `marketplace.json`, закоммить:

```bash
tools/build.sh     # GCW_SRC=… VESMA_SRC=… — пути источников
```

Добавление/обновление остальных плагинов:

1. Внесите изменения в каталог плагина; поднимите `version` в `.zcode-plugin/plugin.json`.
2. Синхронизируйте `version`/`description` записи в `plugins/marketplace.json`.
3. Закоммитьте и запушьте. Установившие пользователи обновляются через **Plugin Management → Refresh / Update**.

## Лицензия

MIT — см. [LICENSE](LICENSE).
