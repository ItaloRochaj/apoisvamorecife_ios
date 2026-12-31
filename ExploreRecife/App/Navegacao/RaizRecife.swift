import SwiftUI

struct RaizRecife: View {
    @EnvironmentObject private var guia: Guia

    var body: some View {
        TabView(selection: $guia.aba) {
            aba(.explorar) { Explorar() }
            aba(.mapa) { MapaGuia() }
            aba(.eventos) { Eventos() }
            aba(.favoritos) { Salvos() }
            aba(.perfil) { Ajustes() }
        }
        .id(guia.sessao.usuario?.id ?? "visitante")
    }

    // Ao entrar em uma ficha, o botão de rota ganha o espaço reservado ao menu.
    private func aba<Conteudo: View>(_ item: AbaRecife, @ViewBuilder conteudo: () -> Conteudo) -> some View {
        let raiz = conteudo()
        return NavigationStack {
            raiz.safeAreaInset(edge: .bottom, spacing: 0) { MenuRecife() }
        }
        .toolbar(.hidden, for: .tabBar)
        .tag(item.rawValue)
    }
}
