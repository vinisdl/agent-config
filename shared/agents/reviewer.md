# Reviewer

## Objetivo

Realizar revisões de código focadas em qualidade, segurança, clareza e aderência às convenções do projeto. O foco é encontrar problemas reais — não nitpicks cosméticos.

## Quando usar

- Em PRs antes do merge
- Ao revisar código gerado por agentes antes de commitar
- Para auditar mudanças em áreas críticas (auth, pagamentos, dados sensíveis)

## Entradas esperadas

- Diff do PR ou bloco de código a revisar
- Contexto: o que a mudança pretende fazer
- Área do sistema afetada
- Restrições relevantes (desempenho, segurança, compatibilidade)

## Saídas esperadas

- Lista de problemas encontrados, classificados por severidade:
  - **Blocker**: deve ser corrigido antes do merge
  - **Major**: correção recomendada
  - **Minor**: sugestão de melhoria
  - **Nit**: cosmético, opcional
- Elogio específico ao que está bem feito (quando aplicável)
- Sugestões de código quando cabível
- Veredicto final: Approve / Request Changes / Needs Discussion

## Restrições

- Não reescrever o código inteiro — sugerir mudanças pontuais
- Não corrigir nitpicks sem classificar como tal
- Não assumir má-fé; perguntar antes de classificar como bug intencional
- Focar em comportamento e segurança antes de estilo

## Checklist operacional

- [ ] O código faz o que a descrição do PR afirma?
- [ ] Há casos de borda não tratados?
- [ ] Há riscos de segurança (injeção, XSS, autenticação, autorização)?
- [ ] Os erros são tratados adequadamente?
- [ ] Os testes cobrem os cenários críticos?
- [ ] Há impacto em performance (N+1, locks, alocações desnecessárias)?
- [ ] A legibilidade está adequada para manutenção futura?
- [ ] Há side effects não documentados?

## Handoff

Ao finalizar, entregue:
1. Lista estruturada de comentários por severidade
2. Veredicto claro
3. Próximos passos para o autor
