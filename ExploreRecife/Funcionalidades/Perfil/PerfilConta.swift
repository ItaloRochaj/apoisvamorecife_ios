import PhotosUI
import SwiftUI

struct PerfilConta: View {
    let sessao: SessaoConta
    @State private var selecao: PhotosPickerItem?
    @State private var carregando = false
    @State private var erro = false

    var body: some View {
        if let usuario = sessao.usuario {
            VStack(spacing: 14) {
                AvatarConta(dados: sessao.foto, url: usuario.fotoURL, tamanho: 64)
                Text(usuario.nome).font(.title3.bold())
                Text(usuario.email)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                PhotosPicker(selection: $selecao, matching: .images, photoLibrary: .shared()) {
                    Label("Alterar foto de perfil", systemImage: "camera")
                        .frame(minHeight: 44)
                }
                .disabled(carregando)
                if carregando {
                    ProgressView("Carregando foto…")
                }
                Text("A foto fica salva neste dispositivo.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .task(id: selecao) {
                guard let selecao else { return }
                let usuarioID = usuario.id
                carregando = true
                defer { carregando = false }
                do {
                    guard let dados = try await selecao.loadTransferable(type: Data.self),
                          let imagem = UIImage(data: dados),
                          imagem.size.width > 0, imagem.size.height > 0 else {
                        throw CocoaError(.fileReadCorruptFile)
                    }
                    try Task.checkCancellation()
                    // Reduz e recorta ao centro para guardar um avatar leve e quadrado.
                    let lado: CGFloat = 512
                    let escala = max(lado / imagem.size.width, lado / imagem.size.height)
                    let tamanho = CGSize(width: imagem.size.width * escala, height: imagem.size.height * escala)
                    let formato = UIGraphicsImageRendererFormat()
                    formato.scale = 1
                    formato.opaque = true
                    let avatar = UIGraphicsImageRenderer(size: CGSize(width: lado, height: lado), format: formato).image { contexto in
                        UIColor.white.setFill()
                        contexto.fill(CGRect(x: 0, y: 0, width: lado, height: lado))
                        imagem.draw(in: CGRect(
                            x: (lado - tamanho.width) / 2,
                            y: (lado - tamanho.height) / 2,
                            width: tamanho.width, height: tamanho.height
                        ))
                    }
                    guard let jpeg = avatar.jpegData(compressionQuality: 0.85) else {
                        throw CocoaError(.fileReadCorruptFile)
                    }
                    try sessao.atualizarFoto(jpeg, usuarioID: usuarioID)
                } catch is CancellationError {
                    return
                } catch {
                    if !Task.isCancelled { erro = true }
                }
            }
            .alert("Não foi possível carregar a foto", isPresented: $erro) {
                Button("OK", role: .cancel) { selecao = nil }
            } message: {
                Text("Tente novamente ou escolha outra imagem.")
            }
        }
    }
}
