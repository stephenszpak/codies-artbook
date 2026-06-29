import SwiftUI

/// Top-level navigation. The child starts on the Home picker and pushes into a
/// lesson, free draw, or the gallery. Kept deliberately flat and large-target for
/// little hands; iPad is the design baseline but everything is adaptive.
struct RootView: View {
    @State private var route: Route?

    var body: some View {
        NavigationStack {
            HomeView(onSelectLesson: { route = .lesson($0) },
                     onFreeDraw: { route = .freeDraw },
                     onGallery: { route = .gallery },
                     onStickers: { route = .stickers })
                .navigationDestination(item: $route) { route in
                    switch route {
                    case .lesson(let lesson):
                        LessonView(lesson: lesson)
                    case .freeDraw:
                        FreeDrawView()
                    case .gallery:
                        GalleryView()
                    case .stickers:
                        StickerBookView()
                    }
                }
        }
        .onAppear(perform: openDebugLessonIfRequested)
    }

    /// Debug affordance: `simctl launch … -openLesson sun` deep-links straight into a
    /// lesson so the canvas can be screenshotted without tapping through the UI.
    private func openDebugLessonIfRequested() {
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        if let i = args.firstIndex(of: "-openLesson"), i + 1 < args.count,
           let lesson = LessonLibrary.shared.lessons.first(where: { $0.id == args[i + 1] }) {
            route = .lesson(lesson)
        }
        if let j = args.firstIndex(of: "-openScreen"), j + 1 < args.count {
            switch args[j + 1] {
            case "gallery": route = .gallery
            case "stickers": route = .stickers
            default: break
            }
        }
        #endif
    }
}

enum Route: Hashable {
    case lesson(Lesson)
    case freeDraw
    case gallery
    case stickers
}

#Preview {
    RootView()
}
