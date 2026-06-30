import SwiftUI

struct RootView: View {
    @State private var route: Route?
    @State private var coloringSheet: GeneratedSheet?

    var body: some View {
        NavigationStack {
            HomeView(
                onColorPage: { route = .colorPicker },
                onFreeDraw:  { route = .freeDraw },
                onGallery:   { route = .gallery }
            )
            .navigationDestination(item: $route) { route in
                switch route {
                case .colorPicker:
                    ColoringSheetPickerView { image, title in
                        coloringSheet = GeneratedSheet(image: image, title: title)
                    }
                case .freeDraw:
                    FreeDrawView()
                case .gallery:
                    GalleryView()
                }
            }
        }
        .sheet(item: $coloringSheet) { sheet in
            ColoringView(outlineImage: sheet.image, title: sheet.title)
        }
    }
}

enum Route: Hashable {
    case colorPicker
    case freeDraw
    case gallery
}

struct GeneratedSheet: Identifiable {
    let id = UUID()
    let image: UIImage
    let title: String
}

#Preview {
    RootView()
}
