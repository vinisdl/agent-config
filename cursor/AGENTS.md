# Cursor — contexto do agente

Este ficheiro é a **entrada de instruções** para o Cursor neste repositório de configuração.

- Conteúdo **agnóstico de ferramenta**: `shared/` (agentes, prompts, templates, docs).
- **Regras** do Cursor: `cursor/rules/` — podes versionar regras tuas (`.mdc`). Os `agent-*.mdc` de papel são **gerados só em** `~/.cursor/agent-config/rules/` no fim de `install`/`sync` (`build-agents.ps1` / `build-agents.sh`); o prompt edita-se em `shared/agents/`, não nesses `.mdc`.
- **Skills** específicas do Cursor: `cursor/skills/`.
- **Hooks** (se aplicável): `cursor/hooks/`.
- **Documentação** só do Cursor: `cursor/docs/`.

Instalação ou cópia para `~/.cursor` (ou para `.cursor/` no projeto) é feita pelos scripts em `scripts/` — ver `README.md`.
