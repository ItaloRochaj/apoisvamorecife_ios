import Foundation
import SwiftData
import UIKit
import Testing
@testable import ExploreRecife

@Suite("Sincronização privada", .serialized)
@MainActor
struct ExploreRecifeTests {
    private func exemplo() -> DadosSincronizados {
        DadosSincronizados(perfil: DadosPerfil(nome: "Pessoa", cidade: "Recife"),
                           favoritos: ["marco"], avaliacoes: [:], foto: nil)
    }

    private func armazenamento() throws -> BancoLocal {
        try BancoLocal(url: FileManager.default.temporaryDirectory
            .appendingPathComponent("Sincronizacao-" + UUID().uuidString + ".sqlite"))
    }

    @Test("Edições independentes e exclusões são combinadas")
    func combinarDiferencas() {
        let base = exemplo()
        var local = base
        local.favoritos = ["cais"]
        local.perfil.nome = "Nome local"
        local.avaliacoes["marco"] = Avaliacao(estrelas: 4, comentario: "Local")
        var remoto = base
        remoto.favoritos.append("frevo")
        remoto.perfil.cidade = "Olinda"
        remoto.avaliacoes["frevo"] = Avaliacao(estrelas: 5, comentario: "Remoto")
        let resultado = DadosSincronizados.mesclar(base: base, local: local, remoto: remoto)
        #expect(Set(resultado.favoritos) == Set(["cais", "frevo"]))
        #expect(resultado.perfil.nome == "Nome local")
        #expect(resultado.perfil.cidade == "Olinda")
        #expect(resultado.avaliacoes.count == 2)
    }

    @Test("Primeiro acesso mantém os dados existentes na nuvem")
    func primeiroAcesso() {
        var local = exemplo()
        local.favoritos = ["cais"]
        local.avaliacoes["marco"] = Avaliacao(estrelas: 1, comentario: "Local antigo")
        var remoto = exemplo()
        remoto.perfil.nome = "Nome da nuvem"
        remoto.avaliacoes["marco"] = Avaliacao(estrelas: 5, comentario: "Nuvem")
        let resultado = DadosSincronizados.mesclar(base: nil, local: local, remoto: remoto)
        #expect(resultado.perfil.nome == "Nome da nuvem")
        #expect(resultado.avaliacoes["marco"]?.comentario == "Nuvem")
        #expect(Set(resultado.favoritos) == Set(["marco", "cais"]))
    }

    @Test("Conflito no mesmo item segue a política documentada")
    func conflitoMesmoItem() {
        var base = exemplo()
        base.avaliacoes["marco"] = Avaliacao(estrelas: 3, comentario: "Original")
        var local = base
        local.avaliacoes["marco"] = nil
        var remoto = base
        remoto.avaliacoes["marco"] = Avaliacao(estrelas: 5, comentario: "Outro aparelho")
        let resultado = DadosSincronizados.mesclar(base: base, local: local, remoto: remoto)
        #expect(resultado.avaliacoes["marco"] == nil)
    }

    @Test("Roteiros distintos sobrevivem a edições simultâneas")
    func combinarRoteiros() {
        var base = exemplo()
        let primeiro = RoteiroPerfil(nome: "Original", paradas: ["marco"])
        base.perfil.roteiros = [primeiro]
        var local = base
        local.perfil.roteiros[0].nome = "Nome local"
        var remoto = base
        let segundo = RoteiroPerfil(nome: "Novo roteiro", paradas: ["frevo"])
        remoto.perfil.roteiros.append(segundo)
        let resultado = DadosSincronizados.mesclar(base: base, local: local, remoto: remoto)
        #expect(resultado.perfil.roteiros.count == 2)
        #expect(resultado.perfil.roteiros.first(where: { $0.id == primeiro.id })?.nome == "Nome local")
        #expect(resultado.perfil.roteiros.contains(where: { $0.id == segundo.id }))
    }

    @Test("Conteúdo inválido ou acima do limite é rejeitado")
    func validarConteudo() throws {
        var dados = exemplo()
        dados.foto = Data(repeating: 0, count: 200_001)
        #expect(throws: (any Error).self) { try dados.textoCodificado() }
        dados.foto = nil
        dados.avaliacoes["marco"] = Avaliacao(estrelas: 6, comentario: "Inválido")
        #expect(throws: (any Error).self) { try dados.textoCodificado() }
        #expect(throws: (any Error).self) {
            try DadosSincronizados.decodificar(texto: "inválido", foto: nil)
        }
    }

    @Test("Edição local durante envio não é sobrescrita pela resposta")
    func editarDuranteEnvio() throws {
        let banco = try armazenamento()
        let usuario = UsuarioConta(id: "A", nome: "Pessoa", email: "a@example.invalid")
        try banco.salvarDadosPerfil(exemplo().perfil, usuario: usuario)
        try banco.salvarCaderno(usuarioID: usuario.id, favoritos: ["marco"], avaliacoes: [:])
        try banco.configurarSincronizacao(usuarioID: usuario.id, habilitada: true)
        let inicial = try banco.prepararSincronizacao(usuario: usuario)
        _ = try banco.aplicarSincronizacao(inicial.local, enviado: inicial, usuario: usuario)
        let enviado = try banco.prepararSincronizacao(usuario: usuario)
        var remoto = enviado.local
        remoto.favoritos.append("frevo")
        try banco.salvarCaderno(usuarioID: usuario.id, favoritos: ["cais"], avaliacoes: [:])
        let pendente = try banco.aplicarSincronizacao(remoto, enviado: enviado, usuario: usuario)
        let resultado = try banco.prepararSincronizacao(usuario: usuario)
        #expect(pendente)
        #expect(Set(resultado.local.favoritos) == Set(["cais", "frevo"]))
        #expect(resultado.base == remoto)
    }

    @Test("Schema anterior é migrado sem atribuir o arquivo legado")
    func migrarSchemaAnterior() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("Migracao-" + UUID().uuidString + ".sqlite")
        try autoreleasepool {
            let schema = Schema([PerfilLocal.self, CadernoLocal.self])
            let configuracao = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
            let container = try ModelContainer(for: schema, configurations: [configuracao])
            let contexto = ModelContext(container)
            contexto.insert(CadernoLocal(id: "dispositivo", favoritos: ["historico"],
                                          avaliacoes: try JSONEncoder().encode([String: Avaliacao]())))
            try contexto.save()
        }
        let banco = try BancoLocal(url: url)
        let usuario = UsuarioConta(id: "nova", nome: "Pessoa", email: "a@example.invalid")
        let dados = try banco.prepararSincronizacao(usuario: usuario)
        #expect(dados.local.favoritos.isEmpty)
        #expect(!dados.habilitada && dados.base == nil)
        let legados = try banco.container.mainContext.fetch(FetchDescriptor<CadernoLocal>())
        #expect(legados.first(where: { $0.id == "dispositivo" })?.favoritos == ["historico"])
    }

    @Test("Foto inválida é rejeitada e foto grande é otimizada")
    func validarFoto() throws {
        #expect(throws: (any Error).self) { try FotoContaSincronizavel.preparar(Data([1, 2, 3])) }
        // Pixels variados garantem um PNG realmente acima do limite, sem depender de uma foto externa.
        var estado: UInt32 = 0x12345678
        let pixels = Data((0..<(600 * 600 * 3)).map { _ -> UInt8 in
            estado ^= estado << 13
            estado ^= estado >> 17
            estado ^= estado << 5
            return UInt8(truncatingIfNeeded: estado)
        })
        let provedor = try #require(CGDataProvider(data: pixels as CFData))
        let imagem = try #require(CGImage(
            width: 600, height: 600, bitsPerComponent: 8, bitsPerPixel: 24, bytesPerRow: 1800,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: 0),
            provider: provedor, decode: nil, shouldInterpolate: false, intent: .defaultIntent
        ))
        let foto = try #require(UIImage(cgImage: imagem).pngData())
        #expect(foto.count > 200_000)
        let preparada = try FotoContaSincronizavel.preparar(foto)
        #expect(preparada.count <= 200_000)
        #expect(UIImage(data: preparada) != nil)
    }

    @Test("Conta não verificada e liberação global desligada não enviam dados")
    func bloquearEnvioNaoLiberado() async throws {
        let banco = try armazenamento()
        let usuario = UsuarioConta(id: "A", nome: "A", email: "a@example.invalid")
        try banco.configurarSincronizacao(usuarioID: usuario.id, habilitada: true)
        let repositorio = RepositorioSuspenso()
        let naoVerificado = SincronizadorConta(banco: banco, disponivel: true, repositorio: repositorio)
        naoVerificado.iniciar(usuario: usuario, verificado: false)
        naoVerificado.solicitar(imediatamente: true)
        try await Task.sleep(for: .milliseconds(30))
        #expect(repositorio.continuacao == nil)
        naoVerificado.suspender()
        let naoLiberado = SincronizadorConta(banco: banco, disponivel: false, repositorio: repositorio)
        naoLiberado.iniciar(usuario: usuario, verificado: true)
        naoLiberado.solicitar(imediatamente: true)
        try await Task.sleep(for: .milliseconds(30))
        #expect(repositorio.continuacao == nil)
        naoLiberado.suspender()
    }

    @Test("Excluir uma conta preserva outra conta e visitante após reabrir SQLite")
    func excluirContaIsoladamente() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("Exclusao-" + UUID().uuidString + ".sqlite")
        let a = UsuarioConta(id: "QA-A", nome: "A", email: "a@example.invalid")
        let b = UsuarioConta(id: "QA-B", nome: "B", email: "b@example.invalid")
        try autoreleasepool {
            let banco = try BancoLocal(url: url)
            for pessoa in [a, b] {
                try banco.salvarDadosPerfil(DadosPerfil(nome: pessoa.nome, cidade: "Recife"), usuario: pessoa)
                try banco.salvarCaderno(usuarioID: pessoa.id, favoritos: [pessoa.id],
                                        avaliacoes: [pessoa.id: Avaliacao(estrelas: 5, comentario: pessoa.nome)])
                try banco.configurarSincronizacao(usuarioID: pessoa.id, habilitada: true)
            }
            try banco.salvarCaderno(usuarioID: nil, favoritos: ["visitante"], avaliacoes: [:])
            try banco.excluirDadosConta(usuarioID: a.id)
            try banco.excluirDadosConta(usuarioID: a.id)
        }
        let banco = try BancoLocal(url: url)
        let cadernoA = try banco.carregarCaderno(usuarioID: a.id)
        let cadernoB = try banco.carregarCaderno(usuarioID: b.id)
        let visitante = try banco.carregarCaderno(usuarioID: nil)
        #expect(cadernoA.favoritos.isEmpty && cadernoA.avaliacoes.isEmpty)
        #expect(cadernoB.favoritos == [b.id] && cadernoB.avaliacoes[b.id]?.comentario == "B")
        #expect(visitante.favoritos == ["visitante"])
        let perfis = try banco.container.mainContext.fetch(FetchDescriptor<PerfilLocal>())
        let estados = try banco.container.mainContext.fetch(FetchDescriptor<EstadoSincronizacaoLocal>())
        #expect(!perfis.contains(where: { $0.usuarioID == a.id }))
        #expect(perfis.contains(where: { $0.usuarioID == b.id }))
        #expect(!estados.contains(where: { $0.usuarioID == a.id }))
        #expect(estados.contains(where: { $0.usuarioID == b.id }))
    }

    @Test("Resposta anterior é descartada após troca de conta")
    func trocarContaDuranteRede() async throws {
        let banco = try armazenamento()
        let a = UsuarioConta(id: "A", nome: "A", email: "a@example.invalid")
        let b = UsuarioConta(id: "B", nome: "B", email: "b@example.invalid")
        try banco.salvarCaderno(usuarioID: a.id, favoritos: ["marco"], avaliacoes: [:])
        try banco.salvarCaderno(usuarioID: b.id, favoritos: ["frevo"], avaliacoes: [:])
        try banco.configurarSincronizacao(usuarioID: a.id, habilitada: true)
        let repositorio = RepositorioSuspenso()
        let sincronizador = SincronizadorConta(banco: banco, disponivel: true, repositorio: repositorio)
        var importacoes = 0
        sincronizador.aoReceberDados = { _ in importacoes += 1 }
        sincronizador.iniciar(usuario: a, verificado: true)
        sincronizador.solicitar(imediatamente: true)
        for _ in 0..<100 {
            if repositorio.continuacao != nil { break }
            try await Task.sleep(for: .milliseconds(20))
        }
        #expect(repositorio.continuacao != nil)
        sincronizador.iniciar(usuario: b, verificado: true)
        var remoto = exemplo()
        remoto.favoritos = ["irb"]
        repositorio.continuacao?.resume(returning: remoto)
        try await Task.sleep(for: .milliseconds(100))
        let resultadoA = try banco.carregarCaderno(usuarioID: a.id)
        let resultadoB = try banco.carregarCaderno(usuarioID: b.id)
        #expect(resultadoA.favoritos == ["marco"])
        #expect(resultadoB.favoritos == ["frevo"])
        #expect(importacoes == 0 && !sincronizador.emAndamento)
    }
}

@MainActor
private final class RepositorioSuspenso: RepositorioDadosPessoais {
    var continuacao: CheckedContinuation<DadosSincronizados, Error>?

    func sincronizar(usuarioID: String, base: DadosSincronizados?, local: DadosSincronizados) async throws -> DadosSincronizados {
        try await withCheckedThrowingContinuation { continuacao = $0 }
    }

    func prepararExclusao(usuarioID: String) async throws {}
}
