# CatbirdBrand

Use CatbirdBrand to read Catbird’s design tokens from Swift. The package supports iOS and iPadOS 17, macOS 14, watchOS 10, tvOS 17, and visionOS 1 or later.

## Documentation

API reference (DocC): <https://joshlacal.github.io/CatbirdBrand/>. Build it locally with `Scripts/build-docs-site.sh`.

## Installation

Add `CatbirdBrand` (`0.2.2` or later) to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/joshlacal/CatbirdBrand.git", from: "0.2.2"),
]
```

## What's inside

- `Sources/CatbirdBrand/Generated/` — Swift types emitted by `pkl run @pkl.swift/gen.pkl` against the Pkl modules at `../docs/brand/tokens/`. Do not hand-edit.
- `Sources/CatbirdBrand/Resources/tokens.json` — `pkl eval` output of `Catbird.pkl`. Bundled as a Swift Package resource.
- `Sources/CatbirdBrand/Brand.swift` — thin public API: `Brand.color`, `Brand.type`, `Brand.space`, `Brand.radius`, `Brand.control`, `Brand.motion`, `Brand.material`. Values are lazily decoded from the bundled JSON at first access.
- `Sources/CatbirdBrand/SurfaceScheme.swift` — Foundation-only `SurfaceScheme` protocol and `ThemeMode` lookup (`Brand.color.scheme(for:)`) unifying `LightScheme` and `DarkScheme`.
- `Sources/CatbirdBrand/MeasureResolution.swift` — Foundation-only 4pt-rounded reading column width resolver (`MeasureSpec.resolvedWidthPt(bodyPt:lineSpacingMultiplier:)` and `Measure.resolvedWidthPt(for:bodyPt:lineSpacingMultiplier:)`).
- `Sources/CatbirdBrandUI/` — optional `CatbirdBrandUI` library product providing typed SwiftUI & CoreGraphics bindings across all 7 token modules: `SwiftUI.Color`, `CGColor`, and 135° `LinearGradient`; `CGFloat` spacing, control heights, and avatar sizes with a 44pt hit-target `View` modifier and `ButtonStyle`; continuous `RoundedRectangle` and `Capsule` radius shapes; `SwiftUI.Font` typography roles; environment-aware `SwiftUI.Animation` (with automatic Reduce Motion fallbacks); and `SwiftUI.Material`.
- `Scripts/generate.sh` — regenerates both the Swift types and the JSON snapshot from the source-of-truth Pkl modules. Supports `CATBIRD_BRAND_TOKENS_DIR` for isolated workspace regeneration.

## Usage

### Foundation-only (`CatbirdBrand`)

```swift
import CatbirdBrand

let accent = Brand.color.catbird.accentLight       // "#5192FF"
let onAccent = Brand.color.catbird.onAccent.light  // "#FFFFFF"
let scheme = Brand.color.scheme(for: .dim)         // any SurfaceScheme
let bgHex = scheme.background                      // "#111318"
let radius = Brand.radius.md                       // 12
let minHit = Brand.control.height.minHitTarget     // 44
let enterResponse = Brand.motion.enter.response    // 0.35
let displayWidth = Brand.type.display.widthPercent // 125
let feedWidth = Brand.type.measure.feed.resolvedWidthPt(bodyPt: 17.0) // 596
```

### SwiftUI & CoreGraphics (`CatbirdBrandUI`)

```swift
import CatbirdBrand
import CatbirdBrandUI
import SwiftUI

let scheme = Brand.color.scheme(for: .dim)
let background = scheme.backgroundColor                  // SwiftUI.Color
let accent = Brand.color.catbird.accentColor(for: .dim)  // SwiftUI.Color
let gradient = Brand.color.catbird.brandGradient         // 135° LinearGradient
let glass = Brand.material.regular.swiftUIMaterial       // .regularMaterial

struct BrandCard: View {
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: Brand.space.s3Pt) {
            Text("Catbird")
                .brandTypography(Brand.type.display)
            Button {
                isExpanded.toggle()
            } label: {
                Text("Toggle")
                    .frame(height: Brand.control.height.smPt)
                    .padding(.horizontal, Brand.space.s4Pt)
                    .background(gradient, in: Brand.radius.pillShape)
            }
            .buttonStyle(.brandMinHitTarget)
        }
        .padding(Brand.space.s4Pt)
        .background(glass, in: Brand.radius.mdShape)
        .brandAnimation(Brand.motion.enter, value: isExpanded)
    }
}
```

## Regenerate and verify the tokens

Install the Pkl CLI and `jq`. `Scripts/generate.sh` reads `../docs/brand/tokens` in the full Catbird workspace. For a separate package checkout, set `CATBIRD_BRAND_TOKENS_DIR` to the directory containing `Catbird.pkl` and its modules. The script replaces the generated Swift files and bundled JSON.

```bash
./Scripts/generate.sh
python3 Scripts/test-strip-pkl-swift.py
swift test
```

On a standalone checkout (without `pkl` or the sibling `../docs/brand/tokens` directory), run `python3 Scripts/test-strip-pkl-swift.py` to execute the repeatable generation and post-processor parity test suite.

When editing shared Pkl modules in the full Catbird workspace, run `./docs/brand/scripts/gen-all.sh` from the workspace root (`../docs/brand/scripts/gen-all.sh` from this package) so Swift, Kotlin, Rust, and web token outputs stay synchronized. Review the generated diff and run `swift test` to check the token values, reading widths, and color contrast thresholds. The repository’s GitHub Actions workflow builds the DocC reference with `Scripts/build-docs-site.sh`.

## Dependencies

`CatbirdBrand` has zero runtime dependencies — all generated token types are plain `Decodable`, `Hashable`, and `Sendable` Swift structs decoded with `Foundation`. The Pkl CLI (with Apple's `pkl-swift` generator) is only required when regenerating tokens via `Scripts/generate.sh`, which automatically strips `PklSwift` runtime bindings from the generated Swift files.

### Migration from `PklSwift` bindings (breaking change)

To eliminate `apple/pkl-swift` (and its transitive dependencies) from the package graph, the codegen post-processor (`Scripts/strip-pkl-swift.py`) removes the following `PklSwift` runtime APIs from all generated `catbird_*` types (`catbird_Color`, `catbird_Control`, `catbird_Material`, `catbird_Motion`, `catbird_Radius`, `catbird_Space`, and `catbird_Type`):

- `import PklSwift` (the `PklSwift` module is no longer linked or re-exported)
- `PklRegisteredType` protocol conformances
- `public static let registeredIdentifier: String` properties
- `public static func loadFrom(source:)` and `public static func loadFrom(evaluator:source:)` methods

All public module namespaces, struct definitions, properties, initializers, and `Decodable`, `Hashable`, and `Sendable` conformances are preserved.

**How to migrate:**

1. **Reading bundled tokens (recommended):** Access tokens directly through the `Brand` namespace (`Brand.color`, `Brand.type`, `Brand.space`, `Brand.radius`, `Brand.control`, `Brand.motion`, `Brand.material`) instead of calling `loadFrom(...)`.
2. **Loading custom or external token snapshots without `PklSwift`:** Evaluate your Pkl module to JSON ahead of time (for example, `pkl eval Radius.pkl --format json > radius.json`) and decode the generated `Decodable` struct directly with `Foundation.JSONDecoder`:

```swift
import CatbirdBrand
import Foundation

// 1. Decode a standalone JSON snapshot exported via `pkl eval Radius.pkl --format json`
let jsonURL = URL(fileURLWithPath: "/path/to/radius.json")
let radiusData = try Data(contentsOf: jsonURL)
let customRadius = try JSONDecoder().decode(catbird_Radius.Module.self, from: radiusData)

// 2. Or decode from the bundled `Brand.tokensData` snapshot into a custom container
struct BrandSnapshot: Decodable {
    let version: String
    let radius: catbird_Radius.Module
    let motion: catbird_Motion.Module
}

let snapshot = try JSONDecoder().decode(BrandSnapshot.self, from: Brand.tokensData)
```

If your application still needs live in-process Pkl evaluation, add `apple/pkl-swift` directly to your own package manifest rather than relying on `CatbirdBrand` to re-export `PklSwift`.

## Formatting and git hooks

Install the repository-local pre-commit hook to run `swift format lint --strict` on staged handwritten Swift index content before committing (generated files under `Sources/CatbirdBrand/Generated/` are skipped automatically):

```bash
bash Scripts/install-hooks.sh
```

The installer only creates `.git/hooks/pre-commit` when `core.hooksPath` is unset and no repository-local `pre-commit` hook exists (repeated runs after automatic installation are idempotent). If `core.hooksPath` is configured or a repository-local `pre-commit` hook already exists, the installer leaves existing hooks, their permissions, and Git configuration untouched and prints manual chaining instructions.

To auto-format handwritten files locally using `.swift-format`:

```bash
swift format format --in-place --recursive --configuration .swift-format Package.swift Sources/CatbirdBrand/*.swift Sources/CatbirdBrandUI Tests
```

## License

Licensed under either the [MIT license](LICENSE-MIT) or the [Apache License 2.0](LICENSE-APACHE), at your option.
