import Foundation
import SwiftData
import PencilKit

@Model
final class Note {
    var id: UUID
    var title: String
    var drawingData: Data
    var createdAt: Date

    init(title: String = "Untitled Note", drawingData: Data = Data()) {
        self.id = UUID()
        self.title = title
        self.drawingData = drawingData
        self.createdAt = Date()
    }

    var drawing: PKDrawing {
        get {
            (try? PKDrawing(data: drawingData)) ?? PKDrawing()
        }
        set {
            drawingData = newValue.dataRepresentation()
        }
    }
}
