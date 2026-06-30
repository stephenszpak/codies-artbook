import SwiftUI
import SwiftData

/// Open drawing sandbox: a blank page, a row of fat crayon colors, undo/clear, and a Save
/// button that drops the picture into the gallery.
struct FreeDrawView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var strokes: [Stroke] = []
    @State private var color: Color = Palette.crayons[8]
    @State private var canvasSize: CGSize = .zero
    @State private var justSaved = false

    var body: some View {
        VStack(spacing: 0) {
            DrawingCanvasView(strokes: $strokes, brush: Brush(color: color, width: 16))
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay {
                    GeometryReader { geo in
                        Color.clear
                            .onAppear { canvasSize = geo.size }
                            .onChange(of: geo.size) { _, s in canvasSize = s }
                    }
                }
                .padding(16)

            CrayonTray(color: $color,
                       onUndo: { if !strokes.isEmpty { strokes.removeLast() } },
                       onClear: { strokes.removeAll() })
        }
        .background(Palette.paper.ignoresSafeArea())
        .disableSwipeBack()
        .navigationTitle("Free draw")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { save() } label: {
                    Label(justSaved ? "Saved!" : "Save",
                          systemImage: justSaved ? "checkmark" : "square.and.arrow.down")
                }
                .disabled(strokes.isEmpty || justSaved)
            }
        }
    }

    private func save() {
        let size = canvasSize == .zero ? CGSize(width: 600, height: 800) : canvasSize
        guard let png = StrokeCanvas(strokes: strokes, sourceSize: size).pngData() else { return }
        modelContext.insert(SavedDrawing(lessonID: "freedraw", lessonTitle: "Free draw",
                                         stars: 0, imageData: png))
        try? modelContext.save()
        Haptics.success()
        withAnimation { justSaved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation { justSaved = false }
        }
    }
}

/// Shared crayon color row + undo/clear, used by Free Draw and lessons.
struct CrayonTray: View {
    @Binding var color: Color
    var onUndo: () -> Void
    var onClear: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onUndo) {
                Image(systemName: "arrow.uturn.backward.circle.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(.secondary)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Palette.crayons, id: \.self) { c in
                        Circle()
                            .fill(c)
                            .frame(width: 40, height: 40)
                            .overlay(
                                Circle().strokeBorder(.primary.opacity(c == color ? 0.9 : 0), lineWidth: 4)
                                    .padding(-4)
                            )
                            .onTapGesture { color = c }
                    }
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 6)
            }
            Button(action: onClear) {
                Image(systemName: "trash.circle.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }
}

#Preview {
    NavigationStack { FreeDrawView() }
}
