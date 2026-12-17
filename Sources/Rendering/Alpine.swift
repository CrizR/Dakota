import AppKit

extension Art {
    // Draw the lit face, shaded ridges, then broken snowfields in summit-local coordinates.
    private func summit(_ x: Double, _ height: Double, _ breadth: Double, _ mirror: Bool) {
        c.saveGState()
        defer { c.restoreGState() }
        c.translateBy(x: x, y: 134 - height)
        c.scaleBy(x: (mirror ? -1 : 1) * breadth / 100, y: height / 100)
        let tilt = sin(height * 0.47) * 0.29
        c.concatenate(CGAffineTransform(a: 1, b: 0, c: tilt, d: 1, tx: 0, ty: 0))
        let lit = mirror == (sunSide < 0)
        let light = lit ? 0x9aacb8 : 0x4d6280
        let shade = lit ? 0x394c6d : 0x91a2b4
        shape(
            light, -100, 100, -71, 70, -61, 66, -40, 39, -32, 37, -20, 18, -15, 19, 0, 0,
            14, 20, 20, 18, 36, 42, 45, 45, 60, 67, 75, 72, 100, 100)
        shape(
            shade, 0, 0, 14, 20, 20, 18, 36, 42, 45, 45, 60, 67, 75, 72, 100, 100,
            27, 100, 19, 75, 24, 71, 9, 43, 11, 36, 2, 21)
        shape(0x526e83, -82, 100, -42, 55, -39, 58, -16, 27, -27, 55, -47, 77, -46, 72)
        shape(0x344e68, -50, 100, -13, 49, -9, 50, 2, 21, -2, 46, -9, 56, -6, 59, -20, 86)
        shape(0x6a8497, 3, 28, 20, 68, 11, 64, 26, 100, -4, 100, 6, 59, 1, 54)
        shape(0x93a8b3, 19, 23, 43, 58, 36, 53, 62, 83, 24, 50)
        shape(0xb0c5cc, -61, 70, -32, 39, -45, 62, -42, 58, -72, 91)
        shape(
            lit ? 0xfff9ed : 0x92b4d4, 0, 0, -15, 19, -20, 18, -32, 37, -40, 39, -55, 61, -33, 44, -39, 55,
            -22, 38, -19, 40, -10, 21, -13, 35, -6, 28, -9, 43, 2, 21, 8, 26)
        shape(
            lit ? 0x98b8d8 : 0xfff6e5, 0, 0, 14, 20, 20, 18, 36, 42, 45, 45, 52, 56, 36, 49, 32, 42, 30, 45,
            19, 28, 21, 38, 11, 27, 19, 51, 5, 32, 6, 27, 1, 18)
        shape(0xf7ffff, -6, 11, 0, 0, 4, 13, 0, 10, -3, 20)
        shape(0xe4f4f8, -27, 49, -19, 43, -34, 64)
        shape(0xdfecf0, 27, 40, 38, 53, 45, 65)
        shape(lit ? 0xd9eeef : 0x7594af, -11, 16, -20, 34, -16, 24, -25, 37, -19, 23)
        shape(lit ? 0xf3f4e4 : 0x93b4c3, -43, 54, -47, 68, -62, 77, -52, 68)
        shape(lit ? 0x6c91b4 : 0xe7f5ff, 8, 17, 21, 27, 30, 41, 19, 31, 17, 33)
        shape(0x47647e, 15, 52, 19, 56, 27, 75, 10, 45, 14, 48, 10, 35)
        shape(0xcde2ed, -24, 57, -28, 68, -35, 75, -32, 68, -41, 77)
        shape(0x9dbbc9, -4, 53, 1, 40, -1, 51, -16, 76)
        // Break the snow line into ledges that follow the slope on each face.
        for side in [-1.0, 1.0] {
            let bright = (side < 0) == lit
            for i in 1...26 {
                let n = Double(i)
                let y = 18 + 49 * (0.5 + 0.5 * sin(height + n * 4.3))
                let x = side * y * (0.13 + 0.56 * abs(sin(n * 9.6 + height)))
                let run = side * (2 + 6 * abs(cos(n)))
                c.setAlpha(0.26 + 0.28 * abs(cos(y)))
                let color = i % 3 == 0 ? 0x334866 : bright ? 0xf8fbec : 0xacc9df
                shape(color, x, y, x + run * 0.64, y + 3, x + run, y + 9, x + run * 0.43, y + 4)
            }
        }
    }

    func alps(_ width: Double) {
        let scale = min(1, width / 1550)
        // Diffuse blue ridges behind the sharper snow line.
        for i in 0..<Int(width) {
            let x = Double(i)
            let far = 53 + 9 * sin(x / 93) + 6 * cos(x / 29) + 3 * sin(x / 9) + 1.9 * cos(x / 3)
            let top = Int(137 - (137 - far) * min(1, min(x, width - x) / 200))
            for dy in stride(from: 0, through: 18, by: 3) where top + dy < 142 {
                box(i, top + dy, 1, 142 - top - dy, 0x8eabc4, 0.06)
            }
            let ridge = 74 + 12 * sin(x / 72) + 9 * cos(x / 43) + 4 * sin(x / 14) + 1.3 * cos(x / 3)
            let y = Int(138 - (138 - ridge) * min(1, min(x, width - x) / 190))
            box(i, y, 1, 142 - y, 0x7c9eb3, 0.38)
        }
        summit(width * 0.145, 91, 137 * scale, true)
        summit(width * 0.226, 103, 140 * scale, false)
        summit(width * 0.185, 128, 148 * scale, false)
        if width > 1250 {
            summit(width * 0.395, 80, 128 * scale, true)
            summit(width * 0.433, 103, 117 * scale, false)
        }
        summit(width * 0.79, 86, 159 * scale, false)
        summit(width * 0.881, 94, 133 * scale, true)
        summit(width * 0.841, 130, 176 * scale, true)
        summit(width * 0.806, 100, 94 * scale, false)
        c.saveGState()
        c.setBlendMode(.sourceAtop)
        gradient(31, 135, [(0xabc4d6, 0), (0xa1c2d4, 0.35), (0xc8dfdb, 0.78)])
        c.restoreGState()
    }

    func saplings(_ life: Life, _ sky: Sky, shaken: Int?, age: Double) {
        for i in 0..<4 {
            let growth = life.growth(i)
            let h = life.treeHeight(i)
            let x = life.layout.tree(i) * 2
            c.saveGState()
            c.translateBy(x: x, y: 135)
            let shake = shaken == i ? max(0, 1 - age) * 0.22 * sin(age * 31) : 0
            let down = life.fallen == i
            let cutting = !down && life.gathering && !life.stone && life.timberSite == i
            let fall =
                down
                ? (life.event == .storm ? min(1, pow(max(0, life.eventTime - 5.5), 2)) : 1)
                : cutting ? pow(life.taskFraction, 7) : 0
            let jolt = cutting ? 0.064 * pow(sin(life.taskFraction * 5 * Double.pi), 8) : 0
            let lean = (shake + life.wind(x)) * (1 - fall) + (x < Double(life.width) ? 1 : -1) * (fall * 1.41 + jolt)
            c.rotate(by: lean)
            c.scaleBy(x: h / 110, y: h / 110)
            sprite(.orchard(i), CGRect(x: -32, y: -110, width: 64, height: 110)) {
                $0.orchardTree(i, sprites?.snow ?? 0, sky.season)
            }
            c.restoreGState()
            if i == 1 && !casting && growth > 0.75 && !down && fall == 0 && sky.weight(.winter) < 1 {
                c.saveGState()
                c.translateBy(x: x + sin(lean) * h * 0.57 + 10, y: 135 - h * 0.57 * cos(lean))
                c.setAlpha(min(1, (growth - 0.75) * 4) * (1 - fall))
                c.setAlpha(1 - sky.weight(.winter))
                nest(life.time - (life.planted?[i] ?? 0))
                c.restoreGState()
            }
            let fruit = sky.weight(.summer) + sky.weight(.autumn)
            let bloom = sky.weight(.spring)
            if growth > 0.35 && !down && fruit + bloom > 0 {
                for j in 0...3 {
                    let n = Double(j), f = shaken == i ? max(0, age - n * 0.08) : 0
                    let base = h * (0.45 + 0.12 * n)
                    let drop = f > 5 ? 0 : min(base - 4, f * f * 127)
                    let dx = (j % 2 == 0 ? -1.0 : 1.0) * ((6 + n) * h / 100 + (f > 5 ? 0 : min(1, f) * 14))
                    let y = 135 - base + drop + (drop == 0 ? base * (1 - cos(lean)) + dx * sin(lean) : 0)
                    let a = f < 1.7 ? 1 : min(1, max(0, (f - 6) / 3) + max(0, 2.7 - f))
                    let px = x + dx + (drop == 0 ? base * sin(lean) + dx * (cos(lean) - 1) : 0)
                    if fruit > 0 {
                        oval(px - 3.4, y - 2.6, 6.8, 6.4, 0xa42f2b, a * fruit)
                        oval(px - 3, y - 3, 5.4, 4.9, 0xf86435, a * fruit)
                        oval(px, y - 4.4, 3.6, 2.1, 0xbad550, a * fruit)
                    }
                    if bloom > 0 { oval(px - 3, y - 3, 6, 5, 0xffc3d6, a * bloom) }
                    oval(px - 2, y - 2, 2, 2, 0xffedab, a * (fruit + bloom))
                }
            }
        }
    }

    private func orchardTree(_ i: Int, _ snow: Double, _ season: Season) {
        shape(umber, -4, 0, -1, -67, 2, -84, 3, 0)
        shape(bark, -2, 0, -1, -58, 1, -34, 1, 0)
        let autumn = season == .autumn
        for tier in 0..<7 {
            let n = Double(tier)
            let side = tier % 2 == 0 ? -1.0 : 1.0
            let x = side * (17 - 2 * n + 2 * sin(n + Double(i)))
            let y = -48 - 7.9 * n
            shape(bark, -2, y + 22, x, y + 4, x + side * 6, y - 9, x + side * 2, y + 4, 2, y + 22)
            shape(bark, x, y + 5, x - side * 4, y - 9, x + side * 2, y + 5)
            let leaves = 1 - snow
            if leaves > 0 {
                oval(x - 12, y - 12, 25, 26, autumn ? 0x953e23 : 0x164835, leaves)
                for j in 0..<19 {
                    let a = Double(j) * 2.4 + Double(i)
                    let r = 2.4 * sqrt(Double(j))
                    let dx = r * cos(a), dy = r * sin(a)
                    let bright = dy + dx * sunSide < -3
                    let green = bright ? 0x9bbf4b : j % 2 == 0 ? 0x529644 : 0x357337
                    let color = autumn ? (bright ? gold : 0xdd6925) : green
                    oval(x + dx - 4, y + dy - 3.5, 8, 6.5, color, leaves)
                    if bright {
                        oval(x + dx - 3, y + dy - 4, 4, 2, season == .spring ? 0xffdcdb : 0xe3ef89, leaves * 0.83)
                    } else {
                        oval(x + dx - 2, y + dy + 1, 4, 2.5, autumn ? 0x873728 : 0x164739, leaves * 0.49)
                    }
                }
            }
            if snow > 0 {
                shape(0xe6f7ff, 0, y + 19, x, y + 1, x + side * 5, y - 6, x, y + 6, 0, y + 21)
                oval(x - 5, y, 11, 4, 0xe6f7ff, snow)
            }
        }
    }
}
