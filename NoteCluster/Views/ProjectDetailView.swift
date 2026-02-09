import SwiftUI
import SwiftData

struct ProjectDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var project: Project
    @Query(sort: \Note.updatedAt, order: .reverse) private var allNotes: [Note]
    @State private var isEditingName = false
    @State private var editedName: String = ""
    @State private var showAddNotes = false

    var unassignedNotes: [Note] {
        allNotes.filter { $0.project == nil }
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    // Editable project name
                    if isEditingName {
                        HStack {
                            TextField("Project name", text: $editedName)
                                .textFieldStyle(.roundedBorder)
                                .font(.title3)
                                .onSubmit {
                                    project.name = editedName
                                    isEditingName = false
                                }

                            Button("Save") {
                                project.name = editedName
                                isEditingName = false
                            }
                            .buttonStyle(.bordered)
                        }
                    } else {
                        Text(project.name)
                            .font(.title3.bold())
                            .onTapGesture {
                                editedName = project.name
                                isEditingName = true
                            }
                    }

                    // Color picker
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Project.availableColors, id: \.self) { color in
                                Circle()
                                    .fill(projectColor(color))
                                    .frame(width: 28, height: 28)
                                    .overlay {
                                        if project.color == color {
                                            Image(systemName: "checkmark")
                                                .font(.caption.bold())
                                                .foregroundStyle(.white)
                                        }
                                    }
                                    .onTapGesture {
                                        project.color = color
                                    }
                            }
                        }
                    }

                    // Keywords
                    if !project.topKeywords.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Keywords")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            FlowLayout(spacing: 4) {
                                ForEach(project.topKeywords, id: \.self) { keyword in
                                    Text(keyword)
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(projectColor(project.color).opacity(0.15))
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }
                }
                .padding(.vertical, 4)
            } header: {
                Text("Project Info")
            }

            Section {
                ForEach(project.notes) { note in
                    NavigationLink(value: note) {
                        NoteRowView(note: note)
                    }
                    .swipeActions(edge: .trailing) {
                        Button {
                            note.project = nil
                        } label: {
                            Label("Remove", systemImage: "folder.badge.minus")
                        }
                        .tint(.orange)
                    }
                }

                if project.notes.isEmpty {
                    Text("No notes in this project yet.")
                        .foregroundStyle(.secondary)
                        .italic()
                }
            } header: {
                HStack {
                    Text("Notes (\(project.noteCount))")
                    Spacer()
                    Button {
                        showAddNotes = true
                    } label: {
                        Label("Add Notes", systemImage: "plus.circle")
                            .font(.caption)
                    }
                }
            }

            Section {
                TextField("Project summary", text: $project.summary, axis: .vertical)
                    .lineLimit(3...6)
            } header: {
                Text("Summary")
            }
        }
        .navigationTitle(project.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddNotes) {
            addNotesSheet
        }
    }

    private var addNotesSheet: some View {
        NavigationStack {
            List {
                if unassignedNotes.isEmpty {
                    ContentUnavailableView {
                        Label("No Unassigned Notes", systemImage: "doc")
                    } description: {
                        Text("All notes are already assigned to projects.")
                    }
                } else {
                    ForEach(unassignedNotes) { note in
                        Button {
                            note.project = project
                        } label: {
                            HStack {
                                NoteRowView(note: note)
                                Spacer()
                                Image(systemName: "plus.circle")
                                    .foregroundStyle(.blue)
                            }
                        }
                        .tint(.primary)
                    }
                }
            }
            .navigationTitle("Add Notes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        showAddNotes = false
                    }
                }
            }
        }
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

struct FlowLayout: Layout {
    var spacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                proposal: .unspecified
            )
        }
    }

    private func arrangeSubviews(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)

            if currentX + size.width > maxWidth && currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }

            positions.append(CGPoint(x: currentX, y: currentY))
            lineHeight = max(lineHeight, size.height)
            currentX += size.width + spacing
            maxX = max(maxX, currentX)
        }

        return (CGSize(width: maxX, height: currentY + lineHeight), positions)
    }
}
