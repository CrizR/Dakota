import AppKit

func checkPlacement() {
    var life = Life(width: 962)
    life.book?.generation = 3
    life.improvements = Project.allCases.count
    life.stage = 11
    life.snowmanAt = 0
    for width in [320, 375, 512, 769, 906, 962, 1018, 1186, 1378, 1512, 1920, 2560, 962] {
        life.resize(width)
        let map = life.layout
        var occupied = [ClosedRange<Double>]()
        func plot(_ x: Double, _ radius: Double) {
            let range = (x - radius)...(x + radius)
            precondition(range.lowerBound >= 0 && range.upperBound <= Double(width))
            precondition(!occupied.contains(where: { $0.overlaps(range) }), "Overlap at \(x) on \(width)-point Dock")
            occupied.append(range)
        }
        plot(Double(width / 2), 49)
        plot(map.grove, 30 * map.scale(at: map.grove))
        plot(map.quarry, 10 * map.scale(at: map.quarry))
        plot(map.seat, 10 * map.scale(at: map.seat))
        plot(map.snowman, 7 * map.scale(at: map.snowman))
        for project in Project.allCases {
            let x = map.center(project)
            if project == .porch { continue }
            plot(x, (project == .outhouse ? 10 : 18) * map.scale(at: x))
        }
        for site in Site.allCases {
            let x = map.center(site)
            plot(x, (site == .mill ? 20 : 18) * map.scale(at: x))
            life.deliveries = site.rawValue * Site.pieces
            precondition(abs(Double(life.worksite + 8) - x) <= 16)
        }
        let pool = (Double(map.creek) - map.poolRadius)...(Double(map.creek) + map.poolRadius)
        precondition(pool.contains(map.center(.bridge)) && !pool.contains(map.grove))
        for i in 0..<4 {
            let x = map.tree(i)
            plot(x, i == 0 ? 13 : 15 * map.scale(at: x))
            precondition(!pool.contains(x))
        }
        for built in [0, 5 * Site.pieces, Site.total] {
            life.deliveries = built
            let plan = Planting(LandUse(life))
            for x in plan.trees + plan.pines + plan.burrows {
                precondition(!pool.contains(x / 2) && plan.open(x, margin: 7))
                if built == Site.total { precondition(!occupied.contains(where: { $0.contains(x / 2) })) }
            }
        }
    }
    print("Checked trees, burrows, water, buildings and worksites across Dock widths and construction stages.")
}

func checkConstruction() {
    for width in [320, 940, 1410] {
        for threshold in 8...11 {
            var life = Life(width: width)
            life.hazards = [.storm]
            life.lucky = false
            life.resetAt = threshold
            var survivor = 0
            var low = width, high = 0, angry = false, peak = 0
            precondition(life.stage == 0 && !life.cargo)
            precondition(life.growth(0) == 0)
            for _ in 0..<54000 {
                let last = life
                life.advance(1.0 / 60)
                precondition(abs(life.x - last.x) <= 2 && (10...width - 10).contains(life.x))
                low = min(low, life.x)
                high = max(high, life.x)
                peak = max(peak, life.stage)
                precondition(life.progress < 100 && stages.indices.contains(life.stage))
                if !last.cargo && life.cargo && !last.stone {
                    precondition(last.growth(last.timberSite) > 0 && life.growth(last.timberSite) == 0)
                }
                if life.stage > last.stage { precondition(last.working && last.cargo) }
                if life.stage < last.stage { precondition(life.angry) }
                if let value = life.survivingStage { survivor = value }
                if life.angry { angry = true }
                if life.losses > 0 { break }
            }
            precondition(low == 10 && high == width - 10 && angry && peak == threshold)
            precondition(
                life.losses == 1 && life.stage == survivor && life.resetAt > survivor && !life.cargo && !life.resetting)
            if width == 1410 { precondition((220...570).contains(life.time)) }
            let saved = try! JSONEncoder().encode(life)
            let dates = life.planted
            life = try! JSONDecoder().decode(Life.self, from: saved)
            precondition(dates?.count == 4 && life.planted == dates)
            for _ in 0..<9000 where life.stage == survivor { life.advance(1.0 / 60) }
            precondition(life.stage > survivor)
        }
        for text in remarks + reactions + Life.pickupLines + Pastime.allCases.flatMap({ $0.lines })
            + Visit.allCases.flatMap({ $0.lines })
            + Hazard.allCases.flatMap({ [$0.warning, $0.reaction(0), $0.reaction(1)] })
        {
            for x in [10, width / 2 - 18, width - 10] {
                let rect = Speech(text).frame(at: Double(x), span: CGFloat(width))
                precondition(
                    rect.width <= 144 && rect.maxY <= 41 && rect.minY >= 2 && rect.minX >= 2
                        && rect.maxX <= CGFloat(width - 2), text)
            }
        }
    }
    var builder = Life(width: 1378)
    builder.cargo = true
    for yard in [false, true] {
        if yard {
            builder.stage = 1
            builder.cargo = false
            builder.waiting = 0
            builder.takeBreak(.build)
            builder.position = Double(builder.destination)
        }
        var previous = 0.0
        for i in 0...720 {
            let f = Double(i) / 720
            if yard { builder.visit = f * Life.yardDuration } else { builder.waiting = f * builder.taskDuration }
            let built = builder.buildFraction
            precondition(built >= previous && built <= 1)
            previous = built
        }
        precondition(previous == 1)
    }
}

func checkHazards() {
    for hazard in Hazard.allCases {
        for start in 0...10 {
            for remaining in hazard.survivors(start) {
                var life = Life(width: 1378)
                life.resetAt = 11
                life.stage = start
                life.position = 32
                life.go(to: 500)
                life.waiting = 3
                life.cargo = true
                life.hazards = [.storm]
                life.trigger(hazard)
                life.trigger(.fire)
                precondition(
                    life.event == hazard && (hazard == .fire || !life.walking) && !life.cargo && life.waiting == 0)
                precondition(hazard.survivors(start).contains(life.survivingStage!))
                life.survivingStage = remaining
                for _ in 0..<60 {
                    let old = life.stage
                    life.advance(0.25, held: true)
                    precondition(life.stage <= old && life.position == 32)
                }
                precondition(life.stage == remaining && life.resetAt > remaining && life.hazards == [.storm])
            }
        }
    }
    var weather = Life(width: 1378)
    for t in [0.0, 15.0] {
        weather.eventTime = t
        for x in [0.0, 0.5, 1.0] {
            precondition(weather.front(x) == 0 && weather.front(x, rain: true) == 0)
        }
    }
    weather.eventTime = 2.3
    precondition(weather.front(0) > weather.front(0, rain: true) && weather.front(1) == 0)
    weather.eventTime = 12.8
    precondition(weather.front(0) == 0 && weather.front(1) > 0)
}

func checkJournal() {
    var book = Chronicle()
    let date = Calendar.current.date(from: DateComponents(year: 2026, month: 7, day: 31, hour: 2))!
    let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: date)!
    precondition(book.visit(date) == nil && book.night(date) == nil)
    book.drops = 3
    precondition(book.visit(date) == nil && book.drops == 3)
    precondition(book.visit(tomorrow) != nil && book.drops == 0 && book.days == 2)
    precondition(book.night(tomorrow) != nil && book.night(tomorrow) == nil)
    var year = Life(width: 1378)
    year.book?.firstSeason = 0
    for i in 0..<4 {
        year.time = Double(i * 1800 + 1710)
        let sky = year.calendarSky
        precondition(sky.transition == 0.5 && sky.season.rawValue == i && sky.weight(sky.following) == 0.5)
    }
}

func restoredLegacySave() -> Life {
    var oldSave = Life(width: 1378)
    oldSave.book = nil
    oldSave.time = 3400
    oldSave.stage = 11
    oldSave.deliveries = 67
    oldSave = try! JSONDecoder().decode(Life.self, from: JSONEncoder().encode(oldSave))
    oldSave.startJournal()
    precondition(oldSave.built == 67 && oldSave.book?.entries.count == 1)
    return oldSave
}
