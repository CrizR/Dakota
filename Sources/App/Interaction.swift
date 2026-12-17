import AppKit

struct Toss {
    var velocity = CGPoint.zero
    var sample = CGPoint.zero
    var timestamp = 0.0
    var flying = false
    var landing = 0.0

    mutating func track(_ point: CGPoint, at now: Double) {
        let dt = now - timestamp
        if dt > 0 && dt < 0.12 {
            let f = min(1, dt * 42)
            velocity.x += f * ((point.x - sample.x) / dt - velocity.x)
            velocity.y += f * ((sample.y - point.y) / dt - velocity.y)
        } else if dt >= 0.12 {
            velocity = .zero
        }
        sample = point
        timestamp = now
    }
    mutating func release(from height: CGFloat) {
        let flick = abs(velocity.x) > 340 || velocity.y > 260
        if flick {
            velocity.x = min(1150, max(-1150, velocity.x * 0.72))
            velocity.y = min(235, max(125, velocity.y * 0.6))
        } else {
            velocity = .zero
            guard height > 0 else { return }
        }
        flying = true
    }
}

extension Scene {
    func animate(_ dt: Double) {
        toss.landing = max(0, toss.landing - dt)
        guard toss.flying else { return }
        if !life.canPickUp { toss = Toss(); lift = 0; return }
        var remaining = dt
        while remaining > 0 && toss.flying {
            let step = min(remaining, 1.0 / 120)
            remaining -= step
            let x = life.position + toss.velocity.x * step
            life.place(at: x)
            if life.position != x { toss.velocity.x *= -0.35 }
            toss.velocity.y -= 620 * step
            lift += toss.velocity.y * step
            if lift >= 44 { lift = 44; toss.velocity.y = min(0, toss.velocity.y) }
            if lift <= 0 {
                lift = 0
                toss.velocity.y *= -0.26
                toss.velocity.x *= 0.45
                if toss.velocity.y < 39 {
                    toss.flying = false
                    toss.landing = 0.22
                    owner?.save()
                }
            }
        }
        needsDisplay = true
    }
    func onDog(_ p: CGPoint) -> Bool {
        guard let dog = life.dogX else { return false }
        return abs(p.x - dog) < 13 && p.y > 52 && p.y <= 70
    }
    func orchard(_ p: CGPoint) -> Int? {
        guard p.y < 63 else { return nil }
        for i in 0...3 {
            let x = life.layout.tree(i)
            let height = life.treeHeight(i) / 2
            let rootDistance = 67.5 - p.y
            let lean = life.wind(x * 2)
            let center = x + rootDistance * tan(lean)
            let radius = rootDistance < height * 0.32 ? 3 : height * 0.28
            if life.fallen != i && life.growth(i) > 0.35 && life.scar?.contains(x / Double(life.width)) != true
                && abs(p.x - center) < radius && rootDistance <= height
            {
                return i
            }
        }
        return nil
    }
    func inspectFile() {
        inspection = 4
        if owner?.quiet == false {
            owner?.sayOne(["Looks important. I’d bury it.", "I’ve seen smaller wills.", "Smells like a meeting."])
        }
        needsDisplay = true
    }
    func acceptsFile(_ sender: NSDraggingInfo) -> Bool {
        acceptsFile(
            at: convert(sender.draggingLocation, from: nil), types: sender.draggingPasteboard.types ?? [],
            operations: sender.draggingSourceOperationMask)
    }
    func acceptsFile(at p: CGPoint, types: [NSPasteboard.PasteboardType], operations: NSDragOperation) -> Bool {
        operations.contains(.copy) && types.contains(.fileURL) && onBody(p)
    }
}

extension Art {
    func paper(_ life: Life, _ age: Double, _ lift: Double) {
        c.saveGState()
        defer { c.restoreGState() }
        c.translateBy(x: life.position * 2, y: 137 - lift * 2)
        if life.left { c.scaleBy(x: -1, y: 1) }
        c.rotate(by: 0.08 * sin(age * 5))
        box(9, -26, 16, 17, ink)
        box(10, -25, 14, 15, cream)
        for y in [-21, -18, -15] { box(12, y, 9, 1, bark) }
        box(23, -36, 6, 6, ink)
        box(24, -35, 4, 4, 0xbaeaf3)
        shape(ink, 23, -32, 25, -30, 20, -23, 18, -25)
    }
}
