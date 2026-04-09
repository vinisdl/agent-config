# Instruções de Projeto — agent-config (Codex)

Este repositório centraliza configurações, agentes, prompts e templates reutilizáveis para coding agents. Leia estas instruções antes de qualquer tarefa.

---

## Uso de perfis

O Codex suporta perfis que ajustam o comportamento de execução. No repositório estão em `codex/profiles/` (sincronizados para `~/.codex/profiles/`).

Para usar um perfil específico:
```bash
codex --profile codex/profiles/fast-dev.toml "sua tarefa aqui"
```

## Agent skills (papéis)

As skills por papel são **geradas só no home** (`~/.agents/skills/<nome>/SKILL.md`) no fim de `install`/`sync`, via `scripts/build-agents.ps1` ou `build-agents.sh` (corpo: `shared/agents/<nome>.md`, frontmatter: `shared/agents/platforms.json`). **Não há cópia versionada** desses ficheiros dentro do repositório.

| Perfil        | Uso ideal                                     |
|---------------|-----------------------------------------------|
| `fast-dev`    | Iteração rápida, prototipação, tarefas simples |
| `reviewer`    | Revisão de código, análise cautelosa           |
| `architect`   | Decisões de design, impacto estrutural         |
| `safe-prod`   | Mudanças em produção, máxima cautela           |

---

## Uso de prompts compartilhados

Os prompts em `shared/prompts/` são a fonte canônica. Variações específicas do Codex podem documentar-se em `AGENTS.md` ou em comentários no fluxo de trabalho, sem duplicar o texto em `shared/`.

Para usar um prompt:
```bash
codex --prompt-file shared/prompts/review-pr.md
```

Substitua os placeholders `{{CAMPO}}` antes de enviar, ou deixe o Codex perguntar os valores em falta.

---

## Convenções do repositório

- `shared/` → fonte da verdade, agnóstica de ferramenta
- `codex/` → específico do Codex
- Nunca duplique conteúdo — adapte ou referencie
- Use `kebab-case` para nomes de arquivos e perfis
- Veja o glossário completo em `shared/docs/conventions.md`

---

## Restrições de segurança

- **Nunca execute comandos destrutivos sem confirmação explícita** (rm -rf, DROP TABLE, force push)
- **Nunca leia ou transmita arquivos `.local.*`** — eles contêm segredos
- **Nunca commite tokens, senhas ou credenciais**
- Ao trabalhar com scripts em `scripts/`, inspecione o conteúdo antes de executar
- Leia `shared/docs/security.md` para a política completa

---

## Política de mudanças pequenas e rastreáveis

1. **Prefira mudanças mínimas** — faça exatamente o que foi solicitado.
2. **Uma mudança por commit** — não agrupe mudanças não relacionadas.
3. **Mensagens de commit descritivas** — o commit deve ser compreensível sem ler o diff.
4. **Proponha antes de executar** mudanças que afetam múltiplos arquivos ou áreas críticas.
5. **Não refatore** código que não foi solicitado.
6. **Não adicione features extras** além do escopo pedido.

---

## Arquivos que requerem cuidado especial

| Arquivo                     | Por quê                                      |
|-----------------------------|----------------------------------------------|
| `codex/config.toml`         | Afeta todos os projetos que usam esta config |
| `shared/docs/security.md`   | Política de segurança do time                |
| `scripts/install.*`         | Pode alterar ambientes de desenvolvimento    |
| `scripts/sync.*`            | Pode sobrescrever configurações locais       |

Para estes arquivos, sempre descreva a mudança proposta antes de executá-la.

---

## Referências

- Convenções: `shared/docs/conventions.md`
- Onboarding: `shared/docs/onboarding.md`
- Segurança: `shared/docs/security.md`
