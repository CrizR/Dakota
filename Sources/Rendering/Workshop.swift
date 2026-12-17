import AppKit

extension Art {
    func scaffold(_ height: Int, _ fraction: Double) {
        guard fraction > 0 else { return }
        c.saveGState()
        defer { c.restoreGState() }
        let h = Double(height)
        c.clip(to: CGRect(x: -47, y: -h * fraction - 2, width: 94, height: h + 3))
        sprite(.scaffold(height), CGRect(x: -45, y: -height - 2, width: 90, height: height + 5), pixels: true) {
            $0.scaffoldBoards(height)
        }
    }

    private func scaffoldBoards(_ height: Int) {
        for side in [-1, 1] {
            let x = side * 39
            box(x - 2, -height, 4, height, umber)
            box(x - 1, -height, 2, height, honey)
            for y in stride(from: -10, through: -height, by: -13) {
                box(x - 5, y, 10, 3, cedar)
                box(x - 4, y, 8, 1, gold)
                box(x - 2, y + 1, 4, 2, umber)
                box(x - 1, y + 1, 2, 1, 0xc0bba2)
            }
        }
        for y in stride(from: 0, to: height, by: 20) {
            let a = -Double(y)
            shape(cedar, -39, a, -23, a - 20, -20, a - 20, -39, a + 2)
            shape(bark, 39, a, 23, a - 20, 20, a - 20, 39, a + 2)
            box(-44, -y - 20, 88, 3, bark)
            box(-44, -y - 20, 88, 1, honey)
        }
    }

    func furniture(_ site: Site) {
        let work = site == .school || site == .lodge || site == .bakery || site == .kitchen
        c.translateBy(x: -19, y: -8)
        switch site {
        case .nursery, .treehouse:
            box(-9, -10, 19, 8, 0x6f4132)
            box(-8, -9, 17, 5, 0xffe7c3)
            for i in stride(from: -9, through: 9, by: 3) { box(i, -12, 2, 12, honey) }
            box(-10, -12, 21, 2, cedar)
        case .mill, .barn, .windmill:
            for x in [-9, 1] {
                oval(Double(x), -15, 10, 15, cedar)
                box(x, -11, 10, 2, ink)
                box(x, -5, 10, 2, ink)
                box(x + 2, -14, 6, 2, honey)
            }
        case .bridge, .apiary, .orchard, .greenhouse: break
        default:
            box(-8, -9, 2, 9, bark)
            box(7, -9, 2, 9, bark)
            box(-10, -10, 21, 3, umber)
            box(-10, -10, 20, 1, honey)
            if work {
                box(-13, -12, 2, 12, umber)
                box(-13, -6, 7, 2, cedar)
                box(-5, -13, 10, 3, cream)
                box(-5, -14, 10, 1, 0x357f88)
            } else {
                box(-4, -18, 8, 8, ink)
                box(-3, -17, 6, 6, gold)
                box(-2, -15, 3, 4, cream)
            }
        }
    }

    func saw(_ f: Double) {
        let stroke = sin(f * 10 * .pi)
        c.saveGState()
        c.translateBy(x: 11 + stroke * 6, y: -10 + 3 * f)
        c.rotate(by: -0.21)
        shape(0x474752, 1, -6, 28, -3, 28, 1, 0, 1)
        shape(0xc8d8d6, 2, -5, 28, -2, 28, 0, 1, 0)
        for i in 0...6 {
            let x = Double(i * 3 + 5)
            shape(0x89a4b2, x, 0, x + 1, 3, x + 3, 0)
        }
        box(-4, -8, 9, 10, bark)
        box(-2, -6, 4, 6, 0xffbd7b)
        c.restoreGState()
        for i in 0...3 {
            let n = Double(i), age = (f * 6 + n / 4).truncatingRemainder(dividingBy: 1)
            oval(15 + age * (6 + n * 4), -7 - 32 * age * (1 - age) + age * 7, 3, 2, honey, 1 - age)
        }
    }
}
