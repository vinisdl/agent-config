# Prompt: Write Spec

Escreva uma especificação técnica clara e acionável para a feature ou mudança descrita abaixo.

---

## Contexto

**Projeto:** {{PROJECT_NAME}}
**Feature:** {{FEATURE_NAME}}
**Solicitado por:** {{REQUESTER}}
**Prazo estimado:** {{DEADLINE}}

**Descrição da necessidade:**
{{FEATURE_DESCRIPTION}}

**Contexto do sistema:**
{{SYSTEM_CONTEXT}}

---

## Instruções

Produza uma especificação com as seguintes seções:

### 1. Problema
Descreva o problema ou necessidade que esta feature resolve. Seja objetivo.

### 2. Solução proposta
Descreva o que será construído em alto nível. Inclua fluxos principais.

### 3. Critérios de aceite
Liste os critérios no formato:
- [ ] Dado [contexto], quando [ação], então [resultado esperado]

### 4. Fora do escopo
Liste explicitamente o que **não** será feito nesta iteração.

### 5. Impacto técnico
- Serviços afetados
- Mudanças de schema ou API
- Dependências externas
- Riscos identificados

### 6. Plano de rollout
- Precisa de feature flag?
- Estratégia de migração (se aplicável)
- Ordem de deploy

### 7. Métricas de sucesso
Como saberemos que a feature está funcionando corretamente em produção?

---

**Restrições adicionais:**
{{CONSTRAINTS}}
