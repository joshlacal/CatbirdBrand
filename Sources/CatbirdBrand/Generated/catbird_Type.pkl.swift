// Code generated from Pkl module `catbird.Type`. DO NOT EDIT.
import PklSwift

public enum catbird_Type {}

extension catbird_Type {
    /// Typography tokens. Fonts are platform-specific; scale roles
    /// (display / headline / title / body / caption) are shared.
    /// Extended width (125%) applies only to the `display` role.
    public struct Module: PklRegisteredType, Decodable, Hashable, Sendable {
        public static let registeredIdentifier: String = "catbird.Type"

        public var primary: FontFamily

        public var display: Role

        public var headline: Role

        public var title: Role

        public var body: Role

        public var caption: Role

        /// Wordmark — the one place weight 900 is allowed.
        public var wordmark: Role

        public var measure: Measure

        public init(
            primary: FontFamily,
            display: Role,
            headline: Role,
            title: Role,
            body: Role,
            caption: Role,
            wordmark: Role,
            measure: Measure
        ) {
            self.primary = primary
            self.display = display
            self.headline = headline
            self.title = title
            self.body = body
            self.caption = caption
            self.wordmark = wordmark
            self.measure = measure
        }
    }

    public struct FontFamily: PklRegisteredType, Decodable, Hashable, Sendable {
        public static let registeredIdentifier: String = "catbird.Type#FontFamily"

        public var apple: String

        public var android: String

        public var webStack: String

        public init(apple: String, android: String, webStack: String) {
            self.apple = apple
            self.android = android
            self.webStack = webStack
        }
    }

    public struct Role: PklRegisteredType, Decodable, Hashable, Sendable {
        public static let registeredIdentifier: String = "catbird.Type#Role"

        public var minSize: Int

        public var maxSize: Int

        public var weight: Int

        public var widthPercent: Int

        public var trackingEm: Float64

        public var useDisplayFont: Bool

        public init(
            minSize: Int,
            maxSize: Int,
            weight: Int,
            widthPercent: Int,
            trackingEm: Float64,
            useDisplayFont: Bool
        ) {
            self.minSize = minSize
            self.maxSize = maxSize
            self.weight = weight
            self.widthPercent = widthPercent
            self.trackingEm = trackingEm
            self.useDisplayFont = useDisplayFont
        }
    }

    /// Responsive reading measure and macOS reading-body scale tokens.
    /// Keeps line lengths in the optimal ~60–70ch editorial range across Dynamic Type,
    /// custom font-size settings, line-spacing presets, and iPadOS/macOS viewports.
    public struct Measure: PklRegisteredType, Decodable, Hashable, Sendable {
        public static let registeredIdentifier: String = "catbird.Type#Measure"

        /// Em delta applied to `targetEm` for user line-spacing presets:
        /// tight (<= 0.85x) subtracts `lineSpacingEmDelta`, normal adds 0,
        /// relaxed (>= 1.2x) adds `lineSpacingEmDelta`.
        public var lineSpacingEmDelta: Float64

        /// Native macOS (non-Catalyst) body reading scale relative to the 17pt iOS base
        /// (~15pt reading body for post/DM/prose copy vs 0.765 / ~13pt for UI chrome).
        public var macOSReadingBodyScale: Float64

        /// Primary feed, thread, profile, chat, and notification reading lane (includes avatar gutter).
        public var feed: MeasureSpec

        /// Full-bleed prose paragraphs without an avatar gutter (Ask Catbird, notices, legal/moderation copy).
        public var prose: MeasureSpec

        /// Compact forms, gates, and focused decision dialogs.
        public var form: MeasureSpec

        /// Multi-card, discovery browser, product page, and request-list shells.
        public var wide: MeasureSpec

        public init(
            lineSpacingEmDelta: Float64,
            macOSReadingBodyScale: Float64,
            feed: MeasureSpec,
            prose: MeasureSpec,
            form: MeasureSpec,
            wide: MeasureSpec
        ) {
            self.lineSpacingEmDelta = lineSpacingEmDelta
            self.macOSReadingBodyScale = macOSReadingBodyScale
            self.feed = feed
            self.prose = prose
            self.form = form
            self.wide = wide
        }
    }

    /// Font-relative reading measure specification for a layout role.
    /// Resolved width = roundTo4pt(clamp(bodyPt * (targetEm + lineDelta) + rowChromePt, minPt, maxPt)).
    public struct MeasureSpec: PklRegisteredType, Decodable, Hashable, Sendable {
        public static let registeredIdentifier: String = "catbird.Type#MeasureSpec"

        /// Target body-em column width for the text area itself (~60–70ch sweet spot).
        public var targetEm: Float64

        /// Horizontal row chrome (avatar + gutters + horizontal padding) in points.
        public var rowChromePt: Int

        /// Minimum resolved column width in points on regular/desktop viewports.
        public var minPt: Int

        /// Maximum resolved column width in points on regular/desktop viewports.
        public var maxPt: Int

        public init(targetEm: Float64, rowChromePt: Int, minPt: Int, maxPt: Int) {
            self.targetEm = targetEm
            self.rowChromePt = rowChromePt
            self.minPt = minPt
            self.maxPt = maxPt
        }
    }

    /// Load the Pkl module at the given source and evaluate it into `catbird_Type.Module`.
    ///
    /// - Parameter source: The source of the Pkl module.
    public static func loadFrom(source: ModuleSource) async throws -> catbird_Type.Module {
        try await PklSwift.withEvaluator { evaluator in
            try await loadFrom(evaluator: evaluator, source: source)
        }
    }

    /// Load the Pkl module at the given source and evaluate it with the given evaluator into
    /// `catbird_Type.Module`.
    ///
    /// - Parameter evaluator: The evaluator to use for evaluation.
    /// - Parameter source: The module to evaluate.
    public static func loadFrom(
        evaluator: PklSwift.Evaluator,
        source: PklSwift.ModuleSource
    ) async throws -> catbird_Type.Module {
        try await evaluator.evaluateModule(source: source, as: Module.self)
    }
}