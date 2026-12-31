import FirebaseAuth
import FirebaseCore
import Foundation

/// Ambiente local de testes, acessível somente em builds Debug executados no simulador.
enum AmbienteAutenticacaoQA {
    static var emuladorAtivo: Bool {
        #if DEBUG && targetEnvironment(simulator)
        ProcessInfo.processInfo.environment["APV_QA_AUTH_EMULATOR"] == "1"
        #else
        false
        #endif
    }

    /// Captura a interface de produção com uma conta fictícia no emulador.
    /// Não altera autenticação, conteúdo nem funcionalidades; não existe em Release.
    static var exibeIndicador: Bool {
        #if DEBUG && targetEnvironment(simulator)
        emuladorAtivo && ProcessInfo.processInfo.environment["APV_QA_SCREENSHOTS"] != "1"
        #else
        false
        #endif
    }

    static func validarIsolamento() throws {
        #if DEBUG && targetEnvironment(simulator)
        if emuladorAtivo {
            guard FirebaseApp.app()?.options.projectID == "demo-apoisvamo-qa",
                  FirebaseApp.app()?.options.apiKey == "fake-api-key" else {
                throw ErroConta.configuracao("O ambiente de testes não está isolado. A operação foi bloqueada.")
            }
        }
        #endif
    }

    static func configurarSeSolicitado() -> Bool {
        #if DEBUG && targetEnvironment(simulator)
        guard emuladorAtivo, let identificador = Bundle.main.bundleIdentifier else { return false }
        let opcoes = FirebaseOptions(googleAppID: "1:123456789:ios:abcdef1234567890", gcmSenderID: "123456789")
        opcoes.apiKey = "fake-api-key"
        opcoes.projectID = "demo-apoisvamo-qa"
        opcoes.bundleID = identificador
        FirebaseApp.configure(options: opcoes)
        Auth.auth().useEmulator(withHost: "127.0.0.1", port: 9099)
        return true
        #else
        return false
        #endif
    }
}
