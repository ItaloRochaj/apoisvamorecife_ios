import SwiftUI

struct SincronizacaoPerfil: View {
    @EnvironmentObject private var guia: Guia
    @State private var confirmar = false
    @State private var erro: String?

    private var sincronizacao: SincronizadorConta { guia.sessao.sincronizacao }

    var body: some View {
        Form {
            Section {
                Label("Seu guia em outros aparelhos", systemImage: "icloud")
                    .font(.headline)
                Text("Sincronize perfil, foto, favoritos, avaliações, roteiros, visitas e interesses na mesma conta.")
                Text("Seus dados são privados. As avaliações não serão publicadas para outras pessoas.")
                    .foregroundStyle(.secondary)
            }
            if sincronizacao.disponivel {
                Section {
                    Toggle("Sincronizar meus dados", isOn: Binding(
                        get: { sincronizacao.habilitada },
                        set: { novo in
                            if novo { confirmar = true }
                            else { configurar(false) }
                        }
                    ))
                    .disabled(guia.sessao.precisaConfirmarEmail || guia.sessao.usuario == nil)
                    Text(sincronizacao.mensagem).font(.subheadline).foregroundStyle(.secondary)
                    if let ultima = sincronizacao.ultimaSincronizacao {
                        LabeledContent("Última sincronização") {
                            Text(ultima, format: .dateTime.day().month().hour().minute())
                        }
                    }
                    if sincronizacao.habilitada {
                        Button {
                            sincronizacao.solicitar(imediatamente: true)
                        } label: {
                            HStack {
                                if sincronizacao.emAndamento { ProgressView() }
                                Text("Sincronizar agora")
                            }
                        }
                        .disabled(sincronizacao.emAndamento)
                    }
                }
            } else {
                Section {
                    Text("A sincronização ainda não está disponível nesta versão. Seus dados continuam salvos neste aparelho.")
                }
            }
            Section("Como funciona") {
                Text("O app salva primeiro neste aparelho. Quando a sincronização está ativa, envia as alterações ao voltar ao app ou após uma edição. As alterações pendentes também são reenviadas quando a conexão volta.")
                Text("Alterações em itens diferentes são combinadas. Se o mesmo campo ou roteiro for alterado em dois aparelhos, prevalece a última alteração sincronizada para aquele item.")
                Text("Ao ativar em um aparelho que já tem dados, os itens locais ausentes são adicionados. Se o mesmo item já existir na nuvem, a versão da nuvem é mantida nesse primeiro acesso.")
                Text("Pausar não apaga a cópia na nuvem. Para excluir sua conta e os dados associados, use Excluir minha conta nas configurações.")
            }
            Section {
                NavigationLink("Política de privacidade") {
                    PaginaInstitucional(tipo: .privacidade)
                }
            }
        }
        .navigationTitle("Sincronização")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Ativar a sincronização desta conta?", isPresented: $confirmar, titleVisibility: .visible) {
            Button("Ativar sincronização") { configurar(true) }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Uma cópia dos seus dados pessoais será armazenada de forma privada no Firebase para acesso em outros aparelhos. Consulte a política de privacidade para saber sobre o tratamento de dados.")
        }
        .alert("Sincronização", isPresented: Binding(
            get: { erro != nil }, set: { if !$0 { erro = nil } }
        )) { Button("OK", role: .cancel) {} } message: {
            Text(erro ?? "Tente novamente.")
        }
    }

    private func configurar(_ habilitada: Bool) {
        do { try sincronizacao.configurar(habilitada: habilitada) }
        catch { erro = error.localizedDescription }
    }
}
