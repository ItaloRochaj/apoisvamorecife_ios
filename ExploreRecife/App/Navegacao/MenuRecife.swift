import SwiftUI

struct MenuRecife: View {
    @EnvironmentObject private var guia: Guia
    @Environment(\.colorScheme) private var tema
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento
    @State private var largura: CGFloat = 390

    private var escuro: Bool { tema == .dark }
    private var pequeno: Bool { largura < 355 }
    private var fundo: Color {
        escuro ? Color(red: 0.125, green: 0.176, blue: 0.263) : .white
    }
    private var ativo: Color {
        escuro ? Color(red: 0.475, green: 0.72, blue: 1) : .oceano
    }
    private var texto: Color {
        escuro ? Color(white: 0.82) : Color(red: 0.31, green: 0.35, blue: 0.40)
    }
    private var linha: Color {
        escuro ? Color(white: 0.77) : Color(red: 0.447, green: 0.482, blue: 0.525)
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AbaRecife.allCases) { aba in
                let selecionada = guia.aba == aba.rawValue
                Button {
                    guia.aba = aba.rawValue
                } label: {
                    VStack(spacing: pequeno ? 4 : 5) {
                        Image("menu" + aba.titulo)
                            .renderingMode(.template)
                            .resizable().scaledToFit()
                            .frame(width: pequeno ? 23 : 26, height: pequeno ? 23 : 26)
                            .foregroundStyle(selecionada ? ativo : linha)
                            .accessibilityHidden(true)
                        Text(aba.titulo)
                            .font(.system(size: pequeno ? 11 : 12, weight: selecionada ? .semibold : .regular))
                            .lineLimit(1).minimumScaleFactor(0.85)
                            .foregroundStyle(selecionada ? ativo : texto)
                    }
                    .frame(maxWidth: .infinity, minHeight: pequeno ? 66 : 74)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(aba.titulo)
                .accessibilityAddTraits(selecionada ? .isSelected : [])
                .accessibilityIdentifier("aba-" + aba.titulo)
                .accessibilityShowsLargeContentViewer {
                    Label(aba.titulo, image: "menu" + aba.titulo)
                }
            }
        }
        .padding(.horizontal, pequeno ? 6 : 11)
        .background {
            RoundedRectangle(cornerRadius: pequeno ? 29 : 33, style: .continuous)
                .fill(fundo)
                .overlay {
                    RoundedRectangle(cornerRadius: pequeno ? 29 : 33, style: .continuous)
                        .stroke(Color.gray.opacity(0.17), lineWidth: 0.7)
                }
                .shadow(color: .black.opacity(escuro ? 0.22 : 0.10), radius: 12, y: 4)
        }
        .padding(.horizontal, pequeno ? 9 : 15)
        .padding(.top, 5)
        .padding(.bottom, 8)
        .background {
            GeometryReader { geo in
                Color.clear.onAppear { largura = geo.size.width }
                    .onChange(of: geo.size.width) { _, novaLargura in largura = novaLargura }
            }
        }
        .animation(reduzirMovimento ? nil : .easeOut(duration: 0.16), value: guia.aba)
    }
}
