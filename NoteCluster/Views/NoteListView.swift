import SwiftUI
import PencilKit

struct NoteListView: View {
    let notes: [Note]
    var onSelect: (Note) -> Void
    var onDelete: (Note) -> Void

    var body: some View {
        List {
            ForEach(notes) { note in
                Button {
                    onSelect(note)
                } label: {
                    NoteRow(note: note)
                }
                .tint(.primary)
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        onDelete(note)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.plain)
    }
}

struct NoteRow: View {
    let note: Note

    var body: some View {
        HStack(spacing: 12) {
            DrawingThumbnail(drawing: note.drawing)
                .frame(width: 60, height: 60)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(note.title)
                    .font(.headline)

                Text(note.createdAt, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct DrawingThumbnail: View {
    let drawing: PKDrawing

    var body: some View {
        GeometryReader { geo in
            if drawing.bounds.isEmpty {
                Image(systemName: "pencil.tip")
                    .foregroundStyle(.quaternary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                let image = drawing.image(
                    from: drawing.bounds.insetBy(dx: -10, dy: -10),
                    scale: 1.0
                )
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}
