import Foundation

/// Single source of truth for Catbird brand tokens.
///
/// The bundled `tokens.json` resource is the output of
/// `pkl eval docs/brand/tokens/Catbird.pkl --format json`, regenerated
/// by `Scripts/generate.sh`. Typed views come from the `pkl-swift`
/// generated Swift under `Generated/`.
public enum Brand {
    /// Raw JSON bytes of the tokens snapshot. Exposed for tooling that
    /// wants to decode into alternate shapes.
    public static let tokensData: Data = {
        guard let url = Bundle.module.url(forResource: "tokens", withExtension: "json") else {
            fatalError("CatbirdBrand: tokens.json missing — regenerate with Scripts/generate.sh")
        }
        do {
            return try Data(contentsOf: url)
        } catch {
            fatalError("CatbirdBrand: failed to read tokens.json — \(error)")
        }
    }()

    /// Decoded snapshot of all Catbird brand token modules and schema version.
    public struct Snapshot: Decodable, Sendable, Equatable {
        public let color: catbird_Color.Module
        public let space: catbird_Space.Module
        public let radius: catbird_Radius.Module
        public let control: catbird_Control.Module
        public let type: catbird_Type.Module
        public let motion: catbird_Motion.Module
        public let material: catbird_Material.Module
        public let version: String

        private enum CodingKeys: String, CodingKey {
            case color
            case space
            case radius
            case control
            case type
            case motion
            case material
            case version
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let decodedColor = try container.decode(catbird_Color.Module.self, forKey: .color)
            try Brand.validateColorModule(
                decodedColor,
                codingPath: decoder.codingPath + [CodingKeys.color]
            )
            color = decodedColor
            space = try container.decode(catbird_Space.Module.self, forKey: .space)
            radius = try container.decode(catbird_Radius.Module.self, forKey: .radius)
            control = try container.decode(catbird_Control.Module.self, forKey: .control)
            type = try container.decode(catbird_Type.Module.self, forKey: .type)
            motion = try container.decode(catbird_Motion.Module.self, forKey: .motion)
            material = try container.decode(catbird_Material.Module.self, forKey: .material)
            version = (try? container.decode(String.self, forKey: .version)) ?? "unknown"
        }
    }

    private struct ValidationCodingKey: CodingKey {
        let stringValue: String
        var intValue: Int? { nil }

        init(_ stringValue: String) {
            self.stringValue = stringValue
        }

        init?(stringValue: String) {
            self.stringValue = stringValue
        }

        init?(intValue: Int) {
            return nil
        }
    }

    internal static func isValidHexColor(_ hex: String) -> Bool {
        let trimmed = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        let digits = trimmed.hasPrefix("#") ? trimmed.dropFirst() : trimmed[...]
        return digits.unicodeScalars.count == 6
            && digits.unicodeScalars.allSatisfy { scalar in
                let v = scalar.value
                return (v >= 0x30 && v <= 0x39)
                    || (v >= 0x41 && v <= 0x46)
                    || (v >= 0x61 && v <= 0x66)
            }
    }

    private static func validateHex(
        _ value: String,
        at codingPath: [any CodingKey]
    ) throws {
        guard isValidHexColor(value) else {
            let fieldPath = codingPath.map(\.stringValue).joined(separator: ".")
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: codingPath,
                    debugDescription:
                        "Invalid 6-digit sRGB hex color '\(value)' at '\(fieldPath)'"
                )
            )
        }
    }

    private static func validatePalette(
        _ palette: catbird_Color.Palette,
        at codingPath: [any CodingKey]
    ) throws {
        try validateHex(
            palette.accentLight, at: codingPath + [ValidationCodingKey("accentLight")])
        try validateHex(
            palette.accentDark, at: codingPath + [ValidationCodingKey("accentDark")])
        try validateHex(
            palette.accentText, at: codingPath + [ValidationCodingKey("accentText")])
        try validateHex(
            palette.accentTextDark, at: codingPath + [ValidationCodingKey("accentTextDark")])
        try validateHex(
            palette.gradientPartner, at: codingPath + [ValidationCodingKey("gradientPartner")])
        let onAccentPath = codingPath + [ValidationCodingKey("onAccent")]
        try validateHex(palette.onAccent.light, at: onAccentPath + [ValidationCodingKey("light")])
        try validateHex(palette.onAccent.dark, at: onAccentPath + [ValidationCodingKey("dark")])
    }

    private static func validateBorder(
        _ border: catbird_Color.Border,
        at codingPath: [any CodingKey]
    ) throws {
        try validateHex(border.subtle, at: codingPath + [ValidationCodingKey("subtle")])
        try validateHex(border.prominent, at: codingPath + [ValidationCodingKey("prominent")])
    }

    private static func validateLightScheme(
        _ scheme: catbird_Color.LightScheme,
        at codingPath: [any CodingKey]
    ) throws {
        try validateHex(scheme.canvas, at: codingPath + [ValidationCodingKey("canvas")])
        try validateHex(scheme.card, at: codingPath + [ValidationCodingKey("card")])
        try validateHex(scheme.elevated, at: codingPath + [ValidationCodingKey("elevated")])
        try validateHex(scheme.grouped, at: codingPath + [ValidationCodingKey("grouped")])
        try validateHex(scheme.onSurface, at: codingPath + [ValidationCodingKey("onSurface")])
        try validateHex(
            scheme.onSurfaceVariant,
            at: codingPath + [ValidationCodingKey("onSurfaceVariant")]
        )
        try validateBorder(scheme.border, at: codingPath + [ValidationCodingKey("border")])
    }

    private static func validateDarkScheme(
        _ scheme: catbird_Color.DarkScheme,
        at codingPath: [any CodingKey]
    ) throws {
        try validateHex(scheme.background, at: codingPath + [ValidationCodingKey("background")])
        try validateHex(scheme.surface, at: codingPath + [ValidationCodingKey("surface")])
        try validateHex(
            scheme.surfaceContainer,
            at: codingPath + [ValidationCodingKey("surfaceContainer")]
        )
        try validateHex(
            scheme.surfaceContainerHigh,
            at: codingPath + [ValidationCodingKey("surfaceContainerHigh")]
        )
        try validateHex(scheme.onSurface, at: codingPath + [ValidationCodingKey("onSurface")])
        try validateHex(
            scheme.onSurfaceVariant,
            at: codingPath + [ValidationCodingKey("onSurfaceVariant")]
        )
        try validateBorder(scheme.border, at: codingPath + [ValidationCodingKey("border")])
    }

    private static func validateColorModule(
        _ module: catbird_Color.Module,
        codingPath: [any CodingKey]
    ) throws {
        let namedPalettes: [(String, catbird_Color.Palette)] = [
            ("catbird", module.catbird),
            ("twilight", module.twilight),
            ("lavender", module.lavender),
            ("sunrise", module.sunrise),
            ("aurora", module.aurora),
            ("dusk", module.dusk),
            ("midnight", module.midnight),
        ]
        for (name, palette) in namedPalettes {
            try validatePalette(palette, at: codingPath + [ValidationCodingKey(name)])
        }

        let allPath = codingPath + [ValidationCodingKey("all")]
        for key in module.all.keys.sorted() {
            if let palette = module.all[key] {
                try validatePalette(palette, at: allPath + [ValidationCodingKey(key)])
            }
        }

        let semanticPath = codingPath + [ValidationCodingKey("semantic")]
        try validateHex(
            module.semantic.success, at: semanticPath + [ValidationCodingKey("success")])
        try validateHex(
            module.semantic.warning, at: semanticPath + [ValidationCodingKey("warning")])
        try validateHex(
            module.semantic.danger, at: semanticPath + [ValidationCodingKey("danger")])
        try validateHex(
            module.semantic.encryptionShield,
            at: semanticPath + [ValidationCodingKey("encryptionShield")]
        )

        let borderPath = codingPath + [ValidationCodingKey("border")]
        try validateBorder(module.border.light, at: borderPath + [ValidationCodingKey("light")])
        try validateBorder(module.border.dim, at: borderPath + [ValidationCodingKey("dim")])
        try validateBorder(
            module.border.trueBlack, at: borderPath + [ValidationCodingKey("trueBlack")])

        try validateLightScheme(module.light, at: codingPath + [ValidationCodingKey("light")])
        try validateDarkScheme(module.dim, at: codingPath + [ValidationCodingKey("dim")])
        try validateDarkScheme(
            module.trueBlack, at: codingPath + [ValidationCodingKey("trueBlack")])
    }

    /// Decodes a `tokens.json` payload into a ``Snapshot`` in a single pass.
    public static func decodeSnapshot(from data: Data) throws -> Snapshot {
        try JSONDecoder().decode(Snapshot.self, from: data)
    }

    private static let snapshot: Snapshot = {
        do {
            return try decodeSnapshot(from: tokensData)
        } catch {
            fatalError("CatbirdBrand: failed to decode tokens.json — \(error)")
        }
    }()

    public static let color: catbird_Color.Module = snapshot.color
    public static let space: catbird_Space.Module = snapshot.space
    public static let radius: catbird_Radius.Module = snapshot.radius
    public static let control: catbird_Control.Module = snapshot.control
    public static let type: catbird_Type.Module = snapshot.type
    public static let motion: catbird_Motion.Module = snapshot.motion
    public static let material: catbird_Material.Module = snapshot.material
    public static let version: String = snapshot.version
}
