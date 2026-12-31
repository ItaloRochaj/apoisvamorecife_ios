import SwiftUI

struct RedefinirSenha: View {
    let sessao: SessaoConta
    @Environment(\.dismiss) private var dismiss
    @State private var email: String
    @State private var enviando = false
    @State private var enviado = false
    @State private var erro: String?
    @FocusState private var editandoEmail: Bool

    init(sessao: SessaoConta, emailInicial: String = "") {
        self.sessao = sessao
        _email = State(initialValue: sessao.usuario?.email ?? emailInicial)
    }

    private var emailValido: Bool {
        let endereco = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let partes = endereco.split(separator: "@", omittingEmptySubsequences: false)
        return partes.count == 2 && !partes[0].isEmpty
            && partes[1].contains(".") && !partes[1].hasPrefix(".")
            && !partes[1].hasSuffix(".") && !endereco.contains(where: { $0.isWhitespace })
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Image("logoConta")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 64, height: 64)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 0) {
                        Text("ApoisVamo").font(.title3.weight(.semibold))
                        Text("Recife").font(.largeTitle.weight(.heavy)).fontWidth(.condensed)
                    }
                    .foregroundStyle(Color.tinta)
                }
                .padding(.bottom, 40)

                Image(systemName: enviado ? "envelope.badge.shield.half.filled" : "lock.rotation")
                    .font(.largeTitle)
                    .foregroundStyle(Color.oceano)
                    .accessibilityHidden(true)
                    .padding(.bottom, 20)

                Text(enviado ? "Confira seu e-mail" : "Esqueceu sua senha?")
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, 12)

                Text(enviado
                     ? "Se este e-mail estiver cadastrado com senha, você receberá um link para escolher uma nova senha."
                     : "Acontece! Informe o e-mail do seu cadastro e enviaremos um link para recuperar seu acesso.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier(enviado ? "recuperacao-enviada" : "recuperacao-instrucoes")
                    .padding(.bottom, 32)

                VStack(alignment: .leading, spacing: 8) {
                    Text("E-mail do cadastro").font(.subheadline.weight(.medium))
                    HStack(spacing: 12) {
                        Image(systemName: "envelope").foregroundStyle(.secondary)
                        TextField("Seu e-mail", text: $email)
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .focused($editandoEmail)
                            .submitLabel(.send)
                            .onSubmit { solicitar() }
                            .disabled(sessao.usuario != nil || enviando || enviado)
                            .accessibilityIdentifier("email-recuperacao")
                    }
                    .modifier(EstiloCampoConta())
                }

                if enviado {
                    Text("Confira também a caixa de spam. Abra o link recebido, defina sua nova senha e volte ao app para entrar.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 24)
                    Button(sessao.usuario == nil ? "Voltar para entrar" : "Concluir") {
                        dismiss()
                    }
                    .buttonStyle(BotaoPrincipalConta())
                    .padding(.top, 28)
                } else {
                    Button(action: solicitar) {
                        HStack(spacing: 10) {
                            if enviando { ProgressView().tint(.white) }
                            Text(enviando ? "Enviando…" : "Enviar link")
                        }
                    }
                    .buttonStyle(BotaoPrincipalConta())
                    .disabled(!emailValido || enviando || sessao.autenticando)
                    .opacity(emailValido && !enviando && !sessao.autenticando ? 1 : 0.55)
                    .accessibilityIdentifier("enviar-recuperacao")
                    .padding(.top, 32)
                }

                Text("Entrou com Google ou Apple? Use o botão desse serviço na tela de login. Sua senha é gerenciada por ele.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 32)
            }
            .frame(maxWidth: 440)
            .padding(.horizontal, 30)
            .padding(.top, 20)
            .padding(.bottom, 32)
            .frame(maxWidth: .infinity)
        }
        .background {
            Color(uiColor: .systemBackground).ignoresSafeArea()
            VStack {
                LinearGradient(
                    colors: [Color.oceano.opacity(0.65), Color.oceano.opacity(0.20), .clear],
                    startPoint: .top, endPoint: .bottom
                )
                .frame(height: 250)
                Spacer(minLength: 0)
            }
            .ignoresSafeArea()
        }
        .navigationTitle("Recuperar senha")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .scrollDismissesKeyboard(.interactively)
        .alert("Não foi possível enviar o link", isPresented: Binding(
            get: { erro != nil }, set: { if !$0 { erro = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(erro ?? "Tente novamente.")
        }
    }

    private func solicitar() {
        guard emailValido, !enviando, !enviado, !sessao.autenticando else { return }
        editandoEmail = false
        enviando = true
        Task { @MainActor in
            defer { enviando = false }
            do {
                try await sessao.enviarRedefinicaoSenha(email: email)
                enviado = true
            } catch {
                erro = SessaoConta.mensagem(para: error)
            }
        }
    }
}

#Preview("Recuperar senha") {
    NavigationStack {
        RedefinirSenha(sessao: SessaoConta())
    }
}
