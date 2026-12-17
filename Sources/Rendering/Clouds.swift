import AppKit

// Integrate the clouds once. Animation only composites the resulting light and storm views.
private struct Cloud {
    let fair: CGImage
    let storm: CGImage

    init(seed: UInt64) {
        let w = 256, h = 88, depth = 64
        var state = seed
        func random(_ scale: Double) -> Double {
            state = state &* 6364136223846793005 &+ 1
            return Double(state >> 32) / 4294967296 * scale
        }
        var vapor = [Float](repeating: 0, count: w * h * depth)
        func extent(_ center: Double, _ radius: Double, _ size: Int) -> Range<Int> {
            (Int(center - radius)..<Int(center + radius + 1)).clamped(to: 0..<size)
        }
        func puff(_ x: Double, _ y: Double, _ z: Double, _ rx: Double, _ ry: Double, _ rz: Double) {
            for j in extent(y, ry, h) {
                let dy = (Double(j) - y) / ry
                for i in extent(x, rx, w) {
                    let dx = (Double(i) - x) / rx
                    let d = 1 - dx * dx - dy * dy
                    if d <= 0 { continue }
                    let row = (j * w + i) * depth
                    for k in extent(z, rz, depth) {
                        let dz = (Double(k) - z) / rz
                        let index = row + k
                        vapor[index] = max(vapor[index], Float(d - dz * dz))
                    }
                }
            }
        }
        puff(128, 63, 33, 120, 10, 23)
        for _ in 0..<48 {
            let r = 3 + random(9)
            puff(19 + random(218), 58 + random(16), 22 + random(20), r * 1.9, r, r)
        }
        let peak = 78 + random(98)
        for i in 0...10 {
            let x = 28 + Double(i) * 20 + random(8)
            let r = 7 + random(10) + max(0, 1 - abs(x - peak) / 73) * 22
            let y = 73 - r, z = 24 + random(16)
            puff(x, y, z, r * 1.04, r, r * 0.82)
            for _ in 0..<36 {
                let a = random(2 * .pi), b = random(.pi)
                let size = 2 + random(r * 0.39)
                puff(
                    x + r * cos(a) * sin(b), y + r * 0.86 * sin(a) * sin(b), z + r * 0.74 * cos(b), size * 1.3, size,
                    size)
            }
        }

        func bitmap() -> CGContext {
            CGContext(
                data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue)!
        }
        let sun = bitmap(), rain = bitmap()
        var light = [Float](repeating: 1, count: w * depth)
        for y in 0..<h {
            // Trace sunlight from the upper left through the previous slice of vapor.
            for x in (0..<w).reversed() {
                var transmission: Float = 1, brightness: Float = 0
                let edge = min(1, Float(min(x, w - 1 - x, y, h - 1 - y)) / 12)
                for z in 0..<depth {
                    let i = x * depth + z
                    let density = vapor[y * w * depth + i] * edge
                    let incident = x == 0 || z == 0 ? 1 : 0.7 * light[i - depth] + 0.3 * light[i - depth - 1]
                    light[i] = incident * (1 - 0.14 * density)
                    brightness += transmission * 0.18 * density * incident
                    transmission *= 1 - 0.18 * density
                }
                let alpha = (1 - transmission) * edge
                guard alpha > 0 else { continue }
                let lit = min(alpha, brightness * 1.08 * edge)
                let offset = ((h - 1 - y) * w + x) * 4
                let day = sun.data!.assumingMemoryBound(to: UInt8.self) + offset
                let dark = rain.data!.assumingMemoryBound(to: UInt8.self) + offset
                day[0] = UInt8(109 * alpha + 146 * lit)
                day[1] = UInt8(138 * alpha + 111 * lit)
                day[2] = UInt8(176 * alpha + 59 * lit)
                dark[0] = UInt8(26 * alpha + 110 * lit)
                dark[1] = UInt8(42 * alpha + 116 * lit)
                dark[2] = UInt8(67 * alpha + 112 * lit)
                day[3] = UInt8(255 * alpha)
                dark[3] = day[3]
            }
        }
        fair = sun.makeImage()!
        storm = rain.makeImage()!
    }
}

private let clouds = (1...5).map { Cloud(seed: UInt64($0) * 731) }

extension Art {
    func cloudsOverValley(_ life: Life, distant: Bool, night: Double = 0, shadow: (offset: Double, sun: Double)? = nil)
    {
        let w = Double(life.width * 2)
        let count = max(2, Int(w / (distant ? 385 : 570)))
        let gap = w / Double(count)
        c.interpolationQuality = .low
        for i in 0..<count {
            let n = Double(i) + (distant ? 0 : 11)
            let speed = distant ? 5.4 : 12.5
            let x = (gap * (Double(i) + 0.5 + 0.24 * cos(n * 4)) + life.time * speed).truncatingRemainder(dividingBy: w)
            let width = (distant ? 206.0 : 252.0) + 45 * cos(n * 3)
            let y = (distant ? -22.0 : 31.0) + 7 * sin(n * 4 + life.time * 0.21)
            let height = (distant ? 48.0 : 42.0) + 10 * cos(n * 5 + life.time * 0.15)
            let edge = min(1, min(x, w - x) / (width * 0.56))
            if let shadow {
                halo(cloudShade, x + shadow.offset, y + 47, width * 1.3, height * 2.2, edge * shadow.sun * 0.34)
                continue
            }
            let opacity = edge * (distant ? 0.82 : 0.46) * (1 - life.front(x / w))
            guard opacity > 0 else { continue }
            let cloud = clouds[Int(n) % clouds.count]
            let rect = CGRect(x: x - width / 2, y: y, width: width, height: height)
            if night < 1 {
                c.setAlpha(opacity * (1 - night))
                c.draw(cloud.fair, in: rect)
            }
            if night > 0 {
                c.setAlpha(opacity * night * 0.72)
                c.draw(cloud.storm, in: rect)
            }
        }
        c.setAlpha(1)
    }

    func thunderheads(_ life: Life) {
        let w = Double(life.width * 2), t = life.cloudTime
        for layer in 0...1 {
            let near = layer == 1
            let step = near ? 156.0 : 120.0
            let count = Int(w / step) + 4
            let span = Double(count) * step
            for i in 0..<count {
                let n = Double(i + layer * 7)
                let x = (Double(i) * step + t * (near ? 49 : 27)).truncatingRemainder(dividingBy: span) - 200
                let width = 295 + 38 * sin(n * 8)
                let edge = max(0, min(1, min(x, w - x) / (width * 0.48)))
                let alpha = edge * life.front(x / w)
                guard alpha > 0 else { continue }
                let h = (near ? 70.0 : 57.0) + 17 * cos(n * 5 + t * 0.5)
                let y = life.cloudBase(x) - h * (near ? 0.6 : 0.82) + 5 * sin(n * 5.3 + t * 0.7)
                if near { halo(cloudShade, x, y + h * 0.55, width, h * 1.5, alpha * 0.42) }
                c.setAlpha(alpha * (near ? 0.77 : 0.92))
                c.draw(clouds[Int(n) % clouds.count].storm, in: CGRect(x: x - width / 2, y: y, width: width, height: h))
            }
        }
        c.setAlpha(1)
    }
}
