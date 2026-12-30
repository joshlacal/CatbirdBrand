# Changelog

## Unreleased

- Enforce `-Xswiftc -strict-concurrency=complete -Xswiftc -warnings-as-errors` and require non-empty `CHANGELOG.md` notes in the release workflow.
- Add `CatbirdBrandUI` to `.spi.yml` `documentation_targets`.

## 0.3.0 - 2026-12-28

- **Breaking:** Remove `apple/pkl-swift` from runtime package dependencies and strip `PklSwift` bindings (`PklRegisteredType` conformances, `registeredIdentifier` properties, and `loadFrom(source:)` / `loadFrom(evaluator:source:)` methods) from generated `catbird_*` types so `CatbirdBrand` has zero runtime dependencies. Existing clients that called `loadFrom(...)` can migrate to `Brand.*` or decode JSON snapshots directly with `Foundation.JSONDecoder` (see `README.md` for migration examples).
- Dual-license the package under MIT OR Apache-2.0.
- Document token regeneration, workspace `gen-all` synchronization, installation, and `Brand.control` in DocC.
- Add Swift Package Index configuration (`.spi.yml`) and automated GitHub Release publishing.

## 0.2.2 - 2026-12-02

- Regenerate `Type.measure` tokens and add measure contract tests.

## 0.2.1 - 2026-11-29

- Enforce white-on-blue `onAccent` contrast (`>= 3.0:1`) and High Contrast `accentText` with WCAG policy tests.

## 0.2.0 - 2026-11-27

- Regenerate design tokens (`Radius`, `Control`, `Color` light/border/onAccent, numeric `Motion`) and add WCAG/parity tests.
- Publish DocC documentation to GitHub Pages.

## 0.1.0 - 2026-04-18

- Initial `CatbirdBrand` Swift package with Catbird design tokens.
