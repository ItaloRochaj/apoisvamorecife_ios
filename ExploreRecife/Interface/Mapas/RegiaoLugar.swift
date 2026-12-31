import MapKit

func regiao(_ lugar: Lugar, metros: Double) -> MKCoordinateRegion {
    MKCoordinateRegion(center: lugar.coordenada, latitudinalMeters: metros, longitudinalMeters: metros)
}
