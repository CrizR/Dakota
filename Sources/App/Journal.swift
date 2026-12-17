import AppKit

final class Journal {
    let window = NSWindow(
        contentRect: NSRect(x: 0, y: 0, width: 460, height: 602),
        styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
    private let paper = NSColor(srgbRed: 1, green: 0.974, blue: 0.91, alpha: 1)
    private let page = NSTextView(frame: NSRect(x: 0, y: 0, width: 460, height: 430))
    private let scroll = NSScrollView(frame: NSRect(x: 0, y: 0, width: 460, height: 430))
    private let heading = NSImageView(frame: NSRect(x: 0, y: 430, width: 460, height: 172))
    private var last: Date?
    private var mood: Mood?

    init() {
        window.title = "Dakota’s journal"
        window.isReleasedWhenClosed = false
        window.backgroundColor = paper
        window.center()
        window.setFrameAutosaveName("Dakota journal")
        window.contentView?.addSubview(heading)
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.backgroundColor = paper
        page.backgroundColor = paper
        page.isEditable = false
        page.isSelectable = true
        page.isVerticallyResizable = true
        page.maxSize = NSSize(width: 460, height: CGFloat.greatestFiniteMagnitude)
        page.textContainerInset = NSSize(width: 24, height: 18)
        page.textContainer?.widthTracksTextView = true
        scroll.documentView = page
        window.contentView?.addSubview(scroll)
    }

    func update(_ life: Life) {
        guard let book = life.book, last != book.entries.last?.date || mood != life.mood else { return }
        mood = life.mood
        let generation = book.generation
        let label = "GENERATION  \(generation)      /      \(life.mood.rawValue.uppercased())"
        heading.setAccessibilityLabel(label)
        heading.image = Self.cover(label)
        guard last != book.entries.last?.date else { return }
        last = book.entries.last?.date
        let text = NSMutableAttributedString()
        let brown = NSColor(srgbRed: 0.55, green: 0.26, blue: 0.13, alpha: 1)
        let green = NSColor(srgbRed: 0.08, green: 0.23, blue: 0.22, alpha: 1)
        let stamp = DateFormatter()
        stamp.setLocalizedDateFormatFromTemplate("MMM d h:mm a")
        for item in book.entries.reversed() {
            if let icon = NSImage(systemSymbolName: item.symbol, accessibilityDescription: item.title) {
                let mark = NSTextAttachment()
                mark.image = icon.withSymbolConfiguration(.init(paletteColors: [brown]))
                mark.bounds = CGRect(x: 0, y: -2, width: 15, height: 15)
                text.append(NSAttributedString(attachment: mark))
            }
            let heading = NSMutableParagraphStyle()
            heading.paragraphSpacing = 5
            text.append(
                NSAttributedString(
                    string: "  \(item.title)    ",
                    attributes: [
                        .font: NSFont.systemFont(ofSize: 13, weight: .semibold), .foregroundColor: brown,
                    ]))
            text.append(
                NSAttributedString(
                    string: "\(stamp.string(from:item.date))   ·   Gen \(item.generation)\n",
                    attributes: [
                        .font: NSFont.systemFont(ofSize: 11, weight: .medium),
                        .foregroundColor: green.withAlphaComponent(0.78), .paragraphStyle: heading,
                    ]))
            let body = NSMutableParagraphStyle()
            body.lineSpacing = 3
            body.paragraphSpacing = 22
            text.append(
                NSAttributedString(
                    string: item.text + "\n",
                    attributes: [
                        .font: NSFont(name: "Georgia", size: 16) ?? NSFont.systemFont(ofSize: 16),
                        .foregroundColor: green, .paragraphStyle: body,
                    ]))
        }
        let offset = scroll.contentView.bounds.minY, height = page.frame.height
        page.textStorage?.setAttributedString(text)
        page.layoutManager?.ensureLayout(for: page.textContainer!)
        page.sizeToFit()
        page.scroll(NSPoint(x: 0, y: offset > 1 ? max(0, offset + page.frame.height - height) : 0))
    }

    static func cover(_ label: String) -> NSImage {
        NSImage(size: NSSize(width: 460, height: 172), flipped: true) { rect in
            let c = NSGraphicsContext.current!.cgContext
            let a = Art(c: c, sunSide: -0.65)
            a.box(0, 0, 460, 172, 0x193e41)
            c.saveGState()
            c.translateBy(x: 0, y: 65)
            c.scaleBy(x: 0.5, y: 0.5)
            let dusk = CGGradient(
                colorSpace: CGColorSpaceCreateDeviceRGB(),
                colorComponents: [0.098, 0.243, 0.255, 1, 0.45, 0.57, 0.58, 1, 1, 0.72, 0.4, 1], locations: nil,
                count: 3)!
            c.drawLinearGradient(dusk, start: .zero, end: CGPoint(x: 0, y: 165), options: [.drawsAfterEndLocation])
            a.halo(amberLight, 650, 89, 300, 170, 0.68)
            a.oval(617, 56, 66, 66, 0xffdf99)
            for i in 0...42 {
                let n = Double(i)
                a.oval(450 + 420 * sin(n * 7), 37 + 32 * cos(n * 3), 2, 2, cream, 0.7)
            }
            c.translateBy(x: 0, y: 68)
            a.alps(920)
            a.shape(0x315757, 0, 86, 120, 95, 320, 129, 500, 94, 700, 125, 920, 89, 920, 147, 0, 147)
            for i in 0...62 {
                let x = Double(i) * 15, y = 120 + 12 * sin(x / 60)
                let h = 20 + 14 * cos(x) + max(0, 110 - min(x, 920 - x)) * 0.85
                c.saveGState()
                c.translateBy(x: x, y: y + 17)
                c.scaleBy(x: (h + 17) / 100, y: (h + 17) / 100)
                a.pineTree(i, 0)
                c.restoreGState()
            }
            a.shape(pine, 0, 101, 196, 127, 395, 109, 612, 121, 920, 89, 920, 150, 0, 150)
            c.translateBy(x: 325, y: -20)
            a.cottage(10)
            a.halo(amberLight, 145, 111, 98, 75, 0.55)
            a.halo(amberLight, 134, 135, 103, 15, 0.43)
            a.smoke(151, 51, 2, 1)
            var walker = Life(width: 460)
            walker.position = 189
            walker.time = 8
            walker.go(to: 199)
            c.translateBy(x: -325, y: 6)
            a.man(walker)
            c.restoreGState()
            let white = NSColor(srgbRed: 1, green: 0.94, blue: 0.79, alpha: 1)
            ("Dakota’s journal" as NSString).draw(
                at: NSPoint(x: 25, y: 15),
                withAttributes: [
                    .font: NSFont(name: "Georgia-Bold", size: 27) ?? NSFont.boldSystemFont(ofSize: 27),
                    .foregroundColor: white,
                ])
            (label as NSString).draw(
                at: NSPoint(x: 27, y: 52),
                withAttributes: [
                    .font: NSFont.systemFont(ofSize: 10, weight: .semibold), .kern: 1.2, .foregroundColor: white,
                ])
            return true
        }
    }
}
