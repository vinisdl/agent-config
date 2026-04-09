#!/usr/bin/env bash
# build-agents.sh — Gera subagentes Claude, skills Codex e regras Cursor no home.
# Fontes: shared/agents/<id>.md + shared/agents/platforms.json
# Requer: jq
# Uso: build-agents.sh <REPO_ROOT> <CLAUDE_AGENTS_DIR> <CODEX_SKILLS_DIR> <CURSOR_RULES_DIR>

set -euo pipefail

if [[ $# -ne 4 ]]; then
  echo "Uso: $0 <REPO_ROOT> <CLAUDE_AGENTS> <CODEX_SKILLS> <CURSOR_RULES>" >&2
  exit 1
fi

REPO_ROOT="$(cd "$1" && pwd)"
CLAUDE_AGENTS="$2"
CODEX_SKILLS="$3"
CURSOR_RULES="$4"

if ! command -v jq >/dev/null 2>&1; then
  echo "ERRO: jq e necessario (https://jqlang.org/). Ex.: brew install jq / apt install jq" >&2
  exit 1
fi

SHARED_AGENTS="$REPO_ROOT/shared/agents"
META="$SHARED_AGENTS/platforms.json"

if [[ ! -f "$META" ]]; then
  echo "ERRO: falta $META" >&2
  exit 1
fi

# Emite YAML frontmatter a partir de um objeto JSON (stdin): chave: valor em JSON (tojson)
emit_frontmatter() {
  echo "---"
  jq -r 'to_entries[] | select(.value != null) | "\(.key): \(.value | tojson)"'
  echo "---"
}

write_claude() {
  local id="$1"
  local body="$2"
  local out="$CLAUDE_AGENTS/$id.md"
  mkdir -p "$(dirname "$out")"
  {
    jq ".[\"$id\"].claude" "$META" | emit_frontmatter
    printf '%s\n' "$body"
  } >"$out"
  echo "[ok] $out"
}

write_codex_skill() {
  local id="$1"
  local body="$2"
  local dir="$CODEX_SKILLS/$id"
  mkdir -p "$dir"
  local out="$dir/SKILL.md"
  {
    jq ".[\"$id\"].codex | {name, description}" "$META" | emit_frontmatter
    printf '%s\n' "$body"
  } >"$out"
  echo "[ok] $out"
}

write_cursor_rule() {
  local id="$1"
  local body="$2"
  mkdir -p "$CURSOR_RULES"
  local out="$CURSOR_RULES/agent-$id.mdc"
  local preamble
  preamble="$(jq -r ".[\"$id\"].cursor.preamble // empty" "$META")"
  {
    jq ".[\"$id\"].cursor | {description, alwaysApply}" "$META" | emit_frontmatter
    if [[ -n "$preamble" ]]; then
      printf '%s' "$preamble"
    fi
    printf '%s\n' "$body"
  } >"$out"
  echo "[ok] $out"
}

while IFS= read -r id; do
  [[ "$id" == _* ]] && continue
  body_file="$SHARED_AGENTS/$id.md"
  if [[ ! -f "$body_file" ]]; then
    echo "ERRO: falta corpo $body_file" >&2
    exit 1
  fi
  body="$(cat "$body_file")"

  if jq -e ".[\"$id\"].claude" "$META" >/dev/null 2>&1; then
    write_claude "$id" "$body"
  fi
  if jq -e ".[\"$id\"].codex" "$META" >/dev/null 2>&1; then
    write_codex_skill "$id" "$body"
  fi
  if jq -e ".[\"$id\"].cursor" "$META" >/dev/null 2>&1; then
    write_cursor_rule "$id" "$body"
  fi
done < <(jq -r 'keys[]' "$META")

echo "build-agents: concluido."
