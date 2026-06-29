import SwiftUI

/// Confetti rain shown over the completion overlay: bright crayon-colored shapes that
/// fall from the top of the screen, drift, spin, and fade. Pure SwiftUI, no assets.
struct CelebrationView: View {
    var pieceCount = 80

    @State private var animate = false

    private struct Piece: Identifiable {
        let id = UUID()
        let color: Color
        let startXRatio: CGFloat   // 0...1 across the width
        let drift: CGFloat
        let rotation: Double
        let size: CGFloat
        let delay: Double
        let isCircle: Bool
    }

    private let pieces: [Piece]

    init(pieceCount: Int = 80) {
        self.pieceCount = pieceCount
        self.pieces = (0..<pieceCount).map { _ in
            Piece(color: Palette.crayons.randomElement() ?? .red,
                  startXRatio: .random(in: 0...1),
                  drift: .random(in: -50...50),
                  rotation: .random(in: 180...1080),
                  size: .random(in: 9...17),
                  delay: .random(in: 0...0.6),
                  isCircle: Bool.random())
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(pieces) { piece in
                    PieceView(piece: piece, animate: animate, canvas: geo.size)
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            // Defer one runloop hop so the initial (pre-animation) frame paints first,
            // guaranteeing the fall actually animates rather than snapping to the end.
            DispatchQueue.main.async { animate = true }
        }
    }

    private struct PieceView: View {
        let piece: Piece
        let animate: Bool
        let canvas: CGSize

        var body: some View {
            let x = canvas.width * piece.startXRatio + (animate ? piece.drift : 0)
            let y = animate ? canvas.height + 40 : -40
            return shape
                .foregroundStyle(piece.color)
                .frame(width: piece.size, height: piece.size * (piece.isCircle ? 1 : 1.6))
                .rotationEffect(.degrees(animate ? piece.rotation : 0))
                .position(x: x, y: y)
                .opacity(animate ? 0 : 1)
                .animation(.easeOut(duration: 2.0).delay(piece.delay), value: animate)
        }

        @ViewBuilder
        private var shape: some View {
            if piece.isCircle {
                Circle()
            } else {
                RoundedRectangle(cornerRadius: 2)
            }
        }
    }
}

#Preview {
    ZStack {
        Color.black.opacity(0.3)
        CelebrationView()
    }
}
