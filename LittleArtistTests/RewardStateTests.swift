import XCTest
import SwiftData
@testable import LittleArtist

@MainActor
final class RewardStateTests: XCTestCase {

    func testAwardAccumulatesStarsAndUnlocksSticker() {
        let state = RewardState()
        state.award(stars: 2, lessonID: "sun")
        state.award(stars: 3, lessonID: "cat")
        XCTAssertEqual(state.totalStars, 5)
        XCTAssertEqual(Set(state.unlockedStickerIDs), ["sun", "cat"])
    }

    func testRepeatingALessonDoesNotDuplicateSticker() {
        let state = RewardState()
        state.award(stars: 1, lessonID: "sun")
        state.award(stars: 2, lessonID: "sun")
        XCTAssertEqual(state.totalStars, 3, "stars still accumulate on repeat")
        XCTAssertEqual(state.unlockedStickerIDs, ["sun"], "but the sticker is unlocked only once")
    }

    func testCurrentCreatesAndReusesSingleRow() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: RewardState.self, SavedDrawing.self,
                                           configurations: config)
        let context = container.mainContext

        let first = RewardState.current(in: context)
        first.award(stars: 4, lessonID: "fish")
        try context.save()

        let second = RewardState.current(in: context)
        XCTAssertEqual(second.totalStars, 4, "current() should return the same persisted row")
        let count = try context.fetchCount(FetchDescriptor<RewardState>())
        XCTAssertEqual(count, 1, "only one reward row should ever exist")
    }
}
