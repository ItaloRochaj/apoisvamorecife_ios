# Estado da validação funcional — ApoisVamo Recife

Conferência em 30/12/2026. O passo de testes completos antes da publicação ainda não está concluído. Implementação, compilação, prévia visual e teste de lógica não equivalem a um fluxo completo com contas reais e serviços externos.

| Fluxo | Evidência existente | O que falta para aprovar o fluxo completo |
| --- | --- | --- |
| Cadastro | Duas contas por e-mail criadas pela interface no Auth Emulator; formulário vazio validado; duplicidade rejeitada na integração automatizada | Provedores Google/Apple reais, política de senha do projeto real e persistência no aparelho físico |
| Confirmação de e-mail | UI bloqueou B não verificado, intervalo de reenvio observado; códigos locais A/B aplicados e acesso liberado após recarga | Entrega em caixa postal real, abertura externa e retorno no iPhone, expiração e falha de rede real |
| Recuperação | Interface enviou solicitação ao emulador; nova senha aceita, antiga recusada e dados pessoais preservados; reutilização de código rejeitada na automação | Entrega real, página externa em iPhone, endereço sem conta e link expirado |
| Troca de conta | UI A → B: A com favorito/avaliação, B vazio; B salva favorito próprio; retorno A conserva dados. Teste Swift cobre resposta antiga durante troca | Google/Apple, foto/exportação/roteiros entre contas e dois aparelhos com nuvem habilitada |
| Exclusão | UI recusou senha errada; senha correta excluiu A, login A foi recusado e B manteve favorito. Export Auth confirmou A ausente/B existente. Regras da barreira testadas no emulador | Exclusão real Google/Apple e revogação, falhas intermediárias com nuvem implantada, limpeza em dois aparelhos |
| Reinstalação | App removido/reinstalado em CA91: abertura/onboarding reapareceram, sessão B permaneceu no Keychain e perfil passou a 0 favoritos/0 avaliações após remoção do SQLite | iPhone físico, backup/restauração e recuperação da nuvem quando liberada |
| Falta de internet | Com Auth local parado, B navegou, salvou nota 4/5 e manteve dados após segundo plano/retorno. Fila/concorrência testadas em Swift | Modo avião real, encerramento completo, imagens indisponíveis e reenvio em nuvem após implantação; erros de recuperação/cadastro sem rede real e reabertura completa |
| Rotas | Em 30/12, construção de 264 URLs do catálogo atual de 88 lugares aprovada; em 27/12, abertura visual por amostragem no simulador | Google Maps instalado, iPhone físico, origem/localização indisponível, destinos aproximados e conferência da entrada de cada estabelecimento |

## Execução local concluída — 30/12/2026

iPhone 18 Pro, iOS 27.2. Ambiente exclusivo `ApoisVamo QA LOCAL Descartavel` (`CA91C51C-3D5A-43C6-B57F-0FD4F0C8F091`), com **QA LOCAL** visível. Auth Emulator em `127.0.0.1:9099`, projeto fictício `demo-apoisvamo-qa`; não envia e-mails e não usa contas do Firebase de produção. Configuração disponível somente em Debug no simulador, por variável temporária de execução.

- Abertura → onboarding → login observados na interface. Login vazio apresenta validação; recuperação não permite envio vazio.
- Cadastro `qa.a@example.invalid` realizado pela interface; acesso bloqueado na tela de confirmação e reenvio com intervalo de 60 segundos. Confirmação aplicada ao código local do emulador.
- Evidência do cadastro: `ActionArtifacts/767490BD-5C04-45F6-BC8E-954B2ADED9BA/DeviceInteractionSynthesize/ApoisVamo QA Local Descartavel-21_32_28_399` (screenshot/hierarquia em diretório temporário de ferramentas).
- Conta A: confirmação liberou a home; Oficina Francisco Brennand salvo e avaliado com 5 estrelas. Perfil mostrou 1 favorito e 1 avaliação (captura `21_34_42_956`).
- Conta B: cadastro chegou à confirmação. Tentar avançar sem validar exibiu “O e-mail ainda não está confirmado” e manteve o bloqueio (captura `21_36_02_424`); código então aplicado localmente.
- Isolamento A → B conferido: Oficina Francisco Brennand aparece como “Salvar” e “Sem nota” para B (`21_36_43_049`); perfil B mostra 0 favoritos e 0 avaliações (`21_36_51_108`), enquanto A tinha 1/1.
- B salvou Museu da Cidade do Recife como favorito distinto (1 favorito/0 avaliações).
- Recuperação A enviada pela interface; tela “Confira seu e-mail” exibida (`21_38_20_270`). Código consumido no emulador para definir a nova senha.
- Recuperação conferida pela interface: senha antiga recusada (`21_39_30_282`), nova aceita e favorito + nota 5/5 da Oficina preservados (`21_39_52_944`). Privacidade e suporte locais também abriram com responsável/e-mail esperados.
- Build for Testing aprovado às 21:40, sem erros.
- Exclusão A com senha incorreta: reautenticação recusada, alerta “Não foi possível excluir a conta / E-mail ou senha incorretos” (`21_41_15_699`).
- Exclusão A com senha correta voltou ao login (`21_42_08_018`). Exportação administrativa do emulador após a operação comprovou A ausente e B ainda existente. Exportação fica somente em `/private/tmp/apoisvamo-qa-auth-snapshot`; contém dados de teste e não deve ser publicada.
- Login A após exclusão recusado (`21_42_42_142`); B entrou mantendo Museu da Cidade do Recife salvo e Oficina sem nota (`21_43_16_118`). Evidências duráveis: [recuperação](Validacao/Evidencias/2026-12-30/recuperacao-dados-preservados.png), [senha incorreta na exclusão](Validacao/Evidencias/2026-12-30/exclusao-senha-incorreta.png), [conta excluída](Validacao/Evidencias/2026-12-30/conta-excluida-login-recusado.png), [B preservada](Validacao/Evidencias/2026-12-30/conta-b-preservada.png); hierarquias .txt correspondentes na mesma pasta.
- Auth Emulator desligado: B abriu Favoritos e salvou avaliação 4/5 no Museu da Cidade do Recife; alternar para segundo plano e retornar manteve favorito+nota e navegação responsiva (`21_44_34_749`). Internet de imagens/web continuava disponível; isso testa serviço Auth indisponível, não modo avião completo.
- Auth parado: saída local funcionou e tentativa de login B apresentou erro de conexão imediatamente (`21_45_49_926`), sem travamento. Backend restaurado com importação do snapshot B; A continua ausente.
- Após restaurar Auth, B entrou e manteve Museu favorito + 4/5 (`21_46_31_505`). Desinstalação executada somente no UUID descartável CA91 para a próxima conferência; nenhum simulador com dados pessoais foi removido.
- Reinstalação CA91 concluída: PID novo, QA LOCAL, abertura/onboarding reapareceram; sessão B permaneceu no Keychain e passou à home após Começar. Perfil B com 0 favoritos/0 avaliações, Museu “Sem nota” e “Salvar” (`21_48_01_397`). Esperado: app removido perde SQLite; nuvem continua desativada. [Evidência](Validacao/Evidencias/2026-12-30/perfil-apos-reinstalacao.png).
- Rota Apple nesta rodada abriu Mapas; telas iniciais de configuração/permissões do aplicativo externo impediram comprovar o trajeto, que permanece pendente. Google Maps web não foi repetido nesta rodada; a amostra de 27/12 está em VALIDACAO_ROTAS.md.
- Encerramento: logout B confirmado antes de executar os testes Swift; sessão de interação e Auth Emulator encerrados. Destino do Xcode restaurado para iPhone 18 Pro. Variável QA não foi salva no esquema. Snapshot temporário de autenticação removido. Os cenários pendentes na tabela não devem ser considerados aprovados por esta rodada local.

## Evidências automatizadas

- Auth Emulator: `node --test auth-integracao.test.mjs` aprovado com 9 testes (8 cenários mais o agrupador). Cadastro/nome, duplicidade, confirmação local, saída/novo login, recuperação com rejeição da senha antiga e código reutilizado, UIDs distintos, reautenticação inválida e exclusão preservando a outra conta. É integração do SDK JavaScript com o emulador, não prova isolada da interface Swift nem entrega de e-mail real. Contas da automação foram removidas ao concluir.
- Swift Testing: 11 testes aprovados na execução de 30/12 às 21:51 (hora de Recife), sem falhas ou testes ignorados. O novo cenário comprova exclusão idempotente de A, preservação de B/visitante e ausência dos registros pessoais/estado de sincronização de A após reabrir SQLite. Cobrem combinação/conflitos, primeiro acesso, validação de conteúdo, fila SQLite, migração, otimização de foto, bloqueio de envio e troca de sessão. Não fazem cadastro, envio de e-mail ou exclusão de usuários reais.
- Firebase Emulator: 12 testes das regras aprovados; projeto de demonstração `demo-apoisvamo-sync`. Validam autorização/isolamento, limites, revisão, timestamps e barreira de exclusão. Não certificam regras publicadas no projeto real.
- Conferência adicional de rotas em 30/12: 88 lugares × três formatos = 264 URLs HTTPS, com domínios, parâmetros e destinos preenchidos conforme o construtor atual. Isso não garante que o serviço externo encontra a entrada física correta.
- Registro da amostragem de mapas e suas limitações: [VALIDACAO_ROTAS.md](VALIDACAO_ROTAS.md).

## Próximas verificações para concluir o item 8

1. Informar um e-mail descartável/controlado e autorizar criação e envio reais; conferir recebimento, spam, links, troca de senha e exclusão no projeto real. Não compartilhar senha no chat.
2. Testar Google e Apple reais: cadastro/login, cancelamento, troca de conta, reautenticação e exclusão/revogação.
3. No iPhone, testar modo avião, reinício, recuperação da conectividade, mapas instalados/ausentes e localização negada.
4. Após implantar e habilitar a nuvem, repetir com dois aparelhos, fila sem rede, reinstalação/restauração, conflitos e exclusão.

Usar contas e aparelhos/simuladores descartáveis. Não excluir ou reinstalar sobre dados reais do proprietário. Cadastro, confirmação e recuperação dependem dos provedores já habilitados no Firebase e do acesso à caixa postal de teste. Apple depende da configuração Apple Developer/Firebase. A sincronização real continua bloqueada até concluir a implantação descrita em [Infraestrutura/Firebase/README.md](Infraestrutura/Firebase/README.md).

Registrar, para cada cenário, versão/build, aparelho/iOS, passos, resultado esperado/obtido e evidência. Considerar o passo concluído somente após executar os fluxos completos e corrigir as falhas encontradas.


## Preparação local de distribuição — 31/12/2026

Archive técnico Release para iPhone gerado sem assinatura na rodada de 30/12, com manifesto de privacidade e configuração Firebase correspondente. Em 31/12, cinco screenshots nativos foram capturados com conta fictícia local, e a suíte Swift foi repetida: 11 aprovados, zero falhas/ignorados. Isso não substitui os testes reais pendentes acima.

Por decisão do responsável, Apple Developer/certificado, conta real de revisão/telefone e cadastro/envio no App Store Connect ficaram para depois. Nada foi enviado ao TestFlight. Materiais e evidências em [Distribuicao/README.md](Distribuicao/README.md).
