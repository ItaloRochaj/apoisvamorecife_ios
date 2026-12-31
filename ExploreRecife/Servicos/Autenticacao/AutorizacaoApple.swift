import AuthenticationServices
import CryptoKit
import FirebaseAuth
import Security
import UIKit

/// Mantém o controlador e seu delegado vivos até a conclusão da autorização nativa.
@MainActor
final class AutorizacaoApple: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    struct Resultado {
        let credencial: OAuthCredential
        let codigoAutorizacao: String?
    }

    private var continuacao: CheckedContinuation<Resultado, Error>?
    private var controlador: ASAuthorizationController?
    private var janela: UIWindow?
    private var nonce: String?

    func solicitar(apresentando tela: UIViewController) async throws -> Resultado {
        guard continuacao == nil, let janela = tela.viewIfLoaded?.window else {
            throw ErroConta.apresentacao
        }
        var bytes = [UInt8](repeating: 0, count: 32)
        guard SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes) == errSecSuccess else {
            throw ErroConta.configuracao("Não foi possível iniciar uma autorização segura com a Apple.")
        }
        let nonce = bytes.map { String(format: "%02x", $0) }.joined()
        self.nonce = nonce
        self.janela = janela
        let pedido = ASAuthorizationAppleIDProvider().createRequest()
        pedido.requestedScopes = [.fullName, .email]
        pedido.nonce = SHA256.hash(data: Data(nonce.utf8))
            .map { String(format: "%02x", $0) }.joined()
        let controlador = ASAuthorizationController(authorizationRequests: [pedido])
        self.controlador = controlador
        controlador.delegate = self
        controlador.presentationContextProvider = self
        return try await withCheckedThrowingContinuation { continuacao in
            self.continuacao = continuacao
            controlador.performRequests()
        }
    }

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        // A janela é capturada antes de iniciar e mantida até o callback final.
        janela ?? ASPresentationAnchor()
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let apple = authorization.credential as? ASAuthorizationAppleIDCredential,
              let nonce, let dados = apple.identityToken,
              let token = String(data: dados, encoding: .utf8) else {
            concluir(.failure(ErroConta.credencial))
            return
        }
        let credencial = OAuthProvider.appleCredential(
            withIDToken: token, rawNonce: nonce, fullName: apple.fullName
        )
        let codigo = apple.authorizationCode.flatMap { String(data: $0, encoding: .utf8) }
        concluir(.success(Resultado(credencial: credencial, codigoAutorizacao: codigo)))
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        concluir(.failure(error))
    }

    private func concluir(_ resultado: Result<Resultado, Error>) {
        let continuacao = continuacao
        self.continuacao = nil
        controlador = nil
        janela = nil
        nonce = nil
        continuacao?.resume(with: resultado)
    }
}
