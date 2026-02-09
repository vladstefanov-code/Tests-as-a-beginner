import SwiftUI
import PencilKit

struct CanvasView: View {
    @Bindable var note: Note
    @State private var drawing: PKDrawing
    @State private var toolPickerIsActive = true
    @State private var isRecognizing = false
    @State private var recognitionError: String?
    @State private var showRecognizedText = false

    let recognizer = HandwritingRecognizer()
    var onSave: (() -> Void)?

    init(note: Note, onSave: (() -> Void)? = nil) {
        self.note = note
        self.onSave = onSave
        self._drawing = State(initialValue: note.drawing)
    }

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Canvas
                PencilCanvasView(
                    drawing: $drawing,
                    toolPickerIsActive: $toolPickerIsActive,
                    onDrawingChanged: { newDrawing in
                        note.drawing = newDrawing
                    }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Recognized text panel
                if showRecognizedText {
                    recognizedTextPanel
                        .frame(height: geometry.size.height * 0.25)
                        .transition(.move(edge: .bottom))
                }
            }
        }
        .navigationTitle(note.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    Task { await recognizeHandwriting() }
                } label: {
                    if isRecognizing {
                        ProgressView()
                    } else {
                        Label("Recognize Text", systemImage: "text.viewfinder")
                    }
                }
                .disabled(isRecognizing)

                Button {
                    withAnimation {
                        showRecognizedText.toggle()
                    }
                } label: {
                    Label("Show Text", systemImage: showRecognizedText ? "text.badge.checkmark" : "text.badge.plus")
                }

                Button {
                    saveNote()
                } label: {
                    Label("Save", systemImage: "square.and.arrow.down")
                }
            }
        }
        .alert("Recognition Error", isPresented: .constant(recognitionError != nil)) {
            Button("OK") { recognitionError = nil }
        } message: {
            Text(recognitionError ?? "")
        }
    }

    private var recognizedTextPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Recognized Text")
                    .font(.headline)
                Spacer()
                Button {
                    withAnimation { showRecognizedText = false }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)

            ScrollView {
                Text(note.recognizedText.isEmpty ? "No text recognized yet. Tap the recognize button to analyze your handwriting." : note.recognizedText)
                    .foregroundStyle(note.recognizedText.isEmpty ? .secondary : .primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
            }
        }
        .background(.ultraThinMaterial)
    }

    private func recognizeHandwriting() async {
        isRecognizing = true
        defer { isRecognizing = false }

        do {
            let text = try await recognizer.recognizeText(from: drawing)
            note.recognizedText = text
            showRecognizedText = true
        } catch {
            recognitionError = error.localizedDescription
        }
    }

    private func saveNote() {
        note.drawing = drawing
        note.updatedAt = Date()
        onSave?()
    }
}
