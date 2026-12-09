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

// Background tile, on the standard macOS icon grid.
let tile = NSRect(x: 100, y: 100, width: 824, height: 824)
let tilePath = NSBezierPath(roundedRect: tile, xRadius: 186, yRadius: 186)
NSGradient(starting: color(124, 92, 255), ending: color(58, 36, 170))!.draw(in: tilePath, angle: -90)

// One big yellow note, tilted so it reads as floating above the tile.
ctx.saveGState()
tilePath.addClip()
ctx.translateBy(x: 512, y: 500)
ctx.rotate(by: 8 * .pi / 180)
let card = NSRect(x: -250, y: -250, width: 500, height: 500)
let cardPath = NSBezierPath(roundedRect: card, xRadius: 96, yRadius: 96)

ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -36), blur: 70, color: color(20, 8, 80, 0.55).cgColor)
color(255, 205, 40).setFill()
cardPath.fill()
ctx.restoreGState()
NSGradient(starting: color(255, 226, 92), ending: color(255, 184, 20))!.draw(in: cardPath, angle: -90)

// Two thick lines of text.
func line(_ y: CGFloat, _ width: CGFloat) {
    let rect = NSRect(x: card.minX + 96, y: y, width: width, height: 52)
    color(64, 40, 150).setFill()
    NSBezierPath(roundedRect: rect, xRadius: 26, yRadius: 26).fill()
}
line(40, 308)
line(-70, 200)
ctx.restoreGState()

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon.png"
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
