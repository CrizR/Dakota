import AppKit

// Keep one lighting state per scene. Moving parts stay outside the cached artwork.
final class Sprites {
    enum Key: Hashable {
        case grove, pine(Int), orchard(Int), cabin(Int), structure(Site, Int)
        case details(Site), scaffold(Int), yard(Project), flower(Bool), pool, stones, relative(Int)
    }
    var images = [Key: CGImage]()
    var side = 0.0, snow = 0.0
    private var season: Season?
    private var dark = false
    private var width = 0

    func prepare(_ sky: Sky, _ sun: Double, width: Int) {
        let side = (sun * 48).rounded() / 48
        let snow = (sky.weight(.winter) * 48).rounded() / 48
        if snow != self.snow || side != self.side || season != sky.season || dark != (sky.night > 0.5)
            || self.width != width
        {
            images.removeAll(keepingCapacity: true)
            self.snow = snow
            self.side = side
            season = sky.season
            dark = sky.night > 0.5
            self.width = width
        }
    }
}

extension Art {
    func sprite(_ key: Sprites.Key, _ frame: CGRect, pixels: Bool = false, paint: (Art) -> Void) {
        guard let sprites else { paint(self); return }
        let quality = c.interpolationQuality
        let magnified = pixels && abs(c.ctm.a) > 1.5
        if magnified { c.interpolationQuality = .none }
        defer { if magnified { c.interpolationQuality = quality } }
        if let image = sprites.images[key] { c.draw(image, in: frame); return }
        guard
            let bitmap = CGContext(
                data: nil, width: Int(frame.width), height: Int(frame.height), bitsPerComponent: 8,
                bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { paint(self); return }
        bitmap.translateBy(x: -frame.minX, y: -frame.minY)
        bitmap.setShouldAntialias(!pixels)
        paint(Art(c: bitmap, sunSide: sprites.side))
        guard let image = bitmap.makeImage() else { paint(self); return }
        sprites.images[key] = image
        c.draw(image, in: frame)
    }
}
