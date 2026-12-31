import UIKit

/// Alterna categorias sem deixar que a quantidade maior de museus domine os destaques.
enum SelecaoDestaques {
    static func organizar(_ lugares: [Lugar]) -> [Lugar] {
        let elegiveis = lugares.filter { lugar in
            let fotos = lugar.photos
            return fotos.count >= 2
                && Set(fotos.map(\.key)).count == fotos.count
                && fotos.allSatisfy { $0.symbol == nil && UIImage(named: $0.key) != nil }
        }
        let grupos = Dictionary(grouping: elegiveis, by: \.category)
        let categorias = Lugar.categorias.filter { grupos[$0]?.isEmpty == false }
        let rodadas = grupos.values.map(\.count).max() ?? 0
        var sequencia: [Lugar] = []
        for rodada in 0..<rodadas {
            for categoria in categorias {
                guard let grupo = grupos[categoria], !grupo.isEmpty else { continue }
                sequencia.append(grupo[rodada % grupo.count])
            }
        }
        return sequencia
    }
}
