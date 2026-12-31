import SwiftUI

struct SecaoRoteiros: View {
    @Environment(SessaoPerfil.self) private var perfil
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Meus roteiros").font(.title3.bold())
                Spacer()
                NavigationLink {
                    EditorRoteiro(roteiro: RoteiroPerfil())
                } label: {
                    Label("Criar", systemImage: "plus").font(.subheadline.bold())
                }
            }
            if perfil.dados.roteiros.isEmpty {
                NavigationLink {
                    EditorRoteiro(roteiro: RoteiroPerfil())
                } label: {
                    ZStack(alignment: .bottomLeading) {
                        FotoCapa(nome: "rua0")
                        LinearGradient(
                            colors: [.clear, .black.opacity(0.8)], startPoint: .top, endPoint: .bottom)
                        Label("Criar meu primeiro roteiro", systemImage: "plus.circle.fill")
                            .foregroundStyle(.white).font(.headline).padding()
                    }.frame(height: 135).clipShape(RoundedRectangle(cornerRadius: 20))
                }
            }
            ForEach(perfil.dados.roteiros) { roteiro in
                CarrosselParadas(roteiro: roteiro)
            }
        }
    }
}

private struct CarrosselParadas: View {
    let roteiro: RoteiroPerfil
    @EnvironmentObject private var guia: Guia
    @Environment(SessaoPerfil.self) private var perfil
    @State private var atual = 0

    var body: some View {
        let lugares = roteiro.paradas.compactMap { id in guia.lugares.first { $0.id == id } }
        VStack(spacing: 0) {
            if !lugares.isEmpty {
                ZStack(alignment: .top) {
                    TabView(selection: $atual) {
                        ForEach(Array(lugares.enumerated()), id: \.element.id) { i, lugar in
                            NavigationLink {
                                DetalheRoteiro(id: roteiro.id, inicio: i)
                            } label: {
                                CapaParada(lugar: lugar)
                            }.buttonStyle(.plain).tag(i)
                        }
                    }.tabViewStyle(.page(indexDisplayMode: .never))
                    HStack {
                        Label(
                            "\(atual + 1) de \(lugares.count)",
                            systemImage: "point.topleft.down.to.point.bottomright.curvepath"
                        )
                        .font(.caption.bold()).padding(8).background(.white, in: Capsule())
                        Spacer()
                        if lugares.count > 1 {
                            seta(-1, total: lugares.count)
                            seta(1, total: lugares.count)
                        }
                    }.foregroundStyle(.black).padding(10)
                }.frame(height: 162)
                    .onChange(of: roteiro.paradas) { _, _ in atual = 0 }
            }
            NavigationLink {
                DetalheRoteiro(id: roteiro.id, inicio: atual)
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(roteiro.nome).font(.headline)
                        Text(
                            "\(roteiro.progresso(perfil.dados.visitas)) de \(roteiro.paradas.count) paradas visitadas"
                        )
                        .font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "arrow.right")
                }.padding(14).contentShape(Rectangle())
            }.buttonStyle(.plain)
        }.background(Color(uiColor: .secondarySystemGroupedBackground)).clipShape(
            RoundedRectangle(cornerRadius: 20))
    }

    private func seta(_ delta: Int, total: Int) -> some View {
        Button {
            withAnimation { atual = (atual + delta + total) % total }
        } label: {
            Image(systemName: delta < 0 ? "chevron.left" : "chevron.right")
                .font(.subheadline.bold()).frame(width: 44, height: 44).background(.white, in: Circle())
        }.accessibilityLabel(delta < 0 ? "Parada anterior" : "Próxima parada")
    }
}

private struct CapaParada: View {
    let lugar: Lugar
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Color.oceano
            if let foto = lugar.photos.first {
                if let simbolo = foto.symbol {
                    Estampa(foto: foto, simbolo: simbolo, cor: Color.pigmento(lugar.category))
                } else {
                    FotoCapa(nome: foto.key)
                }
            }
            LinearGradient(colors: [.clear, .black.opacity(0.8)], startPoint: .top, endPoint: .bottom)
            Text(lugar.name).font(.headline).lineLimit(2).foregroundStyle(.white).padding()
        }.clipped().contentShape(Rectangle())
    }
}

private struct DetalheRoteiro: View {
    let id: UUID
    let inicio: Int
    @EnvironmentObject private var guia: Guia
    @Environment(SessaoPerfil.self) private var perfil
    @Environment(\.dismiss) private var fechar
    @State private var excluir = false
    @State private var atual = 0

    var body: some View {
        if let roteiro = perfil.dados.roteiros.first(where: { $0.id == id }) {
            let lugares = roteiro.paradas.compactMap { chave in guia.lugares.first { $0.id == chave } }
            List {
                if !lugares.isEmpty {
                    TabView(selection: $atual) {
                        ForEach(Array(lugares.enumerated()), id: \.element.id) { i, lugar in
                            NavigationLink {
                                Detalhes(lugar: lugar)
                            } label: {
                                CapaParada(lugar: lugar).padding(.bottom, 24)
                            }.buttonStyle(.plain).tag(i)
                        }
                    }.tabViewStyle(
                        .page(indexDisplayMode: lugares.count <= 8 && lugares.count > 1 ? .always : .never)
                    )
                    .frame(height: 200).background(.black).listRowInsets(EdgeInsets())
                    .onAppear { atual = max(0, min(inicio, lugares.count - 1)) }
                    .onChange(of: roteiro.paradas) { _, _ in atual = 0 }
                }
                Section("Paradas") {
                    ForEach(Array(lugares.enumerated()), id: \.element.id) { i, lugar in
                        let visitado = perfil.dados.visitas.contains(lugar.id)
                        HStack(spacing: 12) {
                            Button {
                                perfil.dados.alternar(lugar.id)
                            } label: {
                                Image(systemName: visitado ? "checkmark.circle.fill" : "circle").font(.title2)
                            }.accessibilityLabel(visitado ? "Desmarcar visita" : "Registrar visita")
                            Button("\(i+1). " + lugar.name) { withAnimation { atual = i } }
                                .multilineTextAlignment(.leading)
                            Spacer()
                            ComoChegar(lugar: lugar, compacto: true)
                        }.buttonStyle(.borderless)
                    }
                }
                NavigationLink("Editar roteiro") { EditorRoteiro(roteiro: roteiro) }
                Button("Excluir roteiro", role: .destructive) { excluir = true }
            }.navigationTitle(roteiro.nome)
                .confirmationDialog("Excluir roteiro?", isPresented: $excluir, titleVisibility: .visible) {
                    Button("Excluir roteiro", role: .destructive) {
                        perfil.dados.roteiros.removeAll { $0.id == id }
                        fechar()
                    }
                } message: {
                    Text("Os selos das visitas serão mantidos.")
                }
        }
    }
}

private struct EditorRoteiro: View {
    @Environment(SessaoPerfil.self) private var perfil
    @EnvironmentObject private var guia: Guia
    @Environment(\.dismiss) private var fechar
    @State private var roteiro: RoteiroPerfil
    @State private var busca = ""

    init(roteiro: RoteiroPerfil) {
        _roteiro = State(initialValue: roteiro)
    }

    var body: some View {
        List {
            TextField("Nome do roteiro", text: $roteiro.nome)
            Section("Paradas na ordem do passeio") {
                ForEach(roteiro.paradas, id: \.self) { id in
                    Text(guia.lugares.first(where: { $0.id == id })?.name ?? id)
                }.onDelete { roteiro.paradas.remove(atOffsets: $0) }
                    .onMove { roteiro.paradas.move(fromOffsets: $0, toOffset: $1) }
            }
            Section("Adicionar lugares") {
                ForEach(guia.lugares.filter { !roteiro.paradas.contains($0.id) && $0.corresponde(busca) }) {
                    lugar in
                    Button {
                        roteiro.alternar(lugar.id)
                    } label: {
                        Label(lugar.name, systemImage: "plus.circle")
                    }
                }
            }
        }
        .searchable(text: $busca, prompt: "Lugar ou bairro")
        .navigationTitle("Roteiro").navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { EditButton() }
            ToolbarItem(placement: .confirmationAction) {
                Button("Salvar") {
                    roteiro.nome = roteiro.nome.trimmingCharacters(in: .whitespacesAndNewlines)
                    perfil.dados.salvar(roteiro)
                    fechar()
                }.disabled(
                    roteiro.nome.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        || roteiro.paradas.isEmpty)
            }
        }
    }
}
