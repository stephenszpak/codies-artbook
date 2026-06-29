import SwiftUI

/// A "grown-ups only" gate shown before settings. A young child can't get past it because
/// it requires a deliberate press-and-hold — easy for an adult, unlikely for a toddler
/// mashing the screen. No reading required to be blocked; reading required to pass.
struct ParentGate<Content: View>: View {
    @ViewBuilder var content: () -> Content

    @State private var unlocked = Self.debugStartsUnlocked
    @State private var holdProgress: CGFloat = 0

    /// `-skipGate` is honored only in debug builds (screenshot harness). In release the
    /// gate can never be bypassed by a launch argument — this compiles to `false`.
    private static var debugStartsUnlocked: Bool {
        #if DEBUG
        return CommandLine.arguments.contains("-skipGate")
        #else
        return false
        #endif
    }
    @State private var unlockWork: DispatchWorkItem?

    var body: some View {
        if unlocked {
            content()
        } else {
            gate
        }
    }

    private var gate: some View {
        VStack(spacing: 24) {
            Image(systemName: "lock.fill")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
            Text("Grown-ups only")
                .font(.system(size: 26, weight: .bold, design: .rounded))
            Text("Press and hold the button to continue")
                .font(.system(size: 17))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            ZStack {
                Circle()
                    .stroke(.gray.opacity(0.2), lineWidth: 8)
                Circle()
                    .trim(from: 0, to: holdProgress)
                    .stroke(Color(hex: "#1D9E75")!, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: "hand.tap.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(Color(hex: "#1D9E75")!)
            }
            .frame(width: 110, height: 110)
            .contentShape(Circle())
            .gesture(holdGesture)
            .accessibilityLabel("Press and hold to unlock settings")
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.paper.ignoresSafeArea())
    }

    private var holdGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { _ in
                guard unlockWork == nil else { return }   // already holding
                withAnimation(.linear(duration: 1.5)) { holdProgress = 1 }
                let work = DispatchWorkItem {
                    Haptics.success()
                    unlocked = true
                }
                unlockWork = work
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5, execute: work)
            }
            .onEnded { _ in
                unlockWork?.cancel()
                unlockWork = nil
                withAnimation(.easeOut(duration: 0.2)) { holdProgress = 0 }
            }
    }
}
