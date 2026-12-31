#!/usr/bin/env python3
"""Cria uma conta real exclusiva de revisão, somente com autorização explícita."""
import argparse
import json
import os
import plistlib
import secrets
import urllib.error
import urllib.request
from pathlib import Path


def main():
    root = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--email")
    parser.add_argument("--criar-e-enviar-confirmacao", action="store_true")
    parser.add_argument("--verificar-confirmacao", action="store_true")
    args = parser.parse_args()
    config = plistlib.loads((root.parent / "ExploreRecife/Recursos/GoogleService-Info.plist").read_bytes())
    if config.get("PROJECT_ID") != "apoisvamorecife":
        raise SystemExit("Projeto inesperado. Operação bloqueada.")
    private = root / ".local"
    account_file = private / "conta-revisao.json"

    def request(operation, body):
        url = f"https://identitytoolkit.googleapis.com/v1/{operation}?key={config['API_KEY']}"
        req = urllib.request.Request(url, json.dumps(body).encode(),
                                     {"Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=30) as response:
                return json.load(response)
        except urllib.error.HTTPError as error:
            payload = json.loads(error.read())
            code = payload.get("error", {}).get("message", "HTTP_ERROR")
            raise RuntimeError(f"Firebase recusou a operação: {code}") from None

    def save(value):
        temporary = private / "conta-revisao.tmp"
        descriptor = os.open(temporary, os.O_CREAT | os.O_WRONLY | os.O_TRUNC, 0o600)
        with os.fdopen(descriptor, "w") as stream:
            json.dump(value, stream, ensure_ascii=False, indent=2)
            stream.write("\n")
        os.chmod(temporary, 0o600)
        temporary.replace(account_file)

    if args.verificar_confirmacao:
        if not account_file.exists():
            raise SystemExit("Crie a conta autorizada antes de verificar.")
        account = json.loads(account_file.read_text())
        session = request("accounts:signInWithPassword", {
            "email": account["email"], "password": account["password"], "returnSecureToken": True})
        user = request("accounts:lookup", {"idToken": session["idToken"]})["users"][0]
        account["emailVerified"] = user.get("emailVerified", False)
        save(account)
        print("Confirmação real verificada." if account["emailVerified"]
              else "E-mail ainda não confirmado: abra o link recebido e repita a verificação.")
        return 0 if account["emailVerified"] else 2

    if not args.criar_e_enviar_confirmacao:
        parser.error("A criação e o envio reais exigem --criar-e-enviar-confirmacao e --email autorizado.")
    if not args.email or "@" not in args.email or args.email.endswith((".invalid", ".example")):
        parser.error("Informe um e-mail real controlado pelo responsável e autorizado a receber o link.")
    if account_file.exists():
        raise SystemExit("Arquivo de conta já existe. Ele não será sobrescrito e a conta não será recriada.")
    private.mkdir(mode=0o700, exist_ok=True)
    os.chmod(private, 0o700)
    password = secrets.token_urlsafe(24)
    user = request("accounts:signUp", {"email": args.email.strip(), "password": password,
                                       "returnSecureToken": True})
    account = {"projectID": config["PROJECT_ID"], "email": args.email.strip(),
               "password": password, "uid": user["localId"], "emailVerified": False,
               "purpose": "Conta exclusiva para revisão da Apple; não usar dados pessoais."}
    # Preserva a credencial antes de solicitar e-mail, mesmo se a rede falhar nessa etapa.
    save(account)
    request("accounts:sendOobCode", {"requestType": "VERIFY_EMAIL", "idToken": user["idToken"]})
    print("Conta real criada e confirmação enviada ao endereço autorizado.")
    print("Credenciais guardadas com permissão 600 em Distribuicao/.local/conta-revisao.json.")
    print("Abra o link recebido e execute --verificar-confirmacao. Não publique esse arquivo.")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (RuntimeError, urllib.error.URLError) as error:
        raise SystemExit(str(error)) from None
