# Contribuindo com ApoisVamo Recife

Consulte também o [padrão de commits](docs/gestao/PADRAO_DE_COMMITS.md), com tipos, corpo, validação e regras para histórico publicado.

## Antes de alterar

Ler o [README](README.md), [escopo](docs/produto/ESCOPO_E_FLUXOS.md), [decisões](docs/arquitetura/DECISOES.md) e [pendências](docs/gestao/PENDENCIAS_E_ENTREGA.md). Preservar a decisão de não publicar TestFlight/configurar contas externas até nova autorização do responsável.

O app não foi lançado. `develop` integra desenvolvimento e documentação; não representa release de produção. Não fabricar datas/commits para recriar fases antigas. Uma futura branch estável ou proteção de branch depende de configuração explícita no GitHub.

## Fluxo sugerido

```sh
git switch develop
git pull --ff-only origin develop
git switch -c feature/nome-da-mudanca
```

Para documentação, usar `docs/...`; para correções, `fix/...`. Commits devem explicar a mudança final e seu motivo. Uma pull request deve incluir comportamento antes/depois relevante, validação executada e limites. Não usar força para sobrescrever histórico remoto ou dados pessoais.

## Código e dados

- Manter telas na funcionalidade correspondente e SDKs nos serviços quando possível.
- Usar nomes claros, convenções Swift e quatro espaços; preferir async/await nas operações assíncronas.
- Não criar camadas apenas para rotular arquitetura; documentar uma mudança real de responsabilidades.
- Alterar schema com migração/testes; não apagar banco para esconder falha.
- Preservar UID, rejeição de sessão antiga e isolamento das coleções.
- Não publicar opiniões pessoais como avaliações de uma comunidade inexistente.
- Não habilitar a nuvem apenas mudando o JSON; cumprir o portão de implantação.
- Não adicionar bypass de revisão, senha local ou credenciais fixas de produção.

## Testar de acordo com a mudança

Testes Swift para lógica/persistência/coordenação; regras e emuladores para autorização; dispositivo descartável para fluxos/visual. Não executar exclusão/reinstalação em conta pessoal. Documentar produção como pendente quando só houve teste local. Para docs, conferir links com o script de documentação.

Não afirmar pipeline CI ativo se ele não foi configurado. Não introduzir custos de runners, serviços ou faturamento sem decisão do responsável.

## Documentação e conteúdo

Atualizar README, escopo/backlog e registro de decisão quando houver mudança relevante. Registrar execução em evidência, preservando contexto e data reais. Fotografias precisam corresponder ao local e ter condições de uso documentadas. O repositório não recebeu licença open source genérica; respeitar autoria e licenças específicas.

## Segredos, ambiente e artefatos

Nunca versionar `.p8`, certificados privados, service account, tokens, senhas, export de contas, `.env` real ou arquivos `.local`. O plist cliente Firebase fica específico do ambiente; há exemplo estrutural. Manter lockfiles, código, metadados e evidências selecionadas. Caches, node_modules, logs brutos, Archives, IPAs e ZIPs são ignorados.

O diretório do site pode ter um Git local de publicação independente. Seus metadados não são versionados pelo pai; os arquivos portáveis estão no snapshot do app. Não apagar esse histórico nem substituir o remoto do publicador ao organizar o projeto principal.
