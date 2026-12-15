//
//  PictureZoom.swift
//  BakePlannerCore
//
//  Zooming into a picture shown full screen: pinch up to three times, drag
//  the enlarged picture without leaving its edges, double tap between fit
//  and twice the size. Stored pictures are at most 200 KB (about 1300 to
//  1600 pixels on the long edge), so beyond three times only JPEG blocks
//  would grow.
//

import Foundation

public struct PictureZoom: Equatable, Sendable {
    /// The largest scale: about where a 200 KB picture stops showing detail.
    public static let maximumScale = 3.0
    /// The scale a double tap zooms to.
    public static let doubleTapScale = 2.0

    /// 1 shows the whole picture fitted into the view.
    public private(set) var scale = 1.0
    /// How far the picture's centre is moved from the view's centre, in points.
    public private(set) var offsetX = 0.0
    public private(set) var offsetY = 0.0

    /// The state a gesture started from; pinching and dragging change the
    /// zoom relative to it.
    private var settledScale = 1.0
    private var settledOffsetX = 0.0
    private var settledOffsetY = 0.0

    public init() {}

    public var isZoomed: Bool { scale > 1.001 }

    /// Whether the picture was enlarged when the last gesture ended. Views
    /// that give the gestures priority over a pager decide by this, not by
    /// the live scale: switching while a pinch runs would cancel it before
    /// it settles.
    public var wasZoomed: Bool { settledScale > 1.001 }

    /// The size of the picture fitted into the view at scale 1.
    public static func fittedSize(width: Double, height: Double, inWidth viewWidth: Double, height viewHeight: Double) -> (width: Double, height: Double) {
        guard width > 0, height > 0, viewWidth > 0, viewHeight > 0 else { return (0, 0) }
        let factor = min(viewWidth / width, viewHeight / height)
        return (width * factor, height * factor)
    }

    /// While pinching: the scale the gesture started from times the
    /// magnification, between a little under 1 (it springs back) and the
    /// maximum. The offset shrinks with the scale so the picture stays on
    /// screen.
    public mutating func pinch(_ magnification: Double, fitted: (width: Double, height: Double), view: (width: Double, height: Double)) {
        guard magnification.isFinite, magnification > 0 else { return }
        scale = min(Self.maximumScale, max(0.8, settledScale * magnification))
        let ratio = settledScale > 0 ? scale / settledScale : 1
        offsetX = settledOffsetX * ratio
        offsetY = settledOffsetY * ratio
        clampOffset(fitted: fitted, view: view)
    }

    /// While dragging an enlarged picture: the start offset plus the
    /// movement, kept so that no edge comes inside the view. A picture at
    /// scale 1 does not move.
    public mutating func drag(x: Double, y: Double, fitted: (width: Double, height: Double), view: (width: Double, height: Double)) {
        guard isZoomed, x.isFinite, y.isFinite else { return }
        offsetX = settledOffsetX + x
        offsetY = settledOffsetY + y
        clampOffset(fitted: fitted, view: view)
    }

    /// At the end of a gesture: a picture pinched below 1 springs back to
    /// fit, and the result becomes the start of the next gesture.
    public mutating func settle(fitted: (width: Double, height: Double), view: (width: Double, height: Double)) {
        if scale < 1 {
            scale = 1
        }
        if !isZoomed {
            scale = 1
            offsetX = 0
            offsetY = 0
        }
        clampOffset(fitted: fitted, view: view)
        settledScale = scale
        settledOffsetX = offsetX
        settledOffsetY = offsetY
    }

    /// A double tap: an enlarged picture goes back to fit, a fitted one to
    /// twice its size around its centre.
    public mutating func doubleTap() {
        scale = isZoomed ? 1 : Self.doubleTapScale
        offsetX = 0
        offsetY = 0
        settledScale = scale
        settledOffsetX = 0
        settledOffsetY = 0
    }

    /// The largest offset at the current scale: half of what the enlarged
    /// picture is wider or taller than the view.
    public func maximumOffset(fitted: (width: Double, height: Double), view: (width: Double, height: Double)) -> (x: Double, y: Double) {
        (max(0, (fitted.width * scale - view.width) / 2), max(0, (fitted.height * scale - view.height) / 2))
    }

    private mutating func clampOffset(fitted: (width: Double, height: Double), view: (width: Double, height: Double)) {
        let limit = maximumOffset(fitted: fitted, view: view)
        offsetX = min(limit.x, max(-limit.x, offsetX))
        offsetY = min(limit.y, max(-limit.y, offsetY))
    }
}
