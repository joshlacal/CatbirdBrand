// Code generated from Pkl module `catbird.Control`. DO NOT EDIT.

public enum catbird_Control {}

extension catbird_Control {
    /// Control height and avatar sizing tokens on the 4pt grid.
    /// Visual control heights stay compact (32 / 40 / 48pt) while interactive
    /// hit targets always enforce `height.minHitTarget` (44pt on iOS).
    public struct Module: Decodable, Hashable, Sendable {
        public var height: ControlHeight

        public var avatar: AvatarSize

        public init(height: ControlHeight, avatar: AvatarSize) {
            self.height = height
            self.avatar = avatar
        }
    }

    public struct ControlHeight: Decodable, Hashable, Sendable {
        public var sm: Int

        public var md: Int

        public var lg: Int

        public var minHitTarget: Int

        public init(sm: Int, md: Int, lg: Int, minHitTarget: Int) {
            self.sm = sm
            self.md = md
            self.lg = lg
            self.minHitTarget = minHitTarget
        }
    }

    public struct AvatarSize: Decodable, Hashable, Sendable {
        public var xs: Int

        public var sm: Int

        public var md: Int

        public var lg: Int

        public var xl: Int

        public var xxl: Int

        public init(xs: Int, sm: Int, md: Int, lg: Int, xl: Int, xxl: Int) {
            self.xs = xs
            self.sm = sm
            self.md = md
            self.lg = lg
            self.xl = xl
            self.xxl = xxl
        }
    }
}