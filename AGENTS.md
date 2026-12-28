# AGENTS.md (`CatbirdBrand`)

Canonical instructions for coding agents working in `CatbirdBrand` (`CLAUDE.md` imports this file). Global operating rules: `~/Developer/AGENTS.md`.

## Source-of-Truth Rule (Never Hand-Edit Generated Tokens)

`CatbirdBrand` exposes Catbird's cross-platform design tokens (`Brand.color`, `Brand.type`, `Brand.space`, `Brand.radius`, `Brand.control`, `Brand.motion`, `Brand.material`) as a Swift Package (iOS 17+, macOS 14+, watchOS 10+, tvOS 17+, visionOS 1+).

- **Single source of truth:** Pkl modules in the workspace root at `../docs/brand/tokens/*.pkl` (`Catbird.pkl`).
- **Never hand-edit:**
  - `Sources/CatbirdBrand/Generated/*` (`pkl run @pkl.swift/gen.pkl` output)
  - `Sources/CatbirdBrand/Resources/tokens.json` (`pkl eval` snapshot)
- **Hand-written facade:** `Sources/CatbirdBrand/Brand.swift` and `Tests/CatbirdBrandTests/`.

## Regenerate & Verify

Requires `pkl`, `jq`, and Swift. In the `Catbird+Petrel` workspace, run the cross-platform generator from the workspace root so Swift, Kotlin (`android/Catbird/app/src/generated/brand/`), Rust (`catbird-brand/`), CSS, and `docs/brand/tokens/__tests__/snapshot.json` stay synchronized:

```bash
export CTL_AGENT="${CTL_AGENT:-agent-catbird-brand}"

# Full cross-platform regeneration (from workspace root)
(cd .. && ./docs/brand/scripts/gen-all.sh)

# Package-only regeneration (set CATBIRD_BRAND_TOKENS_DIR if tokens live outside ../docs/brand/tokens)
./Scripts/generate.sh

# Run token value, reading-measure, and contrast-threshold tests
~/.cargo/bin/ctl run --slot xcode -- swift test

# Optional DocC site build check
./Scripts/build-docs-site.sh
```

Checkpoint with `jj new` before running generators, inspect `jj diff`, and run `jj new` immediately after sealing any commit. Publishing a new SemVer tag is a Red-tier action requiring Josh's explicit approval.
