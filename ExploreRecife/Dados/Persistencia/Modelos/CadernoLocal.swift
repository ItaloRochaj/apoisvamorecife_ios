import Foundation
import SwiftData

@Model
final class CadernoLocal {
    @Attribute(.unique) var id: String
    var favoritos: [String]
    var avaliacoes: Data

    init(id: String, favoritos: [String], avaliacoes: Data) {
        self.id = id
        self.favoritos = favoritos
        self.avaliacoes = avaliacoes
    }
}
