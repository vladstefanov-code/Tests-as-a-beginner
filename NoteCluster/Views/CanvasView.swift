import SwiftUI
import PencilKit

struct CanvasView: View {
    var existingNote: Note?
    var onSave: (PKDrawing) -> Void
    var onDiscard: () -> Void

    @State private var drawing = PKDrawing()
    @State private var toolPickerIsActive = true

    init(existingNote: Note? = nil,
         onSave: @escaping (PKDrawing) -> Void,
         onDiscard: @escaping () -> Void) {
        self.existingNote = existingNote
        self.onSave = onSave
        self.onDiscard = onDiscard
        self._drawing = State(initialValue: existingNote?.drawing ?? PKDrawing())
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            PencilCanvasView(
                drawing: $drawing,
                toolPickerIsActive: $toolPickerIsActive
            )
            .ignoresSafeArea()

            HStack(spacing: 20) {
                Button {
                    onDiscard()
                } label: {
                    Label("Discard", systemImage: "xmark")
                        .font(.subheadline)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                }
                .tint(.red)

                Button {
                    onSave(drawing)
                } label: {
                    Label("Save", systemImage: "checkmark")
                        .font(.subheadline)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                }
                .tint(.green)
            }
            .padding(.bottom, 24)
        }
    }
}
