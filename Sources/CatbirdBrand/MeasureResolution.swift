import Foundation

extension catbird_Type.MeasureSpec {
    /// Tight line-spacing multiplier threshold (`<= 0.85` subtracts `lineSpacingEmDelta`).
    public static let tightLineSpacingThreshold: Double = 0.85

    /// Relaxed line-spacing multiplier threshold (`>= 1.2` adds `lineSpacingEmDelta`).
    public static let relaxedLineSpacingThreshold: Double = 1.2

    /// Resolves the canonical 4pt-rounded reading column width in points for a body font size.
    ///
    /// Implements:
    /// `roundTo4pt(clamp(bodyPt * (targetEm + lineDelta) + rowChromePt, minPt, maxPt))`
    ///
    /// - Parameters:
    ///   - bodyPt: The active body font size in points.
    ///   - lineSpacingMultiplier: User line-spacing preset multiplier (default `1.0`).
    ///     Multipliers `<= 0.85` subtract `lineSpacingEmDelta`; multipliers `>= 1.2` add it.
    ///   - lineSpacingEmDelta: Em delta applied for tight or relaxed line spacing.
    ///     Defaults to `Brand.type.measure.lineSpacingEmDelta`.
    /// - Returns: The resolved column width in points, rounded to the nearest multiple of 4.
    public func resolvedWidthPt(
        bodyPt: Double,
        lineSpacingMultiplier: Double = 1.0,
        lineSpacingEmDelta: Double = Brand.type.measure.lineSpacingEmDelta
    ) -> Int {
        let lineDelta: Double
        if lineSpacingMultiplier <= Self.tightLineSpacingThreshold {
            lineDelta = -lineSpacingEmDelta
        } else if lineSpacingMultiplier >= Self.relaxedLineSpacingThreshold {
            lineDelta = lineSpacingEmDelta
        } else {
            lineDelta = 0.0
        }

        let raw = bodyPt * (targetEm + lineDelta) + Double(rowChromePt)
        let clamped = min(Double(maxPt), max(Double(minPt), raw))
        return Int((clamped / 4.0).rounded() * 4.0)
    }
}

extension catbird_Type.Measure {
    /// Resolves the canonical 4pt-rounded reading column width in points for a `MeasureSpec`
    /// using this measure configuration's `lineSpacingEmDelta`.
    ///
    /// - Parameters:
    ///   - spec: The layout role specification (such as `feed`, `prose`, `form`, or `wide`).
    ///   - bodyPt: The active body font size in points.
    ///   - lineSpacingMultiplier: User line-spacing preset multiplier (default `1.0`).
    /// - Returns: The resolved column width in points, rounded to the nearest multiple of 4.
    public func resolvedWidthPt(
        for spec: catbird_Type.MeasureSpec,
        bodyPt: Double,
        lineSpacingMultiplier: Double = 1.0
    ) -> Int {
        spec.resolvedWidthPt(
            bodyPt: bodyPt,
            lineSpacingMultiplier: lineSpacingMultiplier,
            lineSpacingEmDelta: lineSpacingEmDelta
        )
    }

    /// Computes the native macOS reading body font size in points from an iOS base body size
    /// using `macOSReadingBodyScale`.
    public func macOSReadingBodyPt(iosBasePt: Double = 17.0) -> Double {
        iosBasePt * macOSReadingBodyScale
    }
}
