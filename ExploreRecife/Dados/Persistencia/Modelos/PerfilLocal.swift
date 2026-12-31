import Foundation
import SwiftData

@Model
final class PerfilLocal {
    @Attribute(.unique) var usuarioID: String
    var nome: String
    var email: String
    @Attribute(.externalStorage) var foto: Data?
    // Campo opcional permite migrar perfis existentes sem apagar fotos ou identidade.
    var dadosComplementares: Data? = nil

    init(usuarioID: String, nome: String, email: String, foto: Data? = nil) {
        self.usuarioID = usuarioID
        self.nome = nome
        self.email = email
        self.foto = foto
    }
}
