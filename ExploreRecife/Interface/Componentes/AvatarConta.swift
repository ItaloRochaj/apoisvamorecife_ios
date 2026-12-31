import SwiftUI

struct AvatarConta: View {
    let dados: Data?
    var url: URL? = nil
    var tamanho: CGFloat = 82

    var body: some View {
        Group {
            if let dados, let imagem = UIImage(data: dados) {
                Image(uiImage: imagem)
                    .resizable()
                    .scaledToFill()
            } else {
                AsyncImage(url: url) { fase in
                    if let imagem = fase.image {
                        imagem.resizable().scaledToFill()
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(Color.tinta, Color.apoio)
                    }
                }
            }
        }
        .frame(width: tamanho, height: tamanho)
        .clipShape(Circle())
        .overlay { Circle().stroke(Color.tinta.opacity(0.15), lineWidth: 1) }
        .accessibilityHidden(true)
    }
}
