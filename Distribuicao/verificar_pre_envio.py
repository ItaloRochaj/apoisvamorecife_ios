#!/usr/bin/env python3
"""Verificação local reproduzível. Não substitui Validate App/App Review da Apple."""
import argparse
import datetime
import json
import plistlib
import struct
import subprocess
from pathlib import Path


def png_info(path):
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"PNG inválido: {path.name}")
    width, height, _, color, _, _, _ = struct.unpack(">IIBBBBB", data[16:29])
    return {"width": width, "height": height, "alpha": color in (4, 6)}


def image_info(path):
    if path.suffix.lower() == ".png":
        return png_info(path)
    data = path.read_bytes()
    if data[:2] != b"\xff\xd8":
        raise ValueError(f"JPEG inválido: {path.name}")
    position = 2
    frames = {0xC0, 0xC1, 0xC2, 0xC3, 0xC5, 0xC6, 0xC7,
              0xC9, 0xCA, 0xCB, 0xCD, 0xCE, 0xCF}
    while position < len(data):
        if data[position] != 0xFF:
            raise ValueError(f"Marcador JPEG inválido: {path.name}")
        while data[position] == 0xFF:
            position += 1
        marker = data[position]
        position += 1
        if marker in frames:
            height, width = struct.unpack(">HH", data[position + 3:position + 7])
            return {"width": width, "height": height, "alpha": False}
        if marker in (0xD9, 0xDA):
            break
        position += int.from_bytes(data[position:position + 2], "big")
    raise ValueError(f"Dimensões JPEG não encontradas: {path.name}")


def main():
    folder = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--archive", type=Path,
                        default=folder / "Arquivos/ApoisVamoRecife-SemAssinatura.xcarchive")
    parser.add_argument("--exigir-distribuicao", action="store_true")
    args = parser.parse_args()
    checks, errors, warnings = {}, [], []
    limits = {"nome.txt": 30, "subtitulo.txt": 30, "palavras-chave.txt": 100,
              "texto-promocional.txt": 170, "descricao.txt": 4000}
    for name, limit in limits.items():
        value = (folder / "Metadados/pt-BR" / name).read_text().strip()
        checks[name] = {"characters": len(value), "limit": limit,
                        "valid": 0 < len(value) <= limit}
        if not checks[name]["valid"]:
            errors.append(f"Campo {name} fora do limite.")

    app = args.archive / "Products/Applications/ExploreRecife.app"
    if not app.exists():
        errors.append("Archive de iPhone não encontrado.")
    else:
        info = plistlib.loads((app / "Info.plist").read_bytes())
        checks["artifact"] = {key: info.get(key) for key in (
            "CFBundleDisplayName", "CFBundleIdentifier", "CFBundleShortVersionString",
            "CFBundleVersion", "MinimumOSVersion", "UIDeviceFamily",
            "CFBundleSupportedPlatforms", "ITSAppUsesNonExemptEncryption")}
        if info.get("CFBundleDisplayName") != "ApoisVamo Recife":
            errors.append("Nome exibido diferente do nome aprovado.")
        if info.get("CFBundleSupportedPlatforms") != ["iPhoneOS"]:
            errors.append("Archive não é de dispositivo iOS.")
        firebase = plistlib.loads((app / "GoogleService-Info.plist").read_bytes())
        schemes = [scheme for entry in info.get("CFBundleURLTypes", [])
                   for scheme in entry.get("CFBundleURLSchemes", [])]
        checks["firebaseBundleMatches"] = firebase.get("BUNDLE_ID") == info.get("CFBundleIdentifier")
        checks["googleCallbackMatches"] = firebase.get("REVERSED_CLIENT_ID") in schemes
        checks["productionProject"] = not str(firebase.get("PROJECT_ID", "")).startswith("demo-")
        for key in ("firebaseBundleMatches", "googleCallbackMatches", "productionProject"):
            if not checks[key]:
                errors.append(f"Configuração inconsistente: {key}.")
        manifest_path = app / "PrivacyInfo.xcprivacy"
        if not manifest_path.exists():
            errors.append("Manifesto de privacidade do app ausente.")
        else:
            manifest = plistlib.loads(manifest_path.read_bytes())
            reasons = {entry["NSPrivacyAccessedAPIType"]: entry["NSPrivacyAccessedAPITypeReasons"]
                       for entry in manifest.get("NSPrivacyAccessedAPITypes", [])}
            checks["userDefaultsReason"] = "CA92.1" in reasons.get("NSPrivacyAccessedAPICategoryUserDefaults", [])
            if not checks["userDefaultsReason"]:
                errors.append("Justificativa UserDefaults ausente.")
        manifests = []
        for path in app.rglob("PrivacyInfo.xcprivacy"):
            content = plistlib.loads(path.read_bytes())
            manifests.append({"path": str(path.relative_to(app)), "content": content})
        checks["privacyManifestCount"] = len(manifests)
        checks["sdkPrivacyDeclarations"] = manifests
        sync = json.loads((app / "SincronizacaoNuvem.json").read_text())
        checks["cloudSyncEnabled"] = sync.get("habilitada", False)
        binary = (app / info["CFBundleExecutable"]).read_bytes()
        checks["debugAuthStringsAbsent"] = all(value not in binary for value in (
            b"demo-apoisvamo-qa", b"fake-api-key", b"APV_QA_AUTH_EMULATOR", b"APV_QA_SCREENSHOTS"))
        if not checks["debugAuthStringsAbsent"]:
            errors.append("Encontrado marcador de ambiente QA no binário Release.")
        signature = subprocess.run(["codesign", "--verify", "--deep", "--strict", str(app)],
                                   capture_output=True, text=True)
        checks["signatureVerifiedLocally"] = signature.returncode == 0
        if signature.returncode:
            warnings.append("Archive técnico sem assinatura: não pode ser enviado ao TestFlight.")
        checks["dSYMPresent"] = (args.archive / "dSYMs/ExploreRecife.app.dSYM").exists()

    icon = folder.parent / "ExploreRecife/Recursos/Assets.xcassets/AppIcon.appiconset/AppIcon.png"
    checks["appIcon"] = png_info(icon)
    if checks["appIcon"] != {"width": 1024, "height": 1024, "alpha": False}:
        errors.append("Ícone precisa ser 1024×1024 sem canal alpha.")
    screenshots = []
    accepted = {(1206, 2622), (1179, 2556), (1320, 2868), (1290, 2796), (1260, 2736)}
    for path in sorted((folder / "Screenshots").rglob("*")):
        if path.suffix.lower() not in (".png", ".jpg", ".jpeg") or "Evidencias" in path.parts:
            continue
        data = image_info(path)
        data["path"] = str(path.relative_to(folder))
        screenshots.append(data)
        if data["alpha"] or (data["width"], data["height"]) not in accepted:
            errors.append(f"Screenshot incompatível: {path.name}.")
    checks["screenshots"] = screenshots
    if not screenshots:
        errors.append("Screenshots nativos ainda não disponíveis.")

    blockers = []
    if not checks.get("signatureVerifiedLocally", False):
        blockers.append("Assinatura válida não comprovada: equipe/certificado/provisionamento adiados pelo responsável.")
    blockers.extend(["Validação da Apple e upload não são executados por este verificador.",
                     "Conta real, telefone e cadastro dos materiais no App Store Connect adiados pelo responsável.",
                     "Rever testes reais do item 8 e autorizações de conteúdo antes da distribuição."])
    report = {"generatedAt": datetime.datetime.now().astimezone().isoformat(),
              "scope": "preflight local; não é validação ou aprovação da Apple",
              "archive": str(args.archive), "localChecksPassed": not errors,
              "appleValidationCompleted": False, "uploadedToTestFlight": False,
              "checks": checks, "errors": errors, "warnings": warnings,
              "distributionBlockers": blockers}
    output = folder / "Logs/preflight.json"
    output.parent.mkdir(exist_ok=True)
    output.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n")
    print(json.dumps({"localChecksPassed": not errors, "errors": errors,
                      "screenshots": len(screenshots), "report": str(output),
                      "appleValidationCompleted": False, "uploadedToTestFlight": False},
                     ensure_ascii=False, indent=2))
    return 1 if errors else (2 if args.exigir_distribuicao else 0)


if __name__ == "__main__":
    raise SystemExit(main())
