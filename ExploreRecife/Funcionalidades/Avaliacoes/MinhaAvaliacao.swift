import SwiftUI

struct MinhaAvaliacao: View {
    @EnvironmentObject private var guia: Guia
    @State private var editar = false
    let lugar: Lugar
    var body: some View {
        let atual = guia.avaliacoes[lugar.id]
        VStack(alignment: .leading, spacing: 0) {
            Button { editar = true } label: {
                HStack {
                    Image(systemName: "bubble.left")
                    Text(atual == nil ? "Avaliar e comentar" : "Minha avaliação").font(.subheadline.bold())
                    Spacer()
                    if atual == nil { Image(systemName: "chevron.right") }
                    else { Text("Editar").font(.subheadline) }
                }.frame(minHeight: 48).contentShape(Rectangle())
            }
            if let texto = atual?.comentario, !texto.isEmpty {
                Text(verbatim: texto).font(.subheadline).textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true).padding(.bottom, 14)
            }
        }
        .padding(.horizontal, 15)
        .background(.blue.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
        .sheet(isPresented: $editar) { EditorAvaliacao(lugar: lugar, atual: atual) }
    }
}
