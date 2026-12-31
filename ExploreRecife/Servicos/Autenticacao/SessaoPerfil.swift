import Foundation
import Observation

/// Estado do perfil local, separado por UID do Firebase ou pelo perfil de visitante.
@MainActor
@Observable
final class SessaoPerfil {
    var dados = DadosPerfil(nome: "Visitante", cidade: "Recife, PE") {
        didSet {
            guard !carregando, dados != oldValue else { return }
            persistir()
        }
    }
    var erroPersistencia: String?
    @ObservationIgnored private let banco: BancoLocal?
    @ObservationIgnored private var usuario: UsuarioConta?
    @ObservationIgnored private var carregando = false
    @ObservationIgnored private var podeSalvar = true

    private(set) var email = "Sem conta conectada"
    var usuarioID: String? { usuario?.id }

    init(banco: BancoLocal?) {
        self.banco = banco
        ativar(nil)
    }

    func ativar(_ usuario: UsuarioConta?) {
        carregando = true
        defer { carregando = false }
        self.usuario = usuario
        email = usuario?.email ?? "Sem conta conectada"
        erroPersistencia = nil
        podeSalvar = true
        dados = DadosPerfil(nome: usuario?.nome ?? "Visitante", cidade: "Recife, PE")
        guard let banco else {
            podeSalvar = false
            return
        }
        do {
            dados = try banco.carregarDadosPerfil(usuario: usuario)
        } catch {
            // Não sobrescreve um registro que não conseguiu ler.
            podeSalvar = false
            erroPersistencia = "Não foi possível carregar seus roteiros e visitas. Os dados salvos foram preservados."
        }
    }

    func persistir() {
        guard podeSalvar, let banco else {
            erroPersistencia = "O banco local está indisponível. As alterações do perfil ainda não foram salvas."
            return
        }
        do {
            try banco.salvarDadosPerfil(dados, usuario: usuario)
            erroPersistencia = nil
        } catch {
            erroPersistencia = "Não foi possível salvar o perfil neste dispositivo. Tente novamente."
        }
    }

    func atualizar(nome: String, cidade: String, usuarioID: String?, foto: Data? = nil) throws {
        guard usuarioID == self.usuarioID else {
            throw ErroConta.configuracao("A conta mudou. Abra novamente a edição do perfil.")
        }
        guard podeSalvar, let banco else { throw ErroConta.bancoIndisponivel }
        var novo = dados
        novo.nome = nome.trimmingCharacters(in: .whitespacesAndNewlines)
        novo.cidade = cidade.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !novo.nome.isEmpty, !novo.cidade.isEmpty else {
            throw ErroConta.configuracao("Informe seu nome e sua cidade.")
        }
        try banco.salvarDadosPerfil(novo, usuario: usuario, foto: foto)
        carregando = true
        dados = novo
        carregando = false
    }
}
