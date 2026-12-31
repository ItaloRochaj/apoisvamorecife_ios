import SwiftUI

struct FotoCapa: View {
    let nome: String
    var body: some View {
        GeometryReader { tamanho in
            Image(nome).resizable().scaledToFill()
                .frame(width: tamanho.size.width, height: tamanho.size.height)
                .clipped().accessibilityHidden(true)
        }
    }
}
