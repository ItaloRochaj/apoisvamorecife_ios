# Arquitetura consolidada e modelo de dados

## Estilo atual

Organização por funcionalidades, com composição em `ExploreRecifeApp`, estado compartilhado em `Guia`, serviços de sessão/sincronização e persistência SwiftData. Há uso combinado de ObservableObject/SwiftUI e Observation. Não é Clean Architecture estrita nem MVVM uniforme: parte da coordenação é mantida em Guia e nos serviços para preservar o fluxo existente.

| Componente | Responsabilidade e limites |
| --- | --- |
| ExploreRecifeApp | Entrada, ambientes, sequência de abertura/onboarding, callback Google e atualização da sessão. |
| Guia | Carregar catálogo, coordenar caderno/sessão e expor estado às telas. |
| SessaoConta | Configurar Firebase, autenticar, verificar, recuperar, reautenticar e excluir; aplicar identidade/UID. |
| SessaoPerfil | Ativar/carregar dados complementares e persistir mudanças de perfil. |
| BancoLocal | Schema, consultas/gravações por dono, migração, fila e limpeza local. |
| SincronizadorConta | Coordenação assíncrona, rede, espera curta, gerações de sessão e estado do envio. |
| RepositorioDadosPessoais | Contrato que permite implementação Firestore e repositório controlado em testes. |
| RepositorioFirestore | Transações e barreira de exclusão; cache somente em memória. |
| RotaLugar | Validar destino e construir URLs dos provedores. |
| ReproducaoAbertura | AVPlayer, término/falha e limpeza de observadores. |

## Persistência local

SwiftData usa SQLite no sandbox, CloudKit desativado. O arquivo padrão fica em Application Support/ApoisVamoRecife/ApoisVamoRecife.sqlite. Falha de persistência não provoca apagamento automático nem substituição silenciosa por banco temporário.

```mermaid
classDiagram
    class UsuarioConta {
        String id
        String nome
        String email
        URL fotoURL
    }
    class PerfilLocal {
        String usuarioID
        String nome
        String email
        Data foto
        Data dadosComplementares
    }
    class CadernoLocal {
        String id
        String[] favoritos
        Data avaliacoes
    }
    class EstadoSincronizacaoLocal {
        String usuarioID
        Data base
        Int versaoLocal
        Bool pendente
        Bool habilitada
    }
    class DadosPerfil {
        String nome
        String cidade
        String[] visitas
        RoteiroPerfil[] roteiros
        String[] interesses
    }
    class RoteiroPerfil {
        UUID id
        String nome
        String[] paradas
    }
    UsuarioConta "1" --> "0..1" PerfilLocal : UID
    UsuarioConta "1" --> "0..1" CadernoLocal : conta UID
    UsuarioConta "1" --> "0..1" EstadoSincronizacaoLocal : UID
    PerfilLocal --> DadosPerfil : JSON em Data
    DadosPerfil --> RoteiroPerfil : paradas por ID
```

As relações do diagrama são **lógicas por identificador**. Não representam `@Relationship` de SwiftData nem tabelas relacionais externas. DadosPerfil/RoteiroPerfil são estruturas Codable serializadas no perfil. Avaliações ficam codificadas no caderno. Lugar/Foto vêm do JSON do bundle, não de uma tabela pública compartilhada.

## Identificação e legado

- Perfil/estado: UID de Firebase.
- Caderno autenticado: `conta:<UID>`.
- Caderno visitante: identificador separado.
- Perfil visitante: identificador interno separado.
- Legado compartilhado: `dispositivo` e dados antigos de UserDefaults, preservados sem autoria atribuída.

A navegação é identificada pela sessão. Editores pessoais e respostas assíncronas não podem atualizar a nova conta com dados da anterior. Persistir antes de expor a mudança evita indicar salvamento que não ocorreu. A exclusão local por UID é idempotente e mantém outras contas e visitante.

## Credenciais

Firebase Authentication é a autoridade de identidade. A senha do cadastro não vai para SQLite. SDKs gerenciam tokens/sessão e uso de Keychain. Apple usa consentimento nativo e nonce de segurança; Google retorna sua credencial e o Firebase autentica a identidade federada. Não foi implementada autenticação offline alternativa com senha local.

## Sincronização privada: código preparado, serviço desligado

`DadosSincronizados` transporta perfil, foto e caderno. A base/versão/fila fica em EstadoSincronizacaoLocal, marcada na mesma gravação dos dados. O documento Firestore é privado por UID em `usuarios/{uid}`. O payload textual possui limite de 600.000 bytes e a foto de 200.000 bytes; tipos, quantidades e conteúdo são validados.

O coordenador não aplica respostas de uma geração anterior. Uma alteração local feita durante o envio é reaplicada sobre o resultado sem ser perdida. No primeiro contato, itens ausentes são combinados, com prioridade do conteúdo remoto em conflitos iniciais; nas rodadas posteriores são combinadas diferenças conforme a política implementada. Não há listener colaborativo em tempo real.

Regra de liberação: JSON global habilitado **e** conta válida/verificada **e** opção local de sincronização. A liberação global permanece falsa. O cache persistente do SDK não é a fila autoritativa: foi escolhida a fila SQLite e cache Firestore em memória para evitar duas cópias offline difíceis de isolar.

## Exclusão e retenção

Quando o recurso remoto estiver liberado, a preparação de exclusão substitui os dados pessoais por barreira técnica mínima antes de remover a identidade. Outros aparelhos não devem restaurar conteúdo depois disso. A expiração usa TTL a implantar, com processamento assíncrono; não equivale a remoção exata em 48 horas. Falha intermediária permite repetição e deve ser informada. Exclusão manual no console não executa automaticamente toda a limpeza do app.

## Limites arquiteturais e próximos cuidados

- Não há nuvem ativa, Storage de fotos, backend próprio ou API de catálogo.
- SQLite pode ser removido por desinstalação; Keychain pode sobreviver. Não tratar sessão como backup.
- Foto do sistema é selecionada pelo usuário; não há permissão ampla de biblioteca como requisito do fluxo atual.
- Acessibilidade, perfil real de desempenho e testes em vários aparelhos ainda necessitam evidências próprias.
- Mudanças de schema exigem migração e testes; não resolver falha de leitura apagando o banco.

Documentos relacionados: [arquitetura original](../../ARQUITETURA.md), [decisões](DECISOES.md), [guia Firebase](../../FIREBASE.md), [implantação](../../Infraestrutura/Firebase/README.md).
