import Foundation
import SwiftData

@MainActor
final class BancoLocal {
    let container: ModelContainer
    private let contexto: ModelContext
    var aoAlterarDados: ((String) -> Void)?

    init(url: URL? = nil) throws {
        let destino: URL
        if let url {
            destino = url
        } else {
            let pasta = try FileManager.default.url(
                for: .applicationSupportDirectory, in: .userDomainMask,
                appropriateFor: nil, create: true
            ).appendingPathComponent("ApoisVamoRecife", isDirectory: true)
            try FileManager.default.createDirectory(at: pasta, withIntermediateDirectories: true)
            destino = pasta.appendingPathComponent("ApoisVamoRecife.sqlite")
        }
        let schema = Schema([PerfilLocal.self, CadernoLocal.self, EstadoSincronizacaoLocal.self])
        let configuracao = ModelConfiguration(
            schema: schema, url: destino, cloudKitDatabase: .none
        )
        container = try ModelContainer(for: schema, configurations: [configuracao])
        contexto = ModelContext(container)
        contexto.autosaveEnabled = false
    }

    // O registro antigo não tem proprietário confiável. Ele permanece arquivado,
    // sem ser associado automaticamente a uma conta nem ao visitante.
    func preservarCadernoLegado(
        favoritos: [String], avaliacoes: [String: Avaliacao]
    ) throws {
        guard try buscarCaderno(id: "dispositivo") == nil,
              !favoritos.isEmpty || !avaliacoes.isEmpty else { return }
        try gravarCaderno(id: "dispositivo", favoritos: favoritos, avaliacoes: avaliacoes)
    }

    func carregarCaderno(
        usuarioID: String?
    ) throws -> (favoritos: [String], avaliacoes: [String: Avaliacao]) {
        guard let registro = try buscarCaderno(id: identificadorCaderno(usuarioID)) else {
            return ([], [:])
        }
        return (registro.favoritos, try JSONDecoder().decode([String: Avaliacao].self, from: registro.avaliacoes))
    }

    func salvarCaderno(usuarioID: String?, favoritos: [String], avaliacoes: [String: Avaliacao]) throws {
        try gravarCaderno(id: identificadorCaderno(usuarioID), favoritos: favoritos, avaliacoes: avaliacoes)
    }

    private func identificadorCaderno(_ usuarioID: String?) -> String {
        usuarioID.map { "conta:" + $0 } ?? "visitante"
    }

    private func buscarCaderno(id: String) throws -> CadernoLocal? {
        var consulta = FetchDescriptor<CadernoLocal>(predicate: #Predicate { $0.id == id })
        consulta.fetchLimit = 1
        return try contexto.fetch(consulta).first
    }

    private func gravarCaderno(id: String, favoritos: [String], avaliacoes: [String: Avaliacao]) throws {
        do {
            let dados = try JSONEncoder().encode(avaliacoes)
            if let registro = try buscarCaderno(id: id) {
                registro.favoritos = favoritos
                registro.avaliacoes = dados
            } else {
                contexto.insert(CadernoLocal(id: id, favoritos: favoritos, avaliacoes: dados))
            }
            let dono = id.hasPrefix("conta:") ? String(id.dropFirst(6)) : nil
            if let dono { try marcarAlteracao(usuarioID: dono) }
            try contexto.save()
            if let dono { aoAlterarDados?(dono) }
        } catch {
            contexto.rollback()
            throw error
        }
    }

    func carregarPerfil(_ usuario: UsuarioConta) throws -> Data? {
        do {
            if let perfil = try buscarPerfil(id: usuario.id) {
                perfil.nome = usuario.nome
                perfil.email = usuario.email
                try contexto.save()
                return perfil.foto
            }
            let fotoLegada = UserDefaults.standard.data(forKey: "fotoPerfil." + usuario.id)
            contexto.insert(PerfilLocal(
                usuarioID: usuario.id, nome: usuario.nome, email: usuario.email, foto: fotoLegada
            ))
            try contexto.save()
            return fotoLegada
        } catch {
            contexto.rollback()
            throw error
        }
    }

    func salvarFoto(_ dados: Data, usuario: UsuarioConta) throws {
        do {
            if let perfil = try buscarPerfil(id: usuario.id) {
                perfil.foto = dados
            } else {
                contexto.insert(PerfilLocal(
                    usuarioID: usuario.id, nome: usuario.nome, email: usuario.email, foto: dados
                ))
            }
            try marcarAlteracao(usuarioID: usuario.id)
            try contexto.save()
            aoAlterarDados?(usuario.id)
        } catch {
            contexto.rollback()
            throw error
        }
    }

    func carregarDadosPerfil(usuario: UsuarioConta?) throws -> DadosPerfil {
        let id = usuario?.id ?? "__visitante_local__"
        guard let registro = try buscarPerfil(id: id), let dados = registro.dadosComplementares else {
            return DadosPerfil(nome: usuario?.nome ?? "Visitante", cidade: "Recife, PE")
        }
        return try JSONDecoder().decode(DadosPerfil.self, from: dados)
    }

    func salvarDadosPerfil(_ dados: DadosPerfil, usuario: UsuarioConta?, foto: Data? = nil) throws {
        do {
            let id = usuario?.id ?? "__visitante_local__"
            let bytes = try JSONEncoder().encode(dados)
            let registro: PerfilLocal
            if let existente = try buscarPerfil(id: id) {
                registro = existente
            } else {
                registro = PerfilLocal(usuarioID: id, nome: dados.nome, email: usuario?.email ?? "")
                contexto.insert(registro)
            }
            registro.dadosComplementares = bytes
            if let foto { registro.foto = foto }
            if let usuario { try marcarAlteracao(usuarioID: usuario.id) }
            try contexto.save()
            if let usuario { aoAlterarDados?(usuario.id) }
        } catch {
            contexto.rollback()
            throw error
        }
    }

    /// Exclui somente os registros cujo proprietário é a conta informada.
    func excluirDadosConta(usuarioID: String) throws {
        do {
            if let perfil = try buscarPerfil(id: usuarioID) { contexto.delete(perfil) }
            if let estado = try buscarEstado(usuarioID: usuarioID) { contexto.delete(estado) }
            if let caderno = try buscarCaderno(id: identificadorCaderno(usuarioID)) {
                contexto.delete(caderno)
            }
            try contexto.save()
            UserDefaults.standard.removeObject(forKey: "fotoPerfil." + usuarioID)
        } catch {
            contexto.rollback()
            throw error
        }
    }

    struct PreparacaoSincronizacao {
        let base: DadosSincronizados?
        let local: DadosSincronizados
        let versaoLocal: Int
        let habilitada: Bool
    }

    func configurarSincronizacao(usuarioID: String, habilitada: Bool) throws {
        do {
            let estado = try obterEstado(usuarioID: usuarioID)
            estado.habilitada = habilitada
            if habilitada { estado.pendente = true }
            try contexto.save()
            aoAlterarDados?(usuarioID)
        } catch {
            contexto.rollback()
            throw error
        }
    }

    func sincronizacaoHabilitada(usuarioID: String) throws -> Bool {
        try buscarEstado(usuarioID: usuarioID)?.habilitada ?? false
    }

    func prepararSincronizacao(usuario: UsuarioConta) throws -> PreparacaoSincronizacao {
        let estado = try buscarEstado(usuarioID: usuario.id)
        let base = try estado?.base.map { try JSONDecoder().decode(DadosSincronizados.self, from: $0) }
        return PreparacaoSincronizacao(base: base, local: try capturarDados(usuario: usuario),
                                      versaoLocal: estado?.versaoLocal ?? 0, habilitada: estado?.habilitada ?? false)
    }

    func capturarDados(usuario: UsuarioConta) throws -> DadosSincronizados {
        let perfil = try carregarDadosPerfil(usuario: usuario)
        let caderno = try carregarCaderno(usuarioID: usuario.id)
        return DadosSincronizados(perfil: perfil, favoritos: caderno.favoritos,
                                  avaliacoes: caderno.avaliacoes, foto: try buscarPerfil(id: usuario.id)?.foto)
    }

    /// Confirma a versão enviada sem perder edições locais feitas durante a operação de rede.
    func aplicarSincronizacao(_ remoto: DadosSincronizados, enviado: PreparacaoSincronizacao,
                              usuario: UsuarioConta) throws -> Bool {
        do {
            let estado = try obterEstado(usuarioID: usuario.id)
            guard estado.habilitada else { return false }
            let atual = try capturarDados(usuario: usuario)
            let resultado = estado.versaoLocal == enviado.versaoLocal ? remoto
                : DadosSincronizados.mesclar(base: enviado.local, local: atual, remoto: remoto)
            _ = try resultado.textoCodificado()
            let perfil: PerfilLocal
            if let existente = try buscarPerfil(id: usuario.id) {
                perfil = existente
            } else {
                perfil = PerfilLocal(usuarioID: usuario.id, nome: resultado.perfil.nome, email: usuario.email)
                contexto.insert(perfil)
            }
            perfil.nome = resultado.perfil.nome
            perfil.dadosComplementares = try JSONEncoder().encode(resultado.perfil)
            perfil.foto = resultado.foto
            let id = identificadorCaderno(usuario.id)
            let avaliacoes = try JSONEncoder().encode(resultado.avaliacoes)
            if let caderno = try buscarCaderno(id: id) {
                caderno.favoritos = resultado.favoritos
                caderno.avaliacoes = avaliacoes
            } else {
                contexto.insert(CadernoLocal(id: id, favoritos: resultado.favoritos, avaliacoes: avaliacoes))
            }
            estado.base = try JSONEncoder().encode(remoto)
            estado.pendente = resultado != remoto
            try contexto.save()
            return estado.pendente
        } catch {
            contexto.rollback()
            throw error
        }
    }

    private func buscarEstado(usuarioID: String) throws -> EstadoSincronizacaoLocal? {
        var consulta = FetchDescriptor<EstadoSincronizacaoLocal>(predicate: #Predicate { $0.usuarioID == usuarioID })
        consulta.fetchLimit = 1
        return try contexto.fetch(consulta).first
    }

    private func obterEstado(usuarioID: String) throws -> EstadoSincronizacaoLocal {
        if let existente = try buscarEstado(usuarioID: usuarioID) { return existente }
        let estado = EstadoSincronizacaoLocal(usuarioID: usuarioID)
        contexto.insert(estado)
        return estado
    }

    private func marcarAlteracao(usuarioID: String) throws {
        let estado = try obterEstado(usuarioID: usuarioID)
        estado.versaoLocal += 1
        estado.pendente = true
    }

    private func buscarPerfil(id: String) throws -> PerfilLocal? {
        var consulta = FetchDescriptor<PerfilLocal>(predicate: #Predicate { $0.usuarioID == id })
        consulta.fetchLimit = 1
        return try contexto.fetch(consulta).first
    }
}
