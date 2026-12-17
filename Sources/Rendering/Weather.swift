import AppKit

struct Footprint: Codable {
    let position, time: Double
    let left: Bool
}

extension Sky {
    var canEclipse: Bool { hour >= 8 && hour < 15.5 }
}

extension Life {
    mutating func leaveTrack() {
        let last = tracks?.last
        if let last, abs(last.position * Double(width) - position) < 9 && time - last.time < 5 { return }
        if tracks == nil { tracks = [] }
        if (tracks?.count ?? 0) >= 24 { tracks?.removeFirst() }
        tracks?.append(Footprint(position: position / Double(width), time: time, left: last?.left != true))
    }

    var eclipse: Double {
        visitor == .eclipse ? max(0, min(1, (visitorAge - 1) / 5, (14 - visitorAge) / 5)) : 0
    }
    var showerTime: Double { time.truncatingRemainder(dividingBy: 793) - 64 }
    var showering: Bool { !resetting && !complete && (0...35).contains(showerTime) }
    var cloudTime: Double { event == .storm ? eventTime : showerTime }
    func cloudBase(_ x: Double) -> Double { 30 + 10 * sin(x / 132 - cloudTime * 0.6) }
    var wet: Double {
        let sinceStorm = time - (book?.lastRain ?? -100)
        let sinceShower = showerTime < 6 ? 100 : max(0, showerTime - 30)
        return max(0, min(1, 1 - min(sinceStorm, sinceShower) / 75))
    }
}

extension Art {
    func ground(_ life: Life, _ sky: Sky, _ planting: Planting) {
        let w = Double(life.width * 2), snow = sky.weight(.winter)
        if life.stage > 0 {
            halo(cloudShade, Double(life.cabin * 2 + 45), 136, 108, 12, 0.5)
        }
        let wet = life.wet * (1 - snow)
        if wet > 0 {
            for i in 1...max(1, life.width / 74) {
                let x = Double(i) * 142 + 25 * sin(Double(i) * 7)
                if !planting.open(x, margin: 19) { continue }
                oval(x - 26, 131, 49, 8, 0x533722, wet * 0.88)
                oval(x - 20, 132, 36, 4, 0x84a9b4, wet * 0.87)
                oval(x - 16, 133, 14, 1.4, 0xdeefef, wet)
            }
        }
        if snow > 0, let tracks = life.tracks {
            for track in tracks {
                let fade = (1 - (life.time - track.time) / 5) * snow
                if fade <= 0 { continue }
                let x = track.position * w, y = track.left ? 132.0 : 136
                oval(x - 4, y, 8, 3, 0x547593, fade)
                oval(x - 3, y + 2, 7, 1, 0xf7ffff, fade)
            }
        }
    }

    func rainbow(_ life: Life, _ sky: Sky) {
        let age = life.showerTime - 29
        guard age > 0 && age < 37 && !life.resetting && sky.night < 1 else { return }
        let w = Double(life.width * 2)
        c.saveGState()
        c.translateBy(x: w * (Int(life.time / 793) % 2 == 0 ? 0.28 : 0.72), y: 113)
        c.scaleBy(x: min(1.9, w / 555), y: 1)
        let a = 0.53 * sin(age * .pi / 37) * (1 - sky.night) * (1 - sky.weight(.winter))
        let colors = [0xff8061, 0xffb14b, 0xffe878, 0x73eaab, 0x74c2ff, 0xc695fe]
        for band in 0...1 {
            for i in colors.indices {
                let r = (band == 0 ? 125.0 : 155.0) - Double(i) * 3
                let alpha = (i == 0 || i == 5) ? 0.48 : 0.86
                fill(colors[band == 0 ? i : 5 - i], a * alpha * (band == 0 ? 1 : 0.32))
                c.addArc(center: .zero, radius: r, startAngle: .pi, endAngle: 2 * .pi, clockwise: false)
                c.addArc(center: .zero, radius: r - 3.6, startAngle: 2 * .pi, endAngle: .pi, clockwise: true)
                c.fillPath()
            }
        }
        c.restoreGState()
    }
}
