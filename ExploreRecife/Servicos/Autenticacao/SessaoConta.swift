import AuthenticationServices
import FirebaseAuth
import FirebaseCore
import GoogleSignIn
import Observation
import UIKit

@MainActor
@Observable
final class SessaoConta {
    enum MetodoConta {
        case senha, google, apple
    }

    let perfil: SessaoPerfil
    let sincronizacao: SincronizadorConta
    private(set) var usuario: UsuarioConta?
    private(set) var foto: Data?
    private(set) var autenticando = false
    private(set) var permiteRedefinirSenha = false
    private(set) var precisaConfirmarEmail = false
    private(set) var metodoConta: MetodoConta = .senha
    private(set) var proximoEnvioConfirmacao: Date?
    var avisoConfirmacao: String?
    var erroPersistencia: String?
    private let banco: BancoLocal?
    @ObservationIgnored private let preferencias: UserDefaults
    @ObservationIgnored private let autorizacaoApple = AutorizacaoApple()
    @ObservationIgnored private var observador: AuthStateDidChangeListenerHandle?
    @ObservationIgnored private var erroConfiguracao: String?
    @ObservationIgnored var aoAlterarUsuario: ((String?) -> Void)?
    @ObservationIgnored var aoAtualizarDados: ((String) -> Void)?

    init(banco: BancoLocal? = nil, preferencias: UserDefaults = .standard) {
        self.banco = banco
        self.preferencias = preferencias
        perfil = SessaoPerfil(banco: banco)
        sincronizacao = SincronizadorConta(banco: banco)
        concluirLimpezasPendentes()
        do {
            try configurarFirebase()
            observador = Auth.auth().addStateDidChangeListener { [weak self] _, usuario in
                Task { @MainActor [weak self] in
                    guard let self, !self.autenticando else { return }
                    self.aplicar(Auth.auth().currentUser)
                }
            }
        } catch {
            erroConfiguracao = error.localizedDescription
        }
        sincronizacao.aoReceberDados = { [weak self] id in
            guard let self, let usuario = self.usuario, usuario.id == id else { return }
            self.perfil.ativar(usuario)
            do { self.foto = try self.banco?.carregarPerfil(usuario) }
            catch { self.erroPersistencia = "Não foi possível carregar a foto sincronizada." }
            self.aoAtualizarDados?(id)
        }
    }

    deinit {
        if let observador {
            Auth.auth().removeStateDidChangeListener(observador)
        }
    }

    func entrarGoogle(apresentando tela: UIViewController) async throws {
        try verificarConfiguracao()
        guard !autenticando else { return }
        autenticando = true
        defer { autenticando = false }
        let credencial = try await credencialGoogle(apresentando: tela)
        let autenticacao = try await Auth.auth().signIn(with: credencial)
        aplicar(autenticacao.user)
    }

    private func credencialGoogle(apresentando tela: UIViewController) async throws -> AuthCredential {
        guard tela.viewIfLoaded?.window != nil else { throw ErroConta.apresentacao }
        guard let clientID = FirebaseApp.app()?.options.clientID, !clientID.isEmpty else {
            throw ErroConta.configuracao("A configuração do Firebase não contém o CLIENT_ID do Google.")
        }
        let esquema = clientID.split(separator: ".").reversed().joined(separator: ".")
        let tipos = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: Any]] ?? []
        let esquemas = tipos.flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }
        guard esquemas.contains(esquema) else {
            throw ErroConta.configuracao("O retorno do login Google ainda não foi configurado no app.")
        }
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
        let resultado = try await GIDSignIn.sharedInstance.signIn(withPresenting: tela)
        guard let token = resultado.user.idToken?.tokenString else { throw ErroConta.credencial }
        return GoogleAuthProvider.credential(withIDToken: token, accessToken: resultado.user.accessToken.tokenString)
    }

    func entrarApple(apresentando tela: UIViewController) async throws {
        try verificarConfiguracao()
        guard !autenticando else { return }
        autenticando = true
        defer { autenticando = false }
        let resultado = try await autorizacaoApple.solicitar(apresentando: tela)
        let autenticacao = try await Auth.auth().signIn(with: resultado.credencial)
        aplicar(autenticacao.user)
    }

    func entrar(email: String, senha: String) async throws {
        try verificarConfiguracao()
        guard !autenticando else { return }
        autenticando = true
        defer { autenticando = false }
        let resultado = try await Auth.auth().signIn(withEmail: email, password: senha)
        aplicar(resultado.user)
    }

    func cadastrar(nome: String, email: String, senha: String) async throws {
        try verificarConfiguracao()
        guard !autenticando else { return }
        autenticando = true
        defer { autenticando = false }
        let resultado = try await Auth.auth().createUser(withEmail: email, password: senha)
        let alteracao = resultado.user.createProfileChangeRequest()
        alteracao.displayName = nome
        do {
            try await alteracao.commitChanges()
        } catch {
            // A conta já existe; permite continuar a confirmação em vez de repetir o cadastro.
            avisoConfirmacao = "A conta foi criada, mas não foi possível salvar o nome. Você poderá editá-lo no perfil."
        }
        aplicar(resultado.user)
        do {
            try await enviarConfirmacao(para: resultado.user)
        } catch {
            avisoConfirmacao = "Sua conta foi criada, mas o e-mail de confirmação não foi enviado. Use Reenviar e-mail."
        }
    }

    func reenviarConfirmacao() async throws {
        try verificarConfiguracao()
        guard !autenticando, let atual = Auth.auth().currentUser,
              atual.uid == usuario?.id, precisaConfirmarEmail else { return }
        guard proximoEnvioConfirmacao.map({ $0 <= Date() }) ?? true else {
            throw ErroConta.configuracao("Aguarde um minuto antes de solicitar outro e-mail.")
        }
        autenticando = true
        defer { autenticando = false }
        try await enviarConfirmacao(para: atual)
        avisoConfirmacao = nil
    }

    private func enviarConfirmacao(para atual: FirebaseAuth.User) async throws {
        Auth.auth().languageCode = "pt-BR"
        try await atual.sendEmailVerification()
        proximoEnvioConfirmacao = Date().addingTimeInterval(60)
    }

    /// Atualiza a verificação no servidor; não libera acesso com um sinalizador local.
    func atualizarEstadoConta() async throws {
        try verificarConfiguracao()
        guard !autenticando, let atual = Auth.auth().currentUser else { return }
        autenticando = true
        defer { autenticando = false }
        do {
            try await atual.reload()
            guard Auth.auth().currentUser?.uid == atual.uid else { return }
            if atual.isEmailVerified { _ = try await atual.getIDToken(forcingRefresh: true) }
            aplicar(atual)
        } catch {
            let codigo = AuthErrorCode(rawValue: (error as NSError).code)
            if (error as NSError).domain == AuthErrorDomain,
               [.userNotFound, .userDisabled, .invalidUserToken, .userTokenExpired].contains(codigo) {
                if codigo == .userNotFound { agendarLimpeza(usuarioID: atual.uid) }
                try? Auth.auth().signOut()
                GIDSignIn.sharedInstance.signOut()
                aplicar(nil)
            }
            throw error
        }
    }

    func excluirConta(senha: String, apresentando tela: UIViewController?, usuarioID: String) async throws {
        try verificarConfiguracao()
        guard !autenticando else { return }
        guard let atual = Auth.auth().currentUser, atual.uid == usuarioID,
              usuario?.id == usuarioID else {
            throw ErroConta.configuracao("A conta mudou. Abra novamente a exclusão.")
        }
        guard banco != nil else { throw ErroConta.bancoIndisponivel }
        autenticando = true
        sincronizacao.suspender()
        defer {
            autenticando = false
            if usuario?.id == usuarioID {
                sincronizacao.iniciar(usuario: usuario, verificado: Auth.auth().currentUser?.isEmailVerified == true)
            }
        }
        var codigoApple: String?
        switch metodoConta {
        case .senha:
            guard let email = atual.email, !senha.isEmpty else {
                throw ErroConta.configuracao("Informe sua senha atual para confirmar a exclusão.")
            }
            let credencial = EmailAuthProvider.credential(withEmail: email, password: senha)
            _ = try await atual.reauthenticate(with: credencial)
        case .google:
            guard let tela else { throw ErroConta.apresentacao }
            let credencial = try await credencialGoogle(apresentando: tela)
            _ = try await atual.reauthenticate(with: credencial)
        case .apple:
            guard let tela else { throw ErroConta.apresentacao }
            let resultado = try await autorizacaoApple.solicitar(apresentando: tela)
            _ = try await atual.reauthenticate(with: resultado.credencial)
            guard let codigo = resultado.codigoAutorizacao else { throw ErroConta.credencial }
            codigoApple = codigo
        }
        guard Auth.auth().currentUser?.uid == usuarioID else {
            throw ErroConta.configuracao("A conta mudou. A exclusão foi interrompida.")
        }
        try await sincronizacao.prepararExclusao(usuarioID: usuarioID)
        if let codigoApple { try await Auth.auth().revokeToken(withAuthorizationCode: codigoApple) }
        if metodoConta == .google { try await GIDSignIn.sharedInstance.disconnect() }
        try await atual.delete()
        // Somente depois da confirmação remota a remoção local pode começar.
        agendarLimpeza(usuarioID: usuarioID)
        GIDSignIn.sharedInstance.signOut()
        aplicar(nil)
    }

    private func agendarLimpeza(usuarioID: String) {
        var pendentes = Set(preferencias.stringArray(forKey: "contas.exclusaoLocalPendente") ?? [])
        pendentes.insert(usuarioID)
        preferencias.set(Array(pendentes), forKey: "contas.exclusaoLocalPendente")
        concluirLimpezasPendentes()
    }

    private func concluirLimpezasPendentes() {
        guard let banco else { return }
        let pendentes = preferencias.stringArray(forKey: "contas.exclusaoLocalPendente") ?? []
        for id in pendentes {
            do {
                try banco.excluirDadosConta(usuarioID: id)
                let restantes = preferencias.stringArray(forKey: "contas.exclusaoLocalPendente") ?? []
                preferencias.set(restantes.filter { $0 != id }, forKey: "contas.exclusaoLocalPendente")
            } catch {
                erroPersistencia = "A conta foi excluída, mas a limpeza neste aparelho ficou pendente. O app tentará novamente na próxima abertura."
            }
        }
    }

    func enviarRedefinicaoSenha(email: String) async throws {
        try verificarConfiguracao()
        let endereco = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !endereco.isEmpty else {
            throw ErroConta.configuracao("Informe o e-mail usado no cadastro.")
        }
        if usuario != nil, !permiteRedefinirSenha {
            throw ErroConta.configuracao("Sua conta usa o Google ou a Apple. Gerencie sua senha nesse serviço.")
        }
        do {
            Auth.auth().languageCode = "pt-BR"
            try await Auth.auth().sendPasswordReset(withEmail: endereco)
        } catch {
            // A mesma resposta evita revelar se um endereço tem cadastro no app.
            let erro = error as NSError
            if erro.domain == AuthErrorDomain,
               AuthErrorCode(rawValue: erro.code) == .userNotFound { return }
            throw error
        }
    }

    func encerrar() throws {
        guard !autenticando else { return }
        try verificarConfiguracao()
        try Auth.auth().signOut()
        avisoConfirmacao = nil
        proximoEnvioConfirmacao = nil
        GIDSignIn.sharedInstance.signOut()
        aplicar(nil)
    }

    func atualizarFoto(_ dados: Data, usuarioID: String) throws {
        guard let usuario, usuario.id == usuarioID else { return }
        guard let banco else { throw ErroConta.bancoIndisponivel }
        let preparada = try FotoContaSincronizavel.preparar(dados)
        try banco.salvarFoto(preparada, usuario: usuario)
        foto = preparada
    }

    func atualizarPerfil(nome: String, cidade: String, foto: Data?, usuarioID: String?) throws {
        guard usuarioID == usuario?.id else {
            throw ErroConta.configuracao("A conta mudou. Abra novamente a edição do perfil.")
        }
        guard foto == nil || usuario != nil else {
            throw ErroConta.configuracao("Entre na sua conta para salvar uma foto de perfil.")
        }
        let preparada = try foto.map { try FotoContaSincronizavel.preparar($0) }
        try perfil.atualizar(nome: nome, cidade: cidade, usuarioID: usuarioID, foto: preparada)
        if let preparada { self.foto = preparada }
    }

    private func aplicar(_ autenticado: FirebaseAuth.User?) {
        // Atualiza os dados pessoais de forma síncrona, antes de expor a nova sessão.
        aoAlterarUsuario?(autenticado?.uid)
        guard let autenticado else {
            usuario = nil
            perfil.ativar(nil)
            permiteRedefinirSenha = false
            precisaConfirmarEmail = false
            avisoConfirmacao = nil
            proximoEnvioConfirmacao = nil
            metodoConta = .senha
            foto = nil
            sincronizacao.iniciar(usuario: nil, verificado: false)
            return
        }
        let perfil = UsuarioConta(
            id: autenticado.uid,
            nome: autenticado.displayName ?? "Viajante",
            email: autenticado.email ?? "",
            fotoURL: autenticado.photoURL
        )
        usuario = perfil
        self.perfil.ativar(perfil)
        let provedores = autenticado.providerData.map(\.providerID)
        permiteRedefinirSenha = provedores.contains("password")
        precisaConfirmarEmail = permiteRedefinirSenha && !autenticado.isEmailVerified
        metodoConta = provedores.contains("apple.com") ? .apple : (provedores.contains("google.com") ? .google : .senha)
        foto = nil
        do {
            foto = try banco?.carregarPerfil(perfil)
        } catch {
            erroPersistencia = "Você entrou, mas não foi possível carregar seu perfil salvo neste dispositivo."
        }
        sincronizacao.iniciar(usuario: perfil, verificado: autenticado.isEmailVerified)
    }

    private func verificarConfiguracao() throws {
        try AmbienteAutenticacaoQA.validarIsolamento()
        if let erroConfiguracao { throw ErroConta.configuracao(erroConfiguracao) }
    }

    private func configurarFirebase() throws {
        guard FirebaseApp.app() == nil else { return }
        if AmbienteAutenticacaoQA.configurarSeSolicitado() { return }
        guard let arquivo = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
              let opcoes = FirebaseOptions(contentsOfFile: arquivo) else {
            throw ErroConta.configuracao("O login ainda precisa ser conectado ao projeto Firebase do ApoisVamo Recife.")
        }
        guard opcoes.bundleID == Bundle.main.bundleIdentifier else {
            throw ErroConta.configuracao("A configuração Firebase pertence a outro aplicativo.")
        }
        FirebaseApp.configure(options: opcoes)
    }

    static func mensagem(para erro: Error) -> String? {
        let nsErro = erro as NSError
        if nsErro.domain == kGIDSignInErrorDomain,
           nsErro.code == GIDSignInError.canceled.rawValue { return nil }
        if nsErro.domain == ASAuthorizationError.errorDomain,
           nsErro.code == ASAuthorizationError.canceled.rawValue { return nil }
        if nsErro.domain == ASAuthorizationError.errorDomain {
            return "Não foi possível autorizar com a Apple. Confira sua Conta Apple no aparelho e a configuração do serviço."
        }
        if erro is ErroConta { return erro.localizedDescription }
        if nsErro.domain == AuthErrorDomain {
            switch AuthErrorCode(rawValue: nsErro.code) {
            case .invalidCredential, .wrongPassword, .userNotFound:
                return "E-mail ou senha incorretos. Confira os dados e tente novamente."
            case .requiresRecentLogin:
                return "Por segurança, entre novamente na sua conta e repita a operação."
            case .userMismatch:
                return "A conta escolhida não corresponde à conta que você quer excluir."
            case .userDisabled:
                return "Esta conta está desativada."
            case .invalidEmail:
                return "Informe um e-mail válido."
            case .emailAlreadyInUse:
                return "Já existe uma conta com este e-mail. Entre com sua conta."
            case .weakPassword:
                return "Escolha uma senha mais forte."
            case .networkError:
                return "Não foi possível conectar. Confira sua conexão e tente novamente."
            case .tooManyRequests:
                return "Muitas tentativas. Aguarde um pouco antes de tentar novamente."
            case .operationNotAllowed:
                return "Este método de login ainda não foi habilitado no Firebase."
            case .accountExistsWithDifferentCredential:
                return "Este e-mail já usa outro método de login. Entre pelo método usado no cadastro."
            default: break
            }
        }
        return "Não foi possível acessar sua conta. Tente novamente."
    }
}

// A apresentação usa a janela da própria tela de login, inclusive em múltiplas cenas.
