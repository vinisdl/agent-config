# Command: /write-spec

Gera uma especificação técnica completa para uma feature ou mudança usando o prompt canônico em `shared/prompts/write-spec.md`.

---

## Como usar

```
/write-spec <descrição da feature ou necessidade>
```

Exemplo:
```
/write-spec Adicionar autenticação via OAuth2 com Google
```

---

## Instruções para o Claude

Ao executar este comando:

1. Leia o input fornecido pelo usuário como descrição da necessidade.
2. Faça perguntas de esclarecimento se o contexto for insuficiente:
   - Qual é o escopo exato?
   - Quem são os usuários afetados?
   - Há restrições de prazo ou tecnologia?
   - Existem decisões de arquitetura prévias relevantes?
3. Preencha o prompt de `shared/prompts/write-spec.md` com as informações coletadas.
4. Produza a especificação no formato definido pelo prompt.
5. Ao final, pergunte se o usuário quer salvar o resultado como arquivo (ex: `docs/specs/<nome>.md`).

## Output esperado

Uma especificação com as seguintes seções:
- Problema
- Solução proposta
- Critérios de aceite (no formato dado/quando/então)
- Fora do escopo
- Impacto técnico
- Plano de rollout
- Métricas de sucesso

## Referências

- Prompt base: `shared/prompts/write-spec.md`
- Template de PRD: `shared/templates/prd.md`
