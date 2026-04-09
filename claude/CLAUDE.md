# Instruções de Projeto — agent-config

Este repositório centraliza configurações, agentes, prompts e templates reutilizáveis para coding agents. Leia estas instruções antes de qualquer tarefa.

---

## Estrutura e navegação

```
shared/     → conteúdo agnóstico de ferramenta (fonte da verdade)
claude/     → específico do Claude Code
codex/      → específico do Codex
scripts/    → automações de instalação e sincronização
```

**Antes de criar qualquer arquivo**, verifique se já existe algo equivalente em `shared/`. A duplicação deve ser evitada.

---

## Como reutilizar conteúdo de `shared/`

- Para **agentes (subagentes)**: edita **apenas** `shared/agents/<nome>.md` e `shared/agents/platforms.json`; `install`/`sync` regeneram `~/.claude/agents/<nome>.md` (nada disso é commitado no repo).
- Para **prompts**: use `shared/prompts/<nome>.md` como base. Ficheiros em `claude/skills/` (slash commands) podem enriquecer o prompt com contexto local, mas não devem duplicar a instrução central.
- Para **templates**: referencie `shared/templates/` nos prompts que produzem artefatos. Não recrie a estrutura do template nos arquivos de comando.

---

## Convenções de resposta

- Respostas devem ser **concisas e acionáveis**. Evite preamble longo.
- Ao sugerir mudanças em arquivos existentes, faça **edições pontuais** — não reescreva o arquivo inteiro.
- Ao criar novos arquivos, siga o padrão `kebab-case` e coloque na pasta correta.
- Use Markdown bem estruturado. Listas para itens paralelos, tabelas para comparações.
- Não adicione comentários ou docstrings em código que não foi modificado.

---

## Evitar duplicação

1. Se o conteúdo pode ser compartilhado → `shared/`
2. Se é específico do Claude → `claude/`
3. Se é específico do Codex → `codex/`
4. Nunca copie conteúdo de `shared/` para pastas específicas — referencie ou adapte.

Quando houver sobreposição conceitual, mantenha a versão canônica em `shared/` e documente a relação no arquivo específico.

---

## Segurança

- **Nunca inclua tokens, senhas, chaves ou credenciais** em qualquer arquivo.
- Arquivos com valores locais usam sufixo `.local` e são ignorados pelo `.gitignore`.
- Scripts em `scripts/` devem ser inspecionados antes de sugerir execução.
- Leia `shared/docs/security.md` para a política completa.

---

## Mudanças mínimas e coesas

- Prefira alterações pequenas e focadas. Um commit deve ter um único propósito claro.
- Não refatore código ou documentação que não foi solicitada.
- Não adicione features além do que foi pedido.
- Se uma tarefa exige mudanças em múltiplas áreas, proponha antes de executar.

---

## Arquivos que nunca devem ser modificados sem confirmação

- `claude/settings.json` — impacta todos os projetos que usam esta configuração
- `shared/docs/security.md` — política de segurança do time
- `scripts/install.*` e `scripts/sync.*` — podem afetar ambientes de produção

---

## Referências úteis

- Convenções e glossário: `shared/docs/conventions.md`
- Onboarding: `shared/docs/onboarding.md`
- Segurança: `shared/docs/security.md`
