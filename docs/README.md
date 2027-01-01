# Portal de documentação

**ApoisVamo Recife — baseline documental de 31/12/2026.** A entrada recomendada é o [README principal](../README.md). Este portal mantém os documentos existentes e acrescenta a visão de gestão e evolução.

## Como interpretar o histórico

- A conversa descreve decisões e solicitações; não é um log de commits.
- Datas de capturas, testes e publicação são evidências de atividades específicas, não datas de todos os arquivos.
- Uma etapa marcada como implementada não está automaticamente validada no servidor ou aprovada na App Store.
- Os estados atuais são conferidos no código, catálogo, sinalizadores, evidências e backlog. Documentos antigos podem registrar um recorte anterior.
- Antes de uma entrega, revisar os documentos afetados e registrar a execução, ambiente, resultado e limite do teste.

## Linha documental por fase

| Ordem | Fase | Documentos e artefatos |
| --- | --- | --- |
| 1 | Base, identidade e descoberta | [Histórico de requisitos](historico/REQUISITOS_E_EVOLUCAO.md), [escopo e fluxos](produto/ESCOPO_E_FLUXOS.md) |
| 2 | Refatoração de pastas e dados locais | [ARQUITETURA original](../ARQUITETURA.md), [arquitetura consolidada](arquitetura/ARQUITETURA_E_DADOS.md) |
| 3 | Firebase, conta e ciclo de vida | [FIREBASE](../FIREBASE.md), [execução/configuração](operacao/EXECUCAO_E_CONFIGURACAO.md) |
| 4 | Curadoria e rotas | [FONTES](../FONTES.md), [validação de rotas](../VALIDACAO_ROTAS.md) |
| 5 | Auditoria, isolamento, privacidade e nuvem | [Decisões](arquitetura/DECISOES.md), [infraestrutura Firebase](../Infraestrutura/Firebase/README.md), [site](../SiteApoisVamo/README.md), [SECURITY](../SECURITY.md) |
| 6 | QA de contas e persistência | [Fluxos](../VALIDACAO_FLUXOS.md), [estratégia de qualidade](qualidade/VALIDACAO_E_EVIDENCIAS.md), [evidências de UI](../Validacao/Evidencias/2026-12-30) |
| 7 | Archive e metadados de loja | [Distribuição](../Distribuicao/README.md), [STATUS](../Distribuicao/STATUS.md), [STATUS JSON](../Distribuicao/STATUS.json) |
| 8 | Preparação para revisão | [Revisão/conta](../Distribuicao/REVISAO.md), [App Privacy](../Distribuicao/PRIVACIDADE_APP_STORE.md), [classificação proposta](../Distribuicao/CLASSIFICACAO_ETARIA.md), [metadados](../Distribuicao/Metadados) |
| 9 | Materiais e direitos | [Screenshots](../Distribuicao/Screenshots/README.md), [manifesto](../Distribuicao/Screenshots/iPhone18Pro/manifest.json), [direitos](../Distribuicao/Direitos/PENDENCIAS.md) |
| 10 | Consolidação e repositório | [Linha do tempo](historico/LINHA_DO_TEMPO.md), [CHANGELOG](../CHANGELOG.md), [pendências/entrega](gestao/PENDENCIAS_E_ENTREGA.md), [contribuição](../CONTRIBUTING.md) |

## Evidências técnicas preservadas

| Arquivo | Origem / significado |
| --- | --- |
| [preflight.json](evidencias/2026-12-31/preflight.json) | Cópia selecionada da conferência local do Archive, textos, recursos e cinco capturas; não é validação Apple. |
| [manifestos-sdk.json](evidencias/2026-12-31/manifestos-sdk.json) | Inventário extraído dos 31 manifestos do Archive técnico. |
| [testes-swift-31dez.txt](evidencias/2026-12-31/testes-swift-31dez.txt) | Resultado da suíte com 11 testes aprovados em 31/12. |
| [Evidências funcionais](../Validacao/Evidencias/2026-12-30) | Capturas/hierarquias de contas fictícias e testes locais. |
| [Capturas da loja](../Distribuicao/Screenshots/iPhone18Pro) | JPEGs nativos do app e evidências auxiliares; sem conta real. |

Os arquivos `.xcarchive`, `.xcresult`, caches, logs brutos e ZIPs continuam locais e ignorados. As cópias acima preservam os resultados consultáveis sem publicar produtos de build ou credenciais.

## Documentos históricos e manutenção

O [README anterior](historico/README-estado-anterior.md) foi preservado para rastrear o estado antes desta consolidação. Ele não substitui o README atual. O [CHANGELOG](../CHANGELOG.md) distingue evolução funcional reconstituída de releases efetivamente distribuídas.

**Regra de manutenção:** mudança de comportamento exige atualizar escopo e README; mudança de dados exige revisar arquitetura/privacidade; execução de teste exige evidência e limite; alteração de decisão exige entrada no registro de decisões; pendência concluída exige critério e prova no backlog.


## Histórico Git organizado

[Mapa e proveniência](historico/MAPA_DOS_COMMITS.md), [manifesto das importações](historico/commits-organizados.json), [padrão de commits](gestao/PADRAO_DE_COMMITS.md) e [comparação do snapshot](evidencias/2026-12-31/comparacao-snapshot.json). A sequência foi reconstruída por assunto a partir do snapshot existente, sem fabricar versões antigas ou reescrever develop automaticamente.


[Validação final da reorganização](evidencias/2026-12-31/historico-reorganizado/README.md): execução atual de Swift, regras, Auth e preflight, com resultados estruturados e limites.
