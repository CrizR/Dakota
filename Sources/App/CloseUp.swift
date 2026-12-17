import AppKit

final class HoverZoom: NSObject {
    static let scales = [0, 3, 4, 6, 8]
    let lens: Lens
    private let defaults: UserDefaults
    private var entered: Double?
    private(set) var scale: Int

    init(_ scene: Scene, defaults: UserDefaults) {
        self.defaults = defaults
        lens = scene.lens
        let saved = defaults.object(forKey: "hoverZoom") as? Int ?? 4
        scale = Self.scales.contains(saved) ? saved : 4
    }

    @objc func choose(_ item: NSMenuItem) {
        guard let value = item.representedObject as? Int, Self.scales.contains(value) else { return }
        scale = value
        defaults.set(value, forKey: "hoverZoom")
        hide()
    }

    func hide() {
        entered = nil
        lens.hide()
    }

    func update(_ point: NSPoint?, at time: Double) {
        guard scale > 0, let point, let meadow = lens.scene.window else {
            hide()
            return
        }
        // Crossing the meadow on the way to the Dock shouldn't open a window.
        guard let entered else { self.entered = time; return }
        guard time - entered >= 0.22 else { return }
        let cursor = meadow.convertPoint(toScreen: lens.scene.convert(point, to: nil))
        let top = NSWindow.windowNumber(at: cursor, belowWindowWithWindowNumber: 0)
        // The transparent sky passes clicks through. Check for an intervening app there too.
        guard
            top == meadow.windowNumber
                || top == NSWindow.windowNumber(at: cursor, belowWindowWithWindowNumber: meadow.windowNumber)
        else { hide(); return }
        lens.focus(point, scale: scale)
    }
}

final class Lens {
    static let size = CGSize(width: 220, height: sceneSize.height + 20)
    unowned let scene: Scene
    private(set) var frame = CGRect.zero
    private(set) var viewport = CGRect.zero
    private var backdrop: CGContext?

    init(_ scene: Scene) {
        self.scene = scene
    }

    func hide() {
        guard !frame.isEmpty else { return }
        scene.setNeedsDisplay(frame)
        frame = .zero
    }

    func focus(_ point: CGPoint, scale: Int) {
        let world = scene.worldBounds
        let width = min(Self.size.width, world.width), height = Self.size.height
        let left = min(world.maxX - width, max(world.minX, point.x - width / 2))
        let destination = CGRect(x: left, y: world.maxY - height, width: width, height: height)

        let cropWidth = width / CGFloat(scale), cropHeight = height / CGFloat(scale)
        let x = min(world.maxX - cropWidth, max(world.minX, point.x - cropWidth / 2))
        let y = min(world.maxY - cropHeight, max(world.minY, point.y - cropHeight / 2))
        let crop = CGRect(x: x, y: y, width: cropWidth, height: cropHeight)
        if frame != destination || viewport != crop {
            if !frame.isEmpty { scene.setNeedsDisplay(frame) }
            scene.setNeedsDisplay(destination)
        }
        frame = destination
        if viewport.size != crop.size {
            let pixelWidth = Int(ceil(cropWidth * 2)), pixelHeight = Int(ceil(cropHeight * 2))
            backdrop = CGContext(
                data: nil, width: pixelWidth, height: pixelHeight, bitsPerComponent: 8, bytesPerRow: 0,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            backdrop?.scaleBy(x: CGFloat(pixelWidth) / (cropWidth * 2), y: CGFloat(pixelHeight) / (cropHeight * 2))
        }
        viewport = crop
    }

    func draw(_ c: CGContext, in dirtyRect: CGRect) {
        guard frame.intersects(dirtyRect) else { return }
        let glass = NSBezierPath(roundedRect: frame.insetBy(dx: 1.5, dy: 1.5), xRadius: 4, yRadius: 4)
        c.saveGState()
        glass.addClip()
        let scale = frame.width / viewport.width
        c.translateBy(x: frame.minX, y: frame.minY)
        c.scaleBy(x: scale, y: scale)
        c.translateBy(x: -viewport.minX, y: -viewport.minY)
        c.clear(viewport)
        scene.drawWorld(c, viewport: viewport, backdrop: backdrop)
        c.restoreGState()
        glass.lineWidth = 2.5
        NSColor(srgbRed: 0.04, green: 0.11, blue: 0.12, alpha: 0.87).setStroke()
        glass.stroke()
        glass.lineWidth = 0.65
        NSColor(srgbRed: 1, green: 0.92, blue: 0.71, alpha: 0.85).setStroke()
        glass.stroke()
    }
}
