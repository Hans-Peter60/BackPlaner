//
//  KitchenBackdropView.swift
//  CookPlanner
//
//  A soft-focus photograph of a kitchen behind the content, as BakePlanner
//  has its bakery (BakeryBackdropView.swift there). The photo lives in the
//  asset catalog as `KitchenBackdrop` (landscape, 1536 × 1024: a cook at the
//  stove in morning sun, and the same scene in evening light in the set's
//  dark slot; both made with an image generator and softened beforehand
//  with a Gaussian blur of 5 px, because Android shows them unblurred).
//  Without the set the view draws nothing and the warm gradient shows.
//
//  The blur is applied once with Core Image and cached, not per frame, so
//  the screens using `warmBackground` do not each pay for a live filter.
//  Purely decorative: hidden from VoiceOver and never hit-testable.
//

import CoreImage
import CoreImage.CIFilterBuiltins
import SwiftUI

struct KitchenBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var loaded: UIImage?

    /// The point of the photo that must stay in view when the screen's
    /// aspect ratio forces a crop: the cook and his pot, a little right of
    /// the middle. A centred crop on a phone would cut his face in half.
    static let focalPoint = UnitPoint(x: 0.6, y: 0.5)

    /// The veil over the photo that keeps free-standing text readable:
    /// BakePlanner's measured values (subtitle and accent text above 4.5:1
    /// in the darkest 5 % of its photos), white by day, black at night.
    static let lightOverlayOpacity: Double = 0.45
    static let darkOverlayOpacity: Double = 0.50

    var body: some View {
        // Every screen makes its own backdrop: the shared cache lets the
        // photo appear at once after the first screen instead of fading in
        // on every push.
        let image = loaded ?? KitchenBackdropImageStore.shared.cached(for: colorScheme)
        GeometryReader { geo in
            if let image {
                let placement = Self.placement(of: image.size, in: geo.size)
                Image(uiImage: image)
                    .resizable()
                    .frame(width: placement.width, height: placement.height)
                    .offset(x: placement.minX, y: placement.minY)
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                    .clipped()
                    .overlay(overlay)
                    .transition(.opacity)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .task(id: colorScheme) {
            guard KitchenBackdropImageStore.shared.cached(for: colorScheme) == nil else { return }
            let prepared = await KitchenBackdropImageStore.shared.prepareInBackground(for: colorScheme)
            withAnimation(.easeOut(duration: 0.35)) { loaded = prepared }
        }
    }

    private var overlay: some View {
        Color(.systemBackground)
            .opacity(colorScheme == .dark ? Self.darkOverlayOpacity : Self.lightOverlayOpacity)
    }

    /// Aspect-fill rectangle for the photo inside `container`, shifted so the
    /// focal point is as close to the container's centre as the crop allows.
    static func placement(of imageSize: CGSize, in container: CGSize) -> CGRect {
        let scale = max(container.width / imageSize.width, container.height / imageSize.height)
        let size = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
        let x = container.width / 2 - focalPoint.x * size.width
        let y = container.height / 2 - focalPoint.y * size.height
        return CGRect(x: min(0, max(container.width - size.width, x)),
                      y: min(0, max(container.height - size.height, y)),
                      width: size.width, height: size.height)
    }
}

/// Loads the backdrop photo for a colour scheme, softens it once and keeps
/// the result for the lifetime of the app.
nonisolated final class KitchenBackdropImageStore: Sendable {

    static let shared = KitchenBackdropImageStore()

    /// The image set in Assets.xcassets.
    static let assetName = "KitchenBackdrop"

    /// Blur radius as a share of the photo's shorter side (≈ 6 px for
    /// 1024 px), so the softness does not depend on the resolution.
    static let blurFraction: Double = 0.006

    private let lock = NSLock()
    nonisolated(unsafe) private var cache: [ColorScheme: UIImage] = [:]
    nonisolated(unsafe) private var assetIsMissing = false

    /// The prepared photo if it has been made already; never does any work.
    func cached(for scheme: ColorScheme) -> UIImage? {
        lock.withLock { cache[scheme] }
    }

    @discardableResult
    func prepare(for scheme: ColorScheme) -> UIImage? {
        if let cached = cached(for: scheme) { return cached }
        if lock.withLock({ assetIsMissing }) { return nil }
        let traits = UITraitCollection(userInterfaceStyle: scheme == .dark ? .dark : .light)
        guard let source = UIImage(named: Self.assetName, in: .main, compatibleWith: traits) else {
            lock.withLock { assetIsMissing = true }
            return nil
        }
        let prepared = Self.soften(source) ?? source
        lock.withLock { cache[scheme] = prepared }
        return prepared
    }

    func prepareInBackground(for scheme: ColorScheme) async -> UIImage? {
        await Task.detached(priority: .userInitiated) { self.prepare(for: scheme) }.value
    }

    private static func soften(_ image: UIImage) -> UIImage? {
        guard let input = CIImage(image: image) else { return nil }
        let blur = CIFilter.gaussianBlur()
        // Clamped first, so the edges do not fade to transparent.
        blur.inputImage = input.clampedToExtent()
        blur.radius = Float(min(input.extent.width, input.extent.height) * blurFraction)
        guard let output = blur.outputImage?.cropped(to: input.extent),
              let cgImage = CIContext().createCGImage(output, from: input.extent) else { return nil }
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }
}

#Preview("Hell") {
    let _ = KitchenBackdropImageStore.shared.prepare(for: .light)
    KitchenBackdropPreviewContent()
}

#Preview("Dunkel") {
    let _ = KitchenBackdropImageStore.shared.prepare(for: .dark)
    KitchenBackdropPreviewContent()
        .preferredColorScheme(.dark)
}

/// A sample screen to judge the photo behind cards and free text; verbatim
/// strings, so the preview does not seed the catalog.
private struct KitchenBackdropPreviewContent: View {
    var body: some View {
        VStack(spacing: 16) {
            ForEach(["Gerichte", "Kochplan", "Einkaufsliste"], id: \.self) { title in
                Text(verbatim: title)
                    .font(Theme.bodyFont(17))
                    .foregroundStyle(Theme.cardTitle)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()
            }
            Spacer()
            Text(verbatim: "Text direkt auf dem Hintergrund")
                .font(Theme.bodyFont(15))
                .foregroundStyle(Theme.subtitle)
            Text(verbatim: "Akzenttext auf dem Hintergrund")
                .font(Theme.bodyFont(15))
                .foregroundStyle(Theme.accentText)
        }
        .padding()
        .warmBackground()
    }
}
