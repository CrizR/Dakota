import AppKit

extension Art {
    func fill(_ color: Int, _ alpha: Double = 1) {
        if casting { c.setFillColor(gray: 1, alpha: alpha); return }
        c.setFillColor(
            red: Double(color >> 16) / 255, green: Double(color >> 8 & 255) / 255,
            blue: Double(color & 255) / 255, alpha: alpha)
    }
    func oval(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: Int, _ alpha: Double = 1) {
        fill(color, alpha)
        c.fillEllipse(in: CGRect(x: x, y: y, width: w, height: h))
    }
    func shape(_ color: Int, _ points: Double...) {
        fill(color)
        c.beginPath()
        c.move(to: CGPoint(x: points[0], y: points[1]))
        for i in stride(from: 2, to: points.count, by: 2) { c.addLine(to: CGPoint(x: points[i], y: points[i + 1])) }
        c.closePath()
        c.fillPath()
    }

    // Stable variations keep every tree rooted when the Dock changes size.
    func wilderness(_ planting: Planting, terrain: Art, evening: Art, season: Season) {
        let width = planting.land.width * 2
        let w = Double(width)
        for slope in [terrain, evening] {
            slope.alps(w)
            slope.c.saveGState()
            slope.c.setBlendMode(.destinationOut)
            slope.gradient(0, 142, [(0, 0.09), (0, 0.14), (0, 0.55), (0, 0.32)])
            slope.c.restoreGState()
            for i in 0..<width {
                let x = Double(i)
                let edge = min(1, min(x, w - x) / 155)
                let ridge = 96 + 9 * sin(x / 95) + 8 * cos(x / 42) + 5 * sin(x / 21)
                let y = 138 - (138 - ridge) * edge
                slope.box(i, Int(y), 1, 142 - Int(y), 0x3a666c, 0.81)
                let fold = Int(y + 14 + 8 * sin(x / 39) + 3 * cos(x / 13))
                if fold < 142 { slope.box(i, fold, 1, 142 - fold, 0x254957, 0.57) }
                if i % 4 == 0 {
                    let h = edge * (9 + 5 * cos(x / 11) + 4 * sin(x * 38))
                    slope.shape(0x496f74, x - 3, y + 2, x, y - h, x + 3, y + 2)
                }
                slope.box(i, 133 + i % 3, 1, 9, 0x443c39)
            }
        }
        meadow(planting, season: season)
    }

    func meadow(_ planting: Planting, season: Season) {
        let width = planting.land.width * 2
        let w = Double(width)
        var seed: UInt64 = 1987
        func random(_ n: Double) -> Double {
            seed = 6364136223846793005 &* seed &+ 1
            return Double(seed >> 32) / 4294967296 * n
        }
        func conifer(_ x: Double, _ base: Double, _ h: Double, _ shade: Int, _ sun: Int) {
            let top = base - h
            shape(shade, x - 1.6, base, x, top, x + 1.8, base)
            for i in 1...13 {
                let y = top + Double(i) * h / 17
                for side in [-1.0, 1.0] {
                    let len = side * (y - top) * (0.12 + random(0.16))
                    let tip = y + h * (0.03 + random(0.075))
                    shape(shade, x, y - h * 0.12, x + len, tip, x, y + h * 0.08)
                    if season == .winter && i % 2 == 0 {
                        shape(0xc5e6ed, x, y - h * 0.14, x + len, tip, x, y - h * 0.04)
                    }
                    for j in 1...5 {
                        let f = Double(j) / 6
                        let px = x + f * len, py = y + (tip - y) * f - h * 0.03
                        shape(
                            side < 0 && j % 2 == 0 ? sun : shade, px, py - h * 0.026, px + len * 0.39,
                            py + random(h * 0.09), px, py + 0.04 * h)
                    }
                }
            }
        }
        let far: Int, pine: Int, tips: Int, soil: Int, grass: Int, straw: Int
        let crowns: [[Int]]
        switch season {
        case .spring:
            (far, pine, tips, soil, grass, straw) = (0x549580, 0x225746, 0x78aa59, 0x527d43, 0x8ac656, 0xd7ed76)
            crowns = [
                [0x753f5d, 0xb65076, 0xed85a3, 0xffb8c2, 0xffede1],
                [0x85536b, 0xc58092, 0xffb5bd, 0xffdcd5, 0xfffaf2],
                [0x37633a, 0x639643, 0x95c752, 0xc9e974, 0xf1f295],
            ]
        case .summer:
            (far, pine, tips, soil, grass, straw) = (0x277365, 0x0a4437, 0x379455, 0x31612d, 0x64a035, 0xb1ce43)
            crowns = [
                [0x0c4431, 0x176236, 0x309043, 0x72ba3d, 0xbbd95a],
                [0x0b4037, 0x146341, 0x228c4e, 0x52b461, 0x9ad658],
                [0x254623, 0x406c28, 0x679831, 0x96bf35, 0xdedc53],
            ]
        case .autumn:
            (far, pine, tips, soil, grass, straw) = (0x937249, 0x373f2d, 0x957032, 0x824024, 0xc37527, 0xffbc46)
            crowns = [
                [0x672235, 0x98222a, 0xcf3024, 0xf24a22, 0xff8e30],
                [0x793919, 0xb25a12, 0xf89c13, 0xffcf30, 0xffed84],
                [0x71312a, 0xa63e17, 0xe25b0f, 0xff9224, 0xffbe52],
            ]
        case .winter:
            (far, pine, tips, soil, grass, straw) = (0x7798ac, 0x284657, 0x739eb5, 0x8dabcb, 0xc2e0ec, 0xf5fcff)
            crowns = []
        }
        func farBank(_ x: Double) -> Double {
            let ridge = 110 + 5 * sin(x / 69) + 3 * cos(x / 23)
            return 137 - (137 - ridge) * min(1, min(x, w - x) / 100)
        }
        for x in stride(from: 16.0, to: w - 24, by: 15) {
            let h = min(19 + random(28) + 14 * sin(x / 56), min(x, w - x) * 0.8)
            let root = x + random(10)
            conifer(root, farBank(root) + 3, h * 0.84, far, tips)
        }
        func broadleaf(_ x: Double, _ h: Double) {
            // Thin branching trunks and clusters of backlit leaves.
            let top = 136 - h * 0.72
            let radius = min(26, h * 0.4)
            oval(x - 13, 133, 27, 6, 0x172f39, 0.42)
            shape(0x493c33, x - 10, 137, x, 127, x + 10, 137, x + 1, 135)
            shape(0x493c33, x - 5, 138, x - 2, 121, x - 4, top + 14, x + 1, top - 10, x + 1, 117, x + 4, 138)
            shape(0x947253, x - 3, 137, x - 2, 121, x - 4, top + 14, x, 118)
            for side in [-1.0, 1.0] {
                let fork = top + radius * 0.76
                shape(
                    0x4d4436, x, 124, x + side * 11, fork, x + side * radius, top - 1,
                    x + side * 11, fork - 5, x + side * 10, top, x + side * 8, fork - 2, x, 114)
            }
            if season == .winter {
                for side in [-1.0, 1.0] {
                    for j in 0..<3 {
                        let y = top + radius * (0.85 - Double(j) * 0.48 + random(0.24))
                        let tip = x + side * radius * (0.81 + random(0.56) - Double(j) * 0.23)
                        let mid = x + (tip - x) * (0.39 + random(0.35))
                        let fork = y - radius * (0.19 + random(0.43))
                        let end = fork - radius * (0.09 + random(0.4))
                        shape(0x364857, x, y + 4, mid, fork + 2, tip, end, mid, fork - 1, x, y - 1)
                        let twig = mid + random(12) - 6
                        shape(0x364857, mid - 1, fork + 1, twig, end - 7, mid + 1, fork + 1)
                        shape(0x364857, twig, end - 7, twig + side * 6, end - 13, twig, end - 4)
                        shape(0xe6f6ff, x, y - 1, mid, fork - 2, tip, end, mid, fork + 0.5, x, y + 1)
                        if random(1) < 0.62 { oval(mid - 4, fork - 3, 8, 4, 0xf5fcff) }
                    }
                }
                return
            }
            let palette = crowns[Int(x) % crowns.count]
            for i in 0..<12 {
                let angle = Double(i) * 2.4
                let dx = radius * cos(angle) * (1 - Double(i) / 17)
                let cy = top + radius * (0.45 * sin(angle) - Double(i) / 12)
                let size = radius * (season == .summer ? 0.58 : 0.4) + random(radius * 0.23)
                oval(x + dx - size, cy - size * 0.62, size * 2, size * 1.38, palette[i / 5])
                for _ in 0..<33 {
                    let a = random(6.28), r = size * sqrt(random(1))
                    let u = r * cos(a), v = r * sin(a), d = 2 + random(6)
                    let tone = min(4, max(0, Int(1.4 + random(1.6) - (u + v * 2) / size)))
                    let px = x + dx + u, py = cy + v * 0.76
                    oval(px - d / 2, py - d / 2, d, d * 0.72, palette[tone])
                    if d > 4 {
                        let tip = px + cos(a) * d * 0.87
                        shape(palette[min(4, tone + 1)], px - d * 0.37, py - 1, tip, py - d * 0.67, px + 1, py)
                    }
                }
            }
        }
        // A second stand sits on the far ridge, behind the water and rooftops.
        c.saveGState()
        c.setAlpha(0.66)
        for i in stride(from: 90, to: width - 76, by: 113) {
            let x = Double(i) + 21 * sin(Double(i))
            seed = UInt64(i) * 1451
            c.saveGState()
            c.translateBy(x: x, y: farBank(x) + 5)
            c.scaleBy(x: 0.72, y: 0.72)
            c.translateBy(x: -x, y: -138)
            let peak = min(abs(x - w * 0.185), abs(x - w * 0.433), abs(x - w * 0.841))
            broadleaf(x, min(42 + random(39), 41 + peak * 0.54))
            c.restoreGState()
        }
        c.restoreGState()
        for i in 0..<width {
            let y = Int(farBank(Double(i))) + i % 3
            box(i, y, 1, 142 - y, far, 0.71)
            box(i, y, 1, 2, season == .winter ? 0xc5e6ed : tips, 0.63)
        }
        // Separate seeds keep tree positions fixed as leaves come and go.
        for x in planting.trees {
            seed = UInt64(x) * 1987
            let peak = min(abs(x - w * 0.185), abs(x - w * 0.433), abs(x - w * 0.841))
            let h = min(51 + random(51) + 10 * cos(x / 69), 43 + peak * 0.53, min(x, w - x))
            if random(1) < 0.58 { broadleaf(x, h) } else { conifer(x, 138, h, pine, tips) }
        }
        // Dakota builds the raised platform around an existing tree.
        let map = Valley(width: planting.land.width)
        let support = map.center(.treehouse)
        let scale = map.scale(at: support)
        seed = 7321
        c.saveGState()
        c.translateBy(x: 2 * support - 10 * scale, y: 137)
        c.scaleBy(x: scale, y: sqrt(scale))
        c.translateBy(x: -2 * support, y: -138)
        broadleaf(2 * support, 100)
        c.restoreGState()
        seed = 1987
        for i in 0..<width {
            let px = Double(i)
            let tip = max(0, 1 - min(px, w - 1 - px) / 24)
            let y = min(140, 129 + sin(px / 27) * 3 + sin(px / 9) * 2 + random(3) + 10 * tip * tip)
            box(i, Int(y), 1, 142 - Int(y), soil)
            let band = Int(y) + 4 + Int(2 * sin(px / 17) + cos(px * 0.8))
            if band < 142 {
                box(i, band, 1, 142 - band, season == .winter ? 0x536e94 : 0x1d252a, 0.37)
                if i % 4 == 0 { box(i, band - 2, 3, 1, straw, 0.53) }
            }
            let open = planting.open(px, margin: 2)
            let blade = random(10) * (1 - tip) * (season == .winter ? 0.35 : 1) * (open ? 1 : 0.18)
            shape(i % 3 == 0 ? straw : grass, px, y + 5, px - 3 + random(6), y - blade, px + 2, y + 4)
            let bloom = random(1)
            if !open { continue }
            if season == .spring && bloom < 0.14 {
                oval(px, y - blade - 2, 4, 4, [0xffde70, 0xfff7fa, 0xfd85b1, 0xc3a5ff][i % 4])
            } else if season == .summer && bloom < 0.045 {
                oval(px, y - blade - 2, 4, 4, i % 2 == 0 ? 0xffb928 : 0xfff281)
            } else if season == .autumn && bloom < 0.2 {
                oval(px, y + 2, 7, 3, i % 2 == 0 ? 0xffab28 : 0xc53715)
            }
        }
        for x in planting.trees {
            halo(cloudShade, x, 136, 42, 11, 0.44)
        }
        for (x, scale) in [(14.0, 0.62), (map.quarry, map.scale(at: map.quarry))] {
            for _ in 0..<6 {
                let a = 2 * x + (random(23) - 19) * scale, b = 123 + random(9)
                oval(a, b, 16 * scale, 10, 0x58645a)
                oval(a, b, 13 * scale, 4, season == .winter ? 0xe1f4fd : 0x92a086)
            }
        }
    }

    func materials(_ life: Life) {
        guard life.stone && !life.resetting && !life.cargo else { return }
        let x = life.resource * 2 + (life.resource < life.cabin ? 14 : -14)
        let y = 135 - (life.gathering ? 10 * pow(life.taskFraction, 6) : 0)
        oval(Double(x - 9), y - 8, 18, 10, 0x797b72)
        oval(Double(x - 6), y - 8, 11, 3, 0xbac0a8)
    }

    func homestead(_ life: Life) {
        guard life.stage > 0 || life.cargo else { return }
        c.saveGState()
        c.translateBy(x: CGFloat(life.cabin * 2 - 86), y: 0)
        if life.stage > 0 {
            sprite(.cabin(life.stage), CGRect(x: 86, y: 50, width: 90, height: 90), pixels: true) {
                $0.cottage(life.stage - 1)
            }
        }
        if life.stage < 11 && life.cargo && life.waiting > 0 {
            // Lay stone and set posts side to side. Stack the wall and roof courses upward.
            let f = life.buildFraction
            let frame: CGRect
            switch life.stage {
            case 0, 1: frame = CGRect(x: 95, y: 90, width: ceil(73 * f), height: 48)
            case 5: frame = CGRect(x: 106, y: 101, width: ceil(17 * f), height: 26)
            case 10: frame = CGRect(x: 131, y: 115, width: ceil(27 * f), height: 9)
            default:
                let (top, base) = [
                    (124, 138), (91, 125), (64, 115), (56, 103), (64, 130), (101, 126),
                    (51, 79), (56, 120), (81, 122), (125, 138), (116, 124),
                ][life.stage]
                let height = ceil(Double(base - top) * f)
                frame = CGRect(x: 86, y: Double(base) - height, width: 90, height: height)
            }
            c.saveGState()
            c.clip(to: frame)
            sprite(.cabin(life.stage + 1), CGRect(x: 86, y: 50, width: 90, height: 90), pixels: true) {
                $0.cottage(life.stage)
            }
            c.restoreGState()
            if life.working && life.hammerPhase > 0.5 {
                let age = (life.hammerPhase - 0.5) * 2
                let across = [0, 1, 5, 10].contains(life.stage)
                let x = across ? frame.maxX : 131 + sin(f * 36) * 12
                let y = across ? frame.maxY - 6 : frame.minY
                c.setShouldAntialias(true)
                for i in -2...2 {
                    let n = Double(i)
                    oval(
                        x + n * age * 8, y - age * (23 - n * n * 3) + age * age * 25, 3, 2, i % 2 == 0 ? cream : honey,
                        1 - age)
                }
                c.setShouldAntialias(false)
            }
        }
        if (1...7).contains(life.stage) {
            c.saveGState()
            c.translateBy(x: 131, y: 136)
            let progress = Double(life.stage) + (life.working ? life.buildFraction : 0)
            scaffold(70, min(1, (progress - 1) / 2, 8 - progress))
            c.restoreGState()
        }
        if life.stage >= 8 && !life.angry { smoke(151, 51, life.time, 1.1) }
        c.restoreGState()
    }
}
