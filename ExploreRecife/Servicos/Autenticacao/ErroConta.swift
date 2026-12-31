import Foundation

enum ErroConta: LocalizedError {
    case configuracao(String)
    case apresentacao
    case credencial
    case bancoIndisponivel

    var errorDescription: String? {
        switch self {
        case .configuracao(let mensagem): return mensagem
        case .apresentacao: return "Não foi possível abrir o login. Tente novamente."
        case .credencial: return "O serviço de login não retornou uma credencial válida. Tente novamente."
        case .bancoIndisponivel: return "Não foi possível acessar os dados deste aparelho. Feche e abra o app para tentar novamente."
        }
    }
}
