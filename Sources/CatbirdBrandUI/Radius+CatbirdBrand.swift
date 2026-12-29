import CatbirdBrand
import CoreGraphics
import SwiftUI

extension catbird_Radius.Module {
    /// Extra-small corner radius (`4pt`) as a `CGFloat`.
    public var xsPt: CGFloat { CGFloat(xs) }

    /// Small corner radius (`8pt`) as a `CGFloat`.
    public var smPt: CGFloat { CGFloat(sm) }

    /// Medium corner radius (`12pt`) as a `CGFloat`.
    public var mdPt: CGFloat { CGFloat(md) }

    /// Large corner radius (`16pt`) as a `CGFloat`.
    public var lgPt: CGFloat { CGFloat(lg) }

    /// Extra-large corner radius (`24pt`) as a `CGFloat`.
    public var xlPt: CGFloat { CGFloat(xl) }

    /// Creates a continuous (squircle) `RoundedRectangle` for the given corner radius in points.
    public func roundedRectangle(_ radius: CGFloat) -> RoundedRectangle {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
    }

    /// Continuous `RoundedRectangle` using `xsPt` (`4pt`).
    public var xsShape: RoundedRectangle {
        roundedRectangle(xsPt)
    }

    /// Continuous `RoundedRectangle` using `smPt` (`8pt`).
    public var smShape: RoundedRectangle {
        roundedRectangle(smPt)
    }

    /// Continuous `RoundedRectangle` using `mdPt` (`12pt`).
    public var mdShape: RoundedRectangle {
        roundedRectangle(mdPt)
    }

    /// Continuous `RoundedRectangle` using `lgPt` (`16pt`).
    public var lgShape: RoundedRectangle {
        roundedRectangle(lgPt)
    }

    /// Continuous `RoundedRectangle` using `xlPt` (`24pt`).
    public var xlShape: RoundedRectangle {
        roundedRectangle(xlPt)
    }

    /// Continuous `Capsule` shape for the `pill` radius token.
    public var pillShape: Capsule {
        Capsule(style: .continuous)
    }

    /// Continuous `Capsule` shape for the `full` radius token.
    public var fullShape: Capsule {
        Capsule(style: .continuous)
    }
}
