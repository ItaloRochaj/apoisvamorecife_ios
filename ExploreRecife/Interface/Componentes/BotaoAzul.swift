import SwiftUI

struct BotaoAzul: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.headline)
            .padding(.horizontal, 18).padding(.vertical, 15)
            .frame(maxWidth: .infinity, minHeight: 55)
            .foregroundStyle(.white)
            .background(Color.oceano.opacity(configuration.isPressed ? 0.8 : 1),
                        in: RoundedRectangle(cornerRadius: 17))
            .contentShape(Rectangle())
    }
}
