# Histórico de evolução

Este registro distingue evolução funcional reconstituída de releases distribuídas. Não foram criadas tags ou datas de publicação retroativas. O app não foi enviado ao TestFlight/App Store até o estado documentado.

## Não publicado — preparação 1.2 (2)

### Consolidação em 31/12/2026

- Snapshot do projeto associado ao repositório informado e branch develop.
- README detalhado, portal, cronologia, rastreabilidade, arquitetura/dados, decisões, operação, qualidade e plano de entrega.
- Documentos anteriores preservados e evidências selecionadas versionadas.
- Regras de higiene Git, exemplo estrutural de Firebase e documentação de contribuição/segurança.
- Cinco JPEGs nativos de telas reais: home, categoria, ficha, favoritos e mapa.
- Preflight local aprovado e 11 testes Swift novamente aprovados na rodada de 31/12.
- Etapas Apple Developer, conta real/telefone e App Store Connect/TestFlight adiadas pelo responsável.

### Implementação e QA em 30–31/12/2026

- Isolamento por UID de favoritos, avaliações e perfil; proteção contra editores/respostas antigos.
- Ciclo de confirmação, recuperação e exclusão com reautenticação/revogação preparado.
- Site público de privacidade/suporte, integração nativa e conteúdo offline.
- Código de sincronização privada, fila SQLite, combinação de alterações, limites e barreira de exclusão.
- Regras/índices/TTL preparados, sem implantação real e com liberação global falsa.
- Testes locais de conta, reinstalação e indisponibilidade do Auth; limites de emulação registrados.
- Manifesto de privacidade e Archive técnico Release sem assinatura.
- Inventário de direitos e materiais de revisão/loja preparados; sem autorização automática de conteúdo.

### Evolução anterior, sequência inicial e referências de 26–27/12

- Base do guia e correções SwiftUI; evolução do catálogo e da navegação.
- Login/cadastro, visual próprio, marca ApoisVamo Recife e botões sociais.
- Firebase/Google e persistência SwiftData/SQLite; separação arquitetural de pastas.
- Avatares circulares, upload e ajustes de tamanho.
- Categorias com ícones/cores, imagens/carrosséis e destaques alternados sem player.
- Rotas Apple/Google, destinos aproximados e tratamento do embarque do Parque das Esculturas.
- Vídeo de abertura, onboarding recorrente e atualização do logo/ícone.
- Perfil, roteiros, passaporte/selos, recuperação e retirada de acesso sem conta.

## Pendências para uma release futura

Direitos de materiais; cobertura fotográfica; testes reais de provedores/e-mails/iPhone; acessibilidade; decisões de login; App Privacy/idade finais; assinatura/registro/validação e TestFlight. Nuvem ativa depende de implantação e testes próprios. Monetização não está implementada.

Ver [linha do tempo](docs/historico/LINHA_DO_TEMPO.md) e [backlog](docs/gestao/PENDENCIAS_E_ENTREGA.md) para contexto, estado e critérios de conclusão.
