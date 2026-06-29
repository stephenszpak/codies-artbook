import SwiftUI
import SwiftData

@main
struct LittleArtistApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [SavedDrawing.self, RewardState.self])
    }
}
