//
//  PictureLimit.swift
//  BakePlannerCore
//
//  No picture the apps keep or upload is larger than 200 KB (Hans-Peter's
//  rule of 8 Dec 2026, for all three apps on both platforms). This is the
//  iPhone side, on ImageIO; the Android apps have the same steps in
//  ImageScaler.fitted (BakePlannerMedia). Photographed recipe pages that
//  are only read (text recognition, cloud analysis) are not held to it.
//

#if canImport(ImageIO) && canImport(UniformTypeIdentifiers)
import Foundation
import ImageIO
import UniformTypeIdentifiers

public enum PictureLimit {

    /// The largest picture the apps keep or upload.
    public static let maximumBytes = 200 * 1024

    /// `data` as a JPEG no larger than `maximumBytes`: at `longestEdge` and
    /// `quality` first, then coarser down to 0.6, then smaller by a fifth
    /// per step. The picture is decoded once at the edge wanted (ImageIO
    /// reads a camera photo reduced, not whole) and turned the way it was
    /// taken. A picture within the limit and the edge stays as it is when
    /// `keepsSmall`. Nil for data that is no picture.
    public static func fitted(_ data: Data, longestEdge: Int = 2048, quality: Double = 0.8,
                              keepsSmall: Bool = true) -> Data? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              CGImageSourceGetCount(source) > 0 else { return nil }
        if keepsSmall, data.count <= maximumBytes, longest(of: source) <= longestEdge {
            return data
        }
        var edge = longestEdge
        var currentQuality = quality
        var last: Data?
        for _ in 0..<12 {
            guard let image = thumbnail(of: source, longestEdge: edge),
                  let encoded = jpeg(image, quality: currentQuality) else { return last }
            if encoded.count <= maximumBytes { return encoded }
            last = encoded
            if currentQuality > 0.6 {
                currentQuality = max(0.6, currentQuality - 0.1)
            } else {
                edge = max(64, Int(Double(edge) * 0.8))
            }
        }
        return last
    }

    /// Whether the data is a picture already within the limit.
    public static func isWithinLimit(_ data: Data) -> Bool {
        data.count <= maximumBytes
    }

    // MARK: ImageIO

    private static func longest(of source: CGImageSource) -> Int {
        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] else { return .max }
        let width = properties[kCGImagePropertyPixelWidth] as? Int ?? .max
        let height = properties[kCGImagePropertyPixelHeight] as? Int ?? .max
        return max(width, height)
    }

    private static func thumbnail(of source: CGImageSource, longestEdge: Int) -> CGImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: longestEdge,
            kCGImageSourceShouldCacheImmediately: true,
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    private static func jpeg(_ image: CGImage, quality: Double) -> Data? {
        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil) else {
            return nil
        }
        CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return output as Data
    }
}
#endif
