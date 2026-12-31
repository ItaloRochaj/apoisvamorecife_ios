import SwiftUI

struct NotaLugar: View {
    @EnvironmentObject private var guia: Guia
    @State private var editar = false
    let lugar: Lugar
    var compacta = false

    private var nota: Int? { guia.avaliacoes[lugar.id]?.estrelas }

    var body: some View {
        Button { editar = true } label: {
            HStack(spacing: compacta ? 3 : 5) {
                Image(systemName: nota == nil ? "star" : "star.fill")
                    .foregroundStyle(nota == nil ? Color(red: 0.62, green: 0.35, blue: 0.0) : Color(red: 1, green: 0.72, blue: 0))
                if let nota {
                    Text("\(nota) / 5")
                        .monospacedDigit()
                        .foregroundStyle(Color(red: 0.07, green: 0.13, blue: 0.22))
                }
            }
            .font(.system(size: compacta ? 11 : 13, weight: .bold))
            .padding(.vertical, compacta ? 6 : 10).padding(.horizontal, compacta ? 6 : 10)
            .background(.white.opacity(0.97), in: Capsule())
            .shadow(color: .black.opacity(0.12), radius: 4, y: 1)
            .frame(minWidth: 44, minHeight: 44, alignment: .topLeading)
            .contentShape(Rectangle())
        }.buttonStyle(.plain)
        .accessibilityLabel("Avaliar " + lugar.name)
        .accessibilityValue(nota.map { "\($0) de 5 estrelas" } ?? "Sem nota. Escolha de 1 a 5 estrelas")
        .sheet(isPresented: $editar) { EditorAvaliacao(lugar: lugar, atual: guia.avaliacoes[lugar.id]) }
    }
}
