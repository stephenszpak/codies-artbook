import SwiftUI

struct HomeView: View {
    var onColorPage: () -> Void
    var onFreeDraw:  () -> Void
    var onGallery:   () -> Void

    @State private var showSettings = false

    var body: some View {
        VStack(spacing: 0) {
            header.padding(.horizontal, 28).padding(.top, 20).padding(.bottom, 12)

            ScrollView {
                VStack(spacing: 20) {
                    Text("What do you want to do?")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 28)

                    BigTile(symbol: "paintbrush.fill",
                            title: "Color a Page",
                            subtitle: "Pick a picture and color it in!",
                            tint: Color(hex: "#E0729B")!,
                            action: onColorPage)

                    BigTile(symbol: "pencil.and.scribble",
                            title: "Free Draw",
                            subtitle: "Draw anything you like!",
                            tint: Color(hex: "#7F77DD")!,
                            action: onFreeDraw)
                }
                .padding(.vertical, 12)
            }
        }
        .background(Palette.paper.ignoresSafeArea())
        .sheet(isPresented: $showSettings) {
            ParentGate { SettingsView() }
        }
    }

    private var header: some View {
        HStack {
            Text("Hi there! 🎨")
                .font(.system(size: 22, weight: .semibold, design: .rounded))
            Spacer()
            Button(action: onGallery) {
                Image(systemName: "photo.on.rectangle.angled")
                    .font(.system(size: 24, weight: .semibold))
            }
            .buttonStyle(.plain)
            Button { showSettings = true } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
    }
}

private struct BigTile: View {
    let symbol: String
    let title: String
    let subtitle: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                Image(systemName: symbol)
                    .font(.system(size: 52))
                    .foregroundStyle(tint)
                    .frame(width: 72)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(tint)
                    Text(subtitle)
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundStyle(tint.opacity(0.7))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(tint.opacity(0.5))
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 28)
            .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 20)
    }
}

#Preview {
    HomeView(onColorPage: {}, onFreeDraw: {}, onGallery: {})
}
