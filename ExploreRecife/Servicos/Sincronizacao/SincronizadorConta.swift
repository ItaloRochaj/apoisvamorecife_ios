import Foundation
import Observation
import Network

@MainActor
@Observable
final class SincronizadorConta {
    static var liberadaNestaVersao: Bool {
        struct Configuracao: Decodable { let habilitada: Bool }
        guard let url = Bundle.main.url(forResource: "SincronizacaoNuvem", withExtension: "json"),
              let dados = try? Data(contentsOf: url),
              let configuracao = try? JSONDecoder().decode(Configuracao.self, from: dados) else { return false }
        return configuracao.habilitada
    }

    let disponivel: Bool
    private(set) var habilitada = false
    private(set) var emAndamento = false
    private(set) var mensagem = "Seus dados estão salvos neste aparelho."
    private(set) var ultimaSincronizacao: Date?
    @ObservationIgnored var aoReceberDados: ((String) -> Void)?
    @ObservationIgnored private let banco: BancoLocal?
    @ObservationIgnored private var repositorio: (any RepositorioDadosPessoais)?
    @ObservationIgnored private var usuario: UsuarioConta?
    @ObservationIgnored private var verificado = false
    @ObservationIgnored private var geracao = UUID()
    @ObservationIgnored private var atraso: Task<Void, Never>?
    @ObservationIgnored private var trabalho: Task<Void, Never>?
    @ObservationIgnored private var repetir = false
    @ObservationIgnored private var monitor: NWPathMonitor?

    init(banco: BancoLocal?, disponivel: Bool? = nil,
         repositorio: (any RepositorioDadosPessoais)? = nil) {
        self.banco = banco
        self.disponivel = disponivel ?? Self.liberadaNestaVersao
        self.repositorio = repositorio
        banco?.aoAlterarDados = { [weak self] id in
            guard self?.usuario?.id == id else { return }
            self?.solicitar()
        }
    }

    func iniciar(usuario: UsuarioConta?, verificado: Bool) {
        if self.usuario?.id == usuario?.id, self.verificado == verificado {
            self.usuario = usuario
            observarRede()
            solicitar()
            return
        }
        suspender()
        self.usuario = usuario
        self.verificado = verificado
        ultimaSincronizacao = nil
        habilitada = false
        guard let usuario, let banco else {
            mensagem = "Seus dados estão salvos neste aparelho."
            return
        }
        do { habilitada = try banco.sincronizacaoHabilitada(usuarioID: usuario.id) }
        catch {
            mensagem = "Não foi possível ler as preferências de sincronização."
            return
        }
        mensagem = verificado ? "Seus dados estão salvos neste aparelho." : "Confirme seu e-mail para sincronizar."
        observarRede()
        solicitar()
    }

    func configurar(habilitada nova: Bool) throws {
        guard disponivel, let usuario, let banco, verificado else {
            throw ErroConta.configuracao("Não foi possível ativar a sincronização nesta conta.")
        }
        let anterior = habilitada
        habilitada = nova
        do { try banco.configurarSincronizacao(usuarioID: usuario.id, habilitada: nova) }
        catch {
            habilitada = anterior
            throw error
        }
        if nova {
            observarRede()
            solicitar()
        } else {
            suspender()
            mensagem = "Sincronização pausada neste aparelho. A cópia já enviada permanece na sua conta."
        }
    }

    func solicitar(imediatamente: Bool = false) {
        guard disponivel, habilitada, verificado, usuario != nil else { return }
        if trabalho != nil {
            repetir = true
            return
        }
        atraso?.cancel()
        let geracao = geracao
        atraso = Task { @MainActor [weak self] in
            if !imediatamente {
                do { try await Task.sleep(for: .seconds(1)) }
                catch { return }
            }
            guard let self, !Task.isCancelled, self.geracao == geracao else { return }
            self.atraso = nil
            self.trabalho = Task { @MainActor [weak self] in await self?.executar(geracao: geracao) }
        }
    }

    func suspender() {
        monitor?.cancel()
        monitor = nil
        geracao = UUID()
        atraso?.cancel()
        atraso = nil
        trabalho?.cancel()
        trabalho = nil
        repetir = false
        emAndamento = false
    }

    /// Executada mesmo se o usuário pausou a sincronização, para apagar a cópia existente.
    func prepararExclusao(usuarioID: String) async throws {
        guard disponivel else { return }
        suspender()
        try await obterRepositorio().prepararExclusao(usuarioID: usuarioID)
    }

    private func observarRede() {
        guard disponivel, habilitada, verificado, usuario != nil, monitor == nil else { return }
        let monitor = NWPathMonitor()
        self.monitor = monitor
        let geracao = geracao
        monitor.pathUpdateHandler = { [weak self] caminho in
            guard caminho.status == .satisfied else { return }
            Task { @MainActor [weak self] in
                guard let self, self.geracao == geracao else { return }
                self.solicitar()
            }
        }
        monitor.start(queue: DispatchQueue(label: "br.apoisvamorecife.sincronizacao"))
    }

    private func obterRepositorio() throws -> any RepositorioDadosPessoais {
        if let repositorio { return repositorio }
        let novo = try RepositorioFirestore()
        repositorio = novo
        return novo
    }

    private func executar(geracao: UUID) async {
        guard let usuario, let banco, self.geracao == geracao else { return }
        emAndamento = true
        mensagem = "Sincronizando seus dados…"
        defer {
            if self.geracao == geracao {
                emAndamento = false
                trabalho = nil
            }
        }
        do {
            let repositorio = try obterRepositorio()
            var pendente = false
            for _ in 0..<3 {
                repetir = false
                try Task.checkCancellation()
                if let foto = try banco.capturarDados(usuario: usuario).foto, foto.count > 200_000 {
                    try banco.salvarFoto(FotoContaSincronizavel.preparar(foto), usuario: usuario)
                }
                let preparacao = try banco.prepararSincronizacao(usuario: usuario)
                guard preparacao.habilitada else { return }
                let resultado = try await repositorio.sincronizar(
                    usuarioID: usuario.id, base: preparacao.base, local: preparacao.local
                )
                try Task.checkCancellation()
                guard self.geracao == geracao, self.usuario?.id == usuario.id, habilitada else { return }
                pendente = try banco.aplicarSincronizacao(resultado, enviado: preparacao, usuario: usuario)
                aoReceberDados?(usuario.id)
                if !pendente && !repetir { break }
            }
            ultimaSincronizacao = Date()
            mensagem = pendente || repetir ? "Há alterações locais aguardando sincronização." : "Seus dados estão sincronizados."
            if pendente || repetir {
                trabalho = nil
                solicitar()
            }
        } catch is CancellationError {
            // Uma sessão anterior não pode alterar os dados nem o estado da sessão atual.
        } catch {
            guard self.geracao == geracao else { return }
            mensagem = (error as? ErroSincronizacao)?.errorDescription
                ?? "Não foi possível sincronizar. Seus dados locais foram preservados. Tente novamente com conexão."
        }
    }
}
