//
//  RecognizedLineGeometryTests.swift
//  BakePlannerCoreTests
//
//  Lines from a pixel-measuring reader (ML Kit on Android) become the
//  page-share boxes the parsers expect, and come in reading order.
//

import BakePlannerCore
import Foundation
import Testing

@Suite("Recognized lines from pixel boxes")
struct RecognizedLineGeometryTests {

    @Test("A pixel box from the upper left becomes a share of the page from the lower left")
    func pixelBox() throws {
        // A 1000 × 2000 page; the line sits 100 px from the left, 200 px
        // from the top, 400 px wide and 50 px high.
        let line = try #require(RecognizedRecipeLine(page: 1, text: "Mehl", pixelLeft: 100, pixelTop: 200,
                                                     pixelRight: 500, pixelBottom: 250,
                                                     imageWidth: 1000, imageHeight: 2000))
        #expect(line.page == 1)
        #expect(line.text == "Mehl")
        #expect(abs(line.boundingBox.minX - 0.1) < 0.0001)
        #expect(abs(line.boundingBox.width - 0.4) < 0.0001)
        // 250 px from the top of 2000 is 0.875 from the bottom.
        #expect(abs(line.boundingBox.minY - 0.875) < 0.0001)
        #expect(abs(line.boundingBox.height - 0.025) < 0.0001)
        // y is the box's middle, as the parsers read it.
        #expect(abs(line.y - 0.8875) < 0.0001)
    }

    @Test("Boxes beyond the page are clamped, empty ones and empty pages give nothing")
    func edges() {
        let clamped = RecognizedRecipeLine(page: 0, text: "x", pixelLeft: -10, pixelTop: -5, pixelRight: 1200,
                                           pixelBottom: 2100, imageWidth: 1000, imageHeight: 2000)
        #expect(clamped?.boundingBox == CGRect(x: 0, y: 0, width: 1, height: 1))
        #expect(RecognizedRecipeLine(page: 0, text: "x", pixelLeft: 10, pixelTop: 10, pixelRight: 10, pixelBottom: 20,
                                     imageWidth: 1000, imageHeight: 2000) == nil)
        #expect(RecognizedRecipeLine(page: 0, text: "x", pixelLeft: 0, pixelTop: 0, pixelRight: 10, pixelBottom: 20,
                                     imageWidth: 0, imageHeight: 2000) == nil)
    }

    @Test("Reading order: page, then top down, then left to right on one row")
    func readingOrder() {
        func line(_ text: String, page: Int = 0, x: Double, y: Double) -> RecognizedRecipeLine {
            RecognizedRecipeLine(page: page, text: text, boundingBox: CGRect(x: x, y: y - 0.01, width: 0.2, height: 0.02))
        }
        let ordered = RecognizedRecipeLine.inReadingOrder([
            line("second page", page: 1, x: 0.1, y: 0.9),
            line("low", x: 0.1, y: 0.2),
            line("right", x: 0.6, y: 0.8),
            line("left", x: 0.1, y: 0.805),
            line("top", x: 0.3, y: 0.95),
        ])
        #expect(ordered.map(\.text) == ["top", "left", "right", "low", "second page"])
    }
}
