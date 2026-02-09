import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab: Tab = .notes
    @State private var selectedNote: Note?
    @State private var selectedProject: Project?
    @State private var columnVisibility: NavigationSplitViewVisibility = .all

    enum Tab: String, CaseIterable {
        case notes = "Notes"
        case projects = "Projects"

        var icon: String {
            switch self {
            case .notes: return "pencil.and.scribble"
            case .projects: return "folder"
            }
        }
    }

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            // Sidebar
            List(selection: $selectedTab) {
                ForEach(Tab.allCases, id: \.self) { tab in
                    Label(tab.rawValue, systemImage: tab.icon)
                        .tag(tab)
                }
            }
            .navigationTitle("NoteCluster")
            .listStyle(.sidebar)
        } content: {
            // Content
            switch selectedTab {
            case .notes:
                NoteListView()
            case .projects:
                ProjectListView()
            }
        } detail: {
            // Detail
            if let note = selectedNote {
                NoteDetailView(note: note)
            } else {
                ContentUnavailableView {
                    Label("Select a Note", systemImage: "pencil.tip.crop.circle")
                } description: {
                    Text("Choose a note from the list or create a new one to start writing.")
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
    }
}
