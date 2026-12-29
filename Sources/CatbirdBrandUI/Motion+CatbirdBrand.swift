import CatbirdBrand
import SwiftUI

extension catbird_Motion.Binding {
    /// Standard `SwiftUI.Animation` derived from the structured `kind` and numeric curve
    /// parameters (`duration`, `response`, `dampingFraction`).
    ///
    /// Does not evaluate raw `iosSwiftUI` snippet strings.
    public var standardAnimation: Animation {
        switch kind {
        case "smooth":
            if let duration {
                return .smooth(duration: duration)
            }
            return .smooth
        case "spring":
            return .spring(
                response: response ?? 0.35,
                dampingFraction: dampingFraction ?? 0.85
            )
        case "easeOut":
            if let duration {
                return .easeOut(duration: duration)
            }
            return .easeOut
        case "interactiveSpring":
            return .interactiveSpring(
                response: response ?? 0.15,
                dampingFraction: dampingFraction ?? 0.86
            )
        default:
            if let duration {
                return .easeInOut(duration: duration)
            }
            return .default
        }
    }

    /// Resolves the `SwiftUI.Animation` for this motion intent, honoring the user's
    /// Reduce Motion accessibility preference.
    ///
    /// Prefer `View.brandAnimation(_:value:)` inside SwiftUI views so
    /// `@Environment(\.accessibilityReduceMotion)` is read automatically.
    ///
    /// - Parameter reduceMotion: Pass `@Environment(\.accessibilityReduceMotion)`
    ///   (defaults to `false`).
    /// - Returns: The resolved `SwiftUI.Animation`, or `nil` when Reduce Motion is active and
    ///   `reduceMotionFallback` is `"none"` (or `reduceMotionDuration <= 0`).
    public func animation(reduceMotion: Bool = false) -> Animation? {
        guard reduceMotion else {
            return standardAnimation
        }

        switch reduceMotionFallback {
        case "none":
            return nil
        case "crossfade":
            return reduceMotionDuration > 0 ? .easeInOut(duration: reduceMotionDuration) : nil
        case "linear":
            return reduceMotionDuration > 0 ? .linear(duration: reduceMotionDuration) : nil
        default:
            return reduceMotionDuration > 0 ? .linear(duration: reduceMotionDuration) : nil
        }
    }
}

/// A `ViewModifier` that animates changes to `value` using a Catbird brand motion binding
/// while automatically reading `@Environment(\.accessibilityReduceMotion)`.
public struct BrandMotionModifier<Value: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public let binding: catbird_Motion.Binding
    public let value: Value

    public init(binding: catbird_Motion.Binding, value: Value) {
        self.binding = binding
        self.value = value
    }

    public func body(content: Content) -> some View {
        content.animation(binding.animation(reduceMotion: reduceMotion), value: value)
    }
}

extension View {
    /// Animates changes to `value` using the given Catbird brand motion binding, automatically
    /// honoring `@Environment(\.accessibilityReduceMotion)` via the token's Reduce Motion fallback.
    ///
    /// - Parameters:
    ///   - binding: A Catbird motion binding such as `Brand.motion.enter` or `Brand.motion.exit`.
    ///   - value: The equatable state value whose changes trigger the animation.
    public func brandAnimation<Value: Equatable>(
        _ binding: catbird_Motion.Binding,
        value: Value
    ) -> some View {
        modifier(BrandMotionModifier(binding: binding, value: value))
    }
}
