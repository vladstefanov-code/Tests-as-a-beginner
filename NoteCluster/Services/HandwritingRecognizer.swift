import Foundation
import Vision
import PencilKit
import UIKit

actor HandwritingRecognizer {

    enum RecognitionError: Error, LocalizedError {
        case imageConversionFailed
        case noTextFound
        case recognitionFailed(Error)

        var errorDescription: String? {
            switch self {
            case .imageConversionFailed:
                return "Failed to convert drawing to image."
            case .noTextFound:
                return "No handwritten text was detected."
            case .recognitionFailed(let error):
                return "Recognition failed: \(error.localizedDescription)"
            }
        }
    }

    func recognizeText(from drawing: PKDrawing) async throws -> String {
        let image = drawingToImage(drawing)
        guard let cgImage = image.cgImage else {
            throw RecognitionError.imageConversionFailed
        }

        return try await performRecognition(on: cgImage)
    }

    private func drawingToImage(_ drawing: PKDrawing) -> UIImage {
        let bounds = drawing.bounds
        let padding: CGFloat = 20
        let expandedBounds = bounds.insetBy(dx: -padding, dy: -padding)

        let size = CGSize(
            width: max(expandedBounds.width, 100),
            height: max(expandedBounds.height, 100)
        )

        return drawing.image(from: CGRect(origin: expandedBounds.origin, size: size), scale: 2.0)
    }

    private func performRecognition(on image: CGImage) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: RecognitionError.recognitionFailed(error))
                    return
                }

                guard let observations = request.results as? [VNRecognizedTextObservation],
                      !observations.isEmpty else {
                    continuation.resume(throwing: RecognitionError.noTextFound)
                    return
                }

                let recognizedStrings = observations.compactMap { observation in
                    observation.topCandidates(1).first?.string
                }

                let fullText = recognizedStrings.joined(separator: "\n")
                continuation.resume(returning: fullText)
            }

            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.recognitionLanguages = ["en-US"]

            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: RecognitionError.recognitionFailed(error))
            }
        }
    }
}
