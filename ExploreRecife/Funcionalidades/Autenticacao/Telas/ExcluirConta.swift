import SwiftUI

struct ExcluirConta: View {
    let usuarioID: String
    @EnvironmentObject private var guia: Guia
    @State private var senha = ""
    @State private var confirmar = false
    @State private var erro: String?
    @State private var apresentador: UIViewController?

    var body: some View {
        Form {
            Section {
                Label("Excluir sua conta permanentemente", systemImage: "person.crop.circle.badge.minus")
                    .font(.headline)
                Text("Seu cadastro no ApoisVamo Recife será excluído. A foto, o perfil, os favoritos, as avaliações, os roteiros e as visitas desta conta serão removidos deste aparelho.")
                Text("Os dados de outras contas não serão alterados. Essa ação não pode ser desfeita.")
                    .foregroundStyle(.secondary)
            }
            Section("Confirme sua identidade") {
                Text(guia.sessao.usuario?.email ?? "")
                    .textSelection(.enabled)
                if guia.sessao.metodoConta == .senha {
                    SecureField("Senha atual", text: $senha)
                        .textContentType(.password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .accessibilityIdentifier("senha-exclusao")
                    NavigationLink("Esqueci minha senha") {
                        RedefinirSenha(sessao: guia.sessao)
                    }
                } else {
                    Text(guia.sessao.metodoConta == .apple
                         ? "A Apple solicitará uma nova autorização para confirmar sua identidade e revogar o acesso do app."
                         : "O Google solicitará uma nova autorização para confirmar sua identidade.")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
            }
            Section {
                Button(role: .destructive) { confirmar = true } label: {
                    HStack {
                        if guia.sessao.autenticando { ProgressView() }
                        Text(guia.sessao.autenticando ? "Excluindo…" : "Excluir minha conta")
                    }
                    .frame(minHeight: 44)
                }
                .disabled(guia.sessao.autenticando || guia.sessao.usuario?.id != usuarioID
                          || (guia.sessao.metodoConta == .senha && senha.isEmpty))
                .accessibilityIdentifier("excluir-conta")
            }
        }
        .disabled(guia.sessao.autenticando)
        .background {
            ApresentadorConta { apresentador = $0 }.frame(width: 0, height: 0)
        }
        .navigationTitle("Excluir conta")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(guia.sessao.autenticando)
        .interactiveDismissDisabled(guia.sessao.autenticando)
        .scrollDismissesKeyboard(.interactively)
        .confirmationDialog("Excluir sua conta definitivamente?", isPresented: $confirmar, titleVisibility: .visible) {
            Button("Sim, excluir minha conta", role: .destructive) { excluir() }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Você perderá o cadastro e os dados desta conta. Será necessário criar outra conta se quiser voltar.")
        }
        .alert("Não foi possível excluir a conta", isPresented: Binding(
            get: { erro != nil }, set: { if !$0 { erro = nil } }
        )) { Button("OK", role: .cancel) {} } message: {
            Text(erro ?? "Tente novamente.")
        }
        .onDisappear { senha = "" }
    }

    private func excluir() {
        Task { @MainActor in
            defer { senha = "" }
            do {
                try await guia.sessao.excluirConta(senha: senha, apresentando: apresentador, usuarioID: usuarioID)
            } catch {
                erro = SessaoConta.mensagem(para: error)
            }
        }
    }
}

#Preview("Excluir conta") {
    NavigationStack { ExcluirConta(usuarioID: "preview") }
        .environmentObject(Guia())
}
