import SwiftUI

struct Filtros: View {
    @Environment(\.dismiss) private var fechar
    let bairros: [String]
    @State var bairro: String
    @State var gratuito: Bool
    let aplicar: (String, Bool) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Picker("Bairro", selection: $bairro) {
                    ForEach(["Todos"] + bairros, id: \.self) { Text($0) }
                }
                Section {
                    Toggle("Gratuidade confirmada", isOn: $gratuito)
                } footer: {
                    Text("Mostra apenas lugares com entrada livre confirmada todos os dias de funcionamento.")
                }
                Button("Mostrar resultados") {
                    aplicar(bairro, gratuito)
                    fechar()
                }.buttonStyle(BotaoAzul())
            }
            .navigationTitle("Filtros")
            .toolbar { Button("Cancelar") { fechar() } }
        }.presentationDetents([.medium, .large])
    }
}
