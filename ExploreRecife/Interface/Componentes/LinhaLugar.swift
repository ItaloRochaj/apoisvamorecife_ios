import SwiftUI

struct LinhaLugar: View {
    let lugar: Lugar
    @Environment(\.dynamicTypeSize) private var tipo
    var body: some View {
        HStack(spacing: 10) {
            if !tipo.isAccessibilitySize {
                CarrosselLugar(lugar: lugar, compacto: true)
                    .frame(width: 85, height: 90)
                    .clipShape(RoundedRectangle(cornerRadius: 15))
            }
            NavigationLink { Detalhes(lugar: lugar) } label: {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(lugar.name).font(.headline)
                        Text(lugar.area).font(.subheadline).foregroundStyle(.secondary)
                        Text(lugar.tipo + (lugar.free ? " · Grátis" : ""))
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }.contentShape(Rectangle())
            }.buttonStyle(.plain)
            Coracao(lugar: lugar, flutuante: false)
        }.padding(.vertical, 9)
        Divider()
    }
}
