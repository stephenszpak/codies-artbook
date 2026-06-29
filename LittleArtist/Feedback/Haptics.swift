import UIKit

/// Tiny wrapper over UIKit feedback generators. Used to give a satisfying bump when a
/// step completes and a celebratory pattern when the whole drawing is done.
enum Haptics {
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func celebrate() {
        let g = UIImpactFeedbackGenerator(style: .heavy)
        g.impactOccurred()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { g.impactOccurred() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }
}
