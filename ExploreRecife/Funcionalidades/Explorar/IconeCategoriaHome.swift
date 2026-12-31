import SwiftUI

struct IconeCategoriaHome: View {
    let categoria: String
    let selecionado: Bool

    private var estilo: (imagem: String, cor: Color) {
        switch categoria {
        case "Cultura":
            return ("categoriaCultura", Color(red: 0.14, green: 0.32, blue: 0.66))
        case "Bares":
            return ("categoriaBares", Color(red: 0.86, green: 0.32, blue: 0.10))
        case "Pubs":
            return ("categoriaPubs", Color(red: 0.66, green: 0.42, blue: 0.06))
        case "Restaurantes":
            return ("categoriaRestaurantes", Color(red: 0.04, green: 0.45, blue: 0.33))
        case "Galerias":
            return ("categoriaGalerias", Color(red: 0.49, green: 0.31, blue: 0.67))
        default:
            return ("", Color.pigmento(categoria))
        }
    }

    var body: some View {
        Group {
            if estilo.imagem.isEmpty {
                Image(systemName: Lugar.icone(categoria))
                    .font(.title3.weight(.semibold))
            } else {
                Image(estilo.imagem)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            }
        }
        .foregroundStyle(estilo.cor)
        .frame(width: 46, height: 46)
        .background(Color(uiColor: .systemBackground), in: RoundedRectangle(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .fill(estilo.cor.opacity(selecionado ? 0.08 : 0))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    selecionado ? estilo.cor : Color.gray.opacity(0.18),
                    lineWidth: selecionado ? 2 : 1
                )
        }
        .accessibilityHidden(true)
    }
}
