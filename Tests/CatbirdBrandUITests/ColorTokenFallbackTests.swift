import CatbirdBrand
import CoreGraphics
import Foundation
import SwiftUI
import Testing

@testable import CatbirdBrandUI

// MARK: - Helpers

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

// MARK: - Invalid Hex Fallback Tests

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
