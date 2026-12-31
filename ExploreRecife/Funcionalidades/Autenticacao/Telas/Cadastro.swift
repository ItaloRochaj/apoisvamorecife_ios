import SwiftUI

struct Cadastro: View {
    var body: some View {
        FormularioConta(cadastro: true)
    }
}

#Preview("Cadastro") {
    NavigationStack { Cadastro() }.environmentObject(Guia())
}
