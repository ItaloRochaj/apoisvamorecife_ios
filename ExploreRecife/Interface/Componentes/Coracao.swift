import SwiftUI

struct Coracao: View {
    @EnvironmentObject private var guia: Guia
    let lugar: Lugar
    var flutuante = true
    var salvo: Bool { guia.salvos.contains(lugar.id) }
    var body: some View {
        Button { guia.alternar(lugar) } label: {
            Image(systemName: salvo ? "heart.fill" : "heart")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(salvo ? Color.pink : (flutuante ? Color.black : Color.primary))
                .frame(width: 37, height: 37)
                .background(flutuante ? Color.white.opacity(0.96) : Color.clear, in: Circle())
                .frame(width: 44, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel((salvo ? "Remover dos favoritos, " : "Salvar, ") + lugar.name)
    }
}
