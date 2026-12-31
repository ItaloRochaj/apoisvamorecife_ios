# Registro de requisitos e evolução

Registro de solicitações do contexto, agrupado por finalidade. “Implementado” indica código/interface, não aprovação em produção. Datas exatas e provas estão na [linha do tempo](LINHA_DO_TEMPO.md) e nos documentos de validação.

| ID | Solicitação / decisão | Estado atual | Rastreabilidade |
| --- | --- | --- | --- |
| R01 | Corrigir diagnóstico SwiftUI `foregroundStyle` | Base atual evoluída; sem log isolado da primeira correção | Arquivo de domínio Avaliacao e build posterior |
| R02 | Retirar guia da home/perfil, preservar nas fichas | Implementado no fluxo atual | Explorar, Perfil, GuiaPDF |
| R03 | Retirar duas páginas iniciais do PDF | Ajuste histórico solicitado; conferir edição/mapeamento em novas alterações | GuiaRecife.pdf e `page` do catálogo |
| R04 | Criar login e cadastro por nome/e-mail/senha | Implementado e emulado | FormularioConta, Login, Cadastro |
| R05 | Disponibilizar Google/Apple | Código integrado; testes reais completos pendentes | SessaoConta, AutorizacaoApple, FIREBASE.md |
| R06 | Exibir onboarding a cada inicialização | Implementado; sessão pode ser restaurada depois dele | ExploreRecifeApp, BoasVindas |
| R07 | Reproduzir composição da referência visual com marca do app | Implementado; não usa marca Nubo | Componentes de conta e assets |
| R08 | Nome ApoisVamo Recife | Implementado no nome comercial; projeto técnico ExploreRecife | Info, telas, metadados |
| R09 | Avatar circular na home/perfil e upload de foto | Implementado; tamanhos ajustados | AvatarConta, PerfilConta, SessaoConta |
| R10 | Integrar Firebase e SwiftData/SQLite | Implementado com responsabilidades separadas | FIREBASE.md, BancoLocal |
| R11 | Estruturar pastas/classes arquiteturalmente | Implementado por funcionalidades/serviços | ARQUITETURA.md |
| R12 | Ajustar forma e tamanho dos botões Google/Apple | Implementado em componente compartilhado | BotoesSociaisConta |
| R13 | Orientar configuração Firebase | Guia e script disponíveis; consoles exigem responsável | FIREBASE.md, Scripts/configurar_firebase.py |
| R14 | Verificar Como chegar nos dois mapas | URLs e amostra visual; aparelho real pendente | VALIDACAO_ROTAS.md |
| R15 | Ícones e cores das categorias conforme referência | Implementado na home | IconeCategoriaHome |
| R16 | Pesquisar/adicionar locais gastronômicos e turísticos | Curadoria ampliada; sem feed automático | Lugares.json, FONTES.md |
| R17 | Quatro fotos reais por lugar, sem texto sobreposto | Parcial: existem imagens únicas e ilustrações; direitos pendentes | CON-01/CON-02 no backlog |
| R18 | Alternar destaque da home por categorias e retirar player | Implementado | DestaquesHome, SelecaoDestaques |
| R19 | Retirar fontes/créditos do acesso do perfil | Ajuste de interface; não concede licenças | Arquivos de origem preservados, inventário de direitos |
| R20 | Vídeo antes do onboarding e azul compatível | Implementado; tratar ausência/falha | Abertura, ReproducaoAbertura |
| R21 | Usar imagem enviada em login/cadastro e ícone, sem alfinete branco | Implementado nos recursos de marca | logoConta e AppIcon |
| R22 | Adaptar classes de perfil/roteiros/passaporte/ajustes recebidas | Implementado e organizado | Funcionalidades/Perfil e PerfilDados |
| R23 | Recuperação de senha por e-mail para conta normal | Implementado por link; entrega real pendente | RedefinirSenha, SessaoConta |
| R24 | Retirar continuar sem conta | Implementado na interface por decisão do responsável | FormularioConta, fluxo principal |
| R25 | Auditoria ampla e plano para App Store | Documentado; não equivale a garantia de aprovação | README, backlog e Distribuicao |
| R26 | Isolar favoritos/avaliações entre contas | Implementado e validado localmente | CadernoLocal, Guia, testes |
| R27 | Apple, verificação de e-mail e exclusão | Implementado; diferenças entre emulação e produção registradas | FIREBASE.md, VALIDACAO_FLUXOS.md |
| R28 | Avaliar obrigatoriedade de cadastro em guia público | Decisão de exigir conta mantida; avaliação de loja pendente | PROD-01 |
| R29 | Ocultar rótulos de referência/direitos reservados mantendo imagens | Interface não certifica direitos; inventário explicitou pendências | Distribuicao/Direitos |
| R30 | Publicar política e suporte sem domínio próprio | Site público publicado em 30/12 | SiteApoisVamo e conteúdo institucional |
| R31 | Definir sincronização e regras | Código/regras/testes locais; liberação global falsa | Infraestrutura/Firebase e Servicos/Sincronizacao |
| R32 | Testar ciclo da conta, reinstalação, rede e rotas | Rodada local concluída; testes reais não concluídos | VALIDACAO_FLUXOS/ROTAS |
| R33 | Archive, validação e TestFlight | Archive técnico sem assinatura; assinatura/validação/upload adiados | Distribuicao/STATUS.md |
| R34 | Screenshots, descrição, idade e revisão | Materiais locais preparados; registro externo adiado | Distribuicao e evidências |
| R35 | Adiar equipe/certificado, conta real/telefone e App Store Connect | Decisão explícita preservada | PUB-01/PUB-02/PUB-03 |
| R36 | Associar repositório, develop e documentar todo contexto | Consolidação atual; sem inventar histórico Git anterior | README, docs, CONTRIBUTING e CHANGELOG |

## Itens discutidos que não são funcionalidades entregues

- OTP próprio de quatro dígitos/MFA.
- Sincronização ativa em produção ou restauração garantida depois de reinstalar.
- Comunidade de avaliações, mensagens, ranking/média de usuários.
- Agenda interna ou atualização automática de Instagram.
- Reserva/compra de ingressos, assinaturas, pagamentos, anúncios ou patrocínios ativos.
- Rotas calculadas dentro do app ou garantia da entrada física de todos os locais.
- Aprovação Apple, distribuição beta real ou licença comercial comprovada de todo conteúdo.

Essas ideias/limites precisam permanecer fora das promessas de marketing até entrega correspondente. O backlog separa correção necessária, dependência externa e opção futura.
