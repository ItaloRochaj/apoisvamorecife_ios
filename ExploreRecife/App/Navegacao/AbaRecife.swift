import SwiftUI

enum AbaRecife: Int, CaseIterable, Identifiable {
    case explorar, mapa, eventos, favoritos, perfil
    var id: Int { rawValue }
    var titulo: String {
        switch self {
        case .explorar: return "Explorar"
        case .mapa: return "Mapa"
        case .eventos: return "Eventos"
        case .favoritos: return "Favoritos"
        case .perfil: return "Perfil"
        }
    }
}
