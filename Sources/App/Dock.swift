import AppKit

func meadowPanel() -> NSPanel {
    let panel = NSPanel(
        contentRect: NSRect(origin: .zero, size: sceneSize),
        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    panel.isOpaque = false
    panel.backgroundColor = .clear
    panel.hasShadow = false
    panel.hidesOnDeactivate = false
    panel.collectionBehavior = [.canJoinAllSpaces, .ignoresCycle, .stationary]
    // Keep the exposed meadow draggable just above Finder's desktop icons.
    panel.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
    panel.alphaValue = sceneOpacity
    return panel
}

// Last resort when the Dock is hidden or another window covers it.
func estimatedDockWidth(_ preferences: [String: Any], running: Set<String>, height: CGFloat, limit: CGFloat) -> CGFloat
{
    let pins = preferences["persistent-apps"] as? [[String: Any]] ?? []
    let others = preferences["persistent-others"] as? [Any] ?? []
    let recent =
        preferences["show-recents"] as? Bool == false ? [] : preferences["recent-apps"] as? [[String: Any]] ?? []
    let listed = (pins + recent).compactMap { ($0["tile-data"] as? [String: Any])?["bundle-identifier"] as? String }
    let extras = recent.count + running.subtracting(listed + ["com.apple.finder"]).count
    let tiles = pins.count + others.count + extras + 2  // Finder and Trash
    let size = CGFloat((preferences["tilesize"] as? NSNumber)?.doubleValue ?? 48)
    let pitch = min(size + 4, height > 20 ? height * 56 / 72 : size + 4)
    let margins = pitch * (extras > 0 ? 1.18 : 0.73)
    return min(limit, max(320, floor(CGFloat(tiles) * pitch + margins)))
}

// The Dock window spans the screen, but only its visible strip accepts hits.
func dockSpan(in strip: NSRect, contains: (CGFloat) -> Bool) -> NSRect? {
    let center = Int(strip.width) / 2
    func edge(_ outside: Int) -> Int {
        var inside = center, outside = outside
        while abs(outside - inside) > 1 {
            let mid = (inside + outside) / 2
            if contains(strip.minX + CGFloat(mid) + 0.5) { inside = mid } else { outside = mid }
        }
        return inside
    }
    let left = edge(-1), right = edge(Int(strip.width))
    guard right - left + 1 >= 320 else { return nil }
    return NSRect(x: strip.minX + CGFloat(left), y: strip.minY, width: CGFloat(right - left + 1), height: strip.height)
}

func dockBounds(on screen: NSScreen) -> NSRect {
    let frame = screen.frame
    func fallback() -> NSRect {
        let height = max(0, screen.visibleFrame.minY - frame.minY - 6)
        let strip = NSRect(x: frame.minX, y: frame.minY + 6, width: frame.width, height: height)
        func window(_ x: CGFloat) -> Int {
            NSWindow.windowNumber(at: NSPoint(x: x, y: strip.midY), belowWindowWithWindowNumber: 0)
        }
        let id = window(strip.midX)
        if height > 20, id > 0, let number = CGWindowID(exactly: id),
            let info = CGWindowListCopyWindowInfo(.optionIncludingWindow, number) as? [[String: Any]],
            let pid = info.first?[kCGWindowOwnerPID as String] as? pid_t,
            NSRunningApplication(processIdentifier: pid)?.bundleIdentifier == "com.apple.dock",
            let bounds = dockSpan(in: strip, contains: { window($0) == id })
        {
            return bounds
        }
        let running = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular }
        let prefs = UserDefaults.standard.persistentDomain(forName: "com.apple.dock") ?? [:]
        let width = estimatedDockWidth(
            prefs, running: Set(running.map { $0.bundleIdentifier ?? String($0.processIdentifier) }), height: height,
            limit: frame.width)
        return NSRect(x: floor(frame.midX - width / 2), y: frame.minY + 6, width: width, height: height)
    }
    func attribute(_ element: AXUIElement, _ key: String) -> CFTypeRef? {
        var value: CFTypeRef?
        AXUIElementCopyAttributeValue(element, key as CFString, &value)
        return value
    }
    guard AXIsProcessTrusted(),
        let dock = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock").first,
        let children = attribute(AXUIElementCreateApplication(dock.processIdentifier), "AXChildren") as? [AXUIElement],
        let list = children.first(where: { attribute($0, "AXRole") as? String == "AXList" }),
        let origin = attribute(list, "AXPosition"), let size = attribute(list, "AXSize"),
        CFGetTypeID(origin) == AXValueGetTypeID(), CFGetTypeID(size) == AXValueGetTypeID()
    else { return fallback() }
    var p = CGPoint.zero, s = CGSize.zero
    guard AXValueGetValue(origin as! AXValue, .cgPoint, &p),
        AXValueGetValue(size as! AXValue, .cgSize, &s),
        s.width >= 320, s.width <= frame.width, s.height < 200,
        let primary = NSScreen.screens.first
    else { return fallback() }
    let bounds = NSRect(x: p.x, y: primary.frame.maxY - p.y - s.height, width: s.width, height: s.height).integral
    guard frame.contains(bounds) else { return fallback() }
    return alignDock(bounds, visibleBottom: screen.visibleFrame.minY)
}

// The Dock's accessibility list extends a few points above its glass.
func alignDock(_ bounds: NSRect, visibleBottom: CGFloat) -> NSRect {
    let offset = visibleBottom - bounds.maxY
    return abs(offset) <= 8 ? bounds.offsetBy(dx: 0, dy: offset) : bounds
}

let meadowCorner: CGFloat = 7

func meadowFrame(_ dock: NSRect) -> NSRect {
    // The flat glass starts about a third of the Dock height in, one point below the reserved area.
    let inset = max(0, min((dock.height / 3).rounded() - meadowCorner, floor((dock.width - 320) / 2)))
    let top = dock.height > 20 ? dock.maxY - 1 : dock.maxY
    return NSRect(x: dock.minX + inset, y: top, width: dock.width - 2 * inset, height: sceneSize.height)
}
