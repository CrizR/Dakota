import AppKit

// Only cumulative counts. No event taps, key codes, window titles or screen contents.
struct ActivityCounts {
    let keys, clicks, scrolls: UInt32
    let idle: Double

    static func current() -> ActivityCounts {
        func count(_ type: CGEventType) -> UInt32 {
            CGEventSource.counterForEventType(.combinedSessionState, eventType: type)
        }
        let idle = CGEventSource.secondsSinceLastEventType(
            .combinedSessionState, eventType: CGEventType(rawValue: UInt32.max)!)
        return ActivityCounts(
            keys: count(.keyDown), clicks: count(.leftMouseDown), scrolls: count(.scrollWheel), idle: idle)
    }
}

// Session only. App names and timing never become part of Life's save data.
struct Observations {
    private var app = "", previous = ""
    private var since = 0.0, lastLine = -120.0
    private var switches = [Double]()
    private var lastMinute = 0
    private var recent = [String]()
    private var samples = [(time: Double, counts: ActivityCounts)]()
    private var away = false, backAt = -120.0, revisited = false
    private(set) var journalLine: String?
    private(set) var habit: Habit?
    private var lastBurst = -120.0

    mutating func forgetActivity() {
        let recent = self.recent
        self = Observations()
        self.recent = recent
    }

    mutating func observe(_ name: String?, at now: Double, counts: ActivityCounts? = nil) {
        guard let name, !name.isEmpty, name.count <= 24, !name.contains(where: { $0.isNewline }) else {
            forgetActivity()
            return
        }
        if now - (samples.last?.time ?? now) > 10 { forgetActivity() }
        if let counts {
            if counts.idle >= 90 {
                away = true
                samples.removeAll()
                switches.removeAll()
                return
            }
            if away {
                away = false
                backAt = now
                app = ""
            }
        }
        switches.removeAll { now - $0 > 45 }
        if name != app {
            if !app.isEmpty { switches.append(now) }
            revisited = previous == name && now - since < 24 && !app.isEmpty
            previous = app
            app = name
            since = now
            lastMinute = 0
            samples.removeAll()
        }
        samples.removeAll { now - $0.time > 8 }
        if let counts { samples.append((now, counts)) }
    }

    mutating func comment(at now: Double, life: Life, requested: Bool = false, immediate: Bool = false) -> String? {
        journalLine = nil
        habit = nil
        guard !away, !app.isEmpty, requested || (now - lastLine >= 19 && (now - since >= 5 || now - backAt < 10)) else {
            return nil
        }
        let minutes = Int((now - since) / 60)
        var options = [String]()
        if now - backAt < 10 {
            options += [
                "Oh, you’re back. I’d just got the place to myself.",
                "There you are. I told the crows to give it another ten minutes.",
                "You went quiet. I started dividing up your shit.",
            ]
        }
        if switches.count >= 4, now - switches[switches.count - 4] <= 45 {
            options += [
                "Four app switches in under a minute. Even the dog stopped chasing you.",
                "Four switches. You looking for something or airing the place out?",
            ]
        }
        if revisited && now - since < 16 {
            options += [
                "Back in \(app) already? What’d you forget?",
                "We just left \(app). Did you leave the stove on?",
            ]
        }
        let beforeBurst = options.count
        var burst: Habit?
        if let first = samples.first, let last = samples.last, now - last.time < 2,
            last.time - first.time >= 2, now - lastBurst >= 90
        {
            if last.counts.keys >= first.counts.keys && last.counts.keys - first.counts.keys >= 36 {
                burst = .typing
                options += [
                    "Christ, that keyboard. Who are we mad at?",
                    "Easy on the keys. I just got the deer back.",
                    "Typing your will? Dakota’s spelled D-A-K-O-T-A.",
                ]
            } else if last.counts.scrolls >= first.counts.scrolls && last.counts.scrolls - first.counts.scrolls >= 80 {
                burst = .scrolling
                options += [
                    "Keep scrolling. You’re nearly at the part where it fixes your life.",
                    "You hit bedrock yet? I could use some gravel.",
                    "Whatever you just scrolled past, I agree with the third guy.",
                ]
            } else if last.counts.clicks >= first.counts.clicks && last.counts.clicks - first.counts.clicks >= 12 {
                burst = .clicking
                options += [
                    "That’s a lot of clicking. Is it dead yet?",
                    "I thought that was a woodpecker. It’s you.",
                ]
            }
        }
        let context = options.prefix(beforeBurst).filter { !recent.contains($0) }.randomElement()
        if let line = context ?? options.dropFirst(beforeBurst).filter({ !recent.contains($0) }).randomElement() {
            // Only the fixed burst jokes can be kept. Other lines can include an app name.
            if context == nil {
                habit = burst
                lastBurst = now
                journalLine = line
            }
            switches.removeAll()
            revisited = false
            backAt = -120
            return remember(line, at: now)
        }
        guard !immediate || (now - since < 12 && now - lastLine >= 25) else { return nil }
        options.removeAll()
        if minutes >= 2 && (lastMinute == 0 || minutes - lastMinute >= 10) {
            if minutes >= 12 { habit = .focus }
            lastMinute = minutes
            options.append("\(minutes) minutes in \(app). That’s \(minutes*24/5) hours down here.")
        }
        if !previous.isEmpty && now - since < 14 && previous.count + app.count <= 28 {
            options.append("From \(previous) to \(app). Did we lose the bastard?")
        }
        let priority = options.count
        switch app {
        case "Codex":
            options += [
                "Oh hell, Codex. Last time you were in there I got wolves.",
                "While you’re in Codex, see what a downstairs bathroom would cost.",
                "Codex again. If I wake up with a tail I’m gonna be pissed.",
                "Hey. Ask Codex if the deer can pay rent now.",
            ]
        case "Slack", "Discord", "Messages", "Microsoft Teams":
            options += [
                "\(app) again. Tell ’em I died. See if that buys us lunch.",
                "You’ve got \(app). I’ve got a woodpecker. Same damn job.",
            ]
        case "Mail", "Microsoft Outlook", "Outlook":
            options.append("You’re in \(app). If it’s the county, this is a shed.")
        case "Calendar", "Fantastical":
            options.append("While you’ve got \(app) open, pencil in a little time to rot.")
        case "Finder":
            options.append("Hey, while you’re in Finder, I’m missing a left boot. And a year.")
        case "Safari", "Google Chrome", "Arc", "Firefox", "Brave Browser", "Microsoft Edge":
            options.append("Since you’re in \(app), look up ‘wolf lifespan.’ No reason.")
        case "WebStorm", "Xcode", "Cursor", "Visual Studio Code", "Code":
            options.append("You’re in \(app). If you see a line that says wolf, delete it.")
        case "Terminal", "iTerm2", "Warp":
            options.append("\(app), huh. One typo and I’m a childhood memory.")
        case "zoom.us", "Zoom", "FaceTime":
            options.append("\(app). If I walk through the background naked, can we leave early?")
        case "Notes", "Notion", "Obsidian":
            options.append("Put this in \(app) for me. If I go first, the dog gets the house.")
        default: break
        }
        if options.isEmpty && now - since < 14 {
            options += [
                "What’s the plan in \(app)? I’ll tell the others.",
                "\(app), huh. Should I put coffee on or start digging?",
            ]
        }
        options[priority...].shuffle()
        if !immediate && life.carrying {
            options.append("You hold down \(app). I’ll haul this damn \(life.stone ? "rock" : "log").")
        } else if !immediate && life.familyCount > 1 {
            options.append("Kid asked what you do in \(app). Told him you control the weather.")
        } else if !immediate && life.working {
            options.append("Does \(app) have undo? Just checking. Don’t lean on that.")
        }
        guard let line = options.first(where: { !recent.contains($0) }) else { return nil }
        return remember(line, at: now)
    }

    private mutating func remember(_ line: String, at now: Double) -> String {
        lastLine = now
        recent = Array(recent.suffix(7)) + [line]
        return line
    }
}
