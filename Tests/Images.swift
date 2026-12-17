import AppKit

func png(_ width: Int, _ height: Int, _ path: String, _ paint: (CGContext) -> Void) {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    )!
    NSGraphicsContext.saveGraphicsState()
    let c = NSGraphicsContext(bitmapImageRep: rep)!.cgContext
    NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: true)
    c.clear(CGRect(x: 0, y: 0, width: width, height: height))
    c.translateBy(x: 0, y: CGFloat(height))
    c.scaleBy(x: 1, y: -1)
    paint(c)
    NSGraphicsContext.restoreGraphicsState()
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}

func generateIcon() {
    for s in [16, 32, 128, 256, 512] {
        for factor in [1, 2] {
            let px = s * factor, suffix = factor == 1 ? "" : "@2x"
            png(px, px, ".build/Dakota.iconset/icon_\(s)x\(s)\(suffix).png") { c in
                c.scaleBy(x: CGFloat(px) / 40, y: CGFloat(px) / 40)
                let badge = NSBezierPath(roundedRect: NSRect(x: 3, y: 3, width: 34, height: 34), xRadius: 8, yRadius: 8)
                badge.addClip()
                let a = Art(c: c)
                a.gradient(3, 37, [(0x164451, 1), (0x69a699, 1), (0xffd689, 1)])
                a.oval(22, 6, 10, 10, 0xffedaf)
                a.shape(0x346065, 2, 22, 9, 13, 20, 24, 31, 12, 38, 20, 38, 38, 2, 38)
                a.shape(0xeef3dd, 26, 18, 31, 12, 36, 18, 31, 15, 30, 17, 30, 15)
                a.shape(0x163b40, 2, 27, 8, 24, 28, 28, 38, 21, 38, 38, 2, 38)
                a.shape(0xe55831, 12, 29, 29, 29, 25, 37, 14, 37)
                a.shape(0xff9851, 13, 31, 28, 30, 25, 32, 18, 34)
                c.setShouldAntialias(false)
                c.translateBy(x: 20, y: 7)
                c.interpolationQuality = .none
                Portrait.dakota.draw(c, blink: false)
            }
        }
    }
}
