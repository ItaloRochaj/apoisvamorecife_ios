import SwiftUI

struct EditorAvaliacao: View {
    @EnvironmentObject private var guia: Guia
    @Environment(\.dismiss) private var fechar
    let lugar: Lugar
    private let existente: Bool
    @State private var nota: Int?
    @State private var texto: String
    @State private var confirmar = false
    @State private var usuarioID: String?

    init(lugar: Lugar, atual: Avaliacao?) {
        self.lugar = lugar
        existente = atual != nil
        _nota = State(initialValue: atual?.estrelas)
        _texto = State(initialValue: atual?.comentario ?? "")
    }

    private var comentario: String { texto.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var vazio: Bool { nota == nil && comentario.isEmpty }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    Text(lugar.name).font(.title3.bold())
                    HStack(spacing: 0) {
                        ForEach(1...5, id: \.self) { numero in
                            Button {
                                nota = nota == numero ? nil : numero
                            } label: {
                                Image(systemName: numero <= (nota ?? 0) ? "star.fill" : "star")
                                    .font(.system(size: 26, weight: .medium))
                                    .foregroundStyle(numero <= (nota ?? 0) ? Color(red: 1, green: 0.72, blue: 0) : Color.secondary)
                                    .frame(minWidth: 44, minHeight: 46).contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(numero == 1 ? "1 estrela" : "\(numero) estrelas")
                            .accessibilityAddTraits(nota == numero ? .isSelected : [])
                        }
                        Spacer(minLength: 4)
                        Text(nota.map { "\($0) / 5" } ?? "1–5").font(.subheadline.bold()).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    HStack {
                        Text("Comentário").font(.headline)
                        Spacer()
                        Text("\(texto.count) / \(Avaliacao.limite)")
                            .font(.footnote.monospacedDigit())
                            .foregroundStyle(texto.count == Avaliacao.limite ? Color.blue : Color.secondary)
                    }
                    TextField("O que você achou deste lugar?", text: $texto, axis: .vertical)
                        .lineLimit(4...7).padding(14)
                        .background(Color.apoio, in: RoundedRectangle(cornerRadius: 15))
                        .onChange(of: texto) { _, novo in
                            if novo.count > Avaliacao.limite { texto = String(novo.prefix(Avaliacao.limite)) }
                        }
                    Label("Sua avaliação fica só neste dispositivo.", systemImage: "lock")
                        .font(.footnote).foregroundStyle(.secondary)
                    Button(existente ? "Salvar alterações" : "Salvar avaliação") {
                        if guia.salvarAvaliacao(
                            Avaliacao(estrelas: nota, comentario: String(comentario.prefix(Avaliacao.limite))),
                            lugarID: lugar.id, usuarioID: usuarioID
                        ) { fechar() }
                    }
                    .buttonStyle(BotaoAzul()).disabled(vazio).opacity(vazio ? 0.5 : 1)
                    if existente {
                        Button("Excluir avaliação", role: .destructive) { confirmar = true }
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                }.padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(existente ? "Minha avaliação" : "Avaliar lugar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { fechar() } }
            }
            .confirmationDialog("Excluir a avaliação de \(lugar.name)?", isPresented: $confirmar, titleVisibility: .visible) {
                Button("Excluir avaliação", role: .destructive) {
                    if guia.salvarAvaliacao(nil, lugarID: lugar.id, usuarioID: usuarioID) {
                        fechar()
                    }
                }
                Button("Cancelar", role: .cancel) {}
            }
        }
        .onAppear { usuarioID = guia.sessao.usuario?.id }
        .onChange(of: guia.sessao.usuario?.id) { _, _ in fechar() }
        .presentationDetents([.height(540), .large])
        .presentationDragIndicator(.visible)
    }
}
