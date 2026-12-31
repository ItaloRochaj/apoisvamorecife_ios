import SwiftUI

struct BotoesSociaisConta: View {
    let cadastro: Bool
    let google: () -> Void
    let apple: () -> Void
    @Environment(\.dynamicTypeSize) private var tamanho
    @ScaledMetric(relativeTo: .body) private var tamanhoIcone = 24.0

    var body: some View {
        VStack(spacing: 24) {
            Text(cadastro ? "ou cadastre-se com" : "ou entre com")
                .font(.footnote)
                .foregroundStyle(.secondary)

            let layout = tamanho.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: 12))
                : AnyLayout(HStackLayout(spacing: 12))

            layout {
                Button(action: google) {
                    HStack(spacing: 10) {
                        Image("googleLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: tamanhoIcone, height: tamanhoIcone)
                            .accessibilityHidden(true)
                        Text("Google")
                            .font(.body.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(Color(uiColor: .systemBackground), in: Capsule())
                    .overlay { Capsule().stroke(Color.secondary.opacity(0.16), lineWidth: 1) }
                    .contentShape(Capsule())
                    .shadow(color: .black.opacity(0.12), radius: 2, y: 2)
                }
                .accessibilityLabel(cadastro ? "Cadastrar com Google" : "Entrar com Google")

                Button(action: apple) {
                    HStack(spacing: 10) {
                        Image(systemName: "apple.logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: tamanhoIcone, height: tamanhoIcone)
                            .accessibilityHidden(true)
                        Text("Apple")
                            .font(.body.weight(.medium))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(.black, in: Capsule())
                    .overlay { Capsule().stroke(.white.opacity(0.16), lineWidth: 1) }
                    .contentShape(Capsule())
                    .shadow(color: .black.opacity(0.12), radius: 2, y: 2)
                }
                .accessibilityLabel(cadastro ? "Cadastrar com Apple" : "Entrar com Apple")
            }
            .buttonStyle(.plain)
            .frame(maxWidth: 320)
        }
    }
}
