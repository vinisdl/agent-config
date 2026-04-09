#!/usr/bin/env bash
# install.sh — Instala configuracoes globais do agent-config
# Destino: ~/.claude, ~/.codex, ~/.agents/skills e ~/.cursor/agent-config
# Nao sobrescreve arquivos existentes.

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
# Funcao: copiar arquivo se nao existir
# ---------------------------------------------
safe_copy() {
  local src="$1"
  local dst="$2"
  if [ -f "$dst" ]; then
    log_warn "Ja existe, pulando: $dst"
  else
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    log_ok "Copiado: $dst"
  fi
}

# ---------------------------------------------
# Funcao: copiar pasta recursivamente
# ---------------------------------------------
safe_copy_dir() {
  local src_dir="$1"
  local dst_dir="$2"
  [ -d "$src_dir" ] || return 0
  find "$src_dir" -type f | while read -r f; do
    local relative="${f#$src_dir/}"
    safe_copy "$f" "$dst_dir/$relative"
  done
}

# ---------------------------------------------
# Header
# ---------------------------------------------
echo ""
echo "+======================================"
echo "|   agent-config -- Instalacao"
echo "+======================================"
echo ""
echo "  Claude : $CLAUDE_DIR"
echo "  Codex  : $CODEX_DIR"
echo "  Cursor : $CURSOR_AGENT_DIR"
echo "  Skills (Codex): $AGENTS_SKILLS_DIR"
echo ""

# ---------------------------------------------
# Claude (~/.claude)
# ---------------------------------------------
log_section "Claude Code"
safe_copy     "$REPO_ROOT/claude/settings.json"               "$CLAUDE_DIR/settings.json"
safe_copy     "$REPO_ROOT/claude/settings.local.example.json" "$CLAUDE_DIR/settings.local.example.json"
safe_copy     "$REPO_ROOT/claude/CLAUDE.md"                   "$CLAUDE_DIR/CLAUDE.md"
safe_copy_dir "$REPO_ROOT/claude/skills"                     "$CLAUDE_DIR/commands"
safe_copy_dir "$REPO_ROOT/claude/hooks"                      "$CLAUDE_DIR/hooks"
safe_copy_dir "$REPO_ROOT/shared/prompts"                     "$CLAUDE_DIR/prompts"
safe_copy_dir "$REPO_ROOT/shared/templates"                   "$CLAUDE_DIR/templates"
safe_copy_dir "$REPO_ROOT/shared/docs"                        "$CLAUDE_DIR/docs"
echo ""

# ---------------------------------------------
# Codex (~/.codex)
# ---------------------------------------------
log_section "Codex"
safe_copy     "$REPO_ROOT/codex/config.toml"               "$CODEX_DIR/config.toml"
safe_copy     "$REPO_ROOT/codex/config.local.example.toml" "$CODEX_DIR/config.local.example.toml"
safe_copy     "$REPO_ROOT/codex/AGENTS.md"                 "$CODEX_DIR/AGENTS.md"
safe_copy     "$REPO_ROOT/codex/hooks.json"                "$CODEX_DIR/hooks.json"
safe_copy_dir "$REPO_ROOT/codex/profiles"                  "$CODEX_DIR/profiles"
safe_copy_dir "$REPO_ROOT/shared/prompts"                  "$CODEX_DIR/prompts"
safe_copy_dir "$REPO_ROOT/shared/templates"                "$CODEX_DIR/templates"
safe_copy_dir "$REPO_ROOT/shared/docs"                     "$CODEX_DIR/docs"
echo ""

# ---------------------------------------------
# Cursor (~/.cursor/agent-config)
# ---------------------------------------------
log_section "Cursor"
safe_copy     "$REPO_ROOT/cursor/AGENTS.md"                 "$CURSOR_AGENT_DIR/AGENTS.md"
safe_copy_dir "$REPO_ROOT/cursor/rules"                    "$CURSOR_AGENT_DIR/rules"
safe_copy_dir "$REPO_ROOT/cursor/skills"                   "$CURSOR_AGENT_DIR/skills"
safe_copy_dir "$REPO_ROOT/cursor/hooks"                    "$CURSOR_AGENT_DIR/hooks"
safe_copy_dir "$REPO_ROOT/cursor/docs"                     "$CURSOR_AGENT_DIR/docs"
echo ""

# ---------------------------------------------
# Agentes: gerados no home (nao versionados no repo)
# ---------------------------------------------
log_section "Agentes (gerados no home)"
bash "$SCRIPT_DIR/build-agents.sh" \
  "$REPO_ROOT" \
  "$CLAUDE_DIR/agents" \
  "$AGENTS_SKILLS_DIR" \
  "$CURSOR_AGENT_DIR/rules" || exit 1
echo ""

# ---------------------------------------------
# Proximos passos
# ---------------------------------------------
log_section "Proximos passos"
log_info "1. Crie seu override local do Claude:"
log_info "   cp $CLAUDE_DIR/settings.local.example.json $CLAUDE_DIR/settings.local.json"
echo ""
log_info "2. Crie seu override local do Codex:"
log_info "   cp $CODEX_DIR/config.local.example.toml $CODEX_DIR/config.local.toml"
echo ""
log_warn "NUNCA commite os arquivos .local.* -- eles podem conter segredos."
echo ""
log_ok "Instalacao concluida."
echo ""
