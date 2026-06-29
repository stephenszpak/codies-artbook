import SwiftUI
import SwiftData

/// The sticker book: the child's total stars at the top and a grid of every lesson, with
/// the ones they've finished shown as bright unlocked stickers and the rest greyed out —
/// a gentle "collect them all" goal.
struct StickerBookView: View {
    @Query private var rewards: [RewardState]

    private let lessons = LessonLibrary.shared.lessons
    private let columns = [GridItem(.adaptive(minimum: 110, maximum: 160), spacing: 16)]

    private var unlocked: Set<String> { Set(rewards.first?.unlockedStickerIDs ?? []) }
    private var totalStars: Int { rewards.first?.totalStars ?? 0 }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                starBanner

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(lessons) { lesson in
                        sticker(lesson, isUnlocked: unlocked.contains(lesson.id))
                    }
                }
            }
            .padding(24)
        }
        .background(Palette.paper.ignoresSafeArea())
        .navigationTitle("My stickers")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var starBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "star.circle.fill")
                .font(.system(size: 44))
                .foregroundStyle(Color(hex: "#EF9F27")!)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(totalStars)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                Text("stars collected")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(20)
        .background(Color(hex: "#EF9F27")!.opacity(0.12),
                    in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func sticker(_ lesson: Lesson, isUnlocked: Bool) -> some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? lesson.tintColor.opacity(0.18) : Color.gray.opacity(0.12))
                Image(systemName: isUnlocked ? lesson.symbol : "lock.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(isUnlocked ? lesson.tintColor : Color.gray.opacity(0.5))
            }
            .frame(width: 96, height: 96)
            Text(lesson.title)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(isUnlocked ? .primary : .secondary)
        }
    }
}
