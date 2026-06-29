import SwiftUI

/// A drawing lesson, authored as data (bundled JSON) rather than code. Each lesson is
/// an ordered list of steps; tracing every step assembles the finished picture, one
/// simple shape at a time — the core teaching idea for ages 3–7.
struct Lesson: Codable, Hashable, Identifiable {
    var id: String
    var title: String
    /// SF Symbol name used on the Home card.
    var symbol: String
    /// Hex color (e.g. "#1D9E75") for the card tint.
    var tint: String
    var difficulty: Difficulty
    var steps: [LessonStep]
}

enum Difficulty: String, Codable, Hashable, CaseIterable {
    case easy, medium, hard
}

/// One traceable stroke in a lesson, plus the spoken/written hint shown while drawing it.
struct LessonStep: Codable, Hashable {
    /// Short instruction shown on screen, e.g. "Trace the ears".
    var hint: String
    /// Optional audio cue file name (without extension) for pre-readers.
    var audioCue: String?
    var guide: StrokeGuide
}

/// The guide path for a step: a polyline in normalized 0...1 coordinates so it scales to
/// any canvas size (iPad first, iPhone second). `closed` joins the last point to the first.
struct StrokeGuide: Codable, Hashable {
    var points: [NormalizedPoint]
    var closed: Bool

    init(points: [NormalizedPoint], closed: Bool = false) {
        self.points = points
        self.closed = closed
    }
}

/// A point in 0...1 space. Stored as plain x/y so the JSON stays human-authorable.
struct NormalizedPoint: Codable, Hashable {
    var x: Double
    var y: Double

    init(_ x: Double, _ y: Double) {
        self.x = x
        self.y = y
    }
}

extension Lesson {
    /// The tint as a SwiftUI Color, falling back to gray if the hex is malformed.
    var tintColor: Color { Color(hex: tint) ?? .gray }
}
