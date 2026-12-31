# Escopo do produto e fluxos

## Objetivo e usuários

Guia independente para moradores/visitantes do Recife encontrarem lugares e organizarem planos pessoais. O catálogo é editorial, local ao bundle; os serviços externos fornecem autenticação, mapas e canais de programação. O app não é um serviço municipal nem um marketplace.

Responsável: Italo Cristovao Regis da Rocha. Contato público: apoisvamorecife@gmail.com. Marca: ApoisVamo Recife; projeto técnico: ExploreRecife.

## Dentro da entrega atual

| Área | Capacidade |
| --- | --- |
| Descoberta | 88 lugares, busca por informações/bairro, categorias e filtros. |
| Apresentação | Destaque alternado entre lugares e carrosséis onde há fotos; capas ilustradas em parte do catálogo. |
| Ficha | Imagens, descrição, horários/preços de referência, endereço e canais do local. |
| Conta | E-mail/senha, código Google/Apple integrado, confirmação por link, recuperação e exclusão. |
| Organização pessoal | Favoritos, uma nota/comentário pessoal por lugar, roteiros, visitas e selos. |
| Perfil | Nome/cidade, seleção de foto, preferências e exportação dos dados locais disponíveis. |
| Mapas | Mapa do catálogo e abertura do destino nos serviços escolhidos. |
| Eventos | Links a agendas/canais externos. |
| Informação institucional | Política e suporte online e no app. |

## Fluxos principais

### Acesso

Vídeo → onboarding em cada inicialização → sessão restaurada ou login. Cadastro por senha cria a conta no Firebase e solicita confirmação. Sem confirmação, a tela exige atualização pelo servidor. Recuperação envia link, sem depender de senha SMTP do proprietário no aplicativo. Google/Apple utilizam o consentimento do respectivo provedor.

### Visitar uma ficha

Explorar/busca/categoria/mapa → ficha → imagens e dados → salvar, anotar, abrir canal externo, consultar PDF quando associado ou Como chegar. O destino sai do catálogo; origem/trânsito/traçado dependem do serviço de mapas.

### Organização pessoal

Salvar lugar → lista de favoritos da conta. Nota/comentário ficam privados. No perfil, criar roteiro por paradas ordenadas e registrar visitas manualmente. Os selos indicam registros do usuário, não confirmação geográfica ou compra de ingresso.

### Troca e exclusão

Sair → estado pessoal e navegação anteriores descartados → entrar em outra conta → carregar dados daquele UID. Excluir → confirmação → reautenticação → exclusão remota de identidade, com tratamento da cópia privada se a nuvem estiver liberada → limpeza local por UID. Falhas intermediárias não devem ser apresentadas como exclusão integral já confirmada.

## Decisões de experiência preservadas

- Login obrigatório, sem link visível de continuar sem conta, conforme decisão do responsável.
- Avatar circular compacto; upload por seletor do sistema.
- Botões Google/Apple compartilhados e em formato arredondado.
- Onboarding sempre reaparece; sessão válida pode evitar novo preenchimento do login.
- Destaque da home alternado sem player de pause/play e setas de reprodução manual.
- Nome/logo do app em login, cadastro e ícone; referência Nubo usada como inspiração de composição, não como identidade.
- Guia PDF mantido nas fichas relacionadas; acesso anterior de destaque/perfil removido.

## Limites importantes

Não há avaliações públicas, chat, rede social, média comunitária, backup em nuvem ativo, notificações/push de eventos, reserva, ingressos, checkout, IAP, publicidade ativa, feed de Instagram, recomendação personalizada por IA ou navegação própria. Os comentários não são conteúdo publicado para outras pessoas.

Não há OTP próprio de quatro dígitos nem MFA desenvolvido pelo app. A estratégia atual é o link Firebase. Não há garantia de quatro fotos reais específicas em todos os lugares nem de horários/preços em tempo real. Não há certificado de conformidade LGPD, direitos de todo conteúdo ou aprovação Apple emitidos nesta preparação.

## Critérios de aceitação do produto

1. A identidade e os dados pessoais devem pertencer à conta atual; uma conta não pode herdar dados de outra.
2. Estado verificado de e-mail vem do servidor; flag local não libera acesso indevido.
3. Falhas de banco/rede devem ser informadas sem apagar automaticamente dados reais.
4. Legado sem autoria não é atribuído ao primeiro usuário que entrar.
5. Dados locais e ausência de sincronização devem ser descritos de forma fiel.
6. Conteúdo de marketing deve corresponder às funções e imagens efetivamente entregues.
7. Antes de distribuição, evidenciar direitos, provedores reais, revisão do conteúdo e cenários de aparelho físico.

## Evolução comercial discutida

Possibilidades: patrocínio editorial identificado, anúncios, recursos digitais premium ou parcerias. Não há decisão comercial implementada. Antes de integrar qualquer modelo, definir produto/preço, regra de compra aplicável, contratos, critérios editoriais e tratamento de dados. SDK de anúncios ou tracking exige reavaliação da privacidade; não assumir que dados de autenticação autorizam publicidade.

O backlog distingue essas possibilidades de falhas que precisam ser resolvidas antes de publicação. Ver [pendências e entrega](../gestao/PENDENCIAS_E_ENTREGA.md).
