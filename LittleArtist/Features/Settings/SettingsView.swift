import SwiftUI
import SwiftData

/// Grown-up settings, shown behind the parent gate. Lets a parent tune how forgiving
/// tracing is for their child's age, and explains the app's kid-safe stance.
struct SettingsView: View {
    @AppStorage("ageMode") private var ageMode: AgeMode = .younger
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var confirmClear = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Child's age") {
                    Picker("How old is your artist?", selection: $ageMode) {
                        Text("Younger (3–4)").tag(AgeMode.younger)
                        Text("Older (5–7)").tag(AgeMode.older)
                    }
                    .pickerStyle(.inline)
                    Text(ageMode == .younger
                         ? "Extra forgiving — wide guide lines and an easier finish."
                         : "A little more precise — narrower guides and a higher bar.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }

                Section("Safe for kids") {
                    Label("Works fully offline", systemImage: "wifi.slash")
                    Label("No ads, ever", systemImage: "hand.raised.slash")
                    Label("No accounts or sign-in", systemImage: "person.crop.circle.badge.xmark")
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
