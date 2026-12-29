import CatbirdBrand
import CoreGraphics
import Foundation
import SwiftUI
import Testing

@testable import CatbirdBrandUI

// MARK: - Helper

private func expectCGColor(
    _ color: CGColor,
    red: Double,
    green: Double,
    blue: Double,
    alpha: Double = 1.0
) {
    #expect(color.colorSpace?.name == CGColorSpace.sRGB)
    guard let components = color.components, components.count == 4 else {
        Issue.record(
            "Expected 4 sRGB components on CGColor, got \(String(describing: color.components))")
        return
    }
    let tolerance = 1e-6
    #expect(abs(Double(components[0]) - red) < tolerance)
    #expect(abs(Double(components[1]) - green) < tolerance)
    #expect(abs(Double(components[2]) - blue) < tolerance)
    #expect(abs(Double(components[3]) - alpha) < tolerance)
}

// MARK: - Hex Color Parsing Tests

@Test func sRGBHexParsingAcceptsValidSixDigitHexStrings() {
    let withHash = SRGBComponents(hex: "#5192FF")
    #expect(withHash != nil)
    #expect(withHash?.red == Double(0x51) / 255.0)
    #expect(withHash?.green == Double(0x92) / 255.0)
    #expect(withHash?.blue == Double(0xFF) / 255.0)
    #expect(withHash?.opacity == 1.0)

    let withoutHash = SRGBComponents(hex: "5192ff", opacity: 0.5)
    #expect(withoutHash?.red == Double(0x51) / 255.0)
    #expect(withoutHash?.green == Double(0x92) / 255.0)
    #expect(withoutHash?.blue == Double(0xFF) / 255.0)
    #expect(withoutHash?.opacity == 0.5)

    let padded = SRGBComponents(hex: "  #005EFF \n")
    #expect(padded?.red == 0.0)
    #expect(padded?.green == Double(0x5E) / 255.0)
    #expect(padded?.blue == 1.0)

    #expect(
        Color(brandHex: "#5192FF")
            == Color(
                .sRGB, red: Double(0x51) / 255.0, green: Double(0x92) / 255.0, blue: 1.0,
                opacity: 1.0)
    )

    if let cg = CGColor.brandHex("#5192FF", alpha: 0.75) {
        expectCGColor(
            cg,
            red: Double(0x51) / 255.0,
            green: Double(0x92) / 255.0,
            blue: 1.0,
            alpha: 0.75
        )
    } else {
        Issue.record("Expected valid CGColor for #5192FF")
    }
}

@Test func sRGBHexParsingRejectsMalformedHexStrings() {
    let invalidInputs = [
        "",
        "#",
        "#FFF",
        "#12345",
        "#1234567",
        "#12345678",
        "##5192FF",
        "#GGGGGG",
        "+12345",
        "-12345",
        "not-a-color",
    ]

    for input in invalidInputs {
        #expect(SRGBComponents(hex: input) == nil, "Expected nil SRGBComponents for '\(input)'")
        #expect(Color(brandHex: input) == nil, "Expected nil Color for '\(input)'")
        #expect(CGColor.brandHex(input) == nil, "Expected nil CGColor for '\(input)'")
    }
}

private final class InvalidHexRecorder: @unchecked Sendable {
    private let lock = NSLock()
    private var messages: [String] = []

    func record(_ message: String) {
        lock.lock()
        defer { lock.unlock() }
        messages.append(message)
    }

    func snapshot() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        return messages
    }
}

private struct InvalidCustomSurfaceScheme: SurfaceScheme {
    let background = "not-a-hex"
    let surface = "#FFF"
    let surfaceContainer = ""
    let surfaceContainerHigh = "#12345678"
    let onSurface = "##111318"
    let onSurfaceVariant = "#GGGGGG"
    let border = catbird_Color.Border(subtle: "+12345", prominent: "-12345")
}

@Test func invalidHexTokensReturnDeterministicFallbackColors() {
    let expectedFallbackColor = SRGBComponents(red: 0, green: 0, blue: 0, opacity: 0).swiftUIColor
    let recorder = InvalidHexRecorder()

    let recordInvalidHex: @Sendable (String) -> Void = { recorder.record($0) }

    ColorTokenValidation.$onInvalidTokenHex.withValue(recordInvalidHex) {
        let customScheme: any SurfaceScheme = InvalidCustomSurfaceScheme()
        #expect(customScheme.backgroundColor == expectedFallbackColor)
        #expect(customScheme.surfaceColor == expectedFallbackColor)
        #expect(customScheme.surfaceContainerColor == expectedFallbackColor)
        #expect(customScheme.surfaceContainerHighColor == expectedFallbackColor)
        #expect(customScheme.onSurfaceColor == expectedFallbackColor)
        #expect(customScheme.onSurfaceVariantColor == expectedFallbackColor)

        expectCGColor(customScheme.backgroundCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(customScheme.surfaceCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(customScheme.surfaceContainerCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(
            customScheme.surfaceContainerHighCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(customScheme.onSurfaceCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(customScheme.onSurfaceVariantCGColor, red: 0, green: 0, blue: 0, alpha: 0)

        #expect(customScheme.border.subtleColor == expectedFallbackColor)
        #expect(customScheme.border.prominentColor == expectedFallbackColor)
        expectCGColor(customScheme.border.subtleCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(customScheme.border.prominentCGColor, red: 0, green: 0, blue: 0, alpha: 0)

        let invalidOnAccent = catbird_Color.OnAccent(light: "bad-light", dark: "#12345")
        #expect(invalidOnAccent.lightColor == expectedFallbackColor)
        #expect(invalidOnAccent.darkColor == expectedFallbackColor)
        #expect(invalidOnAccent.color(for: .light) == expectedFallbackColor)
        #expect(invalidOnAccent.color(for: .dim) == expectedFallbackColor)
        expectCGColor(invalidOnAccent.lightCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(invalidOnAccent.darkCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(invalidOnAccent.cgColor(for: .trueBlack), red: 0, green: 0, blue: 0, alpha: 0)

        let invalidPalette = catbird_Color.Palette(
            accentLight: "invalid-1",
            accentDark: "invalid-2",
            accentText: "invalid-3",
            accentTextDark: "invalid-4",
            gradientPartner: "invalid-5",
            onAccent: invalidOnAccent
        )
        #expect(invalidPalette.accentLightColor == expectedFallbackColor)
        #expect(invalidPalette.accentDarkColor == expectedFallbackColor)
        #expect(invalidPalette.accentTextColor == expectedFallbackColor)
        #expect(invalidPalette.accentTextDarkColor == expectedFallbackColor)
        #expect(invalidPalette.gradientPartnerColor == expectedFallbackColor)
        #expect(invalidPalette.accentColor(for: .light) == expectedFallbackColor)
        #expect(invalidPalette.accentTextColor(for: .dim) == expectedFallbackColor)
        #expect(invalidPalette.onAccentColor(for: .trueBlack) == expectedFallbackColor)

        expectCGColor(invalidPalette.accentLightCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(invalidPalette.accentDarkCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(invalidPalette.accentTextCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(invalidPalette.accentTextDarkCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(invalidPalette.gradientPartnerCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(
            invalidPalette.accentCGColor(for: .dim), red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(
            invalidPalette.accentTextCGColor(for: .light), red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(
            invalidPalette.onAccentCGColor(for: .light), red: 0, green: 0, blue: 0, alpha: 0)

        let invalidSemantic = catbird_Color.Semantic(
            success: "",
            warning: "#FFF",
            danger: "##FF3B30",
            encryptionShield: "not-a-color"
        )
        #expect(invalidSemantic.successColor == expectedFallbackColor)
        #expect(invalidSemantic.warningColor == expectedFallbackColor)
        #expect(invalidSemantic.dangerColor == expectedFallbackColor)
        #expect(invalidSemantic.encryptionShieldColor == expectedFallbackColor)
        expectCGColor(invalidSemantic.successCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(invalidSemantic.warningCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(invalidSemantic.dangerCGColor, red: 0, green: 0, blue: 0, alpha: 0)
        expectCGColor(
            invalidSemantic.encryptionShieldCGColor, red: 0, green: 0, blue: 0, alpha: 0)
    }

    let messages = recorder.snapshot()
    #expect(!messages.isEmpty)
    #expect(messages.contains(where: { $0.contains("not-a-hex") }))
    #expect(messages.contains(where: { $0.contains("invalid-1") }))
    #expect(messages.contains(where: { $0.contains("bad-light") }))
    #expect(messages.contains(where: { $0.contains("not-a-color") }))

    let validRecorder = InvalidHexRecorder()
    let recordValidCheck: @Sendable (String) -> Void = { validRecorder.record($0) }
    ColorTokenValidation.$onInvalidTokenHex.withValue(recordValidCheck) {
        #expect(Brand.color.catbird.accentLightColor == Color(brandHex: "#5192FF"))
        expectCGColor(
            Brand.color.catbird.accentLightCGColor,
            red: Double(0x51) / 255.0,
            green: Double(0x92) / 255.0,
            blue: 1.0
        )
    }
    #expect(validRecorder.snapshot().isEmpty)
}

// MARK: - Typed Color & CGColor Token Accessor Tests

@Test func paletteColorAndCGColorAccessorsMatchTokens() {
    let catbird = Brand.color.catbird

    #expect(catbird.accentLightColor == Color(brandHex: "#5192FF"))
    #expect(catbird.accentDarkColor == Color(brandHex: "#5192FF"))
    #expect(catbird.accentTextColor == Color(brandHex: "#005EFF"))
    #expect(catbird.accentTextDarkColor == Color(brandHex: "#5192FF"))
    #expect(catbird.gradientPartnerColor == Color(brandHex: "#7FAEFF"))

    #expect(catbird.accentColor(for: .light) == catbird.accentLightColor)
    #expect(catbird.accentColor(for: .dim) == catbird.accentDarkColor)
    #expect(catbird.accentColor(for: .trueBlack) == catbird.accentDarkColor)

    #expect(catbird.accentTextColor(for: .light) == catbird.accentTextColor)
    #expect(catbird.accentTextColor(for: .dim) == catbird.accentTextDarkColor)
    #expect(catbird.accentTextColor(for: .trueBlack) == catbird.accentTextDarkColor)

    #expect(catbird.onAccentColor(for: .light) == Color(brandHex: "#FFFFFF"))
    #expect(catbird.onAccentColor(for: .dim) == Color(brandHex: "#FFFFFF"))
    #expect(catbird.onAccentColor(for: .trueBlack) == Color(brandHex: "#FFFFFF"))

    expectCGColor(
        catbird.accentTextCGColor,
        red: 0.0,
        green: Double(0x5E) / 255.0,
        blue: 1.0
    )
    expectCGColor(
        catbird.accentCGColor(for: .dim),
        red: Double(0x51) / 255.0,
        green: Double(0x92) / 255.0,
        blue: 1.0
    )
    expectCGColor(
        catbird.onAccentCGColor(for: .light),
        red: 1.0,
        green: 1.0,
        blue: 1.0
    )

    // Verify all 7 palettes resolve cleanly without crashing
    for (_, palette) in Brand.color.all {
        for mode in ThemeMode.allCases {
            _ = palette.accentColor(for: mode)
            _ = palette.accentTextColor(for: mode)
            _ = palette.onAccentColor(for: mode)
            _ = palette.accentCGColor(for: mode)
            _ = palette.accentTextCGColor(for: mode)
            _ = palette.onAccentCGColor(for: mode)
        }
    }
}

@Test func semanticAndBorderColorAccessorsMatchTokens() {
    let semantic = Brand.color.semantic
    #expect(semantic.successColor == Color(brandHex: "#34C759"))
    #expect(semantic.warningColor == Color(brandHex: "#FF9F0A"))
    #expect(semantic.dangerColor == Color(brandHex: "#FF3B30"))
    #expect(semantic.encryptionShieldColor == Color(brandHex: "#34C759"))

    expectCGColor(
        semantic.dangerCGColor,
        red: 1.0,
        green: Double(0x3B) / 255.0,
        blue: Double(0x30) / 255.0
    )

    let dimBorder = Brand.color.border(for: .dim)
    #expect(dimBorder.subtleColor == Color(brandHex: "#323540"))
    #expect(dimBorder.prominentColor == Color(brandHex: "#6E7280"))
    expectCGColor(
        dimBorder.subtleCGColor,
        red: Double(0x32) / 255.0,
        green: Double(0x35) / 255.0,
        blue: Double(0x40) / 255.0
    )
}

@Test func surfaceSchemeColorAndCGColorAccessorsWorkAcrossAllModes() {
    let light = Brand.color.scheme(for: .light)
    #expect(light.backgroundColor == Color(brandHex: "#FFFFFF"))
    #expect(light.surfaceColor == Color(brandHex: "#F2F2F7"))
    #expect(light.surfaceContainerColor == Color(brandHex: "#FFFFFF"))
    #expect(light.surfaceContainerHighColor == Color(brandHex: "#F2F2F7"))
    #expect(light.onSurfaceColor == Color(brandHex: "#111318"))
    #expect(light.onSurfaceVariantColor == Color(brandHex: "#5C5F66"))
    expectCGColor(light.backgroundCGColor, red: 1.0, green: 1.0, blue: 1.0)

    let dim = Brand.color.scheme(for: .dim)
    #expect(dim.backgroundColor == Color(brandHex: "#111318"))
    #expect(dim.surfaceColor == Color(brandHex: "#1D1F26"))
    #expect(dim.surfaceContainerColor == Color(brandHex: "#23252D"))
    #expect(dim.surfaceContainerHighColor == Color(brandHex: "#2A2D36"))
    #expect(dim.onSurfaceColor == Color(brandHex: "#E6E6EC"))
    #expect(dim.onSurfaceVariantColor == Color(brandHex: "#A8A8B0"))
    expectCGColor(
        dim.surfaceCGColor,
        red: Double(0x1D) / 255.0,
        green: Double(0x1F) / 255.0,
        blue: Double(0x26) / 255.0
    )

    let trueBlack = Brand.color.scheme(for: .trueBlack)
    #expect(trueBlack.backgroundColor == Color(brandHex: "#000000"))
    #expect(trueBlack.surfaceColor == Color(brandHex: "#0A0A0A"))
    #expect(trueBlack.surfaceContainerColor == Color(brandHex: "#121212"))
    #expect(trueBlack.surfaceContainerHighColor == Color(brandHex: "#1A1A1A"))
    #expect(trueBlack.onSurfaceColor == Color(brandHex: "#F5F5F7"))
    #expect(trueBlack.onSurfaceVariantColor == Color(brandHex: "#8E8E93"))
    expectCGColor(trueBlack.backgroundCGColor, red: 0.0, green: 0.0, blue: 0.0)
}

// MARK: - Motion Animation Resolver Tests

@Test func motionBindingsResolveStandardAnimationsForAllFiveIntents() {
    #expect(Brand.motion.instant.animation(reduceMotion: false) == .smooth(duration: 0.15))
    #expect(
        Brand.motion.enter.animation(reduceMotion: false)
            == .spring(response: 0.35, dampingFraction: 0.85))
    #expect(Brand.motion.exit.animation(reduceMotion: false) == .easeOut(duration: 0.22))
    #expect(
        Brand.motion.emphasis.animation(reduceMotion: false)
            == .spring(response: 0.4, dampingFraction: 0.65))
    #expect(
        Brand.motion.gesture.animation(reduceMotion: false)
            == .interactiveSpring(response: 0.15, dampingFraction: 0.86))

    #expect(Brand.motion.instant.standardAnimation == .smooth(duration: 0.15))
    #expect(Brand.motion.enter.standardAnimation == .spring(response: 0.35, dampingFraction: 0.85))
    #expect(Brand.motion.exit.standardAnimation == .easeOut(duration: 0.22))
    #expect(
        Brand.motion.emphasis.standardAnimation == .spring(response: 0.4, dampingFraction: 0.65))
    #expect(
        Brand.motion.gesture.standardAnimation
            == .interactiveSpring(response: 0.15, dampingFraction: 0.86))
}

@Test func motionBindingsResolveReduceMotionFallbacksForAllFiveIntents() {
    // instant: crossfade (0.15s) -> easeInOut(duration: 0.15)
    #expect(Brand.motion.instant.animation(reduceMotion: true) == .easeInOut(duration: 0.15))
    // enter: linear (0.2s) -> linear(duration: 0.2)
    #expect(Brand.motion.enter.animation(reduceMotion: true) == .linear(duration: 0.2))
    // exit: linear (0.18s) -> linear(duration: 0.18)
    #expect(Brand.motion.exit.animation(reduceMotion: true) == .linear(duration: 0.18))
    // emphasis: linear (0.2s) -> linear(duration: 0.2)
    #expect(Brand.motion.emphasis.animation(reduceMotion: true) == .linear(duration: 0.2))
    // gesture: none (0.0s) -> nil
    #expect(Brand.motion.gesture.animation(reduceMotion: true) == nil)
}

// MARK: - Material Resolver Tests

@Test func materialBindingsMapSubtleRegularAndStrongToSwiftUIMaterials() {
    #expect(Brand.material.subtle.materialKind == .thin)
    #expect(Brand.material.regular.materialKind == .regular)
    #expect(Brand.material.strong.materialKind == .thick)

    // Verify typed SwiftUI.Material properties resolve cleanly
    let _: Material = Brand.material.subtle.swiftUIMaterial
    let _: Material = Brand.material.regular.swiftUIMaterial
    let _: Material = Brand.material.strong.swiftUIMaterial

    let unknown = catbird_Material.GlassBinding(
        iosSwiftUIMaterial: ".unknownMaterial",
        androidElevationDp: 0,
        androidSurfaceRole: "surface",
        webBackdropFilter: "none"
    )
    #expect(unknown.materialKind == nil)
    let _: Material = unknown.swiftUIMaterial
}
