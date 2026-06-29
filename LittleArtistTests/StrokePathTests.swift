import XCTest
import UIKit
import SwiftUI
@testable import LittleArtist

final class StrokePathTests: XCTestCase {

    func testScaledRespectsInsetAndSize() {
        let guide = StrokeGuide(points: [NormalizedPoint(0, 0), NormalizedPoint(1, 1)])
        let pts = StrokePath.scaled(guide, in: CGSize(width: 200, height: 100), inset: 20)
        XCTAssertEqual(pts.first!.x, 20, accuracy: 0.001)
        XCTAssertEqual(pts.first!.y, 20, accuracy: 0.001)
        XCTAssertEqual(pts.last!.x, 180, accuracy: 0.001)
        XCTAssertEqual(pts.last!.y, 80, accuracy: 0.001)
    }

    func testScaledClosesLoopWhenClosed() {
        let guide = StrokeGuide(points: [NormalizedPoint(0, 0), NormalizedPoint(1, 0),
                                         NormalizedPoint(1, 1)], closed: true)
        let pts = StrokePath.scaled(guide, in: CGSize(width: 100, height: 100), inset: 0)
        XCTAssertEqual(pts.count, 4)
        XCTAssertEqual(pts.first!, pts.last!)
    }

    func testLengthOfStraightLine() {
        let pts = [CGPoint(x: 0, y: 0), CGPoint(x: 3, y: 4)]
        XCTAssertEqual(StrokePath.length(of: pts), 5, accuracy: 0.001)
    }

    func testResampleProducesEvenSpacing() {
        let pts = [CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0)]
        let r = StrokePath.resample(pts, into: 11)
        XCTAssertEqual(r.count, 11)
        XCTAssertEqual(r[5].x, 5, accuracy: 0.001)
    }

    func testDistanceToPolyline() {
        let line = [CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0)]
        XCTAssertEqual(StrokePath.distanceToPolyline(CGPoint(x: 5, y: 3), line), 3, accuracy: 0.001)
    }
}

final class LessonLibraryTests: XCTestCase {
    @MainActor
    func testBundledLessonsDecode() {
        let lessons = LessonLibrary.shared.lessons
        XCTAssertFalse(lessons.isEmpty, "expected bundled lesson JSON to load")
        XCTAssertTrue(lessons.contains { $0.id == "sun" })
    }

    @MainActor
    func testAllExpectedLessonsPresent() {
        let ids = Set(LessonLibrary.shared.lessons.map(\.id))
        let expected: Set = ["sun", "balloon", "fish", "flower", "cat", "house", "tree", "ladybug"]
        XCTAssertTrue(expected.isSubset(of: ids), "missing lessons: \(expected.subtracting(ids))")
    }

    @MainActor
    func testEveryLessonIsWellFormed() {
        for lesson in LessonLibrary.shared.lessons {
            XCTAssertFalse(lesson.steps.isEmpty, "\(lesson.id) has no steps")
            XCTAssertNotNil(Color(hex: lesson.tint), "\(lesson.id) has a bad tint hex")
            for (i, step) in lesson.steps.enumerated() {
                XCTAssertGreaterThanOrEqual(step.guide.points.count, 2,
                                            "\(lesson.id) step \(i) needs at least 2 points")
            }
        }
    }

    @MainActor
    func testEverySymbolResolves() {
        for lesson in LessonLibrary.shared.lessons {
            XCTAssertNotNil(UIImage(systemName: lesson.symbol),
                            "\(lesson.id): SF Symbol '\(lesson.symbol)' does not exist")
        }
    }
}
