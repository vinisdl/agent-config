# Command: /investigate-bug

Inicia uma investigação sistemática de bug usando o prompt canônico em `shared/prompts/bug-investigation.md`.

---

## Como usar

```
/investigate-bug <descrição do problema>
```

Exemplo:
```
/investigate-bug Usuários recebem erro 500 ao fazer login com SSO após o deploy de hoje
```

---

## Instruções para o Claude

Ao executar este comando:

1. Leia a descrição do problema fornecida pelo usuário.
2. Colete contexto adicional se necessário:
   - Quando começou? Após algum deploy ou mudança específica?
   - Quais usuários são afetados? Todos ou subconjunto?
   - Há logs ou stack traces disponíveis?
   - O problema é reproduzível localmente?
3. Se houver acesso ao repositório, execute:
   - `git log --oneline -20` para identificar commits recentes
   - Busque por arquivos relacionados ao problema descrito
4. Preencha o prompt de `shared/prompts/bug-investigation.md` com as informações coletadas.
5. Conduza a investigação em etapas: hipóteses → evidências → causa raiz → correção.
6. Proponha fix imediato (mitigação) e fix definitivo separadamente.
7. Sugira medidas de prevenção ao final.

## Severidade padrão

Classifique a severidade ao iniciar:
- **Crítico**: perda de dados, sistema indisponível, risco de segurança
- **Alto**: funcionalidade principal quebrada para muitos usuários
- **Médio**: funcionalidade degradada, workaround disponível
- **Baixo**: impacto mínimo ou edge case raro

## Referências

- Prompt base: `shared/prompts/bug-investigation.md`
- Papel do agente: `shared/agents/qa-engineer.md`
