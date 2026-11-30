#!/usr/bin/env bash
# Интегратор маркетплейса: собирает ZCode-плагины из канонических репозиториев.
#
#   tools/build.sh          — собрать оба плагина (gcw, vesma)
#   GCW_SRC=… VESMA_SRC=… tools/build.sh   — нестандартные пути источников
#
# Источники и трансформации:
#   gcw  ← $GCW_SRC/plugins/gcw-*/   skills уже в формате <name>/SKILL.md (копия
#          с дедупликацией), agents <role>.agent.md → agents/gcw-<role>.md,
#          prompts <name>.prompt.md → commands/<name>.md
#   vesma ← $VESMA_SRC/integrations/skills/<name>.md → skills/<name>/SKILL.md;
#          MCP-объявление берётся из manifest-template рядом со скриптом.
#
# Скрипт НЕ редактирует источники и НЕ делает git-операции: собранное попадает
# в plugins/ и коммитится вручную (или CI) отдельным шагом.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PLUGINS="$REPO_ROOT/plugins"
GCW_SRC="${GCW_SRC:-/var/home/abyss/LABs/Projects/GCW}"
VESMA_SRC="${VESMA_SRC:-/var/home/abyss/LABs/Projects/Project-Vesma/vesma}"

log() { printf '[build] %s\n' "$*"; }
die() { printf '[build] ОШИБКА: %s\n' "$*" >&2; exit 1; }

[ -d "$GCW_SRC/plugins" ] || die "GCW не найден: $GCW_SRC (задай GCW_SRC=…)"
[ -d "$VESMA_SRC/integrations" ] || die "vesma не найден: $VESMA_SRC (задай VESMA_SRC=…)"

# ---------- gcw: union всех департаментов в один плагин ----------
build_gcw() {
  local OUT="$PLUGINS/gcw"
  # Готовим только генерируемые подкаталоги: рукописный .zcode-plugin/plugin.json
  # и README переживают пересборку.
  rm -rf "$OUT/skills" "$OUT/agents" "$OUT/commands"
  mkdir -p "$OUT/skills" "$OUT/agents" "$OUT/commands" "$OUT/.zcode-plugin"

  local dept skill total_skills=0 dup_skills=0 total_agents=0 total_cmds=0
  for dept in "$GCW_SRC"/plugins/gcw-*/; do
    [ -d "$dept" ] || continue
    # скиллы: каталоги <name>/SKILL.md; дубликаты между департаментами —
    # первый wins (контент общих скиллов идентичен), факт фиксируем.
    if [ -d "$dept/skills" ]; then
      for skill in "$dept"/skills/*/; do
        [ -f "$skill/SKILL.md" ] || continue
        local name; name="$(basename "$skill")"
        if [ -e "$OUT/skills/$name" ]; then
          dup_skills=$((dup_skills + 1))
        else
          cp -r "$skill" "$OUT/skills/$name"
          total_skills=$((total_skills + 1))
        fi
      done
    fi
    # агенты: <role>.agent.md → gcw-<role>.md (имя файла = subagent_type)
    if [ -d "$dept/agents" ]; then
      for agent in "$dept"/agents/*.agent.md; do
        [ -f "$agent" ] || continue
        local base; base="$(basename "$agent" .agent.md)"
        cp "$agent" "$OUT/agents/gcw-$base.md"
        total_agents=$((total_agents + 1))
      done
    fi
    # промпты: <name>.prompt.md → commands/<name>.md
    if [ -d "$dept/prompts" ]; then
      for prompt in "$dept"/prompts/*.prompt.md; do
        [ -f "$prompt" ] || continue
        local base; base="$(basename "$prompt" .prompt.md)"
        cp "$prompt" "$OUT/commands/$base.md"
        total_cmds=$((total_cmds + 1))
      done
    fi
  done

  # LICENSE канонического репо + пользовательская страница плагина
  [ -f "$GCW_SRC/LICENSE" ] && cp "$GCW_SRC/LICENSE" "$OUT/LICENSE"
  [ -f "$REPO_ROOT/tools/templates/gcw-README.md" ] && cp "$REPO_ROOT/tools/templates/gcw-README.md" "$OUT/README.md"
  log "gcw: skills=$total_skills (дублей пропущено $dup_skills), agents=$total_agents, commands=$total_cmds"
}

# ---------- vesma: плоские .md → каталоги + MCP из манифеста-шаблона ----------
build_vesma() {
  local OUT="$PLUGINS/vesma"
  # Аналогично: манифест и README не пересоздаются, только генерируемые skills/.
  rm -rf "$OUT/skills"
  mkdir -p "$OUT/skills" "$OUT/.zcode-plugin"

  local src total=0
  for src in "$VESMA_SRC"/integrations/skills/*.md; do
    [ -f "$src" ] || continue
    local name; name="$(basename "$src" .md)"
    mkdir -p "$OUT/skills/$name"
    cp "$src" "$OUT/skills/$name/SKILL.md"
    total=$((total + 1))
  done

  # скилл настройки коннектора: каталог = имени скилла в frontmatter
  local OLD="$REPO_ROOT/tools/templates/vesma-connector"
  if [ -d "$OLD" ]; then
    cp -r "$OLD" "$OUT/skills/vesma"
    total=$((total + 1))
  fi

  # LICENSE канонического репо + пользовательская страница плагина
  [ -f "$VESMA_SRC/LICENSE" ] && cp "$VESMA_SRC/LICENSE" "$OUT/LICENSE"
  [ -f "$REPO_ROOT/tools/templates/vesma-README.md" ] && cp "$REPO_ROOT/tools/templates/vesma-README.md" "$OUT/README.md"
  log "vesma: skills=$total"
}

build_gcw
build_vesma
log "готово; дальше: обнови plugins/marketplace.json (версии/описания) и закоммить"
