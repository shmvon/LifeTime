// Draws LifeTime's app icon and writes Resources/AppIcon.icns.
// Run from the repository root:  swift scripts/make_icon.swift
// Needs: macOS with AppKit, iconutil (both standard). No other inputs.
import AppKit

let root = FileManager.default.currentDirectoryPath
let iconset = "\(root)/Resources/AppIcon.iconset"
let icns = "\(root)/Resources/AppIcon.icns"

/// One square icon at `px` pixels: a rounded square with a blue-teal gradient
/// and a white hourglass, inside the standard macOS icon margins.
func render(_ px: Int) -> Data? {
    guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
                                     bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                     isPlanar: false, colorSpaceName: .deviceRGB,
                                     bytesPerRow: 0, bitsPerPixel: 0) else { return nil }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = CGFloat(px)
    let inset = s * 100 / 1024                       // Apple's grid: 824 pt body on 1024 canvas
    let body = NSRect(x: inset, y: inset, width: s - 2 * inset, height: s - 2 * inset)
    let shape = NSBezierPath(roundedRect: body, xRadius: body.width * 0.225, yRadius: body.width * 0.225)
    NSGradient(starting: NSColor(srgbRed: 0.27, green: 0.45, blue: 0.93, alpha: 1),
               ending: NSColor(srgbRed: 0.18, green: 0.72, blue: 0.70, alpha: 1))?.draw(in: shape, angle: -90)

    let config = NSImage.SymbolConfiguration(pointSize: body.width * 0.62, weight: .semibold)
        .applying(.init(paletteColors: [.white]))
    if let symbol = NSImage(systemSymbolName: "hourglass", accessibilityDescription: nil)?
        .withSymbolConfiguration(config) {
        let size = symbol.size
        symbol.draw(in: NSRect(x: body.midX - size.width / 2, y: body.midY - size.height / 2,
                               width: size.width, height: size.height))
    }
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])
}

do {
    try? FileManager.default.removeItem(atPath: iconset)
    try FileManager.default.createDirectory(atPath: iconset, withIntermediateDirectories: true)
    for base in [16, 32, 128, 256, 512] {
        for scale in [1, 2] {
            let name = scale == 1 ? "icon_\(base)x\(base).png" : "icon_\(base)x\(base)@2x.png"
            guard let png = render(base * scale) else { throw NSError(domain: "icon", code: 1) }
            try png.write(to: URL(fileURLWithPath: "\(iconset)/\(name)"))
        }
    }
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
    p.arguments = ["-c", "icns", iconset, "-o", icns]
    try p.run(); p.waitUntilExit()
    try FileManager.default.removeItem(atPath: iconset)
    guard p.terminationStatus == 0 else { throw NSError(domain: "iconutil", code: Int(p.terminationStatus)) }
    print("Wrote \(icns)")
} catch {
    print("Icon generation failed: \(error)")
    exit(1)
}
