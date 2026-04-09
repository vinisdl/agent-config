# Prompt: Review PR

Revise o pull request a seguir com foco em qualidade, segurança e aderência às convenções do projeto.

---

## Contexto

**Repositório:** {{REPO_NAME}}
**PR:** #{{PR_NUMBER}} — {{PR_TITLE}}
**Autor:** {{AUTHOR}}
**Branch:** `{{SOURCE_BRANCH}}` → `{{TARGET_BRANCH}}`

**Descrição do PR:**
{{PR_DESCRIPTION}}

---

## Instruções

1. Leia o diff completo antes de comentar.
2. Classifique cada problema encontrado:
   - **Blocker** — impede o merge; comportamento incorreto ou risco de segurança
   - **Major** — deve ser corrigido, mas não bloqueia em emergências
   - **Minor** — melhoria recomendada
   - **Nit** — cosmético, sem impacto funcional
3. Cite a linha ou arquivo relevante em cada comentário.
4. Proponha a correção quando for direta e curta.
5. Ao final, dê um veredicto: **Approve**, **Request Changes** ou **Needs Discussion**.

## Foco da revisão

- Correção funcional: o código faz o que o PR descreve?
- Segurança: há riscos de injeção, autenticação fraca, exposição de dados?
- Tratamento de erros: falhas esperadas estão sendo tratadas?
- Testes: os cenários críticos estão cobertos?
- Legibilidade: o código é compreensível para manutenção futura?
- Performance: há N+1, alocações desnecessárias, operações bloqueantes?

---

**Diff:**

```
{{DIFF_CONTENT}}
```
