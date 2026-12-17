import AppKit

extension Site {
    var wall: Int {
        [
            0x984f30, 0x44857c, 0xa8352d, 0xcf7038, 0xe3cca2, 0x58798e, 0xb07d36, 0xae4537,
            0x537438, 0x885537, 0xc78e59, 0xae6333, 0x466077, 0xd3aa79, 0x985135, 0x90593d,
        ][rawValue]
    }
    var tile: Int {
        [
            fir, 0x87cabb, 0x444657, 0x8c3426, 0x954534, 0x385965, 0x416747, 0x3d4758,
            0x41834c, 0x246457, 0x803e36, cedar, 0x497a87, 0x81352c, 0x234948, 0x3f6b67,
        ][rawValue]
    }
    var eave: Int { [35, 27, 38, 29, 54, 34, 19, 43, 27, 49, 30, 13, 36, 44, 46, 62][rawValue] }
    var courseTitle: String {
        switch self {
        case .orchard: return "Fruit trees"
        case .apiary: return "Hives"
        case .bridge: return "Railings"
        case .greenhouse: return "Seed trays"
        default: return "Fittings"
        }
    }
}

extension Art {
    func compound(_ life: Life, sky: Sky, night: Double, snow: Double) {
        guard life.stage == 11 else { return }
        for site in Site.allCases {
            let count = life.built - site.rawValue * Site.pieces
            if count < 0 { break }
            let active = count < Site.pieces && life.cargo && life.waiting > 0
            if count == 0 && !active { break }
            let center = life.layout.center(site)
            c.saveGState()
            c.translateBy(x: center * 2, y: 137)
            let scale = life.layout.scale(at: center)
            c.scaleBy(x: scale, y: sqrt(scale))
            let fraction = active ? life.buildFraction : 0
            let done = min(Double(Site.pieces), Double(count) + fraction)
            oval(-36, -4, 72, 6, ink, 0.29)
            // The last course contains moving wheels, clock hands, bees and lights.
            let fixed = Site.courses.count - 1
            let rows = min(fixed, Int(done) / 6)
            let furnished = count >= Site.pieces && site != .bridge && site != .apiary && site != .orchard
            if rows > 0 {
                sprite(
                    .structure(site, furnished ? rows + 1 : rows), CGRect(x: -42, y: -90, width: 84, height: 92),
                    pixels: true
                ) { art in
                    for row in 0..<rows { art.course(site, row, 0, night, sky) }
                    if furnished { art.furnishings(site) }
                }
            }
            for row in rows..<Site.courses.count {
                let pieces = min(6, done - Double(row * 6))
                if pieces <= 0 { break }
                c.saveGState()
                if pieces < 6 { c.clip(to: CGRect(x: -36, y: -122, width: pieces * 12, height: 124)) }
                course(site, row, life.time, night, sky, furnished: furnished)
                c.restoreGState()
            }
            if done >= 42 && snow > 0 && site != .bridge && site != .apiary && site != .orchard {
                let h = -Double(site.eave), ridge = site == .barn ? 19.0 : site == .lodge ? 15.0 : 4.0
                c.setAlpha(snow * 0.94)
                if site == .observatory {
                    oval(-19, h - 29, 38, 7 * snow, 0xe4f6f9)
                } else {
                    shape(
                        0xe4f6f9, -35, h, -ridge, h - 24, ridge, h - 24, 35, h, ridge, h - 24 + 6 * snow, -ridge,
                        h - 24 + 5 * snow)
                }
                c.setAlpha(1)
            }
            if done > 10 && done < 48 { scaffold(site.eave + 17, min(1, (done - 10) / 5, (48 - done) / 6)) }
            c.restoreGState()
        }
    }

    private func furnishings(_ site: Site) {
        let floor = site == .treehouse ? 24 : 8
        for x in [-29, -19, -9, 2, 13, 24] {
            box(x, -floor - 5, 5, 4, fir)
            box(x + 1, -floor - 6, 3, 3, x % 2 == 0 ? gold : 0xff876b)
        }
        c.saveGState()
        furniture(site)
        c.restoreGState()
    }

    private func course(_ site: Site, _ row: Int, _ t: Double, _ night: Double, _ sky: Sky, furnished: Bool = false) {
        let h = site.eave
        let wall = site.wall, roof = site.tile
        let open = site == .bridge || site == .apiary
        let light = night > 0.5 ? 0xffce6b : 0x9ddbd6
        if site == .orchard {
            for i in 0..<3 {
                let x = Double(i - 1) * 24
                switch row {
                case 0: oval(x - 12, -5, 24, 6, bark)
                case 1: oval(x - 9, -6, 18, 4, 0x704526)
                case 2: shape(umber, x - 2, -3, x - 1, -30, x + 2, -24, x + 2, -3)
                case 3: shape(bark, x, -12, x - 10, -27, x, -17, x + 9, -31, x, -14)
                case 4: shape(bark, x, -20, x - 6, -35, x, -24, x + 6, -38, x, -22)
                case 5, 6, 7:
                    let u = x + Double(row - 6) * 5
                    let y = row == 6 ? -39.0 : -30.0
                    if sky.season == .winter {
                        oval(u - 5, y + 4, 10, 3, 0xe7f5ff)
                    } else {
                        oval(u - 8, y - 7, 16, 17, sky.season == .autumn ? 0xbb5a27 : fir)
                        oval(u - 7, y - 8, 13, 11, sky.season == .autumn ? gold : sage)
                        for j in 0..<8 {
                            let angle = Double(j) * 2.4 + x
                            let dy = 6 * sin(angle)
                            oval(u + 6 * cos(angle) - 2, y + dy - 2, 5, 4, dy < 0 ? cream : ink, 0.31)
                        }
                    }
                default:
                    let fruit = sky.weight(.summer) + sky.weight(.autumn)
                    oval(x - 7, -36, 5, 5, 0xff6244, fruit)
                    oval(x + 2, -31, 5, 5, gold, fruit)
                    oval(x - 2, -40, 5, 4, 0xffc3d6, sky.weight(.spring))
                }
            }
            return
        }
        if row <= 1 {
            for i in 0..<6 {
                let x = i * 11 - 33
                if row == 0 {
                    box(x, -5, 11, 5, 0x383540)
                    box(x, -5, 10, 3, 0x948a7d)
                    box(x, -4, 4 + i % 4, 1, 0xd7cab0)
                    box(x + 7, -3, 3, 2, 0x524853)
                } else {
                    box(x, -9, 11, 5, umber)
                    box(x, -9, 10, 2, honey)
                }
            }
            return
        }
        if row == 2 {
            for x in stride(from: -31, to: 31, by: 12) {
                box(x, -h, 4, h - 8, umber)
                box(x, -h, 2, h - 8, honey)
            }
            return
        }
        if open {
            for i in 0..<6 {
                let x = i * 12 - 30, a = Double(x)
                switch row {
                case 3: box(x - 5, -h + 3, 11, h - 12, site == .bridge ? bark : fir)
                case 4:
                    box(x - 6, -h, 12, 3, honey)
                    box(x - 5, -h, 8, 1, cream)
                    box(x - 6, -h + 3, 12, 2, ink, 0.54)
                    box(x - 3, -h + 1, 2, 1, umber)
                case 5: box(x - 5, -h - 8, 3, 12, umber)
                case 6: box(x - 6, -h - 9, 12, 3, cedar)
                case 7:
                    box(x - 4, -h - 11, 9, 3, cream)
                default:
                    if site == .apiary {
                        oval(a - 5, -40, 11, 14, gold)
                        for y in [-37, -34, -31] { box(x - 5, y, 11, 1, cedar) }
                        oval(a - 2, -32, 4, 3, ink)
                        oval(a - 4, -39, 4, 5, cream, 0.71)
                        oval(a + 2, -37, 3, 9, bark, 0.49)
                        oval(
                            a + 6 * sin(t * 3 + a), -44 + 5 * cos(t * 4 + a), 3, 2, gold,
                            (1 - night) * (1 - sky.weight(.winter)))
                    } else {
                        box(x - 1, -29, 2, 6, umber)
                        oval(a - 2, -31, 5, 5, light)
                        if night > 0 { halo(amberLight, a, -28, 19, 20, night * 0.6) }
                    }
                }
            }
            return
        }
        let floor = site == .treehouse ? 24 : 8
        switch row {
        case 3:
            for x in stride(from: -30, to: 30, by: 5) {
                box(x, -h, 5, h - floor, site == .greenhouse ? 0x91c9c4 : wall)
                box(x, -h, 1, h - floor, ink, 0.28)
                box(x + 1, -h, 1, h - floor, cream, 0.16)
                let knot = -h + 3 + (x + 33) * 7 % max(1, h - floor - 6)
                box(x + 2, knot, 2, 2, ink, 0.21)
                box(x + 3, knot - 3, 1, 3, cream, 0.16)
            }
            box(-30, -h, 60, 5, ink, 0.24)
            box(-30, -floor - 4, 60, 4, ink, 0.17)
            box(sunSide < 0 ? -30 : 14, -h, 16, h - floor, 0x202738, 0.34 * abs(sunSide))
            if site == .treehouse {
                for y in stride(from: -23, to: 0, by: 4) { box(-8, y, 15, 2, honey) }
            }
        case 4:
            for y in [-h, -floor - 2] {
                box(-33, y, 66, 4, umber)
                box(-33, y, 66, 1, honey)
            }
            for x in [-30, -11, 8, 27] { box(x, -h, 3, h - floor, umber) }
        case 5:
            shape(umber, -35, -Double(h), 0, -Double(h) - 22, 35, -Double(h))
            shape(wall, -28, -Double(h), 0, -Double(h) - 17, 28, -Double(h))
            box(-1, -h - 18, 3, 18, honey)
        case 6:
            if site == .observatory {
                oval(-31, Double(-h - 28), 62, 50, roof)
                oval(-25, Double(-h - 26), 44, 39, 0x6ba0a3)
                oval(-21, Double(-h - 23), 12, 6, 0xe5fff4, 0.63)
                oval(-24, Double(-h - 16), 5, 8, 0xc3eef4, 0.39)
                box(-4, -h - 28, 8, 27, ink)
                box(-4, -h - 28, 1, 26, honey)
            } else {
                let ridge = site == .barn ? 19 : site == .lodge ? 15 : 4
                shape(
                    ink, -36, -Double(h), -Double(ridge), -Double(h) - 24, Double(ridge), -Double(h) - 24, 36,
                    -Double(h))
                shape(
                    roof, -34, -Double(h), -Double(ridge), -Double(h) - 22, Double(ridge), -Double(h) - 22, 34,
                    -Double(h))
                for j in 1...4 {
                    let edge = 34 - (34 - ridge) * j / 5
                    let y = -h - j * 4
                    box(-edge, y, edge * 2, 1, cream, 0.33)
                    box(-edge, y + 1, edge * 2, 1, ink, 0.46)
                    for x in stride(from: -edge + 2 + 3 * (j % 2), to: edge - 3, by: 8) {
                        box(x, y - 2, 1, 3, ink, 0.39)
                        box(x + 1, y - 1, 3, 1, cream, 0.18)
                    }
                }
                roofShade(0, Double(-h), 34, 22, Double(ridge))
            }
        case 7:
            box(-30, -h + 3, 60, 3, 0x14233a, 0.32)
            box(-35, -h, 70, 3, ink)
            box(-35, -h, 70, 1, honey)
            for x in [-24, -17, -7, 3, 15, 22] {
                box(x, -h + 4, 6, 10, umber)
                box(x + 1, -h + 5, 4, 7, light)
                box(x + 1, -h + 5, 4, 2, night > 0.5 ? cream : 0xf1ffff, 0.86)
                box(x + 3, -h + 9, 2, 3, night > 0.5 ? 0xff8d36 : 0x3a717a, 0.7)
                box(x, -h + 8, 6, 1, bark)
                box(x - 1, -h + 13, 8, 1, honey)
            }
        default:
            if !furnished { furnishings(site) }
            if night > 0 { halo(amberLight, 0, Double(-h + 10), 82, 42, night * 0.38) }
            switch site {
            case .mill, .windmill:
                c.translateBy(x: site == .mill ? 21 : 0, y: site == .mill ? -19 : -49)
                c.setShouldAntialias(true)
                c.rotate(by: t * (site == .mill ? 1.45 : 0.87))
                if site == .mill {
                    oval(-18, -18, 36, 36, umber)
                    oval(-15, -15, 30, 30, cedar)
                    oval(-12, -12, 24, 24, 0x39333a)
                }
                for _ in 0..<(site == .mill ? 8 : 4) {
                    c.rotate(by: .pi / (site == .mill ? 4 : 2))
                    if site == .mill {
                        box(-1, -19, 3, 20, honey); box(-4, -18, 9, 3, honey)
                    } else {
                        box(-1, -33, 3, 33, umber)
                        shape(cream, 1, -31, 9, -33, 6, -8, 1, -5)
                        for y in [-28, -21, -14] { box(1, y, 6, 1, cedar) }
                    }
                }
                oval(-5, -5, 10, 10, umber)
                oval(-4, -4, 8, 8, gold)
                oval(-3, -3, 4, 3, cream)
                oval(-1, -1, 3, 3, bark)
            case .clock:
                oval(-17, -69, 34, 34, umber)
                oval(-14, -66, 28, 28, cream)
                c.translateBy(x: 0, y: -52)
                for i in 0..<12 {
                    let angle = Double(i) * .pi / 6
                    oval(11 * sin(angle) - 1, 11 * cos(angle) - 1, 2, 2, i % 3 == 0 ? ink : cedar)
                }
                c.rotate(by: t / 30)
                box(-1, -11, 2, 12, ink)
                c.rotate(by: t / 3)
                box(-1, -8, 2, 9, ink)
                oval(-2, -2, 4, 4, cedar)
            case .observatory:
                c.translateBy(x: 0, y: -55)
                c.rotate(by: 0.72 + 0.34 * sin(t * 0.35))
                box(-5, -29, 11, 32, ink)
                box(-4, -29, 6, 29, 0x94b6b6)
                box(-7, -32, 15, 6, gold)
            default:
                sprite(.details(site), CGRect(x: -36, y: -90, width: 72, height: 91), pixels: true) {
                    $0.details(site, light: light)
                }
                if site == .kitchen || site == .bakery { smoke(20, -54, t, 1.3) }
                if site == .nursery || site == .treehouse {
                    shape(0xf5664d, 1.0, Double(-h - 38), 19.0, Double(-h - 33) + 2 * sin(t * 5), 1.0, Double(-h - 28))
                }
            }
        }
    }

    private func details(_ site: Site, light: Int) {
        let h = site.eave, floor = site == .treehouse ? 24 : 8
        switch site {
        case .barn, .lodge:
            box(-13, -34, 26, 26, umber)
            box(-11, -32, 22, 23, site.wall)
            if site == .barn {
                shape(cream, -11, -32, -7, -32, 11, -9, 7, -9)
                shape(cream, 11, -32, 7, -32, -11, -9, -7, -9)
            } else {
                for x in [-9, 2] { box(x, -30, 7, 12, light) }
                for x in [-31, 27] { box(x, -35, 5, 34, honey) }
                shape(fir, -35, -31, 0, -47, 35, -31)
            }
        case .greenhouse:
            for x in stride(from: -27, to: 30, by: 10) {
                box(x, -18, 2, 10, sage)
                oval(Double(x) - 4, -20, 8, 6, 0x478322)
                oval(Double(x), -17, 5, 5, 0xef5525)
            }
        case .kitchen, .bakery:
            box(15, -53, 9, 19, bark)
            box(13, -54, 13, 3, honey)
            for i in 0..<10 { box(-30 + i * 6, -26, 6, 9, i % 2 == 0 ? cream : site == .bakery ? 0xbe4030 : fir) }
            box(-30, -11, 60, 3, honey)
            for x in stride(from: -24, to: 25, by: 8) { oval(Double(x) - 3, -15, 7, 5, gold) }
        case .school:
            box(-6, -76, 12, 15, umber)
            oval(-4, -72, 8, 10, gold)
            shape(site.tile, -10, -75, 0, -84, 10, -75)
            box(-7, -26, 14, 18, 0x346569)
        case .dovecote:
            for y in [-34, -20] {
                for x in [-20, -5, 10] { oval(Double(x), Double(y), 10, 9, ink); box(x - 1, y + 7, 13, 2, cream) }
            }
        case .nursery, .treehouse:
            box(0, -h - 38, 2, 17, honey)
            box(-28, -floor - 6, 56, 2, honey)
            for x in stride(from: -27, to: 28, by: 6) { box(x, -floor - 5, 2, 7, cream) }
        default: break
        }
    }
}
