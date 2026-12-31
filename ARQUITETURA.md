# Organização do ApoisVamo Recife

> Guia evolutivo preservado. A árvore inicial abaixo não lista todos os arquivos adicionados depois. Consulte também a [arquitetura consolidada](docs/arquitetura/ARQUITETURA_E_DADOS.md) e o [registro de decisões](docs/arquitetura/DECISOES.md).

As pastas do navegador do Xcode correspondem às pastas físicas em `ExploreRecife/`. A organização combina responsabilidades compartilhadas com telas agrupadas por funcionalidade.

```text
ExploreRecife/
├── App/
│   ├── ExploreRecifeApp.swift
│   ├── Estado/Guia.swift
│   └── Navegacao/
│       ├── AbaRecife.swift
│       ├── MenuRecife.swift
│       └── RaizRecife.swift
├── Dominio/Modelos/
│   ├── Avaliacao.swift
│   ├── Foto.swift
│   ├── Lugar.swift
│   └── UsuarioConta.swift
├── Dados/Persistencia/
│   ├── BancoLocal.swift
│   └── Modelos/
│       ├── CadernoLocal.swift
│       └── PerfilLocal.swift
├── Servicos/
│   ├── Autenticacao/
│   │   ├── ErroConta.swift
│   │   └── SessaoConta.swift
│   └── Mapas/RotaLugar.swift
├── Interface/
│   ├── Componentes/
│   ├── Mapas/RegiaoLugar.swift
│   └── Tema/Cores.swift
├── Funcionalidades/
│   ├── Autenticacao/
│   │   ├── Telas/
│   │   └── Componentes/
│   ├── Avaliacoes/
│   ├── Eventos/
│   ├── Explorar/
│   ├── Favoritos/
│   ├── GuiaPDF/
│   ├── Lugares/
│   ├── Mapa/
│   ├── Onboarding/
│   └── Perfil/
└── Recursos/
    ├── Assets.xcassets
    ├── Dados/Lugares.json
    └── Documentos/GuiaRecife.pdf
```

| Pasta | Responsabilidade |
| --- | --- |
| App | Entrada, composição das dependências, fluxo inicial e navegação. `Guia` mantém o estado compartilhado e coordena catálogo, favoritos, avaliações e sessão. |
| Dominio/Modelos | Tipos usados pelo app, separados dos modelos do banco. |
| Dados/Persistencia | Acesso ao SQLite com SwiftData, migração dos dados legados e entidades `@Model`. |
| Servicos | Autenticação Firebase/Google e construção validada dos links de rota para os mapas. |
| Interface | Componentes visuais reutilizados entre funcionalidades, cores e apoio aos mapas. |
| Funcionalidades | Telas e componentes específicos de cada fluxo. |
| Recursos | Assets, catálogo e PDF incluídos no bundle do app. |

Cada tipo principal fica em seu próprio arquivo. O controlador privado que dá suporte a `ApresentadorConta` permanece no mesmo arquivo, pois é um detalhe de implementação daquele componente. Tipos auxiliares internos a uma tela também permanecem junto dela.

## Fluxo das dependências

`ExploreRecifeApp` cria `Guia` e o injeta nas telas. `Guia` coordena `BancoLocal` e `SessaoConta`. As telas consomem esse estado; `BancoLocal` guarda os modelos SwiftData e `SessaoConta` valida a autenticação com Firebase/Google.

A divisão preserva a lógica existente. Os componentes de formulário continuam usando estado SwiftUI local; não foram introduzidas novas camadas de ViewModels ou protocolos sem uma necessidade funcional.

## Isolamento dos favoritos e avaliações

`CadernoLocal.id` identifica o proprietário: `conta:<UID do Firebase>` ou `visitante`. As consultas usam esse identificador explicitamente. O SQLite mantém os dados locais. A camada opcional de sincronização está implementada, mas a liberação global permanece desativada até implantar e validar as regras no servidor.

`SessaoConta` notifica `Guia` de forma síncrona antes de publicar a mudança de usuário. `Guia` limpa o estado anterior, carrega o caderno correspondente e só permite gravações após uma leitura bem-sucedida. As coleções são expostas apenas para leitura; alterações passam por métodos que verificam a sessão e persistem antes de atualizar a interface. O editor de avaliações captura a conta que o abriu e rejeita alterações de uma sessão anterior. A navegação também é recriada na troca de conta, descartando telas pessoais abertas.

O antigo registro `dispositivo` e as cópias legadas de UserDefaults são preservados, mas não entram nas contas nem no caderno do visitante: não há autoria confiável para uma associação automática. A correção inicial de isolamento só mudou identificadores. A evolução de sincronização acrescenta a entidade `EstadoSincronizacaoLocal`, com migração validada de uma base anterior, preservando o arquivo legado.

Validação realizada com SQLite: reabertura de uma amostra anterior à alteração; contas A/B e visitante independentes; edição/exclusão isolada; recarga na troca de sessão; rejeição de editor antigo; preservação do legado e bloqueio de gravação quando a leitura está inválida.

## Onde adicionar código

- Nova tela: na pasta da respectiva funcionalidade.
- Componente usado por mais de uma funcionalidade: em `Interface/Componentes`.
- Novo tipo de domínio: em `Dominio/Modelos`.
- Nova entidade persistida: em `Dados/Persistencia/Modelos`, com registro no schema de `BancoLocal` e planejamento da migração.
- Integração externa: em `Servicos`, mantendo os detalhes do SDK fora dos componentes visuais sempre que possível.

Os recursos continuam sendo localizados pelo nome no bundle. A mudança de diretórios não altera as referências do catálogo às imagens ou às páginas do PDF. `Configuracao/Info.plist` e `Scripts/configurar_firebase.py` ficam na raiz do repositório, fora dos fontes do app; o instalador do Firebase usa `Recursos/GoogleService-Info.plist`.

## Sincronização privada opcional

`DadosSincronizados` define o conteúdo e a combinação de diferenças. `EstadoSincronizacaoLocal` persiste base, versão local, pendência e preferência por UID. As alterações pessoais marcam a fila na mesma gravação do SQLite. `SincronizadorConta` coordena espera curta, rede, cancelamento por geração de sessão e reaplicação sem perder edições realizadas durante o envio. `RepositorioDadosPessoais` permite validar a coordenação com um repositório simulado; a implementação `RepositorioFirestore` usa transações e cache somente em memória. `FotoContaSincronizavel` limita o avatar a 200.000 bytes.

As classes de sincronização estão em `Servicos/Sincronizacao/`. `SincronizacaoPerfil` oferece ativação opcional e estado do envio, exibida nas configurações somente quando a liberação global está habilitada. `SessaoConta` aplica os dados recebidos e coordena a exclusão da cópia remota antes de excluir a autenticação. `Guia` recarrega o caderno correspondente após uma importação válida.

Regras, índices, TTL e testes emulados estão em `Infraestrutura/Firebase/`. Os testes Swift Testing estão no target `ExploreRecifeTests`. O procedimento de implantação, as limitações e a liberação estão em [Infraestrutura/Firebase/README.md](Infraestrutura/Firebase/README.md). Nenhuma regra foi publicada nem sincronização ativada no projeto real durante o desenvolvimento.
