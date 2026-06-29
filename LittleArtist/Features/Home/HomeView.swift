import SwiftUI

/// The lesson picker — the child's home base. Big, colorful, tappable cards in an
/// adaptive grid (roomy on iPad, still comfortable on iPhone). No tiny text; the
/// header greets the child and shows their star total.
struct HomeView: View {
    var onSelectLesson: (Lesson) -> Void
    var onFreeDraw: () -> Void
    var onGallery: () -> Void
    var onStickers: () -> Void

    private let lessons = LessonLibrary.shared.lessons

    @State private var showSettings = false

    private let columns = [GridItem(.adaptive(minimum: 150, maximum: 220), spacing: 18)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header

                Text("What should we draw?")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .padding(.horizontal, 4)

                LazyVGrid(columns: columns, spacing: 18) {
                    ForEach(lessons) { lesson in
                        Button { onSelectLesson(lesson) } label: {
                            LessonCard(lesson: lesson)
                        }
                        .buttonStyle(.plain)
                    }
                    Button(action: onFreeDraw) {
                        TileCard(symbol: "pencil.and.scribble",
                                 title: "Free draw",
                                 tint: Color(hex: "#7F77DD")!)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(24)
        }
        .background(Palette.paper.ignoresSafeArea())
        .sheet(isPresented: $showSettings) {
            ParentGate { SettingsView() }
        }
        .onAppear {
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-openSettings") { showSettings = true }
            #endif
        }
    }

    private var header: some View {
        HStack {
            Text("Hi there!")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)
            Spacer()
            Button { showSettings = true } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            Button(action: onGallery) {
                Image(systemName: "photo.on.rectangle.angled")
                    .font(.system(size: 24, weight: .semibold))
            }
            .buttonStyle(.plain)
            Button(action: onStickers) {
                Image(systemName: "star.circle.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(Color(hex: "#EF9F27")!)
            }
            .buttonStyle(.plain)
        }
    }
}

/// A lesson tile: the lesson symbol on its tint, title beneath.
private struct LessonCard: View {
    let lesson: Lesson
    var body: some View {
        TileCard(symbol: lesson.symbol, title: lesson.title, tint: lesson.tintColor)
    }
}

/// Shared visual for lesson cards and the Free Draw card.
private struct TileCard: View {
    let symbol: String
    let title: String
    let tint: Color

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 52))
                .foregroundStyle(tint)
                .frame(height: 64)
            Text(title)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(tint.opacity(0.85))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 26)
        .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

#Preview {
    HomeView(onSelectLesson: { _ in }, onFreeDraw: {}, onGallery: {}, onStickers: {})
}
