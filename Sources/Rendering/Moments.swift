import AppKit

extension Art {
    func easel(_ age: Double) {
        shape(umber, 5, 0, 11, -37, 15, -37, 9, 0)
        shape(cedar, 22, 0, 11, -37, 14, -37, 26, 0)
        box(-1, -32, 32, 24, umber)
        box(1, -30, 28, 20, 0xffefcb)
        c.saveGState()
        c.clip(to: CGRect(x: 1, y: -30, width: 28, height: 20 * min(1, age / 9)))
        box(1, -30, 28, 20, 0x86c6cb)
        oval(18, -29, 6, 6, gold)
        shape(0x416084, 1, -14, 11, -28, 17, -21, 22, -24, 29, -15, 29, -10, 1, -10)
        shape(cream, 6, -21, 11, -28, 16, -22, 11, -24)
        shape(fir, 1, -18, 8, -16, 17, -18, 29, -13, 29, -10, 1, -10)
        for x in [4.0, 19, 25] { shape(pine, x - 2, -11, x, -21, x + 2, -11) }
        c.restoreGState()
        box(-3, -10, 36, 3, honey)
        let x = 6 + 6 * sin(age * 4), y = -27 + min(age * 1.9, 12) + 2 * cos(age * 5)
        shape(bark, -16, -14, x, y, x + 1, y + 2, -16, -11)
        oval(x - 1, y - 1, 4, 3, age < 3 ? 0x86c6cb : fir)
        oval(-13, -17 + sin(age * 5), 6, 6, 0xffbc80)
    }

    func telescope(_ age: Double) {
        let f = min(1, age / 3)
        for foot in [-10.0, 1, 12] { shape(umber, foot - 1, 0, -1, -29 * f, 2, -29 * f, foot + 2, 0) }
        c.translateBy(x: 0, y: -29 * f)
        c.rotate(by: -0.53 * f + 0.055 * sin(age * 2))
        box(-8, -3, 15, 6, ink)
        box(-6, -2, 13, 4, gold)
        box(1, -5, Int(f * 23) + 2, 10, ink)
        box(2, -4, Int(f * 23), 8, 0x407686)
        box(2, -4, Int(f * 22), 2, 0x9dd5d0)
        for x in [2, Int(21 * f)] { box(x, -6, 3, 12, honey); box(x, -5, 2, 7, gold) }
        box(Int(21 * f) + 3, -4, 2, 8, 0xc3ffff)
    }

    func meteorShower(_ life: Life) {
        guard life.activity == .stars else { return }
        let w = Double(life.width * 2)
        for i in 0...12 {
            let n = Double(i), f = (life.visit - 3 - n * 0.56) / 1.7
            guard f > 0 && f < 1 else { continue }
            let x = w * (0.56 + 0.31 * sin(n * 7)) - 104 * f
            let y = -47 + 17 * cos(n * 3) + 90 * f
            let a = sin(f * .pi)
            halo(amberLight, x, y, 40, 24, a * 0.56)
            c.setAlpha(a)
            shape(0xffcd75, x - 2, y, x + 62, y - 31, x + 1, y + 2)
            oval(x - 2, y - 1, 5, 4, cream)
            c.setAlpha(1)
        }
    }

    func crown(_ x: Double, _ y: Double) {
        shape(umber, x - 8, y - 10, x - 4, y - 6, x, y - 12, x + 4, y - 6, x + 8, y - 10, x + 6, y, x - 6, y)
        shape(gold, x - 6, y - 7, x - 3, y - 4, x, y - 10, x + 3, y - 4, x + 6, y - 7, x + 5, y - 1, x - 5, y - 1)
        oval(x - 2, y - 5, 4, 4, 0xdc4236)
        oval(x - 1, y - 13, 2, 3, cream)
    }

    func relics(_ life: Life) {
        guard life.generation > 1 else { return }
        c.saveGState()
        defer { c.restoreGState() }
        let x = life.layout.grove
        let scale = life.layout.scale(at: x)
        c.translateBy(x: x * 2, y: 137)
        c.scaleBy(x: scale, y: sqrt(scale))
        sprite(.grove, CGRect(x: -58, y: -88, width: 119, height: 90)) { a in
            a.shape(
                umber, -16, 0, -11, -47, -27, -63, -22, -62, -10, -53, 1, -77, -1, -54, 18, -63, -4, -42, -6, -7, 2, 0)
            a.shape(cedar, -13, -1, -10, -46, -7, -49, -9, -6)
            for i in 0..<17 {
                let n = Double(i), x = -16 + 24 * cos(n * 2.4), y = -60 + 13 * sin(n * 2.4)
                a.oval(x - 14, y - 12, 32, 24, i < 7 ? pine : fir)
                a.oval(x - 11, y - 13, 25, 12, i % 3 == 0 ? 0x9aaa59 : 0x608849)
                for j in 0..<27 {
                    let r = Double(j), dx = 14 * cos(r * 3.8 + n), dy = 9 * sin(r * 6.7 + n)
                    let hue = dy < -5 ? 0xbed078 : dy < 1 ? 0x749644 : 0x346750
                    a.oval(x + dx - 2, y + dy - 4, 4 + cos(n + r) * 2, 4, hue, 0.84)
                }
            }
            for i in 0...6 {
                a.box(-56 + i * 8, -5, 7, 5, 0x677371)
                a.box(-56 + i * 8, -5, 7, 2, 0xa6ab91)
                a.oval(Double(-55 + i * 8), -8, 7, 5, sage)
            }
        }
        for i in 0..<min(3, life.generation - 1) {
            let x = 9 + i * 16
            oval(Double(x), -20, 14, 14, 0xa5b0ab)
            box(x, -14, 14, 14, 0x829090)
            box(x + 6, -15, 2, 10, 0x455058)
            box(x + 3, -12, 8, 2, 0x455058)
            oval(Double(x), -4, 5, 4, gold)
            oval(Double(x + 3), -6, 4, 4, cream)
        }
    }
}
