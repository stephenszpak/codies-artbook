import SwiftUI

extension View {
    /// Disables the navigation controller's interactive swipe-back gesture for this screen.
    /// The system back button still works; only the edge-swipe is suppressed.
    func disableSwipeBack() -> some View {
        self.background(_SwipeBackDisabler())
    }
}

private struct _SwipeBackDisabler: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController { UIViewController() }

    func updateUIViewController(_ vc: UIViewController, context: Context) {
        DispatchQueue.main.async {
            vc.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        }
    }
}
