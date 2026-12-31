# Verificação de rotas — ApoisVamo Recife

Data da amostragem visual: 27/12/2026.

## Atualização técnica em 30/12/2026

O catálogo atual contém 88 lugares. A construção de 264 URLs foi reconferida com o código real de `RotaLugar`: 88 links Google Maps, 88 Apple no formato atual e 88 Apple no formato legado. Os links resultaram em HTTPS, domínio esperado e destino preenchido. A abertura visual abaixo continua sendo a amostragem de 27/12; não houve uma nova navegação física em todos os locais. Os números de 80 lugares e 240 links nas seções históricas abaixo descrevem o catálogo daquela data.

## Rodada de autenticação em 30/12/2026

No simulador descartável iPhone 18 Pro/iOS 27.2, o botão abriu Apple Mapas. As telas iniciais de permissões/configuração do aplicativo externo interferiram na conferência, então não foi atestado um novo trajeto nesta rodada. Google Maps web não foi repetido; Google Maps instalado e navegação física continuam pendentes. Isso não altera o resultado técnico dos 264 URLs nem amplia a amostragem visual aprovada de 27/12.

## Verificações concluídas

- Compilação do projeto pelo Xcode: aprovada.
- Catálogo: 80 IDs únicos, nomes e endereços preenchidos; coordenadas finitas e dentro da região do Recife. Isso verifica consistência dos dados, sem certificar o acesso físico de cada estabelecimento.
- Construção real dos URLs de `RotaLugar`: 240 combinações aprovadas: 80 no Google, 80 no Apple com formato atual e 80 no Apple com formato legado.
- Google: URL HTTPS universal, caminho `/maps/dir/`, `api=1` e destino correto segundo o catálogo.
- Apple: URL HTTPS `/directions?destination=…` no iOS 18.4 ou posterior; formato `daddr` mantido para iOS 17 até 18.3. Os dois formatos foram conferidos nos 80 lugares.
- Origem: não é imposta pelo app. O serviço de mapas usa a localização disponível ou permite informar uma origem.
- Destinos aproximados: usam nome e endereço completo, em vez da coordenada aproximada.
- Parque das Esculturas: a rota usa o embarque do Marco Zero, separado do ponto do parque no molhe; o aviso da travessia foi preservado.
- Codificação: acentos e caracteres `+`, `&` e `#` preservados.
- Dados de rota especial malformados ou fora dos limites são rejeitados. Endereço vazio e URLs excessivamente longos são rejeitados; coordenadas comuns inválidas permitem busca por nome/endereço.
- Falha ao abrir: alerta permite copiar o endereço. Preferência de mapa desconhecida volta a perguntar qual serviço usar.

## Verificação visual no simulador

Simulador iPhone 18 Pro, iOS 27.2:

- Google Maps sem o app instalado: aprovado. O botão do Paço do Frevo abriu o Safari/Google Maps web com o destino `-8.0614720,-34.8715970` e uma rota de 28 minutos / 12,9 km no momento da conferência. Duração e distância variam com origem e condições.
- Apple Mapas: aprovado no formato unificado. O destino do Paço do Frevo foi reconhecido. Como o simulador não fornecia localização atual ao Mapas, foi escolhida manualmente a origem Marco Zero; o serviço calculou 3 minutos / 500 metros. O carregamento inicial demorou cerca de 15 segundos. A duplicação visual observada durante a resolução do formato anterior era transitória, não uma parada duplicada persistente. O app usa agora o formato atual nos sistemas compatíveis.

- Parque das Esculturas: aprovado. O aviso de travessia foi exibido; com o trajeto anterior encerrado no Mapas, abriu um único destino `-8.063168,-34.870812`, correspondente ao embarque do Marco Zero. O destino do molhe `-8.063972,-34.869173` não foi usado para a rota.
- Estado do aplicativo externo: com um trajeto já ativo, o Apple Mapas preservou o trajeto anterior e incorporou o novo destino. Após encerrar o trajeto anterior, exibiu só o destino solicitado. Esse comportamento da interface do Mapas deve ser considerado na conferência em aparelho físico.
- Limites: a navegação visual foi conferida por amostragem (Paço do Frevo e Parque das Esculturas), no Apple Mapas e no Google Maps web. O aplicativo Google Maps instalado e um iPhone físico não foram conferidos. Os 240 URLs foram validados automaticamente; isso não certifica todas as entradas físicas nem a disponibilidade de rotas dos serviços externos.

## Destinos aproximados que exigem conferência da entrada

Um link válido e um aplicativo aberto não comprovam que a rota chega à entrada correta. Estes registros já estavam sinalizados como aproximados no catálogo:

| Lugar | Endereço usado na busca |
| --- | --- |
| Núcleo de Cultura Afro-Brasileira | Pátio de São Pedro, s/n, Santo Antônio, Recife, PE |
| Memorial da Medicina de Pernambuco | Rua Amauri de Medeiros, 206, Derby, Recife, PE |
| Museu do Porto do Recife | Praça da Comunidade Luso Brasileira, 70, Recife Antigo, Recife, PE |
| Museu de Ciências Naturais do Parque Dois Irmãos | Praça Farias Neves, s/n, Dois Irmãos, Recife, PE |
| Museu Universo Compesa | Av. Dr. Jayme da Fonte, Santo Amaro, Recife, PE |
| Museu Palácio Joaquim Nabuco | Rua da Aurora, 631, Boa Vista, Recife, PE |
| Memorial da Democracia de Pernambuco | Estr. do Arraial, 3259, Casa Amarela, Recife, PE |
| Palácio do Comércio de Pernambuco | Praça Rio Branco, 18, Recife Antigo, Recife, PE |
| Museu do IMIP | Rua dos Coelhos, 300, Boa Vista, Recife, PE |
| Galeria Marco Zero | Av. Domingos Ferreira, 3393, Boa Viagem, Recife, PE |
| Maumau | Rua Nicarágua, 173, Espinheiro, Recife, PE |
| Downtown Pub | Rua Conselheiro Portela, 560, Espinheiro, Recife, PE |

## Antes da publicação

Conferir em iPhone físico com localização no Recife: abertura nos dois aplicativos instalados, Google Maps ausente com retorno ao navegador, origem manual com localização indisponível, entrada dos destinos aproximados e embarque do Parque das Esculturas. A disponibilidade de rotas, trânsito, travessias e o reconhecimento de endereços dependem dos serviços externos e das condições locais.

## Referências

- [Google Maps URLs](https://developers.google.com/maps/documentation/urls/get-started)
- [Apple Maps URLs](https://developer.apple.com/documentation/mapkit/unified-map-urls)
