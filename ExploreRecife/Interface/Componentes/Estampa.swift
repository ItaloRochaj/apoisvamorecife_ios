import SwiftUI

struct Estampa: View {
    let foto: Foto
    let simbolo: String
    let cor: Color

    var body: some View {
        GeometryReader { proxy in
            let tamanho = min(proxy.size.width, proxy.size.height)
            ZStack {
                FotoCapa(nome: foto.key)
                cor.opacity(0.81)
                Circle().fill(Color.sol)
                    .frame(width: tamanho * 0.54)
                    .offset(x: tamanho * 0.19, y: -tamanho * 0.07)
                Image(systemName: simbolo)
                    .font(.system(size: tamanho * 0.33, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.22), radius: 2, y: 2)
                    .offset(y: tamanho * 0.06)
            }.clipped()
        }
    }
}
