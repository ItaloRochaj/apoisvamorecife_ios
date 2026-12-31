import SwiftUI

struct ConfirmarEmail: View {
    @EnvironmentObject private var guia: Guia
    @State private var erro: String?
    @State private var mensagem: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                CabecalhoConta(cadastro: false, titulo: "Confirme seu e-mail",
                               subtitulo: "Falta pouco para explorar o Recife.")
                Image(systemName: "envelope.badge.shield.half.filled")
                    .font(.largeTitle)
                    .foregroundStyle(Color.oceano)
                    .accessibilityHidden(true)
                Text(guia.sessao.usuario?.email ?? "")
                    .font(.headline).textSelection(.enabled)
                    .multilineTextAlignment(.center)
                Text("Abra o link recebido por e-mail e volte ao app para confirmar. Se ainda não recebeu, toque em Reenviar e-mail e confira também a caixa de spam.")
                    .font(.subheadline).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                if let aviso = guia.sessao.avisoConfirmacao {
                    Text(aviso).font(.subheadline).foregroundStyle(.orange)
                }
                if let mensagem {
                    Text(mensagem).font(.subheadline).multilineTextAlignment(.center)
                        .accessibilityIdentifier("confirmacao-email-mensagem")
                }
                Button(action: conferir) {
                    HStack {
                        if guia.sessao.autenticando { ProgressView().tint(.white) }
                        Text("Já confirmei meu e-mail")
                    }
                }
                .buttonStyle(BotaoPrincipalConta())
                .disabled(guia.sessao.autenticando)
                .accessibilityIdentifier("conferir-email")

                TimelineView(.periodic(from: .now, by: 1)) { contexto in
                    let segundos = max(0, Int(ceil((guia.sessao.proximoEnvioConfirmacao ?? .distantPast).timeIntervalSince(contexto.date))))
                    Button(segundos > 0 ? "Reenviar em \(segundos)s" : "Reenviar e-mail") {
                        executar {
                            try await guia.sessao.reenviarConfirmacao()
                            mensagem = "Enviamos outro link. Confira sua caixa de entrada e o spam."
                        }
                    }
                    .disabled(guia.sessao.autenticando || segundos > 0)
                    .frame(minHeight: 44)
                    .accessibilityIdentifier("reenviar-confirmacao")
                }
                Button("Usar outra conta") {
                    do { try guia.sessao.encerrar() }
                    catch { erro = SessaoConta.mensagem(para: error) }
                }
                .disabled(guia.sessao.autenticando)
                .frame(minHeight: 44)
                if let id = guia.sessao.usuario?.id {
                    NavigationLink("Excluir minha conta", destination: ExcluirConta(usuarioID: id))
                        .font(.footnote).foregroundStyle(.red).frame(minHeight: 44)
                        .disabled(guia.sessao.autenticando)
                }
            }
            .frame(maxWidth: 440)
            .padding(30)
            .frame(maxWidth: .infinity)
        }
        .background { FundoConta() }
        .navigationTitle("Verificar e-mail")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .alert("Confirmação de e-mail", isPresented: Binding(
            get: { erro != nil }, set: { if !$0 { erro = nil } }
        )) { Button("OK", role: .cancel) {} } message: {
            Text(erro ?? "Tente novamente.")
        }
    }

    private func conferir() {
        executar {
            try await guia.sessao.atualizarEstadoConta()
            if guia.sessao.precisaConfirmarEmail {
                mensagem = "O e-mail ainda não está confirmado. Abra o link recebido e tente novamente."
            }
        }
    }

    private func executar(_ acao: @escaping @MainActor () async throws -> Void) {
        guard !guia.sessao.autenticando else { return }
        erro = nil
        mensagem = nil
        Task { @MainActor in
            do { try await acao() }
            catch { erro = SessaoConta.mensagem(para: error) }
        }
    }
}

#Preview("Confirmação de e-mail") {
    NavigationStack { ConfirmarEmail() }
        .environmentObject(Guia())
}
