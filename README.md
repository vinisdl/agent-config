# agent-config

Repositório central de configurações, agentes, prompts e templates reutilizáveis para ferramentas de coding agents — **Claude Code**, **Codex** e **Cursor**.

---

## Propósito

Este repositório é a **fonte da verdade** para configurações compartilhadas entre agentes de desenvolvimento. Ele centraliza:

- Especificação canónica de papéis (`shared/agents/`) e formatos nativos por ferramenta
- Prompts reutilizáveis
- Templates de artefatos (ADRs, PRDs, Tasks)
- Configurações de ferramentas (Claude, Codex, Cursor)
- Documentação de convenções e onboarding

O objetivo é evitar configurações espalhadas, inconsistentes ou não versionadas entre projetos e membros do time.

---

## Estrutura de pastas

```
agent-config/
├─ README.md
├─ .gitignore
├─ shared/                        # Conteúdo agnóstico de ferramenta
│  ├─ agents/
│  │  ├─ platforms.json           # Metadados por plataforma (claude/codex/cursor)
│  │  └─ <papel>.md               # Texto único do prompt por agente
│  ├─ prompts/
│  ├─ templates/
│  └─ docs/
├─ claude/                        # Específico para Claude Code
│  ├─ settings.json
│  ├─ settings.local.example.json
│  ├─ CLAUDE.md
│  ├─ agents/                     # Só .gitkeep; saída real em ~/.claude/agents (install)
│  ├─ skills/                     # Slash commands (→ ~/.claude/commands)
│  └─ hooks/
├─ codex/                         # Específico para Codex
│  ├─ config.toml
│  ├─ config.local.example.toml
│  ├─ AGENTS.md
│  ├─ profiles/                   # Perfis .toml (→ ~/.codex/profiles)
│  ├─ skills/                     # Só .gitkeep; skills em ~/.agents/skills (install)
│  └─ hooks.json
├─ cursor/                        # Específico para Cursor
│  ├─ AGENTS.md
│  ├─ rules/                      # Regras versionáveis; agent-*.mdc só no home após install
│  ├─ skills/
│  ├─ hooks/
│  └─ docs/
└─ scripts/
   ├─ build-agents.ps1 / build-agents.sh  # Gera agentes no home (install/sync)
   ├─ install.sh / install.ps1
   └─ sync.sh / sync.ps1
```

---

## Diferença entre `shared`, `claude`, `codex` e `cursor`

| Pasta     | O que contém                                              | Quando usar                          |
|-----------|-----------------------------------------------------------|--------------------------------------|
| `shared/` | Agentes, prompts e templates agnósticos de ferramenta     | Sempre que o conteúdo puder ser reusado por qualquer ferramenta |
| `claude/` | Configurações, skills (slash commands), hooks e agents do Claude Code | Ao configurar o Claude |
| `codex/`  | `AGENTS.md`, perfis TOML, skills (formato OpenAI), hooks | Ao configurar o Codex |
| `cursor/` | `AGENTS.md`, regras `.mdc`, skills, hooks, docs          | Ao configurar o Cursor |

**Papéis (architect, reviewer, …):** o **texto** do prompt só em `shared/agents/<nome>.md`; metadados em `shared/agents/platforms.json`. No **fim** do `install`/`sync` corre-se `build-agents.ps1` (Windows) ou `build-agents.sh` (Unix; requer **jq**) e escreve-se no **home** — nada a commitar desses artefactos.

**Regra principal:** não duplicar sem necessidade. Prompts e templates canónicos em `shared/`; formatos por plataforma em `claude/`, `codex/`, `cursor/`.

---

## Como instalar / sincronizar

### Instalação inicial

```bash
# Unix/macOS
bash scripts/install.sh

# Windows (PowerShell)
.\scripts\install.ps1
```

### Sincronização de atualizações

```bash
# Unix/macOS
bash scripts/sync.sh

# Windows (PowerShell)
.\scripts\sync.ps1
```

No **fim** de `install` e `sync`, os scripts chamam `scripts/build-agents.ps1` ou `scripts/build-agents.sh`, que **concatenam** `shared/agents/<nome>.md` + `shared/agents/platforms.json` e escrevem **só no teu home**: `~/.claude/agents/`, `~/.agents/skills/<nome>/` e `~/.cursor/agent-config/rules/agent-*.mdc`. Em **Unix/macOS** é preciso **jq** no PATH (`brew install jq`, `apt install jq`, …). Esses ficheiros gerados **não são versionados** (`.gitignore`).

O resto da cópia vai para `~/.claude`, `~/.codex` e `~/.cursor/agent-config` como antes, sem sobrescrever `.local.*`.

Regenerar só os agentes:

```powershell
# Windows (na raiz do repo)
.\scripts\build-agents.ps1 -RepoRoot $PWD -ClaudeAgents "$env:USERPROFILE\.claude\agents" -CodexSkills "$env:USERPROFILE\.agents\skills" -CursorRules "$env:USERPROFILE\.cursor\agent-config\rules"
```

```bash
# Unix (na raiz do repo)
bash scripts/build-agents.sh "$(pwd)" "$HOME/.claude/agents" "$HOME/.agents/skills" "$HOME/.cursor/agent-config/rules"
```

### Instalação manual (Claude)

```bash
# Copie o settings.json para o diretório .claude do seu projeto
cp claude/settings.json /path/to/project/.claude/settings.json

# Copie o CLAUDE.md para a raiz do projeto
cp claude/CLAUDE.md /path/to/project/CLAUDE.md
```

### Instalação manual (Codex)

```bash
# Copie o config.toml para o diretório .codex do seu projeto
cp codex/config.toml /path/to/project/.codex/config.toml
```

### Instalação manual (Cursor)

Copie `cursor/` para o `.cursor/` do projeto ou use `~/.cursor/agent-config/` após correr os scripts de instalação.

---

## Como adicionar conteúdo

### Novo agente (papel)

1. Crie ou edite **só** o texto do papel em `shared/agents/<nome>.md` (única fonte do prompt).
2. Adicione a entrada `<nome>` em `shared/agents/platforms.json` com os blocos `claude`, `codex` e `cursor` (descrições para delegação, `tools`, `alwaysApply`, etc.).
3. Correr `install` ou `sync` (ou `build-agents.ps1` / `build-agents.sh` manualmente) para materializar no home — **nada a commitar** dessa geração.
4. Documente o papel em `shared/docs/conventions.md` se introduzir um novo padrão.

### Novo prompt

1. Crie `shared/prompts/<nome>.md` com o prompt reutilizável.
2. Se houver variações específicas por ferramenta, crie `claude/skills/<nome>.md` (slash commands) ou extensões em `cursor/skills/`, referenciando o original.

### Novo template

1. Crie `shared/templates/<nome>.md` seguindo o padrão minimalista existente.

### Novo perfil Codex (TOML)

1. Crie `codex/profiles/<nome>.toml` baseado nos existentes (sincronizados para `~/.codex/profiles/`).
2. Documente o propósito no próprio ficheiro e, se for relevante, neste README.

---

## Convenções de nomenclatura

- Arquivos e pastas: `kebab-case`
- Agentes: substantivos de papel (`architect`, `reviewer`, `qa-engineer`)
- Prompts: ações (`review-pr`, `write-spec`, `bug-investigation`)
- Perfis: intenção de execução (`fast-dev`, `safe-prod`, `architect`)

---

## Política de segurança

- **Nunca versionar segredos, tokens ou credenciais.**
- Arquivos com overrides locais devem usar o sufixo `.local` e estão no `.gitignore`.
- Use os arquivos `.example` como base para criar seus overrides locais.
- Veja `shared/docs/security.md` para a política completa.

---

## Contribuindo

1. Faça um fork ou branch a partir de `main`.
2. Siga as convenções deste README e de `shared/docs/conventions.md`.
3. Nunca commite arquivos locais ou segredos.
4. Abra um PR com descrição clara do que foi adicionado ou alterado.
5. Prompts e hooks devem ser revisados antes do merge — veja `shared/docs/security.md`.
