import Foundation

struct JournalEntry: Codable {
    let date: Date
    let generation: Int
    let title, text, symbol: String
}

// Only game events and day-level relationship milestones belong in the save.
struct Chronicle: Codable {
    var entries = [JournalEntry]()
    var generation = 1
    var heir = false
    var days = 0, drops = 0, pats = 0, chats = 0
    var lastVisit: Date?, lateNight: Date?, stagSeen: Date?
    var habitDays: [String: Int]?
    var lastRain: Double?
    var storms: Int?
    var lastLoss: Double?
    var seasonStart = 0.0
    var firstSeason = Sky.local().season.rawValue
    var lastQuip = -600.0
    var lastObservation = -600.0

    mutating func write(_ title: String, _ text: String, _ symbol: String) {
        entries.append(JournalEntry(date: Date(), generation: generation, title: title, text: text, symbol: symbol))
        if entries.count > 100 {
            let important = ["heart.fill", "leaf.fill", "book.closed.fill"]
            entries.remove(at: entries.firstIndex { !important.contains($0.symbol) } ?? 0)
        }
    }

    mutating func visit(_ date: Date) -> String? {
        if let lastVisit, Calendar.current.isDate(lastVisit, inSameDayAs: date) { return nil }
        lastVisit = date
        days += 1
        let flights = drops
        drops = 0
        if days == 1 { return nil }
        if days == 7 { return "Seven days together. That’s six longer than my first marriage." }
        if flights >= 3 { return "Last time you dropped me \(flights) times. I’ve had the dog hide my passport." }
        if pats >= 3 && days % 2 == 0 { return "Dog heard you come in. He’s pretending he didn’t. Badly." }
        if chats >= 5 { return "There you are. I saved the worst of my opinions for you." }
        return "Day \(days) of us. I’ve stopped telling the deer you’re imaginary."
    }

    mutating func night(_ date: Date) -> String? {
        let calendar = Calendar.current
        guard calendar.component(.hour, from: date) < 4 else { return nil }
        let day = calendar.startOfDay(for: date)
        guard lateNight != day else { return nil }
        defer { lateNight = day }
        guard let previous = lateNight, calendar.dateComponents([.day], from: previous, to: day).day == 1 else {
            return nil
        }
        write("Night shift", "Two nights up late together. I put another log on.", "moon.stars.fill")
        return "Two nights in a row. You okay up there? I can keep the fire going."
    }
}

enum Habit: String {
    case typing, clicking, scrolling, focus
    var callbacks: [String] {
        switch self {
        case .typing:
            return [
                "That same furious typing again. Did they reply?",
                "I remember that keyboard. The deer have started moving the kids.",
            ]
        case .scrolling:
            return [
                "Still digging? You were halfway to the earth’s core last time.",
                "You’re scrolling again. At least put a canary down there.",
            ]
        case .clicking:
            return [
                "There’s that woodpecker again. My mistake. It’s your mouse.",
                "The clicking’s back. I put the dog in the house.",
            ]
        case .focus:
            return [
                "Another long stretch in one place. I saved you the good chair.",
                "You get absorbed like this sometimes. There’s coffee if you surface.",
            ]
        }
    }
}

enum Mood: String {
    case ambitious = "Ambitious", cynical = "Cynical", wise = "Philosophical"
    case weary = "Weather-beaten", tender = "Softhearted", reflective = "Reflective", familiar = "Fond", curious =
        "Curious"
    var lines: [String] {
        switch self {
        case .ambitious:
            return [
                "I’m putting in a second floor. Still deciding where the first one goes.",
                "See that patch of dirt? That’s the dining room. Wipe your feet.",
                "I’ve got a mortgage application and a reasonably flat rock. Let’s go.",
            ]
        case .cynical:
            return [
                "I’ve started numbering the roofs. Saves getting attached.",
                "If that cloud wants the house so badly it can start paying the taxes.",
                "I used to listen to rain to fall asleep. Now I count the nails.",
            ]
        case .wise:
            return [
                "Spent half my life building this place. Turns out I liked the building.",
                "I can still lift what I did at twenty. I just need to know about it on Monday.",
                "There’s a nick in that door from when the kids were small. I sand around it.",
                "I keep finding my father’s hands at the ends of my sleeves.",
            ]
        case .weary:
            return [
                "I’m getting good at building the same house. I hate that.",
                "At this point I just buy nails and throw them in the river.",
                "They say it builds character. I was hoping for a roof.",
                "I envy the dead. You put them somewhere and the weather leaves them there.",
            ]
        case .tender:
            return [
                "Kid asked if I’m afraid of dying. Wasn’t, until he asked.",
                "Little one calls the moon a porch light. Science can go to hell.",
                "I made the kid a chair. He sits in the box. Fairly devastating.",
                "I used to want a quiet house. Got it for ten minutes. Hated it.",
            ]
        case .reflective:
            return [
                "I spent all day in a hurry to get here. Here’s pretty good.",
                "I keep trying to remember this exact light. Costs me most of the sunset.",
                "The sun clocks out in front of everybody. I respect that.",
                "Another day gone. I got a splinter and saw a heron. I’d take it again.",
            ]
        case .familiar:
            return [
                "I told the dog you’re family. He went straight for your chair.",
                "You’ve seen me at my lowest. About half an inch above the trash.",
                "If you go first, how do I get out of this thing?",
                "Funny. I used to talk to myself. Now I wait for you.",
            ]
        case .curious:
            return [
                "A squirrel buried a nut, forgot it, and made a forest. I have a plan. Shit.",
                "Do fish get thirsty? Sorry. You looked like you were concentrating.",
                "If the universe has a purpose, it’s taking its sweet time telling the trout.",
            ]
        }
    }
}

extension Life {
    var generation: Int { book?.generation ?? 1 }
    var partner: String { ["June", "Iris", "Fern", "Hazel"][(max(1, generation) - 1) % 4] }
    var name: String { book?.heir == true ? "Dakota \(generation)" : "Dakota" }
    var mood: Mood {
        if angry || (losses >= 2 && time - (book?.lastLoss ?? 0) < 180) { return .weary }
        if activity == .sunset || (135...177).contains(time.truncatingRemainder(dividingBy: 300)) { return .reflective }
        if years >= 6 || complete { return .wise }
        if familyCount >= 2 && Int(time / 90) % 3 != 1 { return .tender }
        if (book?.storms ?? 0) >= 3 && Int(time / 90) % 3 != 2 { return .cynical }
        if stage < 11 && losses == 0 { return .ambitious }
        if (book?.chats ?? 0) + (book?.pats ?? 0) >= 6 || (book?.days ?? 0) >= 3 { return .familiar }
        return familyCount >= 2 ? .tender : .curious
    }

    mutating func recall(_ habit: Habit) -> String? {
        guard let today = book?.days else { return nil }
        let previous = book?.habitDays?[habit.rawValue]
        guard previous != today else { return nil }
        if book?.habitDays == nil { book?.habitDays = [:] }
        book?.habitDays?[habit.rawValue] = today
        guard let previous, previous < today else { return nil }
        return habit.callbacks[today % 2]
    }

    mutating func rememberActivity(_ line: String?) {
        guard let line, time - (book?.lastObservation ?? 0) > 540,
            book?.entries.suffix(10).contains(where: { $0.text == line }) == false
        else { return }
        book?.lastObservation = time
        book?.write("From upstairs", line, "quote.bubble.fill")
    }

    mutating func startJournal() {
        guard book == nil else { return }
        book = Chronicle()
        book?.seasonStart = time
        if losses > 0 { book?.lastLoss = time }
        let percent = progress
        book?.write(
            "The first page",
            time < 1
                ? "A pocket of nails, a patch of dirt. I’ve made worse decisions."
                : "Finally started writing things down. \(losses) setbacks so far. \(percent)% built. Still here.",
            "book.closed.fill")
    }

    mutating func nextGeneration() {
        let passOn = familyCount >= 2
        var history = book ?? Chronicle()
        history.generation += 1
        history.heir = passOn
        history.lastLoss = nil
        history.storms = 0
        history.lastRain = nil
        history.lastQuip = -600
        history.lastObservation = -600
        history.seasonStart -= time
        self = Life(width: width)
        book = history
        if passOn {
            stage = 11
            deliveries = Site.pieces
            improvements = Project.allCases.count
            planted = Array(repeating: -120, count: 4)
            forestStart = -300
            newAttempt()
        }
        book?.write(
            "Generation \(history.generation)",
            passOn
                ? "Dad left me his coat, the cabin and the mill. Found a shopping list in his pocket. Kept it."
                : "Starting over beside the old stones. The tree knows who lived here. I’ll ask it later.", "leaf.fill")
    }
}

extension Site {
    var story: String {
        [
            "The wheel turns. The creek does all the work and I sign the paperwork.",
            "The first tomato cost me a greenhouse. Hoping the second one’s cheaper.",
            "Built the barn. Now the mice have a cathedral.",
            "We ate outside. Even the smoke smelled like supper.",
            "Made the wind work off a little of what it owes me.",
            "I sanded the crib three times. A hand that small shouldn’t know a splinter.",
            "First jar of honey. Six thousand employees and I still did the dishes.",
            "The first word on the board was ‘why’. We’re still there.",
            "Planted trees for somebody I probably won’t meet.",
            "The kids made a rule against grown-ups. I’m underneath, holding the ladder.",
            "Burnt the first loaf. Shared the second one with everybody.",
            "Built a bridge. The dog still swims. I think he’s right.",
            "Found a little more universe. No additional instructions.",
            "Six rooms, no rent. The pigeons have it figured out.",
            "Enough chairs for everyone. I counted twice.",
            "The clock struck twelve. For once, there was nothing left to do.",
        ][rawValue]
    }
}
