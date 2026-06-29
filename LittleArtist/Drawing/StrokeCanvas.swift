import SwiftUI

/// Static renderer for a set of strokes, used for gallery thumbnails and for exporting a
/// finished drawing to PNG. Strokes are stored in the lesson canvas's coordinate space
/// (`sourceSize`); this scales them to whatever size it's drawn at, so one snapshot looks
/// right both full-size and as a small thumbnail.
struct StrokeCanvas: View {
    let strokes: [Stroke]
    let sourceSize: CGSize
    var background: Color = .white

    var body: some View {
        Canvas { context, size in
            let sx = sourceSize.width > 0 ? size.width / sourceSize.width : 1
            let sy = sourceSize.height > 0 ? size.height / sourceSize.height : 1
            let scale = min(sx, sy)
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(background))
            for stroke in strokes where stroke.points.count > 1 {
                var path = Path()
                path.move(to: scaled(stroke.points[0].location, scale))
                for p in stroke.points.dropFirst() {
                    path.addLine(to: scaled(p.location, scale))
                }
                context.stroke(
                    path,
                    with: .color(stroke.color),
                    style: StrokeStyle(lineWidth: stroke.width * scale, lineCap: .round, lineJoin: .round)
                )
            }
        }
    }

    private func scaled(_ p: CGPoint, _ s: CGFloat) -> CGPoint {
        CGPoint(x: p.x * s, y: p.y * s)
    }

    /// Rasterize the strokes to a PNG at the source canvas size.
    @MainActor
    func pngData() -> Data? {
        let renderer = ImageRenderer(content: self.frame(width: sourceSize.width, height: sourceSize.height))
        renderer.scale = 2
        return renderer.uiImage?.pngData()
    }
}
