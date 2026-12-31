import SwiftUI

struct Login: View {
    var continuarSemConta: (() -> Void)? = nil

    var body: some View {
        FormularioConta(cadastro: false, continuarSemConta: continuarSemConta)
    }
}

#Preview("Login") {
    NavigationStack { Login() }.environmentObject(Guia())
}
