import Foundation
import SwiftUI
import SwiftData
import PencilKit

@Observable
class NotesViewModel {
    private let recognizer = HandwritingRecognizer()
    private let clusteringService = NoteClusteringService()

    var isRecognizing = false
    var recognitionProgress: String = ""

    func recognizeAndExtractKeywords(for note: Note) async {
        isRecognizing = true
        recognitionProgress = "Recognizing handwriting..."
        defer {
            isRecognizing = false
            recognitionProgress = ""
        }

        do {
            let text = try await recognizer.recognizeText(from: note.drawing)
            note.recognizedText = text
            note.updatedAt = Date()

            recognitionProgress = "Extracting keywords..."
            let keywords = await clusteringService.extractKeywords(from: text)
            note.keywords = keywords
        } catch {
            recognitionProgress = "Error: \(error.localizedDescription)"
        }
    }

    func batchRecognize(notes: [Note]) async {
        for (index, note) in notes.enumerated() {
            guard note.hasContent && note.recognizedText.isEmpty else { continue }
            recognitionProgress = "Processing note \(index + 1) of \(notes.count)..."
            await recognizeAndExtractKeywords(for: note)
        }
    }
}
