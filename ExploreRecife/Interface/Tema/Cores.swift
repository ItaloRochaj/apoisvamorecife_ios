import SwiftUI

extension Color {
    static let oceano = Color(red: 0.10, green: 0.25, blue: 0.79)
    static let sol = Color(red: 0.97, green: 0.46, blue: 0.12)
    static let mata = Color(red: 0.10, green: 0.34, blue: 0.24)
    static let papel = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.055, green: 0.069, blue: 0.10, alpha: 1)
                : UIColor(red: 0.985, green: 0.977, blue: 0.954, alpha: 1)
        })
    static let tinta = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.56, green: 0.75, blue: 1, alpha: 1)
                : UIColor(red: 0.09, green: 0.22, blue: 0.73, alpha: 1)
        })

    static func pigmento(_ categoria: String) -> Color {
        switch categoria {
        case "Bares", "História": return Color(red: 0.73, green: 0.25, blue: 0.045)
        case "Restaurantes", "Ao ar livre": return .mata
        case "Pubs", "Hospedagem": return Color(red: 0.22, green: 0.13, blue: 0.56)
        default: return .oceano
        }
    }
    static let apoio = Color(uiColor: .secondarySystemBackground)
}
