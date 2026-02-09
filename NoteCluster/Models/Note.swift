import Foundation
import SwiftData
import PencilKit

@Model
final class Note {
    var id: UUID
    var title: String
    var recognizedText: String
    var drawingData: Data
    var createdAt: Date
    var updatedAt: Date
    var keywords: [String]

    @Relationship(inverse: \Project.notes)
    var project: Project?

    init(
        title: String = "Untitled Note",
        recognizedText: String = "",
        drawingData: Data = Data(),
        keywords: [String] = []
    ) {
        self.id = UUID()
        self.title = title
        self.recognizedText = recognizedText
        self.drawingData = drawingData
        self.createdAt = Date()
        self.updatedAt = Date()
        self.keywords = keywords
        self.project = nil
    }

    var drawing: PKDrawing {
        get {
            (try? PKDrawing(data: drawingData)) ?? PKDrawing()
        }
        set {
            drawingData = newValue.dataRepresentation()
            updatedAt = Date()
        }
    }

    var hasContent: Bool {
        !drawingData.isEmpty || !recognizedText.isEmpty
    }

    var snippet: String {
        if recognizedText.isEmpty {
            return "No recognized text"
        }
        let maxLength = 100
        if recognizedText.count <= maxLength {
            return recognizedText
        }
        return String(recognizedText.prefix(maxLength)) + "..."
    }
}
