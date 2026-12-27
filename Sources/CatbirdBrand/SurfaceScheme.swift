import Foundation

/// Theme mode selector corresponding to Catbird's Light, Dim, and True Black surface schemes.
public enum ThemeMode: String, CaseIterable, Hashable, Sendable, Codable {
    case light
    case dim
    case trueBlack
}

/// Unified surface, foreground, and border color roles shared by `catbird_Color.LightScheme`
/// and `catbird_Color.DarkScheme`.
///
/// Maps the asymmetric generated scheme properties onto a single semantic vocabulary:
/// - `background`: `LightScheme.canvas` / `DarkScheme.background`
/// - `surface`: `LightScheme.card` / `DarkScheme.surface`
/// - `surfaceContainer`: `LightScheme.elevated` / `DarkScheme.surfaceContainer`
/// - `surfaceContainerHigh`: `LightScheme.grouped` / `DarkScheme.surfaceContainerHigh`
public protocol SurfaceScheme: Sendable {
    /// Base canvas / window background hex color.
    var background: String { get }

    /// Primary card / content surface hex color.
    var surface: String { get }

    /// Elevated / secondary container surface hex color.
    var surfaceContainer: String { get }

    /// Grouped / high-emphasis container surface hex color.
    var surfaceContainerHigh: String { get }

    /// Primary foreground ink hex color on surfaces.
    var onSurface: String { get }

    /// Secondary / muted foreground ink hex color on surfaces.
    var onSurfaceVariant: String { get }

    /// Hairline and prominent border tokens for this scheme.
    var border: catbird_Color.Border { get }
}

extension catbird_Color.LightScheme: SurfaceScheme {
    public var background: String { canvas }
    public var surface: String { card }
    public var surfaceContainer: String { elevated }
    public var surfaceContainerHigh: String { grouped }
}

extension catbird_Color.DarkScheme: SurfaceScheme {}

extension catbird_Color.Module {
    /// Returns the unified `SurfaceScheme` for the given `ThemeMode`.
    public func scheme(for mode: ThemeMode) -> any SurfaceScheme {
        switch mode {
        case .light:
            return light
        case .dim:
            return dim
        case .trueBlack:
            return trueBlack
        }
    }

    /// Returns the `catbird_Color.Border` token pair for the given `ThemeMode`.
    public func border(for mode: ThemeMode) -> catbird_Color.Border {
        switch mode {
        case .light:
            return border.light
        case .dim:
            return border.dim
        case .trueBlack:
            return border.trueBlack
        }
    }
}
