import SwiftUI

struct AbrirGuia: View {
    let pagina: Int
    @State private var visivel = false
    var body: some View {
        Button {
            visivel = true
        } label: {
            HStack {
                Label("Guia de museus e galerias", systemImage: "book")
                Spacer()
                Text("p. \(pagina)").font(.caption.bold())
                Image(systemName: "arrow.up.right")
            }.frame(minHeight: 44)
        }
        .sheet(isPresented: $visivel) { Caderno(pagina: pagina) }
    }
}

// Para as entradas sem foto própria, uma composição gráfica identifica o tema.
