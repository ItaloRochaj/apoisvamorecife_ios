import MapKit
import SwiftUI

struct MapaGuia: View {
    @EnvironmentObject private var guia: Guia
    @State private var selecao: String?
    @State private var posicao: MapCameraPosition = .automatic
    @State private var categoria = "Tudo"
    private var visiveis: [Lugar] {
        guia.lugares.filter { $0.pertence(a: categoria) }
    }
    private var atual: Lugar? { visiveis.first { $0.id == selecao } ?? visiveis.first }
    private var bairros: [String] { Set(visiveis.map(\.area)).sorted() }

    private func selecionar(_ lugar: Lugar) {
        selecao = lugar.id
        posicao = .region(regiao(lugar, metros: 690))
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(bairros, id: \.self) { nome in
                        Button {
                            if let item = visiveis.first(where: { $0.area == nome }) {
                                selecionar(item)
                            }
                        } label: {
                            Text(nome)
                                .font(.subheadline.bold()).padding(.horizontal, 16).frame(minHeight: 44)
                                .foregroundStyle(nome == atual?.area ? Color.white : Color.primary)
                                .background(nome == atual?.area ? Color.oceano : Color.apoio, in: Capsule())
                        }
                    }
                }.padding(.horizontal, 20).padding(.bottom, 12)
            }
            Map(position: $posicao, selection: $selecao) {
                ForEach(visiveis) { item in
                    Marker(item.name, systemImage: Lugar.icone(item.category), coordinate: item.coordenada)
                        .tint(item.id == atual?.id ? Color.red : Color.pigmento(item.category))
                        .tag(item.id)
                }
            }
            .mapStyle(.standard(pointsOfInterest: .excludingAll))
            if let lugar = atual {
                HStack(spacing: 14) {
                    CarrosselLugar(lugar: lugar, compacto: true)
                        .frame(width: 81, height: 82)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    NavigationLink {
                        Detalhes(lugar: lugar)
                    } label: {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(lugar.name).font(.headline)
                                Text(lugar.area).font(.footnote).foregroundStyle(.secondary)
                                Text("Ver detalhes").font(.subheadline.bold()).foregroundStyle(.blue)
                            }
                            Spacer(minLength: 0)
                        }.contentShape(Rectangle())
                    }.buttonStyle(.plain)
                    ComoChegar(lugar: lugar, compacto: true)
                        .buttonStyle(.borderedProminent).buttonBorderShape(.circle).controlSize(.large)
                }.padding(15)
            }
        }
        .navigationTitle(categoria == "Tudo" ? "Mapa" : categoria)
        .toolbar {
            Menu {
                ForEach(["Tudo"] + Lugar.categorias, id: \.self) { nome in
                    Button {
                        categoria = nome
                        selecao = nil
                        posicao = .automatic
                    } label: {
                        Label(nome, systemImage: categoria == nome ? "checkmark" : Lugar.icone(nome))
                    }
                }
            } label: {
                Label("Filtrar mapa", systemImage: "line.3.horizontal.decrease.circle")
            }

            NavigationLink {
                ScrollView {
                    LazyVStack { ForEach(visiveis) { LinhaLugar(lugar: $0) } }
                        .padding(.horizontal, 20)
                }.navigationTitle(categoria == "Tudo" ? "Todos os lugares" : categoria)
            } label: {
                Label("Lista", systemImage: "list.bullet")
            }
        }
        .onAppear {
            if selecao == nil, let primeiro = visiveis.first { selecionar(primeiro) }
        }
    }
}
