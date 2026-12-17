import AppKit

func checkObservations() {
    var observations = Observations()
    let builder = Life(width: 1378)
    observations.observe("Codex", at: 0)
    precondition(observations.comment(at: 4, life: builder) == nil)
    precondition(observations.comment(at: 6, life: builder)?.contains("Codex") == true)
    precondition(observations.comment(at: 7, life: builder) == nil)
    for (i, name) in ["Finder", "Slack", "Mail", "Codex"].enumerated() {
        observations.observe(name, at: 100 + Double(i))
    }
    precondition(observations.comment(at: 110, life: builder)?.contains("switches") == true)
    observations.observe("Test App", at: 120)
    precondition(observations.comment(at: 300, life: builder)?.contains("3 minutes in Test App") == true)
    observations.observe(nil, at: 301)
    precondition(observations.comment(at: 500, life: builder) == nil)
    let still = ActivityCounts(keys: 10, clicks: 4, scrolls: 2, idle: 0)
    for (sample, words) in [
        (ActivityCounts(keys: 50, clicks: 4, scrolls: 2, idle: 0), ["keyboard", "keys", "Typing"]),
        (ActivityCounts(keys: 10, clicks: 16, scrolls: 2, idle: 0), ["clicking", "woodpecker"]),
        (ActivityCounts(keys: 10, clicks: 4, scrolls: 85, idle: 0), ["scroll", "bedrock"]),
    ] {
        var session = Observations()
        session.observe("Test", at: 0, counts: still)
        session.observe("Test", at: 6, counts: sample)
        let line = session.comment(at: 6, life: builder, immediate: true) ?? ""
        precondition(words.contains { line.contains($0) } && session.journalLine == line)
        var witness = builder
        witness.rememberActivity(session.journalLine)
        precondition(witness.book?.entries.last?.text == line && !line.contains("Test"))
        precondition(session.comment(at: 7, life: builder, immediate: true) == nil)
        session.observe("Away", at: 100, counts: ActivityCounts(keys: 50, clicks: 16, scrolls: 85, idle: 96))
        precondition(session.comment(at: 100, life: builder) == nil)
        session.observe("Test", at: 101, counts: sample)
        let welcome = session.comment(at: 101, life: builder, immediate: true) ?? ""
        precondition(["back", "crows", "quiet"].contains { welcome.contains($0) })
    }
    var hopping = Observations()
    hopping.observe("Mail", at: 0, counts: still)
    hopping.observe("Finder", at: 3, counts: still)
    hopping.observe("Mail", at: 6, counts: still)
    precondition(
        hopping.comment(at: 11, life: builder, immediate: true)?.contains("Mail") == true && hopping.journalLine == nil)
    var onDemand = Observations()
    var clicked = Set<String>()
    for _ in 0..<4 {
        onDemand.forgetActivity()
        onDemand.observe("Codex", at: 0)
        if let line = onDemand.comment(at: 0, life: builder, requested: true) { clicked.insert(line) }
    }
    precondition(clicked.count == 4)
}

func checkMenu(_ hours: [Sky]) {
    let chat = Companion()
    let domain = "Dakota.check." + UUID().uuidString
    chat.defaults = UserDefaults(suiteName: domain)!
    defer { chat.defaults.removePersistentDomain(forName: domain) }
    chat.ignoreApps = true
    chat.sayOne([])
    precondition(chat.scene.quote == nil)
    chat.tellJoke(requested: false)
    let reply = chat.reply
    precondition(reply != nil && chat.scene.quote?.lowercased().contains("tap me") == true)
    chat.joke()
    precondition(chat.scene.quote == reply && chat.reply == nil)
    for choices in [Life.pickupLines, remarks, Pastime.read.lines, Visit.bear.lines] {
        let heard = choices.map { _ in
            chat.sayOne(choices); return chat.scene.quote!
        }
        precondition(Set(heard) == Set(choices))
        chat.sayOne(choices)
        precondition(chat.scene.quote != heard.last)
    }
    precondition(Pastime(rawValue: "Smoke break") == Pastime.read && Pastime.read.title == "Reading")
    chat.panel.ignoresMouseEvents = true
    chat.panel.orderBack(nil)
    chat.menuNeedsUpdate(chat.menu)
    precondition(chat.menu.item(withTitle: "Dakota’s Journal…")?.action == #selector(Companion.showJournal))
    let talk = chat.menu.indexOfItem(withTitle: "Talk to Dakota")
    precondition(talk >= 0)
    chat.scene.life.time = 6150
    chat.menu.performActionForItem(at: talk)
    precondition(chat.scene.life.book?.lastQuip == 6150 && chat.scene.life.book?.entries.last?.text == chat.scene.quote)
    let entriesBefore = chat.scene.life.book!.entries.count
    for _ in 0..<4 { chat.menu.performActionForItem(at: talk) }
    precondition(chat.scene.life.book?.entries.count == entriesBefore)
    chat.scene.life.time += 541
    chat.nextQuestion = chat.time + 60
    for _ in 0..<4 { chat.tellJoke(requested: false) }
    precondition(chat.scene.life.book?.lastQuip == 6691 && chat.scene.life.book?.entries.count == entriesBefore + 1)
    for _ in 0..<3 { chat.pickedUp() }
    precondition(chat.scene.quote?.hasPrefix("Third time") == true)
    let children = chat.menu.items.compactMap { $0.submenu }
    precondition(
        children.map { $0.title } == ["Activities", "Events", "Hover Zoom", "Sky & Seasons", "Ambience", "Preferences"])
    precondition(children[5].items.contains { $0.action == #selector(Companion.toggleLogin) })
    precondition(children[0].items.contains { $0.title == "Reading" })
    precondition(children[1].items.filter { $0.representedObject is Hazard }.count == 3)
    let menuZoom = children[2]
    precondition(chat.zoom.scale == 4 && menuZoom.item(withTitle: "4×")?.state == .on)
    for (index, scale) in HoverZoom.scales.enumerated() {
        menuZoom.performActionForItem(at: index)
        precondition(chat.zoom.scale == scale && HoverZoom(chat.scene, defaults: chat.defaults).scale == scale)
    }
    let sound = children[4]
    precondition(chat.ambienceLevel == .off && sound.item(withTitle: "Off")?.state == .on)
    chat.paused = true
    for level in AmbienceLevel.allCases {
        sound.performActionForItem(at: level.rawValue)
        precondition(chat.ambienceLevel == level && chat.defaults.integer(forKey: "ambienceLevel") == level.rawValue)
    }
    sound.performActionForItem(at: AmbienceLevel.off.rawValue)
    chat.paused = false
    let seasons = children[3]
    precondition(seasons.items.first?.state == .on)
    chat.quiet = true
    chat.nextVisitCheck = .infinity
    chat.nextLayout = .infinity
    for season in Season.allCases {
        chat.scene.life.time = 1710
        let title = String(describing: season).capitalized
        seasons.performActionForItem(at: seasons.indexOfItem(withTitle: title))
        precondition(chat.scene.sky.season == season && chat.scene.sky.hour == chat.scene.life.calendarSky.hour)
        precondition(chat.defaults.object(forKey: "selectedSeason") as? Int == season.rawValue)
        for (step, expected) in hours.enumerated() {
            chat.scene.life.time = Double(1800 + step * 75)
            chat.tick(chat.last + 0.2)
            let sky = chat.scene.sky
            precondition(
                sky.season == season && sky.transition == 0 && sky.hour == expected.hour && sky.night == expected.night)
        }
    }
    chat.scene.life.time = 1710
    seasons.performActionForItem(at: 0)
    precondition(chat.scene.sky.transition == 0.5 && chat.defaults.object(forKey: "selectedSeason") == nil)
    chat.paused = true
    chat.menuNeedsUpdate(chat.menu)
    precondition(chat.menu.item(withTitle: "Activities")!.submenu!.items.allSatisfy { $0.action == nil })
    chat.panel.orderOut(nil)
}
