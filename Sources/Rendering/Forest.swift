import AppKit

private let glow = mist(1, 0.31, 0.04)
private let steamMist = mist(0.8, 0.94, 1)
private let soot = mist(0.23, 0.20, 0.22)

extension Art {
    // Stagger new stands along the meadow and keep the summits and cabin open.
    func woodland(_ life: Life, _ planting: Planting) {
        let w = Double(life.width * 2)
        c.setAlpha(casting ? 0.27 : 0.8)
        for x in planting.pines {
            let n = Double(Int(x))
            let age = life.forestAge - 4 - 108 * (1 + cos(n * 7.2))
            if age <= 0 { continue }
            let peak = min(abs(x - w * 0.185), abs(x - w * 0.433), abs(x - w * 0.841))
            let h = min(54 + 33 * sin(n) + 16 * cos(n * 4), 44 + peak * 0.56) * min(1, age / 47)
            c.saveGState()
            c.translateBy(x: x, y: 136)
            c.concatenate(CGAffineTransform(a: 1, b: 0, c: -life.wind(x), d: 1, tx: 0, ty: 0))
            c.scaleBy(x: h / 100, y: h / 100)
            let variant = Int(n) % 9
            sprite(.pine(variant), CGRect(x: -24, y: -100, width: 48, height: 100)) {
                $0.pineTree(variant, sprites?.snow ?? 0)
            }
            c.restoreGState()
        }
        c.setAlpha(1)
    }

    func pineTree(_ i: Int, _ snow: Double) {
        let h = 100.0, x = 0.0, n = Double(i)
        shape(0x48352c, x - 1.6, 0, x, -h, x + 1.6, 0)
        let edge = max(-1, min(1, -sunSide * 6))
        for j in 0...5 {
            let f = Double(j) * 0.119
            let y = -h * (1 - f), center = x
            let r = h * (0.075 + f * 0.19) * (1 + 0.11 * sin(n + Double(j) * 4.3))
            let b = y + h * 0.28
            let d = h * 0.035
            shape(
                0x143e38, center, y, center - r * 0.62, b - 3 * d, center - r * 0.41, b - 3.4 * d,
                center - r, b, center - r * 0.48, b - d, center - r * 0.65, b + d,
                center, b - 1.6 * d, center + r * 0.78, b + d, center + r * 0.56, b - d, center + r, b,
                center + r * 0.47, b - 3.2 * d, center + r * 0.72, b - 2.7 * d)
            c.setAlpha(0.38 + 0.48 * abs(sunSide))
            let lit = edge * r
            shape(
                i % 3 == 0 ? 0x819c58 : 0x548765, center, y, center + lit * 0.66, b - 3 * d,
                center + lit * 0.4, b - 3.6 * d, center + lit, b, center + lit * 0.37, b - 2 * d,
                center + lit * 0.51, b - d, center, b - 2.8 * d)
            for side in [-1.0, 1.0] {
                let tip = side * r
                c.setAlpha(0.53 - 0.33 * side * sunSide)
                shape(0x77a465, x, y + 4, tip * 0.86, b - 5, tip * 0.42, b - 9, tip * 0.61, b - 6, x, b - 14)
                shape(0x062d31, x, b - 12, tip * 0.83, b, tip * 0.44, b - 1, tip * 0.53, b + 2, x, b - 6)
            }
            c.setAlpha(0.8)
            if snow > 0 && j % 2 == 0 {
                c.setAlpha(0.8 * snow)
                shape(
                    0xcce4eb, center, y, center - r, b, center - r * 0.37, b - 0.09 * h,
                    center, b - 0.13 * h, center + r * 0.63, b - 0.04 * h, center + r * 0.46, b - 0.15 * h)
                c.setAlpha(0.8)
            }
        }
    }

    func ashes(_ life: Life, _ planting: Planting) {
        let w = Double(life.width * 2)
        let scar = life.scar
        guard scar != nil || life.greenery < 1 else { return }
        c.setAlpha(scar == nil ? 1 - life.greenery : 1)
        let left = (scar?.lowerBound ?? 0) * w, right = (scar?.upperBound ?? 1) * w
        for x in stride(from: ceil(left / 9) * 9, to: right, by: 9) {
            let y = 130 + 2 * cos(x) + sin(x / 21)
            oval(x - 8, y, 20, 10, 0x302c32, 0.86)
            oval(x - 7, y + 3, 6 + 4 * sin(x), 1.3, 0x958481, 0.49)
            oval(x - 3, y + 6, 5, 1.8, 0x66524b, 0.62)
        }
        for x in planting.trees {
            let h = 13 + 9 * sin(x)
            if let scar, !scar.contains(x / w) { continue }
            shape(0x352d2c, x - 4, 137, x - 2, 137 - h, x + 2, 140 - h, x + 4, 137)
            shape(0x363139, x - 1, 135, x - 8, 132 - h, x, 130)
            shape(0x6b5347, x - 2, 137 - h, x + 2, 140 - h, x + 1, 135)
            oval(x - 12, 135, 25, 4, 0x332d2d, 0.6)
        }
        c.setAlpha(1)
    }

    func flame(_ x: Double, _ base: Double, _ h: Double, _ radius: Double, _ lean: Double, _ curl: Double) {
        for (scale, color) in [(1.0, 0xc63411), (0.76, 0xff7018), (0.49, 0xffc33a), (0.24, 0xfff5bb)] {
            let r = radius * sqrt(scale), y = base - h * scale
            let tip = x + lean * scale + curl * (1 - scale), wave = curl * scale
            fill(color)
            c.move(to: CGPoint(x: x - r, y: base))
            c.addCurve(
                to: CGPoint(x: tip, y: y), control1: CGPoint(x: x - r * 1.4 + wave, y: base - h * scale * 0.45),
                control2: CGPoint(x: tip - r - wave, y: y + h * scale * 0.37))
            c.addCurve(
                to: CGPoint(x: x + r, y: base), control1: CGPoint(x: tip + wave * 0.4, y: y + h * scale * 0.32),
                control2: CGPoint(x: x + r * 1.7 + wave, y: base - h * scale * 0.4))
            c.addQuadCurve(to: CGPoint(x: x - r, y: base), control: CGPoint(x: x, y: base + r * 0.58))
            c.fillPath()
        }
    }

    func wildfire(_ life: Life) {
        guard let fire = life.fire else { return }
        let w = Double(life.width * 2), t = life.eventTime
        let wet = max(0, min(1, (t - fire.impact) * 2.6))
        let origin = fire.origin * w
        c.saveGState()
        defer { c.restoreGState() }
        c.interpolationQuality = .low
        // Overlapping patches catch at different times, leaving embers behind the front.
        for layer in 0...1 {
            for i in -Int(origin / 12)...Int((w - origin) / 12) {
                let n = Double(i), x = origin + 12 * n + 4 * sin(n * 37)
                if abs(x - Double(life.creek * 2)) < life.layout.poolRadius * 2 { continue }
                let distance = abs(x - origin)
                let age = t - fire.arrival(x / w) + min(1, distance / 120) * (0.46 * sin(n * 0.41) + 0.24 * sin(n * 31))
                guard age > 0, age < 6.8 else { continue }
                let duration =
                    2.1 + 0.93 * cos(n * 0.79) + 0.38 * sin(n * 2.77) + max(0, fire.gust - fire.arrival(x / w))
                let heat = max(0, min(1, age * 2.3, (duration - age) * 0.85, (14.85 - t) * 1.4))
                let fuel = max(0.16, 0.78 + 0.28 * sin(n * 0.45) + 0.32 * sin(n * 1.32))
                let edge = max(0, min(1, min(x, w - x) / 65))
                let amount = heat * fuel * edge * (1 - wet * max(fire.saved ? 1 : 0, 1 - distance / 108))
                let f = (t * (0.71 + 0.18 * sin(n * 4)) + abs(n * 0.618)).truncatingRemainder(dividingBy: 1)
                let wind = fire.wind * (0.6 + 0.25 * sin(t * 3 - x / 70))
                if layer == 0 {
                    if i % 2 == 0 {
                        let a = edge * max(0, min(1, age, (duration + 1.4 - age) * 0.55, 15 - t))
                        let size = 24 + f * 54
                        let steam = wet > 0 && distance < 95
                        let smoke = steam ? steamMist : soot
                        halo(
                            smoke, x + wind * 53 * f + sin(n + t * 4) * 6, 111 - f * 70, size * 1.32, size,
                            a * sin(f * .pi) * 0.37)
                        if i % 6 == 0 {
                            halo(
                                smoke, x + wind * 88 * f, 94 - f * 94, 89 + 65 * f, 51 + 58 * f, a * sin(f * .pi) * 0.53
                            )
                            halo(glow, x + wind * 19, 97, 142, 102, amount * 0.32)
                        }
                        halo(glow, x, 121 - 16 * fuel, 64 + fuel * 13, 42 + fuel * 37, amount * 0.36)
                        halo(amberLight, x, 135, 86, 14, amount * 0.67)
                    }
                    continue
                }
                if amount > 0 {
                    let flicker = 0.74 + 0.14 * sin(t * 14 + n * 7) + 0.12 * cos(t * 9 - x / 23)
                    let h = (43 + 19 * cos(n * 5) + 12 * sin(x / 38)) * flicker * amount
                    let lean = h * (wind * 0.36 + 0.18 * sin(t * 8 + n))
                    c.setAlpha(min(1, amount * 2))
                    flame(x, 135 + 2 * sin(n), h, 7 + 2 * cos(n * 8), lean, 8 * sin(n + t * 11))
                    if h > 22 && i % 3 == 0 {
                        let size = (1 - f) * 5
                        let px = x + lean * (0.6 + f) + 6 * sin(f * 6 + n), py = 135 - h * (0.6 + f * 0.7)
                        shape(0xff9a22, px - size, py, px + wind * 9, py - size * 3, px + size, py, px, py + size)
                    }
                    flame(x + 6, 135, h * (0.54 + 0.33 * sin(n + t * 10)), 5, lean * 0.46, 4 * cos(t * 15 + x))
                }
                c.setAlpha(1)
                let ember =
                    edge * max(0, min(1, age, (duration + 1.6 - age) * 0.65, 15 - t))
                    * (1 - wet * (distance < 90 ? 1 : 0))
                oval(x - 5, 134, 9, 2, 0xff6226, ember * (0.6 + 0.3 * sin(t * 13 + n)))
                let spark = x + wind * f * 61 + sin(n + f * 9) * 6, rise = 128 - f * (86 + 21 * cos(n))
                let light = ember * sin(f * .pi)
                oval(spark - 2, rise - 1, 6, 8, 0xff5623, light * 0.26)
                oval(spark, rise, 2.1, 3.7, 0xffda86, light)
            }
        }
    }

    func bucket(_ life: Life, lift: Double) {
        guard let fire = life.fire, !life.angry else { return }
        let age = life.eventTime - (fire.thrown ?? .infinity)
        let direction = life.left ? -1.0 : 1.0
        let scoop = sin(min(1, fire.filling / 0.48) * .pi)
        c.saveGState()
        c.translateBy(x: life.position * 2 + direction * 16, y: 123 + scoop * 5 - 2 * lift)
        c.scaleBy(x: direction, y: 1)
        c.rotate(by: age < 0 ? 0.12 * sin(life.time * 12) : 1.7 * sin(min(1, age / 0.84) * .pi))
        oval(-6, -6, 12, 12, ink)
        oval(-4, -4, 8, 8, 0xa7bfbc)
        shape(ink, -9, -2, 9, -2, 6, 13, -6, 13)
        shape(0x82a7b5, -7, 0, 7, 0, 5, 11, -5, 11)
        box(-4, 1, 3, 9, 0xd6e4db)
        oval(-8, -3, 16, 5, fire.full && age < 0.15 ? 0x57e4ff : 0x364f66)
        c.restoreGState()
        guard (0...1.1).contains(age) else { return }
        let start = life.position * 2 + direction * 19
        for i in 0..<36 {
            let n = Double(i), f = (age - n * 0.004) / 0.46
            guard f >= 0 && f <= 1.65 else { continue }
            let x = start + (fire.origin * Double(life.width * 2) - start + sin(n * 4) * 21) * f
            let y =
                f < 1
                ? 119 + 12 * f - (34 + 12 * sin(n)) * 4 * f * (1 - f) : 131 - (15 + 12 * cos(n)) * sin((f - 1) * 4.8)
            let alpha = min(1, 2.4 - f * 1.45)
            oval(x, y, 5, 4, 0x4abfe4, alpha)
            oval(x + 1, y, 3, 2, 0xedffff, alpha)
        }
    }

    func wolf(_ life: Life) {
        let t = life.eventTime
        guard t < 11 else { return }
        let mirrored = life.position < Double(life.width) / 2
        let target = 2 * (mirrored ? Double(life.width) - life.position : life.position)
        let contact = target - 23
        let x =
            t < 5.5
            ? -40 + (contact + 40) * t / 5.5 : contact + (Double(life.width * 2) - contact + 40) * (t - 5.5) / 5.5
        let jump = max(0, 1 - pow((t - 5.5) * 1.9, 2))
        c.saveGState()
        defer { c.restoreGState() }
        c.setShouldAntialias(true)
        if mirrored {
            c.translateBy(x: Double(life.width * 2), y: 0)
            c.scaleBy(x: -1, y: 1)
        }
        if !casting {
            let landing = t - 5.91
            if (0...0.63).contains(landing) {
                let u = landing / 0.63
                for i in 0..<12 {
                    let n = Double(i)
                    let dx = contact + 45 + (sin(n * 5) * 44 - 14) * u
                    oval(dx, 134 - (16 + 13 * cos(n)) * 4 * u * (1 - u), 4, 3, 0xe6d9b2, 1 - u)
                }
            }
        }
        runningWolf(x, jump: jump, caught: life.caught)
    }

    func runningWolf(_ x: Double, jump: Double, caught: Bool) {
        let stride = x / 9
        c.translateBy(x: x, y: 136)
        if !casting { oval(-16, -2, 34, 4, ink, 0.28 * (1 - jump)) }
        c.translateBy(x: 0, y: -18 * jump)
        c.scaleBy(x: 0.58, y: 0.58)
        for side in [-1.0, 1] {
            for end in [-1.0, 1] {
                let phase = stride + 0.6 * side + 0.88 * end
                let hip = 16 * end, knee = hip + end * 7 + 8 * sin(phase)
                let paw = hip + 17 * sin(phase) * (1 - jump) + end * 19 * jump
                let y = -10 * max(0, cos(phase)) - jump * 5
                let fur = side < 0 ? 0x253344 : 0x738696
                shape(fur, hip - 6, -23, knee - 3, -10, paw - 2, y, paw + 2, y, knee + 3, -10, hip + 6, -23)
                oval(paw - 2, y - 4, 9, 4, 0x283141)
            }
        }
        c.translateBy(x: 0, y: -3 * pow(cos(stride), 2))
        let tail = -23 + 6 * sin(stride)
        shape(0x293547, -17, -28, -36, tail, -55, tail + 10, -43, tail + 14, -33, tail + 12, -17, -15)
        shape(0x84939d, -19, -30, -36, tail, -48, tail + 8, -33, tail + 5, -17, -20)
        oval(-25, -35, 52, 24, 0x394a5c)
        shape(0x64798a, -25, -27, -13, -36, 7, -33, 21, -45, 18, -19, 5, -24, -15, -22)
        shape(0xbac9cd, -22, -30, -14, -36, 7, -35, 13, -41, 10, -31, -10, -33)
        shape(0xd6dcd7, -9, -16, 7, -18, 14, -32, 31, -30, 22, -12, 18, -17, 15, -9, 8, -14)
        shape(0x8296a2, -22, -29, -16, -32, -10, -22, -14, -24, -15, -15)
        shape(0x596e81, 12, -39, 3, -32, 9, -33, 2, -27, 12, -30)
        c.translateBy(x: 13, y: -31)
        c.rotate(by: 0.085 * sin(stride) - 0.16 * jump)
        c.translateBy(x: -13, y: 31)
        shape(
            0x2c3749, 4, -27, 13, -43, 14, -55, 23, -46, 30, -54, 33, -38, 46, -32, 38, -27, 23, -29, 13, -22, 15, -29)
        shape(0x899bad, 12, -33, 18, -44, 27, -43, 33, -39, 21, -39)
        shape(0xc5836b, 16, -51, 21, -45, 17, -43)
        shape(0xe6e3d5, 18, -38, 31, -34, 41, -32, 38, -27, 24, -28)
        shape(0xadc1ca, 8, -32, 16, -38, 10, -30, 17, -32, 12, -25)
        shape(0x53697c, 19, -43, 31, -45, 34, -38, 29, -41, 24, -38)
        shape(0xf5ead1, 25, -41, 31, -42, 32, -41, 27, -40)
        oval(27, -40, 6, 4, ink)
        oval(28, -40, 4, 3, 0xffc551)
        oval(30, -40, 1.6, 2, 0xfffbdd)
        oval(41, -34, 6, 5, ink)
        if caught {
            c.translateBy(x: 41, y: -28)
            c.rotate(by: 0.25 * sin(stride))
            c.scaleBy(x: 1.34, y: 1.34)
            shape(0x972d29, -3, -1, 4, -1, 10, 10, 3, 8, 2, 14, -4, 11)
            shape(0xe54a28, -3, -1, 3, 0, 2, 12, -2, 9)
            box(-3, 0, 6, 3, 0xff883c)
        }
    }
}
