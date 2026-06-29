import SwiftUI

/// The drawing stage for a lesson: a faint ghost of the whole picture, a bold dashed
/// guide for the current stroke, an animated demo dot that shows the motion, and the
/// child's own ink on top (captured by `DrawingCanvasView`). Reports trace events upward.
struct TraceCanvasView: View {
    @Bindable var engine: TraceEngine
    @Binding var strokes: [Stroke]
    var brush: Brush
    /// Reports the canvas size up so a finished drawing can be rendered at the right scale.
    @Binding var canvasSize: CGSize
    var onEvent: (TraceEvent) -> Void

    @State private var demoProgress: CGFloat = 0
    @State private var demoOpacity: CGFloat = 0
    @State private var size: CGSize = .zero

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.white

                // Faint ghost of the entire picture for context.
                ForEach(Array(engine.allGuides.enumerated()), id: \.offset) { _, guide in
                    polyline(guide)
                        .stroke(Palette.guide.opacity(0.25),
                                style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                }

                // Bold dashed guide for the current stroke.
                polyline(engine.currentGuide)
                    .stroke(Palette.guide,
                            style: StrokeStyle(lineWidth: 7, lineCap: .round, dash: [4, 12]))

                // Animated demo dot travelling along the current guide.
                if let p = demoPoint {
                    Circle()
                        .fill(brush.color)
                        .frame(width: 22, height: 22)
                        .overlay(Circle().stroke(.white, lineWidth: 3))
                        .position(p)
                        .opacity(demoOpacity)
                        .allowsHitTesting(false)
                }

                // The child's ink + touch capture.
                DrawingCanvasView(strokes: $strokes, brush: brush) { phase, point in
                    engine.ingest(point.location)
                    if phase == .ended {
                        let event = engine.commitStroke()
                        if event != .progress { onEvent(event) }
                    }
                }
            }
            .onAppear { updateSize(geo.size) }
            .onChange(of: geo.size) { _, newValue in updateSize(newValue) }
            .onChange(of: engine.stepIndex) { _, _ in runDemo() }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var demoPoint: CGPoint? {
        let guide = engine.currentGuide
        guard guide.count > 1 else { return nil }
        let idx = min(Int(demoProgress * CGFloat(guide.count - 1)), guide.count - 1)
        return guide[idx]
    }

    private func polyline(_ points: [CGPoint]) -> Path {
        Path { path in
            guard let first = points.first else { return }
            path.move(to: first)
            for p in points.dropFirst() { path.addLine(to: p) }
        }
    }

    private func updateSize(_ newSize: CGSize) {
        guard newSize != size else { return }
        size = newSize
        canvasSize = newSize
        engine.configure(canvasSize: newSize)
        runDemo()
    }

    /// Sweep the demo dot along the current guide once when a step appears, then fade it
    /// out so it shows the motion without cluttering the canvas while the child draws.
    private func runDemo() {
        demoProgress = 0
        demoOpacity = 1
        withAnimation(.easeInOut(duration: 1.3)) { demoProgress = 1 }
        withAnimation(.easeIn(duration: 0.4).delay(1.3)) { demoOpacity = 0 }
    }
}
