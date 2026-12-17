import AppKit

extension Art {
    func family(_ life: Life) {
        let t = life.time, home = Double(life.cabin * 2)
        let gather = min(1, life.finale / 12)
        let meal = life.activity == .cook ? max(0, min(1, life.visit / 3, (12 - life.visit) / 2)) : 0
        let day = t.truncatingRemainder(dividingBy: 300)
        let wash =
            life.familyCount > 0 && !life.resetting && !life.complete && !life.showering
            ? max(0, min(1, (day - 23) / 4, (79 - day) / 4)) * (1 - meal) : 0
        if wash > 0 {
            c.saveGState()
            c.translateBy(x: home + 71, y: 137)
            c.setAlpha(wash)
            for x in [0, 76] { box(x, -41, 3, 41, cedar) }
            for i in 0..<4 {
                let x = i * 18 + 4
                box(x - 3, -36, 20, 1, cream)
                if day < 28 + Double(i) * 4 { continue }
                let shift = 60 * life.wind(home + Double(x) + 71)
                let u = Double(x)
                shape(
                    [0xd76559, 0xffefd8, 0x579db7, gold][i], u, -35, u + 12, -35, u + 12 + shift, -18, u + shift, -18)
                box(x + 2, -38, 2, 5, honey)
            }
            c.restoreGState()
        }
        for i in 0..<life.familyCount {
            let n = Double(i), june = i == 0
            let chase = !june && life.familyCount == 3 && day > 85 && day < 127
            let phase = june ? t * 0.22 : t * 0.53 + n * 0.44
            let range = Double(life.width) * (june ? 0.19 : 0.24)
            let stroll = sin(phase)
            let race = max(0, min(1, (day - 85) / 3, (127 - day) / 3))
            let motion = chase ? stroll * (1 - race) + race * sin(phase + (day - 85) * 0.66) : stroll
            let offset = range * motion + (june ? -80 : 124)
            let place = [36.0, 65, -32][i]
            let laundry = june ? wash : 0
            let line = 77 + min(58, max(0, (day - 27) * 4.5))
            let spot = offset * (1 - laundry) + line * laundry
            let supper = [-10.0, -84, -115][i]
            let x = home + (spot * (1 - meal) + supper * meal) * (1 - gather) + place * gather
            let velocity = cos(chase ? phase + (day - 85) * 0.66 : phase)
            let pace = min(1, abs(velocity) * 1.6) * (1 - gather) * (1 - meal) * (1 - laundry)
            let left = gather > 0.9 ? place > 0 : meal > 0.5 ? june : laundry > 0.5 ? false : velocity < 0
            let gait = x * (left ? -1 : 1) / 8
            let scale = june ? 1 : min(0.83, 0.56 + Double(max(0, life.built - Site.births[i])) / 1750)
            let coat = [0x247976, 0x3983a1, 0xeea52d][i]
            c.saveGState()
            c.translateBy(x: x, y: 137)
            c.scaleBy(x: left ? -scale : scale, y: scale)
            oval(-11, -2, 22, 4, ink, 0.32)
            for side in [-1.0, 1.0] {
                let p = side * (3 + 5 * sin(gait) * pace)
                let lift = max(0, side * cos(gait)) * 4 * pace
                if june {
                    c.saveGState()
                    c.translateBy(x: p, y: -lift)
                    box(-3, -11, 6, 10, ink)
                    box(-2, -7, 4, 5, umber)
                    box(-2, -6, 4, 1, cedar)
                    box(-3, -3, 9, 3, ink)
                    box(-2, -3, 7, 2, cedar)
                    c.restoreGState()
                } else {
                    oval(p - 3, -13 - lift, 6, 12, 0x33384c)
                    oval(p - 3, -4 - lift, 8, 4, umber)
                }
            }
            c.translateBy(x: 0, y: -2 * pace * pow(cos(gait), 2) + sin(t * 3 + n))
            let arm = 6 * sin(gait) * pace
            if june {
                c.saveGState()
                c.translateBy(x: 0, y: -32)
                c.rotate(by: 0.12 * pace - 0.05 * sin(t * 3.2) - 0.01 * arm)
                c.interpolationQuality = abs(c.ctm.a) > 1.5 ? .none : .low
                sprite(.relative(i), CGRect(x: -17, y: -2, width: 30, height: 26), pixels: true) { a in
                    a.shape(
                        ink, -10, 0, 10, 0, 12, 11, 9, 18, 4, 20, -5, 18, -10, 22, -15, 21, -12, 17, -16, 13, -12, 7)
                    a.shape(
                        0x543239, -9, 1, 9, 1, 11, 11, 8, 17, 4, 18, -5, 16, -10, 21, -13, 21, -10, 16, -15, 13, -11, 7)
                    a.shape(0xa94129, -9, 2, -4, 6, -10, 12, -7, 16, -11, 20, -10, 16, -14, 13)
                    a.shape(0xe37740, -10, 7, -9, 10, -13, 14, -13, 12)
                    a.shape(0x764032, 6, 6, 10, 11, 8, 16, 5, 17, 7, 13)
                }
                c.restoreGState()
                shape(ink, -8, -22, 8, -22, 7, -15, 11, -5, 2, -4, -11, -5, -7, -15)
                shape(coat, -7, -21, 7, -21, 6, -14, 9, -6, -9, -6, -6, -14)
                shape(0x124952, -6, -14, -3, -13, -5, -6, -9, -6)
                shape(0x50b7a3, 2, -13, 5, -14, 8, -6, 4, -6)
                shape(cream, -6, -21, 8, -21, 2, -16)
                box(1, -18, 2, 2, gold)
                shape(0x15585f, 0, -12, 3, -6, 0, -6)
                box(-8, -7, 16, 1, 0x8cd0ab)
                for x in [-6, -2, 2, 6] { box(x, -8, 1, 1, cream) }
                box(-6, -14, 13, 2, umber)
                box(0, -14, 4, 2, gold)
                box(1, -14, 2, 1, cedar)
                oval(-10 - arm, -21, 7, 10, coat)
                oval(-9 - arm, -20, 5, 5, 0x50b7a3)
                oval(-10 - arm, -14, 7, 3, cream)
                oval(-9 - arm, -12, 5, 5, 0xffbd87)
                c.saveGState()
                c.translateBy(x: 0, y: -44)
                c.rotate(by: 0.035 * sin(t * 2.7) - 0.06 * pace)
                c.interpolationQuality = abs(c.ctm.a) > 1.5 ? .none : .low
                Portrait.partner.draw(c, blink: t.truncatingRemainder(dividingBy: 4.7) < 0.15)
                c.restoreGState()
                if laundry < 0.5 && meal < 0.5 {
                    oval(5, -20, 6, 10, coat)
                    oval(7, -17, 5, 6, 0xffbd87)
                    oval(8, -13, 13, 9, umber)
                    oval(9, -13, 11, 7, cedar)
                    for k in 0...2 { oval(9 + Double(k) * 3, -16, 5, 5, k == 1 ? gold : 0xe74633) }
                    box(8, -12, 13, 2, honey)
                    for x in [10, 14, 18] { box(x, -11, 1, 5, honey) }
                    box(11, -15, 2, 1, cream)
                }
            } else {
                let hair = i == 1 ? 0x402631 : 0xb24b26
                box(-8, -23, 16, 15, ink)
                box(-7, -22, 14, 13, coat)
                box(-6, -14, 13, 2, cream)
                box(-6, -21, 3, 6, ink, 0.28)
                box(-5, -10, 10, 1, ink, 0.32)
                box(4, -21, 2, 5, cream, 0.44)
                box(1, -20, 2, 5, gold)
                oval(-9 - arm, -20, 6, 11, coat)
                oval(-9 - arm, -13, 6, 5, 0xffbd87)
                sprite(.relative(i), CGRect(x: -13, y: -46, width: 36, height: 41)) { art in
                    art.oval(-11, -41, 22, 21, ink)
                    art.oval(-9, -39, 19, 18, 0xffbe84)
                    art.oval(-11, -41, 20, 10, hair)
                    art.oval(-10, -37, 7, 13, hair)
                    art.box(-2, -30, 2, 3, ink)
                    art.box(6, -30, 2, 3, ink)
                    art.box(2, -24, 4, 1, umber)
                    art.box(-3, -26, 3, 2, 0xf88265)
                    art.box(-12, -38, 24, 5, coat)
                    art.oval(-5, -45, 8, 7, cream)
                }
            }
            if june && laundry > 0.9 {
                let lift = day < 44 ? 9 + 8 * cos((day - 28) * Double.pi / 2) : 0
                oval(6, -21 - lift, 7, 8 + lift, coat)
                oval(7, -24 - lift, 6, 6, 0xffbd87)
            }
            if meal > 0.7 {
                let y = -14 + 3 * cos(t * 4 + n)
                oval(4, y, 16, 7, 0x89b2b4)
                oval(4, y, 16, 3, cream)
                oval(7, y, 10, 2, 0xe38f30)
            }
            c.restoreGState()
        }
        if life.departed {
            let f = min(1, (life.finale - 32) / 1.4)
            c.saveGState()
            c.translateBy(x: life.position * 2, y: 137)
            c.setAlpha(f)
            oval(-12, -29, 24, 21, 0x47505b)
            box(-12, -20, 24, 20, 0x47505b)
            oval(-10, -28, 19, 17, 0x9badae)
            box(-10, -19, 19, 16, 0x83989c)
            box(-14, -4, 28, 4, 0x52626a)
            box(-4, -22, 3, 13, ink)
            box(-2, -22, 5, 2, ink)
            box(2, -20, 3, 9, ink)
            box(-2, -11, 5, 2, ink)
            oval(-13, -34, 21, 11, 0xe75b2d)
            box(-14, -28, 24, 4, 0xff9837)
            for i in -2...2 { oval(Double(i * 5), -6, 5, 5, i % 2 == 0 ? cream : gold) }
            c.restoreGState()
        }
    }
}
