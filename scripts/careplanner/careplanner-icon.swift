#!/usr/bin/env swift
//
// careplanner-icon.swift
//
// Renders CarePlanner's app icon (1024 × 1024, no alpha) in the family look
// of BakePlanner's and CookPlanner's: a warm orange glow fading to black, a
// lit hero object in the middle — an open porcelain jar of cream with a soft
// swirl and a sprig of lavender behind it — and a tilted, glossy badge at the
// lower right, here an amber dropper bottle where BakePlanner carries its
// calendar and CookPlanner its stopwatch. Light comes from the upper left;
// every shape has its shadow.
//
//   swift scripts/careplanner/careplanner-icon.swift [target.png]
//
// Writes CarePlanner/CarePlanner/Assets.xcassets/AppIcon.appiconset/icon.png
// by default. Needs only macOS.
//

import AppKit
import Foundation

let size = 1024
let root = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
let target = CommandLine.arguments.count > 1
    ? URL(fileURLWithPath: CommandLine.arguments[1])
    : root.appendingPathComponent("CarePlanner/CarePlanner/Assets.xcassets/AppIcon.appiconset/icon.png")

func fail(_ message: String) -> Never {
    FileHandle.standardError.write((message + "\n").data(using: .utf8)!)
    exit(1)
}

func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [r, g, b, a])!
}

func gradient(_ stops: [(CGFloat, CGColor)]) -> CGGradient {
    CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!,
               colors: stops.map(\.1) as CFArray, locations: stops.map(\.0))!
}

guard let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                              space: CGColorSpace(name: CGColorSpace.sRGB)!,
                              bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
else { fail("Cannot create a drawing context") }
context.interpolationQuality = .high
context.setAllowsAntialiasing(true)
context.setShouldAntialias(true)

let s = CGFloat(size)

/// An ellipse centred at `c` with radii `rx`, `ry`.
func ellipse(_ c: CGPoint, _ rx: CGFloat, _ ry: CGFloat) -> CGRect {
    CGRect(x: c.x - rx, y: c.y - ry, width: rx * 2, height: ry * 2)
}

/// Fills `path` with a linear gradient, clipped to the path.
func fill(_ path: CGPath, _ stops: [(CGFloat, CGColor)], from: CGPoint, to: CGPoint) {
    context.saveGState()
    context.addPath(path)
    context.clip()
    context.drawLinearGradient(gradient(stops), start: from, end: to,
                               options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    context.restoreGState()
}

// MARK: Background — the glow

context.setFillColor(color(0, 0, 0))
context.fill(CGRect(x: 0, y: 0, width: s, height: s))
context.drawRadialGradient(
    // The same glow as BakePlanner and CookPlanner: bright around the motif, black at the corners.
    gradient([(0.0, color(1.00, 0.68, 0.24)), (0.30, color(0.99, 0.48, 0.07)),
              (0.52, color(0.72, 0.22, 0.01)), (0.72, color(0.16, 0.035, 0.0)), (1.0, color(0, 0, 0))]),
    startCenter: CGPoint(x: s * 0.48, y: s * 0.54), startRadius: 0,
    endCenter: CGPoint(x: s * 0.48, y: s * 0.54), endRadius: s * 0.66,
    options: [.drawsAfterEndLocation])

// MARK: Lavender, behind the jar

/// One sprig: a gently curved stem and small purple buds, set in pairs
/// that grow smaller towards the tip.
func lavender(from base: CGPoint, bend: CGPoint, to tip: CGPoint) {
    func point(_ t: CGFloat) -> CGPoint {
        let u = 1 - t
        return CGPoint(x: u * u * base.x + 2 * u * t * bend.x + t * t * tip.x,
                       y: u * u * base.y + 2 * u * t * bend.y + t * t * tip.y)
    }
    context.saveGState()
    context.setShadow(offset: CGSize(width: s * 0.006, height: -s * 0.010), blur: s * 0.016, color: color(0, 0, 0, 0.55))
    context.setLineCap(.round)
    context.setLineWidth(s * 0.007)
    context.setStrokeColor(color(0.36, 0.48, 0.26))
    context.move(to: base); context.addQuadCurve(to: tip, control: bend); context.strokePath()
    for step in 0..<11 {
        let t = 0.46 + CGFloat(step) * 0.054
        let here = point(t), ahead = point(min(t + 0.01, 1))
        let angle = atan2(ahead.y - here.y, ahead.x - here.x)
        let grow = 1.15 - t * 0.55
        for side: CGFloat in [-1, 1] {
            context.saveGState()
            context.translateBy(x: here.x, y: here.y)
            context.rotate(by: angle + side * 0.75)
            let bud = CGRect(x: s * 0.002, y: -s * 0.008 * grow, width: s * 0.026 * grow, height: s * 0.016 * grow)
            context.addEllipse(in: bud)
            context.clip()
            context.drawLinearGradient(gradient([(0.0, color(0.76, 0.64, 0.95)), (1.0, color(0.38, 0.24, 0.62))]),
                                       start: CGPoint(x: 0, y: bud.maxY), end: CGPoint(x: 0, y: bud.minY), options: [])
            context.restoreGState()
        }
    }
    context.addEllipse(in: ellipse(point(1), s * 0.007, s * 0.009))
    context.setFillColor(color(0.62, 0.48, 0.86))
    context.fillPath()
    context.restoreGState()
}
lavender(from: CGPoint(x: s * 0.27, y: s * 0.40), bend: CGPoint(x: s * 0.20, y: s * 0.62), to: CGPoint(x: s * 0.16, y: s * 0.80))
lavender(from: CGPoint(x: s * 0.30, y: s * 0.40), bend: CGPoint(x: s * 0.27, y: s * 0.66), to: CGPoint(x: s * 0.27, y: s * 0.86))
lavender(from: CGPoint(x: s * 0.33, y: s * 0.40), bend: CGPoint(x: s * 0.35, y: s * 0.60), to: CGPoint(x: s * 0.39, y: s * 0.79))

// MARK: The jar

let cx = s * 0.42
let bottom = s * 0.27, top = s * 0.52
let halfWidth = s * 0.225
let tilt = s * 0.070  // vertical radius of the rim ellipse: we look at it from slightly above

let body = CGMutablePath()
body.move(to: CGPoint(x: cx - halfWidth, y: top))
body.addLine(to: CGPoint(x: cx - halfWidth, y: bottom))
body.addArc(center: .zero, radius: halfWidth, startAngle: .pi, endAngle: .pi * 2, clockwise: false,
            transform: CGAffineTransform(translationX: cx, y: bottom).scaledBy(x: 1, y: tilt / halfWidth))
body.addLine(to: CGPoint(x: cx + halfWidth, y: top))
body.closeSubpath()

// Its shadow on the glow, then the porcelain lit from the left like a cylinder.
context.saveGState()
context.setShadow(offset: CGSize(width: s * 0.018, height: -s * 0.032), blur: s * 0.06, color: color(0, 0, 0, 0.7))
context.addPath(body)
context.setFillColor(color(0.85, 0.80, 0.74))
context.fillPath()
context.restoreGState()
fill(body, [(0.0, color(0.80, 0.74, 0.68)), (0.18, color(1.0, 0.99, 0.97)), (0.45, color(0.96, 0.93, 0.89)),
            (0.85, color(0.80, 0.66, 0.54)), (1.0, color(0.66, 0.46, 0.30))],
     from: CGPoint(x: cx - halfWidth, y: 0), to: CGPoint(x: cx + halfWidth, y: 0))
// The glow warms the lower right of the jar.
context.saveGState()
context.addPath(body)
context.clip()
context.drawRadialGradient(gradient([(0.0, color(1.0, 0.55, 0.15, 0.35)), (1.0, color(1.0, 0.55, 0.15, 0))]),
                           startCenter: CGPoint(x: cx + halfWidth * 0.8, y: bottom), startRadius: 0,
                           endCenter: CGPoint(x: cx + halfWidth * 0.8, y: bottom), endRadius: s * 0.22, options: [])
context.restoreGState()

// A gold band below the rim.
func band(_ y: CGFloat, width: CGFloat) {
    let arc = CGMutablePath()
    arc.addArc(center: .zero, radius: halfWidth, startAngle: .pi, endAngle: .pi * 2, clockwise: false,
               transform: CGAffineTransform(translationX: cx, y: y).scaledBy(x: 1, y: tilt / halfWidth))
    context.saveGState()
    context.addPath(body)
    context.clip()
    context.setLineWidth(width)
    context.addPath(arc)
    context.replacePathWithStrokedPath()
    context.clip()
    context.drawLinearGradient(gradient([(0.0, color(0.62, 0.42, 0.14)), (0.2, color(1.0, 0.90, 0.55)),
                                         (0.55, color(0.85, 0.62, 0.22)), (1.0, color(0.45, 0.26, 0.06))]),
                               start: CGPoint(x: cx - halfWidth, y: 0), end: CGPoint(x: cx + halfWidth, y: 0), options: [])
    context.restoreGState()
}
band(top - s * 0.045, width: s * 0.020)

// The rim: a lit porcelain ellipse, the opening inside it a little deeper.
let rim = CGPath(ellipseIn: ellipse(CGPoint(x: cx, y: top), halfWidth, tilt), transform: nil)
fill(rim, [(0.0, color(1, 1, 1)), (1.0, color(0.82, 0.72, 0.62))],
     from: CGPoint(x: cx - halfWidth, y: top + tilt), to: CGPoint(x: cx + halfWidth, y: top - tilt))
let opening = CGPath(ellipseIn: ellipse(CGPoint(x: cx, y: top - s * 0.004), halfWidth * 0.88, tilt * 0.80), transform: nil)
fill(opening, [(0.0, color(0.86, 0.82, 0.78)), (1.0, color(0.99, 0.97, 0.94))],
     from: CGPoint(x: cx, y: top + tilt), to: CGPoint(x: cx, y: top - tilt))

// MARK: The cream — a soft swirl rising out of the jar

let swirl = CGMutablePath()
let foot = top - s * 0.010
swirl.move(to: CGPoint(x: cx - halfWidth * 0.84, y: foot))
swirl.addCurve(to: CGPoint(x: cx - s * 0.04, y: top + s * 0.105),
               control1: CGPoint(x: cx - halfWidth * 0.86, y: top + s * 0.07),
               control2: CGPoint(x: cx - s * 0.13, y: top + s * 0.09))
swirl.addCurve(to: CGPoint(x: cx + s * 0.075, y: top + s * 0.205),
               control1: CGPoint(x: cx + s * 0.02, y: top + s * 0.13),
               control2: CGPoint(x: cx + s * 0.01, y: top + s * 0.19))
// The tip curls over to the right and back into the swirl.
swirl.addCurve(to: CGPoint(x: cx + s * 0.065, y: top + s * 0.125),
               control1: CGPoint(x: cx + s * 0.085, y: top + s * 0.17),
               control2: CGPoint(x: cx + s * 0.06, y: top + s * 0.15))
swirl.addCurve(to: CGPoint(x: cx + halfWidth * 0.84, y: foot),
               control1: CGPoint(x: cx + s * 0.16, y: top + s * 0.09),
               control2: CGPoint(x: cx + halfWidth * 0.86, y: top + s * 0.05))
swirl.addArc(center: .zero, radius: halfWidth * 0.84, startAngle: 0, endAngle: -.pi, clockwise: true,
             transform: CGAffineTransform(translationX: cx, y: foot).scaledBy(x: 1, y: (tilt * 0.78) / (halfWidth * 0.84)))
swirl.closeSubpath()

context.saveGState()
context.setShadow(offset: CGSize(width: s * 0.006, height: -s * 0.010), blur: s * 0.018, color: color(0.35, 0.20, 0.08, 0.45))
context.addPath(swirl)
context.setFillColor(color(0.97, 0.94, 0.90))
context.fillPath()
context.restoreGState()
context.saveGState()
context.addPath(swirl)
context.clip()
let creamLight = CGPoint(x: cx - s * 0.06, y: top + s * 0.12)
context.drawRadialGradient(
    gradient([(0.0, color(1, 1, 1)), (0.45, color(0.99, 0.96, 0.93)), (1.0, color(0.86, 0.76, 0.68))]),
    startCenter: creamLight, startRadius: 0, endCenter: CGPoint(x: cx, y: top + s * 0.05), endRadius: s * 0.22,
    options: [.drawsAfterEndLocation])
// The grooves of the swirl: soft shaded arcs, each with a lit edge above it.
for (index, level) in [0.030, 0.068].enumerated() {
    let reach = halfWidth * (0.70 - CGFloat(index) * 0.25)
    let groove = CGMutablePath()
    groove.addArc(center: .zero, radius: reach, startAngle: .pi * 1.05, endAngle: .pi * 1.95, clockwise: false,
                  transform: CGAffineTransform(translationX: cx + s * 0.01, y: top + s * level).scaledBy(x: 1, y: 0.33))
    context.setLineCap(.round)
    context.setLineWidth(s * 0.012)
    context.setStrokeColor(color(0.72, 0.60, 0.52, 0.55))
    context.addPath(groove); context.strokePath()
    context.saveGState()
    context.translateBy(x: 0, y: s * 0.010)
    context.setLineWidth(s * 0.006)
    context.setStrokeColor(color(1, 1, 1, 0.8))
    context.addPath(groove); context.strokePath()
    context.restoreGState()
}
context.restoreGState()

// A specular glint on the porcelain at the upper left.
context.saveGState()
context.addPath(body)
context.clip()
let glint = CGPath(roundedRect: CGRect(x: cx - halfWidth * 0.80, y: bottom + s * 0.02, width: s * 0.030, height: top - bottom - s * 0.09),
                   cornerWidth: s * 0.015, cornerHeight: s * 0.015, transform: nil)
fill(glint, [(0.0, color(1, 1, 1, 0.0)), (0.5, color(1, 1, 1, 0.75)), (1.0, color(1, 1, 1, 0.0))],
     from: CGPoint(x: 0, y: bottom), to: CGPoint(x: 0, y: top))
context.restoreGState()

// MARK: The badge — an amber dropper bottle, tilted and lifted like the calendar

context.saveGState()
context.translateBy(x: s * 0.745, y: s * 0.255)
context.rotate(by: -0.20)
let bottleWidth = s * 0.195, bottleHeight = s * 0.205
let bottle = CGPath(roundedRect: CGRect(x: -bottleWidth / 2, y: -bottleHeight / 2, width: bottleWidth, height: bottleHeight),
                    cornerWidth: s * 0.040, cornerHeight: s * 0.040, transform: nil)
let k: CGFloat = 1.25  // neck, collar and teat grow with the bottle
let neck = CGRect(x: -s * 0.036 * k, y: bottleHeight / 2 - s * 0.012 * k, width: s * 0.072 * k, height: s * 0.030 * k)
let collar = CGPath(roundedRect: CGRect(x: -s * 0.048 * k, y: bottleHeight / 2 + s * 0.012 * k, width: s * 0.096 * k, height: s * 0.040 * k),
                    cornerWidth: s * 0.010 * k, cornerHeight: s * 0.010 * k, transform: nil)
let bulb = CGPath(roundedRect: CGRect(x: -s * 0.034 * k, y: bottleHeight / 2 + s * 0.046 * k, width: s * 0.068 * k, height: s * 0.085 * k),
                  cornerWidth: s * 0.034 * k, cornerHeight: s * 0.034 * k, transform: nil)

// Shadow of the whole bottle on the glow.
context.saveGState()
context.setShadow(offset: CGSize(width: s * 0.012, height: -s * 0.024), blur: s * 0.045, color: color(0, 0, 0, 0.65))
context.beginTransparencyLayer(auxiliaryInfo: nil)
for path in [bottle, collar, bulb] { context.addPath(path) }
context.addRect(neck)
context.setFillColor(color(0.3, 0.12, 0.02))
context.fillPath()
context.endTransparencyLayer()
context.restoreGState()

// Amber glass, lit from the left.
fill(bottle, [(0.0, color(0.50, 0.20, 0.03)), (0.22, color(0.86, 0.46, 0.10)), (0.55, color(0.62, 0.27, 0.04)),
              (1.0, color(0.26, 0.09, 0.01))],
     from: CGPoint(x: -bottleWidth / 2, y: 0), to: CGPoint(x: bottleWidth / 2, y: 0))
fill(CGPath(rect: neck, transform: nil), [(0.0, color(0.55, 0.24, 0.04)), (1.0, color(0.28, 0.10, 0.01))],
     from: CGPoint(x: neck.minX, y: 0), to: CGPoint(x: neck.maxX, y: 0))
// Cream collar and teat, in the badge colour of the family.
let creamStops: [(CGFloat, CGColor)] = [(0.0, color(1.0, 0.99, 0.95)), (1.0, color(0.86, 0.76, 0.62))]
fill(collar, creamStops, from: CGPoint(x: -s * 0.048 * k, y: bottleHeight / 2 + s * 0.05 * k), to: CGPoint(x: s * 0.048 * k, y: bottleHeight / 2))
fill(bulb, creamStops, from: CGPoint(x: -s * 0.034 * k, y: bottleHeight / 2 + s * 0.13 * k), to: CGPoint(x: s * 0.034 * k, y: bottleHeight / 2 + s * 0.05 * k))
// The ridges of the collar.
context.setStrokeColor(color(0.70, 0.58, 0.44, 0.7))
context.setLineWidth(s * 0.003 * k)
for step in 1..<6 {
    let x = -s * 0.048 * k + CGFloat(step) * s * 0.016 * k
    context.move(to: CGPoint(x: x, y: bottleHeight / 2 + s * 0.017 * k))
    context.addLine(to: CGPoint(x: x, y: bottleHeight / 2 + s * 0.047 * k))
}
context.strokePath()

// The label: cream, with an orange drop.
let label = CGPath(roundedRect: CGRect(x: -bottleWidth * 0.40, y: -bottleHeight * 0.30, width: bottleWidth * 0.80, height: bottleHeight * 0.56),
                   cornerWidth: s * 0.012, cornerHeight: s * 0.012, transform: nil)
fill(label, creamStops, from: CGPoint(x: -bottleWidth * 0.4, y: bottleHeight * 0.26), to: CGPoint(x: bottleWidth * 0.4, y: -bottleHeight * 0.3))
let dropCenter = CGPoint(x: 0, y: -bottleHeight * 0.05)
let dropRadius = s * 0.038
let drop = CGMutablePath()
drop.move(to: CGPoint(x: dropCenter.x, y: dropCenter.y + dropRadius * 2.0))
drop.addCurve(to: CGPoint(x: dropCenter.x + dropRadius, y: dropCenter.y),
              control1: CGPoint(x: dropCenter.x + dropRadius * 0.35, y: dropCenter.y + dropRadius * 1.3),
              control2: CGPoint(x: dropCenter.x + dropRadius, y: dropCenter.y + dropRadius * 0.7))
drop.addArc(center: dropCenter, radius: dropRadius, startAngle: 0, endAngle: .pi, clockwise: true)
drop.addCurve(to: CGPoint(x: dropCenter.x, y: dropCenter.y + dropRadius * 2.0),
              control1: CGPoint(x: dropCenter.x - dropRadius, y: dropCenter.y + dropRadius * 0.7),
              control2: CGPoint(x: dropCenter.x - dropRadius * 0.35, y: dropCenter.y + dropRadius * 1.3))
drop.closeSubpath()
fill(drop, [(0.0, color(1.0, 0.70, 0.32)), (0.6, color(0.97, 0.45, 0.07)), (1.0, color(0.80, 0.28, 0.02))],
     from: CGPoint(x: -dropRadius, y: dropCenter.y + dropRadius * 2), to: CGPoint(x: dropRadius, y: dropCenter.y - dropRadius))
context.addEllipse(in: ellipse(CGPoint(x: dropCenter.x - dropRadius * 0.35, y: dropCenter.y + dropRadius * 0.25), dropRadius * 0.22, dropRadius * 0.32))
context.setFillColor(color(1, 1, 1, 0.75))
context.fillPath()

// Gloss on the glass: a bright strip at the left edge.
let gloss = CGPath(roundedRect: CGRect(x: -bottleWidth * 0.44, y: -bottleHeight * 0.36, width: s * 0.016, height: bottleHeight * 0.70),
                   cornerWidth: s * 0.008, cornerHeight: s * 0.008, transform: nil)
fill(gloss, [(0.0, color(1, 1, 1, 0.1)), (0.5, color(1, 0.95, 0.85, 0.65)), (1.0, color(1, 1, 1, 0.1))],
     from: CGPoint(x: 0, y: -bottleHeight * 0.36), to: CGPoint(x: 0, y: bottleHeight * 0.34))
context.restoreGState()

// MARK: Write

guard let image = context.makeImage() else { fail("Cannot render the icon") }
let bitmap = NSBitmapImageRep(cgImage: image)
guard let png = bitmap.representation(using: .png, properties: [:]) else { fail("Cannot encode the PNG") }
do {
    try png.write(to: target)
    print("Wrote \(target.path)")
} catch {
    fail("Cannot write \(target.path): \(error)")
}
