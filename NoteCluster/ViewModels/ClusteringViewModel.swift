import Foundation
import SwiftUI
import SwiftData

@Observable
class ClusteringViewModel {
    private let clusteringService = NoteClusteringService()

    var isClustering = false
    var clusteringStatus: String = ""
    var lastClusteringResult: String = ""

    func clusterUnassignedNotes(
        notes: [Note],
        modelContext: ModelContext
    ) async {
        let unassigned = notes.filter { $0.project == nil && !$0.recognizedText.isEmpty }

        guard !unassigned.isEmpty else {
            lastClusteringResult = "No unassigned notes with recognized text to cluster."
            return
        }

        isClustering = true
        clusteringStatus = "Analyzing \(unassigned.count) notes..."
        defer {
            isClustering = false
            clusteringStatus = ""
        }

        // Ensure all notes have keywords
        for note in unassigned where note.keywords.isEmpty {
            let keywords = await clusteringService.extractKeywords(from: note.recognizedText)
            note.keywords = keywords
        }

        clusteringStatus = "Clustering notes..."

        let noteData = unassigned.map { note in
            (id: note.id, text: note.recognizedText, keywords: note.keywords)
        }

        let clusters = await clusteringService.clusterNotes(noteData)

        clusteringStatus = "Creating projects..."

        var projectsCreated = 0
        for cluster in clusters {
            let project = Project(
                name: cluster.projectName,
                color: Project.availableColors.randomElement() ?? "blue",
                topKeywords: cluster.keywords
            )
            modelContext.insert(project)

            for noteID in cluster.noteIDs {
                if let note = unassigned.first(where: { $0.id == noteID }) {
                    note.project = project
                }
            }
            projectsCreated += 1
        }

        lastClusteringResult = "Created \(projectsCreated) project(s) from \(unassigned.count) notes."
    }
}
