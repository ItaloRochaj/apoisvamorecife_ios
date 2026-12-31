import SwiftUI

struct Explorar: View {
    @EnvironmentObject private var guia: Guia
    @Environment(\.dynamicTypeSize) private var fonte
    @State private var busca = ""
    @State private var categoria = "Tudo"
    @State private var bairro = "Todos"
    @State private var gratuito = false
    @State private var filtros = false
    @State private var lista = false

    private var aplicouFiltros: Bool { bairro != "Todos" || gratuito }
    private var pesquisa: Bool { lista || aplicouFiltros || !busca.isEmpty || categoria != "Tudo" }

    private var resultados: [Lugar] {
        guia.lugares.filter { lugar in
            lugar.pertence(a: categoria)
                && (bairro == "Todos" || bairro == lugar.area)
                && (!gratuito || lugar.free) && lugar.corresponde(busca)
        }
    }
    private func limpar() {
        busca = ""
        categoria = "Tudo"
        bairro = "Todos"
        gratuito = false
        lista = false
    }

    @Environment(\.accessibilityReduceMotion) private var reduzir
    @State private var mostrarGuia = false

    var body: some View {
        ScrollViewReader { leitor in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    cabecalho.id("inicio")
                    campoBusca
                    categoriasView
                    if pesquisa {
                        resultadosView
                    } else {
                        DestaquesHome(lugares: guia.lugares)
                            .padding(.horizontal, 20)
                        sugestoes
                    }
                }.padding(.vertical, 10)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: pesquisa) { _, _ in
                withAnimation(reduzir ? nil : .easeOut(duration: 0.2)) {
                    leitor.scrollTo("inicio", anchor: .top)
                }
            }
        }
        .background(Color.papel.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $mostrarGuia) { Caderno(pagina: 1) }
        .sheet(isPresented: $filtros) {
            Filtros(
                bairros: Array(Set(guia.lugares.map(\.area))).sorted(),
                bairro: bairro, gratuito: gratuito
            ) { novo, gratis in
                bairro = novo
                gratuito = gratis
            }
        }
    }

    private var cabecalho: some View {
        HStack(spacing: 4) {
            if lista {
                Text("Todos os lugares").font(.title.bold())
                Spacer()
                Button("Voltar", action: limpar)
            } else {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 5) {
                        Image(systemName: "mappin.and.ellipse").foregroundStyle(Color.sol)
                        Text("PERNAMBUCO · BRASIL")
                            .font(.caption2.bold()).tracking(1.1).foregroundStyle(.secondary)
                    }
                    (Text("Explore ") + Text("Recife").foregroundColor(.tinta) + Text(".").foregroundColor(.sol))
                        .font(.largeTitle.weight(.heavy)).fontWidth(.condensed)
                        .tracking(-1.2).minimumScaleFactor(0.78)
                        .lineLimit(fonte.isAccessibilitySize ? nil : 1)
                        .accessibilityAddTraits(.isHeader)
                }
                Spacer(minLength: 0)
                if guia.sessao.usuario != nil {
                    Button {
                        guia.aba = AbaRecife.perfil.rawValue
                    } label: {
                        AvatarConta(dados: guia.sessao.foto, url: guia.sessao.usuario?.fotoURL, tamanho: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Abrir meu perfil")
                } else if !fonte.isAccessibilitySize {
                    Image("recifeHome")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 82, height: 82)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .accessibilityHidden(true)
                }
            }
        }.padding(.horizontal, 20)
    }

    private var campoBusca: some View {
        HStack(spacing: 10) {
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Buscar lugar, bairro ou sabor", text: $busca).autocorrectionDisabled()
                    .submitLabel(.search)
                if !busca.isEmpty {
                    Button {
                        busca = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .foregroundStyle(.secondary).accessibilityLabel("Limpar busca")
                }
            }.padding(.horizontal, 14).frame(minHeight: 48)
                .background(Color(uiColor: .systemBackground), in: RoundedRectangle(cornerRadius: 15))
                .overlay(RoundedRectangle(cornerRadius: 15).stroke(.secondary.opacity(0.22)))
            Button {
                filtros = true
            } label: {
                Image(systemName: "slider.horizontal.3").font(.title3.weight(.semibold))
                    .frame(width: 48, height: 48)
                    .foregroundStyle(Color.white)
                    .background(
                        aplicouFiltros ? Color.mata : Color.oceano,
                        in: RoundedRectangle(cornerRadius: 15))
            }.accessibilityLabel("Filtros")
        }.padding(.horizontal, 20)
    }

    private var categoriasView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(Lugar.categorias, id: \.self) { nome in
                    let ativa = categoria == nome
                    Button {
                        categoria = ativa ? "Tudo" : nome
                    } label: {
                        VStack(spacing: 6) {
                            IconeCategoriaHome(categoria: nome, selecionado: ativa)
                            Text(nome).font(.caption.bold())
                                .foregroundStyle(ativa ? Color.tinta : Color.primary)
                        }.frame(minWidth: 59).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(ativa ? .isSelected : [])
                }
            }.padding(.horizontal, 20)
        }
    }

    private var sugestoes: some View {
        VStack(alignment: .leading, spacing: 21) {
            secao("Para conhecer", ["oficina", "cidade", "marco", "rua"], cor: .sol)
            secao("Sabores do Recife", ["moendo", "bode", "leite", "entre"], cor: .mata, destino: "Restaurantes")
            Button {
                mostrarGuia = true
            } label: {
                HStack(spacing: 14) {
                    FotoCapa(nome: "arteMuseus").frame(width: 92, height: 95)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Museus e galerias").font(.title3.bold()).fontWidth(.condensed)
                        Text("Abrir guia bilíngue").font(.subheadline)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "arrow.up.right")
                }
                .padding(12).foregroundStyle(.white)
                .background(Color.oceano, in: RoundedRectangle(cornerRadius: 20))
            }.buttonStyle(.plain)
            secao(
                "Bares e pubs", ["mamulengo", "beer", "rooftop", "downtown"], cor: .sol, destino: "Bares e pubs")
            secao("Galerias e exposições", ["amparo", "plural"], cor: .mata, destino: "Galerias")
            secao("Arte e memória", ["irb", "mamam", "cais", "cinema"], cor: .oceano, destino: "Cultura")
            secao("Ao ar livre", ["praia", "parque"], cor: .mata, destino: "Ao ar livre")
            secao("Onde ficar", ["hotel"], cor: .sol, destino: "Hospedagem")
            Button("Todos os lugares") { lista = true }.buttonStyle(BotaoAzul())
        }.padding(.horizontal, 20)
    }

    private func secao(_ titulo: String, _ ids: [String], cor: Color, destino: String? = nil) -> some View {
        let lugares: [Lugar] = ids.compactMap { id in guia.lugares.first { $0.id == id } }
        let colunas = Array(
            repeating: GridItem(.flexible(), spacing: 14, alignment: .top),
            count: fonte.isAccessibilitySize || lugares.count == 1 ? 1 : 2)
        return VStack(alignment: .leading, spacing: 9) {
            HStack {
                Circle().fill(cor).frame(width: 10, height: 10).accessibilityHidden(true)
                Text(titulo).font(.title2.bold()).fontWidth(.condensed).accessibilityAddTraits(.isHeader)
                Spacer(minLength: 2)
                Button {
                    if let destino { categoria = destino } else { lista = true }
                } label: {
                    Text("Ver todos").font(.subheadline.bold()).frame(minHeight: 44)
                }.accessibilityLabel("Ver todos: " + titulo)
            }
            LazyVGrid(columns: colunas, spacing: 18) {
                ForEach(lugares) { lugar in
                    ZStack(alignment: .topTrailing) {
                        VStack(alignment: .leading, spacing: 8) {
                            CarrosselLugar(lugar: lugar)
                                .frame(height: 148).clipShape(RoundedRectangle(cornerRadius: 17))
                            NavigationLink {
                                Detalhes(lugar: lugar)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(lugar.name).font(.headline)
                                    Label(lugar.area, systemImage: "mappin.and.ellipse")
                                        .font(.footnote).foregroundStyle(.secondary)
                                }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                            }.buttonStyle(.plain)
                        }
                        Coracao(lugar: lugar).padding(4)
                    }
                }
            }
        }
    }

    private var resumoFiltros: String {
        var nomes: [String] = []
        if categoria != "Tudo" { nomes.append(categoria) }
        if bairro != "Todos" { nomes.append(bairro) }
        if gratuito { nomes.append("Grátis") }
        return nomes.joined(separator: " · ")
    }

    private var resultadosView: some View {
        let resultados = self.resultados
        return LazyVStack {
            HStack {
                Text(resultados.count == 1 ? "1 lugar" : "\(resultados.count) lugares").font(.headline)
                Spacer()
                Button("Limpar filtros", action: limpar).font(.subheadline.bold())
            }
            if categoria != "Tudo" || aplicouFiltros {
                Text(resumoFiltros)
                    .font(.subheadline.bold()).foregroundStyle(Color.tinta)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if resultados.isEmpty {
                ContentUnavailableView(
                    "Nenhum lugar encontrado", systemImage: "magnifyingglass",
                    description: Text("Tente outro nome, bairro ou categoria."))
            }
            ForEach(resultados) { LinhaLugar(lugar: $0) }
        }.padding(.horizontal, 20)
    }
}
