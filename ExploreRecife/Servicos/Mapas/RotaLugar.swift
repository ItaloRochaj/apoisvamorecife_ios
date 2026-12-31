import CoreLocation
import Foundation

enum ServicoMapa: String, CaseIterable {
    case apple = "Mapas da Apple"
    case google = "Google Maps"
}

enum FormatoRotaApple {
    case legado
    case unificado

    static var atual: FormatoRotaApple {
        if #available(iOS 18.4, *) { return .unificado }
        return .legado
    }
}

struct RotaLugar {
    let lugar: Lugar

    var enderecoDestino: String {
        lugar.route == nil
            ? lugar.buscaMapa
            : "Embarque no Marco Zero, Praça Rio Branco, Recife, PE, Brasil"
    }

    func url(para servico: ServicoMapa, formatoApple: FormatoRotaApple = .atual) -> URL? {
        guard let destino = destinoConsulta else { return nil }
        var componentes = URLComponents()
        componentes.scheme = "https"
        switch servico {
        case .apple:
            componentes.host = "maps.apple.com"
            switch formatoApple {
            case .unificado:
                componentes.path = "/directions"
                componentes.queryItems = [URLQueryItem(name: "destination", value: destino)]
            case .legado:
                // O formato anterior continua necessário para o iOS 17.
                componentes.path = "/"
                componentes.queryItems = [URLQueryItem(name: "daddr", value: destino)]
            }
        case .google:
            // A URL universal também funciona no navegador sem o app Google Maps.
            componentes.host = "www.google.com"
            componentes.path = "/maps/dir/"
            componentes.queryItems = [
                URLQueryItem(name: "api", value: "1"),
                URLQueryItem(name: "destination", value: destino)
            ]
        }
        // Um "+" literal no nome/endereço não pode ser interpretado como espaço.
        componentes.percentEncodedQuery = componentes.percentEncodedQuery?
            .replacingOccurrences(of: "+", with: "%2B")
        guard let url = componentes.url, url.absoluteString.utf8.count <= 2048 else { return nil }
        return url
    }

    private var destinoConsulta: String? {
        if let embarque = lugar.route {
            // Uma rota especial inválida não deve terminar no destino turístico errado.
            guard embarque.count == 2 else { return nil }
            return coordenadas(latitude: embarque[0], longitude: embarque[1])
        }
        if lugar.approximate != true,
           let ponto = coordenadas(latitude: lugar.lat, longitude: lugar.lon) {
            return ponto
        }
        guard !lugar.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !lugar.address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        return lugar.buscaMapa
    }

    private func coordenadas(latitude: Double, longitude: Double) -> String? {
        guard latitude.isFinite, longitude.isFinite,
              CLLocationCoordinate2DIsValid(.init(latitude: latitude, longitude: longitude)) else {
            return nil
        }
        return "\(latitude),\(longitude)"
    }
}
