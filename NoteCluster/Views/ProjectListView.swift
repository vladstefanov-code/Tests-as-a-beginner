import SwiftUI
import SwiftData

struct ProjectListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Project.updatedAt, order: .reverse) private var projects: [Project]
    @Query private var allNotes: [Note]
    @State private var showClustering = false
    @State private var isClustering = false
    @State private var clusteringError: String?

    let clusteringService = NoteClusteringService()

    var unassignedNotes: [Note] {
        allNotes.filter { $0.project == nil }
    }

    var body: some View {
        List {
            if !unassignedNotes.isEmpty {
                Section {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("\(unassignedNotes.count) unassigned note(s)")
                                .font(.subheadline)
                            Text("Run auto-clustering to organize them into projects.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Button {
                            Task { await runClustering() }
                        } label: {
                            if isClustering {
                                ProgressView()
                            } else {
                                Label("Cluster", systemImage: "sparkles")
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(isClustering)
                    }
                } header: {
                    Text("Unassigned Notes")
                }
            }

            Section {
                ForEach(projects) { project in
                    NavigationLink(value: project) {
                        ProjectRowView(project: project)
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            deleteProject(project)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            } header: {
                Text("Projects")
            }
        }
        .navigationTitle("Projects")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    createEmptyProject()
                } label: {
                    Label("New Project", systemImage: "folder.badge.plus")
                }
            }
        }
        .overlay {
            if projects.isEmpty && unassignedNotes.isEmpty {
                ContentUnavailableView {
                    Label("No Projects", systemImage: "folder")
                } description: {
                    Text("Create notes first, then use auto-clustering to organize them into projects.")
                }
            }
        }
        .alert("Clustering Error", isPresented: .constant(clusteringError != nil)) {
            Button("OK") { clusteringError = nil }
        } message: {
            Text(clusteringError ?? "")
        }
    }

    private func runClustering() async {
        isClustering = true
        defer { isClustering = false }

        let notesWithText = unassignedNotes.filter { !$0.recognizedText.isEmpty }

        guard !notesWithText.isEmpty else {
            clusteringError = "No notes with recognized text found. Use the recognize button on your notes first."
            return
        }

        // Extract keywords for notes that don't have them yet
        for note in notesWithText where note.keywords.isEmpty {
            let keywords = await clusteringService.extractKeywords(from: note.recognizedText)
            note.keywords = keywords
        }

        let noteData = notesWithText.map { note in
            (id: note.id, text: note.recognizedText, keywords: note.keywords)
        }

        let clusters = await clusteringService.clusterNotes(noteData)

        for cluster in clusters {
            let project = Project(
                name: cluster.projectName,
                topKeywords: cluster.keywords,
                color: Project.availableColors.randomElement() ?? "blue"
            )
            modelContext.insert(project)

            for noteID in cluster.noteIDs {
                if let note = notesWithText.first(where: { $0.id == noteID }) {
                    note.project = project
                }
            }
        }
    }

    private func createEmptyProject() {
        let project = Project(name: "New Project")
        modelContext.insert(project)
    }

    private func deleteProject(_ project: Project) {
        for note in project.notes {
            note.project = nil
        }
        modelContext.delete(project)
    }
}

struct ProjectRowView: View {
    let project: Project

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(projectColor(project.color))
                .frame(width: 12, height: 12)

            VStack(alignment: .leading, spacing: 4) {
                Text(project.name)
                    .font(.headline)

                if !project.summary.isEmpty {
                    Text(project.summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                HStack {
                    Label("\(project.noteCount)", systemImage: "doc")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if !project.topKeywords.isEmpty {
                        Text(project.topKeywords.prefix(3).joined(separator: ", "))
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func projectColor(_ colorName: String) -> Color {
        switch colorName {
        case "blue": return .blue
        case "purple": return .purple
        case "green": return .green
        case "orange": return .orange
        case "red": return .red
        case "pink": return .pink
        case "teal": return .teal
        case "indigo": return .indigo
        default: return .blue
        }
    }
}
