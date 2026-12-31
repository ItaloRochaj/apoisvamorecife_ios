import PDFKit
import SwiftUI

struct Caderno: View {
    @Environment(\.dismiss) private var fechar
    @State private var pagina: Int
    @State private var ingles = false
    @State private var documento: PDFDocument?

    init(pagina: Int) {
        _pagina = State(initialValue: min(max(pagina, 3), 29))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                if let documento {
                    Picker("Idioma do guia", selection: $ingles) {
                        Text("Português").tag(false)
                        Text("English").tag(true)
                    }.pickerStyle(.segmented).padding(.horizontal)
                    // As referências mantêm a numeração original após remover as duas primeiras páginas.
                    PaginaPDF(documento: documento, indice: pagina - 3 + (ingles ? 29 : 0))
                    HStack {
                        Button {
                            pagina -= 1
                        } label: {
                            Image(systemName: "arrow.left").frame(width: 44, height: 44)
                        }.disabled(pagina == 3).accessibilityLabel("Página anterior")
                        Spacer()
                        Text("Página \(pagina) de 29").font(.subheadline).monospacedDigit()
                        Spacer()
                        Button {
                            pagina += 1
                        } label: {
                            Image(systemName: "arrow.right").frame(width: 44, height: 44)
                        }.disabled(pagina == 29).accessibilityLabel("Próxima página")
                    }.padding(.horizontal)
                } else {
                    ContentUnavailableView("Guia indisponível", systemImage: "book.closed")
                }
            }
            .background(Color.papel)
            .navigationTitle("Museus e galerias")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Fechar") { fechar() } }
            .onAppear {
                if let url = Bundle.main.url(forResource: "GuiaRecife", withExtension: "pdf") {
                    documento = PDFDocument(url: url)
                }
            }
        }
    }
}
