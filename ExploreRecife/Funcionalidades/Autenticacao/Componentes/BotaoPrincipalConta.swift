import SwiftUI

struct BotaoPrincipalConta: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .padding(.horizontal, 40)
            .padding(.vertical, 17)
            .frame(minWidth: 190, minHeight: 56)
            .background(Color.oceano.opacity(configuration.isPressed ? 0.8 : 1), in: Capsule())
    }
}
