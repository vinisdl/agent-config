# Command: /review-pr

Use o prompt canônico de revisão de PR localizado em `shared/prompts/review-pr.md`, enriquecido com o contexto do repositório atual.

---

## Como usar

```
/review-pr
```

Quando invocado, este comando:

1. Obtém o diff do PR atual ou da branch corrente via `git diff`.
2. Preenche os placeholders do prompt com base no contexto disponível.
3. Executa a revisão seguindo o papel do agente `shared/agents/reviewer.md`.

---

## Instruções para o Claude

Ao executar este comando:

1. Execute `git log --oneline -10` para entender os commits recentes.
2. Execute `git diff main...HEAD` (ou o branch base do PR) para obter o diff.
3. Identifique o contexto: repositório, autor do branch, branch de destino.
4. Preencha o prompt de `shared/prompts/review-pr.md` com as informações coletadas.
5. Realize a revisão classificando cada problema por severidade: Blocker, Major, Minor, Nit.
6. Encerre com um veredicto claro: **Approve**, **Request Changes** ou **Needs Discussion**.

## Foco padrão da revisão

- Correção funcional
- Segurança (OWASP Top 10)
- Tratamento de erros
- Cobertura de testes
- Legibilidade e manutenibilidade

## Referências

- Prompt base: `shared/prompts/review-pr.md`
- Papel do agente: `shared/agents/reviewer.md`
