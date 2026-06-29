import SwiftUI

/// How forgiving tracing is, tuned to the child's age. Younger hands get a wider
/// tolerance and a lower bar to "complete" a stroke. (Wired to a setting in M7.)
enum AgeMode: String, CaseIterable {
    case younger   // ~3–4
    case older     // ~5–7

    var tolerance: CGFloat { self == .younger ? 52 : 34 }
    var completionThreshold: Double { self == .younger ? 0.7 : 0.82 }
}

/// Result of feeding one touch sample to the engine.
enum TraceEvent: Equatable {
    case progress      // coverage updated, step still going
    case stepCompleted // current step just crossed the threshold
    case lessonCompleted
}

/// The teaching core: tracks how much of the current guide stroke the child has covered,
/// decides when a step is "done" (forgiving, never punishing), advances through the
/// lesson, and grades the finished drawing generously (1–3 stars, never zero).
///
/// Pure geometry + state — no UIKit — so it's fully unit-testable.
@Observable
final class TraceEngine {
    let lesson: Lesson
    var age: AgeMode

    private(set) var stepIndex = 0
    /// Coverage of the current step's guide, 0...1.
    private(set) var coverage: Double = 0
    private(set) var isFinished = false

    /// Per-step resampled guide points, sized to the current canvas.
    private var guides: [[CGPoint]] = []
    private var covered: [Bool] = []
    private var canvasSize: CGSize = .zero

    /// Accuracy bookkeeping across the whole lesson, for star scoring.
    private var onGuideSamples = 0
    private var totalSamples = 0

    /// Number of coverage buckets per stroke (resampled guide resolution).
    private let bucketCount = 60

    init(lesson: Lesson, age: AgeMode = .younger) {
        self.lesson = lesson
        self.age = age
    }

    /// (Re)compute scaled guides whenever the canvas size is known/changes.
    func configure(canvasSize: CGSize) {
        guard canvasSize.width > 0, canvasSize.height > 0 else { return }
        self.canvasSize = canvasSize
        guides = lesson.steps.map { step in
            let scaled = StrokePath.scaled(step.guide, in: canvasSize)
            return StrokePath.resample(scaled, into: bucketCount)
        }
        resetStepCoverage()
    }

    /// The guide polyline the child is currently tracing (scaled to the canvas).
    var currentGuide: [CGPoint] { guides.indices.contains(stepIndex) ? guides[stepIndex] : [] }

    /// All step guides (scaled), used to draw a faint "ghost" of the whole picture.
    var allGuides: [[CGPoint]] { guides }

    var currentHint: String {
        lesson.steps.indices.contains(stepIndex) ? lesson.steps[stepIndex].hint : ""
    }

    var stepCount: Int { lesson.steps.count }

    /// Feed a touch sample — updates coverage but never advances the step mid-stroke.
    func ingest(_ point: CGPoint) {
        guard !isFinished, !covered.isEmpty, !currentGuide.isEmpty else { return }

        totalSamples += 1
        if let idx = nearestBucket(to: point) {
            covered[idx] = true
            onGuideSamples += 1
        }
        coverage = Double(covered.filter { $0 }.count) / Double(covered.count)
    }

    /// Call when the finger lifts. Advances the step only if the full trace is complete.
    @discardableResult
    func commitStroke() -> TraceEvent {
        guard !isFinished else { return .lessonCompleted }
        if coverage >= age.completionThreshold {
            return completeStep()
        }
        return .progress
    }

    private func completeStep() -> TraceEvent {
        if stepIndex + 1 < lesson.steps.count {
            stepIndex += 1
            resetStepCoverage()
            return .stepCompleted
        } else {
            isFinished = true
            return .lessonCompleted
        }
    }

    /// 1–3 stars based on how closely the child stayed on the guides. Always ≥ 1.
    var earnedStars: Int {
        guard totalSamples > 0 else { return 1 }
        let accuracy = Double(onGuideSamples) / Double(totalSamples)
        switch accuracy {
        case 0.82...: return 3
        case 0.55...: return 2
        default: return 1
        }
    }

    // MARK: - Helpers

    private func resetStepCoverage() {
        covered = Array(repeating: false, count: max(currentGuide.count, 1))
        coverage = 0
    }

    private func nearestBucket(to point: CGPoint) -> Int? {
        let guide = currentGuide
        guard !guide.isEmpty else { return nil }
        var bestIdx = 0
        var bestDist = CGFloat.greatestFiniteMagnitude
        for (i, g) in guide.enumerated() {
            let d = StrokePath.distance(point, g)
            if d < bestDist { bestDist = d; bestIdx = i }
        }
        return bestDist <= age.tolerance ? bestIdx : nil
    }
}
