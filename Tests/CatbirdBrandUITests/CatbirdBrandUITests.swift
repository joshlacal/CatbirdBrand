import CatbirdBrand
import CoreGraphics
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

@Test func sRGBHexParsingHandlesWhitespacePaddingAndLowercaseHex() {
    let tabAndCRLF = SRGBComponents(hex: "\t\r\n #a1B2c3 \t\n", opacity: 0.25)
    #expect(tabAndCRLF?.red == Double(0xA1) / 255.0)
    #expect(tabAndCRLF?.green == Double(0xB2) / 255.0)
    #expect(tabAndCRLF?.blue == Double(0xC3) / 255.0)
    #expect(tabAndCRLF?.opacity == 0.25)

    let paddedNoHash = SRGBComponents(hex: "  deadBE  ")
    #expect(paddedNoHash?.red == Double(0xDE) / 255.0)
    #expect(paddedNoHash?.green == Double(0xAD) / 255.0)
    #expect(paddedNoHash?.blue == Double(0xBE) / 255.0)

    let unicodeWrapped = SRGBComponents(hex: "\u{00A0}#5192FF\u{2003}", opacity: 0.75)
    #expect(unicodeWrapped?.red == Double(0x51) / 255.0)
    #expect(unicodeWrapped?.green == Double(0x92) / 255.0)
    #expect(unicodeWrapped?.blue == 1.0)
    #expect(unicodeWrapped?.opacity == 0.75)

    let unicodeMixed = SRGBComponents(hex: " \u{2003}\t005EFF\n\u{00A0} ")
    #expect(unicodeMixed?.red == 0.0)
    #expect(unicodeMixed?.green == Double(0x5E) / 255.0)
    #expect(unicodeMixed?.blue == 1.0)

    #expect(Color(brandHex: "\u{00A0}#5192FF\u{2003}") == Color(brandHex: "#5192FF"))
    if let cg = CGColor.brandHex("\u{00A0}#5192FF\u{2003}") {
        expectCGColor(cg, red: Double(0x51) / 255.0, green: Double(0x92) / 255.0, blue: 1.0)
    } else {
        Issue.record("Expected valid CGColor for Unicode whitespace-padded hex")
    }

    for malformed in [
        "   ",
        "\t\n",
        "\u{00A0}\u{2003}",
        "#\u{00A0}5192FF",
        "#51\u{2003}92FF",
        "# 5192FF",
        "#51 92FF",
        "#5192FF#",
    ] {
        #expect(SRGBComponents(hex: malformed) == nil, "Expected nil for '\(malformed)'")
    }
}

@Test func bundledTokenCGColorsReuseCachedInstances() {
    let catbird = Brand.color.catbird
    #expect(catbird.accentLightCGColor === catbird.accentLightCGColor)
    #expect(catbird.accentLightCGColor === catbird.accentDarkCGColor)
    #expect(
        Brand.color.semantic.successCGColor === Brand.color.semantic.encryptionShieldCGColor)
    #expect(Brand.color.border(for: .dim).subtleCGColor === Brand.color.dim.border.subtleCGColor)
    #expect(
        Brand.color.scheme(for: .light).backgroundCGColor === Brand.color.light.backgroundCGColor)
    #expect(
        Brand.color.resolvedScheme(for: .light).backgroundCGColor
            === Brand.color.light.backgroundCGColor)

    for (_, palette) in Brand.color.all {
        #expect(palette.accentLightCGColor === palette.accentLightCGColor)
        #expect(palette.accentDarkCGColor === palette.accentDarkCGColor)
        #expect(palette.accentTextCGColor === palette.accentTextCGColor)
        #expect(palette.accentTextDarkCGColor === palette.accentTextDarkCGColor)
        #expect(palette.gradientPartnerCGColor === palette.gradientPartnerCGColor)
        #expect(palette.onAccent.lightCGColor === palette.onAccent.lightCGColor)
        #expect(palette.onAccent.darkCGColor === palette.onAccent.darkCGColor)
    }

    for mode in ThemeMode.allCases {
        let legacyScheme = Brand.color.scheme(for: mode)
        let resolvedScheme = Brand.color.resolvedScheme(for: mode)
        #expect(legacyScheme.backgroundCGColor === resolvedScheme.backgroundCGColor)
        #expect(resolvedScheme.backgroundCGColor === resolvedScheme.backgroundCGColor)
        #expect(resolvedScheme.surfaceCGColor === resolvedScheme.surfaceCGColor)
        #expect(resolvedScheme.surfaceContainerCGColor === resolvedScheme.surfaceContainerCGColor)
        #expect(
            resolvedScheme.surfaceContainerHighCGColor
                === resolvedScheme.surfaceContainerHighCGColor)
        #expect(resolvedScheme.onSurfaceCGColor === resolvedScheme.onSurfaceCGColor)
        #expect(resolvedScheme.onSurfaceVariantCGColor === resolvedScheme.onSurfaceVariantCGColor)
        #expect(resolvedScheme.border.subtleCGColor === resolvedScheme.border.subtleCGColor)
        #expect(resolvedScheme.border.prominentCGColor === resolvedScheme.border.prominentCGColor)
    }
}

@Test func customNonBundledHexTokensFallBackToParsing() {
    let customBorder = catbird_Color.Border(subtle: "#123456", prominent: "abcdef")
    #expect(customBorder.subtleColor == Color(brandHex: "#123456"))
    #expect(customBorder.prominentColor == Color(brandHex: "#ABCDEF"))
    expectCGColor(
        customBorder.subtleCGColor,
        red: Double(0x12) / 255.0,
        green: Double(0x34) / 255.0,
        blue: Double(0x56) / 255.0
    )
    expectCGColor(
        customBorder.prominentCGColor,
        red: Double(0xAB) / 255.0,
        green: Double(0xCD) / 255.0,
        blue: Double(0xEF) / 255.0
    )

    let customScheme = ResolvedSurfaceScheme(
        background: "  #789ABC\t\n",
        surface: "#2468AC",
        surfaceContainer: "#13579B",
        surfaceContainerHigh: "#0F1E2D",
        onSurface: "#FEDCBA",
        onSurfaceVariant: "#987654",
        border: customBorder
    )
    #expect(customScheme.backgroundColor == Color(brandHex: "#789ABC"))
    expectCGColor(
        customScheme.backgroundCGColor,
        red: Double(0x78) / 255.0,
        green: Double(0x9A) / 255.0,
        blue: Double(0xBC) / 255.0
    )
}

@Test func materialBindingsSupportWhitespacePaddedInputs() {
    let cases: [(String, GlassMaterialKind)] = [
        ("  .ultraThinMaterial \n", .ultraThin),
        ("\t.thinMaterial", .thin),
        (".regularMaterial  ", .regular),
        ("\r\n.thickMaterial\r\n", .thick),
        (" .ultraThickMaterial ", .ultraThick),
    ]

    for (rawMaterial, expected) in cases {
        let binding = catbird_Material.GlassBinding(
            iosSwiftUIMaterial: rawMaterial,
            androidElevationDp: 0,
            androidSurfaceRole: "surface",
            webBackdropFilter: "none"
        )
        #expect(binding.materialKind == expected)
        let _: Material = binding.swiftUIMaterial
    }

    let blank = catbird_Material.GlassBinding(
        iosSwiftUIMaterial: "   \t\n ",
        androidElevationDp: 0,
        androidSurfaceRole: "surface",
        webBackdropFilter: "none"
    )
    #expect(blank.materialKind == nil)
    let _: Material = blank.swiftUIMaterial
}
