import CatbirdBrand
import Foundation
import Testing

// MARK: - WCAG 2.1 sRGB Contrast Helper

private func relativeLuminance(hex: String) -> Double {
    let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "# "))
    precondition(cleaned.count == 6, "Expected 6-digit hex, got \(hex)")
    let value = UInt32(cleaned, radix: 16)!
    let r = Double((value >> 16) & 0xFF) / 255.0
    let g = Double((value >> 8) & 0xFF) / 255.0
    let b = Double(value & 0xFF) / 255.0

    func linearize(_ c: Double) -> Double {
        c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
    }

    return 0.2126 * linearize(r) + 0.7152 * linearize(g) + 0.0722 * linearize(b)
}

private func contrastRatio(_ fg: String, on bg: String) -> Double {
    let l1 = relativeLuminance(hex: fg)
    let l2 = relativeLuminance(hex: bg)
    let lighter = max(l1, l2)
    let darker = min(l1, l2)
    return (lighter + 0.05) / (darker + 0.05)
}

// MARK: - Core Token Parity Tests

@Test func packageVersionMatchesSchemaUpgrade() {
    #expect(Brand.version == "0.2.2")
}

@Test func singlePassSnapshotDecodesAllModulesAndVersionFromTokensData() throws {
    struct SinglePassSnapshot: Decodable {
        let color: catbird_Color.Module
        let space: catbird_Space.Module
        let radius: catbird_Radius.Module
        let control: catbird_Control.Module
        let type: catbird_Type.Module
        let motion: catbird_Motion.Module
        let material: catbird_Material.Module
        let version: String?
    }

    let decoded = try JSONDecoder().decode(SinglePassSnapshot.self, from: Brand.tokensData)

    #expect(Brand.color == decoded.color)
    #expect(Brand.space == decoded.space)
    #expect(Brand.radius == decoded.radius)
    #expect(Brand.control == decoded.control)
    #expect(Brand.type == decoded.type)
    #expect(Brand.motion == decoded.motion)
    #expect(Brand.material == decoded.material)
    #expect(Brand.version == (decoded.version ?? "unknown"))
}

@Test func catbirdAccentMatchesSpec() {
    #expect(Brand.color.catbird.accentLight == "#5192FF")
    #expect(Brand.color.catbird.accentDark == "#5192FF")
    #expect(Brand.color.catbird.gradientPartner == "#7FAEFF")
    // White-on-blue rule: #FFFFFF clears >= 3.0:1 on #5192FF (3.04:1), never dark ink on Catbird blue.
    #expect(Brand.color.catbird.onAccent.light == "#FFFFFF")
    #expect(Brand.color.catbird.onAccent.dark == "#FFFFFF")
}

@Test func catbirdTextAccentIsAANormalSafe() {
    // #005EFF clears WCAG AA-normal (≥4.5:1) on light canvas (#FFFFFF) and card (#F2F2F7).
    #expect(Brand.color.catbird.accentText == "#005EFF")
    #expect(Brand.color.catbird.accentTextDark == "#5192FF")
}

@Test func displayRoleIsExtendedWidth() {
    #expect(Brand.type.display.widthPercent == 125)
    #expect(Brand.type.display.weight == 800)
    #expect(Brand.type.headline.widthPercent == 100)
    #expect(Brand.type.body.widthPercent == 100)
}

@Test func wordmarkIsTheOnlyWeight900() {
    #expect(Brand.type.wordmark.weight == 900)
    #expect(Brand.type.display.weight == 800)
    #expect(Brand.type.headline.weight == 700)
}

@Test func measureTokensMatchCanonicalContract() {
    let measure = Brand.type.measure

    #expect(measure.lineSpacingEmDelta == 1.5)
    #expect(measure.macOSReadingBodyScale == 0.882)

    #expect(measure.feed.targetEm == 30.5)
    #expect(measure.feed.rowChromePt == 78)
    #expect(measure.feed.minPt == 520)
    #expect(measure.feed.maxPt == 740)

    #expect(measure.prose.targetEm == 31.0)
    #expect(measure.prose.rowChromePt == 32)
    #expect(measure.prose.minPt == 480)
    #expect(measure.prose.maxPt == 680)

    #expect(measure.form.targetEm == 27.5)
    #expect(measure.form.rowChromePt == 32)
    #expect(measure.form.minPt == 440)
    #expect(measure.form.maxPt == 560)

    #expect(measure.wide.targetEm == 40.5)
    #expect(measure.wide.rowChromePt == 32)
    #expect(measure.wide.minPt == 720)
    #expect(measure.wide.maxPt == 800)
}

@Test func measureFormulaResolvesExpectedFourPointWidths() {
    let measure = Brand.type.measure

    // iPad default (17pt body)
    #expect(measure.feed.resolvedWidthPt(bodyPt: 17.0) == 596)
    #expect(measure.prose.resolvedWidthPt(bodyPt: 17.0) == 560)
    #expect(measure.form.resolvedWidthPt(bodyPt: 17.0) == 500)
    #expect(measure.wide.resolvedWidthPt(bodyPt: 17.0) == 720)

    // iPad custom sizes & AX1
    #expect(measure.feed.resolvedWidthPt(bodyPt: 14.45) == 520)
    #expect(measure.feed.resolvedWidthPt(bodyPt: 19.55) == 676)
    #expect(measure.feed.resolvedWidthPt(bodyPt: 28.0) == 740)
    #expect(measure.prose.resolvedWidthPt(bodyPt: 28.0) == 680)
    #expect(measure.form.resolvedWidthPt(bodyPt: 28.0) == 560)
    #expect(measure.wide.resolvedWidthPt(bodyPt: 28.0) == 800)

    // Line-spacing delta at iPad default (17pt)
    #expect(measure.feed.resolvedWidthPt(bodyPt: 17.0, lineSpacingMultiplier: 0.85) == 572)
    #expect(measure.feed.resolvedWidthPt(bodyPt: 17.0, lineSpacingMultiplier: 1.2) == 624)

    // Native macOS reading body (~15pt = 17pt * 0.882)
    let macReadingPt = measure.macOSReadingBodyPt()
    #expect(measure.feed.resolvedWidthPt(bodyPt: 15.0) == 536)
    #expect(measure.feed.resolvedWidthPt(bodyPt: macReadingPt) == 536)
    #expect(measure.prose.resolvedWidthPt(bodyPt: 15.0) == 496)
    #expect(measure.prose.resolvedWidthPt(bodyPt: macReadingPt) == 496)
    #expect(measure.form.resolvedWidthPt(bodyPt: 15.0) == 444)
    #expect(measure.form.resolvedWidthPt(bodyPt: macReadingPt) == 444)
    #expect(measure.wide.resolvedWidthPt(bodyPt: 15.0) == 720)
    #expect(measure.wide.resolvedWidthPt(bodyPt: macReadingPt) == 720)
}

@Test func radiusScaleMatchesAdoptedInAppScale() {
    #expect(Brand.radius.xs == 4)
    #expect(Brand.radius.sm == 8)
    #expect(Brand.radius.md == 12)
    #expect(Brand.radius.lg == 16)
    #expect(Brand.radius.xl == 24)
    #expect(Brand.radius.pill == 9999)
    #expect(Brand.radius.full == 9999)
}

@Test func spacingIsFourPointGrid() {
    #expect(Brand.space.fine == 2)
    #expect(Brand.space.s1 == 4)
    #expect(Brand.space.s2 == 8)
    #expect(Brand.space.s3 == 12)
    #expect(Brand.space.s4 == 16)
    #expect(Brand.space.s6 == 24)
    #expect(Brand.space.s16 == 64)
}

@Test func controlHeightsAndAvatarSizesAreTyped() {
    #expect(Brand.control.height.sm == 32)
    #expect(Brand.control.height.md == 40)
    #expect(Brand.control.height.lg == 48)
    #expect(Brand.control.height.minHitTarget == 44)

    #expect(Brand.control.avatar.xs == 24)
    #expect(Brand.control.avatar.sm == 32)
    #expect(Brand.control.avatar.md == 40)
    #expect(Brand.control.avatar.lg == 48)
    #expect(Brand.control.avatar.xl == 64)
    #expect(Brand.control.avatar.xxl == 96)
}

@Test func semanticsAreShared() {
    #expect(Brand.color.semantic.success == "#34C759")
    #expect(Brand.color.semantic.encryptionShield == "#34C759")
    #expect(Brand.color.semantic.danger == "#FF3B30")
    #expect(Brand.color.semantic.warning == "#FF9F0A")
}

@Test func lightDimAndTrueBlackSchemesAndBordersAreTyped() {
    // Light
    #expect(Brand.color.light.canvas == "#FFFFFF")
    #expect(Brand.color.light.card == "#F2F2F7")
    #expect(Brand.color.light.elevated == "#FFFFFF")
    #expect(Brand.color.light.grouped == "#F2F2F7")
    #expect(Brand.color.light.border == Brand.color.border.light)
    #expect(Brand.color.border.light.subtle == "#D1D1D6")
    #expect(Brand.color.border.light.prominent == "#76767B")

    // Dim
    #expect(Brand.color.dim.background == "#111318")
    #expect(Brand.color.dim.surface == "#1D1F26")
    #expect(Brand.color.dim.surfaceContainer == "#23252D")
    #expect(Brand.color.dim.surfaceContainerHigh == "#2A2D36")
    #expect(Brand.color.dim.border == Brand.color.border.dim)
    #expect(Brand.color.border.dim.subtle == "#323540")
    #expect(Brand.color.border.dim.prominent == "#6E7280")

    // True Black
    #expect(Brand.color.trueBlack.background == "#000000")
    #expect(Brand.color.trueBlack.surface == "#0A0A0A")
    #expect(Brand.color.trueBlack.surfaceContainer == "#121212")
    #expect(Brand.color.trueBlack.surfaceContainerHigh == "#1A1A1A")
    #expect(Brand.color.trueBlack.border == Brand.color.border.trueBlack)
    #expect(Brand.color.border.trueBlack.subtle == "#262629")
    #expect(Brand.color.border.trueBlack.prominent == "#636366")
}

@Test func sevenPalettesExist() {
    #expect(Brand.color.all.count == 7)
    #expect(Brand.color.all["catbird"]?.accentLight == "#5192FF")
}

@Test func onAccentFollowsWhitePreferencePolicy() {
    // White (#FFFFFF) is used whenever white clears WCAG AA UI/Large (>= 3.0:1);
    // dark ink (#0B0D12) is reserved strictly for bright pastels where white < 3.0:1.
    for (name, palette) in Brand.color.all {
        let whiteLight = contrastRatio("#FFFFFF", on: palette.accentLight)
        let expectedLight = whiteLight >= 3.0 ? "#FFFFFF" : "#0B0D12"
        #expect(
            palette.onAccent.light == expectedLight,
            "\(name) onAccent.light should be \(expectedLight) (white ratio \(String(format: "%.2f", whiteLight)):1)"
        )

        let whiteDark = contrastRatio("#FFFFFF", on: palette.accentDark)
        let expectedDark = whiteDark >= 3.0 ? "#FFFFFF" : "#0B0D12"
        #expect(
            palette.onAccent.dark == expectedDark,
            "\(name) onAccent.dark should be \(expectedDark) (white ratio \(String(format: "%.2f", whiteDark)):1)"
        )
    }

    // Explicit per-palette guards (light)
    #expect(Brand.color.catbird.onAccent.light == "#FFFFFF")
    #expect(Brand.color.twilight.onAccent.light == "#FFFFFF")
    #expect(Brand.color.lavender.onAccent.light == "#FFFFFF")
    #expect(Brand.color.dusk.onAccent.light == "#FFFFFF")
    #expect(Brand.color.midnight.onAccent.light == "#FFFFFF")
    #expect(Brand.color.sunrise.onAccent.light == "#0B0D12")
    #expect(Brand.color.aurora.onAccent.light == "#0B0D12")

    // Explicit per-palette guards (dark)
    #expect(Brand.color.catbird.onAccent.dark == "#FFFFFF")
    #expect(Brand.color.midnight.onAccent.dark == "#FFFFFF")
    #expect(Brand.color.twilight.onAccent.dark == "#0B0D12")
    #expect(Brand.color.lavender.onAccent.dark == "#0B0D12")
    #expect(Brand.color.sunrise.onAccent.dark == "#0B0D12")
    #expect(Brand.color.aurora.onAccent.dark == "#0B0D12")
    #expect(Brand.color.dusk.onAccent.dark == "#0B0D12")
}

@Test func allSevenPalettesPassWCAGAcrossAllThreeModes() {
    let light = Brand.color.light
    let dim = Brand.color.dim
    let black = Brand.color.trueBlack

    for (name, palette) in Brand.color.all {
        // Light mode text accent (>= 4.5:1), onAccent ink (>= 3.0:1 UI/Large),
        // and High Contrast deepened solid fill (#FFFFFF on accentText >= 4.5:1)
        #expect(
            contrastRatio(palette.accentText, on: light.canvas) >= 4.5,
            "\(name) accentText on light.canvas")
        #expect(
            contrastRatio(palette.accentText, on: light.card) >= 4.5,
            "\(name) accentText on light.card")
        #expect(
            contrastRatio(palette.accentText, on: light.surfaceContainer) >= 4.5,
            "\(name) accentText on light.surfaceContainer")
        #expect(
            contrastRatio(palette.onAccent.light, on: palette.accentLight) >= 3.0,
            "\(name) onAccent.light")
        #expect(
            contrastRatio("#FFFFFF", on: palette.accentText) >= 4.5,
            "\(name) High Contrast #FFFFFF on accentText")

        // Dim mode text accent (>= 4.5:1) & onAccent ink (>= 3.0:1 UI/Large)
        #expect(
            contrastRatio(palette.accentTextDark, on: dim.background) >= 4.5,
            "\(name) accentTextDark on dim.background")
        #expect(
            contrastRatio(palette.accentTextDark, on: dim.surface) >= 4.5,
            "\(name) accentTextDark on dim.surface")
        #expect(
            contrastRatio(palette.accentTextDark, on: dim.surfaceContainer) >= 4.5,
            "\(name) accentTextDark on dim.surfaceContainer")
        #expect(
            contrastRatio(palette.onAccent.dark, on: palette.accentDark) >= 3.0,
            "\(name) onAccent.dark")

        // True Black mode text accent (>= 4.5:1)
        #expect(
            contrastRatio(palette.accentTextDark, on: black.background) >= 4.5,
            "\(name) accentTextDark on trueBlack.background")
        #expect(
            contrastRatio(palette.accentTextDark, on: black.surface) >= 4.5,
            "\(name) accentTextDark on trueBlack.surface")
        #expect(
            contrastRatio(palette.accentTextDark, on: black.surfaceContainer) >= 4.5,
            "\(name) accentTextDark on trueBlack.surfaceContainer")
        #expect(
            contrastRatio(palette.accentTextDark, on: black.surfaceContainerHigh) >= 4.5,
            "\(name) accentTextDark on trueBlack.surfaceContainerHigh")
    }

    // Neutral text & prominent borders
    #expect(contrastRatio(light.onSurface, on: light.card) >= 4.5)
    #expect(contrastRatio(light.onSurfaceVariant, on: light.card) >= 4.5)
    #expect(contrastRatio(light.onSurface, on: light.surfaceContainer) >= 4.5)
    #expect(contrastRatio(light.onSurfaceVariant, on: light.surfaceContainer) >= 4.5)
    #expect(contrastRatio(dim.onSurface, on: dim.surfaceContainer) >= 4.5)
    #expect(contrastRatio(dim.onSurfaceVariant, on: dim.surfaceContainer) >= 4.5)
    #expect(contrastRatio(dim.onSurface, on: dim.surfaceContainerHigh) >= 4.5)
    #expect(contrastRatio(dim.onSurfaceVariant, on: dim.surfaceContainerHigh) >= 4.5)
    #expect(contrastRatio(black.onSurface, on: black.surfaceContainer) >= 4.5)
    #expect(contrastRatio(black.onSurfaceVariant, on: black.surfaceContainer) >= 4.5)
    #expect(contrastRatio(black.onSurface, on: black.surfaceContainerHigh) >= 4.5)
    #expect(contrastRatio(black.onSurfaceVariant, on: black.surfaceContainerHigh) >= 4.5)

    #expect(contrastRatio(light.border.prominent, on: light.card) >= 3.0)
    #expect(contrastRatio(light.border.prominent, on: light.surfaceContainer) >= 3.0)
    #expect(contrastRatio(dim.border.prominent, on: dim.surfaceContainer) >= 3.0)
    #expect(contrastRatio(black.border.prominent, on: black.surfaceContainer) >= 3.0)
}

@Test func motionStructuredNumericBindingsPresent() {
    #expect(Brand.motion.instant.kind == "smooth")
    #expect(Brand.motion.instant.duration == 0.15)
    #expect(Brand.motion.instant.response == nil)
    #expect(Brand.motion.instant.dampingFraction == nil)
    #expect(Brand.motion.instant.reduceMotionFallback == "crossfade")
    #expect(Brand.motion.instant.reduceMotionDuration == 0.15)
    #expect(Brand.motion.instant.cssDurationMs == 150)

    #expect(Brand.motion.enter.kind == "spring")
    #expect(Brand.motion.enter.duration == nil)
    #expect(Brand.motion.enter.response == 0.35)
    #expect(Brand.motion.enter.dampingFraction == 0.85)
    #expect(Brand.motion.enter.reduceMotionFallback == "linear")
    #expect(Brand.motion.enter.reduceMotionDuration == 0.2)
    #expect(Brand.motion.enter.cssDurationMs == 350)

    #expect(Brand.motion.exit.kind == "easeOut")
    #expect(Brand.motion.exit.duration == 0.22)
    #expect(Brand.motion.exit.response == nil)
    #expect(Brand.motion.exit.reduceMotionFallback == "linear")
    #expect(Brand.motion.exit.reduceMotionDuration == 0.18)

    #expect(Brand.motion.emphasis.kind == "spring")
    #expect(Brand.motion.emphasis.response == 0.4)
    #expect(Brand.motion.emphasis.dampingFraction == 0.65)
    #expect(Brand.motion.emphasis.reduceMotionFallback == "linear")
    #expect(Brand.motion.emphasis.reduceMotionDuration == 0.2)

    #expect(Brand.motion.gesture.kind == "interactiveSpring")
    #expect(Brand.motion.gesture.response == 0.15)
    #expect(Brand.motion.gesture.dampingFraction == 0.86)
    #expect(Brand.motion.gesture.reduceMotionFallback == "none")
    #expect(Brand.motion.gesture.reduceMotionDuration == 0.0)
}

@Test func materialBindingsPresent() {
    #expect(Brand.material.regular.iosSwiftUIMaterial == ".regularMaterial")
    #expect(Brand.material.regular.androidElevationDp == 3)
}

@Test func measureModuleHelperDelegatesWithInstanceDelta() {
    let measure = Brand.type.measure
    #expect(measure.resolvedWidthPt(for: measure.feed, bodyPt: 17.0) == 596)
    #expect(
        measure.resolvedWidthPt(for: measure.feed, bodyPt: 17.0, lineSpacingMultiplier: 0.85) == 572
    )
    #expect(
        measure.resolvedWidthPt(for: measure.feed, bodyPt: 17.0, lineSpacingMultiplier: 1.2) == 624)

    let customMeasure = catbird_Type.Measure(
        lineSpacingEmDelta: 2.0,
        macOSReadingBodyScale: measure.macOSReadingBodyScale,
        feed: measure.feed,
        prose: measure.prose,
        form: measure.form,
        wide: measure.wide
    )
    // 17.0 * (30.5 + 2.0) + 78 = 630.5 -> rounded to 4pt = 632
    #expect(
        customMeasure.resolvedWidthPt(
            for: customMeasure.feed, bodyPt: 17.0, lineSpacingMultiplier: 1.2) == 632)
}

@Test func surfaceSchemeProtocolUnifiesLightDimAndTrueBlackModes() {
    let lightScheme: any SurfaceScheme = Brand.color.scheme(for: .light)
    #expect(lightScheme.background == Brand.color.light.canvas)
    #expect(lightScheme.surface == Brand.color.light.card)
    #expect(lightScheme.surfaceContainer == Brand.color.light.grouped)
    #expect(lightScheme.surfaceContainerHigh == Brand.color.light.elevated)
    #expect(lightScheme.background == "#FFFFFF")
    #expect(lightScheme.surface == "#F2F2F7")
    #expect(lightScheme.surfaceContainer == "#F2F2F7")
    #expect(lightScheme.surfaceContainerHigh == "#FFFFFF")
    #expect(lightScheme.onSurface == "#111318")
    #expect(lightScheme.onSurfaceVariant == "#5C5F66")
    #expect(lightScheme.border == Brand.color.border(for: .light))
    #expect(lightScheme.border.subtle == "#D1D1D6")
    #expect(lightScheme.border.prominent == "#76767B")

    let dimScheme: any SurfaceScheme = Brand.color.scheme(for: .dim)
    #expect(dimScheme.background == "#111318")
    #expect(dimScheme.surface == "#1D1F26")
    #expect(dimScheme.surfaceContainer == "#23252D")
    #expect(dimScheme.surfaceContainerHigh == "#2A2D36")
    #expect(dimScheme.onSurface == "#E6E6EC")
    #expect(dimScheme.onSurfaceVariant == "#A8A8B0")
    #expect(dimScheme.border == Brand.color.border(for: .dim))
    #expect(dimScheme.border.subtle == "#323540")
    #expect(dimScheme.border.prominent == "#6E7280")

    let trueBlackScheme: any SurfaceScheme = Brand.color.scheme(for: .trueBlack)
    #expect(trueBlackScheme.background == "#000000")
    #expect(trueBlackScheme.surface == "#0A0A0A")
    #expect(trueBlackScheme.surfaceContainer == "#121212")
    #expect(trueBlackScheme.surfaceContainerHigh == "#1A1A1A")
    #expect(trueBlackScheme.onSurface == "#F5F5F7")
    #expect(trueBlackScheme.onSurfaceVariant == "#8E8E93")
    #expect(trueBlackScheme.border == Brand.color.border(for: .trueBlack))
    #expect(trueBlackScheme.border.subtle == "#262629")
    #expect(trueBlackScheme.border.prominent == "#636366")

    #expect(ThemeMode.allCases == [.light, .dim, .trueBlack])
}

@Test func legacySchemeCallerPreservesExistentialSignatureAndConcreteRuntimeTypes() {
    let legacyLookup: (ThemeMode) -> any SurfaceScheme = Brand.color.scheme(for:)

    let lightScheme = legacyLookup(.light)
    let dimScheme = legacyLookup(.dim)
    let trueBlackScheme = legacyLookup(.trueBlack)

    #expect((lightScheme as? catbird_Color.LightScheme) == Brand.color.light)
    #expect((dimScheme as? catbird_Color.DarkScheme) == Brand.color.dim)
    #expect((trueBlackScheme as? catbird_Color.DarkScheme) == Brand.color.trueBlack)
}

@Test func resolvedSurfaceSchemeIsConcreteAndMatchesSourceSchemesAcrossAllModes() {
    let light: ResolvedSurfaceScheme = Brand.color.resolvedScheme(for: .light)
    #expect(light == ResolvedSurfaceScheme(Brand.color.light))
    #expect(light.background == Brand.color.light.canvas)
    #expect(light.surface == Brand.color.light.card)
    #expect(light.surfaceContainer == Brand.color.light.grouped)
    #expect(light.surfaceContainerHigh == Brand.color.light.elevated)
    #expect(light.onSurface == Brand.color.light.onSurface)
    #expect(light.onSurfaceVariant == Brand.color.light.onSurfaceVariant)
    #expect(light.border == Brand.color.light.border)

    let dim: ResolvedSurfaceScheme = Brand.color.resolvedScheme(for: .dim)
    #expect(dim == ResolvedSurfaceScheme(Brand.color.dim))
    #expect(dim.background == Brand.color.dim.background)
    #expect(dim.surface == Brand.color.dim.surface)
    #expect(dim.surfaceContainer == Brand.color.dim.surfaceContainer)
    #expect(dim.surfaceContainerHigh == Brand.color.dim.surfaceContainerHigh)
    #expect(dim.onSurface == Brand.color.dim.onSurface)
    #expect(dim.onSurfaceVariant == Brand.color.dim.onSurfaceVariant)
    #expect(dim.border == Brand.color.dim.border)

    let trueBlack: ResolvedSurfaceScheme = Brand.color.resolvedScheme(for: .trueBlack)
    #expect(trueBlack == ResolvedSurfaceScheme(Brand.color.trueBlack))
    #expect(trueBlack.background == Brand.color.trueBlack.background)
    #expect(trueBlack.surface == Brand.color.trueBlack.surface)
    #expect(trueBlack.surfaceContainer == Brand.color.trueBlack.surfaceContainer)
    #expect(trueBlack.surfaceContainerHigh == Brand.color.trueBlack.surfaceContainerHigh)
    #expect(trueBlack.onSurface == Brand.color.trueBlack.onSurface)
    #expect(trueBlack.onSurfaceVariant == Brand.color.trueBlack.onSurfaceVariant)
    #expect(trueBlack.border == Brand.color.trueBlack.border)

    let manualLight = ResolvedSurfaceScheme(
        background: Brand.color.light.canvas,
        surface: Brand.color.light.card,
        surfaceContainer: Brand.color.light.grouped,
        surfaceContainerHigh: Brand.color.light.elevated,
        onSurface: Brand.color.light.onSurface,
        onSurfaceVariant: Brand.color.light.onSurfaceVariant,
        border: Brand.color.light.border
    )
    #expect(manualLight == light)

    let uniqueSchemes: Set<ResolvedSurfaceScheme> = [light, dim, trueBlack, manualLight]
    #expect(uniqueSchemes.count == 3)
}

@Test func darkModesHaveFourDistinctStrictlyMonotonicSurfaceTiers() {
    // Light mode currently shares #FFFFFF (canvas/elevated) and #F2F2F7 (card/grouped) in
    // tokens.json; expand this loop to ThemeMode.allCases once four distinct monotonic Light
    // Mode tokens are authored in docs/brand/tokens/Color.pkl and regenerated via gen-all.sh.
    for mode in [ThemeMode.dim, ThemeMode.trueBlack] {
        let scheme = Brand.color.scheme(for: mode)
        let tiers = [
            scheme.background,
            scheme.surface,
            scheme.surfaceContainer,
            scheme.surfaceContainerHigh,
        ]
        #expect(
            Set(tiers).count == 4,
            "\(mode.rawValue) should define 4 distinct surface hex values, got \(tiers)"
        )

        let luminances = tiers.map { relativeLuminance(hex: $0) }
        let isStrictlyIncreasing = zip(luminances, luminances.dropFirst()).allSatisfy { $0 < $1 }
        let isStrictlyDecreasing = zip(luminances, luminances.dropFirst()).allSatisfy { $0 > $1 }
        #expect(
            isStrictlyIncreasing || isStrictlyDecreasing,
            "\(mode.rawValue) surface luminances must be strictly monotonic: \(luminances)"
        )
    }
}

// MARK: - Snapshot Decoding Tests

@Test func snapshotDecodesValidTokensJSONAndIgnoresExtraKeys() throws {
    let decoded = try Brand.decodeSnapshot(from: Brand.tokensData)
    #expect(decoded.color == Brand.color)
    #expect(decoded.space == Brand.space)
    #expect(decoded.radius == Brand.radius)
    #expect(decoded.control == Brand.control)
    #expect(decoded.type == Brand.type)
    #expect(decoded.motion == Brand.motion)
    #expect(decoded.material == Brand.material)
    #expect(decoded.version == Brand.version)

    var root = try #require(
        try JSONSerialization.jsonObject(with: Brand.tokensData) as? [String: Any]
    )
    root["extraMetadata"] = ["source": "test"]
    let augmentedData = try JSONSerialization.data(withJSONObject: root)

    let augmented = try Brand.decodeSnapshot(from: augmentedData)
    #expect(augmented.version == Brand.version)
    #expect(augmented.color == Brand.color)
}

@Test func snapshotFallsBackToUnknownVersionWhenAbsentNullOrWrongType() throws {
    let baseRoot = try #require(
        try JSONSerialization.jsonObject(with: Brand.tokensData) as? [String: Any]
    )

    var absentVersion = baseRoot
    absentVersion.removeValue(forKey: "version")
    let absentData = try JSONSerialization.data(withJSONObject: absentVersion)
    let absentSnapshot = try Brand.decodeSnapshot(from: absentData)
    #expect(absentSnapshot.version == "unknown")
    #expect(absentSnapshot.color == Brand.color)
    #expect(absentSnapshot.space == Brand.space)
    #expect(absentSnapshot.radius == Brand.radius)
    #expect(absentSnapshot.control == Brand.control)
    #expect(absentSnapshot.type == Brand.type)
    #expect(absentSnapshot.motion == Brand.motion)
    #expect(absentSnapshot.material == Brand.material)

    let invalidVersions: [Any] = [
        NSNull(),
        123,
        true,
        ["0.2.2"],
        ["value": "0.2.2"],
    ]
    for invalidValue in invalidVersions {
        var root = baseRoot
        root["version"] = invalidValue
        let data = try JSONSerialization.data(withJSONObject: root)
        let decoded = try Brand.decodeSnapshot(from: data)
        #expect(decoded.version == "unknown")
        #expect(decoded.color == Brand.color)
        #expect(decoded.space == Brand.space)
        #expect(decoded.radius == Brand.radius)
        #expect(decoded.control == Brand.control)
        #expect(decoded.type == Brand.type)
        #expect(decoded.motion == Brand.motion)
        #expect(decoded.material == Brand.material)
    }
}

@Test func snapshotRejectsMalformedAndIncompleteJSON() throws {
    #expect(throws: DecodingError.self) {
        _ = try Brand.decodeSnapshot(from: Data("{not valid json".utf8))
    }

    #expect(throws: DecodingError.self) {
        _ = try Brand.decodeSnapshot(from: Data("{}".utf8))
    }

    let baseRoot = try #require(
        try JSONSerialization.jsonObject(with: Brand.tokensData) as? [String: Any]
    )

    let requiredModuleKeys = [
        "color", "space", "radius", "control", "type", "motion", "material",
    ]
    for key in requiredModuleKeys {
        var incomplete = baseRoot
        incomplete.removeValue(forKey: key)
        let incompleteData = try JSONSerialization.data(withJSONObject: incomplete)
        #expect(throws: DecodingError.self) {
            _ = try Brand.decodeSnapshot(from: incompleteData)
        }

        var malformedModule = baseRoot
        malformedModule[key] = "not-a-module"
        let malformedData = try JSONSerialization.data(withJSONObject: malformedModule)
        #expect(throws: DecodingError.self) {
            _ = try Brand.decodeSnapshot(from: malformedData)
        }
    }
}

private func mutatingJSON(
    _ root: [String: Any],
    path: [String],
    value: Any
) throws -> [String: Any] {
    guard let key = path.first else {
        return root
    }
    var updated = root
    if path.count == 1 {
        updated[key] = value
        return updated
    }
    let child = try #require(root[key] as? [String: Any])
    updated[key] = try mutatingJSON(child, path: Array(path.dropFirst()), value: value)
    return updated
}

@Test func snapshotRejectsMalformedHexColorTokens() throws {
    let baseRoot = try #require(
        try JSONSerialization.jsonObject(with: Brand.tokensData) as? [String: Any]
    )

    let malformedHexValues = [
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

    for invalidHex in malformedHexValues {
        let mutated = try mutatingJSON(
            baseRoot,
            path: ["color", "catbird", "accentLight"],
            value: invalidHex
        )
        let data = try JSONSerialization.data(withJSONObject: mutated)
        do {
            _ = try Brand.decodeSnapshot(from: data)
            Issue.record("Expected DecodingError.dataCorrupted for '\(invalidHex)'")
        } catch DecodingError.dataCorrupted(let context) {
            #expect(context.codingPath.map(\.stringValue) == ["color", "catbird", "accentLight"])
            #expect(context.debugDescription.contains("'\(invalidHex)'"))
        } catch {
            Issue.record("Expected DecodingError.dataCorrupted, got \(error)")
        }
    }

    let colorTokenPaths: [[String]] = [
        ["color", "catbird", "accentLight"],
        ["color", "twilight", "accentDark"],
        ["color", "lavender", "accentText"],
        ["color", "sunrise", "accentTextDark"],
        ["color", "aurora", "gradientPartner"],
        ["color", "dusk", "onAccent", "light"],
        ["color", "midnight", "onAccent", "dark"],
        ["color", "all", "catbird", "accentLight"],
        ["color", "all", "aurora", "onAccent", "dark"],
        ["color", "semantic", "success"],
        ["color", "semantic", "warning"],
        ["color", "semantic", "danger"],
        ["color", "semantic", "encryptionShield"],
        ["color", "border", "light", "subtle"],
        ["color", "border", "dim", "prominent"],
        ["color", "border", "trueBlack", "subtle"],
        ["color", "light", "canvas"],
        ["color", "light", "card"],
        ["color", "light", "elevated"],
        ["color", "light", "grouped"],
        ["color", "light", "onSurface"],
        ["color", "light", "onSurfaceVariant"],
        ["color", "light", "border", "prominent"],
        ["color", "dim", "background"],
        ["color", "dim", "surface"],
        ["color", "dim", "surfaceContainer"],
        ["color", "dim", "surfaceContainerHigh"],
        ["color", "dim", "onSurface"],
        ["color", "dim", "onSurfaceVariant"],
        ["color", "dim", "border", "subtle"],
        ["color", "trueBlack", "background"],
        ["color", "trueBlack", "onSurface"],
        ["color", "trueBlack", "border", "prominent"],
    ]

    for path in colorTokenPaths {
        let invalidHex = "#ZZZZZZ"
        let mutated = try mutatingJSON(baseRoot, path: path, value: invalidHex)
        let data = try JSONSerialization.data(withJSONObject: mutated)
        do {
            _ = try Brand.decodeSnapshot(from: data)
            Issue.record(
                "Expected DecodingError.dataCorrupted at '\(path.joined(separator: "."))'"
            )
        } catch DecodingError.dataCorrupted(let context) {
            #expect(context.codingPath.map(\.stringValue) == path)
            #expect(context.debugDescription.contains(path.joined(separator: ".")))
            #expect(context.debugDescription.contains(invalidHex))
        } catch {
            Issue.record("Expected DecodingError.dataCorrupted, got \(error)")
        }
    }
}

@Test func snapshotAcceptsValidUnprefixedAndWhitespacePaddedHexTokens() throws {
    let baseRoot = try #require(
        try JSONSerialization.jsonObject(with: Brand.tokensData) as? [String: Any]
    )
    let mutated = try mutatingJSON(
        baseRoot,
        path: ["color", "catbird", "accentLight"],
        value: "  5192ff \n"
    )
    let data = try JSONSerialization.data(withJSONObject: mutated)
    let decoded = try Brand.decodeSnapshot(from: data)
    #expect(decoded.color.catbird.accentLight == "  5192ff \n")
}
