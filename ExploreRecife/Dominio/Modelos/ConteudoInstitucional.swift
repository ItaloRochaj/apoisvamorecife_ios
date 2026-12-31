import Foundation

struct ConteudoInstitucional: Decodable {
    struct Secao: Decodable, Identifiable {
        let id: String
        let titulo: String
        let paragrafos: [String]
    }

    let app: String
    let versao: String
    let atualizacao: String
    let responsavel: String
    let email: String
    let siteURL: URL?
    let privacidade: [Secao]
    let suporte: [Secao]

    static func carregar(bundle: Bundle = .main) -> ConteudoInstitucional? {
        guard let url = bundle.url(forResource: "InformacoesInstitucionais", withExtension: "json"),
              let dados = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(ConteudoInstitucional.self, from: dados)
    }

    var contatoURL: URL? {
        var componentes = URLComponents()
        componentes.scheme = "mailto"
        componentes.path = email
        componentes.queryItems = [URLQueryItem(name: "subject", value: "Suporte e privacidade · ApoisVamo Recife")]
        return componentes.url
    }
}
