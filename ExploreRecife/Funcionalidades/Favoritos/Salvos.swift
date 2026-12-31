import SwiftUI

struct Salvos: View {
    @EnvironmentObject private var guia: Guia
    var body: some View {
        ScrollView {
            LazyVStack {
                if guia.favoritos.isEmpty {
                    ContentUnavailableView {
                        Label("Guarde seus lugares", systemImage: "heart")
                    } description: {
                        Text("Toque no coração de um lugar para encontrá-lo aqui.")
                    } actions: {
                        Button("Explorar Recife") { guia.aba = 0 }
                    }.padding(.top, 50)
                }
                ForEach(guia.favoritos) { LinhaLugar(lugar: $0) }
            }.padding(.horizontal, 20)
        }.navigationTitle("Favoritos")
    }
}
