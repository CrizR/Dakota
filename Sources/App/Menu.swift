import AppKit
import ServiceManagement

extension Companion {
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let life = scene.life
        let busy = paused || life.resetting || life.complete
        @discardableResult
        func add(
            _ title: String, _ action: Selector? = nil, icon: String? = nil, to parent: NSMenu,
            value: Any? = nil, checked: Bool = false
        ) -> NSMenuItem {
            let item = parent.addItem(withTitle: title, action: action, keyEquivalent: "")
            item.target = self
            item.representedObject = value
            if let icon { item.image = NSImage(systemSymbolName: icon, accessibilityDescription: nil) }
            if checked { item.state = .on }
            return item
        }
        func group(_ title: String, _ symbol: String) -> NSMenu {
            let child = NSMenu(title: title)
            add(title, icon: symbol, to: menu).submenu = child
            return child
        }
        var title = "\(life.name)  ·  \(life.progress)%"
        if life.stage == 11 { title += "  ·  \(life.built/Site.pieces)/\(Site.allCases.count) projects" }
        add(title, to: menu).attributedTitle = NSAttributedString(
            string: title,
            attributes: [.font: NSFont.systemFont(ofSize: 13, weight: .semibold), .foregroundColor: NSColor.labelColor])
        add(life.workTitle + "  ·  " + life.mood.rawValue, to: menu)
        menu.addItem(.separator())
        add("Dakota’s Journal…", #selector(showJournal), icon: "book.closed", to: menu)
        if panel.isVisible {
            add("Talk to " + life.name, #selector(joke), icon: "bubble.left", to: menu)
            let activities = group("Activities", "book")
            for act in Pastime.allCases where act != .build {
                if let season = act.season, season != scene.sky.season { continue }
                if act == .mend && (life.damagedAt == nil || life.stage < 8) { continue }
                add(
                    act.title, busy ? nil : #selector(choose(_:)), to: activities, value: act,
                    checked: life.errand == act)
            }
            let events = group("Events", "sparkles")
            for guest in Visit.allCases {
                let waitForDay = guest == .eclipse && !scene.sky.canEclipse
                add(
                    guest.rawValue + (waitForDay ? " · daylight only" : ""),
                    busy || waitForDay ? nil : #selector(choose(_:)), to: events, value: guest,
                    checked: life.visitor == guest)
            }
            events.addItem(.separator())
            add("Can damage the homestead", to: events)
            for hazard in Hazard.allCases {
                add(hazard.menuTitle, busy ? nil : #selector(triggerEvent(_:)), to: events, value: hazard)
            }
            menu.addItem(.separator())
            let magnification = group("Hover Zoom", "plus.magnifyingglass")
            for scale in HoverZoom.scales {
                let item = add(
                    scale == 0 ? "Off" : "\(scale)×", #selector(HoverZoom.choose(_:)),
                    to: magnification, value: scale, checked: zoom.scale == scale)
                item.target = zoom
            }
            let sky = group("Sky & Seasons", "sun.max")
            add("Automatic · Every 30 min", #selector(chooseSeason(_:)), to: sky, checked: selectedSeason == nil)
            sky.addItem(.separator())
            for season in [Season.spring, .summer, .autumn, .winter] {
                add(
                    String(describing: season).capitalized, #selector(chooseSeason(_:)), to: sky, value: season,
                    checked: selectedSeason == season)
            }
            let sound = group("Ambience", "speaker.wave.2")
            for level in AmbienceLevel.allCases {
                add(
                    level.title, #selector(chooseAmbience(_:)), to: sound, value: level, checked: ambienceLevel == level
                )
            }
            let settings = group("Preferences", "gearshape")
            let login = SMAppService.mainApp.status
            add(
                login == .requiresApproval ? "Approve Open at Login…" : "Open at Login", #selector(toggleLogin),
                to: settings, checked: login == .enabled)
            if !AXIsProcessTrusted() {
                add("Exact Dock sizing via Accessibility…", #selector(requestDockAccess), to: settings)
            }
            add("Spontaneous remarks", #selector(toggleQuiet), to: settings, checked: !quiet)
            add("App and activity jokes", #selector(toggleAppJokes), to: settings, checked: !ignoreApps)
            settings.addItem(.separator())
            add(
                "Let Dakota finish this build", busy || life.lucky == true ? nil : #selector(choose(_:)),
                to: settings, value: true, checked: life.lucky == true)
            menu.addItem(.separator())
            add(paused ? "Resume" : "Pause", #selector(togglePause), icon: paused ? "play" : "pause", to: menu)
        }
        add(
            panel.isVisible ? "Hide Dakota" : "Show Dakota", #selector(toggleVisible),
            icon: panel.isVisible ? "eye.slash" : "eye", to: menu)
        add("Quit Dakota", #selector(quit), icon: "power", to: menu)
    }
}
