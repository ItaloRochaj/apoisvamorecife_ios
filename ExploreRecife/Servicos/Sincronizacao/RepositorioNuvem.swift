import FirebaseAuth
import FirebaseCore
import FirebaseFirestore
import Foundation
import UIKit

@MainActor
protocol RepositorioDadosPessoais {
    func sincronizar(usuarioID: String, base: DadosSincronizados?, local: DadosSincronizados) async throws -> DadosSincronizados
    func prepararExclusao(usuarioID: String) async throws
}

enum ErroSincronizacao: LocalizedError {
    case contaEmExclusao
    case formatoIncompativel

    var errorDescription: String? {
        switch self {
        case .contaEmExclusao: return "Esta conta está em exclusão. Conclua a exclusão nas configurações."
        case .formatoIncompativel: return "Os dados da nuvem não são compatíveis com esta versão. Sua cópia local foi preservada."
        }
    }
}

@MainActor
final class RepositorioFirestore: RepositorioDadosPessoais {
    private let banco: Firestore
    private static let bancoCompartilhado: Firestore = {
        let banco = Firestore.firestore()
        let configuracao = FirestoreSettings()
        configuracao.cacheSettings = MemoryCacheSettings()
        banco.settings = configuracao
        return banco
    }()

    init() throws {
        guard FirebaseApp.app() != nil else {
            throw ErroConta.configuracao("Não foi possível conectar a sincronização.")
        }
        // SQLite é a única fila persistente; o SDK usa somente cache em memória.
        banco = Self.bancoCompartilhado
    }

    func sincronizar(usuarioID: String, base: DadosSincronizados?, local: DadosSincronizados) async throws -> DadosSincronizados {
        guard !usuarioID.isEmpty, usuarioID.count <= 128, !usuarioID.contains("/"),
              usuarioID != ".", usuarioID != "..", Auth.auth().currentUser?.uid == usuarioID else {
            throw ErroConta.configuracao("A conta mudou. Tente novamente.")
        }
        _ = try local.textoCodificado()
        if let base { _ = try base.textoCodificado() }
        let referencia = banco.collection("usuarios").document(usuarioID)
        let resposta = try await banco.runTransaction { transacao, erro in
            do {
                let documento = try transacao.getDocument(referencia)
                var remoto: DadosSincronizados?
                var revisao = 0
                if let dados = documento.data() {
                    if dados["status"] as? String == "deleted" { throw ErroSincronizacao.contaEmExclusao }
                    guard dados["schema"] as? Int == 1, dados["status"] as? String == "active",
                          let numero = dados["revision"] as? Int, numero >= 1, numero < Int.max,
                          let texto = dados["payload"] as? String,
                          let foto = dados["avatar"] as? Data else {
                        throw ErroSincronizacao.formatoIncompativel
                    }
                    revisao = numero
                    remoto = try DadosSincronizados.decodificar(texto: texto, foto: foto)
                    if !foto.isEmpty && UIImage(data: foto) == nil {
                        throw ErroSincronizacao.formatoIncompativel
                    }
                }
                let resultado = DadosSincronizados.mesclar(base: base, local: local, remoto: remoto)
                let texto = try resultado.textoCodificado()
                if remoto != resultado {
                    transacao.setData([
                        "schema": 1, "revision": revisao + 1, "payload": texto,
                        "avatar": resultado.foto ?? Data(), "status": "active",
                        "updatedAt": FieldValue.serverTimestamp(), "expiresAt": NSNull()
                    ], forDocument: referencia)
                }
                return resultado
            } catch let falha {
                erro?.pointee = falha as NSError
                return nil
            }
        }
        guard let resultado = resposta as? DadosSincronizados else {
            throw ErroSincronizacao.formatoIncompativel
        }
        return resultado
    }

    func prepararExclusao(usuarioID: String) async throws {
        guard !usuarioID.isEmpty, usuarioID.count <= 128, !usuarioID.contains("/"),
              usuarioID != ".", usuarioID != "..", Auth.auth().currentUser?.uid == usuarioID else {
            throw ErroConta.configuracao("A conta mudou. A exclusão foi interrompida.")
        }
        let referencia = banco.collection("usuarios").document(usuarioID)
        let expiracao = Timestamp(date: Date().addingTimeInterval(48 * 60 * 60))
        _ = try await banco.runTransaction { transacao, erro in
            do {
                _ = try transacao.getDocument(referencia)
                // Apaga os dados pessoais e mantém uma barreira temporária contra tokens antigos.
                transacao.setData([
                    "schema": 1, "revision": 0, "payload": "", "avatar": Data(),
                    "status": "deleted", "updatedAt": FieldValue.serverTimestamp(),
                    "expiresAt": expiracao
                ], forDocument: referencia)
                return true
            } catch let falha {
                erro?.pointee = falha as NSError
                return nil
            }
        }
    }
}
