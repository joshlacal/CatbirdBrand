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
- `Sources/CatbirdBrandUI/` — optional `CatbirdBrandUI` library product providing typed `SwiftUI.Color`, `CGColor`, `SwiftUI.Animation` (with Reduce Motion fallbacks), and `SwiftUI.Material` bindings.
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

let scheme = Brand.color.scheme(for: .dim)
let background = scheme.backgroundColor                  // SwiftUI.Color
let accent = Brand.color.catbird.accentColor(for: .dim)  // SwiftUI.Color
let enter = Brand.motion.enter.animation(reduceMotion: false)
let glass = Brand.material.regular.swiftUIMaterial       // .regularMaterial
```

## Regenerate and verify the tokens

Install the Pkl CLI and `jq`. `Scripts/generate.sh` reads `../docs/brand/tokens` in the full Catbird workspace. For a separate package checkout, set `CATBIRD_BRAND_TOKENS_DIR` to the directory containing `Catbird.pkl` and its modules. The script replaces the generated Swift files and bundled JSON.

```bash
./Scripts/generate.sh
swift test
```

When editing shared Pkl modules in the full Catbird workspace, run `./docs/brand/scripts/gen-all.sh` from the workspace root (`../docs/brand/scripts/gen-all.sh` from this package) so Swift, Kotlin, Rust, and web token outputs stay synchronized. Review the generated diff and run `swift test` to check the token values, reading widths, and color contrast thresholds. The repository’s GitHub Actions workflow builds the DocC reference with `Scripts/build-docs-site.sh`.

## Dependencies

`CatbirdBrand` has zero runtime dependencies — all generated token types are plain `Decodable`, `Hashable`, and `Sendable` Swift structs decoded with `Foundation`. The Pkl CLI (with Apple's `pkl-swift` generator) is only required when regenerating tokens via `Scripts/generate.sh`, which automatically strips `PklSwift` runtime bindings from the generated Swift files.

## Formatting and git hooks

Enable the repository pre-commit hook to run `swift format lint --strict` on staged handwritten Swift files before committing (generated files under `Sources/CatbirdBrand/Generated/` are skipped automatically):

```bash
git config core.hooksPath .githooks
```

To auto-format handwritten files locally using `.swift-format`:

```bash
swift format format --in-place Package.swift Sources/CatbirdBrand/Brand.swift Tests
```

## License

Licensed under either the [MIT license](LICENSE-MIT) or the [Apache License 2.0](LICENSE-APACHE), at your option.
