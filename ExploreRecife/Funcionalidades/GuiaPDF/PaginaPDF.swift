import PDFKit
import SwiftUI

struct PaginaPDF: UIViewRepresentable {
    let documento: PDFDocument
    let indice: Int

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.displayMode = .singlePage
        view.backgroundColor = .clear
        view.document = documento
        view.autoScales = true
        return view
    }

    func updateUIView(_ view: PDFView, context: Context) {
        guard let pagina = documento.page(at: indice), view.currentPage !== pagina else { return }
        view.go(to: pagina)
        view.autoScales = true
    }
}
