import SwiftUI

/// Friendly empty state used by the gallery and other screens with no content yet.
struct ContentUnavailablePlaceholder: View {
    let symbol: String
    let title: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 72))
                .foregroundStyle(.secondary)
            Text(title)
                .font(.system(size: 24, weight: .bold, design: .rounded))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.paper.ignoresSafeArea())
    }
}
