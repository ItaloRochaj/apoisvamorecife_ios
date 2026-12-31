import UIKit

enum FotoContaSincronizavel {
    static func preparar(_ dados: Data) throws -> Data {
        guard let imagem = UIImage(data: dados), imagem.size.width > 0, imagem.size.height > 0 else {
            throw ErroConta.configuracao("Não foi possível abrir a foto escolhida.")
        }
        if dados.count <= 200_000 { return dados }
        for lado in [512.0, 256.0] {
            let formato = UIGraphicsImageRendererFormat()
            formato.scale = 1
            formato.opaque = true
            let tamanho = CGSize(width: lado, height: lado)
            let renderizador = UIGraphicsImageRenderer(size: tamanho, format: formato)
            let resultado = renderizador.jpegData(withCompressionQuality: 0.65) { contexto in
                UIColor.white.setFill()
                contexto.fill(CGRect(origin: .zero, size: tamanho))
                let escala = max(lado / imagem.size.width, lado / imagem.size.height)
                let largura = imagem.size.width * escala
                let altura = imagem.size.height * escala
                imagem.draw(in: CGRect(x: (lado - largura) / 2, y: (lado - altura) / 2,
                                       width: largura, height: altura))
            }
            if resultado.count <= 200_000 { return resultado }
        }
        throw ErroConta.configuracao("Não foi possível preparar esta foto. Escolha outra imagem.")
    }
}
