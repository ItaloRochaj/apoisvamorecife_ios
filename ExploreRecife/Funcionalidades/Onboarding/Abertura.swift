import AVFoundation
import SwiftUI

struct Abertura: View {
    let aoTerminar: () -> Void
    @Environment(\.scenePhase) private var cena
    @State private var reproducao = ReproducaoAbertura()

    var body: some View {
        ZStack {
            // Cor do fundo na reprodução pelo AVPlayer, que aplica a conversão Rec. 709.
            Color(.sRGB, red: 27.0 / 255, green: 64.0 / 255, blue: 202.0 / 255, opacity: 1)
            VideoAbertura(player: reproducao.player)
        }
        .ignoresSafeArea()
        .statusBarHidden()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Abertura do ApoisVamo Recife")
        .onChange(of: cena, initial: true) { _, novaCena in
            if novaCena == .active {
                reproducao.iniciar()
            } else {
                reproducao.pausar()
            }
        }
        .onChange(of: reproducao.concluida, initial: true) { _, terminou in
            if terminou { aoTerminar() }
        }
        .onDisappear { reproducao.encerrar() }
    }
}

/// AVPlayerLayer exibe somente o vídeo, sem controles ou integração com a central de mídia.
private struct VideoAbertura: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> SuperficieVideo {
        let view = SuperficieVideo()
        view.camadaVideo?.videoGravity = .resizeAspect
        view.camadaVideo?.player = player
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ uiView: SuperficieVideo, context: Context) {
        uiView.camadaVideo?.player = player
    }

    static func dismantleUIView(_ uiView: SuperficieVideo, coordinator: ()) {
        uiView.camadaVideo?.player = nil
    }
}

#Preview("Abertura") {
    Abertura {}
}

private final class SuperficieVideo: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
    var camadaVideo: AVPlayerLayer? { layer as? AVPlayerLayer }
}
