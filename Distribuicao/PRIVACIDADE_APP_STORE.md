# Privacidade — preparação para App Store Connect

O Archive técnico contém o manifesto do próprio app e os manifestos dos SDKs, totalizando 31 arquivos. O relatório extraído possui [cópia versionada](../docs/evidencias/2026-12-31/manifestos-sdk.json) e original local em `Logs/manifestos-sdk.json`; a execução de `verificar_pre_envio.py` também registra os conteúdos declarados. Isso não publica as respostas de App Privacy na loja.

O manifesto do app declara nome, e-mail e identificador de usuário vinculados à conta, para funcionalidade, sem rastreamento. Declara também UserDefaults com a razão CA92.1: preferências e informações acessíveis ao próprio app. As declarações dos fornecedores permanecem nos respectivos bundles e não foram apagadas ou substituídas.

## Preparar as respostas

**Não selecionar “não coletamos dados”.** O cadastro usa Firebase Authentication e os logins de terceiros têm tratamento de dados próprio. O questionário deve considerar o app e todos os SDKs, inclusive quando não há um campo visível para aquele dado.

| Origem | Evidência do pacote/uso atual | Tratamento para a declaração |
| --- | --- | --- |
| Cadastro por e-mail/Firebase | Nome, e-mail, UID e credenciais de autenticação | Dados ligados à conta, finalidade de funcionalidade/segurança. Senhas não ficam no SQLite do app. |
| Google Sign-In | Manifesto declara nome, e-mail, telefone, outros dados, localização aproximada, UID, identificador do dispositivo e outros dados de uso | O formulário final deve reconciliar esses tipos e finalidades com a versão do SDK e os escopos usados. Não resumir a coleta apenas a nome/e-mail. Não há login por telefone nem solicitação de GPS no app; isso não elimina declarações do fornecedor. |
| Firebase Auth e Firestore | Manifestos declaram outros diagnósticos; Auth também declara UID | Diagnósticos são declarados pelo fornecedor para análise, sem vinculação; UID para autenticação é vinculado. A ausência de Crashlytics não significa ausência de diagnóstico técnico de SDK. |
| Foto selecionada, notas, roteiros, favoritos e visitas | SQLite local, nuvem desligada | Não prometer compartilhamento ou restauração entre aparelhos. Reavaliar coleta de conteúdo/fotos quando habilitar Firestore. Foto autorizada pelo Google tem URL no serviço de origem. |
| Mapas e links externos | MapKit e abertura dos serviços escolhidos | O app não solicita localização precisa; Google Sign-In pode inferir localização geral pelo IP para prevenção de fraude. Não declarar ausência de toda informação de localização sem considerar esse fluxo. |
| Rastreamento e anúncios | Manifestos presentes declaram tracking=false; sem anúncios integrados | Não declarar uso de ATT/IDFA apenas por existir identificador técnico de SDK. Reavaliar se forem adicionados anúncios ou cruzamento de dados para publicidade. |

As declarações agregadas dos SDKs não provam, por si, que todos os tipos são coletados em todos os fluxos. Antes de salvar o questionário externo, reconciliar com os escopos, configurações e documentação do fornecedor. Não alterar o manifesto de um SDK para obter uma ficha de privacidade mais simples.

## Criptografia

Foi incluída a chave `ITSAppUsesNonExemptEncryption=false`, com base nas funções atuais de autenticação, comunicação segura dos SDKs e hash de nonce pela API do sistema. Isso não significa que o app transmite dados sem criptografia. Rever a declaração se a implementação criptográfica ou os serviços mudarem; não inventar um código de autorização de exportação.

## Política e suporte

As URLs de [privacidade](https://apoisvamo-recife.cottonalto9.chatgpt.site/privacidade/) e [suporte](https://apoisvamo-recife.cottonalto9.chatgpt.site/suporte/) responderam HTTP 200 na preparação. A cópia local explica conta, informações técnicas, uso local, sincronização condicional, exclusão e fornecedores. Não houve nova publicação do site nesta rodada.

Fontes: [Google Sign-In e App Privacy](https://developers.google.com/identity/sign-in/ios/app-privacy), [Firebase e coleta para App Store](https://firebase.google.com/docs/ios/app-store-data-collection), [privacidade no Firebase](https://firebase.google.com/support/privacy), [razões exigidas para APIs](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitype).
