import SwiftUI

/// Kid-friendly crayon colors used both for the drawing palette and UI accents.
/// Bright, high-contrast, and named so lessons/JSON can reference them by hex.
enum Palette {
    static let crayons: [Color] = [
        Color(hex: "#E24B4A")!,  // red
        Color(hex: "#EF9F27")!,  // orange
        Color(hex: "#F2C400")!,  // yellow
        Color(hex: "#1D9E75")!,  // green
        Color(hex: "#378ADD")!,  // blue
        Color(hex: "#7F77DD")!,  // purple
        Color(hex: "#D4537E")!,  // pink
        Color(hex: "#7A4B2B")!,  // brown
        Color(hex: "#2C2C2A")!,  // black
    ]

    /// Soft page background behind the canvas.
    static let paper = Color(hex: "#F7F5EE")!
    /// Color of the dashed guide line.
    static let guide = Color(hex: "#B4B2A9")!
}

extension Color {
    /// Parse a "#RRGGBB" (or "RRGGBB") hex string. Returns nil if malformed.
    init?(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespaces)
        if s.hasPrefix("#") { s.removeFirst() }
        guard s.count == 6, let value = UInt32(s, radix: 16) else { return nil }
        self.init(
            .sRGB,
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255,
            opacity: 1
        )
    }
}
