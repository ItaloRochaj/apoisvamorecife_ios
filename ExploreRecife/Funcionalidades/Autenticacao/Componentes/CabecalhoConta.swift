import SwiftUI

struct CabecalhoConta: View {
    let cadastro: Bool
    var titulo: String? = nil
    var subtitulo: String? = nil

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image("logoConta")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 0) {
                    Text("ApoisVamo")
                        .font(.title3.weight(.semibold))
                    (Text("Recife") + Text(".").foregroundColor(.sol))
                        .font(.largeTitle.weight(.heavy))
                        .fontWidth(.condensed)
                }
                .foregroundStyle(Color.tinta)
            }
            .padding(.bottom, 44)

            Text(titulo ?? (cadastro ? "Crie sua conta" : "Acesse sua conta"))
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            Text(subtitulo ?? (cadastro ? "Descubra os encantos do Recife\ne comece a explorar." : "Histórias, cultura e sabores\nesperam por você."))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
    }
}
