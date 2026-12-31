"""Gera as páginas estáticas e o JSON compartilhado com o app, sem dependências."""
import html
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = json.loads((ROOT / "conteudo.json").read_text())
if not DATA.get("responsavel") or not DATA.get("email"):
    raise SystemExit("Informe responsavel e email em conteudo.json antes de gerar a publicação.")
if not re.fullmatch(r"[^\s@]+@[^\s@]+\.[^\s@]+", DATA["email"]):
    raise SystemExit("O e-mail público precisa ser válido.")

DIST = ROOT / "dist"
esc = html.escape
contact = '<a href="mailto:' + esc(DATA["email"], quote=True) + '">' + esc(DATA["email"]) + '</a>'


def page(title, intro, body, current=""):
    nav = []
    for route, label in [("/", "Início"), ("/privacidade/", "Privacidade"), ("/suporte/", "Suporte")]:
        active = ' aria-current="page"' if route == current else ""
        nav.append(f'<a href="{route}"{active}>{label}</a>')
    return f'''<!doctype html>
<html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>{esc(title)} | ApoisVamo Recife</title><meta name="description" content="{esc(intro, quote=True)}">
<meta name="color-scheme" content="light"><link rel="icon" href="/assets/logo.png"><link rel="stylesheet" href="/assets/site.css"></head>
<body><a class="skip" href="#conteudo">Ir para o conteúdo</a>
<header><a class="brand" href="/"><img src="/assets/logo.png" width="48" height="48" alt=""><span>ApoisVamo <strong>Recife</strong></span></a>
<nav aria-label="Navegação principal">{' '.join(nav)}</nav></header>
<main id="conteudo"><div class="intro"><p class="eyebrow">APOISVAMO RECIFE</p><h1>{esc(title)}</h1><p class="lede">{esc(intro)}</p></div>
{body}</main><footer><span>ApoisVamo Recife · {esc(DATA['responsavel'])}</span><span>{contact}</span><span>Atualizado em {esc(DATA['atualizacao'])}</span></footer></body></html>'''


def sections(items):
    return ''.join('<section id="' + esc(item['id'], quote=True) + '"><h2>' + esc(item['titulo']) + '</h2>' + ''.join('<p>' + esc(p) + '</p>' for p in item['paragrafos']) + '</section>' for item in items)


identity = f'<aside class="contact"><h2>Responsável e contato</h2><p>{esc(DATA["responsavel"])}</p><p>Suporte e privacidade: {contact}</p></aside>'
privacy_links = '''<section><h2>Políticas dos serviços utilizados</h2><ul><li><a href="https://firebase.google.com/support/privacy">Privacidade e segurança do Firebase</a></li><li><a href="https://policies.google.com/privacy?hl=pt-BR">Política de privacidade do Google</a></li><li><a href="https://www.apple.com/br/legal/privacy/">Política de privacidade da Apple</a></li><li><a href="https://www.gov.br/anpd/pt-br">Autoridade Nacional de Proteção de Dados</a></li></ul></section>'''
pages = {
    'index.html': page('Seu guia. Sua privacidade.', 'Informações claras sobre seus dados e ajuda para usar o ApoisVamo Recife.',
       '<div class="choices"><a class="choice" href="/privacidade/"><span class="tag">SEUS DADOS</span><h2>Política de privacidade</h2><p>Entenda o que fica no aparelho, como funciona sua conta e quais são suas escolhas.</p><span class="cta">Ler a política</span></a><a class="choice" href="/suporte/"><span class="tag">PODEMOS AJUDAR</span><h2>Central de suporte</h2><p>Ajuda com acesso, e-mail, roteiros, mapas e exclusão da conta.</p><span class="cta">Encontrar ajuda</span></a></div>' + identity, '/'),
    'privacidade/index.html': page('Política de privacidade', 'Como tratamos seus dados no aplicativo e nestas páginas. Versão de ' + DATA['atualizacao'] + '.', identity + sections(DATA['privacidade']) + privacy_links, '/privacidade/'),
    'suporte/index.html': page('Como podemos ajudar?', 'Encontre orientações para sua conta e seu guia pessoal. Se precisar, fale diretamente com o suporte.',
       '<aside class="contact"><h2>Fale com o suporte</h2><p>' + contact + '</p><p>Informe a versão do app, o modelo do aparelho e uma descrição do problema. Não envie senhas, códigos de verificação ou links de recuperação.</p><p>Para privacidade, descreva qual direito ou providência deseja solicitar.</p></aside>' + sections(DATA['suporte']), '/suporte/'),
    '404.html': page('Página não encontrada', 'O endereço pode ter mudado.', '<p><a class="cta" href="/">Voltar ao início</a></p>'),
}
for name, document in pages.items():
    path = DIST / name
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(document)
(DIST / 'conteudo.json').write_text(json.dumps(DATA, ensure_ascii=False, indent=2) + '\n')
print('Páginas geradas: início, privacidade, suporte e página de erro.')
