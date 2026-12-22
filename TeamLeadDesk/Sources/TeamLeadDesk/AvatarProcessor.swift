import AppKit
import Foundation

enum AvatarProcessor {
    static let side: Int = 512

    /// Загружает изображение из файла, обрезает его по центру до квадрата
    /// и сохраняет компактный JPEG ровно 512×512 пикселей для профиля.
    static func load(from url: URL) -> Data? {
        guard let image = NSImage(contentsOf: url),
              image.size.width > 0,
              image.size.height > 0 else {
            return nil
        }

        let pixelSide = side
        let targetSide = CGFloat(pixelSide)
        let scale = max(targetSide / image.size.width, targetSide / image.size.height)
        let scaledSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let origin = CGPoint(
            x: (targetSide - scaledSize.width) / 2,
            y: (targetSide - scaledSize.height) / 2
        )

        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: pixelSide,
            pixelsHigh: pixelSide,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ),
        let context = NSGraphicsContext(bitmapImageRep: bitmap) else {
            return nil
        }

        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = context
        context.imageInterpolation = .high
        NSColor.white.setFill()
        NSBezierPath(rect: NSRect(x: 0, y: 0, width: targetSide, height: targetSide)).fill()
        image.draw(
            in: CGRect(origin: origin, size: scaledSize),
            from: .zero,
            operation: .copy,
            fraction: 1
        )
        context.flushGraphics()
        NSGraphicsContext.restoreGraphicsState()

        return bitmap.representation(
            using: .jpeg,
            properties: [.compressionFactor: 0.84]
        )
    }
}
