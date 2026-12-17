import Foundation

struct Wildfire: Codable {
    var origin: Double
    var tree: Int?
    var gust = Double.random(in: 3.7...5.2)
    var filling = 0.0
    var thrown: Double?
    var full: Bool { filling >= 0.48 }
    var impact: Double { (thrown ?? .infinity) + 0.46 }
    var saved: Bool { impact <= gust }
    var wind: Double { origin < 0.5 ? 1 : -1 }
    func arrival(_ x: Double) -> Double {
        let distance = abs(x - origin) * ((x - origin) * wind < 0 ? 1.55 : 1)
        if distance < 0.032 { return gust * distance / 0.032 }
        return gust + (distance - 0.032) * 6.7
    }
    func scar(_ t: Double) -> ClosedRange<Double>? {
        guard !saved, t > gust else { return nil }
        let age = t - 1.15
        let spread = age < gust ? 0.032 * age / gust : 0.032 + (age - gust) / 6.7
        return max(0, origin - spread / (wind > 0 ? 1.55 : 1))...min(1, origin + spread / (wind < 0 ? 1.55 : 1))
    }
}

extension Life {
    var scar: ClosedRange<Double>? { fire?.scar(eventTime) }
    var fireTarget: Int? {
        guard let fire, fire.thrown == nil, eventTime < 9 else { return nil }
        if !fire.full { return creek - 8 }
        let offset = min(46, width / 22)
        return Int(fire.origin * Double(width)) + (fire.origin * Double(width) < Double(creek) ? offset : -offset)
    }

    mutating func fightFire(_ dt: Double, held: Bool) {
        guard let target = fireTarget, !held else { return }
        let delta = Double(target) - position
        let speed = max(78, Double(width) * 0.128)
        if abs(delta) > speed * dt {
            position += delta < 0 ? -speed * dt : speed * dt
            return
        }
        position = Double(target)
        if fire?.full == true { fire?.thrown = eventTime } else { fire?.filling += dt - abs(delta) / speed }
    }
}
