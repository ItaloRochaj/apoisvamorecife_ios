# Padrão de commits e revisão

## Formato adotado

```text
tipo(escopo): resumo imperativo

Contexto: motivo e problema concreto.
Alteração: responsabilidade e efeito da mudança.
Validação: comandos/cenários realmente executados e resultado.
Pendências: limitações, dependências externas ou testes não realizados.

Refs: identificadores do registro de requisitos, quando existentes
```

Usar Conventional Commits, assunto preferencialmente até 72 caracteres, sem ponto final e com escopo objetivo. Escrever o corpo em português claro. Não inserir senha, token, dados de usuário ou chaves. O corpo deve explicar o porquê e a validação, não narrar cada linha do diff.

| Tipo | Quando usar |
| --- | --- |
| feat | Capacidade funcional adicionada à base comparada. |
| fix | Defeito corrigido com alteração efetiva demonstrável. |
| refactor | Organização interna sem mudança funcional pretendida. |
| perf | Melhoria de desempenho sustentada por evidência. |
| test | Teste ou evidência de validação, com escopo e limites. |
| docs | Documentação e materiais de consulta. |
| build | Dependências, projeto, configuração ou empacotamento. |
| ci | Pipeline realmente configurado, sem simular CI inexistente. |
| chore | Manutenção do repositório sem enquadramento mais específico. |

Mudança incompatível pode usar ! e rodapé BREAKING CHANGE com impacto/migração. Isso não deve ser usado apenas porque um histórico foi importado. Referências Rxx são requisitos documentados, não números de issues inventados.

## Critérios de qualidade

- Um assunto principal por commit, sem misturar ajuste visual, migração e documentação não relacionada.
- Não criar commits vazios para representar trabalho antigo não recuperável.
- Não marcar teste como aprovado quando só houve compilação ou emulação.
- Não retrodatação: autoria/data de commit são da operação real de versionamento.
- Novas mudanças devem manter a base utilizável e ter validação proporcional; documentar exceções.
- Rever git diff --cached e git diff --cached --check antes de gravar.
- Reescrita de branch já publicada exige coordenação e proteção do histórico existente.

## Caso especial desta reconstrução

O único ponto anterior era o snapshot publicado a70feb5. A branch history/commits-organizados distribui seus 430 arquivos em 29 importações lógicas. Cada corpo registra o snapshot-base, os requisitos e a limitação histórica. Os commits intermediários não representam versões antigas recuperadas e não são anunciados como builds independentes; a configuração completa do projeto só aparece depois das camadas.

A árvore após as 29 importações foi comparada pelo Git e é idêntica à original. Documentação adicional deste padrão e resultados novos de testes são commits posteriores. Develop permanece preservada até uma decisão explícita sobre substituir a referência publicada.

Consulte o [mapa dos commits](../historico/MAPA_DOS_COMMITS.md). Para mudanças futuras, não recriar o projeto inteiro: editar, testar, revisar e commitar a alteração real no momento em que for feita.
