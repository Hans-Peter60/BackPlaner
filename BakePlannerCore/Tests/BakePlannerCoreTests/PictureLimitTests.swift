#if canImport(ImageIO) && canImport(UniformTypeIdentifiers) && canImport(CoreGraphics)
import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import BakePlannerCore

@Suite("Picture limit")
struct PictureLimitTests {

    /// A noisy photo-like JPEG of the given size: noise compresses badly,
    /// like a real photo, so it lies well above 200 KB at full quality.
    static func noisyJPEG(width: Int, height: Int, quality: Double = 1.0) -> Data {
        var generator = SystemRandomNumberGenerator()
        var pixels = [UInt8](repeating: 255, count: width * height * 4)
        for index in stride(from: 0, to: pixels.count, by: 4) {
            pixels[index] = UInt8.random(in: 0...255, using: &generator)
            pixels[index + 1] = UInt8.random(in: 0...255, using: &generator)
            pixels[index + 2] = UInt8.random(in: 0...255, using: &generator)
        }
        let space = CGColorSpaceCreateDeviceRGB()
        let context = CGContext(data: &pixels, width: width, height: height, bitsPerComponent: 8,
                                bytesPerRow: width * 4, space: space,
                                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
        let image = context.makeImage()!
        let output = NSMutableData()
        let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary)
        CGImageDestinationFinalize(destination)
        return output as Data
    }

    static func longestEdge(of data: Data) -> Int {
        let source = CGImageSourceCreateWithData(data as CFData, nil)!
        let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as! [CFString: Any]
        return max(properties[kCGImagePropertyPixelWidth] as! Int, properties[kCGImagePropertyPixelHeight] as! Int)
    }

    @Test("A large photo comes out within 200 KB and no longer than the edge")
    func largePhotoFits() throws {
        let photo = Self.noisyJPEG(width: 3000, height: 2000)
        #expect(photo.count > PictureLimit.maximumBytes)
        let fitted = try #require(PictureLimit.fitted(photo))
        #expect(fitted.count <= PictureLimit.maximumBytes)
        #expect(Self.longestEdge(of: fitted) <= 2048)
    }

    @Test("A small picture within the limit stays exactly as it is")
    func smallPictureStays() throws {
        let small = Self.noisyJPEG(width: 200, height: 150, quality: 0.5)
        #expect(small.count <= PictureLimit.maximumBytes)
        #expect(PictureLimit.fitted(small) == small)
    }

    @Test("Without keepsSmall a small picture is encoded again, still within the limit")
    func smallPictureEncodedWhenAsked() throws {
        let small = Self.noisyJPEG(width: 200, height: 150, quality: 1.0)
        let fitted = try #require(PictureLimit.fitted(small, keepsSmall: false))
        #expect(fitted.count <= PictureLimit.maximumBytes)
    }

    @Test("A smaller edge is kept")
    func edgeIsKept() throws {
        let photo = Self.noisyJPEG(width: 1600, height: 1200)
        let fitted = try #require(PictureLimit.fitted(photo, longestEdge: 1024, quality: 0.5))
        #expect(Self.longestEdge(of: fitted) <= 1024)
        #expect(fitted.count <= PictureLimit.maximumBytes)
    }

    @Test("Data that is no picture gives nil")
    func noPicture() {
        #expect(PictureLimit.fitted(Data("kein Bild".utf8)) == nil)
    }
}
#endif
