# Linha do tempo do desenvolvimento

## Proveniência

Histórico reconstruído a partir das solicitações e evidências da sessão. Não há histórico Git anterior da raiz para atribuir commits a essas etapas. O primeiro versionamento nesta integração é um snapshot do app disponível. Não foram inventados autores, datas de commits, publicações ou aprovações.

## Fase A — Base do guia e fluxo de entrada

**Período:** sequência inicial do trabalho, com referências visuais de 26–27/12/2026; sem log individual de cada ajuste.

1. Foi informado erro SwiftUI em `Avaliacao.swift` relacionado a `foregroundStyle`. O app evoluiu a partir da base existente; a correção isolada não possui log separado preservado.
2. O acesso destacado ao guia de museus/galerias foi retirado da home e do perfil, mantendo o PDF nas fichas pertinentes. Foi solicitado retirar as duas páginas iniciais do documento; mudanças posteriores precisam conferir a edição e o mapeamento de páginas.
3. Foram solicitadas telas de login e cadastro: e-mail/senha e nome no cadastro, com botões Google/Apple.
4. A imagem Nubo enviada foi referência de layout, não de marca. O logo foi substituído pela identidade do app, com cores próprias, gradiente, campos e botões reutilizáveis.
5. O nome comercial foi fixado em ApoisVamo Recife. O projeto técnico permaneceu ExploreRecife.
6. O onboarding passou a aparecer em cada inicialização. Cadastro fica acessível pelo login. A restauração de sessão evita pedir a senha toda vez após o onboarding.

**Evidência atual:** fontes de [autenticação](../../ExploreRecife/Funcionalidades/Autenticacao/Telas) e [fluxo principal](../../ExploreRecife/App/ExploreRecifeApp.swift). O código atual comprova o estado, não a data de cada incremento.

## Fase B — Autenticação, SQLite e organização

1. Integração Firebase/Google e SwiftData com SQLite.
2. Esclarecimento: autenticação remota e armazenamento local têm funções distintas; cadastro comum não virou senha guardada no SQLite.
3. Auxílio ao responsável na configuração do console Firebase, habilitação dos provedores e aplicação do plist fornecido.
4. Organização das classes em App, Domínio, Persistência, Serviços, Interface e Funcionalidades.
5. Avatar circular na home e perfil, seleção de nova foto e redução dos tamanhos considerados exagerados.
6. Ajustes dos botões Google/Apple para forma e proporção compatíveis com a referência.

**Referências:** [FIREBASE](../../FIREBASE.md), [ARQUITETURA](../../ARQUITETURA.md), [BancoLocal](../../ExploreRecife/Dados/Persistencia/BancoLocal.swift).

## Fase C — Catálogo, navegação e apresentação, 27/12

- Conferência de abertura de rotas Apple/Google e tratamento de coordenadas/endereço.
- Padronização das categorias visuais da home.
- Solicitação de pesquisa de lugares indicados por perfis de gastronomia e Visit Recife, inclusão editorial de locais e imagens.
- Solicitação de quatro fotos reais por lugar; o estado atual continua parcial, com imagens únicas e ilustrações em algumas fichas.
- Destaques alternados entre categorias/lugares, com carrossel e sem player/setas manuais de reprodução.
- Remoção de fontes/créditos do acesso do perfil conforme pedido; os metadados de origem não equivalem a autorização. A obrigação de comprovar direitos permaneceu.
- Adição do vídeo de abertura antes do onboarding e ajuste visual do azul.
- Aplicação da nova imagem enviada como logo de login/cadastro e ícone, retirando o alfinete branco anterior.

A validação de rotas de 27/12 se referia ao catálogo então com 80 lugares. O catálogo posterior tem 88. São recortes diferentes, não uma contradição a corrigir com datas fictícias.

## Fase D — Perfil ampliado e recuperação

- Recebimento de Ajustes, RoteirosPerfil, PassaportePerfil e PerfilDados para integrar as funcionalidades ao app existente.
- Adaptação para perfil, criação/edição de paradas, visitas e selos pessoais.
- Tela própria de recuperação por link Firebase para conta com senha.
- Remoção do link de continuar sem conta por decisão do responsável.
- Auditoria geral de arquitetura, experiência, contas, dados, privacidade, LGPD, distribuição e possibilidades de monetização.

A consulta pública sem cadastro foi discutida como tema de revisão da loja, mas a decisão de exigir conta permaneceu. Não foi criado um bypass escondido para revisores.

## Fase E — Plano de preparação, 30/12

### 1. Isolamento de dados

Favoritos/avaliações passaram a ser identificados por UID. Mudanças de sessão descartam estado, navegação e respostas antigas. Dados legados sem dono confiável foram preservados sem atribuição automática. Gravações dependem de persistência válida.

### 2. Ciclo da conta

Foram implementados Apple, confirmação de e-mail, reenvio, recuperação e exclusão com reautenticação/revogação. A estratégia de verificação escolhida foi link do Firebase; a discussão de quatro dígitos não representa entrega de OTP/MFA próprio.

### 3. Privacidade e suporte

Nome do responsável e contato público foram confirmados. O site foi publicado em 30/12, com privacidade e suporte, e o app ganhou conteúdo institucional offline. Publicação web e publicação do binário são entregas independentes.

### 4. Sincronização privada

Escopo limitado aos dados pessoais do guia, por conta. Implementadas fila SQLite, combinação, limites de foto/payload, transações Firestore, regras e barreira de exclusão. A liberação global foi mantida desligada, sem implantação real ou faturamento autorizado.

### 5. Verificações locais

Testes Swift, emulador de regras, integração Auth e UI em simulador descartável. Dados pessoais encontrados em um simulador anterior foram preservados; foi criado ambiente exclusivo para evitar exclusão/reinstalação sobre conta real.

## Fase F — QA observado, 30–31/12

| Cenário | Resultado local registrado |
| --- | --- |
| Cadastro A/B | Contas fictícias criadas pela interface; validações básicas observadas. |
| Confirmação | Conta não confirmada continuou bloqueada; código local aplicado e recarga liberou acesso. |
| Isolamento | A tinha favorito/nota; B começou vazio e salvou outro lugar; retorno A preservou seus dados. |
| Recuperação | Código local redefiniu senha; antiga rejeitada, nova aceita, dados pessoais preservados. |
| Exclusão | Senha errada recusada; correta removeu A; login A rejeitado e B preservada. |
| Serviço Auth indisponível | Navegação/edição local funcionaram; login exibiu erro; retorno do serviço preservou dados. |
| Reinstalação | Abertura/onboarding reapareceram; Keychain preservou B, SQLite perdeu favoritos/notas. |

Esses cenários não entregaram e-mail externo nem certificaram provedores sociais/aparelho físico. Os detalhes estão em [VALIDACAO_FLUXOS](../../VALIDACAO_FLUXOS.md).

## Fase G — Distribuição e materiais, 30–31/12

- Archive Release para iPhone gerado **sem assinatura**; tentativa assinada/validação de distribuição bloqueada pela ausência de equipe.
- Manifesto de privacidade do app incluído e 31 manifestos identificados no pacote.
- Preflight local verificou nome, versão, recursos, ícone, Firebase, ausência de marcadores QA no Release e materiais.
- Cinco capturas nativas reais produzidas em 31/12, com conta fictícia e dados do catálogo. JPEG foi usado para evitar alpha sem editar as imagens.
- Descrição fiel, categorias, palavras-chave, classificação proposta e instruções de App Review preparadas.
- Inventário de 143 referências de imagens: 32 com licença aberta declarada, 30 sem licença comprovada, 43 com autorização/substituição pendente e 38 ilustrações declaradas.
- Suíte Swift novamente aprovada em 31/12: 11 testes, zero falhas/ignorados.
- O responsável adiou Apple Developer/certificado, conta real de revisão, telefone, cadastro no App Store Connect e TestFlight.

Nada foi enviado à loja ou distribuído pelo TestFlight. Não foi criada uma conta real de revisão nem enviado e-mail externo nesta preparação.

## Fase H — Consolidação documental e Git, 31/12

Solicitada associação ao repositório GitHub e branch develop, com documentação detalhada inspirada na organização do README do Nubo. Foram mantidos documentos anteriores, acrescentados portal, cronologia, decisões, escopo, execução, qualidade e backlog, e preservadas evidências selecionadas em caminhos versionáveis.

O site mantém seus metadados Git locais independentes. O repositório principal recebe os arquivos portáveis e a documentação, sem incluir credenciais, caches ou produtos de build. A branch develop representa desenvolvimento, não uma release publicada.

## O que vem depois

A sequência depende de fechar direitos/conteúdo e testes reais, retomar contas/assinatura, implantar a nuvem somente quando validada e, então, distribuir uma beta real. Ver [plano de entrega](../gestao/PENDENCIAS_E_ENTREGA.md).
