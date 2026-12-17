import Foundation

enum Site: Int, CaseIterable {
    case mill, greenhouse, barn, kitchen, windmill, nursery, apiary, school
    case orchard, treehouse, bakery, bridge, observatory, dovecote, lodge, clock
    var title: String {
        [
            "Watermill", "Greenhouse", "Red barn", "Summer kitchen", "Windmill", "Nursery", "Bee yard", "Schoolhouse",
            "Orchard", "Treehouse", "Bakery", "Creek bridge", "Observatory", "Dovecote", "Family lodge", "Clock tower",
        ][rawValue]
    }
    static let courses = ["Footings", "Floor", "Posts", "Panels", "Beams", "Rafters", "Roof", "Trim", "Fittings"]
    static let pieces = courses.count * 6
    static let total = allCases.count * pieces
    static let births = [1, 5, 9].map { $0 * pieces }
}

extension Life {
    var built: Int { deliveries ?? 0 }
    var site: Site? { stage == 11 ? Site(rawValue: built / Site.pieces) : nil }
    var course: Int { built % Site.pieces / 6 }
    var worksite: Int {
        guard let site else { return cabin }
        let center = layout.center(site)
        let offset = Double(built % 6 * 6 - 15) * layout.scale(at: center)
        return max(10, Int((center + offset).rounded()) - 8)
    }
    var workTitle: String {
        if let fire {
            return fire.saved && eventTime > fire.impact ? "Fire out" : fire.full ? "Fighting fire" : "Fetching water"
        }
        if let event { return event.rawValue }
        if complete { return departed ? "Rest in peace, \(name)" : "Home at last" }
        if let errand { return errand.title }
        if !cargo && !stone && fallen != nil { return "Salvaging fallen timber" }
        if let site { return "\(site.title) · \(course==8 ? site.courseTitle : Site.courses[course]) \(built%6+1)/6" }
        return stages[stage]
    }
    var familyCount: Int { relatives ?? 0 }
    var finale: Double { time - (finishedAt ?? time) }
    var departed: Bool { complete && finale >= 32 }
    var homecoming: Bool { complete && finale < 12 }
    mutating func scheduleSetback() {
        nextSetback = min(Site.total - 1, built + Int.random(in: 18...64))
    }
    mutating func newAttempt() {
        lucky = Int.random(in: 1...20) == 1
        if stage == 11 { scheduleSetback() }
        resetAt = lucky == true ? 11 : Int.random(in: min(11, max(8, stage + 1))...11)
    }
    mutating func installPiece() {
        if built == Site.total - 1 && lucky != true {
            trigger()
            return
        }
        if stage < 11 {
            stage += 1
            if stage == 11 {
                book?.write("Home", "The door sticks. It’s the first door I’ve ever been glad to have.", "house.fill")
            }
        } else {
            let previous = familyCount
            deliveries = built + 1
            if built % Site.pieces == 0, let finished = Site(rawValue: built / Site.pieces - 1) {
                book?.write(finished.title, finished.story, "hammer.fill")
            }
            relatives = max(familyCount, Site.births.filter { built >= $0 }.count)
            if familyCount > previous {
                let story = [
                    "\(partner) arrived with two cups of coffee. She’d already decided.",
                    "Our first kid. All ten fingers wrapped around one of mine.",
                    "Another little voice. I’m going to miss this noise someday.",
                ][familyCount - 1]
                let title = [partner, "A new arrival", "Four of us"][familyCount - 1]
                book?.write(title, story, "heart.fill")
            }
        }
        cargo = false
        waiting = 0
        if stage >= resetAt && lucky != true && built >= (nextSetback ?? 0) {
            trigger()
            return
        }
        if built == Site.total {
            book?.write(
                "Home at last", "Every last nail. Left the hammer out for whoever comes next.", "book.closed.fill")
            finishedAt = time
            visitor = nil
        }
    }
}
