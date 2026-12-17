import AppKit

func checkScene(_ hours: [Sky]) {
    let morning = Sky.cycle(25, season: .summer), late = Sky.cycle(125, season: .summer)
    let sprites = Sprites()
    sprites.prepare(hours[0], 0, width: 1378)
    sprites.images[.stones] = mist(1, 1, 1)
    sprites.prepare(hours[0], 0, width: 1378)
    precondition(sprites.images[.stones] != nil)
    sprites.prepare(hours[0], 0.25, width: 1378)
    precondition(sprites.images[.stones] == nil)
    sprites.images[.stones] = mist(1, 1, 1)
    sprites.prepare(Sky.cycle(75, season: .spring), 0.25, width: 1378)
    precondition(sprites.images[.stones] == nil)
    let feet = CGPoint(x: 500, y: 137), hat = CGPoint(x: 500, y: 95)
    for sky in [morning, hours[1], late] {
        precondition(abs(feet.applying(sky.projection).x - feet.x) < 0.001)
        precondition(abs(feet.applying(sky.projection).y - feet.y) < 0.001)
    }
    precondition(hat.applying(morning.projection).x > feet.x + 30 && hat.applying(late.projection).x < feet.x - 30)
    precondition(abs(hat.applying(hours[1].projection).x - feet.x) < 0.001)
    var overcast = Life(width: 1378)
    precondition(morning.sunlight(overcast) > 0.9 && hours[3].sunlight(overcast) == 0)
    overcast.trigger(.storm)
    overcast.eventTime = 7
    precondition(morning.sunlight(overcast) == 0)
    let scenePixels = Int(sceneSize.height * 2)
    for width in [320, 1378] {
        let sky = CGContext(
            data: nil, width: width * 2, height: scenePixels, bitsPerComponent: 8, bytesPerRow: width * 2,
            space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)!
        sky.translateBy(x: 0, y: skyRoom * 2)
        let art = Art(c: sky)
        let skyFrame = CGRect(x: 0, y: -skyRoom * 2, width: CGFloat(sky.width), height: CGFloat(sky.height))
        func coverage(_ t: Double) -> Int {
            var skyLife = Life(width: width)
            skyLife.eventTime = t
            sky.clear(skyFrame)
            art.cloudsOverValley(skyLife, distant: true)
            art.cloudsOverValley(skyLife, distant: false)
            art.thunderheads(skyLife)
            let pixels = UnsafeBufferPointer(
                start: sky.data!.assumingMemoryBound(to: UInt8.self), count: sky.bytesPerRow * sky.height)
            precondition(pixels.prefix(sky.bytesPerRow).allSatisfy { $0 == 0 })
            precondition(pixels.suffix(sky.bytesPerRow).allSatisfy { $0 == 0 })
            return pixels.reduce(0) { $0 + Int($1) }
        }
        let clear = coverage(0)
        precondition(clear > 0 && coverage(7) > clear && coverage(15) == clear)
        for light in [hours[0], hours[1], hours[3]] {
            sky.clear(skyFrame)
            art.heavens(Life(width: width), light)
            let pixels = UnsafeBufferPointer(
                start: sky.data!.assumingMemoryBound(to: UInt8.self), count: sky.bytesPerRow * sky.height)
            precondition(pixels.contains { $0 > 100 })
            precondition(
                pixels.filter { $0 == 0 }.count > pixels.count * 7 / 10,
                "Leave the wallpaper visible around the sun and moon")
        }
    }
    let fade = CGContext(
        data: nil, width: 640, height: 214, bitsPerComponent: 8, bytesPerRow: 640,
        space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)!
    fade.fill(CGRect(x: 0, y: 0, width: 640, height: 214))
    Art(c: fade).softenEdges(640)
    let stripe = fade.data!.assumingMemoryBound(to: UInt8.self)
    for i in 0..<56 {
        precondition(stripe[i] <= stripe[i + 1] && stripe[639 - i] <= stripe[638 - i])
    }
    precondition(stripe[0] < 4 && stripe[639] < 4 && stripe[320] == 255)
    precondition(stripe[28] == 255 && stripe[639 - 28] == 255)
    let soil = stripe + (fade.height - 142) * fade.bytesPerRow
    precondition(soil[5] < stripe[5] && soil[634] < stripe[634] && soil[14] == stripe[14])
    fade.clear(CGRect(x: 0, y: 0, width: 640, height: 214))
    fade.fill(CGRect(x: 0, y: 0, width: 640, height: 214))
    Art(c: fade, casting: true).burnAway(0.25...0.75, width: 640)
    let canopy = stripe + 100 * fade.bytesPerRow
    precondition(canopy[120] == 255 && canopy[320] == 0 && canopy[500] == 255)
    for i in 160..<202 {
        precondition(canopy[i] >= canopy[i + 1] && canopy[639 - i] >= canopy[638 - i])
    }
    precondition(canopy[180] > 0 && canopy[180] < 255)
    let strip = NSRect(x: -1512, y: 6, width: 1512, height: 72)
    for width in [962, 1074, 1018, 962, 321, 1512, 300] {
        let glass = NSRect(x: strip.midX - CGFloat(width / 2), y: 6, width: CGFloat(width), height: 72)
        let measured = dockSpan(in: strip) { $0 >= glass.minX && $0 < glass.maxX }
        precondition(measured == (width < 320 ? nil : glass))
    }
    let dock = alignDock(NSRect(x: 9, y: 10, width: 1412, height: 71), visibleBottom: 77)
    precondition(dock.maxY == 77)
    let frame = meadowFrame(dock)
    precondition(frame == NSRect(x: 26, y: 76, width: 1378, height: 71 + skyRoom))
    let scene = Scene(frame: NSRect(origin: .zero, size: frame.size))
    scene.setBoundsOrigin(NSPoint(x: 0, y: -skyRoom))
    scene.life.resize(Int(frame.width))
    scene.life.lucky = false
    scene.sky = Sky.cycle(75, season: .summer)
    scene.life.resetAt = 11
    scene.life.hazards = [.storm]
    for (i, t) in [0.0, 2.3, 5.63, 7.2, 12.8].enumerated() {
        if i > 0 {
            for _ in 0..<54000 {
                scene.life.advance(1.0 / 60)
                if scene.life.eventTime >= t { break }
            }
            precondition(scene.life.resetting)
        }
        scene.quote = [nil, nil, nil, nil, reactions[0]][i]
        png(2860, scenePixels + 71, ".build/scene\(i).png") { c in
            c.scaleBy(x: 2, y: 2)
            c.translateBy(x: frame.minX, y: skyRoom)
            c.setAlpha(sceneOpacity)
            c.beginTransparencyLayer(auxiliaryInfo: nil)
            scene.draw(scene.bounds)
            c.endTransparencyLayer()
            let below = UnsafeRawBufferPointer(
                start: c.data!.advanced(by: c.bytesPerRow * scenePixels), count: c.bytesPerRow * 71)
            precondition(below.allSatisfy { $0 == 0 })
            precondition(scene.onDakota(NSPoint(x: scene.life.position, y: 58 - 39 * scene.life.perch)))
            precondition(!scene.interactive(NSPoint(x: 2, y: 2)))
            for x in 0..<scene.life.width {
                precondition(scene.interactive(NSPoint(x: x, y: 69)))
                precondition(!scene.interactive(NSPoint(x: x, y: 72)))
            }
        }
    }
    func snapshot(_ name: String, checkShadowCache: Bool = false) {
        precondition(Int(scene.bounds.width) == scene.life.width)
        png(scene.life.width * 2, scenePixels, ".build/\(name).png") { c in
            c.scaleBy(x: 2, y: 2)
            c.translateBy(x: 0, y: skyRoom)
            scene.draw(scene.bounds)
            if checkShadowCache {
                let first = Data(bytes: c.data!, count: c.bytesPerRow * c.height)
                scene.draw(scene.bounds)
                precondition(first == Data(bytes: c.data!, count: first.count), "Reusing shadows changed a still frame")
            }
        }
    }
    let prefs: [String: Any] = [
        "tilesize": 52, "persistent-apps": (0..<15).map { ["tile-data": ["bundle-identifier": "pin\($0)"]] },
        "recent-apps": (0..<3).map { ["tile-data": ["bundle-identifier": "recent\($0)"]] },
    ]
    let running: Set<String> = ["com.apple.finder", "pin4", "recent1"]
    let small = estimatedDockWidth(prefs, running: running, height: 72, limit: 1512)
    let wide = estimatedDockWidth(prefs, running: running.union(["new"]), height: 72, limit: 1512)
    precondition(small == 1186 && wide - small == 56)
    for width in [small, wide, small, 321, 320] {
        let glass = NSRect(x: 756 - width / 2, y: 6, width: width, height: 72)
        let meadow = meadowFrame(glass)
        precondition(
            meadow.midX == 756 && meadow.width == (width < 322 ? width : width - 34) && meadow.minY == glass.maxY - 1)
    }
    if let beforeLiving = ProcessInfo.processInfo.environment["DAKOTA_CHECK_SAVE"] {
        let data = try! Data(contentsOf: URL(fileURLWithPath: beforeLiving))
        var restored = try! JSONDecoder().decode(Life.self, from: data)
        let count = restored.built
        restored.resize(Int(small))
        restored.advance(0.02, sky: restored.calendarSky)
        precondition(restored.built == count || restored.built == count + 1 || restored.resetting)
        print("Loaded pre-update save and resized at", count, "deliveries.")
    }
    var world = Life(width: Int(wide))
    precondition(world.mood == .ambitious)
    world.book?.days = 3
    precondition(world.recall(.typing) == nil && world.recall(.typing) == nil)
    world = try! JSONDecoder().decode(Life.self, from: JSONEncoder().encode(world))
    world.book?.days = 4
    precondition(world.recall(.typing) != nil && world.recall(.typing) == nil)
    world.book?.storms = 3
    precondition(world.mood == .cynical)
    world.time = 6 * 3600
    precondition(world.mood == .wise)
    world.stage = 11
    world.deliveries = 62
    world.improvements = 5
    world.relatives = 3
    world.planted = [-200, -200, -200, -200]
    world.dogX = Double(world.width - 10)
    world.forestStart = -300
    world.time = 75
    world.resize(Int(small))
    precondition(world.built == 62 && world.dogX == small - 10)
    var resizeTest = world
    resizeTest.takeBreak(.cook)
    resizeTest.resize(910)
    precondition(resizeTest.waypoint == 910 / 2 - 55 && resizeTest.built == world.built)
    let summer = Sky.cycle(75, season: .summer)
    for season in Season.allCases {
        var once = world
        once.nextBreak = 0
        once.advance(0.02, sky: Sky.cycle(75, season: season))
        precondition(once.errand?.season == season)
    }
    for _ in 0..<120 { world.advance(1 / 60, sky: hours[1]) }
    precondition((1...24).contains(world.tracks?.count ?? 0))
    world.time = 75.3
    precondition(world.showering && !world.resetting && world.front(0.4) > 0)
    scene.setFrameSize(NSSize(width: small, height: frame.height))
    scene.setBoundsOrigin(NSPoint(x: 0, y: -skyRoom))
    scene.quote = nil
    scene.life = world
    scene.sky = summer
    snapshot("lightning", checkShadowCache: true)
    scene.life.time = 110
    precondition(scene.life.wet > 0 && !scene.life.showering)
    snapshot("rainbow")
    scene.life.time = 41
    snapshot("laundry")
    scene.life.time = 101
    snapshot("chase")
    scene.life.takeBreak(.cook)
    scene.life.position = Double(scene.life.destination)
    for _ in 0..<470 { scene.life.advance(1 / 60, sky: summer) }
    precondition(scene.life.stolenDinner && scene.life.dogTarget < scene.life.position)
    snapshot("supper", checkShadowCache: true)
    scene.life = world
    scene.life.trigger(.storm)
    scene.life.advance(15, held: true)
    precondition(scene.life.damagedAt != nil && scene.life.fallen != nil && scene.life.wet == 1)
    scene.life = try! JSONDecoder().decode(Life.self, from: JSONEncoder().encode(scene.life))
    snapshot("damage")
    scene.life.time += 46
    scene.life.advance(0.1)
    precondition(scene.life.errand == .mend)
    scene.life.position = Double(scene.life.destination)
    scene.life.advance(7)
    snapshot("repairs")
    scene.life.advance(5)
    precondition(scene.life.damagedAt == nil)
    scene.life = world
    scene.life.time = 150
    scene.life.invite(.eclipse)
    scene.life.advance(7, held: true)
    precondition(scene.life.eclipse == 1 && summer.sunlight(scene.life) == 0)
    snapshot("totality")
    scene.life.advance(9, held: true)
    precondition(scene.life.eclipse == 0 && summer.sunlight(scene.life) > 0)
    scene.setFrameSize(frame.size)
    scene.setBoundsOrigin(NSPoint(x: 0, y: -skyRoom))
    scene.life = Life(width: Int(frame.width))
    scene.life.time = 450
    scene.life.planted = [0, 0, 0, 0]
    scene.life.stage = 10
    scene.life.improvements = 5
    scene.life.position = Double(frame.width) * 0.451
    scene.life.dogX = Double(frame.width) * 0.55
    scene.quote = nil
    for (i, light) in [
        morning, Sky.cycle(75, season: .summer), late, Sky.cycle(25, season: .winter), Sky.cycle(125, season: .winter),
    ].enumerated() {
        scene.sky = light
        snapshot("shadows" + String(i), checkShadowCache: true)
    }
    scene.sky = hours[1]
    for hazard in [Hazard.wolf, .fire] {
        scene.life = Life(width: Int(frame.width))
        scene.life.time = 600
        scene.life.forestStart = 0
        scene.life.lucky = false
        scene.life.hazards = [hazard]
        scene.life.resetAt = 10
        scene.life.stage = 9
        scene.life.cargo = true
        scene.life.waiting = scene.life.taskDuration - 0.01
        scene.quote = nil
        scene.life.advance(1.0 / 60)
        precondition(scene.life.event == hazard)
        if hazard == .fire { scene.life.fire = Wildfire(origin: 0.85, gust: 3.9) }
        let survivor = scene.life.survivingStage!
        precondition(hazard.survivors(10).contains(survivor))
        for i in 1...900 {
            scene.life.advance(1.0 / 60)
            if i == 300 || i == 375 || i == 780 { snapshot("\(hazard.rawValue)\(i)", checkShadowCache: true) }
            if i == 375 {
                let save = try! JSONEncoder().encode(scene.life)
                scene.life = try! JSONDecoder().decode(Life.self, from: save)
                precondition(scene.life.event == hazard && scene.life.caught == (hazard == .wolf))
                precondition(hazard == .wolf ? scene.life.stage == survivor : scene.life.scar?.contains(0.85) == true)
            }
        }
        precondition(!scene.life.resetting && scene.life.stage == survivor && scene.life.losses == 1)
        precondition(scene.life.greenery == (hazard == .fire ? 0 : 1))
        if hazard == .fire {
            precondition(scene.life.growth(0) == 0)
            for _ in 0..<3600 { scene.life.advance(1.0 / 60) }
            precondition(
                scene.life.growth(0) > 0 && scene.life.stage >= survivor && (0.74...0.76).contains(scene.life.greenery))
            for _ in 0..<9000 where scene.life.stage == survivor { scene.life.advance(1.0 / 60) }
            precondition(scene.life.stage > survivor)
            scene.quote = remarks.max { $0.count < $1.count }
            snapshot("regrowth")
        }
    }
    scene.life = Life(width: 1378)
    scene.life.stage = 7
    scene.life.time = 600
    scene.life.forestStart = 0
    scene.life.planted = [0, 0, 0, 0]
    scene.quote = nil
    scene.life.trigger(.fire)
    scene.life.fire = Wildfire(origin: 0.4, gust: 5)
    var saved = false
    for _ in 0..<500 where scene.life.resetting {
        scene.life.advance(1.0 / 60)
        if let fire = scene.life.fire, fire.saved && !saved && scene.life.eventTime >= fire.impact - 0.2 {
            saved = true
            snapshot("bucket")
            scene.life = try! JSONDecoder().decode(Life.self, from: JSONEncoder().encode(scene.life))
        }
    }
    precondition(saved && !scene.life.resetting && scene.life.stage == 7 && scene.life.losses == 0)
    precondition(scene.life.greenery == 1 && scene.life.planted == [0, 0, 0, 0])
    png(11 * 120, 142, ".build/construction.png") { c in
        scene.life = Life(width: 320)
        scene.life.resetAt = 11
        for stage in 0..<11 {
            while scene.life.stage < stage || !scene.life.working || scene.life.taskFraction < 0.5 {
                scene.life.advance(1.0 / 60)
                precondition(scene.life.time < 750)
            }
            c.saveGState()
            c.translateBy(x: CGFloat(stage * 120 + 19 - scene.life.cabin * 2), y: 0)
            let art = Art(c: c)
            art.homestead(scene.life)
            art.man(scene.life)
            c.restoreGState()
        }
    }
    scene.life = Life(width: Int(frame.width))
    scene.life.relatives = 1
    scene.life.time = Double.pi / 0.22
    scene.life.position = Double(scene.life.cabin - 61)
    scene.life.go(to: scene.life.cabin)
    scene.quote = nil
    scene.sky = Sky.cycle(75, season: .summer)
    png(840, 420, ".build/couple.png") { c in
        c.scaleBy(x: 14, y: 14)
        c.translateBy(x: 80 - Double(scene.life.cabin), y: -41)
        scene.draw(scene.bounds)
    }
    scene.life = Life(width: Int(frame.width))
    let panel = meadowPanel()
    precondition(panel.level.rawValue == Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
    precondition(panel.level.rawValue < NSWindow.Level.normal.rawValue && !panel.canBecomeKey && !panel.canBecomeMain)
    panel.setContentSize(scene.bounds.size)
    panel.contentView = scene
    scene.setBoundsOrigin(NSPoint(x: 0, y: -skyRoom))
    precondition(scene.convert(NSPoint(x: 1, y: 71), to: nil).y == 0)
    scene.quote = nil
    func mouse(_ type: NSEvent.EventType, _ x: Int, _ y: Int) {
        let point = scene.convert(NSPoint(x: x, y: y), to: nil)
        let event = NSEvent.mouseEvent(
            with: type, location: point, modifierFlags: [], timestamp: 0,
            windowNumber: panel.windowNumber, context: nil, eventNumber: 1, clickCount: 1, pressure: 1)!
        switch type {
        case .leftMouseDown: scene.mouseDown(with: event)
        case .leftMouseDragged: scene.mouseDragged(with: event)
        case .leftMouseUp: scene.mouseUp(with: event)
        default: preconditionFailure()
        }
    }
    for x in [3, scene.life.width - 3] {
        mouse(.leftMouseDown, x, 69)
        mouse(.leftMouseUp, x, 69)
        precondition(scene.life.waypoint == (x < 10 ? 10 : scene.life.width - 10))
        for _ in 0..<240 where scene.life.walking { scene.life.advance(0.1) }
        precondition(scene.life.x == scene.life.waypoint)
    }
    scene.life = Life(width: Int(frame.width))
    let home = scene.life.x
    mouse(.leftMouseDown, home, 58)
    mouse(.leftMouseDragged, home + 1, 56)
    mouse(.leftMouseUp, home + 1, 56)
    precondition(scene.life.waypoint == nil && scene.life.x == home)
    scene.life.cargo = true
    scene.life.waiting = 4
    mouse(.leftMouseDown, home + 3, 58)
    mouse(.leftMouseDragged, home + 3, 24)
    precondition(scene.lift == 34 && scene.life.x == home)
    mouse(.leftMouseDragged, 503, 23)
    precondition(scene.life.x == 500 && scene.lift == 35)
    snapshot("drag")
    mouse(.leftMouseUp, 453, 24)
    precondition(scene.life.x == 450 && !scene.life.walking && scene.grab == nil)
    if !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
        precondition(scene.toss.flying && scene.lift == 34)
        scene.animate(0.1)
        let first = scene.lift
        scene.animate(0.1)
        precondition(first < 34 && scene.lift > 0 && first - scene.lift > 34 - first)
        for _ in 0..<60 { scene.animate(1.0 / 60) }
        precondition(!scene.toss.flying && scene.lift == 0 && scene.life.x == 450)
    }
    scene.life.advance(3)
    precondition(scene.life.walking && scene.life.destination == home && scene.life.cargo && scene.life.waiting == 4)
    for x in [-60, scene.life.width + 60] {
        mouse(.leftMouseDown, scene.life.x, 58)
        mouse(.leftMouseDragged, x, -100)
        precondition(scene.lift == 44)
        mouse(.leftMouseUp, x, 100)
        precondition(scene.life.x == (x < 0 ? 10 : scene.life.width - 10))
        scene.animate(1)
        precondition(!scene.toss.flying && scene.lift == 0)
    }
    mouse(.leftMouseDown, 50, 69)
    mouse(.leftMouseDragged, home, 58)
    mouse(.leftMouseUp, home, 58)
    precondition(scene.life.x == scene.life.width - 10 && scene.life.waypoint == home)
    for hazard in Hazard.allCases {
        scene.life = Life(width: Int(frame.width))
        scene.life.trigger(hazard)
        mouse(.leftMouseDown, home, 58)
        mouse(.leftMouseDragged, 320, 20)
        mouse(.leftMouseUp, 320, 20)
        precondition(scene.life.event == hazard && scene.life.x == (hazard == .wolf ? home : 320))
        scene.animate(1)
    }
    // A new save can resume an old journey, even during an interrupted build.
    scene.life = Life(width: Int(frame.width))
    scene.life.time = 450
    scene.life.forestStart = 0
    scene.life.planted = [0, 0, 0, 0]
    scene.life.stage = 7
    scene.life.resetAt = 11
    scene.life = try! JSONDecoder().decode(Life.self, from: JSONEncoder().encode(scene.life))
    scene.life.advance(0.1)
    precondition(scene.life.dogX != nil && scene.life.errand == .build)
    for _ in 0..<1500 where scene.life.project != nil { scene.life.advance(0.1) }
    precondition(scene.life.improvements == 5)
    let dog = Int(scene.life.dogX!)
    mouse(.leftMouseDown, dog, 61)
    mouse(.leftMouseUp, dog, 61)
    precondition(scene.life.visitingDog)
    let fruit = Int(scene.life.layout.tree(1).rounded())
    mouse(.leftMouseDown, fruit, 43)
    mouse(.leftMouseUp, fruit, 43)
    precondition(scene.shaken == 1)
    scene.life.place(at: 200)
    scene.toss = Toss(sample: CGPoint(x: 175, y: 44), timestamp: 1)
    scene.toss.track(CGPoint(x: 200, y: 38), at: 1.02)
    scene.toss.release(from: 0)
    precondition(scene.toss.flying)
    scene.animate(0.1)
    precondition(scene.life.position > 200 && scene.lift > 0)
    for _ in 0..<120 { scene.animate(1.0 / 60) }
    precondition(!scene.toss.flying && scene.lift == 0 && scene.life.position < 1000)
    let head = CGPoint(x: scene.life.position, y: 54)
    precondition(scene.acceptsFile(at: head, types: [.fileURL], operations: .copy))
    precondition(!scene.acceptsFile(at: .zero, types: [.fileURL], operations: .copy))
    precondition(!scene.acceptsFile(at: head, types: [.string], operations: .copy))
    precondition(!scene.acceptsFile(at: head, types: [.fileURL], operations: .move))
    scene.inspectFile()
    precondition(scene.inspection > 0)
    scene.inspection = 0
    for act in Pastime.allCases where act != .build {
        scene.sky = Sky.cycle(75, season: act.season ?? .summer)
        scene.life.takeBreak(act)
        for _ in 0..<300 where scene.life.walking { scene.life.advance(0.1) }
        precondition(scene.life.activity == act)
        scene.life.advance(6)
        snapshot("act" + act.title)
        scene.life.advance(6)
        precondition(scene.life.errand == nil)
    }
    scene.life.stage = 10
    scene.life.position = Double(home)
    scene.life.cargo = true
    scene.life.waiting = scene.life.taskDuration - 0.01
    scene.life.lucky = true
    let lens = scene.lens
    let original = scene.life
    let lensSize = Lens.size
    let top = -skyRoom - (lensSize.height - sceneSize.height)
    panel.setContentSize(NSSize(width: frame.width, height: lensSize.height))
    scene.setBoundsOrigin(CGPoint(x: 0, y: top))
    precondition(scene.convert(CGPoint(x: 1, y: 71), to: nil).y == 0)
    precondition(!scene.interactive(CGPoint(x: scene.life.position, y: top + 1)))
    for scale in HoverZoom.scales where scale > 0 {
        for width in [320, 962, 1378] {
            panel.setContentSize(NSSize(width: CGFloat(width), height: lensSize.height))
            scene.life.resize(width)
            for x in [1, width / 3, width - 1] {
                for y in [1 - skyRoom, 19, 69] {
                    let p = CGPoint(x: Double(x), y: y)
                    lens.focus(p, scale: scale)
                    precondition(lens.viewport.contains(p) && scene.worldBounds.contains(lens.viewport))
                    precondition(scene.bounds.contains(lens.frame) && lens.frame.size == lensSize)
                    precondition(lens.frame.contains(p) && lens.frame.maxY == scene.worldBounds.maxY)
                    if x == width / 3 {
                        precondition(abs(lens.viewport.midX - p.x) < 0.001)
                        if p.x >= lensSize.width / 2 { precondition(lens.frame.midX == p.x) }
                    }
                    if y == 19 { precondition(lens.viewport.midY == p.y) }
                }
            }
        }
        scene.life = original
        let point = CGPoint(x: scene.life.position, y: 55)
        lens.focus(point, scale: scale)
        let crop = lens.viewport
        let center = lens.frame.midX
        precondition(abs(crop.width * CGFloat(scale) - lensSize.width) < 0.001)
        precondition(abs(crop.height * CGFloat(scale) - lensSize.height) < 0.001)
        png(960, Int(lensSize.height * 2), ".build/zoom\(scale).png") { c in
            c.scaleBy(x: 2, y: 2)
            c.translateBy(x: 240 - center, y: -top)
            lens.hide()
            scene.draw(scene.bounds)
            let before = Data(bytes: c.data!, count: c.bytesPerRow * c.height)
            lens.focus(point, scale: scale)
            scene.draw(scene.bounds)
            let magnified = Data(bytes: c.data!, count: before.count)
            precondition(before != magnified)
            for y in 0..<c.height {
                for x in 0..<c.width where abs(CGFloat(x) - 480) > lensSize.width {
                    let i = y * c.bytesPerRow + x * 4
                    precondition(before[i..<(i + 4)] == magnified[i..<(i + 4)])
                }
            }

            lens.focus(CGPoint(x: point.x, y: 1 - skyRoom), scale: scale)
            scene.draw(scene.bounds)
            let corner = c.bytesPerRow * 12 + Int(480 - lensSize.width + 12) * 4
            precondition(
                c.data!.load(fromByteOffset: corner + 3, as: UInt8.self) < 255,
                "The magnifier must preserve open sky")
            lens.focus(point, scale: scale)
            scene.life.advance(0.2, held: true)
            scene.life.waiting -= 0.3
            scene.draw(scene.bounds)
            let animated = Data(bytes: c.data!, count: before.count)
            let centerRow = c.bytesPerRow * Int(lensSize.height)
            let sample = (centerRow + 430 * 4)..<(centerRow + 530 * 4)
            precondition(
                lens.viewport == crop && magnified[sample] != animated[sample],
                "A stationary magnifier must show the current frame")
            scene.life = original
            scene.draw(scene.bounds)
        }
        lens.hide()
    }
    panel.setContentSize(frame.size)
    scene.setBoundsOrigin(CGPoint(x: 0, y: -skyRoom))
    print("Checked rectangular zoom at all scales and animation with a stationary pointer.")
    for season in Season.allCases {
        scene.sky = Sky.cycle(75, season: season)
        snapshot("season" + String(season.rawValue), checkShadowCache: true)
        scene.sky = Sky.cycle(225, season: season)
        snapshot("night" + String(season.rawValue), checkShadowCache: true)
    }
    for guest in Visit.allCases {
        scene.sky = guest == .eclipse ? summer : Sky.cycle(225, season: .autumn)
        scene.life.invite(guest)
        scene.life.advance(guest == .meteor ? 2.4 : guest == .angler ? 7.6 : 6.5, held: true)
        precondition(scene.life.visitor == guest)
        snapshot("guest" + guest.rawValue, checkShadowCache: true)
        scene.life.advance(guest.duration, held: true)
        precondition(scene.life.visitor == nil)
    }
    scene.life.advance(0.02)
    precondition(!scene.life.complete && scene.life.stage == 11 && scene.life.site == .mill)
    var run = Life(width: 1378)
    run.lucky = true
    run.resetAt = 11
    var trips = 0
    while !run.complete && run.time < 9 * 3600 {
        let count = run.built, working = run.working
        run.advance(1.0 / 60, sky: Sky.cycle(run.time, season: .summer))
        if count == run.built { continue }
        trips += 1
        precondition(working && run.built == trips && run.familyCount == Site.births.filter { trips >= $0 }.count)
        if trips == Site.total / 2 {
            run = try! JSONDecoder().decode(Life.self, from: JSONEncoder().encode(run))
            for hazard in Hazard.allCases {
                var damaged = run
                damaged.trigger(hazard)
                damaged.advance(15, held: true)
                precondition(damaged.stage == 11 && (1..<trips).contains(damaged.built))
                precondition(damaged.familyCount == run.familyCount && damaged.losses == 1)
            }
        }
        if trips == Site.total - 1 {
            var unlucky = run
            unlucky.lucky = false
            unlucky.hazards = [.storm]
            unlucky.installPiece()
            precondition(unlucky.resetting && !unlucky.complete && unlucky.built == trips)
        }
    }
    precondition(
        (7.65...8.35).contains(run.time / 3600) && trips == Site.total && run.progress == 100 && run.familyCount == 3)
    print("Successful build in \(run.time/3600) hours, \(trips) deliveries after the cabin.")
    scene.life = try! JSONDecoder().decode(Life.self, from: JSONEncoder().encode(run))
    for (i, sky) in hours.enumerated() {
        scene.sky = sky
        snapshot("compound" + String(i))
    }
    scene.life.advance(32.5)
    precondition(scene.life.departed)
    snapshot("memorial")
    let journal = Journal()
    journal.update(scene.life)
    let content = journal.window.contentView!
    let scroll = content.subviews.compactMap { $0 as? NSScrollView }.first!
    precondition(scroll.documentView!.frame.height > scroll.bounds.height && scroll.contentView.bounds.minY == 0)
    let rep = content.bitmapImageRepForCachingDisplay(in: content.bounds)!
    content.cacheDisplay(in: content.bounds, to: rep)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: ".build/Journal.png"))
    let legacy = scene.life
    for inherit in [true, false] {
        scene.life = legacy
        if !inherit { scene.life.relatives = 0 }
        scene.life.nextGeneration()
        scene.life = try! JSONDecoder().decode(Life.self, from: JSONEncoder().encode(scene.life))
        precondition(scene.life.generation == 2 && scene.life.familyCount == 0 && !scene.life.complete)
        precondition(scene.life.stage == (inherit ? 11 : 0) && scene.life.built == (inherit ? Site.pieces : 0))
        precondition(scene.life.book!.entries.contains { $0.title == "In memory" })
        snapshot(inherit ? "inherited" : "newValley")
    }
    scene.life = legacy
    scene.life.advance(16)
    precondition(
        scene.life.time == 0 && scene.life.generation == 2 && scene.life.book?.heir == true && !scene.life.complete)
    scene.life = restoredLegacySave()
    scene.life.forestStart = 0
    scene.life.planted = [0, 0, 0, 0]
    scene.life.trigger(.storm)
    scene.life.roofSeat = true
    scene.life.advance(9)
    precondition(scene.life.perch == 1 && scene.life.fallen != nil)
    scene.sky = Sky.cycle(63, season: .summer)
    scene.quote = "I’m letting the rain finish its argument."
    snapshot("perch")
    lens.focus(CGPoint(x: scene.life.position, y: 18), scale: 4)
    precondition(lens.viewport.contains(CGPoint(x: scene.life.position, y: 9)))
    precondition(lens.viewport.contains(CGPoint(x: scene.life.position, y: 30)))
    lens.hide()
    precondition(scene.interactive(CGPoint(x: scene.life.x, y: -2)))
    scene.quote = nil
    snapshot("roof")
    scene.life.advance(6)
    precondition(scene.life.perch == 0 && scene.life.fallen != nil)
    scene.life.deliveries = 66
    scene.life.improvements = 5
    scene.life.position = Double(scene.life.resource)
    scene.life.advance(2)
    snapshot("salvage")
    scene.life.advance(2)
    precondition(scene.life.cargo && scene.life.fallen == nil && scene.life.book?.entries.last?.title == "Salvage")
    scene.life.cargo = false
    scene.life.time = 90
    scene.life.planted = [0, 0, 0, 0]
    snapshot("hunt")
    scene.life.book?.lastLoss = 89
    scene.life.losses = 2
    precondition(scene.life.mood == .weary)
    scene.life.book?.lastLoss = nil
    scene.life.relatives = 2
    scene.life.time = 183
    precondition(scene.life.mood == .tender)
    scene.life.time = 90
    scene.life.nextVisitor = 90
    scene.life.advance(0.1)
    precondition(scene.life.visitor == .stag)
    scene.life.advance(16, held: true)
    scene.life.nextVisitor = 100
    scene.life.advance(0.1)
    precondition(scene.life.visitor != .stag)
    scene.life.visitor = nil
    scene.life.time = 1710
    scene.life.book?.firstSeason = 0
    scene.life.book?.seasonStart = 0
    scene.sky = scene.life.calendarSky
    snapshot("thaw", checkShadowCache: true)
    let originalMeadow = scene.life
    for width in [962, 320] {
        scene.setFrameSize(NSSize(width: CGFloat(width), height: frame.height))
        scene.setBoundsOrigin(NSPoint(x: 0, y: -skyRoom))
        scene.life = legacy
        scene.life.resize(width)
        scene.life.book?.generation = 3
        scene.sky = summer
        snapshot("village" + String(width), checkShadowCache: true)
        var meadow = originalMeadow
        meadow.resize(width)
        for guest in Visit.allCases {
            scene.life = meadow
            scene.life.time = 88  // The UFO can arrive during a chase.
            scene.sky = guest == .aurora || guest == .stranger ? hours[3] : summer
            scene.life.invite(guest)
            for age in [2.4, 6.5, 8.5, guest.duration - 2.5] {
                scene.life.advance(age - scene.life.visitorAge, held: true)
                precondition(scene.life.visitor == guest)
                if guest == .ufo { precondition(abs(scene.life.deerX - Double(width) * 0.44) < 14) }
                snapshot("event\(width)-\(guest.rawValue)-\(age)", checkShadowCache: true)
            }
        }
        scene.sky = summer
        for hazard in Hazard.allCases {
            scene.life = meadow
            scene.life.position = Double(width) / 2 - 18
            scene.life.trigger(hazard)
            if hazard == .fire { scene.life.fire = Wildfire(origin: 0.72, gust: 4) }
            for age in [2.4, 5.53, 7.5, 10.5] {
                scene.life.advance(age - scene.life.eventTime, held: true)
                precondition(scene.life.event == hazard)
                snapshot("event\(width)-\(hazard.rawValue)-\(age)", checkShadowCache: true)
            }
        }
    }
    print(
        "Checked four animation phases at two Dock widths for", Visit.allCases.count + Hazard.allCases.count, "events.")
    print("Checked journal, memory, both inheritance paths, roof, storm salvage, stag, hunt and seasons.")
}
