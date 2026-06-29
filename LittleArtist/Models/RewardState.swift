import Foundation
import SwiftData

/// The child's running rewards: total stars collected and which lesson "stickers" they've
/// unlocked by finishing a drawing. A single row, fetched/created via `current(in:)`.
@Model
final class RewardState {
    var totalStars: Int
    /// Lesson IDs the child has completed at least once (each unlocks its sticker).
    var unlockedStickerIDs: [String]

    init(totalStars: Int = 0, unlockedStickerIDs: [String] = []) {
        self.totalStars = totalStars
        self.unlockedStickerIDs = unlockedStickerIDs
    }

    func award(stars: Int, lessonID: String) {
        totalStars += stars
        if !unlockedStickerIDs.contains(lessonID) {
            unlockedStickerIDs.append(lessonID)
        }
    }

    /// Fetch the single reward row, creating it on first use.
    @MainActor
    static func current(in context: ModelContext) -> RewardState {
        let existing = try? context.fetch(FetchDescriptor<RewardState>())
        if let state = existing?.first { return state }
        let state = RewardState()
        context.insert(state)
        return state
    }
}
