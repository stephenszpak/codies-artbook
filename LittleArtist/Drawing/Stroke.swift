import SwiftUI

/// One sample along a stroke. `force` is 0 when the input device doesn't report
/// pressure (finger or a typical offbrand stylus); a real Apple Pencil fills it in.
struct StrokePoint: Equatable {
    var location: CGPoint
    var force: CGFloat = 0
}

/// A finished (or in-progress) line: the points the child drew plus how to paint it.
struct Stroke: Identifiable, Equatable {
    let id = UUID()
    var points: [StrokePoint]
    var colorHex: String
    var width: CGFloat

    var color: Color { Color(hex: colorHex) ?? .black }
}

/// The current pen: a crayon color and a base thickness. Pressure, when available,
/// scales the thickness — but it's never required, so finger and stylus both draw well.
struct Brush: Equatable {
    var colorHex: String
    var width: CGFloat

    init(color: Color = Palette.crayons[4], width: CGFloat = 14) {
        self.colorHex = color.hexString ?? "#378ADD"
        self.width = width
    }

    init(colorHex: String, width: CGFloat) {
        self.colorHex = colorHex
        self.width = width
    }

    var color: Color { Color(hex: colorHex) ?? .black }
}

extension Color {
    /// Best-effort "#RRGGBB" string for persisting a chosen crayon color.
    var hexString: String? {
        guard let c = UIColor(self).cgColor.components, c.count >= 3 else { return nil }
        let r = Int((c[0] * 255).rounded())
        let g = Int((c[1] * 255).rounded())
        let b = Int((c[2] * 255).rounded())
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}
