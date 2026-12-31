# Registro de decisões técnicas e de produto

Decisões reconstituídas do trabalho. “Adotada” descreve o código atual; não representa uma ata empresarial retroativa nem aprovação de loja.

| ADR | Estado | Decisão, motivo e consequência |
| --- | --- | --- |
| ADR-001 | Adotada | **Pastas por funcionalidade + serviços compartilhados.** Preservar o app existente, localizar telas por fluxo e retirar detalhes de SDK dos componentes quando viável. Não criar camadas ou ViewModels apenas para usar um rótulo arquitetural. |
| ADR-002 | Adotada | **Firebase Authentication para identidade; SQLite para dados pessoais.** Evitar usar senha local como substituto do provedor. Login depende de serviço; dados do guia continuam utilizáveis localmente após sessão restaurada, dentro dos limites observados. |
| ADR-003 | Adotada | **Isolamento explícito por UID.** Caderno, perfil e fila pertencem à conta; mudança de sessão troca estado/navegação, e respostas/editor antigos são rejeitados. Legado sem dono não é atribuído. |
| ADR-004 | Adotada | **Confirmação e recuperação por link Firebase.** Usar o fluxo já administrado pelo serviço; não há OTP/MFA de quatro dígitos próprio. Mensagens reais e templates ainda precisam de comprovação. |
| ADR-005 | Adotada | **Onboarding a cada inicialização com sessão restaurável.** Atender à apresentação recorrente sem obrigar novo preenchimento quando o SDK preserva a sessão. |
| ADR-006 | Decisão de produto mantida | **Exigir login para entrar no guia.** Remoção do acesso sem conta conforme pedido. Impacto: requer avaliação da diretriz de login na revisão; uma conta demo não elimina essa questão. |
| ADR-007 | Implementada, não liberada | **Sincronização privada opcional por conta.** Um documento por UID, fila SQLite, cache remoto só em memória e combinação de diferenças. Ativação exige implantação, regras e testes reais; o sinalizador global fica falso. |
| ADR-008 | Implementada, não liberada em servidor | **Barreira técnica de exclusão.** Evitar reintrodução dos dados por outro aparelho. Exige retenção/TTL ou rotina administrativa definida; custo e processamento não são ignorados. |
| ADR-009 | Adotada | **Rotas externas universais HTTPS.** Usar Apple/Google e fallback de navegador; não construir navegação própria. Destinos aproximados usam endereço, e o Parque das Esculturas usa embarque. |
| ADR-010 | Adotada | **Conteúdo editorial no bundle.** Consulta previsível e offline do catálogo; atualização exige nova versão/curadoria. Não anunciar feed Instagram/agenda interna em tempo real. |
| ADR-011 | Adotada | **Política/suporte web e offline.** Publicar site sem domínio próprio e manter cópia no bundle. Publicação web não envia app à loja nem certifica LGPD. |
| ADR-012 | Adotada | **QA descartável com Auth Emulator em Debug/simulador.** Não testar exclusão/reinstalação sobre dados pessoais. Release não inclui ativação do ambiente demo; capturas usam conta fictícia e UI real, sem recurso extra. |
| ADR-013 | Adotada | **Metadados de loja fiéis às limitações.** Não prometer nuvem ativa, avaliações públicas, quatro fotos em todas as fichas ou programação em tempo real. |
| ADR-014 | Adotada | **Direitos não são presumidos por disponibilidade pública.** Manter inventário e pendências; ocultar rótulo visual não equivale a licença. Nenhuma autorização foi inventada. |
| ADR-015 | Adiada pelo responsável | **Assinatura, conta real de revisão e TestFlight.** Preparar artefatos locais, sem preencher credenciais falsas, criar conta real não autorizada ou publicar app. |
| ADR-016 | Adotada nesta integração | **Snapshot inicial em develop e histórico documental separado.** Preservar contexto sem fabricar commits antigos. Credenciais/caches/builds ficam fora do Git; evidências selecionadas ficam versionadas. |

## Como evoluir uma decisão

Registrar contexto, alternativas relevantes, decisão efetiva, arquivos afetados, validação, consequências e pendências. Quando mudar uma decisão, acrescentar a substituição e atualizar README/backlog; não apagar a justificativa histórica. Uma alteração comercial ou de coleta de dados exige revisar também privacidade e metadados de loja.
