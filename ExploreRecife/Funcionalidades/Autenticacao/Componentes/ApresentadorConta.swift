import SwiftUI

struct ApresentadorConta: UIViewControllerRepresentable {
    let aoResolver: (UIViewController) -> Void

    func makeUIViewController(context: Context) -> UIViewController {
        let controlador = ControladorApresentacaoConta()
        controlador.aoResolver = aoResolver
        return controlador
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

private final class ControladorApresentacaoConta: UIViewController {
    var aoResolver: ((UIViewController) -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        aoResolver?(parent ?? self)
    }
}
