// Code generated from Pkl module `catbird.Material`. DO NOT EDIT.

public enum catbird_Material {}

extension catbird_Material {
    /// Glass / surface material tokens.
    /// Apple platforms bind to SwiftUI Material / Liquid Glass.
    /// Android binds to M3 tonal elevation.
    /// Web binds to `backdrop-filter` feature-detected.
    /// Linux desktop: opaque fallback (no blur).
    public struct Module: Decodable, Hashable, Sendable {
        public var subtle: GlassBinding

        public var regular: GlassBinding

        public var strong: GlassBinding

        public init(subtle: GlassBinding, regular: GlassBinding, strong: GlassBinding) {
            self.subtle = subtle
            self.regular = regular
            self.strong = strong
        }
    }

    public struct GlassBinding: Decodable, Hashable, Sendable {
        public var iosSwiftUIMaterial: String

        public var androidElevationDp: Int

        public var androidSurfaceRole: String

        public var webBackdropFilter: String

        public init(
            iosSwiftUIMaterial: String,
            androidElevationDp: Int,
            androidSurfaceRole: String,
            webBackdropFilter: String
        ) {
            self.iosSwiftUIMaterial = iosSwiftUIMaterial
            self.androidElevationDp = androidElevationDp
            self.androidSurfaceRole = androidSurfaceRole
            self.webBackdropFilter = webBackdropFilter
        }
    }
}