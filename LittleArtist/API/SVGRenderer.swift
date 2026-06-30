import UIKit
import WebKit

/// Renders an SVG string to a UIImage by loading it into an offscreen WKWebView and
/// snapshotting it. Must be called on the main actor.
@MainActor
final class SVGRenderer: NSObject, WKNavigationDelegate {

    private let webView: WKWebView
    private var continuation: CheckedContinuation<UIImage, Error>?

    override init() {
        webView = WKWebView(frame: CGRect(x: 0, y: 0, width: 800, height: 1000))
        webView.isOpaque = false
        webView.backgroundColor = .white
        super.init()
        webView.navigationDelegate = self
        // Must be in a window to render
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?
            .addSubview(webView)
        webView.isHidden = true
    }

    deinit {
        let wv = webView
        Task { @MainActor in wv.removeFromSuperview() }
    }

    func render(svg: String) async throws -> UIImage {
        try await withCheckedThrowingContinuation { cont in
            continuation = cont
            let html = """
            <!DOCTYPE html>
            <html>
            <head>
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
              * { margin: 0; padding: 0; }
              body { background: white; }
              svg { display: block; width: 800px; height: 1000px; }
            </style>
            </head>
            <body>\(svg)</body>
            </html>
            """
            webView.loadHTMLString(html, baseURL: nil)
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        let config = WKSnapshotConfiguration()
        config.rect = CGRect(x: 0, y: 0, width: 800, height: 1000)
        config.snapshotWidth = 800
        webView.takeSnapshot(with: config) { [weak self] image, error in
            if let image {
                self?.continuation?.resume(returning: image)
            } else {
                self?.continuation?.resume(throwing: error ?? URLError(.unknown))
            }
            self?.continuation = nil
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        continuation?.resume(throwing: error)
        continuation = nil
    }
}
