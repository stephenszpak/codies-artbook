import SwiftUI
import SwiftData

/// The child's saved drawings, newest first. Tapping a drawing shows it big.
struct GalleryView: View {
    @Query(sort: \SavedDrawing.createdAt, order: .reverse) private var drawings: [SavedDrawing]
    @State private var selected: SavedDrawing?

    private let columns = [GridItem(.adaptive(minimum: 150, maximum: 220), spacing: 16)]

    var body: some View {
        Group {
            if drawings.isEmpty {
                ContentUnavailablePlaceholder(symbol: "photo.on.rectangle.angled",
                                              title: "No drawings yet")
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(drawings) { drawing in
                            Button { selected = drawing } label: { thumbnail(drawing) }
                                .buttonStyle(.plain)
                        }
                    }
                    .padding(20)
                }
            }
        }
        .background(Palette.paper.ignoresSafeArea())
        .navigationTitle("My drawings")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selected) { drawing in
            DrawingDetail(drawing: drawing)
        }
    }

    private func thumbnail(_ drawing: SavedDrawing) -> some View {
        VStack(spacing: 8) {
            image(drawing)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.black.opacity(0.08)))
            HStack(spacing: 4) {
                Text(drawing.lessonTitle)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                Spacer()
                ForEach(0..<drawing.stars, id: \.self) { _ in
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(Color(hex: "#EF9F27")!)
                }
            }
            .padding(.horizontal, 4)
        }
    }

    private func image(_ drawing: SavedDrawing) -> Image {
        if let ui = UIImage(data: drawing.imageData) { return Image(uiImage: ui) }
        return Image(systemName: "photo")
    }
}

/// Full-size view of one saved drawing.
private struct DrawingDetail: View {
    let drawing: SavedDrawing
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var showColoring = false

    var body: some View {
        NavigationStack {
            Group {
                if let ui = UIImage(data: drawing.imageData) {
                    Image(uiImage: ui).resizable().scaledToFit().padding()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Palette.paper.ignoresSafeArea())
            .navigationTitle(drawing.lessonTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button(role: .destructive) {
                        modelContext.delete(drawing)
                        dismiss()
                    } label: { Image(systemName: "trash") }
                }
                if drawing.outlineData != nil {
                    ToolbarItem(placement: .bottomBar) {
                        Button {
                            showColoring = true
                        } label: {
                            Label("Color It", systemImage: "paintbrush.fill")
                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                        }
                    }
                }
            }
            .sheet(isPresented: $showColoring) {
                if let outline = drawing.outlineData, let img = UIImage(data: outline) {
                    ColoringView(outlineImage: img, title: drawing.lessonTitle)
                }
            }
        }
    }
}
