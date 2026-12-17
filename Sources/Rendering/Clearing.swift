import AppKit

private let chimneyMist = mist(0.94, 0.93, 0.85)
let ink = 0x201e2a, umber = 0x492f32, bark = 0x774034, cedar = 0x995b39, honey = 0xd5985d
let pine = 0x163838, fir = 0x246052, sage = 0x519052, lime = 0x9bb560, gold = 0xffc459, cream = 0xffefb4

// Draw at twice the display size so the sprite stays sharp on Retina screens.
struct Art {
    let c: CGContext
    var casting = false
    var sunSide = 0.0
    var sprites: Sprites?

    func roofShade(_ x: Double, _ y: Double, _ halfWidth: Double, _ height: Double, _ ridge: Double = 0) {
        guard abs(sunSide) > 0.01 else { return }
        let side = sunSide > 0 ? 1.0 : -1.0
        c.setAlpha(0.36 * abs(sunSide))
        shape(0x0e203c, x, y, x + side * halfWidth, y, x + side * ridge, y - height, x, y - height)
        c.setAlpha(0.19 * abs(sunSide))
        shape(0xffcd74, x, y, x - side * halfWidth, y, x - side * ridge, y - height, x, y - height)
        c.setAlpha(1)
    }

    func box(_ x: Int, _ y: Int, _ w: Int, _ h: Int, _ rgb: Int, _ alpha: Double = 1) {
        fill(rgb, alpha)
        c.fill(CGRect(x: x, y: y, width: w, height: h))
    }
    func cottage(_ stage: Int) {
        box(95, 135, 73, 3, umber)
        box(97, 126, 68, 10, ink)
        for i in 0..<6 {
            let x = 98 + i * 11
            box(x, 128, 10, 6, 0x605366)
            box(x, 128, 9, 2, 0xaf9290)
            box(x + 1, 130, 3, 2, 0x85767f)
        }
        box(95, 124, 72, 4, umber)
        box(96, 124, 70, 2, honey)
        guard stage > 0 else { return }
        for x in [98, 119, 140, 158] {
            box(x, 91, 6, 34, ink)
            box(x + 1, 92, 3, 32, cedar)
            box(x + 1, 92, 1, 32, honey)
        }
        guard stage > 1 else { return }
        for y in [90, 109] {
            box(96, y, 70, 6, umber)
            box(96, y, 70, 2, honey)
            box(97, y + 2, 68, 2, cedar)
        }
        box(128, 64, 6, 27, umber)
        box(129, 64, 2, 26, honey)
        guard stage > 2 else { return }
        if stage >= 4 {
            for i in 0..<11 {
                let w = min(33, 4 + i * 6), y = 64 + i * 6
                box(131 - w, y, 2 * w, 6, umber)
                box(132 - w, y + 1, 2 * w - 2, 4, i % 2 == 0 ? cedar : 0xa04e33)
                box(132 - w, y + 1, 2 * w - 3, 1, 0xe38745)
                let knot = 134 - w + i * 11 % (2 * w - 6)
                box(knot, y + 3, 3, 1, bark)
                box(knot - 2, y + 2, 5, 1, 0xffcb87, 0.35)
                box(132 - w, y + 4, 2 * w - 2, 1, 0x542e2a, 0.44)
                box(131 + w - 5, y + 1, 4, 4, 0x522436, 0.39)
                if i >= 5 {
                    box(97, y, 4, 5, bark)
                    box(161, y, 4, 5, bark)
                    box(97, y + 1, 2, 3, honey)
                }
            }
            box(101, 94, 60, 3, bark)
            box(106, 102, 17, 24, umber)
            box(108, 104, 13, 22, ink)
        }
        if stage >= 5 {
            box(108, 105, 13, 21, 0x235253)
            for x in [109, 113, 117] { box(x, 105, 2, 20, 0x3e8272) }
            box(106, 101, 17, 2, honey)
            box(111, 107, 7, 7, ink)
            box(112, 108, 5, 5, 0x9dd0cb)
            box(112, 108, 5, 2, 0xe6f8db)
            box(117, 115, 3, 5, umber)
            box(118, 116, 2, 2, gold)
            for y in [106, 121] { box(108, y, 3, 2, ink); box(109, y, 1, 1, honey) }
            box(104, 103, 2, 22, 0xf0a35f)
            box(123, 103, 2, 22, 0x562c30)
            for y in [115, 118] { box(110, y, 6, 1, 0x194547, 0.55) }
        }
        if stage >= 6 {
            box(145, 54, 12, 25, ink)
            for i in 0..<6 {
                box(146, 55 + i * 4, 10, 3, bark)
                box(146 + i % 2 * 5, 55 + i * 4, 4, 3, cedar)
                box(146, 55 + i * 4, 4 + i % 2 * 3, 1, 0xec9966, 0.68)
                box(154, 55 + i * 4, 2, 3, ink, 0.49)
            }
            box(143, 51, 16, 5, ink)
            box(144, 52, 14, 2, 0xa0968f)
        }
        for i in 0...20 {
            let x = 129 - i * 2, y = 56 + i * 2
            if stage >= 7 {
                box(x, y, 4 + i * 4, 2, ink)
                box(x + 2, y, 4 + i * 4 - 4, 2, i % 3 == 0 ? 0x284446 : 0x35635b)
                for j in stride(from: x + 5 + i % 3 * 3, to: 130 + i * 2 - 3, by: 10) {
                    box(j, y, 1, 2, 0x192e38)
                    box(j + 1, y, 4 + (j + i) % 3, 1, (i + j) % 4 == 0 ? 0x86a76c : 0x578275)
                    box(j + 1, y + 1, 7, 1, ink, 0.23)
                }
            }
            for a in [x, 129 + i * 2] {
                box(a, y, 4, 7, umber)
                box(a, y, 4, 3, stage >= 7 ? sage : cedar)
                box(a, y, 3, 1, stage >= 7 ? lime : honey)
            }
        }
        guard stage >= 7 else { return }
        roofShade(131, 97, 42, 41)
        box(98, 100, 65, 6, 0x14233a, 0.28)
        for x in [98, 125, 159] {
            box(x, 100, 5, 5, umber)
            box(x, 100, 3, 2, honey)
            box(x + 1, 102, 2, 2, cedar)
        }
        box(89, 97, 84, 3, ink)
        box(91, 96, 80, 2, 0x497853)
        box(122, 79, 18, 16, umber)
        for i in 0...5 { box(120 + i * 2, 79 - i * 2, 22 - i * 4, 2, umber) }
        for i in 0...6 {
            box(117 + i * 2, 80 - i * 2, 4, 4, honey)
            box(141 - i * 2, 80 - i * 2, 4, 4, honey)
        }
        for (x, y, w, h) in [(125, 81, 12, 12), (134, 102, 21, 18)] {
            box(x, y, w, h, ink)
            if stage >= 8 {
                box(x + 2, y + 2, w - 4, h - 4, 0x57919c)
                box(x + 2, y + 2, w - 4, h / 2 - 2, 0xb4d1bc)
                box(x + 2, y + 2, w - 4, 2, 0x356471)
                shape(
                    0xe3f7e3, Double(x + 3), Double(y + h - 3), Double(x + w - 5), Double(y + 4),
                    Double(x + w - 3), Double(y + 4), Double(x + 6), Double(y + h - 3))
                box(x + w / 2 - 1, y, 2, h, umber)
                box(x, y + h / 2 - 1, w, 2, umber)
                box(x - 1, y + h - 1, w + 2, 2, honey)
                box(x, y + h + 1, w + 1, 1, ink, 0.47)
                if w > 12 {
                    for edge in [x - 5, x + w] {
                        box(edge, y, 5, h, ink)
                        for dy in stride(from: 1, to: h - 1, by: 3) {
                            box(edge + 1, y + dy, 3, 2, 0x4a8870)
                            box(edge + 1, y + dy, 3, 1, 0x82af7d)
                        }
                    }
                }
            }
        }
        if stage >= 9 {
            for i in 0...2 {
                box(103 - i * 2, 125 + i * 4, 23 + i * 4, 5, umber)
                box(103 - i * 2, 125 + i * 4, 23 + i * 4, 2, 0xe99251)
                box(103 - i * 2, 125 + i * 4, 13 + i * 3, 1, 0xffcb88)
                box(123 + i, 125 + i * 4, 3 + i, 2, 0xa55b38)
            }
        }
        if stage >= 10 {
            box(132, 119, 25, 5, umber)
            box(131, 119, 27, 2, sage)
            for i in 0..<6 {
                box(133 + i * 4, 116 + i % 2, 3, 3, i % 2 == 0 ? gold : 0xff836e)
            }
        }
    }
    func smoke(_ x: Int, _ y: Int, _ t: Double, _ scale: Double) {
        guard !casting else { return }
        c.saveGState()
        defer { c.restoreGState() }
        c.setShouldAntialias(true)
        for i in 0..<11 {
            let f = (t * 0.35 + Double(i) / 11).truncatingRemainder(dividingBy: 1)
            let w = (4 + 18 * f) * scale
            let drift = f * (15 + 7 * sin(6 * f - t * 1.7))
            halo(chimneyMist, Double(x) + drift, Double(y) - 34 * f * scale, w, w * 1.35, 0.56 * (1 - f))
        }
    }

}
