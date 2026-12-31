import SwiftUI

struct FormularioConta: View {
    let cadastro: Bool
    var continuarSemConta: (() -> Void)? = nil
    @EnvironmentObject private var guia: Guia
    @Environment(\.dismiss) private var fechar
    @State private var apresentador: UIViewController?
    @State private var mensagemAviso = ""
    @State private var senhaVisivel = false
    @State private var nome = ""
    @State private var email = ""
    @State private var senha = ""
    @State private var tentouEnviar = false
    @State private var mostrarAviso = false
    @FocusState private var campo: Campo?

    private enum Campo: Hashable {
        case nome, email, senha
    }

    private var erro: LocalizedStringKey? {
        if cadastro && nome.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Informe seu nome."
        }
        let endereco = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let partes = endereco.split(separator: "@", omittingEmptySubsequences: false)
        guard partes.count == 2, !partes[0].isEmpty,
              partes[1].contains("."), !partes[1].hasPrefix("."),
              !partes[1].hasSuffix("."), !endereco.contains(where: { $0.isWhitespace }) else {
            return "Informe um e-mail válido."
        }
        if senha.isEmpty {
            return "Informe sua senha."
        }
        if cadastro && senha.count < 8 {
            return "Use uma senha com pelo menos 8 caracteres."
        }
        return nil
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                CabecalhoConta(cadastro: cadastro)
                    .padding(.bottom, 36)

                VStack(alignment: .leading, spacing: 18) {
                    if cadastro {
                        HStack(spacing: 12) {
                            Image(systemName: "person").foregroundStyle(.secondary)
                            TextField("Nome", text: $nome)
                                .textContentType(.name)
                                .textInputAutocapitalization(.words)
                                .submitLabel(.next)
                                .focused($campo, equals: .nome)
                                .onSubmit { campo = .email }
                                .accessibilityLabel("Nome")
                        }
                        .modifier(EstiloCampoConta())
                    }

                    HStack(spacing: 12) {
                        Image(systemName: "envelope").foregroundStyle(.secondary)
                        TextField("E-mail", text: $email)
                            .keyboardType(.emailAddress)
                            .textContentType(.username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .submitLabel(.next)
                            .focused($campo, equals: .email)
                            .onSubmit { campo = .senha }
                            .accessibilityLabel("E-mail")
                    }
                    .modifier(EstiloCampoConta())

                    HStack(spacing: 12) {
                        Image(systemName: "lock").foregroundStyle(.secondary)
                        Group {
                            if senhaVisivel {
                                TextField("Senha", text: $senha)
                            } else {
                                SecureField("Senha", text: $senha)
                            }
                        }
                        .textContentType(cadastro ? .newPassword : .password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.go)
                        .focused($campo, equals: .senha)
                        .onSubmit(enviar)
                        .accessibilityLabel("Senha")

                        Button {
                            senhaVisivel.toggle()
                            campo = .senha
                        } label: {
                            Image(systemName: senhaVisivel ? "eye" : "eye.slash")
                                .foregroundStyle(.secondary)
                                .frame(width: 44, height: 44)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(senhaVisivel ? "Ocultar senha" : "Mostrar senha")
                    }
                    .modifier(EstiloCampoConta())

                    if cadastro {
                        Text("Use pelo menos 8 caracteres.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    if tentouEnviar, let erro {
                        Label {
                            Text(erro)
                        } icon: {
                            Image(systemName: "exclamationmark.circle")
                        }
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .accessibilityIdentifier("erro-autenticacao")
                    }
                }

                if !cadastro {
                    NavigationLink {
                        RedefinirSenha(sessao: guia.sessao, emailInicial: email)
                    } label: {
                        Text("Esqueci minha senha")
                            .font(.subheadline)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .trailing)
                    }
                    .padding(.top, 4)
                    .accessibilityIdentifier("esqueci-minha-senha")
                }

                Button(cadastro ? "Criar conta" : "Login", action: enviar)
                    .buttonStyle(BotaoPrincipalConta())
                    .padding(.top, 36)

                if cadastro {
                    Button {
                        fechar()
                    } label: {
                        (Text("Já tem uma conta? ") + Text("Entre").foregroundColor(.tinta))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
                } else {
                    NavigationLink {
                        Cadastro()
                    } label: {
                        (Text("Ainda não tem uma conta? ") + Text("Cadastre-se").foregroundColor(.tinta))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .frame(minHeight: 44)
                    }
                    .padding(.top, 8)
                }

                if guia.sessao.autenticando {
                    ProgressView("Acessando sua conta…")
                        .padding(.top, 16)
                }

                BotoesSociaisConta(
                    cadastro: cadastro,
                    google: entrarGoogle,
                    apple: entrarApple
                )
                .padding(.top, 26)

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 24) { linksInstitucionais }
                    VStack(spacing: 4) { linksInstitucionais }
                }
                .font(.footnote)
                .padding(.top, 20)
            }
            .padding(.horizontal, 30)
            .padding(.top, 20)
            .padding(.bottom, 32)
            .frame(maxWidth: 440)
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
        .disabled(guia.sessao.autenticando)
        .background {
            ApresentadorConta { apresentador = $0 }
                .allowsHitTesting(false)
        }
        .onChange(of: guia.sessao.usuario?.id) { _, id in
            if id != nil { fechar() }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .alert("Acesso à conta", isPresented: $mostrarAviso) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(mensagemAviso)
        }
        .onDisappear { senha = "" }
    }

    private func enviar() {
        tentouEnviar = true
        guard erro == nil else { return }
        campo = nil
        Task {
            do {
                let endereco = email.trimmingCharacters(in: .whitespacesAndNewlines)
                if cadastro {
                    try await guia.sessao.cadastrar(
                        nome: nome.trimmingCharacters(in: .whitespacesAndNewlines),
                        email: endereco, senha: senha
                    )
                } else {
                    try await guia.sessao.entrar(email: endereco, senha: senha)
                }
                senha = ""
            } catch {
                exibir(erro: error)
            }
        }
    }

    private func entrarGoogle() {
        campo = nil
        guard let apresentador, apresentador.viewIfLoaded?.window != nil else {
            exibir(erro: ErroConta.apresentacao)
            return
        }
        Task {
            do {
                try await guia.sessao.entrarGoogle(apresentando: apresentador)
            } catch {
                exibir(erro: error)
            }
        }
    }

    @ViewBuilder
    private var linksInstitucionais: some View {
        NavigationLink {
            PaginaInstitucional(tipo: .privacidade)
        } label: {
            Text("Privacidade").frame(minHeight: 44)
        }
        .accessibilityIdentifier("privacidade-autenticacao")

        NavigationLink {
            PaginaInstitucional(tipo: .suporte)
        } label: {
            Text("Suporte").frame(minHeight: 44)
        }
        .accessibilityIdentifier("suporte-autenticacao")
    }

    private func entrarApple() {
        campo = nil
        guard let apresentador, apresentador.viewIfLoaded?.window != nil else {
            exibir(erro: ErroConta.apresentacao)
            return
        }
        Task {
            do { try await guia.sessao.entrarApple(apresentando: apresentador) }
            catch { exibir(erro: error) }
        }
    }

    private func exibir(erro: Error) {
        guard let mensagem = SessaoConta.mensagem(para: erro) else { return }
        mensagemAviso = mensagem
        mostrarAviso = true
    }
}
