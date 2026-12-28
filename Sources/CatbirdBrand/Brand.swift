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
            color = try container.decode(catbird_Color.Module.self, forKey: .color)
            space = try container.decode(catbird_Space.Module.self, forKey: .space)
            radius = try container.decode(catbird_Radius.Module.self, forKey: .radius)
            control = try container.decode(catbird_Control.Module.self, forKey: .control)
            type = try container.decode(catbird_Type.Module.self, forKey: .type)
            motion = try container.decode(catbird_Motion.Module.self, forKey: .motion)
            material = try container.decode(catbird_Material.Module.self, forKey: .material)
            version = (try? container.decode(String.self, forKey: .version)) ?? "unknown"
        }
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
