# Prompt: Release Notes

Gere release notes claras, organizadas e adequadas ao público-alvo com base nas informações da release abaixo.

---

## Contexto

**Produto:** {{PRODUCT_NAME}}
**Versão:** {{VERSION}}
**Data de release:** {{RELEASE_DATE}}
**Público-alvo das notes:** {{AUDIENCE}} (ex: usuários finais, desenvolvedores, equipe interna)

**Commits / PRs incluídos:**
```
{{COMMITS_OR_PRS}}
```

**Breaking changes (se houver):**
{{BREAKING_CHANGES}}

---

## Instruções

Gere as release notes organizadas nas seguintes seções (omita seções vazias):

### Destaques
Descreva em 2–3 frases o que há de mais relevante nesta release. Tom positivo e focado em valor.

### Novas funcionalidades
Liste as features adicionadas. Para cada uma:
- **Nome da feature**: descrição em uma frase do que faz e qual problema resolve.

### Melhorias
Liste melhorias em funcionalidades existentes. Mesmo formato.

### Correções de bugs
Liste bugs corrigidos. Para cada um:
- **Descrição do problema corrigido**: o que estava errado e como foi resolvido (brevemente).

### Breaking Changes
> ⚠️ Esta seção é obrigatória se houver breaking changes.

Descreva cada breaking change com:
- O que mudou
- Como migrar / adaptar

### Descontinuações
Liste funcionalidades que serão removidas em versões futuras, com prazo estimado.

### Segurança
Liste correções de vulnerabilidades (sem expor detalhes que facilitem exploração).

---

**Tom e estilo:**
- Para usuários finais: linguagem acessível, sem jargão técnico
- Para desenvolvedores: pode incluir detalhes de API, exemplos de código
- Para equipe interna: completo e técnico
