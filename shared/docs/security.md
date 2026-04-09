# Política de Segurança

Este documento define as práticas de segurança obrigatórias para contribuição e uso deste repositório.

---

## Nunca versionar segredos

**Regra absoluta:** nenhum arquivo commitado deve conter:

- Tokens de API (OpenAI, Anthropic, GitHub, etc.)
- Senhas ou hashes de senhas
- Chaves privadas (SSH, PGP, TLS)
- Credenciais de banco de dados
- Cookies ou tokens de sessão
- Dados pessoais identificáveis (PII)

Se um segredo for commitado acidentalmente:
1. **Revogue o segredo imediatamente** — não basta remover do código.
2. Use `git filter-branch` ou BFG Repo Cleaner para remover do histórico.
3. Force-push na branch (coordene com o time).
4. Comunique o incidente ao responsável de segurança.

---

## Use arquivos `.example`

Para qualquer configuração que precise de valores locais ou sensíveis:

1. Crie um arquivo `*.example` com placeholders (`YOUR_API_KEY`, `CHANGE_ME`).
2. Adicione o arquivo real (sem `.example`) ao `.gitignore`.
3. Documente como obtê-los em `shared/docs/onboarding.md`.

**Exemplo:**

```
claude/settings.local.json       ← gitignored (real, com valores)
claude/settings.local.example.json ← versionado (sem valores reais)
```

---

## Separar config compartilhada de override local

A configuração versionada define **padrões seguros para todos**.
Os overrides locais definem **ajustes pessoais ou de ambiente**.

| Arquivo                       | Versionado? | Contém segredos? |
|-------------------------------|-------------|------------------|
| `claude/settings.json`        | Sim         | Nunca            |
| `claude/settings.local.json`  | Não         | Pode             |
| `codex/config.toml`           | Sim         | Nunca            |
| `codex/config.local.toml`     | Não         | Pode             |

---

## Revisão de prompts e hooks antes do merge

Prompts e hooks são código executável — podem causar danos se maliciosos ou mal escritos.

Antes de mergear qualquer PR que modifique:
- `shared/prompts/`
- `shared/agents/` (incluindo `platforms.json`)
- `claude/skills/`, `claude/hooks/`
- `cursor/skills/`, `cursor/hooks/`, `cursor/rules/`
- `codex/hooks.json`
- Scripts em `scripts/`

Verifique:
- [ ] O prompt não instrui ações destrutivas sem confirmação explícita
- [ ] O prompt não extrai ou transmite dados sensíveis do ambiente
- [ ] Scripts não fazem operações irreversíveis sem aviso ao usuário
- [ ] Hooks não executam comandos arbitrários baseados em input externo
- [ ] Pelo menos uma segunda pessoa revisou o conteúdo

---

## Princípio do menor privilégio

- Configurações compartilhadas devem assumir o mínimo de permissões necessárias.
- Scripts de instalação não devem solicitar permissões de administrador sem necessidade explícita.
- Agentes não devem ter acesso a recursos além do escopo da tarefa.

---

## Reporte de vulnerabilidades

Se identificar uma vulnerabilidade de segurança neste repositório (ex: segredo exposto, script malicioso, prompt com risco):

1. **Não abra uma issue pública.**
2. Contate diretamente o responsável pelo repositório.
3. Aguarde confirmação antes de divulgar.
