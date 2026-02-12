import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Note.createdAt, order: .reverse) private var notes: [Note]
    @State private var isCanvasPresented = false
    @State private var selectedNote: Note?

    var body: some View {
        NavigationStack {
            Group {
                if notes.isEmpty {
                    ContentUnavailableView {
                        Label("No Notes", systemImage: "pencil.and.scribble")
                    } description: {
                        Text("Tap the + button to start a new note with Apple Pencil.")
                    }
                } else {
                    NoteListView(notes: notes, onSelect: { note in
                        selectedNote = note
                        isCanvasPresented = true
                    }, onDelete: { note in
                        modelContext.delete(note)
                    })
                }
            }
            .navigationTitle("Notes")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        selectedNote = nil
                        isCanvasPresented = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .fullScreenCover(isPresented: $isCanvasPresented) {
                CanvasView(
                    existingNote: selectedNote,
                    onSave: { drawing in
                        if let note = selectedNote {
                            note.drawing = drawing
                        } else {
                            let noteNumber = notes.count + 1
                            let note = Note(
                                title: "Note \(noteNumber)",
                                drawingData: drawing.dataRepresentation()
                            )
                            modelContext.insert(note)
                        }
                        isCanvasPresented = false
                    },
                    onDiscard: {
                        isCanvasPresented = false
                    }
                )
            }
        }
    }
}
