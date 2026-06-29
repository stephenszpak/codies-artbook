import SwiftUI
import SwiftData

/// The guided trace-along lesson screen. Walks the child through the lesson one stroke at
/// a time using `TraceEngine`, with progress dots, a hint, crayon colors, and a
/// celebration when the picture is finished — then saves the drawing and awards stars.
struct LessonView: View {
    let lesson: Lesson

    @Environment(\.modelContext) private var modelContext
    @AppStorage("ageMode") private var ageMode: AgeMode = .younger

    @State private var engine: TraceEngine
    @State private var strokes: [Stroke] = []
    @State private var color: Color = Palette.crayons[4]
    @State private var finished = false
    @State private var canvasSize: CGSize = .zero

    init(lesson: Lesson) {
        self.lesson = lesson
        _engine = State(initialValue: TraceEngine(lesson: lesson))
    }

    var body: some View {
        VStack(spacing: 12) {
            header

            TraceCanvasView(engine: engine,
                            strokes: $strokes,
                            brush: Brush(color: color, width: 16),
                            canvasSize: $canvasSize,
                            onEvent: handle)
                .padding(.horizontal, 16)

            CrayonTray(color: $color,
                       onUndo: { if !strokes.isEmpty { strokes.removeLast() } },
                       onClear: restart)
        }
        .background(Palette.paper.ignoresSafeArea())
        .navigationTitle(lesson.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            engine.age = ageMode
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("-autoTrace") {
                debugRunTrace(retries: 12)
            }
            #endif
        }
        .overlay {
            if finished {
                CompletionOverlay(stars: engine.earnedStars,
                                  symbol: lesson.symbol,
                                  tint: lesson.tintColor,
                                  onAgain: restart)
            }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text(engine.currentHint)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)
                .animation(.default, value: engine.stepIndex)

            HStack(spacing: 8) {
                ForEach(0..<engine.stepCount, id: \.self) { i in
                    Capsule()
                        .fill(i < engine.stepIndex ? lesson.tintColor
                              : (i == engine.stepIndex ? lesson.tintColor.opacity(0.5) : Color.gray.opacity(0.25)))
                        .frame(height: 8)
                }
            }
            .padding(.horizontal, 24)
        }
        .padding(.top, 8)
    }

    private func handle(_ event: TraceEvent) {
        switch event {
        case .progress:
            break
        case .stepCompleted:
            SoundPlayer.shared.stepComplete()
            Haptics.success()
        case .lessonCompleted:
            SoundPlayer.shared.celebrate()
            Haptics.celebrate()
            saveDrawing()
            withAnimation(.spring) { finished = true }
        }
    }

    /// Snapshot the finished drawing to the gallery and award stars/sticker.
    private func saveDrawing() {
        let size = canvasSize == .zero ? CGSize(width: 600, height: 800) : canvasSize
        let png = StrokeCanvas(strokes: strokes, sourceSize: size).pngData()
        if let png {
            modelContext.insert(SavedDrawing(lessonID: lesson.id,
                                             lessonTitle: lesson.title,
                                             stars: engine.earnedStars,
                                             imageData: png))
        }
        RewardState.current(in: modelContext).award(stars: engine.earnedStars, lessonID: lesson.id)
        try? modelContext.save()
    }

    private func restart() {
        strokes.removeAll()
        finished = false
        engine = TraceEngine(lesson: lesson, age: engine.age)
    }

    #if DEBUG
    /// Debug-only: simulate the child perfectly tracing every stroke, so the full
    /// complete → save → reward path can be exercised without GUI input. Waits for the
    /// canvas to lay out (so the engine has scaled guides) before running.
    private func debugRunTrace(retries: Int) {
        guard retries > 0 else { return }
        guard canvasSize != .zero, !engine.currentGuide.isEmpty else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { debugRunTrace(retries: retries - 1) }
            return
        }
        var safety = 0
        while !engine.isFinished && safety < 60 {
            let guide = engine.currentGuide
            if guide.isEmpty { break }
            strokes.append(Stroke(points: guide.map { StrokePoint(location: $0) },
                                  colorHex: color.hexString ?? "#378ADD", width: 16))
            guide.forEach { engine.ingest($0) }
            engine.commitStroke()
            if engine.isFinished { break }
            safety += 1
        }
        handle(.lessonCompleted)
    }
    #endif
}

/// Celebration shown when the drawing is complete: confetti, the finished icon, and the
/// child's earned stars popping in one at a time.
private struct CompletionOverlay: View {
    let stars: Int
    let symbol: String
    let tint: Color
    let onAgain: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var shownStars = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            CelebrationView()
            VStack(spacing: 20) {
                Image(systemName: symbol)
                    .font(.system(size: 80))
                    .foregroundStyle(tint)
                Text("You did it!")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: i < stars ? "star.fill" : "star")
                            .font(.system(size: 34))
                            .foregroundStyle(Color(hex: "#EF9F27")!)
                            .scaleEffect(i < shownStars ? 1 : 0.1)
                            .opacity(i < shownStars ? 1 : 0)
                    }
                }
                HStack(spacing: 14) {
                    Button(action: onAgain) {
                        Label("Again", systemImage: "arrow.counterclockwise")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 22).padding(.vertical, 12)
                            .background(tint.opacity(0.18), in: Capsule())
                    }
                    Button { dismiss() } label: {
                        Label("Done", systemImage: "checkmark")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 22).padding(.vertical, 12)
                            .background(Color.green.opacity(0.18), in: Capsule())
                    }
                }
                .tint(.primary)
            }
            .padding(36)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
        .onAppear(perform: popStarsIn)
    }

    /// Pop the earned stars in one at a time with a little haptic tick on each.
    private func popStarsIn() {
        for n in 1...max(stars, 1) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45 * Double(n)) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.5)) {
                    shownStars = n
                }
                Haptics.tap()
            }
        }
    }
}

#Preview {
    NavigationStack {
        LessonView(lesson: LessonLibrary.shared.lessons.first!)
    }
}
