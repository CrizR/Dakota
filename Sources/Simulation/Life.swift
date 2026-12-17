import Foundation

let stages = [
    "Gathering stone", "Foundation", "Posts", "Loft", "Rafters", "Cedar walls",
    "Front door", "Chimney", "Roof", "Windows", "Steps", "Flower boxes",
]

enum Hazard: String, Codable, CaseIterable {
    case storm = "Storm", wolf = "Wolf", fire = "Wildfire"

    var menuTitle: String {
        switch self {
        case .storm: return "Summon a storm"
        case .wolf: return "Send in a wolf"
        case .fire: return "Start a wildfire"
        }
    }
    func survivors(_ stage: Int) -> ClosedRange<Int> {
        guard stage > 1 else { return stage...stage }
        let damage: Int
        switch self {
        case .storm: damage = 4
        case .wolf: damage = 2
        case .fire: damage = 6
        }
        return max(1, stage - damage)...(stage - 1)
    }

    var warning: String {
        switch self {
        case .storm: return "No. No, no, no. I know that cloud."
        case .wolf: return "Nice dog. Weird amount of teeth."
        case .fire: return "Shit. Where’s the bucket?"
        }
    }
    func reaction(_ losses: Int) -> String {
        switch self {
        case .storm: return reactions[losses % reactions.count]
        case .wolf:
            return ["Circle of life. Shit end of the circle.", "He buried me. More than my family would've done."][
                losses % 2]
        case .fire: return ["Well, the chimney works.", "Great. Open floor plan. Open sky, too."][losses % 2]
        }
    }
}

struct Life: Codable {
    // Keep the original keys so existing journeys, including active storms, resume.
    enum CodingKeys: String, CodingKey {
        case breaks, damagedAt, snowmanAt, tracks, book, fallen, roofSeat, width, time, stage, position, cargo, waiting,
            waypoint, visit, losses, planted, hazards, forestStart, survivingStage
        case errand, nextBreak, improvements, visitor, visitorSince, nextVisitor, dogX, pettedAt
        case survivingPieces, nextSetback, deliveries, relatives, fire, fires, manualStorms, pickups, lucky, finishedAt,
            lastSunset
        case resetAt = "stormAt", eventTime = "storm"
    }
    var breaks: Int?
    var damagedAt, snowmanAt: Double?
    var tracks: [Footprint]?
    var book: Chronicle?
    var fallen: Int?
    var roofSeat: Bool?
    var deliveries, relatives, survivingPieces, nextSetback: Int?
    var fire: Wildfire?
    var errand: Pastime?
    var nextBreak, nextVisitor, visitorSince, dogX, pettedAt, finishedAt: Double?
    var improvements, fires, manualStorms, pickups, lastSunset: Int?
    var visitor: Visit?
    var lucky: Bool?
    var survivingStage: Int?
    var hazards: [Hazard]?
    var forestStart: Double?
    var width: Int
    var time = 0.0
    var stage = 0
    var position: Double
    var cargo = false
    var waiting = 0.0
    var waypoint: Int?
    var visit = 0.0
    var resetAt = 11
    var eventTime = 0.0
    var losses = 0
    // Optional so existing saves can start a new grove without losing the cabin.
    var planted: [Double]?

    init(width: Int) {
        self.width = width
        position = Double(width / 2 - 18)
        newAttempt()
        startJournal()
    }
    var cabin: Int { width / 2 - 18 }
    var x: Int { Int(position.rounded()) }
    var resetting: Bool { eventTime > 0 }
    var event: Hazard? { resetting ? (hazards?.last ?? .storm) : nil }
    var caught: Bool { event == .wolf && (5.5..<11).contains(eventTime) }
    var angry: Bool {
        if let fire { return !fire.saved && eventTime > fire.gust && (eventTime > fire.impact || eventTime >= 9) }
        return eventTime >= 5.5 && !caught
    }
    var forestAge: Double { time - (forestStart ?? 0) }
    var greenery: Double { (forestStart ?? 0) == 0 ? 1 : min(1, forestAge / 80) }
    var intensity: Double { front(0) }
    func front(_ across: Double, rain: Bool = false) -> Double {
        if event != .storm {
            guard showering else { return 0 }
            let local = showerTime - 6 * across - (rain ? 1.5 : 0)
            let a = max(0, min(1, local / 6, (27 - local) / 7))
            return 0.54 * a * a * (3 - 2 * a)
        }
        let delay = max(0, min(1, across)) * 2.6
        let rise = eventTime - delay - (rain ? 1.3 : 0)
        let fade = (rain ? 11.1 : 12.4) + delay - eventTime
        let a = max(0, min(1, rise / 2.1, fade / 3.0))
        return a * a * (3 - 2 * a)
    }
    var progress: Int { complete ? 100 : stage + built * 88 / Site.total }
    var stone: Bool {
        stage == 11 ? (course == 0 || course == 7 && built % 2 == 0) : (stage == 0 || stage == 6 || stage == 9)
    }
    var timberSite: Int {
        if let fallen { return fallen }
        if stage == 11 { return (built + built / 6) % 4 }
        switch stage {
        case 1, 7: return 0
        case 2, 5, 10: return 1
        case 3, 8: return 2
        default: return 3
        }
    }
    var resource: Int {
        if stone {
            return stage == 9 || stage == 11 && built % 2 == 0 ? Int(layout.quarry.rounded()) - 7 : 10
        }
        let trunk = Int(layout.tree(timberSite).rounded())
        return trunk < cabin ? trunk - 8 : trunk + 8
    }
    func growth(_ site: Int) -> Double {
        guard let planted, planted.indices.contains(site) else { return 0 }
        let age = max(0, time - planted[site])
        let f = min(1, age / [11.0, 20, 30, 25][site])
        return f * (1.5 - 0.5 * f)
    }
    // A shorter walk on a narrow Dock leaves more time for joinery at each site.
    var workBeats: Int { stage < 11 ? 20 : max(16, 20 + Int((1378 - Double(width)) / 59)) }
    var taskDuration: Double { cargo ? Double(workBeats) * 0.6 : 3.6 }
    static let yardDuration = 4.2
    var hammerBeats: Double {
        if activity == .mend || activity == .wood { return visit * 1.35 }
        return activity == .build ? min(1, visit / Self.yardDuration) * 7 : taskFraction * Double(workBeats)
    }
    var hammerPhase: Double { hammerBeats.truncatingRemainder(dividingBy: 1) }
    var buildFraction: Double {
        let drop = max(0, min(1, (hammerPhase - 0.28) / 0.28))
        return (floor(hammerBeats) + drop) / (activity == .build ? 7 : Double(workBeats))
    }
    func wind(_ x: Double) -> Double {
        let gust = sin(time * 2.8 - x * 0.011)
        let wave = time.truncatingRemainder(dividingBy: 47) - 18 - 5 * x / Double(width * 2)
        let breeze = max(0, 1 - abs(wave) / 3)
        return 0.095 * breeze * breeze + 0.043 * gust + 0.019 * sin(time * 4.7 - x * 0.033) + front(
            x / Double(width * 2)) * (0.16 + 0.06 * gust)
    }
    var taskFraction: Double { min(1, waiting / taskDuration) }
    var perch: Double {
        if activity == .mend { return 0.64 * max(0, min(1, visit / 2, (12 - visit) / 2)) }
        guard roofSeat == true && x == cabin + 23 else { return 0 }
        let u = min(1, max(0, min(eventTime - 6.25, 14.5 - eventTime) / 1.6))
        return u * u * (3 - 2 * u)
    }
    var destination: Int {
        roofSeat == true
            ? cabin + 23
            : homecoming ? cabin : fireTarget ?? (resetting || complete ? x : waypoint ?? (cargo ? worksite : resource))
    }
    var walking: Bool { x != destination }
    var left: Bool {
        if walking { return x > destination }
        if let fire { return fire.full && fire.origin * Double(width) < position }
        if complete { return position > Double(cabin + 22) }
        if activity != nil { return false }
        return !cargo && !resetting && x > cabin
    }
    var resting: Bool { !walking && !cargo && waypoint != nil }
    var working: Bool { !walking && !complete && !resetting && waypoint == nil && cargo }
    var gathering: Bool { !walking && !complete && !resetting && waypoint == nil && !cargo }
    var carrying: Bool { cargo && !working && activity == nil }

    mutating func resize(_ newWidth: Int) {
        guard newWidth != width else { return }
        let ratio = Double(newWidth - 20) / Double(width - 20)
        position = 10 + (position - 10) * ratio
        if let dogX { self.dogX = 10 + (dogX - 10) * ratio }
        if let waypoint { self.waypoint = 10 + Int(Double(waypoint - 10) * ratio) }
        width = newWidth
        if let tree = fire?.tree {
            let origin = layout.tree(tree) / Double(width)
            fire?.origin = origin
        }
        alignActivity()
    }
    mutating func alignActivity() {
        if let errand, ![Pastime.peek, .read, .gift, .paint, .stars, .wave].contains(errand),
            let target = activityTarget(errand)
        {
            waypoint = min(width - 10, max(10, target))
        }
    }
    mutating func go(to spot: Int) {
        guard !resetting else { return }
        errand = nil
        waypoint = min(width - 10, max(10, spot))
        visit = 0
    }
    // The wolf's approach and exit are anchored to Dakota's position.
    var canPickUp: Bool {
        !complete && (event != .wolf || eventTime >= 11)
            && (fire?.thrown == nil || eventTime > (fire?.impact ?? 0) + 0.7)
    }
    mutating func place(at point: Double) {
        guard canPickUp else { return }
        roofSeat = nil
        position = min(Double(width - 10), max(10, point))
        go(to: x)
    }
    mutating func trigger(_ manual: Hazard? = nil) {
        guard !resetting && !complete else { return }
        if let manual {
            // Put manual events on top without consuming the next natural event.
            hazards = (hazards ?? []) + [manual]
        } else if hazards?.isEmpty ?? true {
            hazards = Hazard.allCases.shuffled()
        }
        errand = nil
        visitor = nil
        finishedAt = nil
        eventTime = 0.001
        if event == .fire {
            let tree = Int.random(in: 1...3)
            fire = Wildfire(origin: layout.tree(tree) / Double(width), tree: tree)
            if stage > 0 { fires = (fires ?? 0) + 1 }
        }
        if built > 0 {
            survivingStage = 11
            let cap = event == .fire ? 48 : event == .storm ? 24 : 6
            survivingPieces = max(1, built - Int.random(in: 1...cap))
        } else {
            survivingStage = Int.random(in: event!.survivors(stage))
        }
        roofSeat = nil
        cargo = false
        waiting = 0
        waypoint = nil
        visit = 0
    }

    mutating func advance(_ dt: Double, held: Bool = false, sky: Sky? = nil) {
        if forestStart == nil { forestStart = max(0, time - 80) }
        if planted?.count != 4 { planted = Array(repeating: time, count: 4) }
        time += dt
        ambient(dt)
        if complete {
            if homecoming {
                let delta = Double(cabin) - position
                position += min(abs(delta), dt * 90) * (delta < 0 ? -1 : 1)
            }
            if finale >= 32 && finale - dt < 32 {
                book?.write(
                    "In memory", "He died of old age, at home. We buried him under his favorite tree.", "leaf.fill")
            }
            if finale >= 48 { nextGeneration() }
            return
        }
        if held && !resetting { return }
        if resetting {
            let damageAt = fire.map { max($0.gust, $0.arrival(0.5)) } ?? 5.5
            func hits(_ t: Double) -> Int { Int(max(0, t - damageAt) / (fire == nil ? 0.46 : 0.36)) }
            let priorHits = hits(eventTime)
            eventTime += dt
            if fire != nil {
                fightFire(dt, held: held)
                if let fire, fire.saved {
                    if eventTime >= fire.impact + 2.5 {
                        book?.write(
                            "One bucket", "Put out the fire myself. The bucket gets a place at the table.", "drop.fill")
                        self.fire = nil
                        hazards?.removeLast()
                        eventTime = 0
                        survivingPieces = nil
                        survivingStage = nil
                        resetAt = min(11, max(resetAt, stage + 1))
                        if stage == 11 { scheduleSetback() }
                    }
                    return
                }
            }
            let floor = max(stage > 0 ? 1 : 0, survivingStage ?? stage)
            if event == .wolf {
                if eventTime >= 5.5 { stage = min(stage, floor) }
            } else {
                stage = max(floor, stage - (hits(eventTime) - priorHits))
            }
            if angry {
                if let remaining = survivingPieces { deliveries = remaining }
                improvements = min(improvements ?? 0, Project.allCases.filter { $0.unlock <= stage }.count)
            }
            if event == .storm && eventTime < 1 && roofSeat == nil {
                roofSeat = !held && (survivingStage ?? stage) >= 8 && Int.random(in: 0..<4) == 0
            }
            if held { roofSeat = false }
            if roofSeat == true {
                let delta = Double(cabin + 23) - position
                position += min(abs(delta), dt * 116) * (delta < 0 ? -1 : 1)
            }
            if event == .storm && eventTime >= 5.5 && fallen == nil {
                fallen = (1...3).max { growth($0) < growth($1) }
            }
            if eventTime >= 15 {
                book?.lastLoss = time
                switch event {
                case .fire:
                    book?.write("Wildfire", "Lost the woods. Left the seeds in the ground. We’ll see.", "flame.fill")
                case .storm:
                    let count = (book?.storms ?? book?.entries.filter { $0.title == "Storm" }.count ?? 0) + 1
                    book?.storms = count
                    book?.lastRain = time
                    damagedAt = stage >= 8 ? time : nil
                    book?.write(
                        "Storm",
                        roofSeat == true
                            ? "Sat on the roof and let it happen. The rain ran out of things to say first."
                            : "The storm left a tree down. Tomorrow it’s lumber.", "cloud.bolt.rain.fill")
                case .wolf:
                    book?.write(
                        "Wolf tracks", "Had a very close look at the local wildlife. From inside.", "pawprint.fill")
                case nil: break
                }
                roofSeat = nil
                if event == .fire {
                    fire = nil
                    damagedAt = nil
                    snowmanAt = nil
                    fallen = nil
                    forestStart = time
                    planted = Array(repeating: time, count: 4)
                }
                if hazards?.isEmpty == false { hazards?.removeLast() }
                survivingPieces = nil
                losses += 1
                eventTime = 0
                survivingStage = nil
                newAttempt()
            }
            return
        }
        if visitor == nil && time >= (nextVisitor ?? .infinity) {
            let eligible = Date().timeIntervalSince(book?.stagSeen ?? .distantPast) >= 7 * 86400
            let daylight = (sky ?? calendarSky).canEclipse
            let options = Visit.allCases.filter { $0 != .stag && ($0 != .eclipse || daylight) }
            invite(eligible ? .stag : options.randomElement()!)
        }
        if waypoint == nil && !cargo && waiting == 0 {
            if let damagedAt, stage >= 8 && time - damagedAt >= 45 {
                takeBreak(.mend)
            } else if let sunsetDay = sky?.sunsetDay, lastSunset != sunsetDay {
                takeBreak(.sunset)
                lastSunset = sunsetDay
            } else if let project, project.unlock <= stage {
                takeBreak(.build)
            } else if time >= (nextBreak ?? .infinity) {
                let light = sky ?? calendarSky
                let night = light.night > 0.6
                let round = breaks ?? 0
                breaks = round + 1
                var choices: [Pastime] = [.fish, .nap, .cook, .read, .peek]
                if Int.random(in: 0..<5) == 0 { choices = [.wave, .gift, night ? .stars : .paint] }
                if mood == .weary { choices.append(.nap) }
                if mood == .familiar { choices.append(.wave) }
                if round % 3 == 0 {
                    let seasonal = Pastime.allCases.filter { $0.season == light.season }
                    takeBreak(seasonal[(round / 3) % seasonal.count])
                } else if round % 3 == 2 && familyCount > 0 {
                    takeBreak(.cook)
                } else {
                    takeBreak(choices.randomElement()!)
                }
            }
        }
        if walking {
            let remaining = Double(destination) - position
            let speed = waypoint != nil ? 114.0 : (cargo ? 68.0 : 90.0)
            let distance = min(abs(remaining), dt * min(speed, 12 + abs(remaining) * 4))
            position += remaining < 0 ? -distance : distance
            if !walking { position = Double(destination) }
            if let sky, sky.weight(.winter) > 0.1 { leaveTrack() }
            return
        }
        if waypoint != nil {
            visit += dt
            if visit >= (errand == nil ? 3 : errand == .build ? Self.yardDuration : 12) {
                if errand == .mend { damagedAt = nil }
                if errand == .snowman { snowmanAt = time }
                if errand == .build { improvements = (improvements ?? 0) + 1 }
                if let act = errand, let note = act.note { book?.write(act.title, note.0, note.1) }
                waypoint = nil
                errand = nil
            }
            return
        }
        waiting += dt
        guard waiting >= taskDuration else { return }
        if cargo { installPiece(); return }
        if !stone {
            let site = timberSite
            if fallen != nil {
                book?.write("Salvage", "Cut the windfall into beams. The storm’s on the payroll now.", "tree.fill")
                fallen = nil
            }
            planted?[site] = time
        }
        cargo = true
        waiting = 0
    }
}
