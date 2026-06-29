import SwiftUI
import UIKit

/// Phase of a touch, reported up to the trace engine so it can score coverage live.
enum DrawPhase { case began, moved, ended }

/// A finger/stylus drawing surface. Renders committed strokes plus the in-progress
/// stroke in UIKit for low latency, and reports each sample point upward. Finger and
/// stylus are treated identically for position; Apple Pencil pressure is used only as a
/// bonus (line-width scaling) and palm rejection kicks in when a real pencil is active.
struct DrawingCanvasView: UIViewRepresentable {
    @Binding var strokes: [Stroke]
    var brush: Brush
    /// Called for every sample as the child draws (for guide coverage scoring).
    var onPoint: ((DrawPhase, StrokePoint) -> Void)? = nil

    func makeUIView(context: Context) -> DrawingUIView {
        let view = DrawingUIView()
        view.backgroundColor = .clear
        view.isMultipleTouchEnabled = false
        view.coordinator = context.coordinator
        return view
    }

    func updateUIView(_ view: DrawingUIView, context: Context) {
        context.coordinator.parent = self
        view.brush = brush
        view.committed = strokes
        view.setNeedsDisplay()
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator {
        var parent: DrawingCanvasView
        init(_ parent: DrawingCanvasView) { self.parent = parent }

        func report(_ phase: DrawPhase, _ point: StrokePoint) {
            parent.onPoint?(phase, point)
        }

        func commit(_ stroke: Stroke) {
            parent.strokes.append(stroke)
        }
    }
}

/// The UIKit canvas. Owns the live stroke for smooth drawing; hands finished strokes to
/// the coordinator, which appends them to the SwiftUI-owned `strokes` array.
final class DrawingUIView: UIView {
    weak var coordinator: DrawingCanvasView.Coordinator?
    var brush = Brush()
    var committed: [Stroke] = []

    private var live: Stroke?
    private var activePencilTouch: UITouch?

    // MARK: - Touch handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = preferredTouch(from: touches) else { return }
        if touch.type == .pencil { activePencilTouch = touch }
        let p = sample(touch)
        live = Stroke(points: [p], colorHex: brush.colorHex, width: brush.width)
        coordinator?.report(.began, p)
        setNeedsDisplay()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = preferredTouch(from: touches) else { return }
        // Use coalesced touches so fast strokes stay smooth.
        let coalesced = event?.coalescedTouches(for: touch) ?? [touch]
        for t in coalesced {
            let p = sample(t)
            live?.points.append(p)
            coordinator?.report(.moved, p)
        }
        setNeedsDisplay()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        endStroke(with: touches)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        endStroke(with: touches)
    }

    private func endStroke(with touches: Set<UITouch>) {
        guard let touch = preferredTouch(from: touches) else { return }
        let p = sample(touch)
        live?.points.append(p)
        coordinator?.report(.ended, p)
        if let stroke = live, stroke.points.count > 1 {
            coordinator?.commit(stroke)
        }
        live = nil
        if touch.type == .pencil { activePencilTouch = nil }
        setNeedsDisplay()
    }

    /// Palm rejection: once a pencil is drawing, ignore finger touches. Otherwise the
    /// first available touch wins (finger or offbrand stylus, treated the same).
    private func preferredTouch(from touches: Set<UITouch>) -> UITouch? {
        if let pencil = activePencilTouch, touches.contains(pencil) { return pencil }
        if activePencilTouch != nil { return nil }
        if let pencil = touches.first(where: { $0.type == .pencil }) { return pencil }
        return touches.first
    }

    private func sample(_ touch: UITouch) -> StrokePoint {
        let usesForce = touch.type == .pencil && touch.maximumPossibleForce > 0
        let force = usesForce ? touch.force / touch.maximumPossibleForce : 0
        return StrokePoint(location: touch.location(in: self), force: force)
    }

    // MARK: - Rendering

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        for stroke in committed { paint(stroke, in: ctx) }
        if let live { paint(live, in: ctx) }
    }

    private func paint(_ stroke: Stroke, in ctx: CGContext) {
        guard stroke.points.count > 1 else { return }
        UIColor(stroke.color).setStroke()
        // Pressure-varying width when available; otherwise a steady kid-friendly line.
        for i in 1..<stroke.points.count {
            let a = stroke.points[i - 1]
            let b = stroke.points[i]
            let f = max(a.force, b.force)
            let w = f > 0 ? stroke.width * (0.6 + f * 0.8) : stroke.width
            ctx.setLineWidth(w)
            ctx.beginPath()
            ctx.move(to: a.location)
            ctx.addLine(to: b.location)
            ctx.strokePath()
        }
    }
}
