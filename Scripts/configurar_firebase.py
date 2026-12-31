#!/usr/bin/env python3
"""Instala a configuração iOS do Firebase e registra o retorno OAuth do Google."""

import argparse
import plistlib
import re
from pathlib import Path


def configurar(origem: Path, raiz: Path) -> None:
    dados = origem.read_bytes()
    configuracao = plistlib.loads(dados)
    obrigatorias = ("API_KEY", "GOOGLE_APP_ID", "PROJECT_ID", "BUNDLE_ID", "CLIENT_ID", "REVERSED_CLIENT_ID")
    if not all(isinstance(configuracao.get(chave), str) and configuracao[chave].strip() for chave in obrigatorias):
        raise ValueError("Baixe o GoogleService-Info.plist após habilitar o provedor Google no Firebase.")

    projeto = raiz / "ExploreRecife.xcodeproj/project.pbxproj"
    texto = projeto.read_text()
    bundle_ids = set(re.findall(r'PRODUCT_BUNDLE_IDENTIFIER = "?([^;"\s]+)"?;', texto))
    if configuracao["BUNDLE_ID"] not in bundle_ids:
        raise ValueError("O BUNDLE_ID do arquivo não corresponde ao target ExploreRecife.")
    esquema = configuracao["REVERSED_CLIENT_ID"]
    if esquema != ".".join(reversed(configuracao["CLIENT_ID"].split("."))):
        raise ValueError("CLIENT_ID e REVERSED_CLIENT_ID não correspondem.")

    info_path = raiz / "Configuracao/Info.plist"
    info = plistlib.loads(info_path.read_bytes())
    tipos = [tipo for tipo in info.get("CFBundleURLTypes", []) if tipo.get("CFBundleURLName") != "google"]
    tipos.append({"CFBundleURLName": "google", "CFBundleTypeRole": "Editor", "CFBundleURLSchemes": [esquema]})
    info["CFBundleURLTypes"] = tipos
    info["GIDClientID"] = configuracao["CLIENT_ID"]

    if "/* GoogleService-Info.plist in Resources */ =" not in texto:
        texto = texto.replace("/* End PBXBuildFile section */", '\t\tFA1100000000000000000031 /* GoogleService-Info.plist in Resources */ = {isa = PBXBuildFile; fileRef = FA1100000000000000000032 /* GoogleService-Info.plist */; };\n/* End PBXBuildFile section */')
        texto = texto.replace("/* End PBXFileReference section */", '\t\tFA1100000000000000000032 /* GoogleService-Info.plist */ = {isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = "GoogleService-Info.plist"; sourceTree = "<group>"; };\n/* End PBXFileReference section */')
        grupo_recursos = re.search(r'/\* Recursos \*/ = \{\s*isa = PBXGroup;\s*children = \(\n', texto)
        ancora_recursos = "\t\t\t\tDECAF0000000000000000002 /* GuiaRecife.pdf in Resources */,"
        if grupo_recursos is None or ancora_recursos not in texto:
            raise ValueError("Não foi possível localizar o grupo e a fase Resources do app.")
        posicao = grupo_recursos.end()
        texto = texto[:posicao] + '\t\t\t\tFA1100000000000000000032 /* GoogleService-Info.plist */,\n' + texto[posicao:]
        texto = texto.replace(ancora_recursos, '\t\t\t\tFA1100000000000000000031 /* GoogleService-Info.plist in Resources */,\n' + ancora_recursos, 1)

    (raiz / "ExploreRecife/Recursos/GoogleService-Info.plist").write_bytes(dados)
    info_path.write_bytes(plistlib.dumps(info))
    projeto.write_text(texto)
    print("Firebase configurado; arquivo incluído no target e retorno Google registrado.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("arquivo", type=Path, help="Caminho do GoogleService-Info.plist baixado do Firebase")
    argumentos = parser.parse_args()
    configurar(argumentos.arquivo, Path(__file__).resolve().parents[1])
