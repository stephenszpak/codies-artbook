import Foundation
import SwiftData

/// A finished drawing the child saved to their gallery. Stores a PNG snapshot plus which
/// lesson it came from and how many stars it earned. Local-only (SwiftData on device).
@Model
final class SavedDrawing {
    var lessonID: String
    var lessonTitle: String
    var stars: Int
    var createdAt: Date
    /// PNG of the child's strokes on a white page.
    @Attribute(.externalStorage) var imageData: Data
    /// PNG of the lesson's guide paths as black outlines; nil for free-draw saves and coloring saves.
    @Attribute(.externalStorage) var outlineData: Data?

    init(lessonID: String, lessonTitle: String, stars: Int, imageData: Data,
         outlineData: Data? = nil, createdAt: Date = .now) {
        self.lessonID = lessonID
        self.lessonTitle = lessonTitle
        self.stars = stars
        self.imageData = imageData
        self.outlineData = outlineData
        self.createdAt = createdAt
    }
}
