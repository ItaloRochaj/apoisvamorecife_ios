# Firebase e armazenamento local

> Ao clonar este repositório, prepare o plist cliente real antes do build: ele é configuração específica do ambiente, ignorada pelo Git. O [exemplo](Configuracao/GoogleService-Info.example.plist) é apenas estrutural. Consulte também a [operação consolidada](docs/operacao/EXECUCAO_E_CONFIGURACAO.md).

O target usa Firebase Authentication e Google Sign-In via Swift Package Manager. Google e Apple usam as credenciais dos provedores para autenticar no Firebase, criando a conta no primeiro acesso. E-mail e senha também estão conectados ao Firebase. O código Apple e o entitlement estão implementados; o funcionamento real depende da habilitação descrita abaixo nos consoles externos.

## Ativar o login

1. No [console Firebase](https://console.firebase.google.com/), crie ou selecione seu projeto.
2. Cadastre um app iOS com o Bundle ID atual: `br.com.exemplo.ExploreRecife`. Se mudar esse identificador no Xcode, use o novo também no Firebase.
3. Em Authentication, habilite Google e defina o e-mail de suporte. Habilite E-mail/senha para os formulários.
4. Baixe o `GoogleService-Info.plist` atualizado, incluindo `CLIENT_ID` e `REVERSED_CLIENT_ID`.
5. Na raiz deste repositório, execute:

```sh
python3 Scripts/configurar_firebase.py '/caminho/GoogleService-Info.plist'
```

O script valida o Bundle ID, copia o arquivo para `ExploreRecife/Recursos/GoogleService-Info.plist`, adiciona-o aos recursos do target e registra o esquema de retorno Google em `Configuracao/Info.plist`. Nenhum valor de projeto foi inventado. Em execução, a indisponibilidade de configuração é informada pelo fluxo de conta. Num clone em que o recurso referenciado está ausente, o Xcode pode bloquear o build: obtenha e aplique o plist antes de compilar.

Compile e execute o app pelo Xcode. Conclua a autorização Google com sua própria conta. O callback retorna ao app por `onOpenURL`, a credencial Google é validada pelo Firebase e a sessão atualiza home e perfil. Os tokens ficam sob gerenciamento dos SDKs; senhas não são gravadas no SQLite.

Documentação: [Firebase com Google no iOS](https://firebase.google.com/docs/auth/ios/google-signin), [Firebase com e-mail e senha](https://firebase.google.com/docs/auth/ios/start).

## Configurar Sign in with Apple

1. É necessário ser membro do Apple Developer Program. No Apple Developer, abra Certificates, Identifiers & Profiles → Identifiers → o App ID `br.com.exemplo.ExploreRecife`. Habilite **Sign in with Apple**. O Bundle ID precisa coincidir com o target e com o aplicativo cadastrado no Firebase.
2. Em Xcode → target ExploreRecife → Signing & Capabilities, selecione sua equipe. O projeto já contém a capability e `Configuracao/ExploreRecife.entitlements` em Debug e Release. Deixe o Xcode atualizar o provisioning profile para incluir a autorização.
3. Para a configuração OAuth usada pelo Firebase, crie um Services ID associado ao App ID e configure o domínio `apoisvamorecife.firebaseapp.com` e a Return URL `https://apoisvamorecife.firebaseapp.com/__/auth/handler`.
4. Em Keys, crie uma chave de Sign in with Apple associada ao App ID. Guarde o arquivo `.p8` e anote Key ID e Team ID. **A chave privada não deve ser colocada no app, no repositório ou no GoogleService-Info.plist.**
5. No Firebase → Authentication → Sign-in method → Apple, habilite o provedor e preencha o Services ID e a configuração OAuth (Team ID, Key ID e chave privada). Essa configuração também é necessária para a revogação Apple durante a exclusão.
6. Se enviar mensagens para endereços privados da Apple, configure o Private Email Relay no Apple Developer, registrando `noreply@apoisvamorecife.firebaseapp.com` ou seu domínio de envio personalizado. Complete os requisitos de verificação do serviço para o remetente escolhido.
7. Execute no aparelho com uma Conta Apple habilitada, teste compartilhar e ocultar o e-mail, cancelar a autorização, entrar novamente e excluir uma conta descartável. Apple só fornece nome completo no primeiro consentimento; o código envia esse nome ao Firebase na criação da credencial.

Referência: [Firebase: autenticação com Apple e revogação](https://firebase.google.com/docs/auth/ios/apple).

## Confirmação de e-mail e recuperação de senha

- Habilite E-mail/senha em Authentication → Sign-in method.
- Em Authentication → Templates, confira **Email address verification** e **Password reset**. Personalize o remetente/nome do app como ApoisVamo Recife, mantenha o link de ação do Firebase e revise a tradução. O SDK solicita mensagens em português do Brasil.
- O envio padrão é feito pelo Firebase: não exige senha do e-mail pessoal do dono nem servidor SMTP no aplicativo.
- O cadastro com senha solicita a confirmação por link. Enquanto o Firebase indicar que o e-mail não está verificado, o fluxo inicial mostra `ConfirmarEmail` em vez da home. Contas antigas com senha e e-mail não confirmado também passam por essa tela; podem solicitar um link por Reenviar e-mail.
- A tela oferece reenvio com intervalo de 60 segundos, atualização da verificação no servidor, saída para usar outra conta e exclusão. Ao voltar ao primeiro plano, o app também atualiza o estado da conta.
- Se o envio inicial falhar, a conta criada é preservada e a tela orienta o reenvio. Não se deve repetir o cadastro para a mesma conta.
- O link abre a página de ação padrão do Firebase no navegador. Não é necessário configurar Universal Links para este fluxo: depois de confirmar, o usuário volta ao app e toca em Já confirmei meu e-mail.
- Esta verificação no cliente não substitui regras de autorização: quando houver Firestore/Storage, exigir também a propriedade de e-mail verificado nas operações privadas que dependam dela.

Referência: [Gerenciamento de usuários no Firebase](https://firebase.google.com/docs/auth/ios/manage-users).

## Exclusão de conta

- Acesso: Perfil → Configurações e privacidade → Excluir minha conta. Também está disponível na tela de confirmação de e-mail.
- A pessoa confirma a operação e se autentica novamente: senha atual, Google ou Apple. O UID da conta é conferido antes de excluir. Uma credencial de outra pessoa não é aceita.
- Para Apple, a autorização é revogada com um authorization code novo antes de chamar `User.delete()`. Para Google, a conexão é revogada após a reautenticação e antes da exclusão Firebase.
- Depois de o Firebase confirmar a exclusão, `BancoLocal` remove apenas `PerfilLocal` e o caderno da conta, incluindo foto, roteiros, visitas, favoritos, avaliações e cópia legada de avatar por UID. Visitante e outras contas são preservados. O arquivo antigo sem proprietário confiável não é atribuído nem apagado em nome dessa conta.
- Se a limpeza local falhar depois da exclusão remota, o UID fica em uma fila local para nova tentativa na próxima abertura. O app informa a pendência. A remoção repetida dos registros é segura.
- A sincronização Firestore está implementada, mas permanece globalmente desativada até a implantação. Quando liberada, o fluxo de exclusão remove primeiro o conteúdo pessoal do documento e grava a barreira técnica temporária de exclusão. Não usa Cloud Storage nesta primeira versão. Consulte o procedimento de retenção/TTL no guia de implantação.
- Dados locais em outros aparelhos não podem ser apagados remotamente pelo código atual. A atualização da sessão verifica contas removidas/desativadas; a limpeza de dados em outro aparelho acontece quando o servidor informa que o usuário não existe. Não prometer remoção imediata de cópias offline ou de backups do sistema.

Validação local realizada: build no Xcode, previews de login/confirmação/exclusão, exclusão isolada e persistente no SQLite, remoção do avatar legado, preservação de outras contas/visitante/arquivo antigo, exclusão idempotente, retomada da fila de limpeza e rejeição de exclusão sem a sessão correspondente. Login Apple real, recebimento de e-mail, confirmação e exclusão remota precisam ser conferidos com contas descartáveis após configurar os consoles. Nenhuma conta real foi excluída nem mensagem enviada durante essa validação.

## SwiftData / SQLite

`BancoLocal` usa um `ModelContainer` persistente, com CloudKit desativado, no caminho `Application Support/ApoisVamoRecife/ApoisVamoRecife.sqlite` do sandbox do app.

- `CadernoLocal` guarda favoritos e avaliações por UID (`conta:<UID>`) ou visitante. O histórico antigo compartilhado fica preservado, sem associação automática a uma conta.
- `PerfilLocal` guarda nome, e-mail e avatar local por UID do Firebase. Fotos antigas são migradas quando o respectivo usuário entra. A imagem escolhida na galeria tem prioridade sobre o avatar remoto do Google.
- O banco não comprova autenticação: somente a sessão do Firebase determina quem está conectado.
- Favoritos e avaliações são separados por conta neste dispositivo. A sincronização opcional, incluindo foto, depende da liberação global e da ativação pelo usuário no perfil; até isso ocorrer, os dados continuam locais.
- Falhas de leitura ou gravação são informadas na interface. O banco não é apagado ou substituído por um banco temporário se houver um erro.

O onboarding continua aparecendo em cada nova execução do app. Uma sessão Firebase já válida é restaurada pelo SDK após o onboarding; quem não está conectado vê login e pode acessar o cadastro.

A organização dos fontes e as responsabilidades de cada pasta estão em [ARQUITETURA.md](ARQUITETURA.md).

## Implantação da sincronização

O código de sincronização e as regras estão preparados; a implantação real ainda não foi realizada. O sinalizador `Recursos/Dados/SincronizacaoNuvem.json` está desligado. Siga [Infraestrutura/Firebase/README.md](Infraestrutura/Firebase/README.md) para criar/verificar o Firestore, publicar regras e índices/TTL, revisar faturamento, validar duas contas/aparelhos e liberar a funcionalidade. O plist do aplicativo não é uma credencial administrativa.
