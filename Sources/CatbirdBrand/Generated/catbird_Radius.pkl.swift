// Code generated from Pkl module `catbird.Radius`. DO NOT EDIT.

public enum catbird_Radius {}

extension catbird_Radius {
    /// Corner radius scale, aligned with the adopted Catbird iOS scale (Nov 2026).
    /// All rounded corners render as continuous (squircle) curves where the
    /// platform supports it.
    public struct Module: Decodable, Hashable, Sendable {
        public var xs: Int

        public var sm: Int

        public var md: Int

        public var lg: Int

        public var xl: Int

        /// Pill / capsule / circular corner radius (consumers treat as 50% or Capsule).
        public var pill: Int

        /// Backwards-compatible alias for `pill`.
        public var full: Int

        public init(xs: Int, sm: Int, md: Int, lg: Int, xl: Int, pill: Int, full: Int) {
            self.xs = xs
            self.sm = sm
            self.md = md
            self.lg = lg
            self.xl = xl
            self.pill = pill
            self.full = full
        }
    }
}