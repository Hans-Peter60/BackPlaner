//
//  PictureZoomTests.swift
//  BakePlannerCoreTests
//
//  Zooming into a full-screen picture: limits of the scale, edges that
//  stay outside the view, the spring back below fit and the double tap.
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Zooming into a picture")
struct PictureZoomTests {

    /// A 1600 × 1200 photo on a 400 × 800 point screen: 400 × 300 fitted.
    private let view = (width: 400.0, height: 800.0)
    private var fitted: (width: Double, height: Double) {
        PictureZoom.fittedSize(width: 1600, height: 1200, inWidth: view.width, height: view.height)
    }

    @Test("The picture fits the view at scale 1")
    func fit() {
        #expect(fitted.width == 400 && fitted.height == 300)
        #expect(PictureZoom.fittedSize(width: 0, height: 100, inWidth: 400, height: 800) == (0, 0))
    }

    @Test("Pinching stops at three times, and below fit it springs back")
    func pinchLimits() {
        var zoom = PictureZoom()
        zoom.pinch(5, fitted: fitted, view: view)
        #expect(zoom.scale == PictureZoom.maximumScale)
        zoom.settle(fitted: fitted, view: view)
        // The next pinch starts from three times.
        zoom.pinch(0.5, fitted: fitted, view: view)
        #expect(zoom.scale == 1.5)
        zoom.pinch(0.1, fitted: fitted, view: view)
        #expect(zoom.scale == 0.8)
        zoom.settle(fitted: fitted, view: view)
        #expect(zoom.scale == 1 && !zoom.isZoomed && zoom.offsetX == 0 && zoom.offsetY == 0)
        zoom.pinch(.nan, fitted: fitted, view: view)
        #expect(zoom.scale == 1)
    }

    @Test("Dragging keeps the edges outside the view, and a fitted picture stays put")
    func dragLimits() {
        var zoom = PictureZoom()
        zoom.drag(x: 100, y: 100, fitted: fitted, view: view)
        #expect(zoom.offsetX == 0 && zoom.offsetY == 0)

        zoom.pinch(2, fitted: fitted, view: view)
        zoom.settle(fitted: fitted, view: view)
        // 800 × 600 in a 400 × 800 view: 200 sideways, nothing up or down.
        #expect(zoom.maximumOffset(fitted: fitted, view: view) == (200, 0))
        zoom.drag(x: 500, y: 300, fitted: fitted, view: view)
        #expect(zoom.offsetX == 200 && zoom.offsetY == 0)
        zoom.settle(fitted: fitted, view: view)
        // The next drag starts where the last one ended.
        zoom.drag(x: -150, y: 0, fitted: fitted, view: view)
        #expect(zoom.offsetX == 50)
    }

    @Test("Pinching back in pulls a moved picture towards the centre")
    func pinchOut() {
        var zoom = PictureZoom()
        zoom.pinch(3, fitted: fitted, view: view)
        zoom.settle(fitted: fitted, view: view)
        zoom.drag(x: 400, y: 0, fitted: fitted, view: view)
        zoom.settle(fitted: fitted, view: view)
        #expect(zoom.offsetX == 400)
        zoom.pinch(0.5, fitted: fitted, view: view)
        // 1.5 times: 600 wide, at most 100 off centre.
        #expect(zoom.offsetX == 100)
    }

    @Test("Whether the picture was zoomed changes only when a gesture ends")
    func wasZoomed() {
        var zoom = PictureZoom()
        zoom.pinch(3, fitted: fitted, view: view)
        #expect(zoom.isZoomed && !zoom.wasZoomed)
        zoom.settle(fitted: fitted, view: view)
        #expect(zoom.wasZoomed)
        // Pinching below fit: still zoomed for the running gesture …
        zoom.pinch(0.2, fitted: fitted, view: view)
        #expect(!zoom.isZoomed && zoom.wasZoomed)
        // … until it ends and springs back.
        zoom.settle(fitted: fitted, view: view)
        #expect(!zoom.wasZoomed && zoom.scale == 1)
        zoom.doubleTap()
        #expect(zoom.wasZoomed)
    }

    @Test("A double tap zooms to twice the size and back")
    func doubleTap() {
        var zoom = PictureZoom()
        zoom.doubleTap()
        #expect(zoom.scale == PictureZoom.doubleTapScale)
        zoom.drag(x: 50, y: 0, fitted: fitted, view: view)
        zoom.doubleTap()
        #expect(zoom == PictureZoom())
    }
}
