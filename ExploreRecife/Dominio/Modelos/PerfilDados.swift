import Foundation

struct RoteiroPerfil: Identifiable, Codable, Equatable {
    var id = UUID()
    var nome = ""
    var paradas: [String] = []

    mutating func alternar(_ lugar: String) {
        guard !lugar.isEmpty else { return }
        if paradas.contains(lugar) {
            paradas.removeAll { $0 == lugar }
        } else {
            paradas.append(lugar)
        }
    }

    func progresso(_ visitas: [String]) -> Int {
        Set(paradas).intersection(visitas).count
    }
}

struct DadosPerfil: Codable, Equatable {
    var nome: String
    var cidade: String
    var visitas: [String] = []
    var roteiros: [RoteiroPerfil] = []
    var interesses: [String] = []

    var recentes: [String] { Array(visitas.prefix(3)) }

    mutating func registrar(_ id: String) {
        guard !id.isEmpty, !visitas.contains(id) else { return }
        visitas.insert(id, at: 0)
    }

    mutating func remover(_ id: String) {
        visitas.removeAll { $0 == id }
    }

    mutating func alternar(_ id: String) {
        if visitas.contains(id) { remover(id) } else { registrar(id) }
    }

    mutating func salvar(_ roteiro: RoteiroPerfil) {
        var novo = roteiro
        novo.nome = novo.nome.trimmingCharacters(in: .whitespacesAndNewlines)
        var vistos = Set<String>()
        novo.paradas = novo.paradas.filter { !$0.isEmpty && vistos.insert($0).inserted }
        guard !novo.nome.isEmpty, !novo.paradas.isEmpty else { return }
        if let i = roteiros.firstIndex(where: { $0.id == novo.id }) {
            roteiros[i] = novo
        } else {
            roteiros.insert(novo, at: 0)
        }
    }
}
