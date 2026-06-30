import SwiftUI
import SwiftData

/// Colors a pre-generated outline image. The child paints over a fixed line-art background
/// with crayon colors; saving composites both layers into the gallery.
struct ColoringView: View {
    let outlineImage: UIImage
    let title: String

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var strokes: [Stroke] = []
    @State private var color: Color = Palette.crayons[0]
    @State private var canvasSize: CGSize = .zero
    @State private var justSaved = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                canvas.padding(16)
                CrayonTray(color: $color,
                           onUndo: { if !strokes.isEmpty { strokes.removeLast() } },
                           onClear: { strokes.removeAll() })
            }
            .background(Palette.paper.ignoresSafeArea())
            .disableSwipeBack()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { save() } label: {
                        Label(justSaved ? "Saved!" : "Save",
                              systemImage: justSaved ? "checkmark" : "square.and.arrow.down")
                    }
                    .disabled(strokes.isEmpty || justSaved)
                }
            }
        }
    }

    @ViewBuilder
    private var canvas: some View {
        Image(uiImage: outlineImage)
            .resizable()
            .scaledToFit()
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                GeometryReader { geo in
                    Color.clear
                        .onAppear { canvasSize = geo.size }
                        .onChange(of: geo.size) { _, s in canvasSize = s }
                }
                DrawingCanvasView(strokes: $strokes,
                                  brush: Brush(color: color, width: 18))
            }
    }

    private func save() {
        guard canvasSize != .zero else { return }
        let exportSize = CGSize(width: 800, height: 1000)
        let renderer = UIGraphicsImageRenderer(size: exportSize)
        let png = renderer.pngData { _ in
            outlineImage.draw(in: CGRect(origin: .zero, size: exportSize))
            renderStrokes(into: exportSize)
        }
        let outlinePng = outlineImage.pngData()
        modelContext.insert(SavedDrawing(lessonID: "coloring",
                                         lessonTitle: title,
                                         stars: 0,
                                         imageData: png,
                                         outlineData: outlinePng))
        try? modelContext.save()
        Haptics.success()
        withAnimation { justSaved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { dismiss() }
    }

    private func renderStrokes(into size: CGSize) {
        guard canvasSize.width > 0, canvasSize.height > 0 else { return }
        let scale = min(size.width / canvasSize.width, size.height / canvasSize.height)
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        for stroke in strokes {
            guard stroke.points.count > 1 else { continue }
            UIColor(stroke.color).setStroke()
            for i in 1..<stroke.points.count {
                let a = stroke.points[i - 1]
                let b = stroke.points[i]
                let f = max(a.force, b.force)
                let w = f > 0 ? stroke.width * (0.6 + f * 0.8) : stroke.width
                ctx.setLineWidth(w * scale)
                ctx.beginPath()
                ctx.move(to: CGPoint(x: a.location.x * scale, y: a.location.y * scale))
                ctx.addLine(to: CGPoint(x: b.location.x * scale, y: b.location.y * scale))
                ctx.strokePath()
            }
        }
    }
}

#Preview {
    ColoringView(outlineImage: UIImage(systemName: "cat")!, title: "Preview")
}
