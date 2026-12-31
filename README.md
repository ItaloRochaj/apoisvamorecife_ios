<div align="center">
  <img src="ExploreRecife/Recursos/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="110" alt="Ícone ApoisVamo Recife">
  <h1>ApoisVamo Recife</h1>
  <p>Guia independente de cultura, gastronomia e passeios no Recife.</p>
  <p><strong>SwiftUI · iPhone · iOS 17+ · Firebase Authentication · SwiftData / SQLite</strong></p>
</div>

> **Documento de referência do projeto — consolidação em 31/12/2026.** Este README reúne produto, evolução, implementação, configuração, testes e pendências. O aplicativo está em preparação local de distribuição: **não foi enviado ao TestFlight nem publicado na App Store**. Leia os estados abaixo antes de interpretar uma implementação como uma entrega validada em produção.

> **Histórico organizado:** a branch `history/commits-organizados` separa o snapshot `a70feb5` em commits lógicos, sem fingir versões antigas. Veja o [mapa dos commits](docs/historico/MAPA_DOS_COMMITS.md) e o [padrão adotado](docs/gestao/PADRAO_DE_COMMITS.md). A develop original foi preservada durante a preparação.

## Sumário

1. [Visão geral, problema e proposta](#visao-geral)
2. [Responsabilidade e organização do trabalho](#responsabilidade)
3. [Estado atual e números do catálogo](#estado-atual)
4. [Linha do tempo: da primeira tela à preparação de distribuição](#linha-do-tempo)
5. [Funcionalidades e telas](#funcionalidades)
6. [Fluxos de acesso e navegação](#fluxos)
7. [Arquitetura e estrutura de pastas](#arquitetura)
8. [Banco local, autenticação e modelo de dados](#dados)
9. [Sincronização e regras de acesso](#sincronizacao)
10. [Conteúdo, fotos, PDF e rotas](#conteudo)
11. [Privacidade, segurança e direitos](#privacidade)
12. [Instalação e configuração](#instalacao)
13. [Testes, evidências e limites da validação](#testes)
14. [Archive, TestFlight e App Store](#distribuicao)
15. [Pendências e critérios de conclusão](#pendencias)
16. [Monetização e evolução futura](#monetizacao)
17. [Repositório, branches e contribuição](#repositorio)
18. [Índice completo da documentação](#documentacao)
19. [Perguntas frequentes](#faq)

<a id="visao-geral"></a>
## 1. Visão geral, problema e proposta

O **ApoisVamo Recife** ajuda a descobrir lugares da cidade, consultar informações de visitação e organizar escolhas pessoais. A experiência reúne patrimônio, museus, galerias, restaurantes, bares, pubs e passeios em um aplicativo para iPhone.

Informações turísticas e gastronômicas costumam estar espalhadas entre sites, perfis sociais e serviços de mapas. A proposta é oferecer uma seleção editorial navegável, com busca, filtros, imagens, endereço e acesso aos canais de cada lugar, além de favoritos, anotações, roteiros e registro de visitas.

O app é **independente**: a inclusão de informações públicas ou links não significa vínculo oficial com a Prefeitura, os estabelecimentos ou os provedores de mapas. Horários, preços, funcionamento e programação podem mudar. O usuário deve confirmar as condições com o local antes de sair.

**Público pretendido:** moradores e visitantes interessados no Recife. O catálogo inclui bares e referências a bebidas; o produto não é direcionado ao público infantil. A classificação etária está preparada como proposta, ainda sem registro na loja.

**Identidade:** o nome comercial é ApoisVamo Recife. O nome técnico histórico do projeto, esquema, módulo e target continua sendo `ExploreRecife`. A expressão “Explore Recife” na home é o título da experiência de exploração; não altera o nome comercial. O Bundle ID atual é `br.com.exemplo.ExploreRecife` e precisa continuar coerente entre Xcode, Firebase e Apple Developer.

<a id="responsabilidade"></a>
## 2. Responsabilidade e organização do trabalho

| Papel | Responsável / situação |
| --- | --- |
| Responsável pelo produto e desenvolvimento | Italo Cristovao Regis da Rocha |
| Contato público de suporte e privacidade | apoisvamorecife@gmail.com |
| Repositório | [ItaloRochaj/apoisvamorecife_ios](https://github.com/ItaloRochaj/apoisvamorecife_ios) |
| Branch de integração | `develop` |
| Equipe formal e papéis adicionais | Não cadastrados nesta documentação; não foram inventados integrantes ou uma empresa constituída. |
| Contas Apple Developer e App Store Connect | Configuração e uso adiados pelo responsável. |

O desenvolvimento foi conduzido em incrementos de produto, correções e verificações, com apoio de ferramentas de implementação e análise. Os resultados precisam ser entendidos pelas evidências: código escrito, teste executado, serviço publicado e aprovação de loja são estados diferentes.

A organização documental segue o estilo de apresentação de produto, telas, tecnologias, dados e execução observado no [README do Nubo](https://github.com/taniacsrocha/nubo), adaptado a este aplicativo. Os dados, funcionalidades e decisões aqui descritos são do ApoisVamo Recife; não há reprodução da equipe ou do domínio financeiro daquele projeto.

<a id="estado-atual"></a>
## 3. Estado atual e números do catálogo

| Área | Situação verificável |
| --- | --- |
| Versão técnica preparada | `1.2`, build `2` |
| Plataforma | iPhone, iOS 17 ou posterior; ambiente registrado com Xcode 27.2 e iPhone 18 Pro / iOS 27.2 |
| Catálogo | 88 lugares, 23 bairros e 143 referências de fotos/ilustrações |
| Código de aplicação | 72 arquivos Swift no snapshot de consolidação |
| Autenticação | Firebase por e-mail/senha; código Google e Apple integrado; certificação real de todos os fluxos ainda pendente |
| Persistência pessoal | SwiftData com SQLite, isolada por UID |
| Sincronização Firestore | Implementada em código, **globalmente desativada** |
| Notas e comentários | Pessoais e privados; não há mural público ou médias de avaliações |
| Eventos | Links para agendas/canais externos; não há feed interno em tempo real |
| Política e suporte | [Site público](https://apoisvamo-recife.cottonalto9.chatgpt.site/), com cópia institucional offline no app |
| Testes Swift | 11 aprovados, zero falhas/ignorados na execução registrada de 31/12/2026 |
| Regras Firestore | 12 testes locais aprovados no emulador; regras não implantadas no projeto real |
| Integração Auth local | 8 cenários aprovados; o executor informa 9 testes ao contar o agrupador |
| Rotas | 264 URLs construídas e conferidas para o catálogo de 88 lugares; navegação física não certificada para todos |
| Distribuição | Archive técnico Release sem assinatura e materiais locais prontos; sem upload para TestFlight/App Store |
| Direitos de conteúdo | Inventário preparado; autorizações e condições de uso ainda precisam ser comprovadas |

### Categorias armazenadas no catálogo

| Categoria | Quantidade |
| --- | ---: |
| Cultura | 45 |
| Galerias | 14 |
| Restaurantes | 14 |
| Bares | 7 |
| Ao ar livre | 3 |
| História | 2 |
| Pubs | 2 |
| Hospedagem | 1 |
| **Total** | **88** |

Esses são os valores do campo de categoria do JSON. Os filtros da interface podem agrupar fichas culturais/do guia e apresentar totais diferentes da contagem de uma única categoria armazenada.

<a id="linha-do-tempo"></a>
## 4. Linha do tempo: da primeira tela à preparação de distribuição

Esta é uma **reconstituição documental do contexto de trabalho**, não uma sequência artificial de commits. O projeto ainda não tinha Git na raiz quando a integração com este repositório foi solicitada. Datas exatas são usadas quando há evidência de arquivos, capturas ou testes; os demais passos mantêm a ordem funcional relatada.

| Etapa | Solicitação e evolução | Resultado / observação |
| --- | --- | --- |
| 01 — Base inicial | Correção de erro SwiftUI envolvendo `foregroundStyle` e continuidade do guia existente. | Base evoluída para o app atual; não há log individual preservado daquela primeira correção. |
| 02 — Guia e apresentação | Retirada do acesso ao guia do canto superior da home e do perfil; manutenção do PDF nas fichas pertinentes; ajuste das duas páginas iniciais do documento. | O guia continua disponível em lugares associados; a referência comercial e os direitos do PDF precisam ser conferidos. |
| 03 — Entrada e identidade | Criação de login/cadastro, campos, botões sociais e visual inspirado na referência enviada, com identidade própria. | Nome consolidado como **ApoisVamo Recife**, cores do app e logo próprio. |
| 04 — Fluxo inicial | Exibição de onboarding a cada nova execução e acesso ao cadastro pelo login. | Abertura → onboarding; sem sessão, login; uma sessão restaurada pode seguir à home. |
| 05 — Conta e persistência | Integração Firebase/Google e SwiftData/SQLite; esclarecimento de que o banco local não substitui autenticação. | Credenciais gerenciadas pelo provedor/SDK; dados pessoais do guia no SQLite. |
| 06 — Organização | Separação de telas, modelos, persistência, serviços e componentes em pastas com responsabilidades. | Estrutura por funcionalidade e serviços; sem impor uma arquitetura MVVM/Clean estrita inexistente. |
| 07 — Perfil e botões | Avatar circular na home e no perfil, upload de foto, redução dos tamanhos e ajustes dos botões Google/Apple. | Foto vinculada à conta; botões compartilhados por login/cadastro. |
| 08 — Rotas e categorias | Conferência de “Como chegar” e padronização dos ícones/cores de Cultura, Bares, Pubs, Restaurantes e Galerias. | URLs HTTPS para Apple/Google, tratamento de destinos aproximados e embarque do Parque das Esculturas. |
| 09 — Curadoria, 26–27/12 | Consulta a fontes indicadas, incluindo ondecomeremrecife, Visit Recife e canais dos locais; expansão gastronômica e de passeios. | Seleção editorial evoluída; não existe integração de feed contínuo do Instagram. |
| 10 — Fotografias e destaques | Solicitação de imagens/carrosséis e destaque principal alternando entre lugares/categorias, sem player ou setas de reprodução. | Carrosséis onde há imagens; ainda existem capas ilustradas e fichas sem quatro fotos reais específicas. |
| 11 — Abertura e marca | Inclusão de `Abertura.mp4` antes do onboarding; ajuste do fundo azul; aplicação da imagem enviada em login, cadastro e ícone. | Recursos locais organizados em `Recursos`; direitos do material audiovisual e da marca devem ser confirmados. |
| 12 — Perfil ampliado | Incorporação das classes recebidas e adaptação das funções de perfil, roteiros, passaporte e ajustes. | Planejamento pessoal de paradas, registro de visitas e selos; sem check-in público ou geolocalização obrigatória. |
| 13 — Recuperação | Tela própria para senha de cadastro por e-mail, envio de link e retirada de “continuar sem conta”. | Recuperação Firebase, acesso autenticado conforme escolha do responsável. |
| 14 — Auditoria geral | Análise de arquitetura, contas, dados, privacidade, publicação e monetização. | Plano de preparação com dez itens; implementação não tratada como aprovação da Apple. |
| 15 — Isolamento, 30/12 | Correção de favoritos/avaliações entre contas e proteção contra editor/resposta de sessão anterior. | Consultas por UID, navegação renovada e legado preservado sem atribuição automática. |
| 16 — Ciclo da conta, 30/12 | Apple, confirmação de e-mail e exclusão com nova autenticação. | Código e telas implementados; link de confirmação foi a estratégia adotada, não um código próprio de quatro dígitos. |
| 17 — Privacidade e suporte, 30/12 | Publicação sem domínio próprio e definição de responsável/contato público. | Site publicado, URLs integradas e cópia offline; publicação do site não publicou o app. |
| 18 — Nuvem, 30/12 | Definição do escopo de sincronização, fila local, combinação de alterações, regras e exclusão remota. | Implementação e testes locais; Firestore/TTL/regras reais e ativação continuam pendentes. |
| 19 — QA, 30–31/12 | Cadastro, confirmação, recuperação, troca/exclusão, reinstalação e indisponibilidade do Auth em ambiente descartável. | Fluxos locais observados; testes de e-mail/Google/Apple e iPhone reais não substituídos por emulação. |
| 20 — Distribuição, 30–31/12 | Archive, manifesto de privacidade, preflight, descrição, classificação proposta e instruções de revisão. | Release técnico sem assinatura; validação de distribuição bloqueada por ausência de equipe. |
| 21 — Materiais, 31/12 | Cinco capturas reais, inventário de direitos e pacote local de materiais. | JPEGs nativos 1206×2622, sem edição/alpha; 11 testes Swift novamente aprovados. |
| 22 — Adiamento explícito, 31/12 | Responsável informou que ainda não possui a configuração Apple, conta real de revisão e telefone. | Apple Developer, conta real, App Store Connect e TestFlight ficaram para depois; nenhuma credencial inventada. |
| 23 — Gestão e Git, 31/12 | Associação a este repositório, criação de `develop` e consolidação de toda a documentação. | Snapshot real do estado atual; o histórico anterior foi documentado, não retrodatado no Git. |

Detalhamento, decisões e rastreabilidade: [linha do tempo completa](docs/historico/LINHA_DO_TEMPO.md), [registro de solicitações](docs/historico/REQUISITOS_E_EVOLUCAO.md) e [CHANGELOG](CHANGELOG.md).

<a id="funcionalidades"></a>
## 5. Funcionalidades e telas

### Abertura, onboarding e autenticação

| Tipo / tela | Responsabilidade |
| --- | --- |
| `ExploreRecifeApp` | Composição, sequência inicial, ambiente compartilhado, retorno do Google e atualização da sessão. |
| `Abertura` / `ReproducaoAbertura` | Reprodução do vídeo local; falha de leitura libera o fluxo seguinte. |
| `BoasVindas` | Apresentação do guia a cada nova execução. |
| `Login`, `Cadastro`, `FormularioConta` | Entrada, criação por nome/e-mail/senha e acesso às opções sociais. |
| `ConfirmarEmail` | Bloqueio para conta com senha não verificada, reenvio com intervalo, recarga, saída e exclusão. |
| `RedefinirSenha` | Solicitação de link para contas de e-mail/senha, com resposta que evita revelar cadastro de terceiros. |
| `ExcluirConta` | Confirmação e reautenticação antes da exclusão. |
| Componentes de conta | Cabeçalho/logo, fundo, campos, botão principal e botões sociais reutilizados. |

### Exploração e organização pessoal

| Tipo / tela | Experiência |
| --- | --- |
| `RaizRecife`, `MenuRecife`, `AbaRecife` | Abas Explorar, Mapa, Eventos, Favoritos e Perfil. |
| `Explorar`, `Filtros`, `DestaquesHome`, `SelecaoDestaques` | Busca, categorias, filtros e destaque alternado com imagens. |
| `IconeCategoriaHome` | Ícones e cores das categorias da home. |
| `Detalhes`, `ComoChegar` | Ficha, galeria, informações, links, compartilhar lugar, favorito e rota. |
| `EditorAvaliacao`, `MinhaAvaliacao`, `NotaLugar` | Nota pessoal de uma a cinco estrelas e comentário; edição/exclusão por conta. |
| `Salvos` | Lista de favoritos do usuário selecionado. |
| `MapaGuia` | Pontos do catálogo, seleção, bairros e acesso à ficha/rota. |
| `Eventos` | Abertura da agenda e dos canais externos, sem prometer dados em tempo real no app. |
| `Caderno`, `AbrirGuia`, `PaginaPDF` | Leitura do PDF nas fichas que possuem associação com o documento. |
| `PerfilConta`, `Ajustes` | Perfil, avatar, preferências, dados, conta, privacidade e suporte. |
| `RoteirosPerfil` | Criação/edição de roteiros com paradas ordenadas e progresso de visitas. |
| `PassaportePerfil`, `ColecaoSelos` | Registro manual de visitas e coleção pessoal de selos. |
| `PaginaInstitucional` | Política e suporte disponíveis também pelo conteúdo do bundle. |
| `SincronizacaoPerfil` | Interface de sincronização preparada, exibida apenas quando a liberação global estiver habilitada. |

### Capturas reais do aplicativo

As imagens abaixo são capturas nativas do simulador, com conta fictícia local e interface/conteúdo reais. Não são mockups nem comprovam login em produção ou aprovação da loja.

<p>
  <img src="Distribuicao/Screenshots/iPhone18Pro/03-explorar-recife.jpg" width="230" alt="Home Explorar Recife">
  <img src="Distribuicao/Screenshots/iPhone18Pro/05-paco-do-frevo.jpg" width="230" alt="Ficha do Paço do Frevo">
  <img src="Distribuicao/Screenshots/iPhone18Pro/07-mapa-recife.jpg" width="230" alt="Mapa com pontos do catálogo">
</p>

Conjunto completo: [cinco screenshots](Distribuicao/Screenshots/iPhone18Pro) e [manifesto de captura](Distribuicao/Screenshots/iPhone18Pro/manifest.json). Os PNGs com alpha foram preservados apenas como evidência; os materiais finais de captura são JPEGs nativos.

<a id="fluxos"></a>
## 6. Fluxos de acesso e navegação

```mermaid
flowchart TD
    A[Abrir aplicativo] --> B[Vídeo de abertura]
    B --> C[Onboarding]
    C --> D{Sessão restaurada?}
    D -->|Não| E[Login]
    E --> F[Cadastro por e-mail]
    E --> G[Google ou Apple]
    E --> H[Recuperação por link]
    F --> I[Confirmação de e-mail]
    I --> J[Consultar verificação no Firebase]
    G --> K[Autenticar no Firebase]
    E --> K
    D -->|Sim| L{Conta com senha não verificada?}
    K --> L
    J --> L
    L -->|Sim| I
    L -->|Não| M[Explorar / Mapa / Eventos / Favoritos / Perfil]
    M --> N[Configurações e privacidade]
    N --> O[Reautenticar e excluir conta]
```

O login não precisa ser repetido em toda inicialização quando a sessão é restaurada. O onboarding reaparece. Para e-mail/senha, a verificação depende do estado do servidor, não de um booleano local. Google/Apple gerenciam a senha e a autorização fora do app.

O link de recuperação/confirmação utiliza a página de ação do Firebase no navegador. Não foi implementado OTP próprio de quatro dígitos, MFA próprio ou Universal Link personalizado para esse fluxo. O usuário retorna ao app e solicita a atualização da verificação.

<a id="arquitetura"></a>
## 7. Arquitetura e estrutura de pastas

A organização atual combina **pastas por funcionalidade**, estado compartilhado, serviços e persistência. Há tipos `ObservableObject`/`@StateObject` na composição e serviços com Observation/`@Observable`. Não é correto descrever o código inteiro como MVVM ou Clean Architecture estrita; as responsabilidades efetivamente separadas estão no diagrama e nos arquivos.

```text
.
├── ExploreRecife.xcodeproj/           # Projeto, esquema e referências de recursos
├── ExploreRecife/
│   ├── App/                          # Entrada, estado e navegação
│   ├── Dominio/Modelos/               # Lugar, conta, perfil e dados sincronizáveis
│   ├── Dados/Persistencia/            # BancoLocal e modelos SwiftData
│   ├── Servicos/
│   │   ├── Autenticacao/              # Sessão, Google, Apple e ambiente QA local
│   │   ├── Sincronizacao/             # Repositório, coordenação e foto sincronizável
│   │   ├── Mapas/                     # URLs e destinos
│   │   └── Midia/                     # Reprodução de abertura
│   ├── Funcionalidades/               # Telas agrupadas por fluxo
│   ├── Interface/                     # Componentes, tema e apoio ao mapa
│   └── Recursos/                      # Catálogo, assets, vídeo, PDF e manifesto
├── ExploreRecifeTests/                # Swift Testing
├── Configuracao/                      # Info.plist, entitlement e exemplo Firebase
├── Scripts/                          # Apoio à configuração e validação documental
├── Infraestrutura/Firebase/           # Regras, índices e testes emulados
├── SiteApoisVamo/                     # Conteúdo e gerador do site público
├── Distribuicao/                      # Metadados, capturas, scripts e inventários
├── Validacao/Evidencias/              # Evidências locais de fluxos
└── docs/                             # Gestão, histórico, arquitetura e evidências
```

```mermaid
flowchart LR
    APP[ExploreRecifeApp] --> GUIA[Guia]
    GUIA --> TELAS[Funcionalidades SwiftUI]
    GUIA --> CONTA[SessaoConta]
    GUIA --> BANCO[BancoLocal]
    CONTA --> AUTH[Firebase Auth / Google / Apple]
    CONTA --> PERFIL[SessaoPerfil]
    PERFIL --> BANCO
    BANCO --> SQLITE[(SwiftData / SQLite)]
    CONTA --> SYNC[SincronizadorConta]
    SYNC --> REPO[RepositorioDadosPessoais]
    REPO --> FIRESTORE[(Firestore - liberação desligada)]
    TELAS --> MAPAS[RotaLugar / MapKit / links externos]
    GUIA --> CATALOGO[Recursos locais do bundle]
```

Referências: [arquitetura existente](ARQUITETURA.md), [visão técnica consolidada](docs/arquitetura/ARQUITETURA_E_DADOS.md) e [decisões arquiteturais](docs/arquitetura/DECISOES.md).

<a id="dados"></a>
## 8. Banco local, autenticação e modelo de dados

### Firebase não é SQLite

**Firebase Authentication** comprova a identidade e administra a conta. **SwiftData/SQLite** guarda os dados pessoais do guia neste aparelho. Salvar uma senha no banco local não foi adotado como alternativa ao Firebase. Tokens/credenciais de sessão são gerenciados pelos SDKs/Keychain; o app não grava a senha no SQLite.

| Tipo | Conteúdo / identificação |
| --- | --- |
| `UsuarioConta` | Representação da identidade autenticada: UID, nome, e-mail e URL de avatar quando disponível. |
| `PerfilLocal` | `usuarioID` único, nome, e-mail, foto e dados complementares codificados. |
| `CadernoLocal` | `id` único, favoritos e avaliações codificadas em `Data`. |
| `EstadoSincronizacaoLocal` | `usuarioID`, base de comparação, versão local, pendência e preferência de sincronização. |
| `DadosPerfil` | Nome, cidade, visitas, roteiros e interesses, serializados no perfil. |
| `RoteiroPerfil` | UUID, nome e lista ordenada de IDs de lugares. |
| `Lugar` / `Foto` | Catálogo de consulta e referências de imagens/ilustrações; não são dados pessoais compartilhados. |

O caminho local é `Application Support/ApoisVamoRecife/ApoisVamoRecife.sqlite`, dentro do sandbox. CloudKit permanece desativado. Favoritos/avaliações usam `conta:<UID>`; visitante e legado possuem identificadores separados.

**Proteção entre contas:** a mudança de sessão troca o caderno de forma síncrona, limpa/recarrega estado e recria navegação pessoal. O editor captura o UID de abertura. Respostas antigas de sincronização são descartadas após mudança de sessão. Gravações passam pela persistência antes de atualizar a interface.

**Legado:** registros antigos compartilhados (`dispositivo` e cópias anteriores de UserDefaults) não têm autoria confiável. Foram preservados separadamente, sem entrega automática à conta que fizer login depois.

**Reinstalação:** o teste mostrou que o Keychain pode preservar a sessão, enquanto o SQLite é removido. Com a nuvem desligada, entrar novamente não restaura favoritos, notas, roteiros e visitas apagados com o app. Backups do sistema precisam de validação própria.

**Exclusão:** confirmação e reautenticação precedem a remoção no Firebase. Apple/Google têm revogação correspondente. Após confirmação remota, o app apaga os registros locais daquele UID; outras contas e visitante são preservados. Falha de limpeza local gera pendência para nova tentativa. Cópias em outro aparelho offline e arquivos já exportados não podem ser prometidos como apagados imediatamente.

<a id="sincronizacao"></a>
## 9. Sincronização e regras de acesso

O escopo foi definido para uma **cópia privada por conta**, não para uma comunidade de avaliações:

- perfil, cidade/interesses, foto otimizada, favoritos, notas/comentários, roteiros e visitas;
- um documento em `usuarios/{uid}`, com conteúdo serializado e controle de revisão;
- fila persistida no SQLite e cache Firestore somente em memória;
- combinação de alterações independentes, com política documentada para conflitos;
- descarte de respostas antigas e preservação de edições feitas durante um envio;
- foto limitada a 200.000 bytes e payload validado com limite de tamanho;
- controles de propriedade, verificação de e-mail, tipos, tamanho e revisão nas regras;
- barreira técnica de exclusão para impedir a reintrodução de conteúdo por outro aparelho.

**Estado atual:** `ExploreRecife/Recursos/Dados/SincronizacaoNuvem.json` contém `habilitada: false`. Não há regra publicada, TTL implantado ou autorização de faturamento feita nesta etapa. A tela de sincronização fica condicionada à liberação global.

Quando o recurso for liberado, também dependerá da opção do usuário por conta/aparelho. Primeira importação combina itens existentes e, em conflito inicial, mantém o item da nuvem; depois são combinadas diferenças, com prevalência da última sincronização aceita no mesmo item. Não é edição colaborativa em tempo real.

A barreira de exclusão mantém apenas metadados técnicos e expiração aproximada de 48 horas. TTL é assíncrono e depende da implantação/condições do serviço; não há promessa de remoção exata em 48 horas. Exclusões administrativas feitas fora do app requerem tratamento administrativo correspondente.

**Não basta mudar o JSON para `true`.** Antes, seguir o [guia de implantação](Infraestrutura/Firebase/README.md), conferir custos/retenção, publicar regras/índices, testar duas contas/dois aparelhos, falhas de rede e exclusão, e revisar a política.

<a id="conteudo"></a>
## 10. Conteúdo, fotos, PDF e rotas

### Curadoria e imagens

O catálogo é uma seleção editorial local em `Lugares.json`. Fontes incluem páginas públicas dos locais, Visit Recife, canais culturais e referências gastronômicas indicadas durante o trabalho. Não existe um robô ativo que monitore Instagram ou mantenha automaticamente os eventos e horários.

Há **143 referências de imagem/ilustração** no snapshot. Algumas fichas têm várias fotografias; outras têm uma imagem ou capa ilustrada. A solicitação de quatro fotografias reais específicas por lugar **ainda não está completa no catálogo inteiro**. A descrição da loja evita prometer cobertura fotográfica que não foi entregue.

O destaque da home alterna lugares/categorias e mantém os carrosséis de imagens, sem player de reprodução manual. As fotos apresentadas precisam corresponder ao local e não devem usar peças com texto promocional como substituto de fotografia do estabelecimento.

### Guia PDF e vídeo

`Recursos/Documentos/GuiaRecife.pdf` é aberto nas fichas pertinentes. A evolução incluiu o ajuste solicitado das páginas iniciais. Conferir a associação `page`, a edição do arquivo e a prancha correspondente antes de alterar o catálogo; não presumir numeração de outra edição.

`Recursos/Videos/Abertura.mp4` precede o onboarding. O visual de abertura foi ajustado para o azul do vídeo e o fluxo trata término/falha. O vídeo e o PDF são recursos locais, sujeitos à conferência de direitos antes de distribuição.

### Mapas e rotas

`RotaLugar` monta URLs HTTPS universais. O Google pode abrir no navegador quando seu aplicativo não estiver instalado. Apple usa o formato atual em sistemas compatíveis e mantém formato legado para versões anteriores.

- Origem tratada pelo serviço de mapas; o app não pede GPS preciso.
- Coordenadas válidas para destinos definidos; nome/endereço para pontos aproximados.
- Parque das Esculturas encaminha ao **embarque no Marco Zero**, não ao ponto no molhe.
- Caracteres especiais, parâmetros vazios, tamanho de URL e coordenadas inválidas têm tratamento.
- Um link bem formado ou um mapa aberto não certifica a entrada física do estabelecimento.

Detalhamento e limites: [VALIDACAO_ROTAS.md](VALIDACAO_ROTAS.md).

<a id="privacidade"></a>
## 11. Privacidade, segurança e direitos

### Política e suporte

- [Site público](https://apoisvamo-recife.cottonalto9.chatgpt.site/)
- [Política de privacidade](https://apoisvamo-recife.cottonalto9.chatgpt.site/privacidade/)
- [Suporte](https://apoisvamo-recife.cottonalto9.chatgpt.site/suporte/)

A publicação ocorreu em 30/12/2026. O conteúdo também está no bundle em `InformacoesInstitucionais.json`. Fontes e gerador do site: [SiteApoisVamo](SiteApoisVamo/README.md). Atualizações precisam manter site e cópia offline coerentes.

A política explica conta, dados locais, sincronização condicional, exclusão, fornecedores e informações técnicas de conexão. Não há anúncios, Google Analytics ou Crashlytics integrados como funcionalidades do app, mas os SDKs de autenticação podem tratar diagnósticos e identificadores próprios. **Não é correto marcar “não coletamos dados” no App Store Connect.**

O Archive técnico contém 31 manifestos, incluindo o do app. UserDefaults usa razão CA92.1; o manifesto do app declara nome, e-mail e UID para funcionalidade, sem tracking. Os fornecedores têm declarações adicionais. O questionário de App Privacy precisa ser reconciliado com uso, SDKs e configurações reais; ainda não foi registrado na loja.

Publicar uma política não equivale a certificar conformidade integral com LGPD. Atendimento de direitos, operação do e-mail, contratos/transferências e retenção precisam continuar sob responsabilidade do mantenedor. Não enviar senhas, tokens ou links de autenticação ao suporte ou a issues públicas. Ver [SECURITY.md](SECURITY.md).

### Direitos dos materiais

O inventário classifica **referências**, não fotos únicas nem autorizações comprovadas:

| Situação declarada | Referências |
| --- | ---: |
| Licença aberta declarada: conferir procedência e condições | 32 |
| Licença não comprovada | 30 |
| Autorização ou substituição pendente | 43 |
| Ilustração declarada no catálogo | 38 |
| **Total** | **143** |

Portanto, **73 referências exigem autorização/substituição ou comprovação de licença**, além da revisão das condições das demais. O PDF, o vídeo e o logo também precisam de comprovação apropriada. Remover uma indicação de direitos reservados da interface não concede licença. Os materiais foram mantidos; não foram inventadas permissões nem enviados contatos aos titulares.

Referências: [inventário](Distribuicao/Direitos/inventario-imagens.csv), [pendências de autorização](Distribuicao/Direitos/autorizacoes-pendentes.csv), [orientações de direitos](Distribuicao/Direitos/PENDENCIAS.md), [fontes históricas](FONTES.md) e [App Privacy](Distribuicao/PRIVACIDADE_APP_STORE.md).

<a id="instalacao"></a>
## 12. Instalação e configuração

### Pré-requisitos

- macOS e Xcode compatíveis com os SDKs/dependências; referência validada: Xcode 27.2.
- Simulador de iPhone ou aparelho com iOS 17+.
- Acesso ao projeto Firebase correspondente para obter a configuração cliente e habilitar provedores.
- Node compatível com o lockfile para testes dos emuladores; Java 25+ para o emulador Firestore da ferramenta fixada.
- Conta Apple Developer paga apenas quando retomar assinatura/distribuição e configuração Apple correspondente.

### Clonar e executar

```sh
git clone --branch develop https://github.com/ItaloRochaj/apoisvamorecife_ios.git
cd apoisvamorecife_ios
open ExploreRecife.xcodeproj
```

1. Obter o `GoogleService-Info.plist` real no Firebase, para o Bundle ID correto.
2. Aplicar a configuração pelo script existente:

```sh
python3 Scripts/configurar_firebase.py '/caminho/GoogleService-Info.plist'
```

3. Conferir o retorno Google em `Configuracao/Info.plist` e os provedores habilitados. Não inventar `CLIENT_ID`/`REVERSED_CLIENT_ID`.
4. Aguardar resolução Swift Package Manager. Selecionar `ExploreRecife` e um simulador de iPhone. Executar com **⌘R**.
5. Utilizar contas descartáveis para testes, com endereço autorizado para mensagens reais. Não usar contas pessoais para exclusão/reinstalação.

O arquivo real de Firebase é **configuração específica do ambiente e fica ignorado pelo Git**, preservado localmente. O [exemplo de estrutura](Configuracao/GoogleService-Info.example.plist) não é configuração funcional nem credencial administrativa e não deve ser usado em produção. A configuração cliente não autoriza publicar regras ou administrar usuários. Chaves `.p8`, service accounts, certificados privados e senhas nunca devem entrar no repositório.

Guia completo: [FIREBASE.md](FIREBASE.md) e [operação/configuração](docs/operacao/EXECUCAO_E_CONFIGURACAO.md).

<a id="testes"></a>
## 13. Testes, evidências e limites da validação

| Verificação | Evidência registrada | Limite |
| --- | --- | --- |
| Swift Testing | 11/11 aprovados em 31/12 | Lógica, persistência, migração, foto, sincronização e isolamento; não certifica provedores externos. |
| Regras Firestore | 12 cenários aprovados no emulador | Não prova publicação ou configuração do projeto real. |
| Firebase Auth local | 8 cenários + agrupador = 9 testes | Códigos locais; não entrega e-mails nem comprova OAuth Apple/Google real. |
| UI em simulador descartável | Cadastro, bloqueio até confirmação, reset, troca, exclusão e dados separados | Conta fictícia e Auth Emulator; sem dados pessoais. |
| Reinstalação | Sessão B preservada; favoritos/notas zerados após remover SQLite | Não valida backup/restauração no iPhone real. |
| Serviço indisponível | Edição local funcionou; login mostrou erro de conexão; retorno preservou dados | Auth desligado; **não foi modo avião completo**. |
| Rotas | 88 × 3 formatos = 264 URLs | Conferência técnica não garante localização da entrada física. |
| Archive | Release de iPhone gerado sem assinatura | Não é um IPA distribuível nem aprovação da Apple. |
| Preflight local | Textos, ícone, Firebase, recursos, manifestos e cinco screenshots aprovados | Apple Validate App/App Review permanecem externos. |

### Repetir testes

No Xcode: **Product → Test** no esquema `ExploreRecife`. Usar destino descartável e configuração cliente válida; não instalar testes sobre dados pessoais.

Para regras e Auth, seguir o guia do emulador e parar instâncias que usem as mesmas portas antes de iniciar:

```sh
cd Infraestrutura/Firebase
npm ci
npm run test:rules
npm run test:auth
```

Para conferir os materiais locais, após gerar o Archive técnico no ambiente de trabalho:

```sh
python3 Distribuicao/verificar_pre_envio.py
```

Os testes emulados usam projetos `demo-`, não o projeto real. O modo Debug `APV_QA_AUTH_EMULATOR=1` só funciona no simulador. `APV_QA_SCREENSHOTS=1` remove apenas a etiqueta de diagnóstico da captura; não muda autenticação ou funcionalidades e não é ativado em Release. Não há modo oculto para passar pela revisão da Apple.

Evidências versionadas: [preflight](docs/evidencias/2026-12-31/preflight.json), [manifestos](docs/evidencias/2026-12-31/manifestos-sdk.json), [testes Swift](docs/evidencias/2026-12-31/testes-swift-31dez.txt), [UI/contas](Validacao/Evidencias/2026-12-30) e [registro completo](VALIDACAO_FLUXOS.md).

<a id="distribuicao"></a>
## 14. Archive, TestFlight e App Store

### Preparado localmente

- Archive técnico `Release`, iPhone, versão 1.2 (2), **sem assinatura**.
- Manifesto de privacidade do app e declaração de criptografia correspondente à implementação atual.
- Cinco JPEGs nativos 1206×2622, sem transparência/edição, com dados fictícios.
- Nome, subtítulo, descrição fiel, palavras-chave, texto promocional, novidades e categorias propostas.
- URLs públicas de suporte/privacidade e instruções em inglês para App Review.
- Proposta conservadora para o questionário etário: referências frequentes a álcool; a nota final é da loja, não foi emitida nesta preparação.
- Scripts para preflight, preparação futura de conta de revisão e validação/envio de Archive assinado.

### Adiado expressamente pelo responsável

1. Apple Developer Program, equipe, certificado/provisionamento e configuração correspondente.
2. Conta **real** de revisão com e-mail confirmado e telefone de contato.
3. Registro do aplicativo e dos materiais no App Store Connect.
4. Novo Archive assinado, validação de distribuição, upload/processamento e distribuição pelo TestFlight.

A tentativa de validação de distribuição parou com **`No Team Found in Archive`**. Nenhum upload, convite a testador, link público de TestFlight ou envio para App Review foi concluído. A conta do Auth Emulator não funciona como conta de revisão da Apple. Os scripts não foram usados para criar uma conta real e recusam Archive sem assinatura antes de iniciar o envio.

O Archive, `.xcresult`, caches e ZIPs são artefatos locais regeneráveis e não entram no Git. Os materiais-fonte e relatórios selecionados estão versionados. Não existe release/tag publicada para representar uma aprovação ainda inexistente.

Consultar [guia de distribuição](Distribuicao/README.md), [estado final local](Distribuicao/STATUS.md), [metadados](Distribuicao/Metadados), [classificação proposta](Distribuicao/CLASSIFICACAO_ETARIA.md) e [revisão](Distribuicao/REVISAO.md).

<a id="pendencias"></a>
## 15. Pendências e critérios de conclusão

**Legenda:** concluído localmente = implementado/verificado no escopo informado; pendente = falta evidência; adiado = decisão explícita do responsável; futuro = ideia fora da entrega atual.

| ID | Prioridade | Pendência | Critério para concluir |
| --- | --- | --- | --- |
| PUB-01 | P0 | Apple Developer/assinatura — adiado | Equipe paga configurada, capability Apple, certificado/profile e Archive assinado validado. |
| PUB-02 | P0 | Conta real de revisão/telefone — adiado | E-mail controlado, confirmado, senha exclusiva e login no build distribuído; contato preenchido. |
| PUB-03 | P0 | App Store Connect/TestFlight — adiado | Registro, metadados, privacidade, classificação, build processado e distribuição comprovados. |
| CON-01 | P0 | Direitos de imagens, PDF, vídeo e marca | Documentos/condições dos titulares ou substituição autorizada; créditos/licenças cumpridos. |
| QA-01 | P0 | Google/Apple reais e e-mails | Login/cancelamento, confirmação, reset e exclusão/revogação com contas descartáveis reais. |
| QA-02 | P1 | iPhone físico, modo avião, reinstalação e rotas | Cenários completos registrados, incluindo localização negada e Google Maps instalado/ausente. |
| PRIV-01 | P0 | App Privacy e questionário etário finais | Reconciliar SDKs/escopos, inspecionar imagens artísticas, registrar respostas reais e revisar política. |
| SYNC-01 | P1 | Implantar e validar nuvem | Firestore/regras/índices/TTL/custos, duas contas/aparelhos e exclusão; só depois liberar o JSON. |
| CON-02 | P1 | Quatro fotos reais por lugar e atualização editorial | Cobertura específica e licenciada; ausência de peças com texto e endereços/horários conferidos. |
| UX-01 | P1 | Acessibilidade e compatibilidade ampliada | VoiceOver, Dynamic Type, contraste, modo escuro e tamanhos alvo verificados com evidências. |
| OP-01 | P1 | Operação do suporte e manutenção | Canal de contato atendido, rotina de correções, dependências, incidentes e política de backup definida. |
| PROD-01 | P1 | Login obrigatório na consulta do guia | Avaliação de aderência na revisão; decisão atual do responsável preservada, sem promessa de aprovação. |
| CI-01 | P2 | Automação remota de integração | Runner/configuração e credenciais definidos; não há badge ou pipeline verde inventado. |
| MON-01 | Futuro | Monetização | Modelo aprovado, integrações e regras de loja/privacidade reavaliadas antes de anunciar. |

O plano original em dez itens e seus estados estão em [pendências e plano de entrega](docs/gestao/PENDENCIAS_E_ENTREGA.md). Há dependências externas que não podem ser resolvidas inventando certificado, credencial ou licença. O produto **não está certificado como pronto para publicação irrestrita**.

<a id="monetizacao"></a>
## 16. Monetização e evolução futura

Foram discutidas possibilidades, mas nenhuma foi integrada à versão atual:

- patrocínio editorial identificado e parcerias com estabelecimentos;
- publicidade, com revisão de SDKs, dados, consentimentos e eventual tracking;
- recursos digitais premium, com análise do modelo de compra aplicável na Apple;
- conteúdo/roteiros adicionais e parcerias comerciais, com transparência sobre critérios editoriais.

Não há checkout, assinatura, IAP, anúncios pagos ativos, comissão, reserva ou venda de ingressos implementados. O preço de download também não foi configurado no App Store Connect. Não adicionar promessas de monetização, reserva, recomendações personalizadas por IA, notificações ou conteúdo em tempo real à descrição até existir entrega e validação correspondentes.

Detalhamento de escopo e evolução: [produto](docs/produto/ESCOPO_E_FLUXOS.md) e [pendências](docs/gestao/PENDENCIAS_E_ENTREGA.md).

<a id="repositorio"></a>
## 17. Repositório, branches e contribuição

- `origin`: `https://github.com/ItaloRochaj/apoisvamorecife_ios.git`.
- `develop`: branch criada para integrar o snapshot e a documentação atual.
- Branches de trabalho recomendadas: `feature/...`, `fix/...`, `docs/...`, abertas a partir de `develop`.
- Uma futura branch estável/release depende de decisão e critérios de entrega. Não considerar `develop` como produto publicado.
- O primeiro histórico Git documenta o snapshot disponível. Etapas anteriores estão na linha do tempo; não foram fabricados commits antigos.

```sh
git switch develop
git pull --ff-only origin develop
git switch -c docs/atualizar-documentacao
```

Antes de integrar: revisar escopo, testar o que mudou, atualizar os documentos afetados e conferir dados/credenciais. Dependências Node/Swift ficam descritas nos respectivos manifests/lockfiles; caches e binários gerados ficam fora do histórico.

O site possui metadados Git locais independentes usados na publicação anterior. Eles são preservados localmente e excluídos do repositório principal; os arquivos portáveis do site são versionados como arquivos normais, não como um submódulo dependente de um remoto privado do publicador.

Ver [CONTRIBUTING.md](CONTRIBUTING.md). O repositório **não recebeu uma licença open source genérica**: a disponibilização do código não elimina direitos do autor nem as licenças próprias de imagens/PDF/SDKs.

<a id="documentacao"></a>
## 18. Índice completo da documentação

O [portal documental](docs/README.md) reúne documentos originais e consolidados, classificados por fase, finalidade e autoridade. A cópia do README anterior foi preservada como documento histórico, não como nova fonte de requisitos.

| Tema | Documentos |
| --- | --- |
| Evolução e solicitações | [Linha do tempo](docs/historico/LINHA_DO_TEMPO.md), [rastreabilidade](docs/historico/REQUISITOS_E_EVOLUCAO.md), [CHANGELOG](CHANGELOG.md), [README anterior](docs/historico/README-estado-anterior.md) |
| Produto | [Escopo, telas, fluxos e limites](docs/produto/ESCOPO_E_FLUXOS.md) |
| Arquitetura | [Original](ARQUITETURA.md), [consolidada e dados](docs/arquitetura/ARQUITETURA_E_DADOS.md), [decisões](docs/arquitetura/DECISOES.md) |
| Autenticação/configuração | [FIREBASE.md](FIREBASE.md), [execução](docs/operacao/EXECUCAO_E_CONFIGURACAO.md), [exemplo cliente](Configuracao/GoogleService-Info.example.plist) |
| Nuvem e segurança | [Infraestrutura Firebase](Infraestrutura/Firebase/README.md), [regras](Infraestrutura/Firebase/firestore.rules), [índices/TTL](Infraestrutura/Firebase/firestore.indexes.json), [SECURITY](SECURITY.md) |
| Qualidade | [Estratégia/evidências](docs/qualidade/VALIDACAO_E_EVIDENCIAS.md), [fluxos](VALIDACAO_FLUXOS.md), [rotas](VALIDACAO_ROTAS.md), [evidências versionadas](docs/evidencias/2026-12-31) |
| Site e documentos institucionais | [Site](SiteApoisVamo/README.md), [conteúdo publicado](SiteApoisVamo/conteudo.json), [cópia do app](ExploreRecife/Recursos/Dados/InformacoesInstitucionais.json) |
| Distribuição | [Guia](Distribuicao/README.md), [STATUS](Distribuicao/STATUS.md), [STATUS JSON](Distribuicao/STATUS.json), [metadados](Distribuicao/Metadados) |
| Revisão e privacidade da loja | [Revisão](Distribuicao/REVISAO.md), [App Privacy](Distribuicao/PRIVACIDADE_APP_STORE.md), [classificação proposta](Distribuicao/CLASSIFICACAO_ETARIA.md) |
| Screenshots | [Instruções](Distribuicao/Screenshots/README.md), [capturas](Distribuicao/Screenshots/iPhone18Pro), [manifesto](Distribuicao/Screenshots/iPhone18Pro/manifest.json) |
| Direitos e fontes | [FONTES](FONTES.md), [pendências](Distribuicao/Direitos/PENDENCIAS.md), [inventário](Distribuicao/Direitos/inventario-imagens.csv), [autorizações pendentes](Distribuicao/Direitos/autorizacoes-pendentes.csv), [resumo](Distribuicao/Direitos/resumo.json) |
| Gestão | [Plano/pendências](docs/gestao/PENDENCIAS_E_ENTREGA.md), [contribuição](CONTRIBUTING.md) |

<a id="faq"></a>
## 19. Perguntas frequentes

**Por que preciso do Firebase se já existe SQLite?**
Firebase Authentication determina a identidade. SQLite guarda os dados pessoais do guia no dispositivo. O app não implementa autenticação local independente nem armazena a senha em texto no banco.

**Por que não há confirmação de quatro dígitos?**
A estratégia atual é o link de confirmação do Firebase. OTP/MFA próprio não foi implementado e não deve ser anunciado como existente.

**Por que meus favoritos não voltam depois de reinstalar ou em outro aparelho?**
A sincronização permanece desativada. O banco é local, e a sessão preservada no Keychain não é backup dos dados pessoais.

**O usuário pode consultar sem conta?**
O link foi removido a pedido do responsável. O modelo interno de visitante/legado não significa que há acesso público na interface. A adequação da exigência de login ainda precisa de avaliação na revisão da loja.

**Minhas estrelas aparecem para outras pessoas?**
Não. São anotações pessoais, sem médias ou publicação de comentários para terceiros.

**Todos os lugares têm quatro fotos reais e licenciadas?**
Não. Há fotografias múltiplas, imagens únicas e ilustrações; cobertura e direitos permanecem no backlog.

**O PDF e as imagens estão liberados porque estão no app ou num site público?**
A inclusão e a remoção de rótulos não comprovam licença. Consulte o inventário e obtenha evidências das autorizações/condições.

**Já posso baixar pelo TestFlight?**
Não. O Archive atual é técnico e sem assinatura; conta Apple, registro e distribuição foram adiados. O material local não equivale a um app aprovado ou enviado à loja.

**O site de suporte publicado significa que o app foi publicado?**
Não. São entregas independentes. O site público está disponível; o binário segue sem distribuição.

**Onde consultar o que falta fazer?**
Na tabela de pendências deste README e no [plano de entrega](docs/gestao/PENDENCIAS_E_ENTREGA.md), sempre conferindo a evidência e o critério de conclusão.
