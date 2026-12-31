# Privacidade e suporte do ApoisVamo Recife

Publicado em 30 de dezembro de 2026, com acesso público sem autenticação. Responsável: Italo Cristovao Regis da Rocha. Contato: apoisvamorecife@gmail.com.

- Site: https://apoisvamo-recife.cottonalto9.chatgpt.site/
- Política: https://apoisvamo-recife.cottonalto9.chatgpt.site/privacidade/
- Suporte: https://apoisvamo-recife.cottonalto9.chatgpt.site/suporte/

`conteudo.json` é a fonte dos textos de privacidade e suporte. `gerar.py` gera páginas HTML estáticas, sem formulário, analytics, fontes externas ou publicidade. O script bloqueia a geração quando nome/e-mail não estão preenchidos.

Para atualizar: editar `conteudo.json`, gerar com `python3 gerar.py` e publicar `dist/` no mesmo projeto Sites (`appgprj_6b357229b5308191b33b967fdc2f7cff`). Manter a cópia `ExploreRecife/Recursos/Dados/InformacoesInstitucionais.json` sincronizada e atualizar a data quando o texto mudar. O recurso está incluído no target e é lido por `PaginaInstitucional`, inclusive offline.

Integração concluída: política completa e suporte nas configurações do perfil, além de links no formulário de login/cadastro antes da autenticação. No App Store Connect, preencher Privacy Policy URL com o endereço de privacidade e Support URL com o endereço de suporte acima. A publicação dessas páginas não envia nem publica o binário do aplicativo na App Store.

Antes da publicação, confirmar a veracidade dos textos e a operação do canal de e-mail. O conteúdo descreve o código atual e não substitui a revisão de bases legais, contratos de fornecedores e mecanismos de transferência internacional aplicáveis ao responsável. A publicação de uma política não comprova, sozinha, conformidade integral com a LGPD.

Validação: publicação Sites concluída com sucesso; GET sem credenciais retornou HTTP 200 na home e nas duas páginas; nome e e-mail confirmados no HTML; navegação e assets verificados; JSON carregado do bundle com os dados corretos; previews do app conferidos; build sem erros. Não foi enviado e-mail de teste ao contato de suporte.
