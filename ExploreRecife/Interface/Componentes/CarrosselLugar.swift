import SwiftUI

struct CarrosselLugar: View {
    @EnvironmentObject private var guia: Guia
    let lugar: Lugar
    var compacto = false
    var detalhe = false
    var destaque = false
    @State private var selecionada = 0

    var body: some View {
        ZStack(alignment: .topLeading) {
            if lugar.photos.count == 1 {
                pagina(0)
            } else if !lugar.photos.isEmpty {
                TabView(selection: $selecionada) {
                    ForEach(lugar.photos.indices, id: \.self) { indice in
                        pagina(indice).tag(indice)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .onAppear { selecionada = guia.indices[lugar.id] ?? 0 }
                .onChange(of: selecionada) { _, novo in guia.indices[lugar.id] = novo }
            }

            LinearGradient(
                colors: [.clear, .black.opacity(destaque ? 0.76 : 0.32)],
                startPoint: .init(x: 0.5, y: destaque ? 0.28 : 0.70), endPoint: .bottom
            )
            .allowsHitTesting(false)

            if destaque {
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Label(lugar.area, systemImage: "mappin.and.ellipse").font(.subheadline.bold())
                        Text(lugar.name).font(.title.bold()).fontWidth(.condensed)
                    }
                    Spacer()
                    Image(systemName: "arrow.right").font(.headline)
                        .padding(11).background(Color.oceano, in: Circle())
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 18).padding(.bottom, 24)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .allowsHitTesting(false)
            }

            if lugar.photos.count > 1 {
                HStack(spacing: compacto ? 4 : 6) {
                    ForEach(lugar.photos.indices, id: \.self) { indice in
                        Capsule().fill(.white.opacity(indice == selecionada ? 1 : 0.65))
                            .frame(width: indice == selecionada ? 12 : 5, height: compacto ? 4 : 6)
                    }
                }
                .shadow(color: .black.opacity(0.45), radius: 2)
                .padding(.bottom, detalhe ? 28 : (compacto ? 6 : 10))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .accessibilityHidden(true).allowsHitTesting(false)

            }
            NotaLugar(lugar: lugar, compacta: compacto)
                .padding(.leading, detalhe ? 18 : (compacto ? 6 : 10))
                .padding(.top, detalhe ? 112 : (compacto ? 6 : 10))
        }
        .id(lugar.id)
    }

    @ViewBuilder private func pagina(_ indice: Int) -> some View {
        if detalhe {
            foto(indice)
        } else {
            NavigationLink {
                Detalhes(lugar: lugar)
            } label: {
                foto(indice)
            }.buttonStyle(.plain)
        }
    }

    private func foto(_ indice: Int) -> some View {
        let item = lugar.photos[indice]
        return Group {
            if let simbolo = item.symbol {
                Estampa(foto: item, simbolo: simbolo, cor: Color.pigmento(lugar.category))
            } else {
                FotoCapa(nome: item.key)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(lugar.name), imagem \(indice + 1) de \(lugar.photos.count)")
    }
}
