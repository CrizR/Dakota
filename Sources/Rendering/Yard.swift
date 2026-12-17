import AppKit

extension Art {
    func yard(_ life: Life, _ sky: Sky) {
        let t = life.time
        for project in Project.allCases {
            let underWay = life.activity == .build && life.project == project
            guard project.rawValue < (life.improvements ?? 0) || underWay else { continue }
            c.saveGState()
            defer { c.restoreGState() }
            let center = life.layout.center(project)
            let scale = project == .porch ? 1 : life.layout.scale(at: center)
            c.translateBy(x: center * 2, y: 137)
            c.scaleBy(x: scale, y: sqrt(scale))
            if underWay {
                let height = life.buildFraction * [25.0, 31, 56, 51, 45][project.rawValue]
                c.clip(to: CGRect(x: -55, y: -height, width: 110, height: height + 3))
            }
            sprite(.yard(project), CGRect(x: -36, y: -56, width: 72, height: 58), pixels: true) {
                $0.yardPiece(project)
            }
            if project == .garden {
                let snow = sky.weight(.winter)
                if snow > 0 { box(-28, -13, 56, 4, 0xe7f6ff, snow) }
                let growth = 0.45 * sky.weight(.spring) + sky.weight(.summer) + sky.weight(.autumn)
                if growth > 0 && life.activity != .sow {
                    for i in 0..<5 {
                        let x = Double(i * 11 - 22)
                        let top = -9 - 14 * growth
                        shape(sage, x, -9, x - 6, top, x, top + 4, x + 5, top - 2, x + 3, -9)
                        if life.activity != .harvest {
                            oval(
                                x - 4, -16, 9, 8, i % 2 == 0 ? 0xed5c36 : 0xffaf37,
                                sky.weight(.summer) + sky.weight(.autumn))
                        }
                    }
                }
            }
            if project == .hammock {
                c.setShouldAntialias(true)
                for (color, offset, depth) in [(0xab4336, 0.0, 6.0), (cream, 1.0, 2.0)] {
                    let low = 7.0 + 5 * sin(t * 3.1) + offset
                    let end = -26.0 + offset
                    fill(color)
                    c.move(to: CGPoint(x: -34, y: end))
                    c.addQuadCurve(to: CGPoint(x: 34, y: end), control: CGPoint(x: 0, y: low))
                    c.addLine(to: CGPoint(x: 34, y: end + depth))
                    c.addQuadCurve(to: CGPoint(x: -34, y: end + depth), control: CGPoint(x: 0, y: low + depth))
                    c.fillPath()
                }
            }
        }
        let rock = Double(life.layout.seat * 2)
        c.saveGState()
        c.translateBy(x: rock, y: 0)
        c.scaleBy(x: life.layout.scale(at: rock / 2), y: 1)
        c.translateBy(x: -rock, y: 0)
        shape(0x394950, rock - 19, 136, rock - 15, 126, rock - 6, 121, rock + 10, 122, rock + 18, 131, rock + 15, 138)
        shape(0x647777, rock - 18, 135, rock - 15, 126, rock - 6, 121, rock + 10, 122, rock + 5, 134)
        shape(0xabb5a6, rock - 15, 126, rock - 6, 121, rock + 10, 122, rock + 3, 126, rock - 5, 125, rock - 10, 130)
        c.restoreGState()
        if !casting && (life.stage >= 1 || life.activity == .cook)
            && life.scar?.contains(Double(life.width - 76) / Double(life.width * 2)) != true
        {
            let x = Double(life.width - 76)
            let flicker = 0.88 + 0.12 * sin(t * 11)
            halo(amberLight, x, 115, 98, 51, 0.53 * flicker)
            for i in -3...3 { oval(x + Double(i * 5) - 4, 131, 9, 6, 0x65585a) }
            c.setShouldAntialias(true)
            for i in -2...2 {
                let n = Double(i)
                let h = (21 - abs(n) * 4 + 5 * sin(t * 14 + n * 4)) * flicker
                flame(x + n * 4, 131, h, 5, 3 * sin(t * 7 + n), 5 * cos(t * 12 + n))
                let f = (t * 1.4 + abs(n * 0.39)).truncatingRemainder(dividingBy: 1)
                oval(x + n * 4 + f * 8, 125 - 35 * f, 1.5, 2, gold, 1 - f)
            }
            c.setShouldAntialias(false)
            if life.activity == .cook {
                if !life.stolenDinner { oval(x + 16, 129, 15, 8, 0xab4423); oval(x + 26, 131, 7, 3, cream) }
                box(Int(x) - 11, 105, 22, 9, ink)
                box(Int(x) - 13, 105, 26, 2, 0xa9bbc1)
                smoke(Int(x), 105, t, 0.85)
            }
        }
    }

    private func yardPiece(_ project: Project) {
        oval(-32, -5, 64, 7, ink, 0.32)
        switch project {
        case .garden:
            box(-29, -10, 58, 10, umber)
            box(-28, -7, 56, 4, cedar)
            for x in [-28, 24] { box(x, -14, 4, 15, honey); box(x + 1, -7, 2, 2, umber) }
            for x in stride(from: -21, to: 21, by: 10) {
                box(x, -6, 6, 1, honey, 0.52)
                box(x + 1, -11, 8, 2, 0x513528)
            }
        case .hammock:
            for x in [-35, 32] { box(x, -31, 4, 31, umber); box(x, -31, 2, 31, honey) }
        case .outhouse:
            box(-14, -43, 28, 43, umber)
            for x in stride(from: -12, to: 12, by: 5) { box(x, -42, 4, 41, cedar) }
            shape(0x244443, -20, -40, 0, -56, 20, -40)
            shape(honey, -20, -40, 0, -56, 20, -40, 0, -51)
            roofShade(0, -40, 20, 16)
            box(-10, -36, 20, 35, bark)
            for x in [-8, -3, 2, 7] { box(x, -36, 1, 35, umber, 0.63) }
            for y in [-31, -7] { box(-12, y, 5, 2, ink); box(-11, y, 2, 1, honey) }
            box(-13, -40, 26, 4, ink, 0.41)
            oval(-5, -33, 10, 10, cream)
            oval(-2, -35, 10, 10, bark)
            box(6, -18, 3, 3, gold)
        case .workshop:
            box(-28, -33, 56, 33, umber)
            for x in [-26, 20] { box(x, -32, 6, 32, cedar); box(x, -32, 2, 32, honey) }
            shape(0x23463f, -34, -32, -14, -51, 21, -51, 34, -32)
            for i in 0..<4 { box(-32 + i * 5, -35 - i * 4, 64 - i * 8, 2, 0x60907a) }
            roofShade(0, -32, 33, 19, 17)
            box(-29, -17, 58, 4, honey)
            box(-29, -17, 58, 1, cream)
            box(-29, -13, 58, 3, ink, 0.43)
            for x in [-17, -9, 0, 13] {
                box(x, -30, 2, 11, cedar)
                box(x - 2, -30, 7, 4, 0xc6cec9)
            }
            for i in 0...4 { oval(Double(i * 7 - 15), -9, 8, 8, cedar); oval(Double(i * 7 - 14), -8, 5, 5, honey) }
        case .porch:
            box(-15, -9, 40, 5, bark)
            box(-15, -10, 40, 2, honey)
            for x in [-9, 4, 17] { box(x, -21, 3, 21, umber) }
            box(-10, -22, 32, 3, cedar)
            box(17, -34, 4, 34, honey)
            shape(fir, -13, -45, 26, -35, 28, -31, -13, -39)
            shape(0x559377, -13, -45, 26, -35, 27, -34, -13, -42)
            box(9, -34, 7, 10, umber)
            box(10, -34, 5, 8, gold)
            box(11, -32, 3, 5, cream)
        }
    }

    func dog(_ life: Life) {
        guard let dog = life.dogX else { return }
        let t = life.time, happy = life.visitingDog
        let run = !happy && abs(life.dogTarget - dog) > 1
        let stride = (life.dogTarget < dog ? -dog : dog) / 4.5
        let bounce = happy ? 8 * abs(sin(life.petAge * 8)) : 0
        c.saveGState()
        defer { c.restoreGState() }
        c.translateBy(x: dog * 2, y: 137)
        if (run ? life.dogTarget : life.position) < dog { c.scaleBy(x: -1, y: 1) }
        oval(-15, -3, 30, 5, ink, 0.3)
        c.translateBy(x: 0, y: -bounce)
        legs(
            stride, pace: run ? 1 : 0, hips: 7, height: 11, reach: 8, thickness: 2.7, far: umber, near: honey,
            paws: cream)
        c.translateBy(x: 0, y: run ? -2.6 * pow(cos(stride), 2) : 0.85 * sin(t * 4))
        let tail = -20 + 5 * sin(t * (happy ? 21 : 8))
        shape(0x995125, -9, -9, -21, tail, -16, tail - 3, -5, -13)
        shape(cream, -21, tail, -16, tail - 3, -14, tail + 1, -17, tail + 3)
        oval(-13, -17, 25, 13, 0xa7542c)
        oval(-13, -17, 24, 10, 0xe69043)
        oval(-10, -17, 13, 8, 0x694031)
        oval(4, -16, 9, 11, 0xffe6c0)
        shape(0xffba69, -12, -15, -9, -18, 0, -18, 4, -16, -3, -16)
        box(4, -17, 11, 4, 0xc13737)
        box(6, -16, 7, 1, 0xff814b)
        oval(9, -14, 4.5, 4.5, gold)
        oval(10, -13, 2, 1.5, cream)
        c.translateBy(x: 9, y: -16)
        c.rotate(by: run ? 0.09 * sin(stride) : -0.18 + 0.18 * sin(t * 3))
        c.translateBy(x: -9, y: 16)
        oval(5, -26, 16, 12, 0xe69649)
        oval(12, -21, 13, 7, 0xffe7bd)
        oval(21, -22, 5, 4, ink)
        oval(15, -24, 3.2, 3.2, ink)
        oval(16.5, -23.5, 1.1, 1.1, cream)
        oval(run ? 1 + 2 * sin(stride) : 3, -25, 7, run ? 10 + 3 * cos(stride) : 13, umber)
        if life.stolenDinner {
            oval(18, -17, 15, 8, 0xab4423)
            oval(28, -15, 7, 3, cream)
            oval(33, -17, 4, 7, cream)
        }
        if life.activity == .gift && life.visit >= 3 && life.visit < 7.3 {
            crown(21, -12 + min(1, max(0, (life.visit - 7) / 0.3)) * 12)
        }
        if happy && !casting {
            oval(18, -16, 4, 5, 0xff8c88)
            c.translateBy(x: 10, y: -30 - life.petAge * 9)
            c.setAlpha(min(1, 2.2 - life.petAge))
            shape(0xff4667, -7, -5, -4, -9, 0, -6, 4, -9, 7, -5, 0, 3)
        }
    }

    func hobbies(_ life: Life) {
        let x = life.position * 2, t = life.visit
        switch life.activity {
        case .swim:
            let dx = x + life.swimOffset
            for i in [-1.0, 1] {
                let stroke = t * 5 + i * 1.57
                oval(dx + i * (13 + 5 * cos(stroke)), 118 + 4 * sin(stroke), 8, 5, 0xffc082)
                oval(dx + i * 21 - 11, 123 + sin(stroke), 22, 2, 0xd2ffff)
            }
        case .sow, .harvest:
            for i in 0..<5 {
                let px = life.gardenX * 2 + Double(i - 2) * 11 * life.layout.scale(at: life.gardenX)
                let progress = max(0, min(1, (t - Double(i) * 2) / 1.5))
                if life.activity == .sow {
                    oval(px - 7, 132, 14, 5, bark)
                    oval(px - 6, 132 - 12 * progress, 7, 12 * progress, 0x91d355)
                    oval(px, 132 - 8 * progress, 7, 8 * progress, 0x529340)
                    oval(x + 14 + (px - x - 14) * progress, 125 + 7 * progress, 3, 3, gold, 1 - progress)
                } else {
                    let u = px - progress * (px - x + 17), v = 130 - 18 * sin(progress * .pi) + Double(i % 2) * 3
                    oval(u - 1, v - 9, 3, 6, pine)
                    oval(u - 8, v - 5, 16, 11, 0xdd550d)
                    oval(u - 4, v - 6, 8, 12, 0xff9822)
                }
            }
        case .wood:
            let impact = max(0, min(1, (life.hammerPhase - 0.42) * 3.5))
            oval(x + 14, 126, 28, 11, umber)
            oval(x + 14, 123, 28, 7, honey)
            for side in [-1.0, 1] {
                let half = x + 28 + side * (3 + impact * 7)
                oval(half - 3, 111 + impact * 8, 7, 14, cedar)
                oval(half - 3, 111 + impact * 8, 7, 4, 0xffcf84)
            }
            for i in 0...min(7, Int(t / 1.5)) {
                let u = Int(x) + 39 + i % 3 * 7, v = 130 - i / 3 * 7
                box(u, v, 16, 7, umber)
                oval(Double(u), Double(v), 7, 7, honey)
            }
        case .snowman: snowman(life, t)
        case .mend:
            for side in [0, 13] { box(Int(x) + side - 4, 84, 3, 53, cedar) }
            for i in 0..<7 { box(Int(x) - 4, 89 + i * 7, 16, 2, honey) }
        case .stars, .paint:
            c.saveGState()
            c.translateBy(x: x + 23, y: 137)
            if life.activity == .stars { telescope(t) } else { easel(t) }
            c.restoreGState()
        case .gift: if t >= 7.3 { crown(x + 17, 137) }
        case .fish:
            let tip = x + 38 + 5 * sin(t * 3.4)
            shape(umber, x + 8, 125, tip, 77, x + 12, 124)
            shape(cream, tip, 77, tip + 1, 77, x + 47, 121, x + 46, 121)
            oval(x + 43, 118 + sin(t * 5), 7, 5, 0xed4936)
            oval(x + 38, 121, 17, 2, 0xe0ffff, 0.72)
            if t > 8 {
                let y = 119 - 19 * max(0, sin((t - 8) * 2))
                oval(x + 47, y, 11, 6, 0xbce8df)
                shape(0x799593, x + 55, y + 3, x + 62, y - 2, x + 62, y + 7)
            }
        case .nap:
            guard !casting else { return }
            for i in 0...2 {
                let f = (t * 0.45 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                let a = x - 15 + sin(f * 8) * 4, y = 110 - 28 * f
                c.setAlpha(sin(f * .pi))
                shape(cream, a, y, a + 8, y, a + 3, y + 6, a + 8, y + 6, a + 8, y + 8, a, y + 8, a + 5, y + 2, a, y + 2)
            }
            c.setAlpha(1)
        case .cook:
            let p = x + 33 + 5 * sin(t * 4)
            shape(honey, x + 8, 120, x + 10, 123, p, 105, p + 2, 102)
        default: break
        }
    }
}

extension Art {
    func snowman(_ life: Life, _ t: Double) {
        let x = life.layout.snowman * 2
        c.saveGState()
        defer { c.restoreGState() }
        c.translateBy(x: x, y: 0)
        c.scaleBy(x: life.layout.scale(at: x / 2), y: 1)
        c.translateBy(x: -x, y: 0)
        for i in 0..<3 {
            let f = min(1, max(0, (t - Double(i) * 3) / 2))
            let r = Double(14 - i * 3) * f
            let y = [137.0, 117, 101][i]
            oval(x - r, y - r * 2, 2 * r, 2 * r, 0xa8d6e2)
            oval(x - r, y - r * 2, 1.7 * r, 1.7 * r, 0xf5ffff)
        }
        if t > 8 {
            oval(x - 5, 90, 2, 3, ink)
            oval(x + 2, 90, 2, 3, ink)
            shape(0xff7f2b, x - 2, 93, x - 13, 95, x - 2, 96)
            for i in 0...2 { oval(x - 2, 106 + Double(i) * 7, 4, 4, ink) }
        }
        if t > 10 {
            oval(x - 10, 98, 20, 5, 0xd24332)
            oval(x + 5, 99, 5, 14, 0xe75036)
        }
    }
}
