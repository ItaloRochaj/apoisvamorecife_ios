import PhotosUI
import SwiftUI
import UIKit

// Mantém Ajustes() como entrada da aba Perfil, usando a sessão Firebase existente.
struct Ajustes: View {
    @EnvironmentObject private var guia: Guia
    @Environment(SessaoPerfil.self) private var perfil
    @State private var editar = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack(spacing: 14) {
                    AvatarConta(dados: guia.sessao.foto, url: guia.sessao.usuario?.fotoURL, tamanho: 64)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(perfil.dados.nome).font(.title3.bold())
                        Label(perfil.dados.cidade, systemImage: "mappin").font(.subheadline).foregroundStyle(
                            .secondary)
                    }
                    Spacer()
                    Button("Editar") { editar = true }.buttonStyle(.bordered).buttonBorderShape(.capsule)
                }
                estatisticas
                SecaoRoteiros()
                CartaoPassaporte()
                if guia.sessao.usuario == nil {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Explorando como visitante").font(.headline)
                        Text("Suas visitas e roteiros de visitante ficam neste aparelho, separados dos dados da sua conta.")
                            .font(.subheadline).foregroundStyle(.secondary)
                        NavigationLink("Entrar na minha conta") { Login() }
                        NavigationLink("Criar conta") { Cadastro() }
                    }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
                }
                Text("Meu guia").font(.title3.bold())
                VStack(spacing: 12) {
                    NavigationLink {
                        InteressesPerfil()
                    } label: {
                        linha("Meus interesses", "slider.horizontal.3")
                    }
                    Divider()
                    NavigationLink {
                        ConfiguracoesPerfil()
                    } label: {
                        linha("Configurações e privacidade", "gearshape")
                    }
                }.padding(16).background(
                    Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
                if guia.sessao.usuario != nil { BotaoSairPerfil() }
            }.padding(18)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Perfil")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    ConfiguracoesPerfil()
                } label: {
                    Image(systemName: "gearshape").accessibilityLabel("Configurações")
                }
            }
        }
        .sheet(isPresented: $editar) { EditarPerfil() }
    }

    private var estatisticas: some View {
        HStack(spacing: 0) {
            Button {
                guia.aba = AbaRecife.favoritos.rawValue
            } label: {
                numero(guia.favoritos.count, "Favoritos", "heart.fill", .pink)
            }
            Divider()
            NavigationLink {
                PassaportePerfil()
            } label: {
                numero(perfil.dados.visitas.count, "Visitados", "mappin.and.ellipse", .teal)
            }
            Divider()
            NavigationLink {
                AvaliacoesPerfil()
            } label: {
                numero(guia.avaliacoes.count, "Avaliações", "star.fill", .orange)
            }
        }.buttonStyle(.plain).padding(.vertical, 16)
            .background(
                Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }

    private func numero(_ n: Int, _ titulo: String, _ simbolo: String, _ cor: Color) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: simbolo).foregroundStyle(cor)
                Text(String(n)).font(.title3.bold())
            }
            Text(titulo).font(.caption).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity).contentShape(Rectangle())
    }
    private func linha(_ nome: String, _ simbolo: String) -> some View {
        HStack {
            Label(nome, systemImage: simbolo)
            Spacer()
            Image(systemName: "chevron.right").font(.caption)
        }.frame(minHeight: 36)
    }
}

private struct EditarPerfil: View {
    @EnvironmentObject private var guia: Guia
    @State private var usuarioID: String?
    @Environment(SessaoPerfil.self) private var perfil
    @Environment(\.dismiss) private var fechar
    @State private var nome = ""
    @State private var cidade = ""
    @State private var escolha: PhotosPickerItem?
    @State private var imagem: UIImage?
    @State private var aviso = ""
    @State private var carregando = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        if let imagem {
                            Image(uiImage: imagem).resizable().scaledToFill()
                                .frame(width: 64, height: 64).clipShape(Circle()).accessibilityHidden(true)
                        } else {
                            AvatarConta(dados: guia.sessao.foto, url: guia.sessao.usuario?.fotoURL, tamanho: 64)
                        }
                        PhotosPicker("Alterar foto", selection: $escolha, matching: .images)
                            .disabled(guia.sessao.usuario == nil || carregando)
                    }
                    if !aviso.isEmpty { Text(aviso).foregroundStyle(.red) }
                }
                Section("Conta") {
                    TextField("Nome", text: $nome)
                    TextField("Cidade", text: $cidade)
                    Text(perfil.email).foregroundStyle(.secondary)
                    if guia.sessao.usuario == nil {
                        Text("Entre na sua conta para salvar uma foto de perfil.").font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Editar perfil").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { fechar() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        do {
                            guard usuarioID == guia.sessao.usuario?.id else {
                                throw ErroConta.configuracao("A conta mudou. Abra novamente a edição do perfil.")
                            }
                            var fotoAtualizada: Data?
                            if let imagem {
                                let lado: CGFloat = 512
                                let escala = max(lado / imagem.size.width, lado / imagem.size.height)
                                let tamanho = CGSize(width: imagem.size.width * escala, height: imagem.size.height * escala)
                                let formato = UIGraphicsImageRendererFormat()
                                formato.scale = 1
                                formato.opaque = true
                                let avatar = UIGraphicsImageRenderer(size: CGSize(width: lado, height: lado), format: formato).image { contexto in
                                    UIColor.white.setFill()
                                    contexto.fill(CGRect(x: 0, y: 0, width: lado, height: lado))
                                    imagem.draw(in: CGRect(x: (lado - tamanho.width) / 2, y: (lado - tamanho.height) / 2,
                                                                                width: tamanho.width, height: tamanho.height))
                                }
                                guard let dados = avatar.jpegData(compressionQuality: 0.85) else {
                                    throw CocoaError(.fileReadCorruptFile)
                                }
                                fotoAtualizada = dados
                            }
                            try guia.sessao.atualizarPerfil(nome: nome, cidade: cidade, foto: fotoAtualizada, usuarioID: usuarioID)
                            fechar()
                        } catch { aviso = error.localizedDescription }
                    }.disabled(
                        carregando || nome.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            || cidade.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                usuarioID = guia.sessao.usuario?.id
                nome = perfil.dados.nome
                cidade = perfil.dados.cidade
            }
            .task(id: escolha) {
                guard let escolha else { return }
                carregando = true
                defer { carregando = false }
                guard let dados = try? await escolha.loadTransferable(type: Data.self),
                    let foto = UIImage(data: dados), foto.size.width > 0, foto.size.height > 0
                else {
                    aviso = "Não foi possível abrir a foto."
                    return
                }
                guard !Task.isCancelled else { return }
                imagem = foto
                aviso = ""
            }
        }
    }
}

private struct AvaliacoesPerfil: View {
    @EnvironmentObject private var guia: Guia
    var body: some View {
        ScrollView {
            if guia.avaliacoes.isEmpty {
                ContentUnavailableView(
                    "Sem avaliações", systemImage: "star",
                    description: Text("Use a estrela na ficha de um lugar."))
            }
            LazyVStack(alignment: .leading, spacing: 14) {
                ForEach(guia.lugares.filter { guia.avaliacoes[$0.id] != nil }) { lugar in
                    NavigationLink(lugar.name) { Detalhes(lugar: lugar) }.font(.headline)
                    MinhaAvaliacao(lugar: lugar)
                }
            }.padding()
        }.navigationTitle("Minhas avaliações")
    }
}

private struct InteressesPerfil: View {
    @EnvironmentObject private var guia: Guia
    @Environment(SessaoPerfil.self) private var perfil
    var body: some View {
        List {
            Section("Meus interesses") {
                ForEach(Lugar.categorias, id: \.self) { categoria in
                    Button {
                        if perfil.dados.interesses.contains(categoria) {
                            perfil.dados.interesses.removeAll { $0 == categoria }
                        } else {
                            perfil.dados.interesses.append(categoria)
                        }
                    } label: {
                        HStack {
                            Image(systemName: Lugar.icone(categoria)).renderingMode(.template).resizable().scaledToFit()
                                .frame(width: 24, height: 24)
                            Text(categoria)
                            Spacer()
                            if perfil.dados.interesses.contains(categoria) {
                                Image(systemName: "checkmark.circle.fill")
                            }
                        }
                    }
                }
            }
            Section("Lugares para conhecer") {
                ForEach(
                    guia.lugares.filter {
                        !perfil.dados.visitas.contains($0.id)
                            && (perfil.dados.interesses.isEmpty || perfil.dados.interesses.contains($0.category))
                    }
                ) { lugar in
                    NavigationLink(lugar.name) { Detalhes(lugar: lugar) }
                }
            }
        }.navigationTitle("Para você")
    }
}

private struct BotaoSairPerfil: View {
    @EnvironmentObject private var guia: Guia
    @State private var erro: String?
    @Environment(SessaoPerfil.self) private var perfil
    @State private var confirmar = false
    var body: some View {
        Button(role: .destructive) {
            confirmar = true
        } label: {
            Label("Sair da conta", systemImage: "rectangle.portrait.and.arrow.right")
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .disabled(guia.sessao.usuario == nil || guia.sessao.autenticando)
        .confirmationDialog("Sair da conta?", isPresented: $confirmar, titleVisibility: .visible) {
            Button("Sair", role: .destructive) {
                do { try guia.sessao.encerrar() }
                catch { erro = SessaoConta.mensagem(para: error) }
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Você precisará entrar novamente. As visitas e os roteiros serão mantidos.")
        }
        .alert("Não foi possível sair", isPresented: Binding(
            get: { erro != nil }, set: { if !$0 { erro = nil } }
        )) { Button("OK", role: .cancel) {} } message: { Text(erro ?? "Tente novamente.") }
    }
}

private struct ConfiguracoesPerfil: View {
    @Environment(SessaoPerfil.self) private var perfil
    @EnvironmentObject private var guia: Guia
    @AppStorage("aparencia") private var aparencia = "Sistema"
    @AppStorage("rotas") private var rotas = "Perguntar"
    @State private var editar = false
    @State private var falha = false
    @State private var arquivo: ArquivoPerfil?
    @State private var reverApresentacao = false

    var body: some View {
        Form {
            Section("Seu perfil") {
                Button {
                    editar = true
                } label: {
                    Label("Editar nome, foto e cidade", systemImage: "person.crop.circle")
                }
                NavigationLink {
                    InteressesPerfil()
                } label: {
                    Label("Meus interesses", systemImage: "slider.horizontal.3")
                }
            }
            if guia.sessao.permiteRedefinirSenha {
                Section("Acesso à conta") {
                    NavigationLink {
                        RedefinirSenha(sessao: guia.sessao)
                    } label: {
                        Label("Redefinir senha", systemImage: "lock.rotation")
                    }
                }
            }
            Section("Preferências") {
                Picker("Aparência", selection: $aparencia) {
                    ForEach(["Sistema", "Claro", "Escuro"], id: \.self) { Text($0) }
                }
                Picker("Abrir rotas em", selection: $rotas) {
                    ForEach(["Perguntar", "Mapas da Apple", "Google Maps"], id: \.self) { Text($0) }
                }
            }
            if guia.sessao.sincronizacao.disponivel {
                Section("Sua conta") {
                    NavigationLink {
                        SincronizacaoPerfil()
                    } label: {
                        Label("Sincronização", systemImage: "icloud")
                    }
                }
            }
            Section("Dados e privacidade") {
                NavigationLink {
                    PaginaInstitucional(tipo: .privacidade)
                } label: {
                    Label("Política de privacidade", systemImage: "hand.raised")
                }
                NavigationLink {
                    PaginaInstitucional(tipo: .suporte)
                } label: {
                    Label("Suporte", systemImage: "questionmark.circle")
                }
                Button {
                    exportar()
                } label: {
                    Label("Baixar meus dados", systemImage: "square.and.arrow.down")
                }
            }
            Section("Sobre o guia") {
                Button { reverApresentacao = true } label: {
                    Label("Rever apresentação", systemImage: "book")
                }
                NavigationLink {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            Image("logoConta").resizable().scaledToFit().clipShape(
                                RoundedRectangle(cornerRadius: 16))
                            Text(
                                "Um guia de bolso com \(guia.lugares.count) lugares para descobrir o Recife, da cultura à gastronomia."
                            )
                            Text("Confira valores e horários antes de sair.").foregroundStyle(.secondary)
                        }.padding()
                    }.navigationTitle("ApoisVamo Recife")
                } label: {
                    Label("Sobre o ApoisVamo Recife", systemImage: "info.circle")
                }
            }
            if let id = guia.sessao.usuario?.id {
                Section {
                    NavigationLink {
                        ExcluirConta(usuarioID: id)
                    } label: {
                        Label("Excluir minha conta", systemImage: "person.crop.circle.badge.minus")
                            .foregroundStyle(.red)
                    }
                } footer: {
                    Text("Exclui seu cadastro e os dados desta conta neste aparelho.")
                }
            }
            Section { BotaoSairPerfil() }
        }
        .navigationTitle("Configurações")
        .sheet(isPresented: $editar) { EditarPerfil() }
        .sheet(item: $arquivo) { CompartilharPerfil(url: $0.url) }
        .fullScreenCover(isPresented: $reverApresentacao) {
            BoasVindas { reverApresentacao = false }
        }
        .alert("Não foi possível preparar o arquivo.", isPresented: $falha) { Button("OK") {} }
    }

    private func exportar() {
        struct Copia: Encodable {
            let perfil: DadosPerfil
            let favoritos: [String]
            let avaliacoes: [String: Avaliacao]
            let aparencia, rotas: String
            let email: String
            let foto: Data?
        }
        do {
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(
                "Meu-Recife-\(UUID().uuidString).json")
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let bytes = try encoder.encode(
                Copia(
                    perfil: perfil.dados, favoritos: guia.salvos, avaliacoes: guia.avaliacoes,
                    aparencia: aparencia, rotas: rotas, email: guia.sessao.usuario?.email ?? "", foto: guia.sessao.foto))
            try bytes.write(to: url, options: [.atomic, .completeFileProtection])
            arquivo = ArquivoPerfil(url: url)
        } catch { falha = true }
    }
}
private struct ArquivoPerfil: Identifiable {
    let id = UUID()
    let url: URL
}
#Preview("Perfil") {
    let guia = Guia()
    NavigationStack { Ajustes() }
        .environmentObject(guia)
        .environment(guia.sessao.perfil)
}

private struct CompartilharPerfil: UIViewControllerRepresentable {
    let url: URL
    final class Coordenador {
        let url: URL
        init(url: URL) { self.url = url }
    }

    func makeCoordinator() -> Coordenador { Coordenador(url: url) }

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controle = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        controle.completionWithItemsHandler = { _, _, _, _ in
            try? FileManager.default.removeItem(at: url)
        }
        return controle
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}

    static func dismantleUIViewController(_ uiViewController: UIActivityViewController, coordinator: Coordenador) {
        // O arquivo também é removido quando a folha é dispensada sem compartilhar.
        try? FileManager.default.removeItem(at: coordinator.url)
    }
}
