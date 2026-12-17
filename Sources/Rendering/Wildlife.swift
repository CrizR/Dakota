import AppKit

func mist(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> CGImage {
    let bitmap = CGContext(
        data: nil, width: 128, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    bitmap.scaleBy(x: 2, y: 1)
    let gradient = CGGradient(
        colorSpace: bitmap.colorSpace!,
        colorComponents: [r, g, b, 1, r, g, b, 0.65, r, g, b, 0], locations: [0, 0.48, 1], count: 3)!
    let center = CGPoint(x: 32, y: 32)
    bitmap.drawRadialGradient(
        gradient, startCenter: center, startRadius: 0, endCenter: center, endRadius: 32, options: [])
    return bitmap.makeImage()!
}

private let fog = mist(0.86, 0.93, 0.95)

extension Life {
    var deerPhase: Double { time * 0.54 }
    var hunt: Double { time.truncatingRemainder(dividingBy: 196) - 84 }
    var deerX: Double {
        let pasture = layout.center(.orchard) + layout.grove
        let range = min(76, layout.grove - layout.center(.orchard))
        let home = pasture + range * sin(deerPhase)
        let f = max(0, min(1, (hunt - 3.2) / 8, (24 - hunt) / 10))
        let position = home + Double(width) * 1.21 * f * f * (3 - 2 * f)
        guard visitor == .ufo else { return position }
        // Let the beam catch a deer mid-chase, then release it back onto its path.
        let u = min(1, visitorAge / 2, (15 - visitorAge) / 2)
        let target = Double(width) * 0.44 + 13 * sin(visitorAge * 0.62)
        return position + (target - position) * u * u * (3 - 2 * u)
    }
}

extension Art {
    func ridgeMist(_ life: Life, _ sky: Sky) {
        let w = Double(life.width * 2)
        let light = 1 - sky.night * 0.58
        c.interpolationQuality = .low
        let count = Int(w / 160)
        for i in 0..<count {
            let n = Double(i)
            let x = (w * (n + 0.5) / Double(count) + life.time * (7 + 3 * sin(n))).truncatingRemainder(dividingBy: w)
            let y = 72 + 13 * sin(n * 5 + life.time * 0.16)
            let fade = min(1, min(x, w - x) / 135) * light
            halo(fog, x, y, 272, 42, fade * (0.27 + 0.08 * sin(n + life.time * 0.32)))
            halo(fog, x + 26 * cos(n), y + 8, 156, 15, fade * 0.21)
        }
    }

    private func mistPosition(_ seed: Double, _ time: Double, width: Double) -> Double {
        (seed * 347 + time * (10 + 3 * sin(seed)) + 300).truncatingRemainder(dividingBy: width + 300) - 300
    }

    func valley(_ life: Life, sky: Sky, planting: Planting) {
        let w = Double(life.width * 2)
        let dawn = max(0, 1 - abs(sky.hour - sky.dawn) / 2.3)
        if dawn > 0 {
            c.interpolationQuality = .low
            for i in 0..<Int(w / 180) {
                let n = Double(i)
                let x = mistPosition(n, life.time, width: w)
                let edge = max(0, min(1, min(x, w - x - 250) / 120))
                c.setAlpha(edge * 0.35 * dawn)
                c.draw(fog, in: CGRect(x: x, y: 85 + 10 * cos(n + life.time * 0.28), width: 250, height: 40))
            }
            c.setAlpha(1)
        }
        let green = min(1, life.greenery * 3)
        let spring = sky.weight(.spring), summer = sky.weight(.summer)
        let autumn = sky.weight(.autumn), winter = sky.weight(.winter)
        for i in stride(from: 20, to: Int(w) - 20, by: 37) {
            let x = Double(i) + 12 * sin(Double(i))
            if !planting.open(x, margin: 5) { continue }
            let sway = life.wind(x) * 46
            let y = 124 + 5 * sin(x)
            c.setAlpha(green * (spring + summer))
            if spring + summer > 0 {
                shape(0x649248, x, 137, x + sway - 2, y, x + 2, 135, x + 6 + sway, y + 2, x + 3, 137)
            }
            if winter > 0 {
                c.setAlpha(green)
                let h = min(1, life.forestAge / 135) * 9 * winter
                oval(x - 33, 136 - h + sin(x) * 2, 68, h * 1.45, 0xddeff5, 0.93)
            }
            if autumn + spring > 0 {
                let petal = i % 2 == 0 ? 0xff9cb9 : 0xffedea
                let leaf = i % 2 == 0 ? 0xee5720 : gold
                let f = (life.time * (0.21 + 0.05 * sin(x)) + Double(i) * 0.618).truncatingRemainder(dividingBy: 1)
                let drift = 17 * sin(f * 8 + x) + sway * 5
                let width = (4 + 3 * autumn) * (0.35 + abs(cos(f * 13 + x)))
                c.setAlpha(green * (spring + autumn))
                oval(
                    x + drift, 47 + 85 * f + 4 * sin(x + f * 14), width, 3 + autumn, spring > 0 ? petal : leaf,
                    sin(f * .pi))
            }
            if spring > 0 {
                c.setAlpha(green * spring)
                let pink = i % 3 == 0
                sprite(.flower(pink), CGRect(x: x + sway - 4, y: y - 4, width: 11, height: 11)) { art in
                    for n in 0...4 {
                        art.oval(
                            x + sway + 3 * cos(Double(n) * 1.26), y + 3 * sin(Double(n) * 1.26), 3, 3,
                            pink ? 0xff95b9 : 0xfff5ee)
                    }
                    art.oval(x + sway, y, 3, 3, gold)
                }
            }
            if summer > 0 && i % 7 == 0 && sky.night < 1 {
                let t = life.time, wing = 1 + 4 * abs(sin(t * 17 + x))
                let px = x + 32 * sin(t * 0.94 + x), py = 94 + 15 * sin(t * 1.5 + x) + 5 * cos(t * 4 + x)
                c.setAlpha(green * summer * (1 - sky.night))
                let color = i % 2 == 0 ? 0xffc128 : 0x73ecff
                oval(px - wing, py, wing, 6, color)
                oval(px, py - 2, wing, 7, color)
                oval(px - 0.7, py, 1.5, 6, ink)
            }
        }
    }

    // Opposite legs plant in pairs. The stepping foot folds under the knee.
    func legs(
        _ phase: Double, pace: Double, hips: Double, height: Double, reach: Double,
        thickness: Double, far: Int, near: Int, paws: Int? = nil
    ) {
        for side in [-1.0, 1.0] {
            for end in [-1.0, 1.0] {
                let color = side < 0 ? far : near
                let hip = hips * end + side * thickness * 0.75
                let step = phase + (end * side < 0 ? Double.pi : 0) + (end < 0 ? 0.36 : 0)
                let lift = max(0, cos(step)) * pace
                let foot = hip + reach * sin(step) * pace
                let y = -lift * height * 0.37
                let knee = (hip + foot) / 2 + end * (height * 0.12 + reach * lift * 0.58)
                let bend = (y - height) * 0.5
                let r = thickness
                shape(
                    color, hip - r, -height, knee - r * 0.6, bend, foot - r * 0.52, y,
                    foot + r * 0.48, y, knee + r * 0.6, bend, hip + r, -height)
                oval(foot - r * 0.62, y - r, 1.94 * r, r, paws ?? color)
            }
        }
    }

    func woodlandDeer(_ life: Life) {
        let t = life.time
        let deer = life.deerX, hunt = life.hunt
        let flee = max(0, min(1, (hunt - 3.2) * 2, (11.2 - hunt) * 2))
        let direction = life.beam > 0.1 || flee > 0 ? 1 : (14...23.9).contains(hunt) ? -1 : cos(life.deerPhase)
        let alert = max(life.intensity, life.beam, flee, max(0, 1 - abs(life.position * 2 - deer) / 180))
        if (0...14).contains(hunt) && life.event != .wolf && life.visitor != .ufo {
            let gap = max(60, (deer + 70) * max(0, 1 - hunt / 4.8))
            let fade = min(1, (14 - hunt) * 0.42)
            c.saveGState()
            c.setAlpha(fade)
            runningWolf(deer - gap, jump: 0.38 * flee * pow(sin(t * 7), 2), caught: false)
            c.restoreGState()
        }
        c.saveGState()
        c.translateBy(x: deer, y: 136 - life.abduction * 104 - 12 * flee * pow(sin(t * 7), 2))
        c.scaleBy(x: 1 - life.abduction * 0.85, y: 1 - life.abduction * 0.85)
        if life.abduction > 0 { c.rotate(by: life.abduction * 0.38 * sin(t * 4)) }
        let walk = min(1, abs(direction) * 1.6) * (1 - life.beam)
        let stride = deer * (direction < 0 ? -1 : 1) / 6
        c.scaleBy(x: (direction < 0 ? -1 : 1) * (0.66 + 0.34 * min(1, abs(direction) * 6)), y: 1)
        oval(-19, -2, 38, 4, ink, 0.23 * (1 - life.beam))
        legs(
            stride, pace: walk, hips: 11, height: 20, reach: 7, thickness: 2.1, far: 0x694432, near: 0xbc7947,
            paws: umber)
        c.translateBy(x: 0, y: -1.6 * walk * pow(cos(stride), 2))
        oval(-17, -30, 35, 16, 0x99512f)
        oval(-17, -30, 32, 12, 0xc88146)
        shape(0xe7a96b, -15, -26, -11, -30, 4, -30, 12, -27, 3, -28, -8, -28)
        oval(-19, -27 - 5 * pow(max(0, sin(t * 5)), 4), 6, 9, cream)
        shape(0xffefcb, -13, -18, 14, -18, 9, -14, -8, -15)
        for i in 0...5 { oval(-10 + Double(i) * 3, -27 + Double(i % 2) * 3, 1.8, 1.5, cream) }
        c.translateBy(x: 13, y: -22)
        let graze = (1 - alert) * pow(1 - walk, 2)
        c.rotate(by: 1.91 * graze + 0.14 * sin(t * 4.4) + 0.13 * walk * sin(stride))
        shape(0xba7844, -6, -4, 4, -22, 9, -21, 4, 4)
        shape(0x8e513b, -6, -4, -1, -3, 5, -19, 4, -22)
        shape(0xe4aa66, 0, -13, 4, -22, 6, -18, 2, -10)
        oval(1, -28, 12, 10, 0xbf814f)
        oval(4, -28, 8, 3.5, 0xe7ad68)
        shape(0xd89660, 7, -26, 18, -20, 17, -17, 5, -19)
        let ear = 5 * pow(max(0, sin(t * 4)), 6)
        shape(0x8f543c, 3, -24, -4 - ear, -35 + ear, 6, -28, 11, -36, 9, -25)
        shape(0xffe8bc, 6, -19, 16, -18, 10, -16, 4, -6)
        shape(0xf1be89, 3, -26, -2 - ear, -33 + ear, 5, -28)
        oval(7, -26, 4, 4.4, 0xffdaa1)
        oval(8, -25, 2.8, 2.8, ink)
        oval(9.4, -24.6, 0.9, 0.9, 0xffffff)
        oval(16, -20, 3, 3, ink)
        c.restoreGState()
    }

    func wildlife(_ life: Life, _ planting: Planting) {
        let t = life.time, w = Double(life.width * 2)
        let alarm = life.intensity
        if life.visitor != .ufo || casting { woodlandDeer(life) }
        let range = w * 0.135
        let phase = t * min(1.1, 185 / range)
        let fox = w * 0.76 + range * sin(phase)
        let trot = fox * (cos(phase) < 0 ? -1 : 1) / 7.5
        let speed = min(1, abs(cos(phase)) * 1.4)
        c.saveGState()
        c.translateBy(x: fox, y: 136)
        c.scaleBy(x: (cos(phase) < 0 ? -1 : 1) * (0.63 + 0.37 * min(1, speed * 5)), y: 1)
        oval(-17, -2, 35, 4, ink, 0.25)
        legs(
            trot, pace: speed, hips: 8, height: 11, reach: 8, thickness: 2.6, far: 0x372631, near: 0x913d21, paws: umber
        )
        c.translateBy(x: 0, y: -2.4 * pow(cos(trot), 2) * speed)
        let tip = -13 + sin(t * 6) * 6 + sin(trot) * 2 * speed
        c.saveGState()
        c.translateBy(x: -8, y: -12)
        c.rotate(by: -(tip + 12) / 24)
        shape(0xac421e, 0, 3, -7, 6, -15, 6, -23, 3, -27, -2, -15, -5, -8, -4, 1, -1)
        shape(0xed772c, 0, 1, -10, 3, -21, 1, -23, -3, -11, -6, -6, -4, -7, -6)
        shape(0xffaa43, -19, -3, -13, -6, -7, -4, -10, -4, -5, -2, -15, -3)
        shape(0xffedcc, -16, -5, -27, -4, -24, -1, -28, -2, -22, 4, -15, 6, -18, 2, -15, 1, -19, -1)
        c.restoreGState()
        oval(-12, -18, 27, 12, 0xc15424)
        oval(-12, -18, 25, 9, 0xe87329)
        shape(0xffbd67, -10, -16, -5, -19, 8, -18, 10, -16, 0, -17)
        shape(0xffe5c3, -4, -8, 6, -8, 8, -13, 14, -10, 10, -5)
        c.translateBy(x: 9, y: -13)
        c.rotate(by: (1 - speed) * (0.45 + 0.28 * sin(t * 10)) - 0.08 * sin(trot) * speed)
        c.translateBy(x: -9, y: 13)
        shape(0xf67d2a, 6, -10, 6, -27, 14, -21, 20, -28, 19, -17, 26, -13, 13, -8)
        shape(0x613731, 6, -27, 11, -22, 7, -21, 6, -27)
        shape(0x613731, 16, -22, 20, -28, 19, -21)
        shape(0xffefcf, 8, -16, 14, -14, 24, -13, 14, -7, 13, -9, 10, -7)
        shape(0xffbd68, 8, -21, 13, -20, 18, -21, 20, -17, 13, -19)
        shape(0xa73821, 7, -21, 11, -18, 9, -17, 13, -14, 6, -16)
        shape(0xfcac7c, 7, -24, 10, -21, 8, -21)
        oval(15, -18, 3.1, 2.4, ink)
        oval(16.8, -17.8, 0.9, 0.9, cream)
        oval(24, -14, 3, 2, ink)
        c.restoreGState()

        for (i, burrow) in planting.burrows.enumerated() {
            let stride = min(26, w * 0.023, (burrow - 2 * (Double(life.creek) + life.layout.poolRadius) - 12) / 3)
            let n = Double(i), base = burrow - stride * 1.5
            let flee = max(alarm, max(0, 1 - abs(life.position * 2 - base) / 110))
            let cycle = (t * (1.6 + n * 0.13) + n * 2.3).truncatingRemainder(dividingBy: 8)
            let step = cycle.truncatingRemainder(dividingBy: 4)
            let fraction = step.truncatingRemainder(dividingBy: 1)
            let air = min(1, fraction / 0.68)
            let hop = step < 3 ? 4 * air * (1 - air) : 0
            let land = step < 3 && fraction > 0.68 ? max(0, sin((fraction - 0.68) * 10)) : 0
            let sign = cycle < 4 ? 1.0 : -1.0
            let offset = (min(3, floor(step) + air) - 1.5) * sign
            let hide = max(0, min(1, (cycle - 3) * 4, (4.5 - cycle) * 3))
            let x = (base + offset * stride + flee * 34) * (1 - hide) + burrow * hide
            oval(burrow - 11, 130, 22, 8, 0x493329)
            oval(burrow - 8, 132, 16, 5, ink)
            let jump = hop * (10 + flee * 7)
            let fur = i == 1 ? 0xe7ded1 : 0xb5997a
            c.saveGState()
            c.translateBy(x: x, y: 136)
            oval(-8, -2, 17, 4, ink, 0.26 - hop * 0.13)
            c.clip(to: CGRect(x: -32, y: -64, width: 64, height: 65))
            c.translateBy(x: 0, y: -jump + hide * 27)
            c.scaleBy(x: sign * (1 + hop * 0.19), y: 1 - 0.17 * land)
            c.rotate(by: hop * (air - 0.5) * 0.86)
            oval(-7, -10, 14, 10, i == 1 ? 0xb8aba7 : 0x916955)
            oval(-7, -11, 13, 9, fur)
            oval(-5, -10, 7, 3, i == 1 ? 0xfff5df : 0xdfba8a)
            oval(-6 - hop * 5, -3, 9, 3, fur)
            oval(3 + hop * 2, -3, 6, 3, fur)
            oval(2, -14, 9, 9, fur)
            let ear = 7 * hop + 2 * sin(t * 8 + n)
            shape(fur, 3, -12, 2 - ear, -22, 5 - ear, -23, 6, -13, 7 - ear, -21, 10 - ear, -21, 9, -11)
            shape(0xd98c82, 4, -14, 3 - ear, -21, 5 - ear, -19, 5, -14)
            oval(4, -10, 5, 3, 0xffe9c7, 0.71)
            oval(7, -12, 2.6, 2.6, ink)
            oval(8.4, -11.7, 0.85, 0.85, 0xffffff)
            oval(9, -10, 2.6, 2, 0xffe2cb)
            oval(-10, -7, 5, 5, 0xfff5e1)
            c.restoreGState()
        }
        let forage = t.truncatingRemainder(dividingBy: 54)
        if forage < 19 {
            c.saveGState()
            let walk = max(0, min(1, (forage - 1) / 6, (18 - forage) / 6))
            let start = life.layout.center(.orchard) * 2
            let end = life.layout.quarry * 2
            let x = start + (end - start) * walk
            let jump = walk > 0 && walk < 1 ? 6 * abs(sin(forage * 9)) : 0
            c.setAlpha(min(1, forage, 19 - forage))
            c.translateBy(x: x, y: 136 - jump)
            if forage > 10 { c.scaleBy(x: -1, y: 1) }
            oval(-17, -21 + 2 * sin(t * 8), 11, 18, 0x8b4629)
            oval(-14, -15, 14, 13, 0xc66b31)
            shape(0xe39753, -15, -9, -16, -17, -12, -19, -13, -15, -9, -17, -10, -12)
            oval(-7, -11, 14, 11, 0xaa562b)
            oval(-2, -9, 7, 8, cream)
            oval(0, -16, 11, 10, 0xd87932)
            oval(1, -20, 4, 7, 0x944827)
            oval(5, -12, 6, 4, 0xffdf9d)
            oval(7, -14, 2.4, 2.4, ink)
            oval(8, -14, 1, 1, cream)
            if forage > 8 { oval(5, -9, 7, 7, honey); oval(5, -10, 7, 3, bark) }
            c.restoreGState()
            if forage <= 8 { oval(end + 5, 130, 7, 7, honey) }
        }
    }

    func weather(_ life: Life, _ sky: Sky) {
        let s = life.cloudTime, w = Double(life.width * 2)
        let house = Double(life.cabin * 2 + 42)
        c.setShouldAntialias(true)
        c.interpolationQuality = .low
        for i in 0..<Int(w / 8) {
            let n = Double(i)
            let x = (n * 79.3 + 55 * (1 + sin(n * 13)) + s * (180 + 35 * sin(n))).truncatingRemainder(dividingBy: w)
            let rain = life.front(x / w, rain: true)
            guard rain > 0 else { continue }
            let f = (n * 0.617 + s * (2.1 + 0.42 * cos(n * 5))).truncatingRemainder(dividingBy: 1)
            let top = life.cloudBase(x) + 6 * cos(n)
            let edge = min(1, max(0, (min(x, w - x) - 65) / 95))
            let a = rain * edge
            c.setAlpha(0.74 * a * min(1, f * 5, (1 - f) * 6))
            if sky.weight(.winter) > 0.5 {
                oval(x, top + f * (136 - top), 3, 4, 0xe1f7ff)
            } else if f < 0.86 {
                let length = 11 + 6 * cos(n)
                let y = top + f / 0.86 * (135 - length - top)
                let drift = length * (0.43 + 0.17 * sin(x / 154 - s * 2))
                shape(i % 3 == 0 ? 0xf1fbff : 0x9ac6e1, x, y, x + drift, y + length, x + drift + 1.4, y + length)
            } else {
                let u = (f - 0.86) / 0.14
                let y = 135 - 18 * u * (1 - u)
                oval(x - 9 * u, 134, 18 * u, 1.5, 0xd7edff, 0.72)
                oval(x - 6 * u, y, 2, 2, 0xc4e9ff)
                oval(x + 7 * u, y, 2, 2, 0xc4e9ff)
            }
        }
        c.setAlpha(1)
        for i in 0..<Int(w / 70) {
            let n = Double(i), u = (s * 0.73 + n * 0.618).truncatingRemainder(dividingBy: 1)
            let x = (w - 120) * (n * 0.387).truncatingRemainder(dividingBy: 1) + 60 + 160 * (u - 0.5)
            let y = 112 + 16 * sin(n * 4 + u * 6) - 23 * sin(u * .pi)
            let a = life.front(x / w) * sin(u * .pi)
            guard a > 0 && x > 34 && x < w - 34 else { continue }
            c.setAlpha(a)
            if sky.weight(.winter) > 0.5 {
                halo(fog, x, 125, 68, 16, a * 0.45)
            } else {
                let tip = sin(u * 21 + n) * 5
                shape(i % 2 == 0 ? 0xa55c36 : 0xc1a94e, x - 6, y + tip, x, y - 2, x + 6, y - tip, x, y + 2)
            }
        }
        c.setAlpha(1)
        let flash = life.showering ? (s - 11) / 0.65 : (s - 5.4) / 0.38
        if (0...1).contains(flash) {
            let x = life.showering ? w * 0.74 : house + 24
            let a = sin(flash * .pi)
            halo(fog, x, 37, 263, 85, a * 0.54)
            halo(fog, x - 19, 74, 35, 109, a * 0.6)
            halo(fog, x - 10, 5, min(400, w * 0.47), 164, a * 0.38)
            halo(fog, x - 24, 72, 124, 109, a * 0.43)
            halo(fog, x - 22, 135, 162, 13, a * 0.61)
            halo(fog, x - 20, 54, 65, 83, a * 0.75)
            c.saveGState()
            c.translateBy(x: x, y: 21)
            c.setAlpha(a)
            shape(0xb2ceff, -11, 15, 4, 19, 9, 28, 23, 31, 8, 30, 2, 21, -13, 17)
            shape(0xc5dcff, -17, 30, -32, 32, -45, 44, -33, 30, -15, 28)
            shape(0xa2c7ff, 9, 29, 20, 38, 30, 38, 41, 48, 30, 39, 18, 39)
            shape(0xeffaff, -37, 36, -44, 36, -55, 47, -45, 35, -37, 35)
            shape(0xf4fcff, 3, 0, -12, 14, -5, 14, -19, 28, -10, 26, -27, 49, -15, 30, -25, 32, -11, 17, -18, 18)
            c.restoreGState()
        }
        if life.showering { return }
        for i in 0..<44 {
            let n = Double(i), age = s - 5.7 - n * 0.086
            if age < 0 || age > 1.8 { continue }
            c.saveGState()
            let start = 68 + n * 1.25
            let landing = (82 + sqrt(82 * 82 + 372 * (132 - start))) / 186
            let flight = min(age, landing)
            c.setAlpha(min(1, (1.8 - age) * 3))
            c.translateBy(
                x: house + sin(n * 13) * 30 + flight * (90 + sin(n) * 70),
                y: start - flight * 82 + flight * flight * 93)
            c.rotate(by: flight * (n.truncatingRemainder(dividingBy: 8) + 1))
            if i % 3 == 0 {
                shape(0x55332e, -6, -4, 5, -3, 7, 3, -3, 4)
                shape(0xb35637, -6, -4, 5, -3, 4, 1, -4, 3)
            } else {
                box(-8, -2, 16, 4, cedar)
                box(-8, -2, 16, 1, honey)
                box(4, 0, 2, 2, umber)
            }
            c.restoreGState()
        }
    }
}

extension Art {
    func nest(_ age: Double) {
        let t = max(0, age - 14).truncatingRemainder(dividingBy: 48)
        let f = min(1, 0.25 + t / 8)
        shape(bark, -13, 0, 11, -2, 6, 5, -10, 5)
        for i in 0..<Int(f * 9) {
            let x = Double(i * 2 - 10)
            shape(i % 2 == 0 ? honey : cedar, x, -3, x + 6, 3, x + 2, 3)
        }
        for i in 0..<2 where t > 9 && t < 40 {
            let n = Double(i)
            let flight = max(0, t - 35 - n)
            let x = n * 7 - 5 + flight * flight * 10
            let y = -5 - abs(sin(t * 6 + n)) * 2 - flight * 11
            oval(x - 2, y, 6, 6, t < 21 ? 0xadd5d7 : gold)
            if t > 21 {
                oval(x + 1, y + 1, 2, 2, ink)
                shape(0xf78c30, x + 3, y + 2, x + 6, y + 2, x + 3, y + 4)
                if flight > 0 { oval(x - 7, y + sin(t * 22) * 5, 8, 4, 0x9d6441) }
            }
        }
        let trip = t.truncatingRemainder(dividingBy: 12)
        let distance = max(0, abs(trip - 6) - 2)
        let x = 7 + distance * distance * 18, y = -10 - 10 * distance
        c.translateBy(x: x, y: y)
        if trip > 6 { c.scaleBy(x: -1, y: 1) }
        let flap = min(1, distance) * sin(t * 22) * 8
        oval(-3, -4, 12, 9, 0xc75934)
        oval(-5, -8, 8, 8, 0x334c64)
        oval(-3, -6, 2, 2, cream)
        shape(gold, -5, -6, -10, -4, -5, -3)
        shape(0x33566e, 2, -4, 14, flap - 6, 8, 1, 1, 2)
        if t < 9 && trip < 5 { shape(honey, -14, -7, -7, -4, -2, -1, -8, -2) }
    }
}
