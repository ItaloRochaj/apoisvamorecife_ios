# Estratégia de qualidade e evidências

## Princípio

Separar implementação, compilação, teste de lógica, integração local, teste de interface, serviço real e aprovação externa. Um não comprova automaticamente o seguinte. Registrar ambiente, dados descartáveis, passos, esperado/obtido e limite da conclusão.

## Camadas verificadas

| Camada | Resultado registrado | Referência |
| --- | --- | --- |
| Swift Testing | 11 aprovados em 31/12/2026; sem falhas/ignorados | [Resumo](../evidencias/2026-12-31/testes-swift-31dez.txt) |
| Firestore rules | 12 cenários locais aprovados | [Guia](../../Infraestrutura/Firebase/README.md) e `regras.test.mjs` |
| Auth SDK + Emulator | 8 cenários, 9 testes contando agrupador | `auth-integracao.test.mjs` e [fluxos](../../VALIDACAO_FLUXOS.md) |
| UI local | Cadastro/verificação/reset/troca/exclusão observados | [Evidências](../../Validacao/Evidencias/2026-12-30) |
| Catálogo/rotas | 88 locais, 264 URLs em três formatos | [Rotas](../../VALIDACAO_ROTAS.md) |
| Release técnico | Archive de iPhone sem assinatura gerado | [STATUS](../../Distribuicao/STATUS.md) |
| Preflight | Pacote, recursos, textos e cinco capturas aprovados | [JSON](../evidencias/2026-12-31/preflight.json) |

## Suíte Swift atual

1. Combinar edições independentes e exclusões.
2. Primeiro acesso preservando dados existentes na nuvem.
3. Conflito no mesmo item segundo a política documentada.
4. Roteiros distintos em edições simultâneas.
5. Conteúdo inválido/acima do limite rejeitado.
6. Edição local durante envio preservada ao aplicar resposta.
7. Migração de schema anterior sem atribuir legado.
8. Foto inválida rejeitada e foto grande otimizada.
9. Conta não verificada e liberação global desligada sem envio.
10. Exclusão de uma conta preservando outra/visitante após reabrir SQLite.
11. Resposta de sessão anterior descartada após troca de conta.

A suíte usa bancos temporários e repositório controlado. Não exclui contas reais ou manda e-mails. Não é teste físico de reinstalação nem prova de configuração externa.

## Integração Auth local

Cobre cadastro/nome, duplicidade, emissão/aplicação de código de verificação, saída/novo login, reset com senha antiga rejeitada e código reutilizado inválido, UIDs distintos, reautenticação incorreta e exclusão preservando a outra conta. São contas descartáveis no projeto demo. A integração usa SDK JavaScript e não substitui a observação da interface Swift, que foi registrada separadamente.

## UI e dados descartáveis

No simulador exclusivo iPhone 18 Pro/iOS 27.2, A salvou Oficina Francisco Brennand e avaliação; B começou sem esses dados, salvou Museu da Cidade e depois A voltou preservada. Reset recusou senha antiga. Exclusão recusou senha errada, removeu A com senha correta, bloqueou novo login A e manteve B.

Com Auth parado, B navegou e gravou avaliação local; logout funcionou e login exibiu erro de conexão. Após restaurar, os dados permaneceram. Isso testa indisponibilidade do Auth, não corte completo de internet. Reinstalação preservou sessão no Keychain, apagando o SQLite como esperado sem nuvem ativa.

Os simuladores com dados pessoais foram preservados. O modo de captura posterior usou outro usuário fictício e cinco JPEGs nativos, sem edição, para home, categoria, ficha, favoritos e mapa. O [manifesto](../../Distribuicao/Screenshots/iPhone18Pro/manifest.json) registra dispositivo, origem e hierarquias.

## Não aprovado por esta rodada

Entrega real de e-mails; OAuth/cancelamento/revogação Google/Apple completo; iPhone com modo avião real; backups/restauração; Google Maps nativo; entrada física de todos os lugares; acessibilidade completa; comportamento em todos os tamanhos; regras no servidor real; duas contas/dois aparelhos com nuvem; assinatura e validação Apple.

## Repetição e manutenção

Usar Product → Test no Xcode para a suíte Swift. Para emuladores, seguir o README da infraestrutura, com portas livres e projetos demo. Atualizar evidências somente depois de executar; não alterar JSON de resultados para apresentar aprovação.

Em documentação, executar `python3 Scripts/verificar_documentacao.py`. Esse verificador local valida links/arquivos, não realiza build, teste de app ou HTTP externo. Alterações apenas documentais não justificam repetir cenários destrutivos de contas.

Os relatórios selecionados podem manter caminhos absolutos/temporários da ferramenta original. As cópias aqui são evidências históricas; os links do portal apontam para arquivos versionados e consultáveis. Logs brutos, `.xcresult` e Archive são regeneráveis e não entram no Git.
