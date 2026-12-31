import SwiftUI

struct Eventos: View {
    @EnvironmentObject private var guia: Guia
    private let canais = [
        Canal(id: "cinema", titulo: "Sessões e mostras", link: "https://linktr.ee/cinemasaoluiz"),
        Canal(id: "frevo", titulo: "Dança e música", link: "https://pacodofrevo.org.br/"),
        Canal(id: "cais", titulo: "Exposições", link: "https://caisdosertao.pe.gov.br/")
    ]

    private struct Canal: Identifiable {
        let id, titulo, link: String
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 13) {
                if let agenda = URL(string: "https://conecta.recife.pe.gov.br/eventos") {
                    Link(destination: agenda) {
                        ZStack(alignment: .bottomLeading) {
                            FotoCapa(nome: "marco2")
                            LinearGradient(colors: [.clear, .black.opacity(0.78)],
                                           startPoint: .top, endPoint: .bottom)
                            HStack(alignment: .bottom) {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text("Conecta Recife").font(.footnote)
                                    Text("Agenda da cidade").font(.title2.bold())
                                }
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .padding(11).background(.white.opacity(0.25), in: Circle())
                            }.foregroundStyle(.white).padding(20)
                        }.frame(minHeight: 190).clipShape(RoundedRectangle(cornerRadius: 22))
                    }
                }
                Text("Programação cultural").font(.title2.bold()).padding(.top, 10)
                    .accessibilityAddTraits(.isHeader)
                ForEach(canais) { canal in
                    if let lugar = guia.lugares.first(where: { $0.id == canal.id }),
                       let link = URL(string: canal.link) {
                        HStack(spacing: 14) {
                            CarrosselLugar(lugar: lugar, compacto: true)
                                .frame(width: 81, height: 82)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            Link(destination: link) {
                                HStack {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(lugar.name).font(.headline).foregroundStyle(.primary)
                                    Text(canal.titulo).font(.subheadline).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "arrow.up.right").foregroundStyle(.blue)
                                }.contentShape(Rectangle())
                            }.buttonStyle(.plain)
                        }
                        Divider()
                    }
                }
                Text("Consulte datas e horários nos canais oficiais.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
        }
        .navigationTitle("Eventos")
    }
}
