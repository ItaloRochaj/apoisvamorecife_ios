import SwiftUI

struct SeloPerfil: View {
    let lugar: Lugar
    let indice: Int

    private var tinta: Color {
        [
            Color(red: 0.12, green: 0.30, blue: 0.73),
            Color(red: 0.74, green: 0.28, blue: 0.13),
            Color(red: 0.06, green: 0.42, blue: 0.34),
        ][abs(indice % 3)]
    }

    var body: some View {
        ZStack {
            Circle().stroke(lineWidth: 2)
            Circle().inset(by: 3).stroke(style: StrokeStyle(lineWidth: 1, dash: [1, 2]))
            Canvas { contexto, tamanho in
                let r = tamanho.width / 2
                contexto.translateBy(x: r, y: r)
                let nome = lugar.name.uppercased()
                let titulo = nome.count > 18 ? String(nome.prefix(17)) + "…" : nome
                letras(titulo, contexto, r, superior: true)
                letras("★ RECIFE ★", contexto, r, superior: false)
            }
            GeometryReader { geo in
                // O mesmo asset de categoria usado em Explorar.categoriasView.
                Image(systemName: Lugar.icone(lugar.category))
                    .renderingMode(.template).resizable().scaledToFit()
                    .frame(width: geo.size.width * 0.47, height: geo.size.height * 0.47)
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
            }
        }
        .foregroundStyle(tinta).aspectRatio(1, contentMode: .fit)
        .rotationEffect(.degrees([-12.0, 9.0, -7.0][abs(indice % 3)]))
        .padding(4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Selo de " + lugar.name + ", " + lugar.category)
    }

    private func letras(_ texto: String, _ original: GraphicsContext, _ raio: CGFloat, superior: Bool)
    {
        let passo = min(0.205, 2.75 / Double(texto.count))
        for (i, letra) in texto.enumerated() {
            var ctx = original
            let angulo = (Double(i) - Double(texto.count - 1) / 2) * passo
            ctx.rotate(by: .radians(superior ? angulo : -angulo))
            let t = Text(String(letra)).font(.system(size: raio * CGFloat(passo) * 0.97, weight: .heavy))
                .foregroundColor(tinta)
            ctx.draw(t, at: CGPoint(x: 0, y: raio * (superior ? -0.77 : 0.77)))
        }
    }
}

struct CartaoPassaporte: View {
    @Environment(SessaoPerfil.self) private var perfil
    @EnvironmentObject private var guia: Guia

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Meu passaporte").font(.title3.bold())
                Spacer()
                NavigationLink("Ver todos") { PassaportePerfil() }.font(.subheadline.bold())
            }
            VStack(spacing: 10) {
                HStack(spacing: 4) {
                    ForEach(Array(perfil.dados.recentes.enumerated()), id: \.element) { i, id in
                        if let lugar = guia.lugares.first(where: { $0.id == id }) {
                            NavigationLink {
                                Detalhes(lugar: lugar)
                            } label: {
                                SeloPerfil(lugar: lugar, indice: i)
                            }.buttonStyle(.plain)
                        }
                    }
                    if perfil.dados.visitas.isEmpty {
                        Text("Registre sua primeira visita para ganhar um selo.").font(.subheadline)
                            .foregroundStyle(Color.indigo).frame(maxWidth: .infinity, alignment: .leading)
                    }
                    NavigationLink {
                        RegistroVisita()
                    } label: {
                        VStack(spacing: 2) {
                            Image(systemName: "plus").font(.title3)
                            Text("Adicionar").font(.caption2).lineLimit(1).minimumScaleFactor(0.65)
                        }.padding(5).frame(maxWidth: 70).aspectRatio(1, contentMode: .fit)
                            .foregroundStyle(Color.oceano)
                            .background(
                                Circle().stroke(
                                    Color.oceano.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3])))
                    }.accessibilityLabel("Registrar visita")
                }.frame(maxHeight: 90)
                if perfil.dados.visitas.count > 3 {
                    Divider()
                    NavigationLink("Ver todos os selos (\(perfil.dados.visitas.count))") { ColecaoSelos() }
                        .font(.subheadline.bold()).foregroundStyle(Color.oceano)
                }
            }
            .padding(12).background(
                Color(red: 1, green: 0.98, blue: 0.93), in: RoundedRectangle(cornerRadius: 20)
            )
            .overlay { RoundedRectangle(cornerRadius: 20).stroke(Color.brown.opacity(0.22)) }
        }
    }
}

struct PassaportePerfil: View {
    @Environment(SessaoPerfil.self) private var perfil
    @EnvironmentObject private var guia: Guia
    @State private var remover: Lugar?
    var body: some View {
        List {
            Section {
                NavigationLink {
                    RegistroVisita()
                } label: {
                    Label("Registrar visita", systemImage: "plus.circle")
                }
                NavigationLink {
                    ColecaoSelos()
                } label: {
                    Label(
                        "Ver todos os selos (\(perfil.dados.visitas.count))", systemImage: "square.grid.2x2")
                }
            }
            Section("Lugares visitados") {
                if perfil.dados.visitas.isEmpty {
                    Text("Você ainda não registrou visitas.").foregroundStyle(.secondary)
                }
                ForEach(perfil.dados.visitas, id: \.self) { id in
                    if let lugar = guia.lugares.first(where: { $0.id == id }) {
                        HStack {
                            Button {
                                remover = lugar
                            } label: {
                                Image(systemName: "minus.circle").foregroundStyle(.red)
                            }
                            .buttonStyle(.borderless).accessibilityLabel("Remover visita a " + lugar.name)
                            NavigationLink(lugar.name) { Detalhes(lugar: lugar) }
                        }
                    }
                }
            }
        }.navigationTitle("Meu passaporte")
            .alert(
                "Remover visita?",
                isPresented: Binding(get: { remover != nil }, set: { if !$0 { remover = nil } }),
                presenting: remover
            ) { lugar in
                Button("Remover", role: .destructive) { perfil.dados.remover(lugar.id) }
                Button("Cancelar", role: .cancel) {}
            } message: { lugar in
                Text("O selo de \(lugar.name) também será removido.")
            }
    }
}

private struct RegistroVisita: View {
    @Environment(SessaoPerfil.self) private var perfil
    @EnvironmentObject private var guia: Guia
    @Environment(\.dismiss) private var fechar
    @State private var busca = ""
    var body: some View {
        List(guia.lugares.filter { $0.corresponde(busca) }) { lugar in
            let jaFoi = perfil.dados.visitas.contains(lugar.id)
            Button {
                perfil.dados.registrar(lugar.id)
                fechar()
            } label: {
                HStack {
                    Image(systemName: Lugar.icone(lugar.category)).renderingMode(.template).resizable().scaledToFit()
                        .frame(width: 24, height: 24)
                    VStack(alignment: .leading) {
                        Text(lugar.name)
                        Text(lugar.area).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: jaFoi ? "checkmark.circle.fill" : "plus.circle")
                }
            }.disabled(jaFoi)
        }
        .searchable(text: $busca, prompt: "Lugar ou bairro").navigationTitle("Registrar visita")
    }
}

#Preview("Coleção de selos") {
    let guia = Guia()
    let perfil = SessaoPerfil(banco: nil)
    let _ = perfil.dados.registrar("marco")
    let _ = perfil.dados.registrar("frevo")
    let _ = perfil.dados.registrar("cais")
    NavigationStack { ColecaoSelos() }
        .environmentObject(guia)
        .environment(perfil)
}

struct ColecaoSelos: View {
    @Environment(SessaoPerfil.self) private var perfil
    @EnvironmentObject private var guia: Guia
    var body: some View {
        ScrollView {
            if perfil.dados.visitas.isEmpty {
                ContentUnavailableView(
                    "Sem selos", systemImage: "seal", description: Text("Registre uma visita no passaporte."))
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 115), spacing: 14)], spacing: 16) {
                ForEach(Array(perfil.dados.visitas.enumerated()), id: \.element) { i, id in
                    if let lugar = guia.lugares.first(where: { $0.id == id }) {
                        NavigationLink {
                            Detalhes(lugar: lugar)
                        } label: {
                            VStack {
                                SeloPerfil(lugar: lugar, indice: i)
                                    .padding(9).background(
                                        Color(red: 1, green: 0.98, blue: 0.93), in: RoundedRectangle(cornerRadius: 18))
                                Text(lugar.name).font(.caption.bold()).multilineTextAlignment(.center)
                            }
                        }.buttonStyle(.plain)
                    }
                }
            }.padding()
        }.navigationTitle("Todos os selos")
    }
}
