// Renders the 1024x1024 promotional image of the in-app purchase "CookPlanner Pro"
// (App Store Connect → In-App Purchases → App Store Promotion). Usage:
// swift scripts/cookplanner/make-pro-promo-image.swift docs/cookplanner/appstore/1.0/pro-werbebild-1024.png
import AppKit
let size = 1024.0
let cg = CGContext(data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(cgContext: cg, flipped: false)
// Warm background gradient like the app theme (the same colours as BakePlanner's image)
let bg = NSGradient(starting: NSColor(red: 0.98, green: 0.93, blue: 0.82, alpha: 1), ending: NSColor(red: 0.93, green: 0.80, blue: 0.62, alpha: 1))!
bg.draw(in: NSRect(x: 0, y: 0, width: size, height: size), angle: -90)
// Seal badge
let config = NSImage.SymbolConfiguration(pointSize: 560, weight: .regular)
    .applying(.init(paletteColors: [NSColor(red: 0.49, green: 0.29, blue: 0.14, alpha: 1)]))
let seal = NSImage(systemSymbolName: "seal.fill", accessibilityDescription: nil)!.withSymbolConfiguration(config)!
let s = seal.size
let sealRect = NSRect(x: (size - s.width) / 2, y: (size - s.height) / 2 + 40, width: s.width, height: s.height)
seal.draw(in: sealRect)
// "PRO" on the seal
func draw(_ text: String, font: NSFont, color: NSColor, centerY: Double, kern: Double = 0) {
    let p = NSMutableParagraphStyle(); p.alignment = .center
    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color, .paragraphStyle: p, .kern: kern]
    let str = NSAttributedString(string: text, attributes: attrs)
    let h = str.size().height
    str.draw(in: NSRect(x: 0, y: centerY - h / 2, width: size, height: h))
}
let rounded = { (sz: Double, w: NSFont.Weight) -> NSFont in
    let f = NSFont.systemFont(ofSize: sz, weight: w)
    return NSFont(descriptor: f.fontDescriptor.withDesign(.rounded)!, size: sz)!
}
draw("PRO", font: rounded(190, .heavy), color: NSColor(red: 0.98, green: 0.93, blue: 0.82, alpha: 1), centerY: sealRect.midY, kern: 6)
draw("CookPlanner", font: rounded(96, .bold), color: NSColor(red: 0.35, green: 0.20, blue: 0.08, alpha: 1), centerY: 120)
NSGraphicsContext.restoreGraphicsState()
let rep = NSBitmapImageRep(cgImage: cg.makeImage()!)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
