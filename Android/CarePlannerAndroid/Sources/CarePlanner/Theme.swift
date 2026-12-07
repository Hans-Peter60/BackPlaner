import SwiftUI

/// CremePlanner's colours on Android, the iPhone's (Theme.swift there) as
/// functions of the colour scheme — Skip has no dynamic colours.
enum Palette {
    static func backgroundTop(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.16, green: 0.12, blue: 0.09) : Color(red: 0.98, green: 0.93, blue: 0.82)
    }

    static func backgroundBottom(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.09, green: 0.07, blue: 0.05) : Color(red: 0.93, green: 0.80, blue: 0.62)
    }

    static func accent(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.61, green: 0.41, blue: 0.22) : Color(red: 0.62, green: 0.41, blue: 0.21)
    }

    static func accentText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.89, green: 0.575, blue: 0.31) : Color(red: 0.48, green: 0.29, blue: 0.13)
    }

    static func title(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.96, green: 0.90, blue: 0.80) : Color(red: 0.35, green: 0.20, blue: 0.08)
    }

    static func subtitle(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.82, green: 0.72, blue: 0.60) : Color(red: 0.45, green: 0.30, blue: 0.16)
    }

    static func card(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.20, green: 0.16, blue: 0.13) : .white
    }

    static func cardTitle(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.97, green: 0.92, blue: 0.84) : Color(red: 0.25, green: 0.15, blue: 0.06)
    }

    static func warning(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 1.00, green: 0.624, blue: 0.039) : Color(red: 0.655, green: 0.383, blue: 0.00)
    }

    static func accentBottom(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.48, green: 0.29, blue: 0.15) : Color(red: 0.49, green: 0.29, blue: 0.14)
    }

    static func good(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.45, green: 0.80, blue: 0.53) : Color(red: 0.16, green: 0.47, blue: 0.24)
    }

    static func danger(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 1.00, green: 0.34, blue: 0.27) : Color(red: 0.87, green: 0.20, blue: 0.16)
    }
}

/// The warm gradient behind every screen with the soft workbench picture
/// over it, as on the iPhone (CareBackdropView.swift there), where
/// BakePlanner shows its bakery and CookPlanner its kitchen: the photo
/// aspect-filled with its focal point kept in view, and a veil that keeps
/// free-standing text readable — 0.45 white by day, 0.50 black at night,
/// each over its own picture (`CareBackdrop`, `CareBackdropDark` in
/// Module.xcassets: Skip knows no dark variant inside one image set). Not
/// blurred again here: the photos are softened in the file, and a blur in Compose
/// would be paid for on every frame.
struct WarmBackground: View {
    @Environment(\.colorScheme) var colorScheme

    /// The point of the photo that must stay in view when the screen's
    /// aspect ratio forces a crop, as a share of its width: the water
    /// bath with its beaker, a little right of the middle.
    static let focalX = 0.6
    /// Both pictures are landscape, 1536 × 1024.
    static let imageWidth = 1536.0
    static let imageHeight = 1024.0

    var body: some View {
        ZStack {
            LinearGradient(colors: [Palette.backgroundTop(colorScheme), Palette.backgroundBottom(colorScheme)],
                           startPoint: .top, endPoint: .bottom)
            GeometryReader { geo in
                // Filled and centred, then shifted so the focal point comes
                // towards the middle, as far as the crop allows (BakePlanner's
                // way; an oversized frame with an offset came out as a slice
                // of the photo in Compose).
                Image(colorScheme == .dark ? "CareBackdropDark" : "CareBackdrop", bundle: .module)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .offset(x: -Self.focalShift(in: geo.size))
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
            }
            (colorScheme == .dark ? Color.black : Color.white)
                .opacity(colorScheme == .dark ? 0.50 : 0.45)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// How far the filled, centred photo is moved left (in points) so the
    /// focal point sits as close to the middle as the crop allows; negative
    /// moves it right.
    static func focalShift(in container: CGSize) -> Double {
        let scale = max(container.width / imageWidth, container.height / imageHeight)
        let scaledWidth = imageWidth * scale
        let wanted = (focalX - 0.5) * scaledWidth
        let room = max(0, (scaledWidth - container.width) / 2)
        return max(-room, min(wanted, room))
    }
}

/// The iPhone's card: white, rounded, with a soft shadow.
struct CardStyle: ViewModifier {
    @Environment(\.colorScheme) var colorScheme

    func body(content: Content) -> some View {
        content
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Palette.card(colorScheme))
                    .shadow(color: Color.black.opacity(0.12), radius: 6, x: 0, y: 3)
            )
    }
}

extension View {
    func cardStyle() -> some View { modifier(CardStyle()) }
}

/// The gradient icon badge of the list rows, as on the iPhone.
struct IconBadge: View {
    let systemImage: String
    var size: Double = 44
    var iconSize: Double = 20
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(colors: [Palette.accent(colorScheme), Palette.accentBottom(colorScheme)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size, height: size)
            Image(systemName: systemImage)
                .font(.system(size: iconSize, weight: .semibold))
                .foregroundStyle(Color.white)
        }
        .accessibilityHidden(true)
    }
}

/// A toggle chip for the filter row, as on the iPhone.
struct FilterChip: View {
    let title: String
    let isOn: Bool
    let action: () -> Void
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.footnote)
                .fontWeight(isOn ? .semibold : .regular)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .foregroundStyle(isOn ? Color.white : Palette.title(colorScheme))
                .background(Capsule().fill(isOn ? Palette.accent(colorScheme) : Palette.card(colorScheme)))
                .overlay(Capsule().stroke(Palette.accentText(colorScheme).opacity(isOn ? 0 : 0.3), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
