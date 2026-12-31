import SwiftUI

@MainActor
final class Guia: ObservableObject {
    let lugares: [Lugar]
    let banco: BancoLocal?
    let sessao: SessaoConta
    @Published var erroPersistencia: String?
    @Published private(set) var salvos: [String] = []
    @Published var aba = 0
    @Published private(set) var avaliacoes: [String: Avaliacao] = [:]
    var indices: [String: Int] = [:]
    private var usuarioCaderno: String?
    private var cadernoCarregado = false
    private var permiteSalvarCaderno = false

    init(banco bancoExistente: BancoLocal? = nil) {
        let armazenamento: BancoLocal?
        do {
            armazenamento = try bancoExistente ?? BancoLocal()
        } catch {
            armazenamento = nil
            erroPersistencia = "Não foi possível abrir o banco local. Seus dados anteriores foram preservados."
        }
        banco = armazenamento
        sessao = SessaoConta(banco: armazenamento)
        do {
            try armazenamento?.preservarCadernoLegado(
                favoritos: UserDefaults.standard.stringArray(forKey: "salvos") ?? [],
                avaliacoes: Avaliacao.carregar()
            )
        } catch {
            erroPersistencia = "Não foi possível arquivar os dados antigos. A cópia anterior foi preservada."
        }
        do {
            guard let url = Bundle.main.url(forResource: "Lugares", withExtension: "json")
            else { throw CocoaError(.fileNoSuchFile) }
            lugares = try JSONDecoder().decode([Lugar].self, from: Data(contentsOf: url))
        } catch {
            lugares = []
            print("Erro ao abrir Lugares.json: \(error)")
        }
        sessao.aoAlterarUsuario = { [weak self] usuarioID in
            self?.ativarCaderno(usuarioID: usuarioID)
        }
        sessao.aoAtualizarDados = { [weak self] id in
            guard let self, self.sessao.usuario?.id == id else { return }
            self.ativarCaderno(usuarioID: id, forcar: true)
        }
        ativarCaderno(usuarioID: sessao.usuario?.id)
    }

    private func ativarCaderno(usuarioID: String?, forcar: Bool = false) {
        guard forcar || !cadernoCarregado || usuarioID != usuarioCaderno else { return }
        usuarioCaderno = usuarioID
        cadernoCarregado = true
        permiteSalvarCaderno = false
        // Limpa o estado anterior inclusive quando a leitura da nova conta falha.
        salvos = []
        avaliacoes = [:]
        indices = [:]
        guard let banco else { return }
        do {
            let caderno = try banco.carregarCaderno(usuarioID: usuarioID)
            salvos = caderno.favoritos
            avaliacoes = caderno.avaliacoes
            permiteSalvarCaderno = true
        } catch {
            erroPersistencia = "Não foi possível carregar os favoritos e avaliações desta conta. Os dados salvos foram preservados."
        }
    }

    private func gravarCaderno(favoritos: [String], avaliacoes novas: [String: Avaliacao]) -> Bool {
        guard permiteSalvarCaderno, usuarioCaderno == sessao.usuario?.id, let banco else {
            erroPersistencia = "Não foi possível salvar. Abra novamente a tela na conta atual."
            return false
        }
        do {
            try banco.salvarCaderno(usuarioID: usuarioCaderno, favoritos: favoritos, avaliacoes: novas)
            salvos = favoritos
            avaliacoes = novas
            return true
        } catch {
            erroPersistencia = "Não foi possível salvar suas alterações neste dispositivo."
            return false
        }
    }

    func alternar(_ lugar: Lugar) {
        var novos = salvos
        if novos.contains(lugar.id) {
            novos.removeAll { $0 == lugar.id }
        } else {
            novos.append(lugar.id)
        }
        _ = gravarCaderno(favoritos: novos, avaliacoes: avaliacoes)
    }

    @discardableResult
    func salvarAvaliacao(_ avaliacao: Avaliacao?, lugarID: String, usuarioID: String?) -> Bool {
        guard usuarioID == sessao.usuario?.id else {
            erroPersistencia = "A conta mudou. Abra novamente a avaliação."
            return false
        }
        var novas = avaliacoes
        novas[lugarID] = avaliacao
        return gravarCaderno(favoritos: salvos, avaliacoes: novas)
    }

    var favoritos: [Lugar] {
        salvos.compactMap { id in lugares.first { $0.id == id } }
    }
}
