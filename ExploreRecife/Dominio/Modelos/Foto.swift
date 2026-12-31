import Foundation

struct Foto: Decodable, Hashable {
    let key, author, license: String
    let url, source: URL?
    let symbol: String?

    // Avisos editoriais permanecem no catálogo, separados dos créditos exibidos.
    var licencaParaExibicao: String? {
        guard !license.localizedCaseInsensitiveContains("direitos reservados"),
              !license.localizedCaseInsensitiveContains("licenciar antes da publicação") else {
            return nil
        }
        return license
    }
}
