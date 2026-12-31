import SwiftUI

struct FundoConta: View {
    var body: some View {
        ZStack(alignment: .top) {
            Color(uiColor: .systemBackground)
            LinearGradient(
                colors: [Color.oceano.opacity(0.65), Color.oceano.opacity(0.20), .clear],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: 250)
        }
        .ignoresSafeArea()
    }
}
