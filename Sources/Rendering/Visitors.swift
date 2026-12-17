import AppKit

private let mistStag = mist(0.58, 1, 0.89)

// Each arrival slows to a stop before the guest continues across the meadow.
private func approach(_ elapsed: Double) -> Double {
    let u = min(1, max(0, elapsed / 5))
    return u * (1 + u - u * u)
}

extension Art {
    func visitor(_ guest: Visit, _ life: Life, _ sky: Sky) {
        let t = life.visitorAge, w = Double(life.width * 2)
        let arrival = approach(t), departure = 1 - approach(guest.duration - t)
        let pace = max(0, min(1, (abs(t - 7.5) - 2.5) * 2))
        let pantry = guest == .angler ? life.creek * 2 : life.width - 158
        let x: Double
        switch guest {
        case .aurora, .eclipse: return  // Drawn behind the mountains in heavens.
        case .ufo, .meteor, .giantFish:
            if casting { return }
            x = guest == .ufo ? life.deerX : guest == .meteor ? w * 0.554 : Double(life.creek * 2)
        case .bigfoot: x = -50 + (w + 100) * t / guest.duration
        case .bear, .angler: x = Double(pantry + 10) * (arrival - departure) - 50
        case .stranger, .stag, .trader:
            let stop = w * (guest == .stag ? 0.69 : guest == .trader ? 0.59 : 0.64)
            x = stop + (w + 70 - stop) * (1 - arrival) - (stop + 70) * departure
        }
        c.saveGState()
        c.setShouldAntialias(true)
        c.interpolationQuality = .low
        if !casting {
            switch guest {
            case .bigfoot, .bear, .angler, .stag, .stranger, .trader:
                let light = guest == .stag ? mistStag : guest == .stranger ? amberLight : cloudShade
                halo(light, x, 134, 99, 13, life.visitorFade * 0.44)
                if pace > 0 && guest != .stranger {
                    for i in 0..<6 {
                        let n = Double(i), f = (t * 1.8 + n / 6).truncatingRemainder(dividingBy: 1)
                        let dx = (guest == .bear || guest == .angler || guest == .bigfoot ? -1.0 : 1.0) * f * 28
                        oval(
                            x + dx + 12 * cos(n * 7), 134 - 8 * f, 2.4, 1.7,
                            sky.season == .winter ? 0xeafaff : 0xceac72,
                            life.visitorFade * pace * sin(f * .pi) * 0.68)
                    }
                }
            default: break
            }
        }
        c.setAlpha(life.visitorFade)
        if guest == .bear && t <= 7 { basket(pantry, 133) }
        // Shade just the visitor, keeping the terrain and projected shadow untouched.
        let shaded = !casting && guest != .meteor && guest != .ufo
        let rect = CGRect(x: x - 109, y: -16, width: 218, height: 158)
        if shaded {
            c.beginTransparencyLayer(in: rect, auxiliaryInfo: nil)
            c.saveGState()
        }
        defer {
            if shaded {
                c.restoreGState()
                c.setBlendMode(.sourceAtop)
                let shade = sky.night + 0.5 * life.front(x / w)
                let luminous = guest == .stranger || guest == .stag
                halo(cloudShade, x, 146, 330, 147, luminous ? 0.13 : 0.25 + 0.26 * shade)
                halo(sky.night > 0.5 ? mistStag : amberLight, x - 25 * sunSide, 64, 145, 95, 0.13 + 0.13 * sky.warmth)
                halo(cloudShade, x + 38 * sunSide, 112, 85, 96, 0.29 * abs(sunSide))
                if life.front(x / w) > 0 { halo(mistStag, x, 64, 122, 74, life.front(x / w) * 0.16) }
                c.endTransparencyLayer()
            }
            c.restoreGState()
        }
        switch guest {
        case .bigfoot: bigfoot(x, t)
        case .stranger: stranger(x, t, pace)
        case .giantFish: leapingTrout(x, t)
        case .stag: whiteStag(x, t, pace, life)
        case .meteor: meteor(x, t, w, life)
        case .bear, .angler: bear(x, t, pace, guest)
        case .ufo: saucer(x, t, w, life)
        case .trader: merchant(x, t, pace)
        case .aurora, .eclipse: break
        }
    }

    private func bigfoot(_ x: Double, _ t: Double) {
        c.translateBy(x: x, y: 136)
        let gait = x / 17
        if !casting { oval(-24, -4, 50, 7, ink, 0.32) }
        for side in [-1.0, 1] {
            let knee = 9 * side + 6 * cos(gait)
            let step = 17 * side * sin(gait), lift = -13 * max(0, side * cos(gait))
            let fur = side < 0 ? 0x342433 : 0x684033
            shape(fur, -11, -34, knee - 7, -17, step - 6, lift, step + 5, lift, knee + 7, -19, 10, -36)
            shape(0x392532, knee - 6, -24, knee + 3, -19, step + 1, lift - 3, step - 6, lift - 3)
            oval(step - 7, lift - 7, 21, 7, 0x362230)
            oval(step + 2, lift - 6, 11, 4, 0xad7250)
        }
        c.translateBy(x: 0, y: -3 * pow(cos(gait), 2))
        c.rotate(by: 0.05 * sin(gait))
        let swing = 22 * sin(gait)
        shape(0x352332, 6, -64, 20, -57, 21 - swing, -27, 13 - swing, -19, 7 - swing, -24)
        oval(8 - swing, -29, 14, 15, 0x523139)
        oval(-20, -70, 37, 47, 0x4a3031)
        shape(0x80503a, -16, -62, 2, -76, 15, -66, 19, -52, 14, -55, 10, -33, 6, -39, -1, -29, -10, -39)
        shape(0xb37448, -5, -67, 9, -69, 16, -58, 10, -61, 11, -54, 5, -59, 2, -51)
        for i in 0..<18 {
            let n = Double(i), px = 9 * sin(n * 7), py = -61 + 25 * abs(cos(n * 11))
            shape(i % 2 == 0 ? 0x653831 : 0x9c5c39, px, py, px + 3, py + 1, px + 2, py + 6)
        }
        c.saveGState()
        c.translateBy(x: 3, y: -70)
        c.rotate(by: 0.13 * sin(gait) - 0.34 * max(0, 1 - abs(t - 7.5)))
        c.translateBy(x: -3, y: 70)
        oval(-8, -88, 25, 27, 0x402b30)
        shape(0x966047, -10, -72, -6, -84, 1, -90, 0, -86, 9, -89, 16, -82, 6, -83)
        oval(1, -82, 17, 14, 0xc28254)
        oval(3, -80, 15, 6, 0x382332)
        oval(6, -78, 3, 2, cream)
        oval(14, -78, 3, 2, cream)
        oval(6, -75, 15, 10, 0xc38b60)
        oval(10, -76, 10, 5, ink)
        oval(9, -69, 8, 1.6, 0x482936)
        oval(0, -77, 4, 6, 0x804634)
        shape(0xdd9759, 1, -82, 13, -85, 17, -81, 7, -82)
        c.restoreGState()
        c.translateBy(x: -7, y: -59)
        let wave = max(0, 1 - abs(t - 7.5) / 1.4)
        c.rotate(by: 0.73 * sin(gait) * (1 - wave) + wave * (2.65 + 0.25 * sin(t * 12)))
        oval(-11, -10, 20, 44, 0x553532)
        shape(0x905438, -13, 7, -10, -6, -3, -10, 5, -7, -5, -3, -8, 18, -10, 14, -13, 25)
        oval(-9, 28, 17, 15, 0x97654a)
        for j in 0..<4 { oval(Double(j * 4 - 9), 38, 3.5, 7, 0xb37a52) }
    }

    private func stranger(_ x: Double, _ t: Double, _ pace: Double) {
        c.translateBy(x: x, y: 136)
        c.scaleBy(x: -1, y: 1)
        if !casting { oval(-22, -3, 42, 6, ink, 0.34) }
        let gait = -x / 7, lift = 9 * pow(max(0, 1 - abs(t - 7.5) / 2), 2)
        legs(gait, pace: pace, hips: 4, height: 18, reach: 6, thickness: 3, far: ink, near: umber)
        c.translateBy(x: 0, y: sin(t * 4) - 1.5 * pace * pow(cos(gait), 2))
        let hem = -23 + 3 * sin(t * 4)
        shape(0x231f36, hem, -4, -8, -36, 2, -58, 13, -38, 9, -27, 15, -7, 1, -4, -12, -6)
        shape(0x5e5376, hem, -5, -4, -43, 2, -27, -11, -6, -11, -17)
        shape(0x9082a2, hem, -5, -5, -40, -9, -23)
        shape(0x403755, -7, -7, 4, -31, 7, -6, 0, -11)
        shape(0x726189, -9, -34, -5, -48, 2, -58, 12, -48, 16, -32, 7, -25)
        oval(-3, -46, 16, 18, 0x151525)
        for dx in [3.0, 9] { oval(dx, -38, 2, 3, 0xffebac) }
        shape(0xab623c, -7, -31, 7, -28, 14, -32, 8, -24, -5, -27)
        oval(4, -29, 4, 4, gold)
        shape(0xcf975c, hem, -5, -8, -8, 1, -7, 15, -9, 15, -7, 1, -5, -9, -6)
        shape(0xa88683, -8, -36, -6, -49, 2, -57, 10, -49, 3, -53, -3, -48)
        shape(0x43314d, -5, -43, 1, -50, 14, -42, 6, -45, -2, -43)
        for i in 0..<4 { oval(Double(9 + i), Double(-22 + i * 4), 2, 2, 0xe7ac61) }
        c.translateBy(x: 0, y: -lift)
        let lamp = 21 + 3 * sin(t * 4)
        shape(0x453451, 1, -24, lamp, -26, lamp, -20, 10, -15)
        oval(lamp - 4, -26, 6, 6, honey)
        if !casting {
            halo(amberLight, lamp, -13, 57 + 2 * lift, 56, 0.72 + 0.09 * sin(t * 13))
            for i in 0..<5 {
                let n = Double(i), angle = n * 4 + t * 2
                oval(lamp + 13 * sin(angle), -15 + 10 * cos(angle * 2), 2.5, 2.5, cream, 0.55 + 0.4 * sin(angle))
            }
            halo(amberLight, lamp, lift - 2, 45, 8, 0.63)
        }
        c.translateBy(x: lamp, y: -21)
        c.rotate(by: 0.21 * cos(t * 4))
        shape(ink, 0, -2, -6, 5, -5, 16, 5, 16, 6, 5)
        box(-3, 5, 7, 9, 0xf28e27)
        box(-2, 6, 4, 7, cream)
        box(-6, 4, 12, 2, honey)
        box(-5, 13, 10, 2, 0xb2733d)
        shape(cream, -2, 12, 1, 6 + sin(t * 15), 3, 12)
    }

    private func leapingTrout(_ x: Double, _ t: Double) {
        let leap = max(0, min(1, (t - 4) / 4.8))
        let angle = leap * .pi
        let swim = max(0, 1 - t / 4) - max(0, (t - 8.8) / 6.2)
        let center = x + 62 * (leap - 0.5) + 54 * swim
        let y = 188 - 144 * 4 * leap * (1 - leap)
        let submerged = max(0, min(1, (y - 102) / 40))
        oval(center - 23, 117, 46, 9, 0x173f50, 0.5 * submerged)
        for i in 0..<3 {
            let age = (t * 0.64 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
            let r = 3 + age * 22
            oval(center - r, 121 - age * 4, 2 * r, 8 * age, 0xc6ffff, (1 - age) * submerged)
            oval(center - r + 1, 122 - age * 4, 2 * r - 2, 6 * age, 0x3a7884, (1 - age) * submerged)
        }
        if swim != 0 {
            let tip = 105 + 4 * sin(t * 4)
            c.setAlpha(min(1, abs(swim) * 6))
            shape(0x163c4a, center - 11, 120, center - 3, tip, center + 6, tip - 1, center + 11, 120)
            shape(0x508576, center - 9, 119, center - 3, tip + 1, center + 3, tip + 1, center + 1, tip + 4)
            oval(center - 16, 118, 32, 4, 0x96e2da, 0.78)
            for i in 1...4 {
                let dx = Double(i) * 5
                oval(center + dx, 118 + 4 * cos(t * 5 + dx), 4, 2, 0xe0ffff, 1 - dx / 24)
            }
            c.setAlpha(1)
        }
        splash(x - 32, t - 4.1, 1)
        splash(x + 32, t - 8.1, 1.18)
        guard leap > 0 && leap < 1 else { return }
        c.clip(to: CGRect(x: x - 106, y: -10, width: 212, height: 132))
        c.translateBy(x: center, y: y)
        c.rotate(by: (angle - .pi / 2) * 0.91)
        trout(2.26, t)
    }

    private func whiteStag(_ x: Double, _ t: Double, _ pace: Double, _ life: Life) {
        c.translateBy(x: x, y: 136)
        c.scaleBy(x: -1, y: 1)
        if !casting {
            halo(mistStag, 0, -34, 190, 142, life.visitorFade * 0.6)
            for i in 0...13 {
                let n = Double(i)
                oval(69 * sin(n * 5 + t * 0.4), -41 + 36 * cos(n * 3 + t), 3, 3, cream, 0.55 + 0.45 * sin(t * 3 + n))
            }
        }
        if !casting { oval(-25, -3, 49, 6, ink, 0.27) }
        legs(
            -x / 9, pace: pace, hips: 14, height: 26, reach: 8, thickness: 2.6, far: 0x83acb6, near: 0xe2eddf,
            paws: 0x58464c)
        c.translateBy(x: 0, y: 0.7 * sin(3 * t) - 2 * pace * pow(cos(x / 9), 2))
        oval(-23, -37, 46, 19, 0xaacac9)
        oval(-23, -37, 44, 15, 0xf6f4db)
        shape(0xfffff0, -21, -33, -29, -41, -26, -32, -19, -27, -11, -35, 14, -33, 18, -37, -16, -37)
        for i in 0..<5 { oval(Double(i * 5 - 16), Double(i % 2 * 3 - 31), 2, 2, 0xd8ad69) }
        oval(-20, -33, 12, 14, 0xf9f9df)
        shape(0x91b8be, -19, -33, -12, -30, -9, -24, -13, -26, -15, -23)
        if !casting {
            for i in 0..<8 {
                let n = Double(i), a = (n * 0.618 + t * 0.4).truncatingRemainder(dividingBy: 1)
                let px = 56 * sin(n * 4.9 + t * 0.4), py = -5 - 95 * a
                let r = 4 * pow(sin(a * .pi), 4)
                shape(
                    0xfff4bd, px - r, py, px - 0.8, py - 0.8, px, py - r * 1.6, px + 0.8, py - 0.8, px + r, py, px,
                    py + r)
            }
        }
        c.translateBy(x: 17, y: -29)
        c.rotate(by: 0.11 * sin(t * 2) + max(0, 1 - abs(t - 7)) * 0.68)
        shape(0xb3d4cf, -9, -3, 4, -29, 12, -32, 7, 0, 0, 8)
        shape(0xfffbe7, -8, -6, 4, -29, 11, -30, 4, -4, 2, -8, -1, -2)
        if !casting {
            halo(amberLight, 9, -48, 72, 56, 0.38 + 0.13 * sin(t * 3))
            halo(mistStag, 0, -8, 51, 47, 0.3)
        }
        for side in [-1.0, 1] {
            c.saveGState()
            c.translateBy(x: 8, y: -32)
            c.scaleBy(x: side, y: 1)
            shape(0xd69244, 0, 3, 12, -10, 16, -30, 16, -11, 8, -2)
            shape(0xffdb83, 1, 1, 13, -12, 16, -30, 15, -11, 7, -3)
            shape(cream, 12, -10, 23, -18, 26, -26, 25, -17, 13, -7)
            shape(cream, 14, -15, 7, -29, 15, -19)
            shape(cream, 6, -4, 4, -17, 9, -7)
            oval(14, -31, 4, 4, 0xfff5bc)
            shape(0xefedda, 0, 3, 14, -5, 11, 2, 3, 6)
            c.restoreGState()
        }
        oval(2, -34, 14, 14, 0xfffbed)
        oval(9, -29, 14, 8, 0xe8dec5)
        oval(19, -27, 5, 4, ink)
        oval(11, -31, 3.6, 3.6, pine)
        oval(12, -31, 1.6, 1.6, cream)
        shape(0xaecac7, 4, -25, 10, -21, 6, -20, 3, -10)
        oval(14, -23, 6, 1.3, 0x93795c)
    }

    private func meteor(_ x: Double, _ t: Double, _ w: Double, _ life: Life) {
        let y = 127.0, d = max(0, 1 - t / 3)
        let px = x + min(300, w * 0.38) * d, py = y - 115 * d
        if d > 0 {
            let reach = min(122, w * 0.12) * min(1, t / 1.1)
            c.saveGState()
            c.translateBy(x: px, y: py)
            c.rotate(by: -atan2(115, min(300, w * 0.38)))
            for i in (1...12).reversed() {
                let u = Double(i) / 12
                halo(amberLight, reach * u, 0, 43, 32 - 20 * u, life.visitorFade * (1 - u) * 0.51)
                oval(reach * u, 9 * sin(17 * u + t * 9), 4, 2, 0xffeb85, life.visitorFade * (1 - u))
            }
            c.setAlpha(life.visitorFade)
            for i in -3...3 {
                let n = Double(i), twist = n * 2.5 + 3 * sin(t * 11 + n * 2)
                let length = reach * (1 - abs(n) * 0.16 + 0.09 * cos(t * 8 + n))
                shape(
                    abs(i) > 1 ? 0xef5620 : 0xffb02c, 0, n * 2 - 4, length * 0.37, twist - 2, length, twist, 0,
                    n * 2 + 3)
            }
            shape(0xfff9ba, -5, -6, reach * 0.6, 0, 0, 6)
            c.restoreGState()
        } else {
            let a = min(1, t - 3)
            let wave = 16 + 128 * a
            halo(amberLight, x, 116, 220, 92, pow(1 - a, 3))
            oval(x - wave, 126 - 7 * a, wave * 2, 16 * a, 0xffce7b, (1 - a) * 0.69)
            oval(x - wave + 3, 128 - 7 * a, wave * 2 - 6, 13 * a, 0x693f37, (1 - a) * 0.67)
            oval(x - 25, y + 2, 50, 9, ink, 0.75)
            oval(x - 19, y + 3, 38, 5, 0xff7523, 0.8 - a * 0.42)
            for i in 0..<20 {
                let n = Double(i)
                oval(
                    x + sin(n * 27) * a * 75, y - 60 * 4 * a * (1 - a) * abs(sin(n)), 4, 4, i % 3 == 0 ? bark : gold,
                    1 - a)
            }
            for i in 0..<10 {
                let n = Double(i), u = (t * 0.42 + n * 0.61).truncatingRemainder(dividingBy: 1)
                let heat = max(0, min(1, (13 - t) / 6)) * sin(u * .pi)
                halo(cloudShade, x + u * (18 + 8 * cos(n)), 115 - u * 55, 16 + 22 * u, 18 + 25 * u, heat * 0.49)
                oval(x + 15 * sin(t + n), 115 - u * 34, 2, 3, gold, heat)
            }
            c.setAlpha(life.visitorFade)
            for i in -4...4 {
                let n = Double(i), dx = n * 6
                oval(x + dx - 4, 130 + 3 * sin(n * 5), 7, 4, 0x563c37)
                oval(x + dx - 3, 130 + 3 * sin(n * 5), 5, 2, 0xf48a35, max(0, 1 - t / 12))
            }
        }
        if t > 5 {
            let growth = min(1, (t - 5) / 3)
            halo(mistStag, x, 121, 72, 61, growth * life.visitorFade * (0.49 + 0.11 * sin(t * 4)))
            c.setAlpha(life.visitorFade)
            for i in -2...2 {
                let dx = Double(i) * 7, height = growth * (32 - 7 * abs(Double(i)))
                let tip = x + dx * 1.57
                shape(
                    0x275a72, x + dx - 5, 133, tip - 4, 133 - height * 0.72, tip, 133 - height, tip + 4,
                    133 - height * 0.72, x + dx + 5, 133)
                shape(0x63c6ca, x + dx, 131, tip - 4, 133 - height * 0.72, tip, 133 - height)
                shape(0xa9ffed, x + dx, 132, tip, 133 - height, tip + 1, 134 - height * 0.74)
                oval(tip - 1, 132 - height, 2, 3, 0xd8fff5, growth * (0.6 + 0.4 * sin(t * 4 + dx)))
            }
        }
        let heat = life.visitorFade * max(0, 1 - t / 10)
        halo(amberLight, px, py, 79, 64, heat)
        c.setAlpha(life.visitorFade)
        c.translateBy(x: px, y: py)
        c.rotate(by: min(t, 3) * 4)
        shape(ink, -10, -2, -6, -9, 2, -10, 10, -4, 8, 6, 1, 10, -8, 6)
        shape(0x80605b, -10, -2, -6, -9, 2, -10, 9, -4, 1, -1, -5, 4)
        shape(0x494154, 9, -4, 8, 6, 1, 8, 1, -1)
        oval(-6, -6, 6, 5, umber)
        oval(-5, -5, 5, 4, 0xff9137, heat)
        oval(2, 1, 3, 4, 0xffca49, heat)
        c.setAlpha(heat)
        shape(0xffdf7e, -8, -6, -2, -2, 0, 3, 5, 6, -2, 4, -3, -1)
        shape(0xff7430, 0, 3, 2, -3, 9, -4, 3, -1)
    }

    private func bear(_ x: Double, _ t: Double, _ pace: Double, _ guest: Visit) {
        c.translateBy(x: x, y: 136)
        let turn = cos(.pi * min(1, max(0, t - 8)))
        let gait = (t > 8 ? -x : x) / 12
        let dip = pow(max(0, cos(min(1, abs(t - 7)) * .pi / 2)), 2)
        if !casting { oval(-34, -4, 71, 7, ink, 0.32) }
        if guest == .angler && !casting { splash(40, t - 6.8, 0.72, base: -15) }
        c.scaleBy(x: 0.7 + 0.3 * abs(turn), y: 1)
        if turn < 0 { c.scaleBy(x: -1, y: 1) }
        legs(gait, pace: pace, hips: 16, height: 24, reach: 13, thickness: 7, far: ink, near: 0x5c3732, paws: 0x322532)
        c.translateBy(x: 0, y: sin(t * 4) - 3 * pace * pow(cos(gait), 2))
        let facing = abs(turn)
        oval(-35, -36, 11, 10, 0x512f28, facing)
        oval(-32, -47, 64, 38, 0x482930)
        oval(-31, -46, 53, 29, 0x70402e)
        oval(1, -52, 27, 36, 0x754131)
        shape(0x945437, -31, -32, -26, -42, -16, -47, 1, -46, 10, -52, 22, -50, 7, -44, -3, -35, -5, -40, -21, -39)
        shape(0xbe7845, -26, -41, -16, -47, 2, -46, 13, -52, 23, -49, 14, -49, 4, -43, -14, -44)
        oval(-27, -29, 17, 18, 0x63362d)
        shape(0x492d30, 5, -38, 15, -42, 24, -29, 18, -10, 14, -15, 11, -8)
        for i in 0..<24 {
            let n = Double(i), px = -23 + 39 * abs(sin(n * 4.8)), py = -42 + 17 * abs(cos(2.8 * n))
            shape(i % 2 == 0 ? 0x804731 : 0x61352e, px, py, px + 3, py - 2, px + 1, py + 3)
        }
        if guest == .angler && t < 8 {
            let paw = max(0, 1 - abs(t - 6.8) / 0.85)
            oval(12 + 12 * paw, -30 + 7 * paw, 14, 17, 0x633730)
            oval(12 + 19 * paw, -16 - 4 * paw, 12, 10, 0x422332)
        }
        c.translateBy(x: 21 * facing, y: -35 + (guest == .angler ? 11 : 17) * dip)

        for i in [-1.0, 1.0] {
            oval(i * 10 - 4, -19, 11, 11, 0x492a2b)
            oval(i * 10 - 2, -17, 6, 7, 0xb46c45)
        }
        oval(-12, -15, 31, 29, 0x623928)
        shape(0x965737, -10, -7, -4, -14, 8, -16, 16, -11, 7, -11, 4, -7, -4, -10)
        oval(-10, -10, 5, 5, ink, 1 - facing)
        oval(-8, -10, 2, 2, cream, 1 - facing)
        oval(7, -10, 5, 5, ink)
        oval(9, -10, 2, 2, cream)
        c.translateBy(x: 17 * facing, y: 0)
        oval(-10, -4, 21, 14, 0xc58555)
        oval(-7, -4, 15, 7, 0xe7ad6d)
        oval(7 * facing - 3, -5, 7, 6, ink)
        oval(-4 + 3 * facing, 5, 9, 2, umber)
        if t > 7 {
            if guest == .angler {
                c.translateBy(x: 2 * facing, y: 10)
                if turn < 0 { c.scaleBy(x: -1, y: 1) }
                if !casting {
                    for i in 1...5 {
                        let n = Double(i), u = (n * 0.16 + t * 1.7).truncatingRemainder(dividingBy: 1)
                        oval(13 * sin(n * 6.9), 5 + 12 * u * u, 2, 3, 0x97eaff, (1 - u) * max(0, 1 - (t - 7) / 4))
                    }
                }
                c.rotate(by: 0.26 * sin(6 * t))
                trout(0.92, t)
            } else {
                c.translateBy(x: 2 * facing, y: 6)
                c.rotate(by: 0.21 * sin(gait) * pace + 0.09 * sin(t * 5))
                basket(0, 11)
            }
        }
    }

    private func saucer(_ x: Double, _ t: Double, _ w: Double, _ life: Life) {
        let flight = pow(max(0, abs(t - 7.5) - 5.5) / 2, 2)
        let y = 14 + 4 * sin(t * 3) - 31 * flight
        c.saveGState()
        c.translateBy(x: x, y: y)
        let beam = life.beam
        if beam > 0 {
            let base = 134 - y
            halo(mistStag, 0, base, 104, 14, beam * 0.86)
            halo(mistStag, 0, 16, 113, 51, beam * 0.58)
            halo(mistStag, 0, base * 0.55, 75, base, beam * 0.32)
            c.setAlpha(beam * 0.075)
            for i in 0..<6 {
                let r = 46 - Double(i) * 6
                shape(0x87ffda, -10, 7, -r, base, r, base, 10, 7)
            }
            c.setAlpha(1)
            for i in 0..<19 {
                let n = Double(i), u = (n * 0.618 + t * 0.6).truncatingRemainder(dividingBy: 1)
                oval((32 - 24 * u) * sin(n * 4 + t), base * (1 - u), 2, 4, 0xcefff3, beam * sin(u * .pi))
            }
        }
        c.restoreGState()
        c.setAlpha(1)
        woodlandDeer(life)
        c.translateBy(x: x + (t < 7.5 ? -1 : 1) * flight * min(w * 0.15, 240), y: y)
        if beam > 0 {
            for i in 0..<3 {
                let u = (t * 0.76 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                let r = 37 - 26 * u
                let py = 13 + (117 - y) * (1 - u)
                oval(-r, py, 2 * r, 6, 0xc1ffff, beam * 0.51 * sin(u * .pi))
                oval(1 - r, py + 1, 2 * r - 2, 4, 0x478989, beam * 0.45 * sin(u * .pi))
            }
        }
        halo(mistStag, 0, 4, 116, 54, life.visitorFade * 0.37)
        c.setAlpha(life.visitorFade)
        c.rotate(by: 0.06 * sin(t * 2))
        oval(-19, -21, 38, 35, 0xb9f6ef)
        oval(-17, -19, 34, 31, 0x36718b)
        oval(-15, -18, 28, 26, 0x569bb0)
        oval(-9, -15, 18, 19, 0xa5d185)
        for i in [-6.0, 1] { oval(i, -11, 5, 7, ink); oval(i + 1, -10, 2, 2, cream) }
        oval(-14, -16, 7, 4, 0xdefffc)
        oval(-27, -1, 54, 18, 0x283149)
        oval(-14, 11, 28, 5, 0x77ffe3)
        oval(-39, -6, 78, 19, 0x465675)
        oval(-38, -7, 76, 14, 0x849fbb)
        oval(-31, -7, 62, 10, 0xd3ebf1)
        oval(-25, -6, 50, 6, 0x4d6383)
        oval(-24, -5, 15, 2, 0xe8ffff)
        oval(8, -15, 4, 7, 0xa2f6ff, 0.74)
        for i in 0..<9 {
            let a = (Double(i) * .pi / 9 + t * 1.9).truncatingRemainder(dividingBy: .pi) - .pi / 2
            let px = 35 * sin(a), py = 8 * cos(a)
            c.setAlpha(life.visitorFade * min(1, 4 * cos(a)))
            oval(px - 3, py - 2, 6, 5, 0x172139)
            oval(px - 2, py - 1, 4, 3, i % 3 == 0 ? gold : 0x52ffcc)
        }
    }

    private func merchant(_ x: Double, _ t: Double, _ pace: Double) {
        c.translateBy(x: x, y: 136)
        if !casting { oval(-23, -4, 72, 7, ink, 0.33) }
        c.saveGState()
        c.translateBy(x: 0, y: -1.2 * pace * pow(sin(x / 8), 2))
        box(27, -73, 3, 24, bark)
        let ripple = 3 * sin(t * 5)
        shape(0xa9392d, 30, -72, 51, -70 + ripple, 45, -66 + ripple, 50, -62 + ripple, 30, -62)
        shape(gold, 32, -70, 38, -67, 32, -64)
        box(-17, -48, 61, 40, umber)
        box(-15, -46, 57, 34, cedar)
        box(-12, -44, 51, 27, 0x312738)
        for y in [-18, -13] { box(-18, y, 63, 2, honey) }
        box(-14, -39, 2, 18, honey)
        box(39, -39, 2, 18, honey)
        if !casting { halo(amberLight, 14, -32, 75, 36, 0.48) }
        oval(-7, -33, 20, 16, 0x38766a)
        oval(-5, -40, 17, 16, 0xeaa06a)
        oval(-4, -31, 15, 8, 0xece0c3)
        box(-2, -35, 3, 3, ink)
        box(6, -35, 3, 3, ink)
        box(-7, -40, 20, 4, 0x2f7869)
        oval(-4, -44, 15, 6, 0x509582)
        for i in 0...7 {
            let dx = i * 8 - 18
            let cloth = i % 2 == 0 ? 0xc14634 : 0xffdc97
            let top = Double(i * 6 - 10)
            shape(i % 2 == 0 ? 0x902b2a : 0xe2ab65, top, -60, top + 6, -60, Double(dx + 8), -51, Double(dx), -51)
            box(dx, -53, 8, 10, cloth)
            box(dx, -53, 8, 2, i % 2 == 0 ? 0xf57743 : cream)
            oval(Double(dx), -47, 8, 8, i % 2 == 0 ? 0x993332 : 0xd79963)
            oval(Double(dx), -49, 8, 8, cloth)
            if i > 3 {
                box(dx + 2, -28, 3, 7, cream)
                oval(Double(dx), -26, 7, 8, [gold, 0x4bb8ad, 0xde5542][i % 3])
                box(dx + 1, -25, 2, 3, cream)
            }
        }
        box(-12, -61, 51, 3, umber)
        box(-11, -60, 49, 1, honey)
        box(-20, -20, 67, 3, 0xe39f53)
        oval(-5, -32, 6, 4, 0xf8b77c)
        oval(4, -31, 5, 4, 0x8b4c2a)
        oval(-4, -30, 12, 2, 0xfff5dc)
        box(6, -38, 2, 2, gold)
        c.restoreGState()
        for wheel in [-7.0, 33] {
            c.saveGState()
            c.translateBy(x: wheel, y: -10)
            c.rotate(by: x / 10)
            oval(-10, -10, 20, 20, ink)
            oval(-8, -8, 16, 16, honey)
            oval(-6, -6, 12, 12, umber)
            for _ in 0..<3 { box(-1, -7, 2, 14, cedar); c.rotate(by: .pi / 3) }
            oval(-3, -3, 6, 6, 0xffcd78)
            c.restoreGState()
        }
        if t > 5 && t < 9 {
            let toss = abs(sin((t - 5) * .pi))
            let y = -30 - 18 * toss, r = 1 + 3 * abs(cos(t * 10))
            shape(fir, -4, -29, -24, -28, -21, -21, 1, -21)
            oval(-26, -29, 8, 7, 0xffbd82)
            oval(-23 - r, y - 4, 2 * r, 8, bark)
            oval(-23 - r, y - 4, 1.8 * r, 7, gold)
            oval(-23 - r, y - 3, 2, 4, cream)
        }
    }

    private func splash(_ x: Double, _ age: Double, _ size: Double, base: Double = 121) {
        guard (0...1.5).contains(age) else { return }
        for i in 0..<22 {
            let n = Double(i), u = age / (0.81 + 0.3 * cos(n * 4)) - 0.23 * abs(sin(n))
            guard u > 0 && u < 1 else { continue }
            let px = x + size * sin(n * 7) * u * 39, py = base - size * (27 + 19 * sin(n)) * 4 * u * (1 - u)
            oval(px, py, 3 * size, 5 * size, 0x6ebecb, 1 - u)
            oval(px, py, 2 * size, 3 * size, 0xf0ffff, 1 - u)
        }
    }
    private func trout(_ scale: Double, _ t: Double) {
        c.scaleBy(x: scale, y: scale)
        let flick = sin(t * 12) * 4
        c.saveGState()
        c.translateBy(x: -11, y: 0)
        c.rotate(by: -0.08 * flick)
        c.translateBy(x: 11, y: 0)
        shape(0x98453d, -10, 0, -25, -8 + flick, -22, flick, -25, 8 + flick)
        shape(0xef8d53, -11, 0, -24, -7 + flick, -20, flick, -24, 7 + flick)
        c.restoreGState()
        shape(0x28566b, -10, -4, -4, -11, 6, -5)
        shape(0x5fa095, -8, -4, -4, -10, 1, -5)
        oval(-16, -7, 33, 15, 0x174958)
        oval(-15, -5, 31, 12, 0x46968a)
        oval(-14, -2, 30, 9, 0xb7d6a5)
        oval(-12, -2, 25, 4, 0xed836a)
        shape(0xf7edbb, -10, 5, 4, 4, 13, 3, 6, 6, -4, 7)
        shape(0x235f6c, 10, -5, 7, 0, 9, 5, 6, 2, 6, -2)
        shape(0xcc5738, 4, 2, -4, 3, -6, 9)
        shape(0xffbd67, 4, 2, -4, 3, -5, 7)
        shape(0x387771, -4, -5, -8, -9, -3, -6, 1, -6)
        shape(0xfdb264, -12, 4, -14, 8, -7, 5)
        oval(9, -5, 5, 5, cream)
        oval(10, -4, 3, 3, ink)
        oval(12, 1, 5, 1, 0x423344)
        for i in 0..<9 {
            let x = Double(-11 + i * 2)
            oval(x, Double(-4 + i % 2), 1.3, 1.3, ink)
            oval(x + 1, Double(i % 3), 1, 1, 0xffe5a0)
        }
    }
    private func basket(_ x: Int, _ y: Int) {
        oval(Double(x - 7), Double(y - 16), 14, 12, 0xd6a45d)
        oval(Double(x - 5), Double(y - 14), 10, 8, umber)
        box(x - 9, y - 9, 18, 12, bark)
        box(x - 8, y - 8, 16, 8, honey)
        for i in [-6, -2, 2, 6] { box(x + i, y - 5, 2, 6, cedar) }
        box(x - 10, y - 10, 20, 3, 0xf15a3e)
        for dx in [-6, 0, 6] { box(x + dx, y - 10, 3, 3, cream) }
    }
}

extension Life {
    var beam: Double { visitor == .ufo ? max(0, min(1, (visitorAge - 2) / 2, (13 - visitorAge) / 2)) : 0 }
    var abduction: Double { visitor == .ufo ? max(0, min(1, (visitorAge - 4) / 4, (12 - visitorAge) / 2)) : 0 }
}
