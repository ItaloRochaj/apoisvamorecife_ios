import MapKit
import SwiftUI

struct ComoChegar: View {
    let lugar: Lugar
    var compacto = false
    @AppStorage("rotas") private var rotas = "Perguntar"
    @State private var opcoes = false
    @State private var falha = false
    @Environment(\.openURL) private var abrirURL

    private func abrir(_ servico: ServicoMapa) {
        guard let url = RotaLugar(lugar: lugar).url(para: servico) else {
            falha = true
            return
        }
        abrirURL(url) { sucesso in falha = !sucesso }
    }
    private var titulo: String { lugar.route == nil ? "Como chegar" : "Como chegar ao embarque" }

    var body: some View {
        Button {
            if lugar.route == nil, let servico = ServicoMapa(rawValue: rotas) {
                abrir(servico)
            } else {
                opcoes = true
            }
        } label: {
            HStack {
                Image(systemName: "location.fill")
                if !compacto { Text(titulo) }
            }
        }
        .accessibilityLabel(titulo)
        .confirmationDialog(titulo, isPresented: $opcoes, titleVisibility: .visible) {
            Button("Mapas da Apple") { abrir(.apple) }
            Button("Google Maps") { abrir(.google) }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text(
                lugar.route != nil
                    ? "A rota termina no embarque do Marco Zero. A travessia de barco é separada."
                    : lugar.name + " · " + lugar.address)
        }
        .alert("Não foi possível abrir a rota", isPresented: $falha) {
            Button("Copiar endereço") {
                UIPasteboard.general.string = RotaLugar(lugar: lugar).enderecoDestino
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text("Tente novamente ou use este endereço no aplicativo de mapas: " + RotaLugar(lugar: lugar).enderecoDestino)
        }
    }
}
