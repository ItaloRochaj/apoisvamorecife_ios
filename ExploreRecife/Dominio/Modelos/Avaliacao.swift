import Foundation

struct Avaliacao: Codable, Equatable {
    static let limite = 280
    var estrelas: Int?
    var comentario: String

    static func carregar() -> [String: Avaliacao] {
        guard let dados = UserDefaults.standard.data(forKey: "avaliacoes.v1") else { return [:] }
        return (try? JSONDecoder().decode([String: Avaliacao].self, from: dados)) ?? [:]
    }

    static func salvar(_ todas: [String: Avaliacao]) {
        if let dados = try? JSONEncoder().encode(todas) {
            UserDefaults.standard.set(dados, forKey: "avaliacoes.v1")
        }
    }
}
