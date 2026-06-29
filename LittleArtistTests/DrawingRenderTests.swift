import XCTest
import UIKit
@testable import LittleArtist

/// Verifies the drawing layer actually paints ink (the `paint`/`draw` path), without
/// needing to simulate touches in a UI test.
@MainActor
final class DrawingRenderTests: XCTestCase {

    func testCommittedStrokeRendersColoredPixels() {
        let size = CGSize(width: 100, height: 100)
        let view = DrawingUIView(frame: CGRect(origin: .zero, size: size))
        view.backgroundColor = .white
        // A thick horizontal red line across the middle.
        view.committed = [
            Stroke(points: [StrokePoint(location: CGPoint(x: 5, y: 50)),
                            StrokePoint(location: CGPoint(x: 95, y: 50))],
                   colorHex: "#E24B4A", width: 20)
        ]

        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in view.layer.render(in: ctx.cgContext) }

        let center = color(of: image, atX: 50, y: 50)
        XCTAssertGreaterThan(center.r, 0.5, "expected red ink at the center of the stroke")
        XCTAssertLessThan(center.g, 0.5)
        XCTAssertLessThan(center.b, 0.5)

        let corner = color(of: image, atX: 5, y: 5)
        XCTAssertGreaterThan(corner.r, 0.9, "corner should remain white background")
        XCTAssertGreaterThan(corner.g, 0.9)
        XCTAssertGreaterThan(corner.b, 0.9)
    }

    private func color(of image: UIImage, atX x: Int, y: Int) -> (r: CGFloat, g: CGFloat, b: CGFloat) {
        let cg = image.cgImage!
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * cg.width
        var data = [UInt8](repeating: 0, count: bytesPerRow * cg.height)
        let space = CGColorSpaceCreateDeviceRGB()
        let ctx = CGContext(data: &data, width: cg.width, height: cg.height,
                            bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: space,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        let scale = Int(image.scale)
        let px = x * scale
        let py = y * scale
        let offset = py * bytesPerRow + px * bytesPerPixel
        return (CGFloat(data[offset]) / 255, CGFloat(data[offset + 1]) / 255, CGFloat(data[offset + 2]) / 255)
    }
}
