# Execução, configuração e operação

## Ambientes

| Ambiente | Uso e limites |
| --- | --- |
| Aplicação normal | Plist cliente real e provedores habilitados. Não equivale a assinatura/distribuição Apple configurada. |
| QA local | Projeto demo no Auth Emulator, somente Debug/simulador e dispositivo descartável. |
| Testes de regras | Firestore Emulator com projeto demo; não publica regras reais. |
| Distribuição técnica | Archive Release de iPhone sem assinatura, útil para inspeção de recursos/binário. |
| TestFlight/produção | Ainda não configurado/distribuído. Não usar credenciais fictícias como conta de revisão. |

## Preparar uma cópia do repositório

```sh
git clone --branch develop https://github.com/ItaloRochaj/apoisvamorecife_ios.git
cd apoisvamorecife_ios
open ExploreRecife.xcodeproj
```

O `GoogleService-Info.plist` real fica ignorado, sem ser removido do ambiente existente. O exemplo em Configuracao descreve apenas as chaves e não funciona como projeto Firebase. Baixar o arquivo oficial correspondente ao Bundle ID e aplicar antes do primeiro build:

```sh
python3 Scripts/configurar_firebase.py '/caminho/GoogleService-Info.plist'
```

O target referencia o recurso: um clone sem o arquivo precisa ser configurado antes de compilar. Alterações de Bundle ID exigem atualizar Firebase, OAuth/retorno Google e cadastro/capabilities Apple em conjunto. Não trocar identificadores só para eliminar uma mensagem de assinatura.

Aguardar resolução SPM, escolher esquema ExploreRecife e simulador descartável, executar. Para dispositivo/Apple Sign-In/loja, seguir [FIREBASE](../../FIREBASE.md) e [distribuição](../../Distribuicao/README.md). Não compartilhar chaves privadas em chat, issue ou no app.

## QA sem produção

- Auth: `127.0.0.1:9099`, projeto `demo-apoisvamo-qa`.
- Firestore: `127.0.0.1:8087`, projeto de demonstração dos testes de regras.
- Hub dos emuladores: porta 4400; evitar instâncias concorrentes usando as mesmas portas.
- UI do emulador desativada na configuração existente.

O modo `APV_QA_AUTH_EMULATOR=1` é limitado a Debug no simulador, usa App ID/API key demo e valida isolamento antes de operações. O indicador QA LOCAL ajuda a reconhecer o ambiente. A variável `APV_QA_SCREENSHOTS=1` só remove o indicador para captura da interface real; não altera as funções nem existe como ativação de produção.

Não salvar essas variáveis no esquema de distribuição. Não testar exclusão/reinstalação em simuladores que contenham contas pessoais. Se uma conta pessoal aparecer, interromper antes de sair, apagar, resetar ou reinstalar; identificar o ambiente e usar outro descartável.

Os códigos de confirmação/reset do emulador não enviam e-mail. Não usar endereços .invalid no App Store Connect. Para mensagens reais, obter endereço controlado/autorizado e confirmar a caixa postal; não solicitar senha pessoal do responsável.

## Conteúdo e site

Catálogo: `ExploreRecife/Recursos/Dados/Lugares.json`. Cada lugar deve manter ID estável, campos consistentes, destino de mapa e referências dos assets. Verificar se a fotografia pertence ao local e se a licença/atribuição é apropriada. Não interpretar horários/preços editoriais como disponibilidade em tempo real.

Site: `SiteApoisVamo/conteudo.json` e gerador `gerar.py`. Geração estática, sem formulário/analytics adicionados pelo app. Manter igual a cópia institucional no bundle. A publicação web usa ambiente próprio já existente; os metadados Git/publicador locais não são distribuídos pelo repositório principal.

```sh
cd SiteApoisVamo
python3 gerar.py
```

Gerar HTML não publica automaticamente. Qualquer atualização deve revisar texto/data, conferir links e consistência com a versão do app antes de publicar pelo fluxo do mantenedor.

## Operação ainda a formalizar

Atendimento do suporte, rotina de atualização dos locais, renovação de dependências/certificados, incidentes, pedidos de titular e tratamento de exclusões administrativas precisam de responsáveis e evidências contínuas. Não há monitoramento/SLA medido nem rotina de backup de produção certificada. Não prometer restauração sem a implantação e validação correspondente.

## Retomada futura de distribuição

A equipe/certificado, conta real/telefone e App Store Connect foram adiados. O script `testflight.sh` recusa Archive sem assinatura. Ao retomar, criar Archive assinado novo, validar, enviar, aguardar processamento e configurar grupos/revisão beta. Não reaproveitar o artefato sem assinatura como IPA distribuível.
