import Foundation

/// Loads the bundled lesson JSON files into `Lesson` models. Lessons are content, not
/// code: dropping a new `.json` into Resources/lessons adds a drawing with no engine
/// changes. Ordered by difficulty then title for a sensible Home layout.
@MainActor
final class LessonLibrary {
    static let shared = LessonLibrary()

    let lessons: [Lesson]

    init(bundle: Bundle = .main) {
        self.lessons = Self.loadAll(from: bundle)
    }

    private static func loadAll(from bundle: Bundle) -> [Lesson] {
        // Prefer the `lessons` folder reference; fall back to a flat scan if the build
        // flattened resources into the bundle root.
        let urls = bundle.urls(forResourcesWithExtension: "json", subdirectory: "lessons")
            ?? bundle.urls(forResourcesWithExtension: "json", subdirectory: nil)
            ?? []
        let decoder = JSONDecoder()
        var result: [Lesson] = []
        for url in urls {
            do {
                let data = try Data(contentsOf: url)
                result.append(try decoder.decode(Lesson.self, from: data))
            } catch {
                assertionFailure("Failed to decode lesson at \(url.lastPathComponent): \(error)")
            }
        }
        let order: [Difficulty: Int] = [.easy: 0, .medium: 1, .hard: 2]
        return result.sorted {
            let a = order[$0.difficulty] ?? 0
            let b = order[$1.difficulty] ?? 0
            return a == b ? $0.title < $1.title : a < b
        }
    }
}
