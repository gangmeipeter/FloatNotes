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
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 24, color: color(0, 0, 0, 0.35).cgColor)
color(30, 30, 32).setFill()
tilePath.fill()
ctx.restoreGState()
NSGradient(starting: color(58, 60, 68), ending: color(22, 22, 25))!.draw(in: tilePath, angle: -90)

// The note card, tilted a little so it reads as floating.
ctx.saveGState()
ctx.translateBy(x: 512, y: 512)
ctx.rotate(by: 6 * .pi / 180)
let card = NSRect(x: -270, y: -250, width: 540, height: 500)
let cardPath = NSBezierPath(roundedRect: card, xRadius: 64, yRadius: 64)

ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -26), blur: 60, color: color(0, 0, 0, 0.6).cgColor)
color(36, 36, 39).setFill()
cardPath.fill()
ctx.restoreGState()

// Yellow strip across the top of the card.
ctx.saveGState()
cardPath.addClip()
let strip = NSRect(x: card.minX, y: card.maxY - 120, width: card.width, height: 120)
NSGradient(starting: color(255, 208, 40), ending: color(226, 150, 12))!.draw(in: strip, angle: -90)
ctx.restoreGState()

// Lines of text.
func line(_ y: CGFloat, _ width: CGFloat, _ height: CGFloat, _ alpha: CGFloat) {
    let rect = NSRect(x: card.minX + 60, y: y, width: width, height: height)
    color(255, 255, 255, alpha).setFill()
    NSBezierPath(roundedRect: rect, xRadius: height / 2, yRadius: height / 2).fill()
}
line(card.maxY - 215, 250, 38, 0.92)
line(card.maxY - 295, 400, 26, 0.45)
line(card.maxY - 355, 330, 26, 0.45)
line(card.maxY - 415, 370, 26, 0.45)

color(255, 255, 255, 0.10).setStroke()
cardPath.lineWidth = 3
cardPath.stroke()
ctx.restoreGState()

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon.png"
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
