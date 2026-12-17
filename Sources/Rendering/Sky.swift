import AppKit

enum Season: Int, CaseIterable { case winter, spring, summer, autumn }

extension Life {
    var calendarSky: Sky {
        let elapsed = max(0, time - (book?.seasonStart ?? 0))
        let cycle = elapsed.truncatingRemainder(dividingBy: 7200)
        let index = ((book?.firstSeason ?? 0) + Int(cycle / 1800)) % 4
        var sky = Sky.cycle(time, season: Season(rawValue: index) ?? .winter)
        let f = max(0, (cycle.truncatingRemainder(dividingBy: 1800) - 1620) / 180)
        sky.transition = f * f * (3 - 2 * f)
        return sky
    }
}

struct Sky {
    var transition = 0.0
    var following: Season { Season(rawValue: (season.rawValue + 1) % 4)! }
    func weight(_ part: Season) -> Double {
        season == part ? 1 - transition : following == part ? transition : 0
    }
    var hour: Double
    var season: Season
    var day: Int = 0
    var cycling = false
    static func cycle(_ seconds: Double, season: Season) -> Sky {
        let clock = 6 + seconds * 24 / 300
        return Sky(hour: clock.truncatingRemainder(dividingBy: 24), season: season, day: Int(clock / 24), cycling: true)
    }
    static func local(_ date: Date = Date()) -> Sky {
        let parts = Calendar.current.dateComponents([.hour, .minute, .month], from: date)
        return Sky(
            hour: Double(parts.hour!) + Double(parts.minute!) / 60,
            season: Season(rawValue: (parts.month! % 12) / 3)!, day: Int(date.timeIntervalSince1970 / 86400))
    }
    var sunset: Double { cycling ? 18 : [17, 19, 20.5, 18][season.rawValue] }
    var dawn: Double { cycling ? 6 : [7.5, 6.5, 5.5, 7][season.rawValue] }
    var warmth: Double {
        let distance = min(abs(hour - dawn), abs(hour - sunset))
        return 0.5 + 0.5 * cos(min(1, distance / 2.2) * .pi)
    }
    var night: Double {
        let f = min(1, max(0, (max(dawn - hour, hour - sunset) + 1.7) / 3.4))
        return f * f * (3 - 2 * f)
    }
    var sunsetDay: Int? { abs(hour - sunset) < 0.45 ? day : nil }
    var daylight: Double { min(1, max(0, (hour - dawn) / (sunset - dawn))) }
    var moonPhase: Double {
        min(1, max(0, (hour - sunset + (hour < 12 ? 24 : 0)) / (24 - sunset + dawn)))
    }
    var moonX: Double { 0.085 + 0.83 * moonPhase }
    var sunX: Double { 0.08 + 0.84 * daylight }
    var elevation: Double { sin(daylight * .pi) }
    var sunY: Double { 78 - 131 * elevation }
    var side: Double { cos(daylight * .pi) }
    var projection: CGAffineTransform {
        // Parallel rays, foreshortened across the narrow meadow. Feet stay at y = 137.
        let reach = 1.58 * side / (0.94 + elevation)
        let depth = 0.11 + 0.13 * (1 - elevation)
        return CGAffineTransform(a: 1, b: 0, c: -reach, d: depth, tx: 137 * reach, ty: 137 * (1 - depth))
    }
    func sunlight(_ life: Life) -> Double {
        let horizon = min(1, elevation * 5)
        return horizon * horizon * (3 - 2 * horizon) * (1 - night) * (1 - life.front(sunX)) * (1 - life.eclipse)
    }
}

let amberLight = mist(1, 0.61, 0.2)
let cloudShade = mist(0.09, 0.16, 0.27)
private let moonlight = mist(0.60, 0.81, 1)
private let sunlightGlow = mist(1, 0.94, 0.70)
private let peach = mist(1, 0.61, 0.42)
private let green = mist(0.29, 1, 0.71)
private let violet = mist(0.62, 0.40, 1)
private let skyCeiling = -Double(skyRoom) * 2

extension Art {
    func halo(_ image: CGImage, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ alpha: Double) {
        c.setAlpha(alpha)
        c.draw(image, in: CGRect(x: x - w / 2, y: y - h / 2, width: w, height: h))
        c.setAlpha(1)
    }
    private static func ramp(_ stops: [(Int, Double)]) -> CGGradient {
        let colors = stops.map { rgb, alpha in
            CGColor(
                red: Double(rgb >> 16) / 255, green: Double(rgb >> 8 & 255) / 255, blue: Double(rgb & 255) / 255,
                alpha: alpha)
        }
        return CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: nil)!
    }

    private static let shadeRamp = ramp([(0x253b68, 0), (0x193059, 0.21), (0x07152f, 0.37)])

    func gradient(_ top: Double, _ bottom: Double, _ stops: [(Int, Double)]) {
        let ramp = Self.ramp(stops)
        c.drawLinearGradient(ramp, start: CGPoint(x: 0, y: top), end: CGPoint(x: 0, y: bottom), options: [])
    }

    // Dissolve the scenery into the wallpaper while leaving Dakota at full opacity.
    private static let feather = CGGradient(
        colorSpace: CGColorSpaceCreateDeviceGray(),
        colorComponents: [0, 1, 0, 0.83, 0, 0.5, 0, 0.17, 0, 0], locations: nil, count: 5)!

    func burnAway(_ scar: ClosedRange<Double>, width: Double) {
        let left = scar.lowerBound == 0 ? -42 : width * scar.lowerBound
        let right = scar.upperBound == 1 ? width + 42 : width * scar.upperBound
        let fade = min(42, (right - left) / 2)
        c.saveGState()
        c.setBlendMode(.destinationOut)
        c.setAlpha(1)
        fill(0)
        c.fill(CGRect(x: left + fade, y: 0, width: max(0, right - left - 2 * fade), height: 142))
        for (x, dx) in [(left, fade), (right, -fade)] where fade > 0 {
            c.drawLinearGradient(Self.feather, start: CGPoint(x: x + dx, y: 0), end: CGPoint(x: x, y: 0), options: [])
        }
        c.restoreGState()
    }

    func softenEdges(_ width: Double) {
        c.saveGState()
        c.setBlendMode(.destinationOut)
        let radius = meadowCorner * 2
        c.setFillColor(gray: 0, alpha: 1)
        for (x, dx) in [(0.0, radius), (width, -radius)] {
            c.drawLinearGradient(
                Self.feather, start: CGPoint(x: x, y: 0), end: CGPoint(x: x + 2 * dx, y: 0), options: [])
            c.move(to: CGPoint(x: x, y: 142 - radius))
            c.addQuadCurve(to: CGPoint(x: x + dx, y: 142), control: CGPoint(x: x, y: 142))
            c.addLine(to: CGPoint(x: x, y: 142))
            c.fillPath()
        }
        c.restoreGState()
    }

    func heavens(_ life: Life, _ sky: Sky) {
        let w = Double(life.width * 2), t = life.time
        c.setShouldAntialias(true)
        c.interpolationQuality = .low
        let aurora = life.visitor == .aurora ? min(1, life.visitorAge / 4, (45 - life.visitorAge) / 4) : 0
        let stars = max(sky.night, 0.86 * pow(life.eclipse, 3), aurora * 0.48)
        if stars > 0 {
            for i in 1...Int(w / 21) {
                let n = Double(i)
                let x = 12 + (w - 24) * (n * 0.618034).truncatingRemainder(dividingBy: 1)
                let y = skyCeiling + 11 + (49 - skyCeiling) * (n * n * 0.414214).truncatingRemainder(dividingBy: 1)
                let a = stars * min(1, (y - skyCeiling) / 36) * (0.67 + 0.3 * sin(n + t * (1.1 + 0.5 * cos(n))))
                let r = 0.8 + 0.7 * abs(sin(n))
                if i % 11 == 0 {
                    halo(moonlight, x, y, 16, 16, a * 0.35)
                    oval(x - 0.6, y - 4, 1.2, 8, cream, a)
                    oval(x - 3, y - 0.5, 6, 1, cream, a)
                }
                oval(x - r, y - r, r * 2, r * 2, i % 5 == 0 ? 0xffe4ab : 0xe1f5ff, a)
            }
        }
        if sky.night > 0 {
            let f = t.truncatingRemainder(dividingBy: 97) / 1.3
            if f < 1 {
                let x = w * (0.65 - f * 0.18), y = 10 + 56 * f
                c.setAlpha(sky.night * sin(f * .pi))
                shape(0xe7feff, x, y, x + 72, y - 16, x + 2, y + 3)
                c.setAlpha(1)
            }
            let moon = w * sky.moonX
            let y = 74 - 117 * sin(sky.moonPhase * .pi)
            halo(cloudShade, moon, y, 96, 92, 0.51 * sky.night)
            halo(moonlight, moon, y, 127, min(101, (y - skyCeiling) * 2), 0.46 * sky.night)
            oval(moon - 13, y - 13, 26, 26, 0x96bde2, sky.night)
            oval(moon - 13, y - 13, 24, 24, 0xf1faff, sky.night)
            oval(moon - 11, y - 11, 21, 21, 0xd1eaff, sky.night * 0.65)
            for (dx, dy, r) in [(-7.0, -7.0, 7.0), (2, 2, 5), (-5, 6, 3), (6, -4, 3)] {
                oval(moon + dx, y + dy + 0.9, r, r, 0xffffff, 0.65 * sky.night)
                oval(moon + dx, y + dy, r, r, 0x98b8d6, 0.52 * sky.night)
            }
        }
        if sky.night < 1 {
            let x = w * sky.sunX, y = sky.sunY
            let a = (1 - sky.night) * (1 - life.front(sky.sunX) * 0.86)
            halo(amberLight, x, 76, 297, 119, sky.warmth * a * 0.56)
            if life.eclipse > 0 { halo(cloudShade, x, y, 176, 92, life.eclipse * 0.85) }
            halo(sunlightGlow, x, y, 162, min(92, (y - skyCeiling) * 2), a * 0.45 * (1 - life.eclipse))
            halo(sunlightGlow, x, y, 60, 60, a * 0.78)
            oval(x - 14, y - 14, 28, 28, 0xffdf89, a)
            oval(x - 13, y - 13.5, 26, 26, 0xfffce2, a)
            if life.visitor == .eclipse {
                let corona = pow(life.eclipse, 4)
                halo(moonlight, x, y, 112, min(72, (y - skyCeiling) * 2), corona * 0.74)
                halo(moonlight, x, y, 143, 7, corona * 0.43)
                for i in 0..<23 {
                    let angle = Double(i) * 2.4
                    let dx = cos(angle), dy = sin(angle)
                    let r = min(22 + 6 * sin(angle * 5 + t), (y - skyCeiling - 1) / max(0.1, -dy))
                    c.setAlpha(corona * 0.57)
                    shape(
                        0xfff9d4, x + 12 * dx - dy, y + 12 * dy + dx, x + r * dx, y + r * dy, x + 12 * dx + dy,
                        y + 12 * dy - dx)
                }
                c.setAlpha(1)
                oval(x - 14, y - 14, 28, 28, 0xfffee1, corona)
                let side = life.visitorAge < 7.5 ? -1.0 : 1.0
                let moon = x + side * 34 * (1 - life.eclipse)
                oval(moon - 13, y - 13, 26, 26, 0x0d1328, life.visitorFade)
                oval(moon - 10, y - 11, 21, 20, 0x20253a, life.visitorFade * 0.56)
                let bead = max(0, 1 - abs(abs(life.visitorAge - 7.5) - 1.62) * 1.62)
                let glint = x - side * 12
                halo(amberLight, glint, y + 4, 68, 29, bead)
                oval(glint - 3, y + 1, 6, 6, 0xffffed, bead)
                oval(glint - 26, y + 3, 52, 1.5, cream, bead)
            }
        }
        let migration = sky.weight(.spring) + sky.weight(.autumn)
        let passage = life.time.truncatingRemainder(dividingBy: 139) / 23
        if migration > 0 && passage < 1 {
            c.saveGState()
            if sky.weight(.spring) > 0 { c.translateBy(x: w, y: 0); c.scaleBy(x: -1, y: 1) }
            c.setAlpha(migration)
            for i in -4...4 {
                let n = Double(i), x = (w + 360) * passage - 45 * abs(n)
                let y = 14 + 10 * n + 6 * sin(life.time * 0.4 + n)
                let wing = 12 * sin(life.time * 8 + n * 0.42)
                oval(x - 8, y, 18, 5, 0x45505a)
                shape(ink, x - 3, y + 2, x - 13, y + wing, x - 1, y + wing * 0.46, x + 6, y + 2)
                oval(x + 6, y, 12, 2.7, ink)
                oval(x + 14, y - 3, 6, 5, ink)
                oval(x + 14, y - 1, 3, 3, cream)
            }
            c.restoreGState()
        }
        if aurora > 0 {
            for i in stride(from: 32, to: Int(w) - 32, by: 8) {
                let x = Double(i), wave = x / 116 + t * 0.32
                let fold = sin(x / 57 - t * 0.27 + 1.5 * sin(wave))
                let y = 25 + 17 * sin(wave) + 10 * fold
                let height = min(y + 71, 63 + 18 * sin(x / 41 + t * 0.54) + 12 * fold)
                let envelope = aurora * sin(x / w * .pi)
                let a = envelope * (0.35 + 0.11 * fold + 0.07 * sin(x * 0.058 + t))
                let rear = 9 + 17 * sin(x / 173 - t * 0.21) + 7 * sin(x / 65 + t * 0.36)
                halo(violet, x, rear - 9, 39, 65, envelope * 0.33)
                halo(moonlight, x, rear, 29, 12, envelope * 0.23)
                let curtain = height * (0.65 + 0.22 * sin(x * 1.57) + 0.12 * sin(x * 3 + t))
                halo(green, x, y - curtain / 2, 21, curtain, a * 0.57)
                halo(violet, x + 4, y - height * 0.63, 42, height * 0.74, a * 0.63)
                halo(green, x, y - height * 0.39, 29, height, a)
                halo(green, x, y - 6, 25, 21, a * 1.35)
                halo(moonlight, x, y - 2, 24, 9, a * 0.82)
            }
        }
    }

    func mountainShade(_ life: Life, _ sky: Sky, _ mountains: CGImage) {
        let sun = sky.sunlight(life)
        guard sun > 0.001 else { return }
        c.saveGState()
        c.clip(to: CGRect(x: 0, y: 0, width: life.width * 2, height: 142), mask: mountains)
        c.setBlendMode(.sourceAtop)
        cloudsOverValley(life, distant: false, shadow: (sky.projection.c * -78, sun))
        c.restoreGState()
    }

    func light(_ life: Life, _ sky: Sky) {
        let w = life.width * 2
        c.saveGState()
        c.setBlendMode(.sourceAtop)
        func wash(_ color: Int, _ opacity: Double) {
            guard opacity > 0 else { return }
            let r = CGFloat(color >> 16) / 255, g = CGFloat(color >> 8 & 255) / 255, b = CGFloat(color & 255) / 255
            let fade = CGGradient(
                colorSpace: CGColorSpaceCreateDeviceRGB(),
                colorComponents: [r, g, b, 0, r, g, b, opacity], locations: nil, count: 2)!
            c.drawLinearGradient(fade, start: CGPoint(x: 0, y: -32), end: CGPoint(x: 0, y: 29), options: [])
            box(0, 29, w, 113, color, opacity)
        }
        wash(0x071739, max(sky.night * 0.36, life.eclipse * 0.49))
        if life.event == .storm || life.showering {
            wash(0x162c4d, life.front(0.5) * 0.33)
        }

        wash(sky.hour < 12 ? 0xffbd78 : 0xff9974, sky.warmth * 0.11)
        if sky.night > 0 {
            halo(moonlight, Double(w) * sky.moonX, 64, min(395, Double(w) * 0.46), 132, 0.28 * sky.night)
        }
        if sky.warmth > 0 {
            halo(peach, Double(w) * sky.sunX, 67, 318, 135, 0.22 * sky.warmth * sky.sunlight(life))
        }
        c.restoreGState()
        let winter = sky.weight(.winter)
        if winter > 0 {
            let snow = winter * min(1, life.forestAge / 135) * life.greenery
            if life.stage >= 8 {
                let x = Double(life.cabin * 2 + 45)
                c.setAlpha(snow * 0.94)
                shape(0xe5faff, x - 43, 97, x - 1, 56 - 3 * snow, x + 43, 97, x, 56 + 7 * snow)
                c.setAlpha(1)
            }
            for i in 0..<Int(Double(w) / 28) {
                let n = Double(i),
                    f = (n * 0.618 + life.time * (0.20 + 0.06 * sin(n))).truncatingRemainder(dividingBy: 1)
                let x = 22 + (n * 163).truncatingRemainder(dividingBy: Double(w - 44)) + 12 * sin(n + life.time + f * 4)
                let r = 2.4 + 1.3 * sin(n)
                oval(x, 135 * f + 2, r, r, 0xf4fcff, sin(f * .pi) * 0.9 * winter)
            }
        }
        if sky.night > 0 {
            if (life.improvements ?? 0) > Project.porch.rawValue {
                let x = Double(life.layout.center(.porch) * 2 + 12)
                let flame = sky.night * (0.91 + 0.06 * sin(life.time * 5) + 0.03 * sin(life.time * 13))
                halo(amberLight, x, 107, 41, 46, flame * 0.66)
                halo(amberLight, x, 135, 54, 11, flame * 0.42)
                oval(x - 1.6, 104, 3.2, 6, 0xfff7c8, flame)
            }
            for site in Site.allCases where life.built >= (site.rawValue + 1) * Site.pieces {
                guard site != .bridge && site != .orchard && site != .apiary else { continue }
                let center = life.layout.center(site)
                let scale = life.layout.scale(at: center)
                let y = 137 - Double(site.eave - 8) * sqrt(scale)
                halo(amberLight, center * 2, y, 68 * scale, 48 * sqrt(scale), 0.37 * sky.night)
            }
        }
        if life.visitor == .aurora || life.eclipse > 0 {
            let x = Double(life.creek * 2)
            let a = life.eclipse > 0 ? life.eclipse : life.visitorFade
            for i in 0..<9 {
                let n = Double(i), dx = 18 * sin(n * 10) + 6 * sin(life.time * 2 + n)
                oval(
                    x + dx, 117 + n, 6 + 4 * cos(n * 4), 1.6, life.eclipse > 0 ? cream : 0x70fbd8,
                    a * (0.51 + 0.26 * sin(life.time * 3 + n)))
            }
        }
        if life.stage >= 9 && sky.night > 0 {
            for (dx, y, s) in [(45, 83, 4), (58, 105, 7)] {
                let x = life.cabin * 2 + dx
                halo(amberLight, Double(x), Double(y + s), 68, 60, sky.night * 0.49)
                for side in [-1, 1] {
                    box(x + (side == -1 ? -s : 1), y, s - 1, s - 1, cream, sky.night)
                    box(x + (side == -1 ? -s : 1), y + s + 1, s - 1, s - 1, gold, sky.night)
                }
            }
        }
        let fireflies = sky.weight(.summer) * sky.night
        if fireflies > 0 && life.event != .fire {
            for i in 1...max(1, w / 83) {
                let n = Double(i), t = life.time
                let x = n * Double(w) / Double(w / 83 + 1) + 29 * sin(t * 0.94 + n)
                let y = 106 + 21 * sin(t * 1.26 + n * 8) + 4 * cos(n + t * 2)
                let a = fireflies * max(0, sin(t * 1.9 + n * 57)) * life.greenery
                halo(amberLight, x, y, 22, 22, a * 0.72)
                oval(x - 1, y - 1, 2.6, 2.6, 0xf5ff9b, a)
            }
        }
    }

    // Finish the actors and scenery together without filling transparent parts of the desktop.
    func foregroundLight(_ life: Life, _ sky: Sky) {
        let shade = max(sky.night, life.eclipse, life.front(0.5) * 0.5)
        let home = Double(life.cabin * 2)
        c.saveGState()
        defer { c.restoreGState() }
        c.setBlendMode(.sourceAtop)
        if shade > 0 {
            c.setAlpha(shade)
            c.drawLinearGradient(Self.shadeRamp, start: CGPoint(x: 0, y: 26), end: CGPoint(x: 0, y: 142), options: [])
            if sky.night > 0 && life.stage >= 9 {
                halo(amberLight, home + 58, 111, 84, 65, sky.night * 0.48)
                halo(amberLight, home + 38, 134, 97, 15, sky.night * 0.32)
            }
            if life.stage > 0 && life.event != .fire {
                let x = Double(life.width - 76)
                halo(amberLight, x, 124, 102, 52, shade * (0.47 + 0.06 * sin(life.time * 9)))
            }
        }
        if let fire = life.fire {
            let x = life.position * 2
            let age = life.eventTime - fire.arrival(x / Double(life.width * 2))
            let heat = max(0, min(1, age + 0.5, (3 - age) * 0.65, 15 - life.eventTime))
            if !fire.saved { halo(amberLight, x, 127, 72, 105, heat * (0.31 + 0.07 * sin(life.time * 10))) }
        }
    }

    func stream(_ life: Life, _ sky: Sky) {
        c.saveGState()
        defer { c.restoreGState() }
        c.translateBy(x: Double(life.creek * 2), y: 0)
        // The millrace reaches the wheel on the far bank, leaving open water for fishing.
        let bank = life.layout.bank
        let wheel =
            (life.layout.center(.mill) - Double(life.creek)) * 2 + 21 * life.layout.scale(at: life.layout.center(.mill))
        let edge = -life.layout.poolRadius
        shape(0x294c50, wheel - 5 * bank, 128, wheel + 12 * bank, 121, edge, 115, edge + 8, 126, wheel, 137)
        shape(0x43878a, wheel, 130, wheel + 12 * bank, 124, edge, 117, edge + 4, 124, wheel + 2, 135)
        c.scaleBy(x: life.layout.poolRadius / 32, y: 1)
        let snow = sky.weight(.winter)
        let rain = life.front(Double(life.creek) / Double(life.width), rain: true) * (1 - snow)
        let light = sky.sunlight(life)
        let moon = sky.night * 0.60
        // Keep the fishing float in the open water between the two banks.
        sprite(.pool, CGRect(x: -65, y: 108, width: 130, height: 28)) { $0.pool(sprites?.snow ?? snow) }
        let reflection = ((1 - sky.night) * sky.sunX + sky.night * sky.moonX - 0.5) * 62
        for i in 0..<10 {
            let n = Double(i), phase = life.time * 2 + n * 2.4
            let radius = 4 + 2 * cos(phase) + 2 * sin(n)
            let x = reflection + 5 * sin(phase * 0.6)
            oval(
                x - radius, 116 + n, 2 * radius, 0.85, sky.night > 0.5 ? 0xc9eaff : 0xfff9cc,
                max(light, moon) * (0.37 + 0.28 * sin(phase)) * (1 - 0.65 * rain))
        }
        for i in 0..<23 {
            let n = Double(i), phase = life.time * 2.5 + n * 3.7
            let x = 44 * sin(n * 10.3) + 3 * cos(phase)
            let y = 121 + (7 - abs(x) * 0.1) * cos(n)
            let glint = 0.17 + (0.19 + 0.16 * max(light, moon)) * pow((1 + sin(phase)) / 2, 2)
            oval(
                x - 5, y, 8 + 5 * sin(n), 1.1 + 0.35 * sin(n * 3),
                i % 4 == 0 ? 0x245865 : sky.warmth > 0.45 ? 0xffeaca : 0xd7ffff, glint * (1 - 0.42 * rain))
        }
        if rain > 0 {
            c.setLineWidth(0.55)
            for i in 0..<9 {
                let n = Double(i)
                let age = (life.time * (1.1 + 0.18 * sin(n)) + n * 0.618).truncatingRemainder(dividingBy: 1)
                let x = 29 * sin(n * 9 + floor(life.time * (1.1 + 0.18 * sin(n)) + n * 0.618))
                let y = 121 + 3 * sin(n * 4)
                let radius = 1 + age * 6
                c.setStrokeColor(red: 0.78, green: 0.94, blue: 1, alpha: rain * 0.57 * sin(age * .pi))
                c.strokeEllipse(
                    in: CGRect(x: x - radius, y: y - radius * 0.28, width: radius * 2, height: radius * 0.56))
            }
        }
        sprite(.stones, CGRect(x: -62, y: 102, width: 124, height: 36)) { $0.stones(sprites?.snow ?? snow) }
    }

    private func pool(_ snow: Double) {
        c.saveGState()
        defer { c.restoreGState() }
        c.move(to: CGPoint(x: -64, y: 120))
        c.addCurve(to: CGPoint(x: 63, y: 117), control1: CGPoint(x: -37, y: 107), control2: CGPoint(x: 47, y: 113))
        c.addCurve(to: CGPoint(x: -64, y: 120), control1: CGPoint(x: 34, y: 135), control2: CGPoint(x: -29, y: 143))
        c.closePath()
        c.clip()
        gradient(110, 134, [(0x122f36, 1), (0x2d7476, 1), (0x88c9c4, 1), (0x326163, 1)])
        for i in 0..<18 {
            let x = Double(i) * 7.3 - 64
            let h = 119 + 4 * sin(x * 7)
            shape(0x29595d, x - 6, 111, x + 6, 111, x + 2, h - 3, x + 3, h - 2, x, h)
            oval(x, 116 + 4 * sin(x), 9, 0.85, 0xb4ece2, 0.53)
            oval(x, 128 + 2 * cos(x), 6, 1, 0x265654, 0.44)
        }
        if snow > 0 {
            oval(-66, 109, 56, 11, 0xbfe0ed, snow * 0.77)
            oval(28, 118, 36, 9, 0xd5f0fa, snow * 0.78)
        }
    }

    private func stones(_ snow: Double) {
        for i in 0..<16 {
            let a = Double(i) * 2.4
            let x = 51 * cos(a), y = 120 + 11 * sin(a) + 2 * cos(3 * a)
            let r = 4 + 3 * sin(a * 5)
            oval(x - r, y - r * 0.45, 2 * r, r + 1, 0x334746)
            oval(x - r, y - r * 0.6, 1.8 * r, r * 0.68, 0x86957a)
            oval(x - r * 0.76, y - r * 0.52, r * 0.96, r * 0.25, 0xd5ce9e, 0.75)
            if y > 123 && i % 2 == 0 {
                shape(0x446136, x, y, x - 5, y - 8, x - 1, y - 4, x + 2, y - 11, x + 2, y - 4, x + 6, y - 6, x + 2, y)
            }
            if snow > 0 { oval(x - r, y - r * 0.6, 1.8 * r, r * 0.68, 0xe7f7ff, snow) }
        }
    }
}
