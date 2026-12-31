import Foundation
import SwiftData

@Model
final class EstadoSincronizacaoLocal {
    @Attribute(.unique) var usuarioID: String
    var base: Data?
    var versaoLocal: Int = 0
    var pendente: Bool = false
    var habilitada: Bool = false

    init(usuarioID: String) { self.usuarioID = usuarioID }
}
