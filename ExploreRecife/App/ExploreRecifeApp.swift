import SwiftUI
import GoogleSignIn

@main
struct ExploreRecifeApp: App {
    @StateObject private var guia = Guia()
    @State private var exibiuAbertura = false
    @State private var iniciou = false
    @State private var explorando = false
    @AppStorage("aparencia") private var aparencia = "Sistema"
    @Environment(\.scenePhase) private var fase

    var body: some Scene {
        WindowGroup {
            Group {
                if !exibiuAbertura {
                    Abertura { exibiuAbertura = true }
                } else if !iniciou {
                    BoasVindas { iniciou = true }
                } else if !explorando && guia.sessao.usuario == nil {
                    NavigationStack {
                        Login(continuarSemConta: { explorando = true })
                    }
                } else if guia.sessao.precisaConfirmarEmail {
                    NavigationStack { ConfirmarEmail() }
                } else if guia.lugares.isEmpty {
                    ContentUnavailableView(
                        "Não foi possível abrir o guia", systemImage: "book.closed",
                        description: Text("Confira se Lugares.json faz parte do aplicativo."))
                } else {
                    RaizRecife()
                }
            }
            .overlay(alignment: .topLeading) {
                if AmbienteAutenticacaoQA.exibeIndicador {
                    Text("QA LOCAL")
                        .font(.caption2.bold())
                        .padding(6)
                        .foregroundStyle(.black)
                        .background(.yellow, in: Capsule())
                        .padding(.leading, 8)
                        .accessibilityIdentifier("ambiente-qa-local")
                        .allowsHitTesting(false)
                }
            }
            .environmentObject(guia)
            .environment(guia.sessao.perfil)
            .onChange(of: guia.sessao.usuario?.id) { anterior, atual in
                if anterior != nil && atual == nil {
                    explorando = false
                    guia.aba = AbaRecife.explorar.rawValue
                }
            }
            .onChange(of: fase) { _, nova in
                if nova == .active {
                    Task { try? await guia.sessao.atualizarEstadoConta() }
                }
            }
            .task(id: guia.sessao.usuario?.id) {
                try? await guia.sessao.atualizarEstadoConta()
            }
            .onOpenURL { url in
                GIDSignIn.sharedInstance.handle(url)
            }
            .alert("Armazenamento local", isPresented: Binding(
                get: { guia.erroPersistencia != nil || guia.sessao.erroPersistencia != nil || guia.sessao.perfil.erroPersistencia != nil },
                set: { if !$0 { guia.erroPersistencia = nil; guia.sessao.erroPersistencia = nil; guia.sessao.perfil.erroPersistencia = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(guia.erroPersistencia ?? guia.sessao.erroPersistencia ?? guia.sessao.perfil.erroPersistencia ?? "")
            }
            .tint(Color.tinta)
            .preferredColorScheme(aparencia == "Sistema" ? nil : (aparencia == "Claro" ? .light : .dark))
        }
    }
}
