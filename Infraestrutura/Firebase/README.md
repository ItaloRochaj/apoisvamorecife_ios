# Sincronização privada do ApoisVamo Recife

Implementação e testes locais concluídos. **Não publicada no projeto Firebase real.** O arquivo `ExploreRecife/Recursos/Dados/SincronizacaoNuvem.json` permanece com `habilitada: false` até concluir as etapas de implantação e validação abaixo. Nenhum dado pessoal foi enviado à nuvem por esta implementação durante o desenvolvimento.

## Escopo da primeira versão

| Sincronizado mediante ativação no perfil | Continua local/separado |
| --- | --- |
| Nome e cidade do perfil, foto escolhida, favoritos, avaliações e comentários privados, roteiros, visitas e interesses | Catálogo de lugares e suas imagens, aparência, preferência de mapas, visitante e arquivo antigo sem proprietário |

Credenciais, senha e e-mail da conta continuam sob responsabilidade do Firebase Authentication; não são copiados para o documento do Firestore. Cada conta tem exatamente um documento privado `usuarios/{uid}`. A foto é otimizada e limitada a 200.000 bytes, armazenada como bytes nesse documento, sem URL pública e sem Cloud Storage nesta primeira versão. O JSON do conteúdo pessoal é limitado a 600.000 bytes. Consultas por UID não exigem índices compostos.

`payload` é um JSON versionado, validado no aplicativo antes de gravar ou aplicar. As regras impõem tipos, limites, proprietário, revisão e timestamps, mas não analisam os campos internos do JSON. Não usar esse conteúdo para conceder privilégios, calcular pagamentos ou gerar rankings públicos. Uma futura avaliação comunitária requer outro modelo, validação de conteúdo e moderação.

## Uso offline e conflitos

- SQLite é o armazenamento local e a fila persistente de alterações por UID. O cache Firestore é somente em memória.
- A sincronização é opcional por conta e aparelho, inicialmente desligada. Só inicia após liberação global, ativação no perfil e confirmação do e-mail.
- Sincroniza ao entrar/retomar a conta, após uma edição com espera curta, ao restabelecer conexão e pelo botão Sincronizar agora. O monitor de rede não garante execução quando o iOS suspende o aplicativo; nesse caso, a próxima abertura retoma o processo.
- Uma transação lê a versão mais recente e combina as diferenças desde a última base conhecida. Mudanças em itens distintos são preservadas. No mesmo campo, avaliação, foto ou roteiro, vence a alteração local da última transação aceita. A política é por item/campo, sem garantia de edição colaborativa dentro de um roteiro.
- No primeiro acesso, o perfil e os itens já existentes na nuvem prevalecem em conflitos; itens locais ausentes são importados. Visitante e histórico compartilhado de versões antigas nunca são importados automaticamente para uma conta.
- Se houver uma edição local durante a rede, o resultado é reaplicado sobre a nova versão local e outra sincronização é agendada. Troca de conta ou pausa invalida o resultado pendente antes de alterar a interface ou o SQLite.
- Pausar neste aparelho não exclui a cópia da nuvem. Desinstalar o app pode perder alterações que ainda não foram enviadas. Não há listener contínuo nem edição colaborativa em tempo real nesta versão.

## Regras de acesso

`firestore.rules` fecha todos os caminhos por padrão:

- Apenas o usuário autenticado cujo UID coincide com o documento pode consultá-lo.
- Criar/atualizar conteúdo ativo exige e-mail verificado no token e revisão crescente.
- O titular não verificado pode consultar seu próprio documento e iniciar sua exclusão, evitando impedir o exercício desse direito.
- Não há listagem de contas, acesso a outra conta, escrita no catálogo, subcoleções livres, campos adicionais ou promoção de privilégios pelo cliente.
- O cliente não pode remover fisicamente o documento: na exclusão, substitui o conteúdo pessoal por uma barreira mínima temporária. Isso impede que outro aparelho com token antigo recrie os dados.
- Administração privilegiada ocorre fora do app, com acesso ao projeto. Não colocar chave de serviço no app ou neste repositório.

## Exclusão e retenção

Com a liberação global ativa, a exclusão da conta suspende a sincronização, reautentica o titular e substitui seu documento por `status: deleted`, `payload` vazio e avatar vazio, antes de revogar o provedor e excluir o usuário de Authentication. Só então remove os registros locais. O fluxo também cobre contas que pausaram o envio.

A barreira mantém UID no caminho, revisão/versão técnica e datas, com `expiresAt` aproximadamente 48 horas no futuro. A política TTL em `usuarios.expiresAt` deve estar ativa para sua remoção posterior; o processamento não é imediato e pode ocorrer após a expiração. **TTL exige faturamento habilitado no projeto**, conforme as condições atuais do Firestore. Nenhum faturamento foi habilitado durante esta tarefa. Se não quiser usar TTL pago, definir e operar uma rotina administrativa de limpeza antes de liberar a funcionalidade; não simplesmente remover a barreira pelo cliente.

Se a exclusão do usuário de Authentication falhar após a barreira, os dados pessoais da nuvem já terão sido removidos e a conta continuará em exclusão. A pessoa pode repetir a exclusão nas configurações. Não reativar esse documento automaticamente. Exclusões administrativas no console de Authentication não passam por este fluxo: o administrador também precisa remover os dados pessoais no Firestore, mantendo a mesma barreira de segurança; uma automação de servidor para esse caso ainda não está implementada.

## Testar sem tocar em produção

Requisitos: Node compatível com as versões fixadas no package-lock e Java 25 ou superior para a versão atual da ferramenta. O teste usa exclusivamente o projeto `demo-apoisvamo-sync` e recusa execução sem `FIRESTORE_EMULATOR_HOST`.

```sh
cd Infraestrutura/Firebase
npm ci
npm run test:rules
```

Para os fluxos de autenticação locais, com o emulador de autenticação parado antes de iniciar:

```sh
npm run test:auth
```

Essa suíte executa oito cenários com contas descartáveis no projeto `demo-apoisvamo-qa`: cadastro e nome, duplicidade, confirmação, login após saída, troca de senha e rejeição da anterior, troca de identidade, bloqueio de reautenticação incorreta e exclusão de uma conta preservando a outra. Os links são consumidos no emulador; não há entrega em uma caixa postal externa. A contagem do executor também inclui o teste agrupador.

Para verificar a interface contra esse servidor, iniciar o app em um simulador exclusivo com `APV_QA_AUTH_EMULATOR=1` nas variáveis da execução Debug. O app exibe **QA LOCAL**. A configuração usa App ID, API key e projeto de demonstração distintos, com Auth em `127.0.0.1:9099`; uma validação bloqueia operações se esse ambiente apontar para produção. A opção é ignorada em Release e em aparelho físico. Não adicionar a variável ao esquema de produção, não reutilizar um simulador com conta pessoal e não interpretar o teste local como prova de funcionamento dos provedores sociais ou de entrega de e-mails reais.

No Xcode, use Product → Test no esquema ExploreRecife para os testes Swift Testing de combinação, fila SQLite, migração, foto, conta não verificada e troca de sessão. Os testes usam bancos temporários e repositório simulado, sem enviar e-mail, criar ou excluir conta real.

Resultado local validado: 12 cenários de regras passaram no emulador; 11 testes Swift passaram no Xcode, incluindo exclusão isolada com reabertura SQLite. A suíte Auth local também passou nos oito cenários (nove testes contando o agrupador). Ainda faltam os testes de integração de duas contas/dois aparelhos no projeto de homologação/produção.

## Implantar no projeto real

1. Conectar o Firebase à sessão ou autenticar a CLI com uma conta administrativa autorizada. O `GoogleService-Info.plist` do app não concede privilégios para publicar regras.
2. No projeto **apoisvamorecife**, criar/verificar o Firestore **Standard, modo nativo, banco `(default)`**. Recomenda-se São Paulo (`southamerica-east1`) se o banco ainda não existir. Não tentar mudar a localização de um banco existente sem planejar uma migração.
3. Conferir faturamento e orçamento antes de habilitar TTL. Confirmar que o projeto não contém outras coleções que dependam de regras diferentes: a configuração entregue fecha todos os caminhos além de `usuarios/{uid}`. Se existirem outros produtos/clientes, integrar as regras antes de publicar.
4. Autenticar e conferir o projeto. Publicar regras e índices/TTL:

```sh
cd Infraestrutura/Firebase
npx firebase login
npx firebase projects:list
npx firebase deploy --only firestore:rules,firestore:indexes --project apoisvamorecife
```

5. Conferir no console que as regras correspondem ao arquivo e a política TTL `usuarios.expiresAt` está ativa. A implantação não habilita a funcionalidade no app. Verificar também os limites/orçamento e o tratamento de transferências internacionais com os fornecedores.
6. Publicar e conferir a política de privacidade e suporte atualizados, incluindo a cópia JSON do app. Preencher as informações de coleta/uso de dados no App Store Connect conforme a funcionalidade efetivamente liberada. Firestore não torna o tratamento integralmente restrito ao Brasil: Authentication continua sujeito às localizações de processamento informadas pelo provedor.
7. Somente após esses checks, mudar `SincronizacaoNuvem.json` para `habilitada: true`, compilar e validar com contas descartáveis: ativação opcional, A/B, logout, dois aparelhos na mesma conta, falta de internet, conflitos no mesmo item, pausa, reconexão e exclusão. Não usar dados de clientes nesses testes.
8. Fazer TestFlight antes de distribuir. Voltar o sinalizador para `false` interrompe o envio nesta compilação, mas **não apaga cópias já sincronizadas nem desativa versões antigas**. Um bloqueio urgente de versões distribuídas precisa ser aplicado no servidor, com cuidado para manter acesso à exclusão.

## Referências

- [Autenticação e regras](https://firebase.google.com/docs/rules/rules-and-auth)
- [Transações Firestore](https://firebase.google.com/docs/firestore/manage-data/transactions)
- [Testes das regras](https://firebase.google.com/docs/rules/unit-tests)
- [Retenção TTL](https://firebase.google.com/docs/firestore/ttl)
- [Limites e faturamento](https://firebase.google.com/docs/firestore/quotas)
