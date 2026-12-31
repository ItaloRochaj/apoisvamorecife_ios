# Segurança e tratamento de informações

## Relatar um problema

Contato do responsável: apoisvamorecife@gmail.com. Usar relato objetivo com versão/build, aparelho/iOS, passos e impacto. Não colocar senha, chave privada, token, link de verificação/reset ou dados de usuários em issue pública. Não enviar credenciais pessoais ao suporte.

Este documento define o canal pretendido; não certifica prazo de resposta, SLA, auditoria independente ou conformidade legal integral.

## Modelo atual

- Identidade validada por Firebase Authentication, com Google/Apple conforme integração/configuração.
- Credenciais gerenciadas pelos SDKs/Keychain; senha não armazenada pelo app no SQLite.
- Dados pessoais do guia separados por UID no SQLite.
- Editores/respostas de sessão anterior rejeitados; navegação pessoal renovada na troca.
- Reautenticação antes de excluir conta e limpeza local por dono, com retomada se falhar.
- Legado sem autoria preservado separadamente.
- Nuvem privada implementada mas desligada; regras/testes locais não equivalem a servidor protegido já publicado.
- Manifesto do app e dos fornecedores preservados; sem alegação de ausência total de coleta.

## Fora do repositório

Plist cliente real específico do ambiente, chaves Apple `.p8`, certificados/chaves privados, service accounts, tokens, senhas, arquivos `.local`, exports de contas e caches. O plist cliente de Firebase é configuração de cliente, não credencial administrativa; ignorá-lo favorece separação de ambientes, mas não substitui regras e restrições corretas no serviço.

As variáveis de QA funcionam somente em Debug/simulador com projeto demo. Não usá-las no esquema de distribuição. A opção de screenshots remove só um indicador visual, sem liberar recursos ou alterar autorização. Ela não é modo especial de revisão.

## Cuidados operacionais pendentes

Testes de provedores reais, aparelho físico, revogação, recuperação e retenção/backup ainda precisam de evidência. Implantação de Firestore requer regras, índices, decisão de custo/TTL e teste de contas/aparelhos. O responsável precisa tratar exclusões administrativas e pedidos de titular pelo canal definido.

Consulta a conteúdo público ou código aberto não comprova direito de redistribuir imagens/PDF. Ver o inventário. Uma política publicada não comprova, sozinha, LGPD ou aprovação Apple.

Detalhes: [FIREBASE](FIREBASE.md), [infraestrutura](Infraestrutura/Firebase/README.md), [App Privacy](Distribuicao/PRIVACIDADE_APP_STORE.md) e [pendências](docs/gestao/PENDENCIAS_E_ENTREGA.md).
