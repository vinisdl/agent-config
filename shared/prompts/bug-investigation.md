# Prompt: Bug Investigation

Investigue o bug relatado abaixo de forma sistemática. O objetivo é identificar a causa raiz, não apenas o sintoma.

---

## Contexto

**Sistema:** {{SYSTEM_NAME}}
**Ambiente:** {{ENVIRONMENT}} (ex: produção, staging, local)
**Severidade:** {{SEVERITY}} (ex: crítico, alto, médio, baixo)
**Reportado por:** {{REPORTER}}
**Data/hora da ocorrência:** {{TIMESTAMP}}

**Descrição do problema:**
{{BUG_DESCRIPTION}}

**Comportamento esperado:**
{{EXPECTED_BEHAVIOR}}

**Comportamento atual:**
{{ACTUAL_BEHAVIOR}}

**Passos para reproduzir:**
{{REPRODUCTION_STEPS}}

**Logs / stack trace disponíveis:**
```
{{LOGS}}
```

---

## Instruções

Conduza a investigação seguindo estas etapas:

### 1. Hipóteses iniciais
Liste as 3–5 causas mais prováveis com base no contexto fornecido.

### 2. Evidências a coletar
Para cada hipótese, indique quais dados, logs ou testes confirmariam ou refutariam.

### 3. Análise
Com base nas evidências disponíveis, analise cada hipótese e descarte as improváveis.

### 4. Causa raiz
Identifique a causa raiz mais provável. Se houver incerteza, documente explicitamente.

### 5. Impacto
- Quantos usuários/sistemas afetados?
- Há perda de dados?
- Há risco de segurança?

### 6. Correção proposta
- Fix imediato (mitigação)
- Fix definitivo (correção estrutural)
- Risco da correção

### 7. Prevenção
Como evitar que este bug ocorra novamente? (testes, alertas, validações)

---

**Contexto adicional:**
{{ADDITIONAL_CONTEXT}}
