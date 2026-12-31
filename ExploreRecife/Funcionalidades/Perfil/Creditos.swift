import SwiftUI

struct Creditos: View {
    @EnvironmentObject private var guia: Guia
    var body: some View {
        List {
            Text(
                "Informações consultadas em dezembro de 2026. Textos e arte do Guia dos Museus e Galerias do Recife, da Prefeitura do Recife. As capas com símbolos são ilustrações temáticas. As notas são pessoais."
            )
            Link(
                "Dados Abertos do Recife",
                destination: URL(
                    string: "https://dados.recife.pe.gov.br/dataset/roteiros-culturais-turismo-e-lazer")!)
            Link(
                "Coordenadas · © OpenStreetMap",
                destination: URL(string: "https://www.openstreetmap.org/copyright")!)
            ForEach(guia.lugares) { lugar in
                Section(lugar.name) {
                    if let pagina = lugar.page { AbrirGuia(pagina: pagina) }
                    if let site = lugar.site { Link(lugar.link, destination: site) }
                    if let referencia = lugar.reference { Link("Tripadvisor", destination: referencia) }
                    if let perfil = lugar.perfil { Link("Perfil da casa", destination: perfil) }
                    ForEach(lugar.photos, id: \.key) { foto in
                        VStack(alignment: .leading, spacing: 5) {
                            if let fonte = foto.source {
                                Link(foto.author, destination: fonte).buttonStyle(.borderless)
                            } else {
                                Text(foto.author)
                            }
                            if let licenca = foto.licencaParaExibicao {
                                if let url = foto.url {
                                    Link(licenca, destination: url).font(.footnote).buttonStyle(.borderless)
                                } else {
                                    Text(licenca).font(.footnote).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
        }.navigationTitle("Fontes e créditos")
    }
}
