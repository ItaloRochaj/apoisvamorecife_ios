import MapKit

struct Lugar: Decodable, Identifiable, Hashable {
    let id, name, category, area, address: String
    let lat, lon: Double
    let photos: [Foto]
    let desc, hours, price, hint, link, zone, tags: String
    let site, reference: URL?
    let page: Int?
    let approximate: Bool?
    let instagram: String?
    let free: Bool
    let route: [Double]?

    var coordenada: CLLocationCoordinate2D {
        .init(latitude: lat, longitude: lon)
    }

    // O parque fica no molhe. O destino em terra é o embarque no Marco Zero.
    var destino: CLLocationCoordinate2D {
        guard let route, route.count == 2 else { return coordenada }
        return .init(latitude: route[0], longitude: route[1])
    }

    var gastronomia: Bool { ["Bares", "Pubs", "Restaurantes"].contains(category) }

    var tipo: String {
        switch category {
        case "Bares": return "Bar"
        case "Pubs": return "Pub"
        case "Restaurantes": return "Restaurante"
        case "Galerias": return "Galeria"
        default: return category
        }
    }

    var buscaMapa: String { [name, address, area, "Recife, PE, Brasil"].joined(separator: ", ") }

    // Um endereço textual evita direcionar o visitante para o centro de um prédio ou praça.
    var mapa: URL {
        var componentes = URLComponents(string: "https://maps.apple.com/")!
        componentes.queryItems = [URLQueryItem(name: "q", value: approximate == true ? buscaMapa : name)]
        if approximate != true {
            componentes.queryItems?.append(URLQueryItem(name: "ll", value: "\(lat),\(lon)"))
        }
        return componentes.url!
    }

    var perfil: URL? {
        guard let instagram else { return nil }
        return URL(string: "https://www.instagram.com/\(instagram)/")
    }

    func corresponde(_ consulta: String) -> Bool {
        let campos = [name, category, area, address, tags, desc, hint].joined(separator: " ")
        return consulta.split(whereSeparator: { $0.isWhitespace }).allSatisfy {
            campos.range(of: String($0), options: [.diacriticInsensitive, .caseInsensitive]) != nil
        }
    }

    static let categorias = [
        "Cultura", "Bares", "Pubs", "Restaurantes", "Galerias", "Ao ar livre", "História", "Hospedagem",
    ]

    func pertence(a filtro: String) -> Bool {
        filtro == "Tudo" || category == filtro
            || (filtro == "Cultura" && page != nil)
            || (filtro == "Bares e pubs" && ["Bares", "Pubs"].contains(category))
    }

    static func icone(_ categoria: String) -> String {
        switch categoria {
        case "Galerias": return "photo.artframe"
        case "Restaurantes": return "fork.knife"
        case "Pubs": return "guitars"
        case "Bares": return "wineglass"
        case "Cultura": return "building.columns"
        case "Ao ar livre": return "sun.max"
        case "História": return "clock"
        case "Hospedagem": return "bed.double"
        default: return "square.grid.2x2"
        }
    }
}
