// Draws the FloatNotes app icon. Usage: swift scripts/make-icon.swift out.png
import AppKit

let size: CGFloat = 1024
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let ctx = NSGraphicsContext.current!.cgContext

func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor {
    NSColor(deviceRed: r / 255, green: g / 255, blue: b / 255, alpha: a)
}

// The note itself is the icon: a yellow tile on the standard macOS icon grid.
let tile = NSRect(x: 100, y: 100, width: 824, height: 824)
let tilePath = NSBezierPath(roundedRect: tile, xRadius: 186, yRadius: 186)
NSGradient(starting: color(255, 226, 92), ending: color(255, 178, 16))!.draw(in: tilePath, angle: -90)

// Two thick lines of text.
func line(_ y: CGFloat, _ width: CGFloat) {
    let rect = NSRect(x: 270, y: y, width: width, height: 84)
    color(64, 40, 150).setFill()
    NSBezierPath(roundedRect: rect, xRadius: 42, yRadius: 42).fill()
}
line(540, 484)
line(376, 310)

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon.png"
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
