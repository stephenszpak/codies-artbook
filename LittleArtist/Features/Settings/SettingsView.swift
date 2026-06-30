import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var confirmClear = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Safe for kids") {
                    Label("No ads, ever", systemImage: "hand.raised.slash")
                    Label("No accounts or sign-in", systemImage: "person.crop.circle.badge.xmark")
                    Label("Drawings stay on this device", systemImage: "iphone.and.arrow.right.inward")
                }

                Section {
                    Button(role: .destructive) { confirmClear = true } label: {
                        Label("Clear all drawings", systemImage: "trash")
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Delete every saved drawing?", isPresented: $confirmClear) {
                Button("Delete", role: .destructive, action: clearDrawings)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This can't be undone.")
            }
        }
    }

    private func clearDrawings() {
        try? modelContext.delete(model: SavedDrawing.self)
        try? modelContext.save()
    }
}
