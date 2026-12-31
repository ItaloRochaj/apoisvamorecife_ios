# Plano de entrega, pendências e critérios

## Estados usados

- **Concluído localmente:** há implementação/prova no ambiente informado.
- **Parcial:** existe entrega, mas faltam cenários/escopo solicitado.
- **Pendente:** falta evidência ou ação.
- **Adiado:** decisão explícita do responsável de executar depois.
- **Futuro:** oportunidade fora da entrega implementada.

Uma tarefa só muda de estado com resultado e evidência. Prioridade P0 significa bloqueio/risco relevante antes de distribuição; não significa que o app falha em toda execução.

## Plano original de preparação em dez itens

| Item | Tema | Estado real |
| --- | --- | --- |
| 1 | Isolar favoritos/avaliações entre contas | Concluído localmente, com testes/UI e persistência por UID. |
| 2 | Apple, confirmação de e-mail e exclusão | Código e testes locais concluídos; configuração/fluxos reais ainda pendentes. |
| 3 | Navegação pública e exigência de cadastro | Avaliado; responsável manteve login obrigatório. Aderência à revisão ainda pendente. |
| 4 | Conteúdo, fontes e direitos | Inventário pronto; licenças/autorizações não encerradas. Remoção visual de rótulos não resolveu direitos. |
| 5 | Política de privacidade e suporte | Site e cópia local entregues; operação contínua e revisão de conformidade permanecem responsabilidades. |
| 6 | Revisão de metadados/privacidade e preparação correlata | Os detalhes originais desta numeração não foram preservados integralmente. Não inventar conclusão: tarefas correspondentes estão nos registros PRIV-01 e de distribuição. |
| 7 | Escopo de sincronização e regras | Código, fila, regras e testes locais prontos; implantação e liberação desativadas. |
| 8 | Testar contas, reinstalação, internet e rotas | Rodada emulada/UI documentada; contas reais, e-mail e iPhone completo ainda pendentes. |
| 9 | Archive, validação e TestFlight | Archive técnico sem assinatura; etapas Apple externas adiadas. |
| 10 | Screenshots, descrição, idade e revisão | Materiais locais preparados; registro externo e conta real adiados, revisão editorial final ainda necessária. |

O item 6 não foi reescrito como se houvesse uma ata original completa. O backlog abaixo cobre as necessidades atuais independentemente da numeração histórica.

## Backlog operacional

| ID | Prioridade / estado | Próxima ação | Critério de aceitação e evidência |
| --- | --- | --- | --- |
| PUB-01 | P0 / adiado | Configurar programa Apple, equipe, entitlement e assinatura | Archive assinado, profile/capability corretos e validação de distribuição comprovada. |
| PUB-02 | P0 / adiado | Preparar conta real exclusiva e telefone | E-mail autorizado confirmado; login no build real; credenciais nos campos privados de revisão, fora de Git. |
| PUB-03 | P0 / adiado | Cadastrar app/metadados e distribuir beta | Build processado, App Privacy/idade preenchidos, TestFlight configurado e distribuição comprovada. |
| CON-01 | P0 / pendente | Comprovar direitos ou substituir com autorização | 73 referências sem comprovação/autorização pendente resolvidas, condições das demais revistas, PDF/vídeo/logo documentados. |
| PRIV-01 | P0 / pendente | Reconciliar fornecedores/escopos e questionário | Declaração coerente com SDKs, política, comportamento e conteúdo; não marcar ausência de coleta indevidamente. |
| QA-01 | P0 / pendente | Testar Google/Apple e links de e-mail reais | Login/cancelamento, relay quando aplicável, confirmação, reset, senha anterior rejeitada e exclusão/revogação registrados. |
| QA-02 | P1 / pendente | Executar matriz em iPhone descartável | Modo avião real, reinício, retorno, reinstalação, mapas instalados/ausentes, localização negada e entradas conferidas. |
| CON-02 | P1 / parcial | Completar fotografia/editorial | Quatro imagens reais específicas onde prometido, sem texto promocional, licenciadas; links/horários/preços revistos. |
| SYNC-01 | P1 / não liberado | Implantar Firestore/regras/TTL com decisão de custo | Regras/índices implantados e testados, retenção definida, duas contas/aparelhos, falhas/reinstalação/exclusão validadas antes de ativar. |
| UX-01 | P1 / pendente | Auditoria de acessibilidade/compatibilidade | VoiceOver, texto ampliado, contraste, modo escuro e tamanhos alvo com testes registrados; sem selo de acessibilidade não comprovado. |
| PROD-01 | P1 / decisão mantida | Reavaliar exigência de conta antes de revisão | Avaliação fundamentada e eventual ajuste autorizado; não usar bypass escondido nem prometer aprovação. |
| OP-01 | P1 / pendente | Organizar manutenção e atendimento | Responsável e rotina de triagem/correções/dependências/retenção; verificar operação real do e-mail. |
| CI-01 | P2 / futuro | Planejar integração automatizada | Runner e custo autorizados, ambiente Firebase/segredos separados, execução real comprovada. |
| MON-01 | Futuro | Definir receita e escopo comercial | Decisão de produto, regras de loja/dados e implementação antes de anúncio. |

## Portões de entrega sugeridos

1. **Fonte e documentação:** branch develop, revisão, catálogo/recursos consistentes, segredos fora do histórico e documentos atualizados.
2. **Qualidade local:** build e testes afetados aprovados, migrações/isolamento preservados, limitações registradas.
3. **Serviços e conteúdo:** provedores reais, direitos, política e dados externos validados. Nuvem só participa se for efetivamente liberada.
4. **Beta:** assinatura, conta real, metadados, classificação, processamento e revisão beta quando exigida.
5. **Publicação:** pendências P0 encerradas, instruções/contato de revisão funcionais, comportamento fiel às promessas e aprovação obtida.
6. **Operação:** atendimento, incidentes, atualização de conteúdo/dependências e retenção mantidos.

## Não transformar em promessa

Não há data comprometida de publicação, SLA medido, pipeline de CI ativo, política de backup testada em produção, receita implantada ou autorização de faturamento. Esses itens precisam de decisão e execução, não de uma frase no README.
