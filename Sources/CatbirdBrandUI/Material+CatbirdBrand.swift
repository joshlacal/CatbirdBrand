import CatbirdBrand
import Foundation
import SwiftUI

/// Typed representation of SwiftUI material tokens supported across all Catbird Apple platforms
/// (iOS 17, macOS 14, watchOS 10, tvOS 17, and visionOS 1).
public enum GlassMaterialKind: String, CaseIterable, Hashable, Sendable {
    case ultraThin = ".ultraThinMaterial"
    case thin = ".thinMaterial"
    case regular = ".regularMaterial"
    case thick = ".thickMaterial"
    case ultraThick = ".ultraThickMaterial"

    /// The corresponding `SwiftUI.Material` value.
    public var material: Material {
        switch self {
        case .ultraThin:
            return .ultraThinMaterial
        case .thin:
            return .thinMaterial
        case .regular:
            return .regularMaterial
        case .thick:
            return .thickMaterial
        case .ultraThick:
            return .ultraThickMaterial
        }
    }
}

extension catbird_Material.GlassBinding {
    /// The parsed `GlassMaterialKind` corresponding to `iosSwiftUIMaterial`,
    /// or `nil` if `iosSwiftUIMaterial` does not match a known SwiftUI material token.
    public var materialKind: GlassMaterialKind? {
        if let direct = GlassMaterialKind(rawValue: iosSwiftUIMaterial) {
            return direct
        }
        return GlassMaterialKind(
            rawValue: iosSwiftUIMaterial.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    /// The typed `SwiftUI.Material` value for this glass binding.
    ///
    /// Maps `.thinMaterial`, `.regularMaterial`, and `.thickMaterial` (as well as
    /// `.ultraThinMaterial` and `.ultraThickMaterial`) from `iosSwiftUIMaterial`,
    /// falling back to `.regularMaterial` if unrecognized.
    public var swiftUIMaterial: Material {
        materialKind?.material ?? .regularMaterial
    }
}
