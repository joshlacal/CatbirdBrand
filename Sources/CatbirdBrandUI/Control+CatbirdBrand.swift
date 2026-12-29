import CatbirdBrand
import CoreGraphics
import SwiftUI

// MARK: - ControlHeight

extension catbird_Control.ControlHeight {
    /// Small visual control height (`32pt`) as a `CGFloat`.
    public var smPt: CGFloat { CGFloat(sm) }

    /// Medium visual control height (`40pt`) as a `CGFloat`.
    public var mdPt: CGFloat { CGFloat(md) }

    /// Large visual control height (`48pt`) as a `CGFloat`.
    public var lgPt: CGFloat { CGFloat(lg) }

    /// Minimum interactive hit-target dimension (`44pt`) as a `CGFloat`.
    public var minHitTargetPt: CGFloat { CGFloat(minHitTarget) }
}

// MARK: - AvatarSize

extension catbird_Control.AvatarSize {
    /// Extra-small avatar diameter (`24pt`) as a `CGFloat`.
    public var xsPt: CGFloat { CGFloat(xs) }

    /// Small avatar diameter (`32pt`) as a `CGFloat`.
    public var smPt: CGFloat { CGFloat(sm) }

    /// Medium avatar diameter (`40pt`) as a `CGFloat`.
    public var mdPt: CGFloat { CGFloat(md) }

    /// Large avatar diameter (`48pt`) as a `CGFloat`.
    public var lgPt: CGFloat { CGFloat(lg) }

    /// Extra-large avatar diameter (`64pt`) as a `CGFloat`.
    public var xlPt: CGFloat { CGFloat(xl) }

    /// Double-extra-large avatar diameter (`96pt`) as a `CGFloat`.
    public var xxlPt: CGFloat { CGFloat(xxl) }
}

// MARK: - Minimum Hit Target Modifier

/// A `ViewModifier` that enforces a minimum interactive hit target without inflating the
/// visual height of compact controls (such as 32pt `sm` or 40pt `md` buttons).
public struct BrandMinHitTargetModifier: ViewModifier {
    public let minSize: CGFloat

    public init(minSize: CGFloat = Brand.control.height.minHitTargetPt) {
        self.minSize = minSize
    }

    public func body(content: Content) -> some View {
        content
            .frame(minWidth: minSize, minHeight: minSize)
            .contentShape(Rectangle())
    }
}

extension View {
    /// Enforces a minimum interactive hit target (defaulting to
    /// `Brand.control.height.minHitTargetPt`, 44pt) while preserving the inner visual control size.
    ///
    /// Apply this modifier after sizing and styling a compact visual control (for example,
    /// `.frame(height: Brand.control.height.smPt)` followed by `.background(...)`) so the
    /// tappable region expands to at least 44×44pt without stretching the painted chrome.
    public func brandMinHitTarget(
        minSize: CGFloat = Brand.control.height.minHitTargetPt
    ) -> some View {
        modifier(BrandMinHitTargetModifier(minSize: minSize))
    }
}
