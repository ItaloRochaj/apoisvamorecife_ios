import Foundation

/// Conteúdo privado de uma conta. Credenciais e e-mail permanecem no Firebase Authentication.
struct DadosSincronizados: Codable, Equatable {
    var perfil: DadosPerfil
    var favoritos: [String]
    var avaliacoes: [String: Avaliacao]
    var foto: Data?

    struct Texto: Codable {
        var perfil: DadosPerfil
        var favoritos: [String]
        var avaliacoes: [String: Avaliacao]
    }

    func textoCodificado() throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let dados = try encoder.encode(Texto(perfil: perfil, favoritos: favoritos, avaliacoes: avaliacoes))
        guard dados.count <= 600_000, (foto?.count ?? 0) <= 200_000,
              let texto = String(data: dados, encoding: .utf8) else {
            throw ErroConta.configuracao("Seus dados excedem o limite desta versão da sincronização.")
        }
        _ = try Self.decodificar(texto: texto, foto: foto)
        return texto
    }

    static func decodificar(texto: String, foto: Data?) throws -> DadosSincronizados {
        guard texto.utf8.count <= 600_000, (foto?.count ?? 0) <= 200_000 else {
            throw ErroConta.configuracao("Os dados da nuvem excedem o limite permitido.")
        }
        let dados = try JSONDecoder().decode(Texto.self, from: Data(texto.utf8))
        guard dados.favoritos.count <= 500, dados.avaliacoes.count <= 500,
              dados.perfil.roteiros.count <= 100, dados.perfil.visitas.count <= 1000,
              dados.perfil.interesses.count <= 100,
              dados.perfil.nome.count <= 200, dados.perfil.cidade.count <= 200,
              Set(dados.perfil.roteiros.map(\.id)).count == dados.perfil.roteiros.count,
              dados.perfil.roteiros.allSatisfy({ $0.paradas.count <= 500 && $0.nome.count <= 200 }),
              dados.avaliacoes.values.allSatisfy({
                  ($0.estrelas.map { (1...5).contains($0) } ?? true) && $0.comentario.count <= Avaliacao.limite
              }) else {
            throw ErroConta.configuracao("Não foi possível validar os dados da nuvem. A cópia local foi preservada.")
        }
        return DadosSincronizados(perfil: dados.perfil, favoritos: dados.favoritos,
                                  avaliacoes: dados.avaliacoes, foto: foto?.isEmpty == false ? foto : nil)
    }

    /// Aplica somente diferenças locais sobre a versão mais recente do servidor.
    /// Em conflito no mesmo campo/avaliação/roteiro, vence a sincronização local aceita por último.
    static func mesclar(base: DadosSincronizados?, local: DadosSincronizados,
                        remoto: DadosSincronizados?) -> DadosSincronizados {
        guard var resultado = remoto else { return local }
        guard let base else {
            // Primeiro acesso: preserva o perfil já existente na nuvem e importa itens locais ausentes.
            resultado.favoritos = unir(resultado.favoritos, local.favoritos)
            resultado.perfil.visitas = unir(resultado.perfil.visitas, local.perfil.visitas)
            resultado.perfil.interesses = unir(resultado.perfil.interesses, local.perfil.interesses)
            for (id, avaliacao) in local.avaliacoes where resultado.avaliacoes[id] == nil {
                resultado.avaliacoes[id] = avaliacao
            }
            let existentes = Set(resultado.perfil.roteiros.map(\.id))
            resultado.perfil.roteiros += local.perfil.roteiros.filter { !existentes.contains($0.id) }
            if resultado.foto == nil { resultado.foto = local.foto }
            return resultado
        }
        if local.perfil.nome != base.perfil.nome { resultado.perfil.nome = local.perfil.nome }
        if local.perfil.cidade != base.perfil.cidade { resultado.perfil.cidade = local.perfil.cidade }
        if local.foto != base.foto { resultado.foto = local.foto }
        resultado.favoritos = aplicarLista(base: base.favoritos, local: local.favoritos, remoto: resultado.favoritos)
        resultado.perfil.visitas = aplicarLista(base: base.perfil.visitas, local: local.perfil.visitas, remoto: resultado.perfil.visitas)
        resultado.perfil.interesses = aplicarLista(base: base.perfil.interesses, local: local.perfil.interesses, remoto: resultado.perfil.interesses)
        for id in Set(base.avaliacoes.keys).union(local.avaliacoes.keys)
            where base.avaliacoes[id] != local.avaliacoes[id] {
            resultado.avaliacoes[id] = local.avaliacoes[id]
        }
        let anteriores = Dictionary(uniqueKeysWithValues: base.perfil.roteiros.map { ($0.id, $0) })
        let atuais = Dictionary(uniqueKeysWithValues: local.perfil.roteiros.map { ($0.id, $0) })
        let alterados = Set(anteriores.keys).union(atuais.keys).filter { anteriores[$0] != atuais[$0] }
        var roteiros = Dictionary(uniqueKeysWithValues: resultado.perfil.roteiros.map { ($0.id, $0) })
        for id in alterados { roteiros[id] = atuais[id] }
        let ordem = local.perfil.roteiros.map(\.id) + resultado.perfil.roteiros.map(\.id)
        var vistos = Set<UUID>()
        resultado.perfil.roteiros = ordem.compactMap { id in
            guard vistos.insert(id).inserted else { return nil }
            return roteiros[id]
        }
        return resultado
    }

    private static func unir(_ primeira: [String], _ segunda: [String]) -> [String] {
        var vistos = Set<String>()
        return (primeira + segunda).filter { vistos.insert($0).inserted }
    }

    private static func aplicarLista(base: [String], local: [String], remoto: [String]) -> [String] {
        let removidos = Set(base).subtracting(local)
        let adicionados = local.filter { !base.contains($0) }
        return unir(adicionados, remoto.filter { !removidos.contains($0) })
    }
}
