import XCTest
@testable import LittleArtist

@MainActor
final class TraceEngineTests: XCTestCase {

    /// A two-step lesson: a horizontal line then a vertical line, in 0...1 space.
    private func makeLesson() -> Lesson {
        Lesson(
            id: "test", title: "Test", symbol: "scribble", tint: "#378ADD", difficulty: .easy,
            steps: [
                LessonStep(hint: "across", audioCue: nil,
                           guide: StrokeGuide(points: [NormalizedPoint(0.1, 0.5), NormalizedPoint(0.9, 0.5)])),
                LessonStep(hint: "down", audioCue: nil,
                           guide: StrokeGuide(points: [NormalizedPoint(0.5, 0.1), NormalizedPoint(0.5, 0.9)]))
            ]
        )
    }

    private let canvas = CGSize(width: 400, height: 400)

    func testTracingAlongGuideCompletesStep() {
        let engine = TraceEngine(lesson: makeLesson(), age: .younger)
        engine.configure(canvasSize: canvas)

        var lastEvent = TraceEvent.progress
        for p in engine.currentGuide {        // trace exactly along the resampled guide
            lastEvent = engine.ingest(p)
            if lastEvent == .stepCompleted { break }
        }
        XCTAssertEqual(lastEvent, .stepCompleted)
        XCTAssertEqual(engine.stepIndex, 1, "should advance to the second stroke")
    }

    func testCompletingAllStepsFinishesLesson() {
        let engine = TraceEngine(lesson: makeLesson(), age: .younger)
        engine.configure(canvasSize: canvas)

        var finalEvent = TraceEvent.progress
        for _ in 0..<engine.stepCount {
            for p in engine.currentGuide {
                finalEvent = engine.ingest(p)
                if finalEvent != .progress { break }
            }
        }
        XCTAssertEqual(finalEvent, .lessonCompleted)
        XCTAssertTrue(engine.isFinished)
    }

    func testTouchesFarFromGuideDoNotComplete() {
        let engine = TraceEngine(lesson: makeLesson(), age: .older)
        engine.configure(canvasSize: canvas)

        // Scribble in a corner, nowhere near the guide.
        for _ in 0..<200 {
            _ = engine.ingest(CGPoint(x: 10, y: 380))
        }
        XCTAssertEqual(engine.stepIndex, 0)
        XCTAssertFalse(engine.isFinished)
        XCTAssertLessThan(engine.coverage, 0.2)
    }

    func testAccurateTracingEarnsThreeStars() {
        let engine = TraceEngine(lesson: makeLesson(), age: .younger)
        engine.configure(canvasSize: canvas)
        for _ in 0..<engine.stepCount {
            for p in engine.currentGuide where !engine.isFinished {
                _ = engine.ingest(p)
            }
        }
        XCTAssertEqual(engine.earnedStars, 3, "tracing right on the line should be top marks")
    }

    func testStarsNeverZero() {
        let engine = TraceEngine(lesson: makeLesson(), age: .younger)
        engine.configure(canvasSize: canvas)
        XCTAssertGreaterThanOrEqual(engine.earnedStars, 1)
    }

    func testYoungerAgeIsMoreForgivingThanOlder() {
        XCTAssertGreaterThan(AgeMode.younger.tolerance, AgeMode.older.tolerance)
        XCTAssertLessThan(AgeMode.younger.completionThreshold, AgeMode.older.completionThreshold)
    }
}
