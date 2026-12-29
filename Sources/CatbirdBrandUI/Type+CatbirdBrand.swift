import CatbirdBrand
import CoreGraphics
import SwiftUI

extension catbird_Type.Role {
    /// Minimum recommended point size for this typography role as a `CGFloat`.
    public var minSizePt: CGFloat {
        CGFloat(minSize)
    }

    /// Maximum (canonical default) point size for this typography role as a `CGFloat`.
    public var maxSizePt: CGFloat {
        CGFloat(maxSize)
    }

    /// Maps the CSS numeric `weight` token (`100` through `900`) to a `SwiftUI.Font.Weight`.
    public var fontWeight: Font.Weight {
        switch weight {
        case ..<150:
            return .ultraLight
        case 150..<250:
            return .thin
        case 250..<350:
            return .light
        case 350..<450:
            return .regular
        case 450..<550:
            return .medium
        case 550..<650:
            return .semibold
        case 650..<750:
            return .bold
        case 750..<850:
            return .heavy
        default:
            return .black
        }
    }

    /// Maps `widthPercent` (`100` to `.standard`, `125` to `.expanded`) to a `SwiftUI.Font.Width`.
    public var fontWidth: Font.Width {
        switch widthPercent {
        case ..<80:
            return .compressed
        case 80..<95:
            return .condensed
        case 95..<115:
            return .standard
        default:
            return .expanded
        }
    }

    /// Point tracking for this role at its default (`maxSizePt`) point size.
    public var trackingPt: CGFloat {
        trackingPt(at: maxSizePt)
    }

    /// Converts `trackingEm` into point tracking (`trackingEm * size`) for the given point size.
    public func trackingPt(at size: CGFloat) -> CGFloat {
        CGFloat(trackingEm) * size
    }

    /// Builds a `SwiftUI.Font` with this role's size, weight, and width.
    ///
    /// - Parameters:
    ///   - size: Optional explicit point size. Defaults to `maxSizePt`.
    ///   - design: The font design to use. Defaults to `.default`.
    /// - Returns: A configured system `SwiftUI.Font`.
    public func font(size: CGFloat? = nil, design: Font.Design = .default) -> Font {
        let resolvedSize = size ?? maxSizePt
        return Font.system(size: resolvedSize, weight: fontWeight, design: design)
            .width(fontWidth)
    }
}

/// A `ViewModifier` that applies a Catbird brand typography role's font and point tracking.
public struct BrandTypographyModifier: ViewModifier {
    public let role: catbird_Type.Role
    public let size: CGFloat?
    public let design: Font.Design

    public init(
        role: catbird_Type.Role,
        size: CGFloat? = nil,
        design: Font.Design = .default
    ) {
        self.role = role
        self.size = size
        self.design = design
    }

    public func body(content: Content) -> some View {
        let resolvedSize = size ?? role.maxSizePt
        content
            .font(role.font(size: resolvedSize, design: design))
            .tracking(role.trackingPt(at: resolvedSize))
    }
}

extension View {
    /// Applies a Catbird brand typography role's font, weight, width, and point-converted tracking.
    ///
    /// - Parameters:
    ///   - role: A typography role token such as `Brand.type.display` or `Brand.type.body`.
    ///   - size: Optional explicit point size. Defaults to `role.maxSizePt`.
    ///   - design: The font design to use. Defaults to `.default`.
    public func brandTypography(
        _ role: catbird_Type.Role,
        size: CGFloat? = nil,
        design: Font.Design = .default
    ) -> some View {
        modifier(BrandTypographyModifier(role: role, size: size, design: design))
    }
}
