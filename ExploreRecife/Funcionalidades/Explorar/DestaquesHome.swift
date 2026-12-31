import SwiftUI

struct DestaquesHome: View {
    let lugares: [Lugar]
    @Environment(\.dynamicTypeSize) private var fonte
    @Environment(\.scenePhase) private var cena
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var sequencia: [Lugar] = []
    @State private var indice = 0
    @State private var interagindo = false
    @State private var visivel = false

    private var automatico: Bool {
        visivel && cena == .active && !interagindo
            && !reduzirMovimento && !voiceOver && sequencia.count > 1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if sequencia.indices.contains(indice) {
                let lugar = sequencia[indice]
                Label(lugar.category, systemImage: Lugar.icone(lugar.category))
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.tinta)

                ZStack(alignment: .topTrailing) {
                    CarrosselLugar(lugar: lugar, destaque: true)
                        .frame(height: fonte.isAccessibilitySize ? 350 : 225)
                        .clipShape(RoundedRectangle(cornerRadius: 23))
                    Coracao(lugar: lugar).padding(7)
                }
                .id(lugar.id)
                .accessibilityIdentifier("destaque-home-\(lugar.id)")
                .simultaneousGesture(
                    DragGesture(minimumDistance: 8)
                        .onChanged { _ in interagindo = true }
                        .onEnded { _ in interagindo = false }
                )
            }
        }
        .onAppear {
            sequencia = SelecaoDestaques.organizar(lugares)
            if !sequencia.indices.contains(indice) { indice = 0 }
            visivel = true
        }
        .onDisappear {
            visivel = false
            interagindo = false
        }
        .task(id: automatico) {
            guard automatico else { return }
            do {
                while !Task.isCancelled {
                    try await Task.sleep(for: .seconds(12))
                    try Task.checkCancellation()
                    avancar(1)
                }
            } catch is CancellationError {
                return
            } catch {
                return
            }
        }
    }

    private func avancar(_ passo: Int) {
        guard !sequencia.isEmpty else { return }
        indice = (indice + passo + sequencia.count) % sequencia.count
    }
}
