import CatbirdBrand
import CoreGraphics
import Foundation
import SwiftUI

/// Parsed sRGB channel components in the `0.0...1.0` range.
public struct SRGBComponents: Hashable, Sendable {
    public let red: Double
    public let green: Double
    public let blue: Double
    public let opacity: Double

    public init(red: Double, green: Double, blue: Double, opacity: Double = 1.0) {
        self.red = red
        self.green = green
        self.blue = blue
        self.opacity = opacity
    }

    /// Deterministically parses a 6-digit sRGB hex string (with or without a single leading `#`).
    ///
    /// Returns `nil` if the trimmed string does not contain exactly 6 ASCII hexadecimal digits.
    public init?(hex: String, opacity: Double = 1.0) {
        let trimmed = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        let digits = trimmed.hasPrefix("#") ? String(trimmed.dropFirst()) : trimmed
        guard digits.count == 6,
            digits.unicodeScalars.allSatisfy({ scalar in
                let v = scalar.value
                return (v >= 0x30 && v <= 0x39)
                    || (v >= 0x41 && v <= 0x46)
                    || (v >= 0x61 && v <= 0x66)
            }),
            let value = UInt32(digits, radix: 16)
        else {
            return nil
        }

        self.red = Double((value >> 16) & 0xFF) / 255.0
        self.green = Double((value >> 8) & 0xFF) / 255.0
        self.blue = Double(value & 0xFF) / 255.0
        self.opacity = opacity
    }

    /// Converts these sRGB components into a `SwiftUI.Color`.
    public var swiftUIColor: Color {
        Color(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }

    private static let sRGBColorSpace: CGColorSpace = {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB) else {
            preconditionFailure("CatbirdBrandUI: sRGB CGColorSpace unavailable")
        }
        return space
    }()

    /// Converts these sRGB components into a `CGColor` in the sRGB color space.
    public var cgColor: CGColor {
        let components: [CGFloat] = [CGFloat(red), CGFloat(green), CGFloat(blue), CGFloat(opacity)]
        guard let color = CGColor(colorSpace: Self.sRGBColorSpace, components: components) else {
            preconditionFailure("CatbirdBrandUI: failed to create sRGB CGColor")
        }
        return color
    }
}

internal enum ColorTokenValidation {
    internal static let fallbackComponents = SRGBComponents(red: 0, green: 0, blue: 0, opacity: 0)

    @TaskLocal
    internal static var onInvalidTokenHex: (@Sendable (String) -> Void)? = nil

    internal static func reportInvalidTokenHex(_ hex: String) {
        let message = "CatbirdBrandUI: invalid 6-digit sRGB hex token '\(hex)'"
        if let handler = onInvalidTokenHex {
            handler(message)
        } else {
            assertionFailure(message)
        }
    }
}

extension Color {
    /// Creates an sRGB `SwiftUI.Color` from a 6-digit hex string (e.g. `"#5192FF"` or `"5192FF"`).
    ///
    /// Returns `nil` if `hex` is not a valid 6-digit ASCII hex string.
    public init?(brandHex hex: String, opacity: Double = 1.0) {
        guard let components = SRGBComponents(hex: hex, opacity: opacity) else {
            return nil
        }
        self = components.swiftUIColor
    }

    internal static func fromTokenHex(_ hex: String) -> Color {
        guard let color = Color(brandHex: hex) else {
            ColorTokenValidation.reportInvalidTokenHex(hex)
            return ColorTokenValidation.fallbackComponents.swiftUIColor
        }
        return color
    }
}

extension CGColor {
    /// Creates an sRGB `CGColor` from a 6-digit hex string (e.g. `"#5192FF"` or `"5192FF"`).
    ///
    /// Returns `nil` if `hex` is not a valid 6-digit ASCII hex string.
    public static func brandHex(_ hex: String, alpha: Double = 1.0) -> CGColor? {
        SRGBComponents(hex: hex, opacity: alpha)?.cgColor
    }

    internal static func fromTokenHex(_ hex: String) -> CGColor {
        guard let color = CGColor.brandHex(hex) else {
            ColorTokenValidation.reportInvalidTokenHex(hex)
            return ColorTokenValidation.fallbackComponents.cgColor
        }
        return color
    }
}

// MARK: - OnAccent

extension catbird_Color.OnAccent {
    public var lightColor: Color { Color.fromTokenHex(light) }
    public var darkColor: Color { Color.fromTokenHex(dark) }

    public var lightCGColor: CGColor { CGColor.fromTokenHex(light) }
    public var darkCGColor: CGColor { CGColor.fromTokenHex(dark) }

    /// Returns the `SwiftUI.Color` foreground ink for the given `ThemeMode`.
    public func color(for mode: ThemeMode) -> Color {
        switch mode {
        case .light:
            return lightColor
        case .dim, .trueBlack:
            return darkColor
        }
    }

    /// Returns the `CGColor` foreground ink for the given `ThemeMode`.
    public func cgColor(for mode: ThemeMode) -> CGColor {
        switch mode {
        case .light:
            return lightCGColor
        case .dim, .trueBlack:
            return darkCGColor
        }
    }
}

// MARK: - Palette

extension catbird_Color.Palette {
    public var accentLightColor: Color { Color.fromTokenHex(accentLight) }
    public var accentDarkColor: Color { Color.fromTokenHex(accentDark) }
    public var accentTextColor: Color { Color.fromTokenHex(accentText) }
    public var accentTextDarkColor: Color { Color.fromTokenHex(accentTextDark) }
    public var gradientPartnerColor: Color { Color.fromTokenHex(gradientPartner) }

    public var accentLightCGColor: CGColor { CGColor.fromTokenHex(accentLight) }
    public var accentDarkCGColor: CGColor { CGColor.fromTokenHex(accentDark) }
    public var accentTextCGColor: CGColor { CGColor.fromTokenHex(accentText) }
    public var accentTextDarkCGColor: CGColor { CGColor.fromTokenHex(accentTextDark) }
    public var gradientPartnerCGColor: CGColor { CGColor.fromTokenHex(gradientPartner) }

    /// Returns the chrome / fill accent `SwiftUI.Color` for the given `ThemeMode`.
    public func accentColor(for mode: ThemeMode) -> Color {
        switch mode {
        case .light:
            return accentLightColor
        case .dim, .trueBlack:
            return accentDarkColor
        }
    }

    /// Returns the WCAG AA-normal text-safe accent `SwiftUI.Color` for the given `ThemeMode`.
    public func accentTextColor(for mode: ThemeMode) -> Color {
        switch mode {
        case .light:
            return accentTextColor
        case .dim, .trueBlack:
            return accentTextDarkColor
        }
    }

    /// Returns the foreground ink `SwiftUI.Color` on top of this palette's accent fill for the given `ThemeMode`.
    public func onAccentColor(for mode: ThemeMode) -> Color {
        onAccent.color(for: mode)
    }

    /// Returns the chrome / fill accent `CGColor` for the given `ThemeMode`.
    public func accentCGColor(for mode: ThemeMode) -> CGColor {
        switch mode {
        case .light:
            return accentLightCGColor
        case .dim, .trueBlack:
            return accentDarkCGColor
        }
    }

    /// Returns the WCAG AA-normal text-safe accent `CGColor` for the given `ThemeMode`.
    public func accentTextCGColor(for mode: ThemeMode) -> CGColor {
        switch mode {
        case .light:
            return accentTextCGColor
        case .dim, .trueBlack:
            return accentTextDarkCGColor
        }
    }

    /// Returns the foreground ink `CGColor` on top of this palette's accent fill for the given `ThemeMode`.
    public func onAccentCGColor(for mode: ThemeMode) -> CGColor {
        onAccent.cgColor(for: mode)
    }

    /// The two canonical stops (`accentLightColor` to `gradientPartnerColor`) for this palette's
    /// brand gradient.
    ///
    /// Always pairs `accentLightColor` with `gradientPartnerColor` across light and dark modes
    /// so palettes where `accentDark == gradientPartner` never collapse into a flat fill.
    public var brandGradientColors: [Color] {
        [accentLightColor, gradientPartnerColor]
    }

    /// The two canonical `CGColor` stops (`accentLightCGColor` to `gradientPartnerCGColor`) for
    /// this palette's brand gradient.
    public var brandGradientCGColors: [CGColor] {
        [accentLightCGColor, gradientPartnerCGColor]
    }

    /// The canonical 135° (`topLeading` to `bottomTrailing`) brand `LinearGradient`
    /// pairing `accentLightColor` to `gradientPartnerColor`.
    ///
    /// Remains constant across Light, Dim, and True Black modes so every palette renders two
    /// distinct gradient stops in all color schemes.
    public var brandGradient: LinearGradient {
        LinearGradient(
            colors: brandGradientColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Semantic

extension catbird_Color.Semantic {
    public var successColor: Color { Color.fromTokenHex(success) }
    public var warningColor: Color { Color.fromTokenHex(warning) }
    public var dangerColor: Color { Color.fromTokenHex(danger) }
    public var encryptionShieldColor: Color { Color.fromTokenHex(encryptionShield) }

    public var successCGColor: CGColor { CGColor.fromTokenHex(success) }
    public var warningCGColor: CGColor { CGColor.fromTokenHex(warning) }
    public var dangerCGColor: CGColor { CGColor.fromTokenHex(danger) }
    public var encryptionShieldCGColor: CGColor { CGColor.fromTokenHex(encryptionShield) }
}

// MARK: - Border

extension catbird_Color.Border {
    public var subtleColor: Color { Color.fromTokenHex(subtle) }
    public var prominentColor: Color { Color.fromTokenHex(prominent) }

    public var subtleCGColor: CGColor { CGColor.fromTokenHex(subtle) }
    public var prominentCGColor: CGColor { CGColor.fromTokenHex(prominent) }
}

// MARK: - SurfaceScheme

extension SurfaceScheme {
    public var backgroundColor: Color { Color.fromTokenHex(background) }
    public var surfaceColor: Color { Color.fromTokenHex(surface) }
    public var surfaceContainerColor: Color { Color.fromTokenHex(surfaceContainer) }
    public var surfaceContainerHighColor: Color { Color.fromTokenHex(surfaceContainerHigh) }
    public var onSurfaceColor: Color { Color.fromTokenHex(onSurface) }
    public var onSurfaceVariantColor: Color { Color.fromTokenHex(onSurfaceVariant) }

    public var backgroundCGColor: CGColor { CGColor.fromTokenHex(background) }
    public var surfaceCGColor: CGColor { CGColor.fromTokenHex(surface) }
    public var surfaceContainerCGColor: CGColor { CGColor.fromTokenHex(surfaceContainer) }
    public var surfaceContainerHighCGColor: CGColor { CGColor.fromTokenHex(surfaceContainerHigh) }
    public var onSurfaceCGColor: CGColor { CGColor.fromTokenHex(onSurface) }
    public var onSurfaceVariantCGColor: CGColor { CGColor.fromTokenHex(onSurfaceVariant) }
}
