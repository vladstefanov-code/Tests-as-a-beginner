import Foundation
import SwiftData

@Model
final class Project {
    var id: UUID
    var name: String
    var summary: String
    var color: String
    var createdAt: Date
    var updatedAt: Date
    var topKeywords: [String]

    @Relationship
    var notes: [Note]

    init(
        name: String,
        summary: String = "",
        color: String = "blue",
        topKeywords: [String] = []
    ) {
        self.id = UUID()
        self.name = name
        self.summary = summary
        self.color = color
        self.createdAt = Date()
        self.updatedAt = Date()
        self.topKeywords = topKeywords
        self.notes = []
    }

    var noteCount: Int {
        notes.count
    }

    static let availableColors = [
        "blue", "purple", "green", "orange", "red", "pink", "teal", "indigo"
    ]
}
