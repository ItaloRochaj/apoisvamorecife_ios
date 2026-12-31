> Documento histórico preservado antes da consolidação. Texto mantido; links relativos ajustados para esta pasta. Consulte o [README atual](../../README.md) para o estado vigente.

# ApoisVamo Recife

Aplicativo independente em SwiftUI para iPhone, com suporte a iOS 17 ou posterior. A versão 1.2 (build 2 do Archive técnico) contém 88 lugares no Recife: cultura, história, galerias, passeios ao ar livre, restaurantes, bares, pubs e hospedagem. O catálogo, o PDF, as imagens/ilustrações e o vídeo de abertura estão no pacote do app.

## Abrir e executar

1. Abrir ExploreRecife.xcodeproj no Xcode com o SDK e um simulador de iPhone instalados.
2. Escolher o esquema ExploreRecife e um simulador. O Xcode resolve as dependências Swift Package Manager do Firebase e Google Sign-In.
3. Executar com ⌘R. A abertura e o onboarding aparecem a cada inicialização. O app exige conta; uma sessão preservada pode dar acesso à home após o onboarding.
4. O Firebase usa Recursos/GoogleService-Info.plist. O Bundle ID, o cliente Google e o esquema de retorno devem corresponder ao mesmo app. Não alterar o identificador apenas para configurar assinatura sem rever também esses dados.
5. Para aparelho/distribuição, configurar Signing & Capabilities com a equipe adequada. Apple Sign-In também depende das configurações Apple Developer e Firebase. Não existe certificado de distribuição embutido no repositório.

## Funcionalidades atuais

- Explorar: busca, categorias, filtros e destaques alternados entre lugares do catálogo.
- Fichas: imagens ou ilustrações, informação de visitação, endereço, links, favorito e avaliação pessoal.
- Mapa: pontos do catálogo e abertura de rotas no Apple Mapas ou Google Maps. O app não solicita localização precisa; a origem é tratada pelo serviço externo.
- Eventos: links para agenda da cidade e canais culturais; não há programação interna atualizada em tempo real.
- Perfil: foto selecionada pelo usuário, roteiros, passaporte/visitas, exportação dos dados locais, preferências, recuperação de senha e exclusão de conta.
- Autenticação: implementação Firebase por e-mail/senha, Google e Apple. Cadastro por e-mail exige confirmação. A recuperação utiliza link enviado por e-mail. Os testes reais pendentes estão documentados; compilação não comprova configuração dos provedores.

As notas e comentários são privados; não são avaliações públicas nem médias de outros usuários. Os roteiros são planejamentos pessoais, sem navegação própria ou otimização automática de trajeto. O guia em PDF permanece nas fichas pertinentes.

## Persistência e sincronização

A identidade é administrada por Firebase Authentication; credenciais de sessão são gerenciadas pelo SDK/Keychain. Senhas não são gravadas pelo app no SQLite. Perfil, foto, favoritos, avaliações, roteiros e visitas usam SwiftData com SQLite e são separados pelo UID. Preferências usam UserDefaults. Registros legados sem autoria ficam separados, sem atribuição automática à conta atual.

O código de sincronização privada com Firestore existe, mas a liberação global em Recursos/Dados/SincronizacaoNuvem.json continua desligada. Esta versão não oferece backup/restauração entre aparelhos dos dados pessoais do guia. Remover o app elimina o armazenamento local; a sessão no Keychain pode permanecer. A implantação e os testes de dois aparelhos precisam ser concluídos antes de liberar a nuvem.

## Estrutura

| Pasta dentro de ExploreRecife | Responsabilidade |
| --- | --- |
| App | Entrada, estado e navegação |
| Dominio/Modelos | Lugares, fotos, conta, perfil e dados sincronizáveis |
| Dados/Persistencia | SwiftData/SQLite e modelos locais |
| Servicos/Autenticacao | Firebase, Google, Apple e sessão |
| Servicos/Sincronizacao | Repositório Firestore, fila e combinação de dados |
| Funcionalidades | Telas agrupadas por fluxo |
| Interface | Componentes visuais e estilos |
| Recursos | Catálogo, informações institucionais, assets, PDF, vídeo e manifesto de privacidade |

Ver [ARQUITETURA.md](../../ARQUITETURA.md) e [Infraestrutura/Firebase/README.md](../../Infraestrutura/Firebase/README.md).

## Validação e preparação de distribuição

- [VALIDACAO_FLUXOS.md](../../VALIDACAO_FLUXOS.md): resultados locais e limites dos testes de cadastro, confirmação, recuperação, contas, reinstalação e conectividade.
- [VALIDACAO_ROTAS.md](../../VALIDACAO_ROTAS.md): construção de 264 URLs para 88 lugares e limites da amostragem visual.
- ExploreRecifeTests: 11 testes Swift Testing aprovados na rodada registrada. Executar Product → Test no esquema ExploreRecife para repetir.
- Infraestrutura/Firebase: suítes locais de regras e autenticação, sem contas reais ou entrega de e-mail externo.
- [Distribuicao/README.md](../../Distribuicao/README.md): Archive Release técnico sem assinatura, screenshots reais, metadados e preparação para TestFlight/App Store. Equipe/certificado, conta real de revisão, telefone e cadastro externo foram adiados pelo responsável. Nada foi enviado ao TestFlight.

## Conteúdo e direitos

As informações são uma seleção editorial e podem mudar. Confirmar horários, valores, acesso e travessias com os locais antes de sair. As licenças declaradas permanecem no catálogo e em [FONTES.md](../../FONTES.md); esse arquivo é um registro de origem, não comprovação de autorização.

Antes de distribuir, encerrar as pendências em [Distribuicao/Direitos/PENDENCIAS.md](../../Distribuicao/Direitos/PENDENCIAS.md), inclusive imagens de terceiros e o PDF. O inventário não concede direitos e não substitui as obrigações de créditos/licenças. A documentação da loja descreve as limitações atuais sem prometer imagens específicas de todos os lugares, sincronização ativa, avaliações públicas ou agenda em tempo real.
