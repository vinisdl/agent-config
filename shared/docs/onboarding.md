# Onboarding

Bem-vindo ao `agent-config`. Este guia explica como um desenvolvedor novo deve configurar o ambiente em menos de 10 minutos.

---

## 1. Clonar o repositório

```bash
git clone https://github.com/<org>/agent-config.git
cd agent-config
```

---

## 2. Copiar os arquivos de exemplo

Os arquivos com overrides locais **não são versionados**. Crie-os a partir dos exemplos:

```bash
# Claude
cp claude/settings.local.example.json claude/settings.local.json

# Codex
cp codex/config.local.example.toml codex/config.local.toml
```

Edite os arquivos copiados e preencha os placeholders com seus valores reais.

> **Nunca commite os arquivos `.local.*`** — eles estão no `.gitignore` e contêm dados pessoais.

---

## 3. Instalar as configurações no projeto

Use os scripts de instalação para copiar os arquivos base para o projeto onde você quer usá-los:

```bash
# Unix/macOS
bash scripts/install.sh

# Windows (PowerShell como Admin, se necessário)
.\scripts\install.ps1
```

Os scripts perguntarão o caminho do projeto-alvo antes de copiar qualquer coisa.

### Instalação manual (Claude)

```bash
# No diretório do seu projeto
mkdir -p .claude
cp /path/to/agent-config/claude/settings.json .claude/settings.json
cp /path/to/agent-config/claude/CLAUDE.md CLAUDE.md
```

### Instalação manual (Codex)

```bash
# No diretório do seu projeto
mkdir -p .codex
cp /path/to/agent-config/codex/config.toml .codex/config.toml
```

---

## 4. Validar o funcionamento

### Claude Code

```bash
# Abra um projeto com Claude Code e verifique se o CLAUDE.md foi carregado
claude
# O Claude deve mencionar as instruções do projeto na primeira resposta
```

### Codex

```bash
# Verifique se o config.toml está sendo lido
codex --config .codex/config.toml --print-config
```

---

## 5. Onde encontrar o quê

| O que você precisa            | Onde está                          |
|-------------------------------|------------------------------------|
| Definições de papéis          | `shared/agents/`                   |
| Prompts reutilizáveis         | `shared/prompts/`                  |
| Templates de artefatos        | `shared/templates/`                |
| Configuração do Claude        | `claude/settings.json`             |
| Slash commands do Claude      | `claude/skills/`                   |
| Configuração do Codex         | `codex/config.toml`                |
| Perfis do Codex (TOML)        | `codex/profiles/`                  |
| Metadados dos agentes (JSON)  | `shared/agents/platforms.json`     |
| Gerador Claude/Codex/Cursor   | `scripts/build-agents.ps1` / `build-agents.sh` (+ jq) |
| Regras / agente Cursor        | `cursor/rules/`, `cursor/AGENTS.md` |
| Convenções e glossário        | `shared/docs/conventions.md`       |
| Política de segurança         | `shared/docs/security.md`          |

---

## 6. Dúvidas frequentes

**P: Posso adicionar um prompt novo?**
Sim. Crie em `shared/prompts/` seguindo o padrão dos existentes. Se for específico de uma ferramenta, adicione em `claude/skills/` ou `cursor/skills/`.

**P: Posso alterar o `settings.json` para o meu ambiente?**
Não versione suas alterações. Use `settings.local.json` para overrides locais.

**P: Quero propor um novo agente. Como faço?**
Crie `shared/agents/<nome>.md` e a entrada em `shared/agents/platforms.json`, faça PR (só isso é versionado). Corra `install` ou `sync` na máquina (Unix: ter **jq** instalado) para materializar em `~/.claude/agents`, `~/.agents/skills` e `~/.cursor/.../rules`.
