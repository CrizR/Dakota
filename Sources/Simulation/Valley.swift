import Foundation

// Positions are in Dock points. The cabin, fire, porch, end stops and swimming hole
// keep their space while the plots on either bank expand with the Dock.
struct Valley {
    let width: Int
    private var left: Double { Double(width / 2 - 86) / 600 }
    private var right: Double { Double(width - width / 2 - 84) / 640 }
    private func west(_ x: Double) -> Double { 20 + x * left }
    private func east(_ x: Double) -> Double { Double(width / 2 + 50) + x * right }

    var creek: Int { Int((west(368) + 8).rounded()) }
    var bank: Double { min(1, left) }
    var poolRadius: Double { 8 + 32 * bank }
    var grove: Double { west(202) }
    var quarry: Double { west(250) }
    var seat: Double { east(58) }
    var snowman: Double { east(89) }

    func tree(_ index: Int) -> Double {
        switch index {
        case 0: return Double(width - 18)
        case 1: return west(425) + 16
        case 2: return east(347)
        default: return east(170)
        }
    }

    func scale(at x: Double) -> Double {
        min(1, 1.09 * (x < Double(width / 2) ? left : right))
    }

    func center(_ project: Project) -> Double {
        switch project {
        case .outhouse: return west(61)
        case .garden: return west(518) + 16
        case .porch: return Double(width / 2 + 34)
        case .hammock: return east(257)
        case .workshop: return east(522)
        }
    }

    func center(_ site: Site) -> Double {
        switch site {
        case .clock: return west(24)
        case .windmill: return west(99)
        case .orchard: return west(144)
        case .mill: return Double(creek) - 8 - 68 * bank
        case .bridge: return Double(creek) - 8 - 26 * bank
        case .apiary: return west(470) + 16
        case .greenhouse: return west(570) + 16
        case .kitchen: return east(24)
        case .observatory: return east(126)
        case .nursery: return east(213)
        case .treehouse: return east(303)
        case .lodge: return east(390)
        case .barn: return east(434)
        case .school: return east(478)
        case .bakery: return east(566)
        case .dovecote: return east(610)
        }
    }
}

extension Life {
    var layout: Valley { Valley(width: width) }
    var creek: Int { layout.creek }
    func treeHeight(_ i: Int) -> Double {
        let scale = i == 0 ? 1 : max(0.46, layout.scale(at: layout.tree(i)))
        return (18 + growth(i) * [75.0, 92, 70, 83][i]) * sqrt(scale)
    }
    var gardenX: Double { layout.center(.garden) }
    var swimOffset: Double { min(20, layout.poolRadius - 8) * sin(visit * 1.8) }
}

// Rebuild the planting plan only when the occupied ground changes.
struct LandUse: Equatable {
    let width, projects, sites: Int
    let memorial, snowman: Bool

    init(_ life: Life) {
        width = life.width
        projects = (life.improvements ?? 0) + (life.errand == .build ? 1 : 0)
        sites = life.stage == 11 ? min(Site.allCases.count, life.built / Site.pieces + 1) : 0
        memorial = life.generation > 1
        snowman = life.errand == .snowman || life.time - (life.snowmanAt ?? -300) < 230
    }
}

struct Planting {
    let land: LandUse
    let trees, pines, burrows: [Double]
    private let clearance: [Int]

    // Rendering coordinates are twice the size of Dock points.
    func open(_ x: Double, margin: Int) -> Bool {
        let i = Int(x.rounded())
        return clearance.indices.contains(i) && clearance[i] > margin
    }

    init(_ land: LandUse) {
        self.land = land
        let map = Valley(width: land.width)
        let w = land.width * 2
        var room = [Int](repeating: w, count: w)
        func reserve(_ center: Double, _ radius: Double) {
            let start = max(0, Int(floor(2 * (center - radius))))
            let end = min(w, Int(ceil(2 * (center + radius))) + 1)
            for i in start..<end { room[i] = 0 }
        }
        reserve(0, 19)
        reserve(Double(land.width), 4)
        reserve(Double(land.width / 2) - 11, 38)
        reserve(Double(map.creek), map.poolRadius)
        reserve(Double(map.creek) - 8 - 42 * map.bank, 18 * map.bank)
        reserve(map.center(.treehouse), 20 * map.scale(at: map.center(.treehouse)))
        reserve(map.quarry, 10 * map.scale(at: map.quarry))
        reserve(map.seat, 10 * map.scale(at: map.seat))
        if land.memorial { reserve(map.grove, 31 * map.scale(at: map.grove)) }
        if land.snowman { reserve(map.snowman, 11 * map.scale(at: map.snowman)) }
        for project in Project.allCases where project.rawValue < land.projects {
            let x = map.center(project)
            reserve(x, project == .porch ? 14 : (project == .outhouse ? 10 : 18) * map.scale(at: x))
        }
        for site in Site.allCases where site.rawValue < land.sites {
            let x = map.center(site)
            reserve(x, 20 * map.scale(at: x))
        }
        for i in 0..<4 {
            let x = map.tree(i)
            reserve(x, i == 0 ? 13 : 15 * map.scale(at: x))
        }
        for i in 1..<w { room[i] = min(room[i], room[i - 1] + 1) }
        for i in (0..<w - 1).reversed() { room[i] = min(room[i], room[i + 1] + 1) }
        clearance = room

        var stands = [Double](), young = [Double]()
        for i in stride(from: 42, to: w - 32, by: 69) {
            let x = Double(i) + 16 * sin(Double(i) * 2.71)
            guard room[Int(x.rounded())] > 10 else { continue }
            stands.append(x)
            if cos(x) > 0.42, x + 29.5 < Double(w), room[Int(x.rounded()) + 29] > 10 { stands.append(x + 29) }
        }
        trees = stands
        for i in stride(from: 48, to: w - 32, by: 46) {
            let x = Double(i) + 17 * sin(Double(i) * 3)
            if room[Int(x.rounded())] > 7 && !stands.contains(where: { abs($0 - x) < 12 }) { young.append(x) }
        }
        pines = young
        var dens = [Double]()
        for fraction in [0.39, 0.61, 0.84] {
            let anchor = Int(Double(w) * fraction)
            for offset in 0...w / 11 {
                if let x = [anchor + offset, anchor - offset].first(where: { i in
                    room[i] > 12 && Double(i) > 2 * (Double(map.creek) + map.poolRadius) + 24
                        && !stands.contains(where: { abs($0 - Double(i)) < 14 })
                        && !young.contains(where: { abs($0 - Double(i)) < 12 })
                }) {
                    dens.append(Double(x))
                    break
                }
            }
        }
        burrows = dens
    }
}
