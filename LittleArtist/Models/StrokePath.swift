import CoreGraphics
import Foundation

/// Geometry helpers that turn a normalized `StrokeGuide` into concrete on-screen points
/// and answer the questions the trace engine needs ("how far is this touch from the
/// guide?", "split the guide into N segments"). Pure functions — unit-tested without UI.
enum StrokePath {

    /// Scale normalized 0...1 points into a canvas rectangle, with optional padding inset
    /// so strokes never hug the very edge.
    static func scaled(_ guide: StrokeGuide, in size: CGSize, inset: CGFloat = 24) -> [CGPoint] {
        let w = max(size.width - inset * 2, 1)
        let h = max(size.height - inset * 2, 1)
        var pts = guide.points.map { CGPoint(x: inset + $0.x * w, y: inset + $0.y * h) }
        if guide.closed, let first = pts.first { pts.append(first) }
        return pts
    }

    /// Total length of a polyline.
    static func length(of points: [CGPoint]) -> CGFloat {
        guard points.count > 1 else { return 0 }
        var total: CGFloat = 0
        for i in 1..<points.count {
            total += distance(points[i - 1], points[i])
        }
        return total
    }

    /// Resample a polyline into evenly spaced points (used to break a guide into segments
    /// for coverage tracking, and to animate the demo crayon smoothly).
    static func resample(_ points: [CGPoint], into count: Int) -> [CGPoint] {
        guard points.count > 1, count > 1 else { return points }
        let total = length(of: points)
        guard total > 0 else { return points }
        let step = total / CGFloat(count - 1)

        var result: [CGPoint] = [points[0]]
        var segIndex = 1
        var segStart = points[0]
        var segEnd = points[1]
        var segLen = distance(segStart, segEnd)
        var walked: CGFloat = 0

        for i in 1..<(count - 1) {
            let target = CGFloat(i) * step
            while walked + segLen < target, segIndex < points.count - 1 {
                walked += segLen
                segIndex += 1
                segStart = points[segIndex - 1]
                segEnd = points[segIndex]
                segLen = distance(segStart, segEnd)
            }
            let remain = target - walked
            let t = segLen > 0 ? remain / segLen : 0
            result.append(lerp(segStart, segEnd, t))
        }
        result.append(points[points.count - 1])
        return result
    }

    /// Shortest distance from `p` to the polyline (minimum over all segments).
    static func distanceToPolyline(_ p: CGPoint, _ points: [CGPoint]) -> CGFloat {
        guard points.count > 1 else {
            return points.first.map { distance(p, $0) } ?? .greatestFiniteMagnitude
        }
        var best = CGFloat.greatestFiniteMagnitude
        for i in 1..<points.count {
            best = min(best, distanceToSegment(p, points[i - 1], points[i]))
        }
        return best
    }

    // MARK: - Primitives

    static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        hypot(a.x - b.x, a.y - b.y)
    }

    static func lerp(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
        CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
    }

    static func distanceToSegment(_ p: CGPoint, _ a: CGPoint, _ b: CGPoint) -> CGFloat {
        let dx = b.x - a.x
        let dy = b.y - a.y
        let lenSq = dx * dx + dy * dy
        guard lenSq > 0 else { return distance(p, a) }
        var t = ((p.x - a.x) * dx + (p.y - a.y) * dy) / lenSq
        t = max(0, min(1, t))
        let proj = CGPoint(x: a.x + t * dx, y: a.y + t * dy)
        return distance(p, proj)
    }
}
