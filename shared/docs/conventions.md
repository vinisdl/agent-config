# Convenções do repositório

Este documento define os conceitos e padrões de nomenclatura usados em todo o repositório `agent-config`.

---

## Glossário de conceitos

### Agent (Agente)

**O que é:** Definição de um papel ou persona que um coding agent assume ao executar uma tarefa.

**Especificação canónica (texto, agnóstica):** `shared/agents/<nome>.md` — objetivo, entradas, saídas, restrições, checklist. Serve como contrato do time e base para os formatos abaixo.

**Formatos nativos por ferramenta (após install/sync):**

| Ferramenta   | Onde fica gerado (home)   | Formato | Fonte no repo |
|--------------|---------------------------|---------|---------------|
| Claude Code  | `~/.claude/agents/<nome>.md` | [Frontmatter YAML](https://code.claude.com/docs/en/sub-agents) + corpo = `shared/agents/<nome>.md` | `shared/agents/*.md` + `platforms.json` |
| Codex        | `~/.agents/skills/<nome>/SKILL.md` | [Agent Skill](https://developers.openai.com/codex/skills) | idem |
| Cursor       | `~/.cursor/agent-config/rules/agent-<nome>.mdc` | Regra `.mdc` | idem |

**Geração:** `scripts/build-agents.ps1` ou `scripts/build-agents.sh` (último passo de `install`/`sync`; o `.sh` requer **jq**) concatena metadados + corpo e **não escreve** no clone do repo — os artefactos estão no `.gitignore`. **Edite o prompt só em `shared/agents/<nome>.md` e metadados em `platforms.json`.**

**Exemplos de papéis:** `architect`, `reviewer`, `qa-engineer`, `release-manager`

---

### Prompt

**O que é:** Instrução reutilizável que orienta o agente a produzir um output específico. Pode conter placeholders.

**Localização canônica:** `shared/prompts/`

**Características:**
- Orientado a tarefa (verbo + objeto: `review-pr`, `write-spec`)
- Usa placeholders no formato `{{NOME_DO_CAMPO}}`
- Pode ser especializado por ferramenta em `claude/skills/` (slash commands) ou extensões em `cursor/skills/`

**Exemplos:** `review-pr`, `write-spec`, `bug-investigation`, `release-notes`

---

### Template

**O que é:** Estrutura de um artefato de saída. Não instrui o agente — define o formato do documento a ser produzido.

**Localização canônica:** `shared/templates/`

**Características:**
- Define seções e campos esperados no documento final
- Agnóstico de ferramenta
- Usado como referência pelo agente ao produzir output

**Exemplos:** `adr`, `prd`, `task`

---

### Profile (Perfil)

**O que é:** Conjunto de configurações de execução que define o comportamento de uma ferramenta em um contexto específico.

**Localização canônica:** `codex/profiles/*.toml` (sincronizados para `~/.codex/profiles/`)

**Características:**
- Define parâmetros como modelo, temperatura, limites de contexto
- Representa um *modo de operação* (fast-dev, safe-prod, architect)
- Não define o conteúdo das respostas — apenas o comportamento da execução

**Exemplos:** `fast-dev`, `reviewer`, `architect`, `safe-prod`

---

### Command (Comando)

**O que é:** Atalho específico de ferramenta que invoca um prompt reutilizável com contexto local.

**Localização canônica:** `claude/skills/*.md` no repositório (sincronizados para `~/.claude/commands/`)

**Características:**
- Invocado via slash command (ex: `/review-pr`)
- Geralmente aponta para um prompt em `shared/prompts/`
- Pode enriquecer o prompt com contexto do ambiente local (arquivo aberto, diff atual)

**Exemplos:** `/review-pr`, `/write-spec`, `/investigate-bug`

---

## Nomenclatura de arquivos

| Tipo       | Padrão           | Exemplo                  |
|------------|------------------|--------------------------|
| Agente     | `kebab-case.md`  | `qa-engineer.md`         |
| Prompt     | `kebab-case.md`  | `bug-investigation.md`   |
| Template   | `kebab-case.md`  | `adr.md`                 |
| Perfil     | `kebab-case.toml`| `fast-dev.toml`          |
| Comando    | `kebab-case.md`  | `investigate-bug.md`     |
| Config     | `kebab-case.json`/`.toml` | `settings.json` |

---

## Regras de organização

1. **Shared first:** se o conteúdo puder ser reutilizado por qualquer ferramenta, vai em `shared/`.
2. **Sem duplicação:** adapte o conteúdo de `shared/` nos arquivos específicos, não copie.
3. **Versão canônica clara:** quando há adaptação específica, referencie o arquivo original em `shared/`.
4. **Arquivos `.example`:** overrides locais usam sufixo `.local` e só o `.example` é versionado.
5. **Sem segredos:** nenhum arquivo versionado deve conter tokens, senhas ou chaves.
