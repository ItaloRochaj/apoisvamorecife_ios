import SwiftUI

struct BoasVindas: View {
    let iniciar: () -> Void
    @Environment(\.dynamicTypeSize) private var tamanho
    var body: some View {
        GeometryReader { tela in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Spacer(minLength: 35)
                    Label("PERNAMBUCO · BRASIL", systemImage: "mappin.and.ellipse")
                        .font(.caption.bold()).tracking(1)
                    (Text("Explore\nRecife") + Text(".").foregroundColor(.sol))
                        .font(.system(size: tamanho.isAccessibilitySize ? 52 : 66, weight: .heavy)).fontWidth(.condensed)
                        .tracking(-2).minimumScaleFactor(0.72)
                        .accessibilityAddTraits(.isHeader)
                    Text("Dos passos do frevo às mesas de boteco, encontre histórias e sabores do Recife.")
                        .font(.body).padding(.bottom, 9)
                    Button(action: iniciar) {
                        HStack { Text("Começar a explorar"); Spacer(); Image(systemName: "arrow.right") }
                    }.buttonStyle(BotaoAzul())
                }
                .padding(24).frame(minHeight: tela.size.height)
            }
            .foregroundStyle(.white)
        }
        .background {
            ZStack {
                FotoCapa(nome: "rua0")
                LinearGradient(colors: [.clear, .black.opacity(0.14), Color(red: 0.01, green: 0.09, blue: 0.2).opacity(0.98)],
                               startPoint: .top, endPoint: .bottom)
            }.ignoresSafeArea()
        }
        .preferredColorScheme(.dark)
    }
}
