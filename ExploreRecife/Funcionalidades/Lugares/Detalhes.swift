import MapKit
import SwiftUI

struct Detalhes: View {
    let lugar: Lugar
    @Environment(\.dismiss) private var voltar
    @State private var ampliar = false

    @EnvironmentObject private var guia: Guia

    private var vizinhos: [Lugar] {
        let origem = CLLocation(latitude: lugar.lat, longitude: lugar.lon)
        return guia.lugares
            .filter { $0.gastronomia != lugar.gastronomia && $0.category != "Hospedagem" }
            .map { ($0, origem.distance(from: CLLocation(latitude: $0.lat, longitude: $0.lon))) }
            .filter { $0.1 <= 1500 }
            .sorted { $0.1 < $1.1 }
            .prefix(2).map { $0.0 }
    }

    private var fotos: some View {
        CarrosselLugar(lugar: lugar, detalhe: true).frame(height: 310)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                fotos
                VStack(alignment: .leading, spacing: 15) {
                    HStack(spacing: 10) {
                        Label(lugar.tipo, systemImage: Lugar.icone(lugar.category)).font(.footnote.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 11).padding(.vertical, 6)
                            .background(Color.pigmento(lugar.category), in: RoundedRectangle(cornerRadius: 10))
                        Label(lugar.area, systemImage: "mappin.and.ellipse")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    Text(lugar.name).font(.largeTitle.bold()).fontWidth(.condensed).accessibilityAddTraits(
                        .isHeader)
                    Text(lugar.desc).lineSpacing(3)
                    if let pagina = lugar.page {
                        AbrirGuia(pagina: pagina)
                            .font(.subheadline.bold()).padding(.horizontal, 12)
                            .background(Color.tinta.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                    }
                    MinhaAvaliacao(lugar: lugar)
                    VStack(alignment: .leading, spacing: 13) {
                        dado("clock", "Horários", lugar.hours)
                        Divider()
                        if lugar.gastronomia {
                            dado("menucard", "Preços", lugar.price)
                        } else {
                            dado(
                                lugar.id == "hotel" ? "bed.double" : "ticket",
                                lugar.id == "hotel" ? "Hospedagem" : "Entrada", lugar.price)
                        }
                    }.padding(15).overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.secondary.opacity(0.25)))
                    HStack {
                        Text("Localização").font(.title3.bold())
                        Spacer()
                        Button("Ampliar") { ampliar = true }.font(.subheadline.bold())
                    }
                    Text(lugar.address).font(.subheadline).textSelection(.enabled)
                    if lugar.approximate == true {
                        Text("Ponto aproximado. A rota usa o endereço do local.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Map(initialPosition: .region(regiao(lugar, metros: 550)), interactionModes: []) {
                        Marker(lugar.name, coordinate: lugar.coordenada).tint(.red)
                    }
                    .frame(height: 175).clipShape(RoundedRectangle(cornerRadius: 17))
                    .onTapGesture { ampliar = true }
                    Text("Antes de ir").font(.headline)
                    Text(lugar.hint).foregroundStyle(.secondary)
                    canais
                    Text("Horários e valores podem mudar. Confira com o local antes da visita.")
                        .font(.footnote).foregroundStyle(.secondary)
                    proximos
                }
                .padding(20).frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.papel, in: RoundedRectangle(cornerRadius: 25))
                .padding(.top, -12)
            }
        }
        .background(Color.papel)
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .top) {
            HStack {
                Button {
                    voltar()
                } label: {
                    controle("chevron.left")
                }.accessibilityLabel("Voltar")
                Spacer()
                ShareLink(item: lugar.mapa, subject: Text(lugar.name), message: Text(lugar.name + " · Recife")) {
                    controle("square.and.arrow.up")
                }.accessibilityLabel("Compartilhar")
                Coracao(lugar: lugar)
            }
            .padding(.horizontal, 15).padding(.top, 6)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ComoChegar(lugar: lugar).buttonStyle(BotaoAzul())
                .padding(.horizontal, 20).padding(.vertical, 12)
                .background(.regularMaterial)
        }
        .toolbar(.hidden, for: .navigationBar, .tabBar)
        .sheet(isPresented: $ampliar) {
            NavigationStack {
                Map(initialPosition: .region(regiao(lugar, metros: 800))) {
                    Marker(lugar.name, coordinate: lugar.coordenada).tint(.red)
                    if lugar.route != nil { Marker("Embarque", coordinate: lugar.destino).tint(.blue) }
                }
                .navigationTitle(lugar.name).navigationBarTitleDisplayMode(.inline)
                .toolbar { Button("Fechar") { ampliar = false } }
                .safeAreaInset(edge: .bottom) {
                    ComoChegar(lugar: lugar).buttonStyle(BotaoAzul()).padding().background(.regularMaterial)
                }
            }
        }
    }

    @ViewBuilder private var canais: some View {
        if lugar.site != nil || lugar.perfil != nil {
            VStack(spacing: 10) {
                if let site = lugar.site { externo(site, lugar.link, "globe") }
                if let url = lugar.perfil, let nome = lugar.instagram {
                    if lugar.site != nil { Divider() }
                    externo(url, "@" + nome, "camera")
                }
            }.padding(16).background(Color.apoio, in: RoundedRectangle(cornerRadius: 17))
        }
    }

    @ViewBuilder private var proximos: some View {
        let opcoes = vizinhos
        if !opcoes.isEmpty {
            Divider()
            Text(lugar.gastronomia ? "Passeios por perto" : "Onde comer e beber por perto")
                .font(.title3.bold()).accessibilityAddTraits(.isHeader)
            ForEach(opcoes) { item in
                LinhaLugar(lugar: item)
            }
        }
    }

    private func controle(_ icone: String) -> some View {
        Image(systemName: icone).font(.headline).foregroundStyle(.black)
            .frame(width: 38, height: 38).background(.white.opacity(0.96), in: Circle())
            .frame(width: 44, height: 44).contentShape(Rectangle())
    }
    private func dado(_ icone: String, _ titulo: String, _ texto: String) -> some View {
        HStack(alignment: .top, spacing: 13) {
            Image(systemName: icone).font(.title3).foregroundStyle(.blue).frame(width: 24)
            VStack(alignment: .leading, spacing: 4) {
                Text(titulo).font(.subheadline.bold())
                Text(texto).font(.subheadline)
            }
        }
    }
    private func externo(_ url: URL, _ titulo: String, _ icone: String) -> some View {
        Link(destination: url) {
            HStack {
                Label(titulo, systemImage: icone)
                Spacer()
                Image(systemName: "arrow.up.right")
            }.frame(minHeight: 40)
        }
    }
}
