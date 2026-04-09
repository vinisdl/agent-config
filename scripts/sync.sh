#!/usr/bin/env bash
# sync.sh — Sincroniza configuracoes globais do agent-config
# Destino: ~/.claude, ~/.codex, ~/.agents/skills e ~/.cursor/agent-config
# Atualiza arquivos base sem sobrescrever overrides locais (.local.*).
# Seguro para reexecucao.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

CLAUDE_DIR="$HOME/.claude"
CODEX_DIR="$HOME/.codex"
CURSOR_AGENT_DIR="$HOME/.cursor/agent-config"
AGENTS_SKILLS_DIR="$HOME/.agents/skills"

# ---------------------------------------------
# Cores
# ---------------------------------------------
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

log_ok()      { echo -e "${GREEN}[OK]${NC} $*"; }
log_warn()    { echo -e "${YELLOW}[!]${NC}  $*"; }
log_info()    { echo "      $*"; }
log_section() { echo -e "\n${CYAN}-- $* ${NC}"; }

# ---------------------------------------------
# Funcao: sincronizar arquivo (nao toca .local.*)
# ---------------------------------------------
sync_file() {
  local src="$1"
  local dst="$2"

  if [[ "$dst" == *".local."* ]]; then
    log_warn "Ignorando arquivo local: $dst"
    return
  fi

  mkdir -p "$(dirname "$dst")"

  if [ -f "$dst" ]; then
    if diff -q "$src" "$dst" > /dev/null 2>&1; then
      log_info "Sem mudancas: $dst"
    else
      cp "$src" "$dst"
      log_ok "Atualizado: $dst"
    fi
  else
    cp "$src" "$dst"
    log_ok "Criado: $dst"
  fi
}

# ---------------------------------------------
# Funcao: sincronizar pasta recursivamente
# ---------------------------------------------
sync_dir() {
  local src_dir="$1"
  local dst_dir="$2"
  [ -d "$src_dir" ] || return 0
  find "$src_dir" -type f | while read -r f; do
    local relative="${f#$src_dir/}"
    sync_file "$f" "$dst_dir/$relative"
  done
}

# ---------------------------------------------
# Header
# ---------------------------------------------
echo ""
echo "+======================================"
echo "|   agent-config -- Sincronizacao"
echo "+======================================"
echo ""
echo "  Claude : $CLAUDE_DIR"
echo "  Codex  : $CODEX_DIR"
echo "  Cursor : $CURSOR_AGENT_DIR"
echo "  Skills (Codex): $AGENTS_SKILLS_DIR"

# ---------------------------------------------
# Claude (~/.claude)
# ---------------------------------------------
log_section "Claude Code"
sync_file     "$REPO_ROOT/claude/settings.json"               "$CLAUDE_DIR/settings.json"
sync_file     "$REPO_ROOT/claude/settings.local.example.json" "$CLAUDE_DIR/settings.local.example.json"
sync_file     "$REPO_ROOT/claude/CLAUDE.md"                   "$CLAUDE_DIR/CLAUDE.md"
sync_dir      "$REPO_ROOT/claude/skills"                     "$CLAUDE_DIR/commands"
sync_dir      "$REPO_ROOT/claude/hooks"                      "$CLAUDE_DIR/hooks"
sync_dir      "$REPO_ROOT/shared/prompts"                     "$CLAUDE_DIR/prompts"
sync_dir      "$REPO_ROOT/shared/templates"                   "$CLAUDE_DIR/templates"
sync_dir      "$REPO_ROOT/shared/docs"                        "$CLAUDE_DIR/docs"

# ---------------------------------------------
# Codex (~/.codex)
# ---------------------------------------------
log_section "Codex"
sync_file     "$REPO_ROOT/codex/config.toml"               "$CODEX_DIR/config.toml"
sync_file     "$REPO_ROOT/codex/config.local.example.toml" "$CODEX_DIR/config.local.example.toml"
sync_file     "$REPO_ROOT/codex/AGENTS.md"                 "$CODEX_DIR/AGENTS.md"
sync_file     "$REPO_ROOT/codex/hooks.json"                "$CODEX_DIR/hooks.json"
sync_dir      "$REPO_ROOT/codex/profiles"                  "$CODEX_DIR/profiles"
sync_dir      "$REPO_ROOT/shared/prompts"                  "$CODEX_DIR/prompts"
sync_dir      "$REPO_ROOT/shared/templates"                "$CODEX_DIR/templates"
sync_dir      "$REPO_ROOT/shared/docs"                     "$CODEX_DIR/docs"

# ---------------------------------------------
# Cursor (~/.cursor/agent-config)
# ---------------------------------------------
log_section "Cursor"
sync_file     "$REPO_ROOT/cursor/AGENTS.md"                 "$CURSOR_AGENT_DIR/AGENTS.md"
sync_dir      "$REPO_ROOT/cursor/rules"                    "$CURSOR_AGENT_DIR/rules"
sync_dir      "$REPO_ROOT/cursor/skills"                   "$CURSOR_AGENT_DIR/skills"
sync_dir      "$REPO_ROOT/cursor/hooks"                    "$CURSOR_AGENT_DIR/hooks"
sync_dir      "$REPO_ROOT/cursor/docs"                     "$CURSOR_AGENT_DIR/docs"

log_section "Agentes (gerados no home)"
bash "$SCRIPT_DIR/build-agents.sh" \
  "$REPO_ROOT" \
  "$CLAUDE_DIR/agents" \
  "$AGENTS_SKILLS_DIR" \
  "$CURSOR_AGENT_DIR/rules" || exit 1

echo ""
log_ok "Sincronizacao concluida."
log_warn "Overrides locais (.local.*) nao foram alterados."
echo ""
