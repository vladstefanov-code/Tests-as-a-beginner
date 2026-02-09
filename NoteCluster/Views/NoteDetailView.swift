import SwiftUI
import SwiftData

struct NoteDetailView: View {
    @Bindable var note: Note
    @State private var isEditingTitle = false
    @State private var editedTitle: String = ""

    var body: some View {
        VStack(spacing: 0) {
            // Title bar
            HStack {
                if isEditingTitle {
                    TextField("Note title", text: $editedTitle)
                        .font(.title2.bold())
                        .textFieldStyle(.roundedBorder)
                        .onSubmit {
                            note.title = editedTitle
                            isEditingTitle = false
                        }

                    Button("Done") {
                        note.title = editedTitle
                        isEditingTitle = false
                    }
                    .buttonStyle(.bordered)
                } else {
                    Text(note.title)
                        .font(.title2.bold())
                        .onTapGesture {
                            editedTitle = note.title
                            isEditingTitle = true
                        }
                }

                Spacer()

                if let project = note.project {
                    Label(project.name, systemImage: "folder.fill")
                        .font(.subheadline)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(projectColor(project.color).opacity(0.15))
                        .clipShape(Capsule())
                }
            }
            .padding()
            .background(.bar)

            // Canvas
            CanvasView(note: note)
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
