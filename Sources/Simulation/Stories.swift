import Foundation

enum Pastime: String, CaseIterable, Codable {
    case fish = "Fishing", nap = "Napping", cook = "Cooking", read = "Smoke break"
    case paint = "Painting", stars = "Stargazing", gift = "Fetch a mystery", wave = "Waving hello"
    case sunset = "Watching the horizon", peek = "Peeking at the Dock", build = "Improving the yard"

    case sow = "Plant a garden", swim = "Swimming", harvest = "Pick pumpkins"
    case wood = "Split firewood", snowman = "Build a snowman", mend = "Patch the roof"

    var season: Season? {
        switch self {
        case .sow: return .spring
        case .swim: return .summer
        case .harvest: return .autumn
        case .wood, .snowman: return .winter
        default: return nil
        }
    }
    var note: (String, String)? {
        switch self {
        case .mend: return ("I found the leak. It was directly above my pillow.", "house.fill")
        case .paint: return ("Painted the valley. Made the mountains taller and my debt smaller.", "paintpalette.fill")
        case .stars: return ("Built a telescope. Watched the sky come apart in little streaks of gold.", "sparkles")
        case .gift: return ("The dog brought me a tiny crown. I’m afraid to ask who’s in charge now.", "crown.fill")
        default: return nil
        }
    }
    // Preserve the former raw value for saves made during a break.
    var title: String { self == .read ? "Reading" : rawValue }
    var lines: [String] {
        switch self {
        case .sow:
            return [
                "Buried a carrot seed. Feels more hopeful than most of my funerals.",
                "The rabbits sent me a thank-you note. Shit.",
            ]
        case .swim:
            return [
                "That trout just saw me in my underwear. We’re both going to need a minute.",
                "Been saving up for a pool. Apparently I own one.",
            ]
        case .harvest:
            return [
                "Grew a pumpkin the size of my head. Better cheekbones, too.",
                "That’s pie. The other one’s going to stare at strangers.",
            ]
        case .wood:
            return [
                "I was cold when I started. Now I’m sweating and I own a pile of sticks.",
                "A year to grow it. One evening to burn it. Hell of a business.",
            ]
        case .snowman:
            return [
                "I gave him my scarf. He’s got maybe three days. Let him have it.",
                "Look at that smile. Nobody’s told him about April.",
            ]
        case .mend:
            return [
                "The bed was getting rain. The garden was bone dry.",
                "I can do this blindfolded now. Which explains the first roof.",
            ]
        case .paint:
            return ["I left the mosquitoes out. It’s my painting.", "The trees posed for free. The dog wanted points."]
        case .stars:
            return [
                "I can see the beginning of time. Still can’t find my good sock.",
                "That light left home before I was born. Hell of a commute.",
            ]
        case .gift: return ["Where the hell did you get that?", "If anyone asks, that dog and I have never met."]
        case .wave:
            return [
                "Hey. Glad you’re here.", "Just checking you’re still enormous.",
                "Look at us. Two idiots making eye contact through glass.",
            ]
        case .fish:
            return [
                "Catch and release. Mostly release. So far just sitting.",
                "A fish has no concept of Tuesday. I envy the little bastard.",
                "I spent all morning trying to trick a trout. He’s up three worms.",
            ]
        case .nap:
            return [
                "If I don’t wake up, give the dog my half of the bed.",
                "I’m giving my problems a chance to solve themselves.",
                "The dead get eternity. I’m asking for twenty minutes.",
            ]
        case .cook:
            return [
                "Wild mushroom risotto. Could be a once-in-a-lifetime meal.",
                "I made enough for two. One of us is about to get very full.",
                "Recipe says serve immediately. Bit needy for a soup.",
            ]
        case .read:
            return [
                "This guy wrote 600 pages on the virtue of silence.",
                "I underlined the bit about letting go. Twice.",
                "Just got to the part where the author dies. It’s the foreword.",
                "I’ve read the same page six times. We’re practically married.",
            ]
        case .sunset:
            return [
                "All this for free. Somebody’s gonna put a fence around it.",
                "A whole day of my life, gone. Hell of a color, though.",
                "I’d enjoy the moment more if it’d hold still.",
            ]
        case .peek:
            return [
                "How many of those little squares does one person need?",
                "You keep a little bin down here. What goes in it? Be honest.",
                "Which one of these squares do you live in?",
            ]
        case .build: return ["I’ve got plans. The weather has notes."]
        }
    }
}

enum Visit: String, CaseIterable, Codable {
    case stag = "White stag"
    case meteor = "Meteor", bear = "Hungry bear", ufo = "UFO", trader = "Traveling merchant", aurora = "Northern lights"
    case bigfoot = "Bigfoot", stranger = "Hooded stranger", eclipse = "Solar eclipse"
    case giantFish = "Giant trout", angler = "Fishing bear"
    var lines: [String] {
        switch self {
        case .bigfoot:
            return [
                "He asked if I’d seen a little man. I said no. We have an understanding.",
                "Bigfoot saw me and called his wife. Nobody believes him either.",
            ]
        case .stranger:
            return [
                "Said he knew how I die. Charged me a dollar to keep walking.",
                "That coat looks familiar. I buried my dad in that coat.",
            ]
        case .eclipse:
            return [
                "For a second there I thought I’d forgotten to pay for the sun.",
                "Even the sun gets a break. I’m going to bring this up with management.",
            ]
        case .giantFish:
            return [
                "That fish is old enough to remember when this was all land.",
                "He threw me back. Said I was too small.",
            ]
        case .angler:
            return [
                "That bear caught breakfast with his hand. I bought a book.",
                "He got one. I’m sitting here holding a very expensive stick.",
            ]
        case .stag:
            return [
                "Easy. I’ve waited a long time to see this guy.", "I had a joke. I think I’ll shut up for a minute.",
            ]
        case .meteor:
            return [
                "Four billion years in space. Lands in my fucking yard.",
                "The universe sent a sign. Missed me by a foot.",
                "I wished for a little space. Poor choice of words.",
            ]
        case .bear:
            return [
                "He took the whole picnic. Left the kale. Fair.",
                "Property’s a social construct. The bear and I agree now.",
                "I said make yourself at home. He did. I’m moving out.",
            ]
        case .ufo:
            return [
                "I put in for that transfer six months ago.",
                "Imagine crossing a galaxy and getting me.",
                "They want our smartest life form. I’ll get the dog.",
            ]
        case .trader:
            return [
                "He sells maps of the afterlife. No returns.",
                "He offered me a lifetime guarantee. Then he checked my pulse.",
                "He’s selling inner peace. Apparently it comes in a six-pack.",
            ]
        case .aurora:
            return [
                "Oh, good. You see it too.",
                "Somewhere a guy’s trying to put an ad on that.",
                "Look up. I’ll be a smartass again in a minute.",
            ]
        }
    }
    var duration: Double { self == .aurora ? 45 : 15 }
}

enum Project: Int, CaseIterable {
    case garden, hammock, outhouse, workshop, porch
    var unlock: Int { [1, 3, 4, 6, 7][rawValue] }
}

extension Life {
    var activity: Pastime? { walking ? nil : errand }
    var years: Int { min(12, Int(time / 3600)) }
    var complete: Bool { finishedAt != nil }
    var visitorAge: Double { time - (visitorSince ?? time) }
    var petAge: Double { time - (pettedAt ?? -10) }
    var visitorFade: Double { min(1, max(0, visitorAge), max(0, (visitor?.duration ?? 0) - visitorAge)) }
    var project: Project? { Project(rawValue: improvements ?? 0) }
    var visitingDog: Bool { petAge < 2.2 }
    var stolenDinner: Bool { activity == .cook && visit >= 6 && stealsFood }
    var stealsFood: Bool { Int((time - visit) / 12) % 3 != 1 }
    var dogTarget: Double {
        if activity == .cook && stealsFood {
            return Double(width / 2) - (visit < 6 ? 26 : min(127, 26 + (visit - 6) * 50))
        }
        if activity == .gift {
            let distance = min(1, max(0, min(visit, 7 - visit) / 2.8))
            return position + 19 + distance * min(155, Double(width) - position - 32)
        }
        let behind = left ? 22.0 : -22.0
        let target = position + behind
        let fire = Double(width / 2 - 38)
        if target < 12 || target > Double(width - 12) { return position - behind }
        if abs(target - fire) < 16 { return fire - 19 }
        return target
    }
    mutating func invite(_ guest: Visit) {
        guard !resetting && !complete else { return }
        if guest == .stag { book?.stagSeen = Date() }
        if book?.entries.last?.title != guest.rawValue {
            book?.write(
                guest.rawValue,
                guest == .stag
                    ? "A white stag came through the mist. Even the dog held his breath."
                    : guest.lines.randomElement()!, "sparkles")
        }
        visitor = guest
        visitorSince = time
        nextVisitor = time + Double.random(in: 1200...2700)
    }
    mutating func takeBreak(_ kind: Pastime) {
        guard !resetting && !complete else { return }
        guard let target = activityTarget(kind) else { return }
        if kind == .gift && dogX == nil { dogX = Double(width - 10) }
        go(to: target)
        errand = kind
        if kind != .build { nextBreak = time + Double.random(in: 80...135) }
    }

    func activityTarget(_ kind: Pastime) -> Int? {
        let target: Int
        switch kind {
        case .paint, .stars, .wave, .gift:
            let clear = (width / 2 - 77...width / 2 + 28).contains(x) ? width / 2 - 83 : x
            target = max(30, min(clear, width - 48))
        case .sow, .harvest: target = Int(gardenX.rounded()) - 22
        case .swim: target = creek
        case .snowman: target = Int(layout.snowman.rounded()) - 15
        case .wood: target = Int(layout.center(.workshop).rounded()) - 27
        case .mend: target = cabin + 6
        case .fish: target = creek - 22
        case .nap:
            target = (improvements ?? 0) >= 2 ? Int(layout.center(.hammock).rounded()) : max(27, min(x, width - 27))
        case .cook: target = width / 2 - 55
        case .sunset: target = Int(layout.seat.rounded())
        case .read: target = max(26, min(x, width - 26))
        case .peek: target = Int.random(in: 26...width - 26)
        case .build:
            guard let project, project.unlock <= stage else { return nil }
            target = max(10, Int(layout.center(project).rounded()) - 15)
        }
        return target
    }

    mutating func ambient(_ dt: Double) {
        if time >= 12 && dogX == nil { dogX = position < Double(width) / 2 ? 12 : Double(width - 12) }
        if let dogX, !visitingDog {
            let delta = dogTarget - dogX
            self.dogX = dogX + min(abs(delta), dt * min(160, abs(delta) * 5)) * (delta < 0 ? -1 : 1)
        }
        if let visitor, visitorAge >= visitor.duration { self.visitor = nil }
        if nextVisitor == nil { nextVisitor = time + Double.random(in: 1200...2700) }
        if nextBreak == nil { nextBreak = time + 55 }
    }

    var warning: String {
        if event == .storm && (manualStorms ?? 0) > 1 {
            return "You keep clicking that damn cloud. God’s got a mouse."
        }
        if event == .storm && years >= 3 { return "Got the soup pot on. Lightning hates a moving target." }
        return event?.warning ?? ""
    }
    var reaction: String {
        if event == .fire && (fires ?? 0) >= 5 { return "I’m starting to think the trees are organized." }
        if event == .wolf && losses > 3 { return "Same wolf. Recognized the inside." }
        return event?.reaction(losses) ?? ""
    }
    static let pickupLines = [
        "Put me down, you enormous prick.",
        "I had a whole theory about free will until you did that.",
        "I can see my house from here. Mostly because it’s right there.",
        "So much for staying grounded.",
        "I asked for a sign. I got a very large hand.",
        "Is this what the rapture costs now?",
        "I’m not a fucking fridge magnet.",
        "I owe an apology to several people who said I’d go places.",
        "That’s one way to get above it all.",
    ]
}
