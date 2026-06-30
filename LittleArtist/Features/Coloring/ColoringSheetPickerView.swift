import SwiftUI

private struct Subject: Identifiable {
    let id: String
    let label: String
    let symbol: String
    let tint: Color
}

private let presets: [Subject] = [
    Subject(id: "cat",        label: "Cat",        symbol: "cat.fill",              tint: Color(hex: "#F28C28")!),
    Subject(id: "dog",        label: "Dog",        symbol: "dog.fill",              tint: Color(hex: "#A0522D")!),
    Subject(id: "bunny",      label: "Bunny",      symbol: "hare.fill",             tint: Color(hex: "#D7A0D4")!),
    Subject(id: "fish",       label: "Fish",       symbol: "fish.fill",             tint: Color(hex: "#378ADD")!),
    Subject(id: "butterfly",  label: "Butterfly",  symbol: "camera.macro",          tint: Color(hex: "#E05C9E")!),
    Subject(id: "dinosaur",   label: "Dinosaur",   symbol: "lizard.fill",           tint: Color(hex: "#5FA35A")!),
    Subject(id: "flower",     label: "Flower",     symbol: "camera.macro.circle",   tint: Color(hex: "#E0729B")!),
    Subject(id: "sun",        label: "Sun",        symbol: "sun.max.fill",          tint: Color(hex: "#EF9F27")!),
    Subject(id: "rainbow",    label: "Rainbow",    symbol: "rainbow",               tint: Color(hex: "#7F77DD")!),
    Subject(id: "house",      label: "House",      symbol: "house.fill",            tint: Color(hex: "#E85D4A")!),
    Subject(id: "tree",       label: "Tree",       symbol: "tree.fill",             tint: Color(hex: "#3DAA5A")!),
    Subject(id: "turtle",     label: "Turtle",     symbol: "tortoise.fill",         tint: Color(hex: "#5FA35A")!),
    Subject(id: "unicorn",    label: "Unicorn",    symbol: "sparkles",              tint: Color(hex: "#C56BDF")!),
    Subject(id: "rocket",     label: "Rocket",     symbol: "rocket.fill",           tint: Color(hex: "#4A9DE8")!),
    Subject(id: "cupcake",    label: "Cupcake",    symbol: "birthday.cake.fill",    tint: Color(hex: "#F07CA0")!),
]

struct ColoringSheetPickerView: View {
    /// Called with the generated UIImage to open the coloring canvas.
    var onGenerated: (UIImage, String) -> Void

    @State private var generating = false
    @State private var error: String?
    @State private var showCustom = false
    @State private var customSubject = ""
    @State private var activeSubject = ""

    private let columns = [GridItem(.adaptive(minimum: 140, maximum: 200), spacing: 16)]

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("What do you want to color?")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .padding(.horizontal, 4)

                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(presets) { subject in
                            Button { generate(subject: subject.id, label: subject.label) } label: {
                                SubjectTile(subject: subject,
                                            isLoading: generating && activeSubject == subject.id)
                            }
                            .buttonStyle(.plain)
                            .disabled(generating)
                        }
                        Button { showCustom = true } label: {
                            CustomIdeaTile(isLoading: generating && activeSubject == "custom")
                        }
                        .buttonStyle(.plain)
                        .disabled(generating)
                    }
                }
                .padding(24)
            }

            if let error {
                errorBanner(error)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .background(Palette.paper.ignoresSafeArea())
        .navigationTitle("Color a Page")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCustom) {
            CustomSubjectSheet(subject: $customSubject) {
                let s = customSubject.trimmingCharacters(in: .whitespaces)
                guard !s.isEmpty else { return }
                showCustom = false
                generate(subject: s, label: s.capitalized)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: error)
    }

    private func generate(subject: String, label: String) {
        guard !generating else { return }
        error = nil
        generating = true
        activeSubject = subject == label.lowercased() ? subject : "custom"

        Task {
            defer { generating = false; activeSubject = "" }
            do {
                let svg = try await AnthropicClient.generateColoringPageSVG(subject: subject)
                let renderer = SVGRenderer()
                let image = try await renderer.render(svg: svg)
                onGenerated(image, label)
            } catch {
                self.error = error.localizedDescription
                DispatchQueue.main.asyncAfter(deadline: .now() + 4) { self.error = nil }
            }
        }
    }

    @ViewBuilder
    private func errorBanner(_ message: String) -> some View {
        VStack {
            Spacer()
            Text(message)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(Color.red.opacity(0.88), in: Capsule())
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
        }
    }
}

private struct SubjectTile: View {
    let subject: Subject
    let isLoading: Bool

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                if isLoading {
                    ProgressView()
                        .tint(subject.tint)
                        .scaleEffect(1.4)
                } else {
                    Image(systemName: subject.symbol)
                        .font(.system(size: 48))
                        .foregroundStyle(subject.tint)
                }
            }
            .frame(height: 60)
            Text(subject.label)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(subject.tint.opacity(0.85))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(subject.tint.opacity(isLoading ? 0.07 : 0.14),
                    in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

private struct CustomIdeaTile: View {
    let isLoading: Bool
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                if isLoading {
                    ProgressView().tint(Color(hex: "#7F77DD")!).scaleEffect(1.4)
                } else {
                    Image(systemName: "wand.and.sparkles")
                        .font(.system(size: 48))
                        .foregroundStyle(Color(hex: "#7F77DD")!)
                }
            }
            .frame(height: 60)
            Text("Your idea!")
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(Color(hex: "#7F77DD")!.opacity(0.85))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color(hex: "#7F77DD")!.opacity(isLoading ? 0.07 : 0.14),
                    in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

private struct CustomSubjectSheet: View {
    @Binding var subject: String
    var onConfirm: () -> Void
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("What should Cody draw?")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)

                TextField("e.g. a dragon, a princess, a train…", text: $subject)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 20, design: .rounded))
                    .submitLabel(.go)
                    .focused($focused)
                    .onSubmit { if !subject.trimmingCharacters(in: .whitespaces).isEmpty { onConfirm() } }

                Button(action: onConfirm) {
                    Text("Make it!")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(hex: "#7F77DD")!, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .foregroundStyle(.white)
                }
                .disabled(subject.trimmingCharacters(in: .whitespaces).isEmpty)

                Spacer()
            }
            .padding(32)
            .background(Palette.paper.ignoresSafeArea())
            .navigationTitle("Your idea")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear { focused = true }
        }
    }
}
