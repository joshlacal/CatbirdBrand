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

    struct Snapshot: Decodable, Sendable {
        let color: catbird_Color.Module
        let space: catbird_Space.Module
        let radius: catbird_Radius.Module
        let control: catbird_Control.Module
        let type: catbird_Type.Module
        let motion: catbird_Motion.Module
        let material: catbird_Material.Module
        let version: String
    }

    static func decodeSnapshot(from data: Data) throws -> Snapshot {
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
