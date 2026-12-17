import AppKit
import ServiceManagement

final class Companion: NSObject, NSApplicationDelegate, NSMenuDelegate {
    var defaults = UserDefaults.standard
    let panel = meadowPanel()
    let scene = Scene(frame: NSRect(origin: .zero, size: sceneSize))
    let menu = NSMenu()
    let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    var stopFrames: (() -> Void)?
    var last = 0.0, nextLine = 0.0, clearAt = 0.0, nextLayout = 0.0
    var time: Double { scene.life.time }
    var paused = false, quiet = false
    lazy var ambienceLevel = AmbienceLevel(rawValue: defaults.integer(forKey: "ambienceLevel")) ?? .off
    private var ambience: Ambience?
    private var nextAmbience = 0.0
    private var remaining = [String: [String]]()
    var observations = Observations()
    var nextSample = 0.0
    var nextQuestion = 0.0
    var reply: String?
    var questions = [(String, String)]()
    lazy var ignoreApps = defaults.bool(forKey: "ignoreApps")
    lazy var selectedSeason = (defaults.object(forKey: "selectedSeason") as? Int).flatMap(Season.init(rawValue:))
    var currentSky: Sky {
        if let selectedSeason { return Sky.cycle(time, season: selectedSeason) }
        return scene.life.calendarSky
    }
    var journal: Journal?
    lazy var zoom = HoverZoom(scene, defaults: defaults)
    var nextVisitCheck = 0.0
    var conversations = 0
    var now: Double { CACurrentMediaTime() }

    private func restoreJourney() {
        if let data = defaults.data(forKey: "stormJourney"),
            let prior = try? JSONDecoder().decode(Life.self, from: data),
            prior.width >= 320, stages.indices.contains(prior.stage),
            (8...11).contains(prior.resetAt), prior.stage <= prior.resetAt,
            (0...prior.stage).contains(prior.survivingStage ?? 0),
            (0...Site.total).contains(prior.built), (0...3).contains(prior.familyCount),
            prior.stage < prior.resetAt || prior.resetting || prior.stage == 11
        {
            scene.life = prior
            scene.life.alignActivity()
            if prior.stage > 0 && prior.survivingStage == 0 { scene.life.survivingStage = 1 }
            if prior.complete && prior.built < Site.total {
                scene.life.finishedAt = nil
                scene.life.lucky = true
            }
            if prior.event == .fire && prior.fire == nil {
                scene.life.fire = Wildfire(origin: 0.10, gust: 3.7, thrown: 4)
            }
        }
        scene.life.startJournal()
        scene.sky = currentSky
        if let fallen = scene.life.fallen, !(0...3).contains(fallen) { scene.life.fallen = nil }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        restoreJourney()
        paused = defaults.bool(forKey: "paused")
        quiet = defaults.bool(forKey: "quiet")
        panel.contentView = scene
        scene.owner = self
        scene.registerForDraggedTypes([.fileURL])
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(woke), name: NSWorkspace.didWakeNotification, object: nil)
        for name in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification] {
            NSWorkspace.shared.notificationCenter.addObserver(
                self, selector: #selector(dockChanged), name: name, object: nil)
        }
        scene.setAccessibilityElement(true)
        scene.setAccessibilityRole(.button)
        scene.setAccessibilityLabel("Dakota in the woods")
        scene.setAccessibilityHelp(
            "Hover over the meadow to magnify it. Click Dakota for a joke. Drag or flick him, or drop a file on him. Click the meadow to walk, the dog to pet him, or a fruit tree to shake it."
        )
        menu.delegate = self
        status.menu = menu
        status.button?.toolTip = "Dakota"
        status.button?.setAccessibilityLabel("Dakota")
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { _ in
            let p = NSBezierPath()
            p.move(to: NSPoint(x: 9, y: 0))
            for (x, y) in [
                (14, 7), (12, 7), (16, 12), (13, 12), (17, 15), (10, 15), (10, 18),
                (8, 18), (8, 15), (1, 15), (5, 12), (2, 12), (6, 7), (4, 7),
            ] {
                p.line(to: NSPoint(x: x, y: y))
            }
            p.close()
            NSColor.black.setFill()
            p.fill()
            return true
        }
        image.isTemplate = true
        status.button?.image = image
        show()
        woke()
        if !quiet && !paused && time < 1 && scene.quote == nil {
            say("I’m Dakota. Got a dream, no tools, and absolutely no insurance.")
        }
    }
    @objc func woke() {
        nextVisitCheck = 0
    }
    @objc func showJournal() {
        if journal == nil { journal = Journal() }
        journal?.update(scene.life)
        journal?.window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    func pickedUp() {
        scene.life.book?.drops += 1
        let count = scene.life.book?.drops ?? 0
        if count == 3 {
            let line = "Third time today. Interesting leadership style."
            scene.life.book?.write("Air travel", line, "wind")
            if !quiet { say(line) }
        } else if count > 3 && count % 5 == 0 {
            if !quiet { say("\(count) flights today. Do I get miles for this shit?") }
        } else if !quiet {
            sayOne(Life.pickupLines)
        }
    }
    @objc func dockChanged() { nextLayout = now + 0.45 }
    func place() {
        guard
            let screen = NSScreen.screens.first(where: { $0.visibleFrame.minY > $0.frame.minY + 4 })
                ?? NSScreen.main
        else { return }
        let dock = dockBounds(on: screen)
        var frame = meadowFrame(dock)
        frame.size.height = Lens.size.height
        let top = -skyRoom - (frame.height - sceneSize.height)
        guard panel.frame != frame || scene.bounds.minY != top else { return }
        scene.life.resize(Int(frame.width))
        panel.setFrame(frame, display: false)
        scene.setBoundsOrigin(NSPoint(x: 0, y: top))
        scene.needsDisplay = true
    }
    func applicationDidChangeScreenParameters(_ notification: Notification) { place() }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !panel.isVisible { show() }
        return true
    }
    func applicationWillTerminate(_ notification: Notification) { save() }
    func save() {
        if let journey = try? JSONEncoder().encode(scene.life) { defaults.set(journey, forKey: "stormJourney") }
    }
    func show() {
        place()
        panel.orderBack(nil)
        last = now
        nextLine = time + 16
        nextQuestion = time + 60
        stopFrames?()
        if #available(macOS 14, *) {
            let link = scene.displayLink(target: self, selector: #selector(frame(_:)))
            link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 60, preferred: 60)
            link.add(to: .main, forMode: .common)
            // Keep building while windows cover the meadow and display callbacks pause.
            let covered = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in
                guard let self, self.now - self.last > 0.1 else { return }
                self.tick(self.now)
            }
            RunLoop.main.add(covered, forMode: .common)
            stopFrames = {
                link.invalidate(); covered.invalidate()
            }
        } else {
            let timer = Timer(timeInterval: 1.0 / 60, repeats: true) { [weak self] _ in
                self?.tick(CACurrentMediaTime())
            }
            RunLoop.main.add(timer, forMode: .common)
            stopFrames = { timer.invalidate() }
        }
        scene.needsDisplay = true
        tick(last)
    }
    @available(macOS 14, *)
    @objc func frame(_ link: CADisplayLink) { tick(link.targetTimestamp) }

    func tick(_ t: Double) {
        let visible = panel.occlusionState.contains(.visible)
        if !visible && t - last < 0.1 { return }
        if t >= nextLayout {
            place()
            nextLayout = t + 1.5
        }
        let sampled = !paused && !quiet && !ignoreApps && t >= nextSample
        if sampled {
            observeApp()
            nextSample = t + 1
        }
        let elapsed = max(0, min(t - last, 0.3))
        last = t
        if scene.quote != nil {
            if t >= clearAt {
                scene.quote = nil
            } else if !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
                let alpha = min(1, scene.quoteOpacity + elapsed * 6, (clearAt - t) * 3)
                if alpha != scene.quoteOpacity {
                    scene.quoteOpacity = alpha
                    scene.needsDisplay = true
                }
            } else {
                scene.quoteOpacity = 1
            }
        }
        if scene.inspection > 0 {
            scene.inspection = max(0, scene.inspection - elapsed)
            if scene.inspection == 0 { scene.needsDisplay = true }
        }
        if !paused {
            scene.sky = currentSky
            if t >= nextVisitCheck {
                let date = Date()
                let greeting = scene.life.book?.visit(date)
                var late: String?
                if !quiet && !ignoreApps && ActivityCounts.current().idle < 30 {
                    late = scene.life.book?.night(date)
                }
                if !quiet && !scene.life.resetting && !scene.life.complete, let line = late ?? greeting { say(line) }
                nextVisitCheck = t + 30
            }
            let old = scene.life
            scene.animate(elapsed)
            scene.life.advance(
                elapsed, held: scene.grab != nil || scene.toss.flying || scene.inspection > 0 || scene.fileOver,
                sky: scene.sky)
            let life = scene.life
            if journal?.window.isVisible == true && Int(old.time) != Int(time) { journal?.update(life) }
            let reduced = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
            if visible
                && (!reduced || life.stage != old.stage || life.walking != old.walking || life.angry != old.angry
                    || life.visitor != old.visitor || Int(time) != Int(old.time))
            {
                scene.needsDisplay = true
            }
            if Int(time / 10) != Int(old.time / 10) || life.stage != old.stage || life.built != old.built
                || life.resetting != old.resetting
            {
                save()
            }
            if old.complete && !life.complete {
                scene.quote = nil
                observations = Observations()
                nextLine = time + 35
                nextQuestion = time + 60
            }
            if !quiet {
                if old.complete && !life.complete {
                    say(
                        life.book?.heir == true
                            ? "Dad left me the mill. And a coat full of sawdust."
                            : "Empty lot. Fresh air. Weird sense of déjà vu.")
                } else if life.familyCount > old.familyCount {
                    say(
                        [
                            "That’s \(life.partner). She brought coffee. I’m in deep shit.",
                            "We had a kid. I miss silence. I like this more.",
                            "Two kids. I’m officially outnumbered by people who eat dirt.",
                        ][life.familyCount - 1])
                } else if life.complete && old.finale < 21 && life.finale >= 21 {
                    say("Took a lifetime. Hell of a view, though.")
                } else if life.departed && !old.departed {
                    scene.quote = nil
                } else if let fire = life.fire,
                    fire.saved && old.eventTime < fire.impact && life.eventTime >= fire.impact
                {
                    sayOne([
                        "One bucket. Whole fire department’s out of a job.", "I’ll be damned. Water.",
                        "Someone get this bucket a medal.",
                    ])
                } else if life.stolenDinner && !old.stolenDinner && life.dogX != nil {
                    sayOne([
                        "That was my dinner. Look at him. Not one goddamn regret.",
                        "The dog’s eaten. The rest of us are smelling the pan.",
                    ])
                } else if life.perch > 0.9 && old.perch <= 0.9 {
                    sayOne([
                        "I’m going to sit here until one of us apologizes.", "I used to come up here for the view.",
                        "I’m letting the rain finish its argument.",
                    ])
                } else if life.angry && !old.angry && life.roofSeat != true {
                    sayOne([
                        life.reaction, "I had plans for the rest of that afternoon.",
                        "I’m going to need a minute. And a new everything.",
                    ])
                } else if life.resetting && !old.resetting {
                    warn(life)
                } else if life.complete && !old.complete {
                    say("Holy shit. I finished it. I think I’m happy.")
                } else if let visitor = life.visitor, old.visitor == nil {
                    sayOne(visitor.lines)
                } else if life.dogX != nil && old.dogX == nil {
                    say("Stray dog just moved in. That makes two of us.")
                } else if life.activity == .gift && old.visit < 7 && life.visit >= 7 {
                    sayOne(Pastime.gift.lines)
                } else if let act = life.activity,
                    act != .build && act != .gift && old.activity == nil && scene.quote == nil
                {
                    sayOne(act.lines)
                } else if life.caught && !old.caught {
                    scene.quote = nil
                } else if old.event == .storm && !life.resetting {
                    sayOne([
                        "Still standing. Both of us. Weird.", "I’m going to write a very stern letter to the sea.",
                        "Good talk, sky.",
                    ])
                } else if !life.complete && !life.resetting && scene.quote == nil && scene.grab == nil {
                    if time >= nextLine || (time >= nextQuestion && t - clearAt > 12) {
                        tellJoke(requested: false)
                    } else if sampled && t - clearAt > 8,
                        let line = observations.comment(at: now, life: life, immediate: true)
                    {
                        respond(line)
                    }
                }
            }
        }
        if ambienceLevel != .off && !paused && t >= nextAmbience { updateAmbience(at: t) }
        zoom.update(visible ? scene.updateHitArea() : nil, at: t)
    }
    // Deal each set once, keeping the last line out of the next opening draw.
    func sayOne(_ choices: [String]) {
        guard let key = choices.first else { return }
        var deck = remaining[key] ?? choices.shuffled()
        let line = deck.removeLast()
        if deck.isEmpty {
            deck = choices.shuffled()
            if deck.last == line && deck.count > 1 { deck.swapAt(0, deck.count - 1) }
        }
        remaining[key] = deck
        say(line)
    }
    func say(_ text: String, reply: String? = nil) {
        self.reply = reply
        if scene.quote == nil { scene.quoteOpacity = 0 }
        scene.quote = text
        clearAt = now + max(reply == nil ? 6 : 10, Double(text.count) * 0.09)
        nextLine = time + Double.random(in: 26...43)
    }
    func respond(_ line: String) {
        let callback = observations.habit.flatMap { scene.life.recall($0) }
        scene.life.rememberActivity(callback ?? observations.journalLine)
        say(callback ?? line)
    }
    func observeApp() {
        observations.observe(
            NSWorkspace.shared.frontmostApplication?.localizedName, at: now,
            counts: quiet || paused ? nil : .current())
    }
    @objc func joke() {
        guard !scene.life.departed && !scene.life.caught else { return }
        scene.life.book?.chats += 1
        tellJoke(requested: true)
    }
    func tellJoke(requested: Bool) {
        guard !scene.life.departed && !scene.life.caught else { return }
        if requested, scene.quote != nil, let reply {
            say(reply)
            return
        }
        if !requested && time >= nextQuestion {
            if questions.isEmpty {
                questions = [
                    ("You got a second? Tap me. It’s serious.", "Do you think the deer know they’re all named Steve?"),
                    ("Tap me if you’d help me move a body.", "It’s a possum. Oh shit. Never mind. He’s fine."),
                    ("Tap me if you’re actually working.", "Uh huh. And yet here you are, poking a little guy."),
                    (
                        "Hey. Tap me if you can keep a secret.",
                        "I move the same rock back and forth when you’re looking."
                    ),
                    ("Tap me if you want the good news.", "We’re still here. That was also the bad news."),
                    ("Tap me. I need a witness.", "That squirrel started it. That’s all you need to remember."),
                ].shuffled()
            }
            let pair = questions.removeLast()
            say(pair.0, reply: pair.1)
            nextQuestion = time + Double.random(in: 100...175)
            return
        }
        conversations += 1
        if conversations % 4 == 1 {
            sayOne(scene.life.mood.lines)
            let spokenAt = time
            if let line = scene.quote, spokenAt - (scene.life.book?.lastQuip ?? 0) > 540 {
                scene.life.book?.lastQuip = spokenAt
                scene.life.book?.write("A passing thought", line, "quote.bubble.fill")
            }
            return
        }
        if !ignoreApps {
            if requested {
                if quiet || paused { observations.forgetActivity() }
                observeApp()
            }
            if let line = observations.comment(at: now, life: scene.life, requested: requested) {
                respond(line)
                return
            }
        }
        sayOne(remarks)
    }
    @objc func requestDockAccess() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }
    @objc func toggleLogin() {
        let service = SMAppService.mainApp
        do {
            switch service.status {
            case .enabled: try service.unregister()
            case .requiresApproval: SMAppService.openSystemSettingsLoginItems()
            default:
                try service.register()
                if service.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
            }
        } catch {
            NSAlert(error: error).runModal()
        }
    }
    @objc func toggleAppJokes() {
        ignoreApps.toggle()
        defaults.set(ignoreApps, forKey: "ignoreApps")
        observations = Observations()
        scene.quote = nil
        if ignoreApps {
            scene.life.book?.lateNight = nil
            scene.life.book?.habitDays = nil
            save()
        }
    }
    private func updateAmbience(at time: Double) {
        nextAmbience = time + 0.25
        guard ambienceLevel != .off && !paused && panel.isVisible else {
            ambience?.suspend()
            return
        }
        if ambience == nil { ambience = Ambience() }
        ambience?.update(scene.life, scene.sky, level: ambienceLevel, at: time)
    }

    @objc func chooseAmbience(_ item: NSMenuItem) {
        guard let value = item.representedObject as? AmbienceLevel else { return }
        ambienceLevel = value
        defaults.set(value.rawValue, forKey: "ambienceLevel")
        updateAmbience(at: now)
    }

    @objc func togglePause() {
        observations = Observations()
        paused.toggle()
        updateAmbience(at: now)
        defaults.set(paused, forKey: "paused")
        save()
    }
    @objc func toggleQuiet() {
        observations = Observations()
        quiet.toggle()
        defaults.set(quiet, forKey: "quiet")
        scene.quote = nil
        nextLine = time + 35
    }
    @objc func toggleVisible() {
        if panel.isVisible {
            stopFrames?()
            stopFrames = nil
            observations = Observations()
            zoom.hide()
            panel.orderOut(nil)
            ambience?.suspend()
            scene.quote = nil
            save()
        } else {
            show()
        }
    }
    func warn(_ life: Life) {
        switch life.event {
        case .storm:
            sayOne([life.warning, "I see the sky’s been reading my plans.", "Ah. My annual performance review."])
        case .wolf:
            sayOne([
                life.warning, "I’ve reconsidered my position on fences.",
                "Oh good. A second opinion on the food chain.",
            ])
        case .fire:
            sayOne([life.warning, "Time to find out if this bucket was worth the money.", "Lovely sunset. Hang on."])
        case nil: break
        }
    }
    @objc func triggerEvent(_ sender: NSMenuItem) {
        guard !paused, !scene.life.resetting, let hazard = sender.representedObject as? Hazard else { return }
        if hazard == .storm { scene.life.manualStorms = (scene.life.manualStorms ?? 0) + 1 }
        scene.life.trigger(hazard)
        if !quiet { warn(scene.life) }
        scene.needsDisplay = true
        save()
    }
    @objc func chooseSeason(_ item: NSMenuItem) {
        selectedSeason = item.representedObject as? Season
        defaults.set(selectedSeason?.rawValue, forKey: "selectedSeason")
        scene.sky = currentSky
        scene.needsDisplay = true
    }
    @objc func choose(_ item: NSMenuItem) {
        guard !paused && !scene.life.resetting && !scene.life.complete else { return }
        if let guest = item.representedObject as? Visit {
            scene.life.invite(guest)
            if !quiet { sayOne(guest.lines) }
        } else if let act = item.representedObject as? Pastime {
            scene.life.takeBreak(act)
        } else {
            scene.life.lucky = true
            scene.life.resetAt = 11
            if !quiet { say("Forecast says clear through the last nail. That’s oddly specific.") }
        }
        save()
        scene.needsDisplay = true
    }
    @objc func quit() { NSApp.terminate(nil) }
}
