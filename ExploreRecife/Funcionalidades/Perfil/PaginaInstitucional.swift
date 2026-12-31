import SwiftUI

enum TipoPaginaInstitucional {
    case privacidade, suporte

    var titulo: String {
        self == .privacidade ? "Política de privacidade" : "Suporte"
    }

    var caminho: String {
        self == .privacidade ? "privacidade" : "suporte"
    }
}

#Preview("Política de privacidade") {
    NavigationStack { PaginaInstitucional(tipo: .privacidade) }
}

#Preview("Suporte") {
    NavigationStack { PaginaInstitucional(tipo: .suporte) }
}

struct PaginaInstitucional: View {
    let tipo: TipoPaginaInstitucional
    private let conteudo = ConteudoInstitucional.carregar()
    @Environment(\.openURL) private var abrirURL
    @State private var falhaEmail = false

    var body: some View {
        Group {
            if let conteudo {
                List {
                    Section {
                        Text(conteudo.app).font(.title2.bold())
                        Text("Atualizado em " + conteudo.atualizacao)
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Section("Responsável e contato") {
                        Text(conteudo.responsavel)
                        Text(conteudo.email).textSelection(.enabled)
                        Button {
                            guard let url = conteudo.contatoURL else {
                                falhaEmail = true
                                return
                            }
                            abrirURL(url) { sucesso in falhaEmail = !sucesso }
                        } label: {
                            Label("Enviar e-mail", systemImage: "envelope")
                        }
                        Text("Não envie senhas, códigos de verificação ou links de recuperação.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    ForEach(tipo == .privacidade ? conteudo.privacidade : conteudo.suporte) { secao in
                        Section(secao.titulo) {
                            Text(secao.paragrafos.joined(separator: "\n\n"))
                                .textSelection(.enabled)
                        }
                    }
                    if tipo == .privacidade {
                        Section("Serviços utilizados") {
                            if let url = URL(string: "https://firebase.google.com/support/privacy") {
                                Link("Privacidade do Firebase", destination: url)
                            }
                            if let url = URL(string: "https://policies.google.com/privacy?hl=pt-BR") {
                                Link("Privacidade do Google", destination: url)
                            }
                            if let url = URL(string: "https://www.apple.com/br/legal/privacy/") {
                                Link("Privacidade da Apple", destination: url)
                            }
                        }
                    }
                    if let base = conteudo.siteURL {
                        Section {
                            Link(destination: base.appendingPathComponent(tipo.caminho + "/")) {
                                Label("Abrir esta página no navegador", systemImage: "safari")
                            }
                        }
                    }
                }
            } else {
                ContentUnavailableView(
                    "Não foi possível abrir esta página",
                    systemImage: "doc.text",
                    description: Text("Feche e abra o app para tentar novamente.")
                )
            }
        }
        .navigationTitle(tipo.titulo)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Não foi possível abrir seu e-mail", isPresented: $falhaEmail) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Copie o endereço de contato exibido nesta página e envie sua mensagem pelo serviço de e-mail que você utiliza.")
        }
    }
}
