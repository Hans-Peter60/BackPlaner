#!/usr/bin/env swift
//
// careplanner-backdrop.swift
//
// Renders CarePlanner's soft background picture, the counterpart of
// BakePlanner's bakery and CookPlanner's kitchen: a sunny workbench for
// stirring cosmetics — a window on the left, a shelf of amber and frosted
// bottles on the right, and on the wooden table a vase of lavender,
// porcelain jars of cream, a beaker in a water bath and dropper bottles.
// The dark variant shows the same bench in the evening under a warm lamp.
//
// The scene is drawn, not photographed, and blurred here already (the
// apps blur it once more on iOS, Android shows it as it is), so only
// shapes, light and colour remain. 1536 × 1024 like the other backdrops;
// the busy part sits at about 60 % of the width (focal point for the crop).
//
//   swift scripts/careplanner/careplanner-backdrop.swift [target-folder]
//
// Writes care-backdrop.jpg and care-backdrop-dark.jpg into
// CarePlanner/CarePlanner/Assets.xcassets/CareBackdrop.imageset by default.
// Needs only macOS.
//

import AppKit
import CoreImage
import Foundation

let width = 1536, height = 1024
let root = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
let folder = CommandLine.arguments.count > 1
    ? URL(fileURLWithPath: CommandLine.arguments[1])
    : root.appendingPathComponent("CarePlanner/CarePlanner/Assets.xcassets/CareBackdrop.imageset")

func fail(_ message: String) -> Never {
    FileHandle.standardError.write((message + "\n").data(using: .utf8)!)
    exit(1)
}

let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!

func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: sRGB, components: [r, g, b, a])!
}

func gradient(_ stops: [(CGFloat, CGColor)]) -> CGGradient {
    CGGradient(colorsSpace: sRGB, colors: stops.map(\.1) as CFArray, locations: stops.map(\.0))!
}

/// The light of one variant: daylight or a lamp in the evening.
struct Light {
    let dark: Bool
    /// Multiplies every surface colour: 1 by day, lower in the evening.
    let level: CGFloat
    /// Tint added to surfaces: the warm cast of sun or lamp.
    let warmth: (CGFloat, CGFloat, CGFloat)

    func shade(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
        color(min(1, r * level * warmth.0), min(1, g * level * warmth.1), min(1, b * level * warmth.2), a)
    }
}

/// Seeded random numbers, so both variants and every run place the same
/// bokeh and wood grain.
struct Seeded {
    var state: UInt64
    mutating func next() -> CGFloat {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return CGFloat((state >> 33) & 0xFFFFFF) / CGFloat(0xFFFFFF)
    }
}

func render(_ light: Light) -> CGImage {
    guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: sRGB, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
    else { fail("Cannot create a drawing context") }
    let w = CGFloat(width), h = CGFloat(height)
    func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * w, y: y * h) }
    func r(_ x: CGFloat, _ y: CGFloat, _ rw: CGFloat, _ rh: CGFloat) -> CGRect { CGRect(x: x * w, y: y * h, width: rw * w, height: rh * h) }

    func fill(_ path: CGPath, _ stops: [(CGFloat, CGColor)], from: CGPoint, to: CGPoint) {
        context.saveGState()
        context.addPath(path)
        context.clip()
        context.drawLinearGradient(gradient(stops), start: from, end: to, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        context.restoreGState()
    }
    func glow(_ center: CGPoint, _ radius: CGFloat, _ c: CGColor, _ alpha: CGFloat) {
        context.drawRadialGradient(gradient([(0, c.copy(alpha: alpha)!), (1, c.copy(alpha: 0)!)]),
                                   startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [])
    }

    // MARK: Wall

    context.drawLinearGradient(gradient([(0, light.shade(0.93, 0.86, 0.76)), (1, light.shade(0.98, 0.94, 0.87))]),
                               start: p(0, 0.3), end: p(0, 1), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])

    // MARK: Window, left

    let window = r(0.05, 0.36, 0.28, 0.60)
    if light.dark {
        context.saveGState(); context.clip(to: window)
        context.drawLinearGradient(gradient([(0, color(0.62, 0.40, 0.36)), (0.5, color(0.30, 0.28, 0.45)), (1, color(0.10, 0.12, 0.26))]),
                                   start: CGPoint(x: 0, y: window.minY), end: CGPoint(x: 0, y: window.maxY), options: [])
        context.restoreGState()
    } else {
        context.saveGState(); context.clip(to: window)
        context.drawLinearGradient(gradient([(0, color(1.0, 0.97, 0.86)), (1, color(0.96, 0.98, 1.0))]),
                                   start: CGPoint(x: 0, y: window.minY), end: CGPoint(x: 0, y: window.maxY), options: [])
        // Garden green through the lower panes.
        for index in 0..<7 {
            let x = 0.06 + CGFloat(index) * 0.04
            context.addEllipse(in: r(x, 0.34, 0.07, 0.16 + CGFloat(index % 3) * 0.03))
            context.setFillColor(color(0.55, 0.70, 0.40, 0.55))
            context.fillPath()
        }
        context.restoreGState()
    }
    // Frame and mullions.
    context.setStrokeColor(light.shade(0.97, 0.95, 0.90))
    context.setLineWidth(w * 0.012)
    context.stroke(window)
    context.setLineWidth(w * 0.008)
    context.move(to: CGPoint(x: window.midX, y: window.minY)); context.addLine(to: CGPoint(x: window.midX, y: window.maxY))
    context.move(to: CGPoint(x: window.minX, y: window.minY + window.height * 0.55)); context.addLine(to: CGPoint(x: window.maxX, y: window.minY + window.height * 0.55))
    context.strokePath()
    if !light.dark {
        // Sunlight blooming into the room and falling across the wall.
        glow(p(0.20, 0.66), w * 0.42, color(1.0, 0.92, 0.70), 0.75)
        context.saveGState()
        let beam = CGMutablePath()
        beam.move(to: p(0.33, 0.90)); beam.addLine(to: p(0.70, 0.34)); beam.addLine(to: p(0.86, 0.34)); beam.addLine(to: p(0.33, 0.40))
        beam.closeSubpath()
        context.addPath(beam); context.setFillColor(color(1.0, 0.90, 0.62, 0.18)); context.fillPath()
        context.restoreGState()
    }

    // MARK: Shelf, right, with bottles

    let shelfY: CGFloat = 0.70
    context.setFillColor(light.shade(0.62, 0.42, 0.26))
    context.fill(r(0.56, shelfY - 0.025, 0.46, 0.028))
    context.setFillColor(light.shade(0.40, 0.25, 0.14))
    context.fill(r(0.56, shelfY - 0.035, 0.46, 0.010))

    func bottle(x: CGFloat, base: CGFloat, bodyWidth: CGFloat, bodyHeight: CGFloat, glass: (CGFloat, CGFloat, CGFloat), cap: (CGFloat, CGFloat, CGFloat), alpha: CGFloat = 1) {
        let body = CGPath(roundedRect: r(x - bodyWidth / 2, base, bodyWidth, bodyHeight), cornerWidth: bodyWidth * w * 0.25, cornerHeight: bodyWidth * w * 0.25, transform: nil)
        let neckRect = r(x - bodyWidth * 0.18, base + bodyHeight - 0.005, bodyWidth * 0.36, bodyHeight * 0.22)
        let capRect = r(x - bodyWidth * 0.26, base + bodyHeight + bodyHeight * 0.16, bodyWidth * 0.52, bodyHeight * 0.24)
        let lit = light.shade(glass.0 * 1.35, glass.1 * 1.35, glass.2 * 1.35, alpha)
        let mid = light.shade(glass.0, glass.1, glass.2, alpha)
        let deep = light.shade(glass.0 * 0.45, glass.1 * 0.45, glass.2 * 0.45, alpha)
        for path in [body, CGPath(rect: neckRect, transform: nil)] {
            fill(path, [(0, deep), (0.25, lit), (0.6, mid), (1, deep)],
                 from: p(x - bodyWidth / 2, 0), to: p(x + bodyWidth / 2, 0))
        }
        fill(CGPath(roundedRect: capRect, cornerWidth: 4, cornerHeight: 4, transform: nil),
             [(0, light.shade(cap.0 * 0.6, cap.1 * 0.6, cap.2 * 0.6)), (0.3, light.shade(cap.0, cap.1, cap.2)), (1, light.shade(cap.0 * 0.5, cap.1 * 0.5, cap.2 * 0.5))],
             from: CGPoint(x: capRect.minX, y: 0), to: CGPoint(x: capRect.maxX, y: 0))
        // A cream label and a glint on the glass.
        context.setFillColor(light.shade(0.97, 0.94, 0.88, 0.9 * alpha))
        context.fill(r(x - bodyWidth * 0.36, base + bodyHeight * 0.25, bodyWidth * 0.72, bodyHeight * 0.38))
        context.setFillColor(color(1, 1, 1, 0.45 * alpha))
        context.fill(r(x - bodyWidth * 0.40, base + bodyHeight * 0.08, bodyWidth * 0.07, bodyHeight * 0.80))
    }
    let amber = (CGFloat(0.62), CGFloat(0.30), CGFloat(0.06))
    let frosted = (CGFloat(0.82), CGFloat(0.84), CGFloat(0.84))
    let green = (CGFloat(0.30), CGFloat(0.46), CGFloat(0.30))
    let black = (CGFloat(0.20), CGFloat(0.18), CGFloat(0.17))
    let white = (CGFloat(0.96), CGFloat(0.94), CGFloat(0.90))
    for (index, item) in [(0.61, amber, 0.040, 0.10), (0.66, frosted, 0.050, 0.08), (0.715, amber, 0.034, 0.12), (0.76, green, 0.044, 0.09),
                          (0.81, amber, 0.038, 0.07), (0.86, frosted, 0.056, 0.11), (0.92, amber, 0.040, 0.09), (0.97, green, 0.036, 0.12)].enumerated() {
        bottle(x: item.0, base: shelfY, bodyWidth: item.2, bodyHeight: item.3, glass: item.1, cap: index % 2 == 0 ? black : white)
    }

    // MARK: Table

    let tableTop: CGFloat = 0.30
    context.drawLinearGradient(gradient([(0, light.shade(0.46, 0.30, 0.18)), (0.8, light.shade(0.70, 0.50, 0.32)), (1, light.shade(0.78, 0.58, 0.38))]),
                               start: p(0, 0), end: p(0, tableTop), options: [])
    var random = Seeded(state: 1203)
    context.setLineWidth(2)
    for _ in 0..<70 {
        let y = random.next() * tableTop
        context.setStrokeColor(light.shade(0.36, 0.22, 0.12, 0.25 + random.next() * 0.25))
        context.move(to: p(0, y))
        context.addCurve(to: p(1, y + (random.next() - 0.5) * 0.02),
                         control1: p(0.33, y + (random.next() - 0.5) * 0.03), control2: p(0.66, y + (random.next() - 0.5) * 0.03))
        context.strokePath()
    }
    context.setFillColor(light.shade(0.86, 0.68, 0.48))
    context.fill(r(0, tableTop - 0.008, 1, 0.012))
    if !light.dark {
        glow(p(0.40, 0.22), w * 0.35, color(1.0, 0.88, 0.60), 0.35)
    }

    /// A soft contact shadow under an object standing on the table.
    func contactShadow(_ x: CGFloat, _ halfWidth: CGFloat, _ y: CGFloat = 0.16) {
        context.addEllipse(in: r(x - halfWidth * 1.1, y - 0.02, halfWidth * 2.4, 0.04))
        context.setFillColor(color(0.18, 0.10, 0.05, 0.35))
        context.fillPath()
    }

    // MARK: Lavender in a glass vase

    contactShadow(0.20, 0.05)
    let vase = CGPath(roundedRect: r(0.16, 0.15, 0.08, 0.17), cornerWidth: 0.03 * w, cornerHeight: 0.03 * w, transform: nil)
    var stems = Seeded(state: 77)
    for index in 0..<14 {
        let spread = (CGFloat(index) - 6.5) / 6.5
        let tip = p(0.20 + spread * 0.10, 0.52 + stems.next() * 0.12 - abs(spread) * 0.05)
        context.setStrokeColor(light.shade(0.40, 0.52, 0.30))
        context.setLineWidth(3)
        context.move(to: p(0.20 + spread * 0.015, 0.25)); context.addQuadCurve(to: tip, control: p(0.20 + spread * 0.04, 0.40)); context.strokePath()
        for bud in 0..<9 {
            let t = CGFloat(bud) / 9
            let at = CGPoint(x: tip.x - (tip.x - (0.20 + spread * 0.04) * w) * t * 0.35, y: tip.y - t * h * 0.09)
            context.addEllipse(in: CGRect(x: at.x - 6, y: at.y - 6, width: 12 - t * 4, height: 13 - t * 4))
            context.setFillColor(light.shade(0.56 + t * 0.1, 0.42, 0.80))
            context.fillPath()
        }
    }
    fill(vase, [(0, light.shade(0.78, 0.86, 0.86, 0.55)), (0.3, color(1, 1, 1, 0.65)), (1, light.shade(0.58, 0.70, 0.70, 0.55))],
         from: p(0.16, 0), to: p(0.24, 0))

    // MARK: Porcelain jars of cream

    func jar(_ x: CGFloat, _ halfWidth: CGFloat, _ bodyHeight: CGFloat, open: Bool) {
        contactShadow(x, halfWidth)
        let body = CGPath(roundedRect: r(x - halfWidth, 0.15, halfWidth * 2, bodyHeight), cornerWidth: 10, cornerHeight: 10, transform: nil)
        fill(body, [(0, light.shade(0.78, 0.72, 0.66)), (0.25, light.shade(1, 0.99, 0.97)), (0.7, light.shade(0.90, 0.85, 0.80)), (1, light.shade(0.66, 0.55, 0.46))],
             from: p(x - halfWidth, 0), to: p(x + halfWidth, 0))
        context.setFillColor(light.shade(0.85, 0.65, 0.30))
        context.fill(r(x - halfWidth, 0.15 + bodyHeight * 0.78, halfWidth * 2, 0.008))
        let rim = r(x - halfWidth, 0.15 + bodyHeight - 0.02, halfWidth * 2, 0.04)
        context.addEllipse(in: rim)
        context.setFillColor(light.shade(0.98, 0.96, 0.93))
        context.fillPath()
        if open {
            context.addEllipse(in: rim.insetBy(dx: halfWidth * w * 0.10, dy: 4))
            context.setFillColor(light.shade(1, 0.98, 0.95))
            context.fillPath()
            let swirl = CGMutablePath()
            swirl.move(to: CGPoint(x: rim.minX + halfWidth * w * 0.2, y: rim.midY))
            swirl.addQuadCurve(to: CGPoint(x: rim.midX, y: rim.maxY + h * 0.04), control: CGPoint(x: rim.minX + halfWidth * w * 0.3, y: rim.maxY + h * 0.03))
            swirl.addQuadCurve(to: CGPoint(x: rim.maxX - halfWidth * w * 0.2, y: rim.midY), control: CGPoint(x: rim.maxX - halfWidth * w * 0.3, y: rim.maxY + h * 0.03))
            swirl.closeSubpath()
            fill(swirl, [(0, light.shade(1, 1, 1)), (1, light.shade(0.88, 0.82, 0.76))], from: CGPoint(x: rim.minX, y: rim.maxY + h * 0.04), to: CGPoint(x: rim.maxX, y: rim.midY))
        } else {
            // A lid, gold-edged.
            let lid = CGPath(roundedRect: r(x - halfWidth * 1.03, 0.15 + bodyHeight - 0.01, halfWidth * 2.06, 0.035), cornerWidth: 8, cornerHeight: 8, transform: nil)
            fill(lid, [(0, light.shade(0.70, 0.52, 0.24)), (0.3, light.shade(1, 0.88, 0.55)), (1, light.shade(0.55, 0.36, 0.12))],
                 from: p(x - halfWidth, 0), to: p(x + halfWidth, 0))
        }
    }
    jar(0.40, 0.055, 0.09, open: false)
    jar(0.50, 0.070, 0.11, open: true)

    // MARK: Water bath with a beaker — the heart of the scene

    contactShadow(0.64, 0.085)
    let pot = CGPath(roundedRect: r(0.555, 0.15, 0.17, 0.12), cornerWidth: 14, cornerHeight: 14, transform: nil)
    fill(pot, [(0, light.shade(0.42, 0.42, 0.44)), (0.3, light.shade(0.92, 0.92, 0.94)), (0.6, light.shade(0.66, 0.66, 0.68)), (1, light.shade(0.32, 0.32, 0.34))],
         from: p(0.555, 0), to: p(0.725, 0))
    let beaker = CGPath(roundedRect: r(0.605, 0.21, 0.07, 0.17), cornerWidth: 8, cornerHeight: 8, transform: nil)
    fill(beaker, [(0, light.shade(0.80, 0.88, 0.90, 0.55)), (0.3, color(1, 1, 1, 0.75)), (1, light.shade(0.60, 0.72, 0.74, 0.55))],
         from: p(0.605, 0), to: p(0.675, 0))
    context.setFillColor(light.shade(0.98, 0.86, 0.50, 0.85))  // melted fat phase, golden
    context.fill(r(0.61, 0.27, 0.06, 0.06))
    context.setFillColor(light.shade(0.75, 0.75, 0.78))
    context.fill(r(0.545, 0.262, 0.19, 0.012))
    // Steam rising softly.
    for index in 0..<4 {
        glow(p(0.62 + CGFloat(index) * 0.02, 0.42 + CGFloat(index) * 0.05), w * 0.05, color(1, 1, 1), light.dark ? 0.12 : 0.25)
    }

    // MARK: Dropper bottles and a bowl

    for (index, x) in [0.76, 0.80, 0.835].enumerated() {
        contactShadow(x, 0.018)
        bottle(x: x, base: 0.15, bodyWidth: 0.034 + CGFloat(index % 2) * 0.006, bodyHeight: 0.075 + CGFloat(index) * 0.01,
               glass: amber, cap: white)
    }
    contactShadow(0.92, 0.07, 0.15)
    let bowl = CGMutablePath()
    bowl.move(to: p(0.85, 0.22))
    bowl.addQuadCurve(to: p(0.99, 0.22), control: p(0.92, 0.08))
    bowl.closeSubpath()
    fill(bowl, [(0, light.shade(0.70, 0.62, 0.54)), (0.3, light.shade(0.98, 0.96, 0.92)), (1, light.shade(0.62, 0.50, 0.40))],
         from: p(0.85, 0), to: p(0.99, 0))
    context.addEllipse(in: r(0.85, 0.205, 0.14, 0.03))
    context.setFillColor(light.shade(0.99, 0.95, 0.88))
    context.fillPath()

    // MARK: Lamp (evening) and bokeh

    if light.dark {
        glow(p(0.60, 0.95), w * 0.55, color(1.0, 0.70, 0.35), 0.55)
        glow(p(0.60, 0.30), w * 0.40, color(1.0, 0.62, 0.28), 0.35)
        context.setFillColor(color(0.16, 0.12, 0.10))
        let shade = CGMutablePath()
        shade.move(to: p(0.54, 0.86)); shade.addLine(to: p(0.66, 0.86)); shade.addLine(to: p(0.63, 0.96)); shade.addLine(to: p(0.57, 0.96)); shade.closeSubpath()
        context.addPath(shade); context.fillPath()
        context.fill(r(0.598, 0.96, 0.004, 0.05))
        glow(p(0.60, 0.85), w * 0.06, color(1.0, 0.86, 0.60), 0.95)
    }
    var bokeh = Seeded(state: 42)
    for _ in 0..<26 {
        let center = p(bokeh.next(), 0.30 + bokeh.next() * 0.65)
        let radius = w * (0.012 + bokeh.next() * 0.030)
        glow(center, radius, light.dark ? color(1.0, 0.75, 0.40) : color(1.0, 0.97, 0.85), (light.dark ? 0.08 : 0.18) + bokeh.next() * 0.15)
    }

    // A gentle vignette, darker in the evening.
    context.drawRadialGradient(gradient([(0, color(0, 0, 0, 0)), (1, color(0.10, 0.05, 0.02, light.dark ? 0.55 : 0.22))]),
                               startCenter: p(0.58, 0.5), startRadius: w * 0.30, endCenter: p(0.58, 0.5), endRadius: w * 0.85,
                               options: [.drawsAfterEndLocation])

    guard let image = context.makeImage() else { fail("Cannot render the backdrop") }
    return image
}

/// Blurs the drawing so that only shapes, light and colour remain; edges
/// are clamped so the borders do not fade to black.
func soften(_ image: CGImage, radius: Double) -> CGImage {
    let input = CIImage(cgImage: image)
    guard let blur = CIFilter(name: "CIGaussianBlur") else { fail("No Gaussian blur") }
    blur.setValue(input.clampedToExtent(), forKey: kCIInputImageKey)
    blur.setValue(radius, forKey: kCIInputRadiusKey)
    guard let output = blur.outputImage?.cropped(to: input.extent),
          let result = CIContext().createCGImage(output, from: input.extent, format: .RGBA8, colorSpace: sRGB)
    else { fail("Cannot blur the backdrop") }
    return result
}

func write(_ image: CGImage, _ name: String) {
    let bitmap = NSBitmapImageRep(cgImage: image)
    guard let jpeg = bitmap.representation(using: .jpeg, properties: [.compressionFactor: 0.82]) else { fail("Cannot encode \(name)") }
    let url = folder.appendingPathComponent(name)
    do {
        try jpeg.write(to: url)
        print("Wrote \(url.path)")
    } catch {
        fail("Cannot write \(url.path): \(error)")
    }
}

write(soften(render(Light(dark: false, level: 1.0, warmth: (1.0, 0.98, 0.94))), radius: 9), "care-backdrop.jpg")
write(soften(render(Light(dark: true, level: 0.42, warmth: (1.15, 0.92, 0.72))), radius: 9), "care-backdrop-dark.jpg")
