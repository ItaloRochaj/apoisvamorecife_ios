import AVFoundation
import Observation

@MainActor
@Observable
final class ReproducaoAbertura {
    let player = AVPlayer()
    private(set) var concluida = false
    @ObservationIgnored private var observadores: [NSObjectProtocol] = []
    @ObservationIgnored private var observacaoStatus: NSKeyValueObservation?

    init() {
        guard let url = Bundle.main.url(forResource: "Abertura", withExtension: "mp4") else {
            concluida = true
            return
        }
        let item = AVPlayerItem(url: url)
        player.replaceCurrentItem(with: item)
        player.actionAtItemEnd = .pause

        for nome in [AVPlayerItem.didPlayToEndTimeNotification, AVPlayerItem.failedToPlayToEndTimeNotification] {
            let observador = NotificationCenter.default.addObserver(
                forName: nome, object: item, queue: .main
            ) { [weak self] _ in
                Task { @MainActor [weak self] in self?.concluir() }
            }
            observadores.append(observador)
        }
        observacaoStatus = item.observe(\.status, options: [.initial, .new]) { [weak self] item, _ in
            guard item.status == .failed else { return }
            Task { @MainActor [weak self] in self?.concluir() }
        }
    }

    func iniciar() {
        guard !concluida else { return }
        player.play()
    }

    func pausar() {
        player.pause()
    }

    func encerrar() {
        player.pause()
        observacaoStatus?.invalidate()
        observacaoStatus = nil
        for observador in observadores {
            NotificationCenter.default.removeObserver(observador)
        }
        observadores.removeAll()
        player.replaceCurrentItem(with: nil)
    }

    private func concluir() {
        player.pause()
        // Falhas de leitura também liberam o onboarding, sem prender a abertura.
        concluida = true
    }
}
