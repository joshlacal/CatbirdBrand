import Foundation

/// Single source of truth for Catbird brand tokens.
///
/// The bundled `tokens.json` resource is the output of
/// `pkl eval docs/brand/tokens/Catbird.pkl --format json`, regenerated
/// by `Scripts/generate.sh`. Typed views come from the `pkl-swift`
/// generated Swift under `Generated/`.
public enum Brand {
    private struct Snapshot: Decodable, Sendable {
        let color: catbird_Color.Module
        let space: catbird_Space.Module
        let radius: catbird_Radius.Module
        let control: catbird_Control.Module
        let type: catbird_Type.Module
        let motion: catbird_Motion.Module
        let material: catbird_Material.Module
        let version: String?
    }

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

    private static let snapshot: Snapshot = {
        do {
            return try JSONDecoder().decode(Snapshot.self, from: tokensData)
        } catch {
            fatalError("CatbirdBrand: failed to decode tokens.json — \(error)")
        }
    }()

    public static var color: catbird_Color.Module { snapshot.color }
    public static var space: catbird_Space.Module { snapshot.space }
    public static var radius: catbird_Radius.Module { snapshot.radius }
    public static var control: catbird_Control.Module { snapshot.control }
    public static var type: catbird_Type.Module { snapshot.type }
    public static var motion: catbird_Motion.Module { snapshot.motion }
    public static var material: catbird_Material.Module { snapshot.material }

    public static var version: String { snapshot.version ?? "unknown" }
}
