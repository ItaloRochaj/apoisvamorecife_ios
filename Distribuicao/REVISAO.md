# Instruções e conta para revisão

**Preparado localmente; envio e conta real adiados pelo responsável.** Não colar no App Store Connect os e-mails fictícios terminados em `.invalid`, a senha do emulador nem credenciais pessoais do desenvolvedor.

## Preparar uma conta real depois

Utilizar um endereço controlado pelo responsável, exclusivo de revisão, com senha exclusiva. Confirmar o e-mail antes do envio. A conta precisa funcionar no Firebase real, ter acesso às funções normais do app e permanecer disponível durante a revisão. Não usar MFA/códigos de uso único que dependam de alguém responder ao revisor. Não adicionar exceções no código para liberar somente a conta da Apple.

O utilitário abaixo foi preparado, mas **não foi executado contra produção**. Ele requer o endereço autorizado e um comando explícito de criação/envio. Gera uma senha aleatória, cria a conta pelo fluxo normal e envia o link de confirmação. A senha fica apenas em `Distribuicao/.local/conta-revisao.json`, com permissão 600, fora do controle de versão e do pacote de materiais.

```sh
python3 Distribuicao/criar_conta_revisao.py --help
```

Depois que a etapa for retomada, executar com `--email` e `--criar-e-enviar-confirmacao`. Abrir o link recebido e executar `--verificar-confirmacao`. Se houver falha após a criação, a credencial já estará preservada; não criar contas duplicadas. Conferir também o login no Archive distribuído pelo TestFlight, não apenas pela API.

No App Store Connect, preencher **Sign-in required**, e-mail e senha verificados nos campos privados de App Review. O telefone de contato fica pendente. Não publicar as credenciais na descrição, nos screenshots ou no site de suporte. Para o responsável, usar Italo Cristovao Regis da Rocha e apoisvamorecife@gmail.com.

## Review notes — texto em inglês

Este texto descreve o comportamento atual. Só enviar quando a conta real e o contato estiverem preenchidos nos campos próprios:

> ApoisVamo Recife is an independent Portuguese-language city guide for Recife, Brazil. It is not an official municipal service. Sign-in is currently required. Please use the verified email/password review account supplied in the sign-in fields; no email confirmation should be necessary for that account.
>
> After the opening animation and onboarding, sign in. In “Explorar”, search for “Paço do Frevo” or choose a category. Open a place to view its images, address, visiting information and external links. Tap “Salvar” to add it to “Favoritos”. Ratings and comments are private personal notes, not public reviews or community averages.
>
> “Mapa” shows catalog locations. “Como chegar” opens Apple Maps or Google Maps; the selected maps service calculates directions. The app itself does not request precise device location. “Eventos” links to external cultural calendars and venue channels.
>
> In “Perfil”, users can manage personal routes and record visits in their passport. Account deletion is under “Configurações e privacidade” → “Excluir minha conta” and requires reauthentication. Email/password accounts can request password recovery from the login screen.
>
> This release stores favorites, notes, routes, visits and the uploaded profile photo locally on the device. Cloud synchronization is disabled, and those local records are not restored by signing in after uninstalling. Authentication requires internet access and uses Firebase. There are no in-app purchases, advertising placements, public user posts or chat features in this release.

Não afirmar que Apple/Google reais ou a entrega de e-mails foram aprovados antes de concluir os testes correspondentes. Se o comportamento mudar antes do envio, atualizar texto, descrição e capturas juntos.

## Texto beta — TestFlight

**Descrição:** Guia independente do Recife com seleção de lugares, busca e filtros, mapa, favoritos, avaliações pessoais, roteiros e passaporte de visitas. Recursos de conta e serviços externos dependem de conexão. Os dados pessoais do guia ficam neste aparelho nesta versão.

**O que testar:** criação e confirmação por e-mail; recuperação; Google/Apple e cancelamento; troca e exclusão de contas; busca/categorias; favoritos e notas; roteiros e visitas; rotas com os dois serviços de mapas; falta de internet, retorno ao app e reinstalação. Avisar o testador de que remover o app apaga os dados locais quando não há backup/restauração.

**Feedback:** apoisvamorecife@gmail.com. Solicitar modelo, iOS, versão/build, passos e mensagem do erro. Não solicitar senhas ou códigos.

Referência: [informações para TestFlight](https://developer.apple.com/help/app-store-connect/test-a-beta-version/provide-test-information).
