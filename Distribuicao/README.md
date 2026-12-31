# Preparação de distribuição — ApoisVamo Recife

As [evidências selecionadas](../docs/evidencias/2026-12-31) estão versionadas para consulta no GitHub; Archives, logs brutos e ZIPs continuam locais e precisam ser regenerados num clone.

O pacote local foi preparado para a versão **1.2 (2)**, iPhone, iOS 17 ou posterior. O Archive técnico Release foi gerado em 30/12/2026. **Ele está sem assinatura, não é um IPA distribuível e não foi enviado ao TestFlight.**

Por decisão do responsável, ficam para depois: Apple Developer/equipe/certificado, conta real de revisão e telefone, cadastro dos materiais no App Store Connect e envio/distribuição. Nenhum desses campos foi preenchido com dados inventados.

O ZIP Pacote-Materiais-AppStore.zip reúne textos, screenshots e evidências. Ele não contém um IPA nem o projeto Xcode completo. Os utilitários devem ser executados na cópia original deste projeto, não isoladamente a partir do ZIP.

## O que está pronto localmente

| Material | Local |
| --- | --- |
| Nome, subtítulo, descrição, palavras-chave, texto promocional e novidades | [Metadados/pt-BR](Metadados/pt-BR) |
| Categorias propostas e URLs de suporte/privacidade | [Metadados/app-store.json](Metadados/app-store.json) |
| Proposta de questionário etário | [CLASSIFICACAO_ETARIA.md](CLASSIFICACAO_ETARIA.md) |
| Instruções para o revisor e preparação da conta | [REVISAO.md](REVISAO.md) |
| Inventário de dados e manifestos de SDKs | [PRIVACIDADE_APP_STORE.md](PRIVACIDADE_APP_STORE.md) |
| Fotografias/ilustrações e licenças declaradas no catálogo | [Direitos/inventario-imagens.csv](Direitos/inventario-imagens.csv) |
| Screenshots capturados do app em execução | [Screenshots](Screenshots) |
| Archive técnico para inspeção local | `Arquivos/ApoisVamoRecife-SemAssinatura.xcarchive` |
| Resultado reproduzível da conferência local | `Logs/preflight.json` |

Os screenshots usam uma conta fictícia no Auth Emulator, com o catálogo e as telas reais. Não foram criadas telas por IA, médias públicas ou dados de outros usuários. A opção de captura remove apenas a etiqueta de diagnóstico da execução Debug; ela não altera autenticação ou funcionalidades e está desativada em Release. Essa conta local **não serve como conta de revisão da Apple**.

## Conferir novamente os materiais

Na raiz do projeto:

```sh
python3 Distribuicao/verificar_pre_envio.py
```

O verificador confere limites de texto, formato/dimensões das imagens, ícone, plataforma, nome, Firebase/retorno Google, manifesto, dSYM e ausência dos marcadores do Auth Emulator no binário Release. A saída distingue checks locais da validação da Apple. `--exigir-distribuicao` retorna falha enquanto as etapas externas estão adiadas.

## Retomar o TestFlight quando a conta Apple estiver pronta

1. Adicionar a conta em **Xcode → Settings → Accounts**. No alvo ExploreRecife, selecionar a equipe paga em **Signing & Capabilities**, com assinatura automática. Confirmar **Sign in with Apple** no identificador do app e a configuração correspondente no Firebase.
2. Preservar o Bundle ID atual ao assinar. Uma mudança de Bundle ID exige rever o app cadastrado no Firebase, o plist, o cliente OAuth e o retorno do Google. Não trocar apenas para remover a palavra de exemplo.
3. Criar o registro de app no App Store Connect com o mesmo Bundle ID, conferir versão/build e os acordos necessários. Não reutilizar um build já enviado; se necessário, aumentar o build pelo Xcode e criar outro Archive.
4. Escolher **Any iOS Device (arm64)** e **Product → Archive**. Usar Release. No Organizer, selecionar o Archive assinado e executar **Validate App**, corrigindo os erros que a Apple apresentar.
5. Usar **Distribute App → App Store Connect**. Aguardar processamento e conferir a versão na aba TestFlight. O Archive técnico sem assinatura não substitui esse novo Archive.
6. Preencher a descrição beta, o que testar e o e-mail de feedback. Criar o grupo de testes. Testes externos precisam de revisão beta; não foram convidados testadores nem criado link público nesta preparação.

As opções de exportação estão prontas para um Archive assinado. Alternativa ao Organizer:

```sh
zsh Distribuicao/testflight.sh validar
zsh Distribuicao/testflight.sh enviar
```

O script recusa um Archive sem assinatura antes de chamar a Apple. O comando `enviar` faz upload real e só deve ser usado quando as etapas adiadas forem retomadas. Ele não convida testadores nem publica na App Store.

## Verificações que não podem ser aprovadas só no Mac

- Cadastro/Google/Apple, recebimento de e-mails, modo avião e rotas no aparelho real: [VALIDACAO_FLUXOS.md](../VALIDACAO_FLUXOS.md).
- Direitos de reprodução das imagens e do PDF: inventário não é autorização. Não declarar à Apple que todos os direitos foram comprovados enquanto faltarem documentos dos titulares.
- Login obrigatório para consultar o catálogo continua como solicitado. A diretriz 5.1.1(v) exige avaliar acesso sem login quando não há funções significativas ligadas à conta; fornecer uma conta de revisão não elimina essa avaliação. Nenhum acesso oculto para revisores foi adicionado.
- Não há sincronização disponível nesta versão: `SincronizacaoNuvem.json` continua desligado. A descrição não promete backup/restauração em outro aparelho, avaliações públicas ou agenda interna em tempo real.

Fontes: [distribuição no Xcode](https://developer.apple.com/documentation/xcode/distributing-your-app-for-beta-testing-and-releases/), [TestFlight](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/), [diretrizes da revisão](https://developer.apple.com/app-store/review/guidelines/).
