import AppKit

extension Art {
    func distantBirds(_ life: Life, _ sky: Sky) {
        let period = 47.0
        let time = life.time + 8
        let age = time.truncatingRemainder(dividingBy: period)
        let pass = floor(time / period)
        let duration = 14 + 3 * sin(pass * 1.73)
        let t = age / duration
        guard t < 1 else { return }
        let w = Double(life.width * 2)
        let flight = (w + 244) * t - 84
        let heading = Int(pass) % 2 == 0 ? 1.0 : -1.0
        let light = (1 - max(sky.night, life.eclipse)) * min(1, life.greenery * 4)
        guard light > 0.005 else { return }

        for i in 0..<(Int(pass) % 3 == 0 ? 5 : 3) {
            let bird = Double(i)
            let forward = flight - bird * 23
            let x = heading > 0 ? forward : w - forward
            let fade = max(0, min(1, (min(x, w - x) - 7) / 56))
            let clear = 1 - life.front(x / w)
            guard fade * clear > 0.01 else { continue }
            let height = 62 + 15 * sin(t * .pi * 2 + pass) + 10 * sin(t * 4) + bird * 2.7
            let wingbeat = sin(age * 13 + bird * 0.82)
            let glide = max(0, sin(age * 0.76 + bird * 0.47))
            let lift = (wingbeat * 5 - 0.7) * (1 - glide)
            let plumage = sky.warmth > 0.4 ? 0x3d4446 : 0x254752
            c.saveGState()
            c.setAlpha(0.52 * fade * clear * light)
            c.translateBy(x: x, y: height)
            c.scaleBy(x: heading * (0.83 + 0.22 * cos(t * 5 + bird)), y: 1)
            shape(
                plumage, -6, 0, -3, -1, -7, lift - 1, -3, lift * 0.5, 0, -1, 5, lift * 0.68, 10, lift + 1,
                6, lift + 2, 1, 1, 3, 2, 1, 2, -2, 1, -6, 2)
            c.restoreGState()
        }
    }

    func nearPlants(_ life: Life, _ sky: Sky, _ planting: Planting) {
        let w = Double(life.width * 2)
        let green = life.greenery
        guard green > 0.015 else { return }
        let clip = c.boundingBoxOfClipPath.intersection(CGRect(x: 0, y: 112, width: w, height: 30))
        guard !clip.isEmpty else { return }

        let spring = sky.weight(.spring), summer = sky.weight(.summer)
        let winter = sky.weight(.winter), autumn = sky.weight(.autumn)
        let shade = max(sky.night, life.eclipse * 0.72)
        let brown = autumn + winter
        let light = sky.sunlight(life)
        let dark = tone(0x243521, light: 0x172738, amount: shade)
        let foliage = tone(tone(0x637f39, light: 0xa27a45, amount: brown), light: 0x2d4d58, amount: shade)
        let highlight = tone(tone(0x9bba52, light: 0xd7cb92, amount: brown), light: 0x4c6673, amount: shade)
        let start = max(0, Int((clip.minX - 40) / 87))
        let end = min(Int(w / 87), Int((clip.maxX + 40) / 87) + 1)
        guard start < end else { return }

        c.saveGState()
        c.setShouldAntialias(true)
        let scar = life.scar
        for i in start..<end {
            let seed = Double(i)
            let x = seed * 87 + 37 + 21 * sin(seed * 25.74)
            if scar?.contains(x / w) == true || !planting.open(x, margin: 11) { continue }
            let fade = min(1, max(0, (min(x, w - x) - 8) / 104))
            let floor = 141.5 - 1.5 * sin(seed * 7)
            let wind = life.wind(x) * (30 + 17 * summer)
            let height = (12 + 5 * sin(seed * 11.3)) * (1 - 0.5 * winter)
            let side = i % 2 == 0 ? -1.0 : 1.0
            c.setAlpha(fade * min(1, green * 2) * 0.93)
            oval(x - 13, floor - 3, 25, 4, dark, 0.56)

            for blade in 0..<4 {
                let stem = Double(blade)
                let root = x + (stem - 1.5) * 3.2
                let reach = (stem - 1.5) * 6.4 + side * 3
                let tipX = root + reach + wind
                let tipY = floor - height * (0.64 + 0.36 * sin(seed + stem * 2.3 + 1) * sin(seed + stem * 2.3 + 1))
                let path = CGMutablePath()
                path.move(to: CGPoint(x: root - 1, y: floor))
                path.addQuadCurve(to: CGPoint(x: tipX, y: tipY), control: CGPoint(x: root + reach * 0.14, y: tipY + 3))
                path.addQuadCurve(
                    to: CGPoint(x: root + 1.3, y: floor), control: CGPoint(x: root + reach * 0.62 + 1, y: tipY + 5))
                path.closeSubpath()
                fill(blade % 3 == 0 ? dark : foliage)
                c.addPath(path)
                c.fillPath()
                if blade == 2 {
                    let seedhead = 0.42 + 0.30 * light + 0.22 * brown
                    oval(tipX - 1.3, tipY - 1.6, 2.5 + winter, 3.6, highlight, seedhead)
                }
                if blade == 1, i % 4 == 0, spring + summer > 0.05 {
                    oval(
                        tipX - 2.1, tipY - 1.8, 4.4, 2.7, i % 8 == 0 ? 0xf7c48b : 0xe6b3c5,
                        (spring + summer) * (1 - 0.68 * shade) * 0.7)
                }
            }
        }
        c.restoreGState()
    }

    private func tone(_ base: Int, light: Int, amount: Double) -> Int {
        var color = 0
        for offset in [16, 8, 0] {
            let a = Double((base >> offset) & 255), b = Double((light >> offset) & 255)
            color |= Int(a + (b - a) * amount) << offset
        }
        return color
    }
}
