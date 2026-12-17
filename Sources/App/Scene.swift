import AppKit

let sceneOpacity: CGFloat = 0.97
let landscapeOpacity: CGFloat = 0.86
let skyRoom: CGFloat = 50
let sceneSize = NSSize(width: 1430, height: 71 + skyRoom)

struct Speech {
    private static let options: NSString.DrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
    private let line: NSAttributedString
    private let width, height: CGFloat

    init(_ text: String) {
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        let words = NSAttributedString(
            string: text,
            attributes: [
                .font: NSFont.systemFont(ofSize: 8, weight: .medium),
                .foregroundColor: NSColor(red: 1, green: 0.96, blue: 0.83, alpha: 1), .paragraphStyle: style,
            ])
        func measure(_ limit: CGFloat) -> NSSize {
            words.boundingRect(with: NSSize(width: limit, height: 300), options: Self.options).size
        }
        // Find the narrowest wrap that keeps the same line count.
        var size = measure(132)
        while size.width > 60 {
            let next = measure(size.width - 3)
            if next.height > size.height || next.width >= size.width { break }
            size = next
        }
        line = words
        width = ceil(size.width) + 11
        height = ceil(size.height) + 4
    }

    func frame(at x: Double, span: CGFloat) -> NSRect {
        let center = (x * 2).rounded() / 2
        let offset = max(0, 1 - abs(center - span / 2 + 18) / 110) * (width / 2 - 10)
        let origin = min(span - width - 3, max(3, center - width / 2 - offset))
        return NSRect(x: (origin * 2).rounded() / 2, y: 41 - height, width: width, height: height)
    }

    func draw(at center: Double, span: CGFloat, opacity: Double) {
        let frame = frame(at: center, span: span)
        let c = NSGraphicsContext.current!.cgContext
        c.saveGState()
        c.setAlpha(opacity)
        c.beginTransparencyLayer(in: frame.insetBy(dx: -2, dy: -6), auxiliaryInfo: nil)
        let base = min(frame.maxX - 8, max(frame.minX + 8, center))
        let path = NSBezierPath(roundedRect: frame, xRadius: 4, yRadius: 4)
        let tail = NSBezierPath()
        tail.move(to: NSPoint(x: base - 3, y: 40))
        tail.line(to: NSPoint(x: center, y: 45))
        tail.line(to: NSPoint(x: base + 3, y: 40))
        tail.close()
        c.setShadow(offset: CGSize(width: 0, height: -1), blur: 2, color: CGColor(gray: 0, alpha: 0.43))
        NSColor(red: 0.052, green: 0.135, blue: 0.143, alpha: 0.95).setFill()
        path.fill()
        c.setShadow(offset: .zero, blur: 0, color: nil)
        c.saveGState()
        path.addClip()
        Art(c: c).gradient(frame.minY, frame.maxY, [(0x587566, 0.32), (0x0d2532, 0.08), (0x091623, 0.28)])
        c.restoreGState()
        NSColor(red: 0.99, green: 0.83, blue: 0.52, alpha: 0.65).setStroke()
        path.lineWidth = 0.5
        path.stroke()
        tail.fill()
        line.draw(with: frame.insetBy(dx: 5, dy: 2), options: Self.options)
        c.endTransparencyLayer()
        c.restoreGState()
    }
}

class Scene: NSView {
    override var isFlipped: Bool { true }
    var worldBounds: CGRect {
        CGRect(x: bounds.minX, y: bounds.maxY - sceneSize.height, width: bounds.width, height: sceneSize.height)
    }
    lazy var lens = Lens(self)
    var life = Life(width: Int(sceneSize.width))
    private var speech: Speech?
    var quoteOpacity = 1.0
    var quote: String? {
        didSet {
            speech = quote.map(Speech.init)
            setAccessibilityLabel(quote.map { "Dakota says “\($0)”" } ?? "Dakota in the woods")
            needsDisplay = true
        }
    }
    weak var owner: Companion?
    var grab: NSPoint?
    private var pickupOffset: CGFloat?
    private var pickupHeight: CGFloat = 0
    private var moved = false
    var lift: CGFloat = 0
    var toss = Toss()
    var fileOver = false
    var inspection = 0.0
    var shaken: Int?
    var shookAt = -4.0
    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation { draggingUpdated(sender) }
    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        fileOver = acceptsFile(sender)
        return fileOver ? .copy : []
    }
    override func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool { acceptsFile(sender) }
    override func draggingExited(_ sender: NSDraggingInfo?) { fileOver = false }
    override func draggingEnded(_ sender: NSDraggingInfo) { fileOver = false }
    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        fileOver = false
        guard acceptsFile(sender) else { return false }
        inspectFile()
        return true
    }
    var sky = Sky.local()
    private var paintedSeason: Season?
    private var planting: Planting!
    private var landscape: CGImage?
    private var nextMeadow: CGImage?
    private var forestLean: CGFloat { life.wind(Double(life.width)) * 0.42 }
    private var background: CGContext?
    private var terrain: CGContext?
    private var mountains: CGImage?
    private var mountainMask: CGImage?
    private var eveningPeaks: CGImage?
    private var shadowMask: CGContext?
    private let sprites = Sprites()
    private var sceneryShadow: CGImage?
    private var shadowTime = -1.0, shadowHour = -1.0

    private func trees(_ art: Art, orchardOnly: Bool = false) {
        let c = art.c
        c.saveGState()
        let scar = life.scar
        if scar != nil { c.beginTransparencyLayer(auxiliaryInfo: nil) }
        if !orchardOnly {
            c.saveGState()
            let opacity = (art.casting ? 0.2 : landscapeOpacity) * life.greenery
            let lean = forestLean
            c.concatenate(CGAffineTransform(a: 1, b: 0, c: -lean, d: 1, tx: 136 * lean, ty: 0))
            if art.casting { c.clip(to: CGRect(x: 0, y: 0, width: life.width * 2, height: 116)) }
            let frame = CGRect(x: 0, y: 0, width: life.width * 2, height: 142)
            let f = art.casting || nextMeadow == nil ? 0 : sky.transition
            c.setAlpha(opacity * (1 - f) / (1 - opacity * f))
            c.draw(landscape!, in: frame)
            if f > 0, let nextMeadow {
                c.setAlpha(opacity * f)
                c.draw(nextMeadow, in: frame)
            }
            c.restoreGState()
            if !art.casting { art.valley(life, sky: sky, planting: planting) }
            art.woodland(life, planting)
        }
        if !art.casting || orchardOnly {
            art.saplings(life, sky, shaken: shaken, age: life.time - shookAt)
        }
        if let scar {
            art.burnAway(scar, width: Double(life.width * 2))
            c.endTransparencyLayer()
        }
        c.restoreGState()
    }

    private func buildings(_ art: Art) {
        let c = art.c
        c.setShouldAntialias(art.casting)
        art.relics(life)
        art.yard(life, sky)
        art.homestead(life)
        if life.damagedAt != nil && life.stage >= 8 {
            let x = life.cabin * 2 + 22
            art.shape(
                ink, Double(x) - 7, 90, Double(x) + 5, 77, Double(x) + 11, 81, Double(x) + 9, 94, Double(x) - 5, 93)
            if life.activity == .mend {
                for i in 0..<3 where life.visit > Double(4 + i * 2) { art.box(x - 5 + i * 3, 90 - i * 4, 14, 3, sage) }
            } else {
                art.shape(cedar, Double(x) - 6, 93, Double(x) + 11, 83, Double(x) + 12, 86, Double(x) - 5, 96)
            }
        }
        if let made = life.snowmanAt, life.time - made < 230, life.activity != .snowman, sky.weight(.winter) > 0 {
            c.setAlpha(sky.weight(.winter) * min(1, (230 - life.time + made) / 15))
            art.snowman(life, 12)
            c.setAlpha(1)
        }
        art.compound(
            life, sky: sky, night: art.casting ? 0 : sky.night,
            snow: art.casting ? 0 : sky.weight(.winter) * min(1, life.forestAge / 135))
        c.setShouldAntialias(true)
    }

    private func foreground(_ art: Art, closeUp: Bool = false) {
        let c = art.c
        art.materials(life)
        if !art.casting {
            buildings(art)
        }
        let animals =
            life.scar == nil ? min(1, life.greenery * 6) : max(0, 1 - (life.eventTime - (life.fire?.gust ?? 0)) / 2)
        c.setAlpha(animals)
        art.wildlife(life, planting)
        c.setAlpha(1)
        if !art.casting {
            art.light(life, sky)
            if !closeUp { art.softenEdges(Double(life.width * 2)) }
        }
        if !art.casting && life.event == .fire { art.wildfire(life) }
        art.dog(life)
        art.family(life)
        if let guest = life.visitor { art.visitor(guest, life, sky) }
        if !life.caught && !life.departed {
            art.man(
                life, lift: lift, landing: toss.landing, inspection: inspection, speech: quote == nil ? 0 : quoteOpacity
            )
            if inspection > 0 { art.paper(life, inspection, lift) }
            art.hobbies(life)
        }
        if !art.casting { art.nearPlants(life, sky, planting) }
        switch life.event {
        case .wolf: art.wolf(life)
        case .fire: if !art.casting { art.bucket(life, lift: lift) }
        case .storm, nil: break
        }
        if !art.casting {
            art.foregroundLight(life, sky)
            if life.event == .storm || life.showering { art.weather(life, sky) }
        }
    }

    private func shadows(_ art: Art) {
        let strength = sky.sunlight(life)
        guard strength > 0.001, let mask = shadowMask else { return }
        let ground = CGRect(x: 0, y: 110, width: life.width * 2, height: 32)
        let rect = CGRect(origin: .zero, size: ground.size)
        let silhouettes = Art(c: mask, casting: true, sprites: sprites)
        func project() {
            mask.saveGState()
            mask.interpolationQuality = .low
            mask.translateBy(x: 0, y: -ground.minY)
            mask.concatenate(sky.projection)
        }
        // An alpha-only image acts as a stencil, so clear the previous frame even on cache hits.
        mask.clear(rect)
        // Slowly shifting scenery can share a projection. Characters and felled trees move every frame.
        if sceneryShadow == nil || abs(life.time - shadowTime) >= 0.125 || abs(sky.hour - shadowHour) > 0.02 {
            project()
            trees(silhouettes)
            buildings(silhouettes)
            mask.restoreGState()
            sceneryShadow = mask.makeImage()
            shadowTime = life.time
            shadowHour = sky.hour
        } else if let sceneryShadow {
            mask.draw(sceneryShadow, in: rect)
        }
        project()
        trees(silhouettes, orchardOnly: true)
        foreground(silhouettes)
        mask.restoreGState()
        guard let image = mask.makeImage() else { return }
        // A single mask keeps overlapping shadows from stacking into black patches.
        let c = art.c
        c.saveGState()
        c.setBlendMode(.sourceAtop)
        c.clip(to: ground, mask: image)
        for i in 0..<30 {
            let f = min(1, Double(i) / 26)
            art.box(0, 110 + i, life.width * 2, 1, 0x101d37, strength * f * (1.53 - 0.81 * f))
        }
        c.restoreGState()
    }

    override func draw(_ dirtyRect: NSRect) {
        let c = NSGraphicsContext.current!.cgContext
        c.clear(dirtyRect)
        drawWorld(c)
        if lift == 0, let speech {
            c.saveGState()
            c.translateBy(x: 0, y: -38 * life.perch)
            speech.draw(at: life.position, span: bounds.width, opacity: quoteOpacity)
            c.restoreGState()
        }
        lens.draw(c, in: dirtyRect)
    }

    func drawWorld(_ c: CGContext, viewport: CGRect? = nil, backdrop: CGContext? = nil) {
        let span = Int(bounds.width)
        guard span == life.width, span > 0 else { return }
        let land = LandUse(life)
        let changed = planting?.land != land
        if changed { planting = Planting(land) }
        if background?.width != span * 2 || paintedSeason != sky.season || changed {
            nextMeadow = nil
            paintedSeason = sky.season
            sceneryShadow = nil
            func layer() -> CGContext {
                CGContext(
                    data: nil, width: span * 2, height: 142, bitsPerComponent: 8,
                    bytesPerRow: span * 8, space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue)!
            }
            let bitmap = layer(), peaks = layer(), evening = layer()
            Art(c: bitmap).wilderness(
                planting, terrain: Art(c: peaks), evening: Art(c: evening, sunSide: -1), season: sky.season)
            eveningPeaks = evening.makeImage()
            terrain = peaks
            mountains = peaks.makeImage()
            landscape = bitmap.makeImage()
            background = bitmap
            func mask(_ height: Int) -> CGContext? {
                CGContext(
                    data: nil, width: span * 2, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)
            }
            shadowMask = mask(32)
            let ridge = mask(142)
            ridge?.draw(mountains!, in: CGRect(x: 0, y: 0, width: span * 2, height: 142))
            mountainMask = ridge?.makeImage()
        }
        if sky.transition > 0 && nextMeadow == nil,
            let bitmap = CGContext(
                data: nil, width: span * 2, height: 142,
                bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        {
            Art(c: bitmap).meadow(planting, season: sky.following)
            nextMeadow = bitmap.makeImage()
        }
        c.saveGState()
        c.clip(to: worldBounds)
        c.setShouldAntialias(false)
        let art = Art(c: c, sunSide: sky.side * sky.sunlight(life), sprites: sprites)
        sprites.prepare(sky, art.sunSide, width: span)
        c.scaleBy(x: 0.5, y: 0.5)
        // Paint distant scenery at its native pixel size, then draw the actors at lens resolution.
        if let viewport, let backdrop {
            let crop = viewport.applying(CGAffineTransform(scaleX: 2, y: 2))
            backdrop.saveGState()
            backdrop.translateBy(x: -crop.minX, y: -crop.minY)
            backdrop.clear(crop)
            scenery(Art(c: backdrop, sunSide: art.sunSide, sprites: sprites))
            backdrop.restoreGState()
            if let image = backdrop.makeImage() {
                c.interpolationQuality = .low
                c.draw(image, in: crop)
            } else {
                scenery(art)
            }
            c.setShouldAntialias(true)
        } else {
            scenery(art)
        }
        shadows(art)
        foreground(art, closeUp: viewport != nil)
        c.restoreGState()
    }

    private func scenery(_ art: Art) {
        let c = art.c
        let width = bounds.width * 2
        art.heavens(life, sky)
        art.rainbow(life, sky)
        art.meteorShower(life)
        art.cloudsOverValley(life, distant: true, night: sky.night)
        c.interpolationQuality = .none
        c.setAlpha(landscapeOpacity)
        let panorama = CGRect(x: 0, y: 0, width: width, height: 142)
        c.draw(mountains!, in: panorama)
        c.setAlpha((1 - art.sunSide) * 0.5)
        c.draw(eveningPeaks!, in: panorama)
        c.setAlpha(1)
        c.setShouldAntialias(true)
        art.mountainShade(life, sky, mountainMask ?? mountains!)
        art.cloudsOverValley(life, distant: false, night: sky.night)
        if life.event == .storm || life.showering { art.thunderheads(life) }
        c.setAlpha(1)
        art.ridgeMist(life, sky)
        art.distantBirds(life, sky)
        trees(art)
        art.ashes(life, planting)
        art.ground(life, sky, planting)
        art.stream(life, sky)
    }
    func onDakota(_ p: NSPoint) -> Bool {
        if lift == 0,
            speech?.frame(at: life.position, span: bounds.width).offsetBy(dx: 0, dy: -38 * life.perch).contains(p)
                == true
        {
            return true
        }
        return onBody(p)
    }
    func onBody(_ p: NSPoint) -> Bool {
        guard !life.caught && !life.departed else { return false }
        if life.activity == .nap { return abs(p.x - life.position) < 14 && p.y >= 47 && p.y <= 70 }
        if life.activity == .peek { return abs(p.x - life.position - 6) < 14 && (45...70).contains(p.y) }
        if life.perch > 0 { return abs(p.x - life.position) <= 10 && (45...70).contains(p.y + life.perch * 39) }
        return abs(p.x - life.position) <= 10 && ((life.activity == .sunset ? 38.0 : 45.0)...70.0).contains(p.y + lift)
    }
    func interactive(_ p: NSPoint) -> Bool {
        guard worldBounds.contains(p) else { return false }
        if p.y < 0 { return onDakota(p) }
        if onDakota(p) || onDog(p) || orchard(p) != nil { return true }
        if life.stage > 0 && (life.cabin...life.cabin + 44).contains(Int(p.x)) && p.y > 26 { return true }
        let x = Int(p.x * 2), y = Int(p.y * 2)
        guard let background, let terrain, x < background.width, y < background.height else { return false }
        let pixel = (background.height - 1 - y) * background.width + x
        let byte = pixel * 4 + 3
        if terrain.data!.load(fromByteOffset: byte, as: UInt8.self) != 0 { return true }
        let treeX = x - Int((CGFloat(136 - y) * forestLean).rounded())
        guard treeX >= 0 && treeX < background.width else { return false }
        return life.scar?.contains(p.x / bounds.width) != true && life.greenery > 0.05
            && background.data!.load(fromByteOffset: byte + (treeX - x) * 4, as: UInt8.self) > 0
    }
    func updateHitArea() -> NSPoint? {
        guard let window else { return nil }
        let p = convert(window.mouseLocationOutsideOfEventStream, from: nil)
        if grab == nil && window.ignoresMouseEvents == interactive(p) {
            window.ignoresMouseEvents.toggle()
        }
        return worldBounds.contains(p) ? p : nil
    }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseDown(with event: NSEvent) {
        if event.modifierFlags.contains(.control) { rightMouseDown(with: event); return }
        let p = convert(event.locationInWindow, from: nil)
        if toss.flying && !onBody(p) { lift = 0 }
        toss = Toss(sample: p, timestamp: event.timestamp)
        grab = p
        pickupHeight = lift
        pickupOffset = life.canPickUp && onBody(p) ? life.position - p.x : nil
        moved = false
    }
    override func mouseDragged(with event: NSEvent) {
        movePointer(event, released: false)
    }
    override func mouseUp(with event: NSEvent) {
        movePointer(event, released: true)
    }
    private func movePointer(_ event: NSEvent, released: Bool) {
        guard let start = grab else { return }
        let p = convert(event.locationInWindow, from: nil)
        if !moved && hypot(p.x - start.x, p.y - start.y) > 3 {
            moved = true
            if pickupOffset != nil {
                life.pickups = (life.pickups ?? 0) + 1
                owner?.pickedUp()
            }
        }
        toss.track(p, at: event.timestamp)
        if released { grab = nil }
        if !moved {
            guard released else { return }
            if pickupHeight > 0 { toss.release(from: lift); return }
            if onDakota(start) { owner?.joke(); return }
            if onDog(start) {
                life.pettedAt = life.time
                life.book?.pats += 1
                if life.book?.pats == 3 {
                    life.book?.write(
                        "His favorite", "Three pats. The dog would like to renegotiate custody.", "pawprint.fill")
                }
                needsDisplay = true
                return
            }
            if let tree = orchard(start) {
                shaken = tree
                shookAt = life.time
                needsDisplay = true
                return
            }
        }
        if let pickupOffset, life.canPickUp {
            life.place(at: p.x + pickupOffset)
            lift = min(life.resetting ? 40 : 44, max(4, pickupHeight + start.y - p.y))
            if released {
                if owner?.paused != true && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
                    toss.release(from: lift)
                } else {
                    lift = 0
                }
                owner?.save()
            }
        } else if lift > 0 {
            lift = 0
        } else if let tree = orchard(start), abs(p.x - start.x) < 40 {
            shaken = tree
            shookAt = life.time
        } else {
            life.go(to: Int(p.x))
        }
        needsDisplay = true
    }
    override func rightMouseDown(with event: NSEvent) {
        if let menu = owner?.menu { NSMenu.popUpContextMenu(menu, with: event, for: self) }
    }
    override func accessibilityPerformPress() -> Bool {
        owner?.joke()
        return true
    }
}
