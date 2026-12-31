#!/bin/zsh
set -eu
cd "${0:A:h}"

task="${1:-validar}"
archive="${2:-Arquivos/ApoisVamoRecife.xcarchive}"
app="$archive/Products/Applications/ExploreRecife.app"
if [[ ! -d "$app" ]]; then
    print -u2 "Gere primeiro o Archive assinado em Arquivos/ApoisVamoRecife.xcarchive."
    exit 2
fi
if ! codesign --verify --deep --strict "$app"; then
    print -u2 "Archive sem assinatura válida. Operação interrompida antes de contactar a Apple."
    exit 2
fi
case "$task" in
    validar)
        options="ExportOptions-Validacao.plist"
        ;;
    enviar)
        options="ExportOptions-TestFlight.plist"
        ;;
    *)
        print -u2 "Uso: ./testflight.sh validar|enviar [caminho-do-archive-assinado]"
        exit 2
        ;;
esac
mkdir -p Exportacao
xcodebuild -exportArchive -archivePath "$archive" \
    -exportPath Exportacao -exportOptionsPlist "$options" -allowProvisioningUpdates
