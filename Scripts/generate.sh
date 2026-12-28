#!/usr/bin/env bash
# Regenerates Swift token types AND the bundled tokens.json resource
# from docs/brand/tokens/*.pkl.
#
# Environment overrides:
#   CATBIRD_BRAND_TOKENS_DIR — directory containing Catbird.pkl and submodules
#                              (default: ../docs/brand/tokens relative to package root)
#
# - Swift types: emitted by `pkl run @pkl.swift/gen.pkl` into
#   Sources/CatbirdBrand/Generated/. One catbird_<Submodule>.pkl.swift
#   per Pkl submodule. Generator is Apple's pkl-swift v0.8.2+.
# - Resource: tokens.json is the pkl eval output that Brand.swift
#   decodes at first access.
set -euo pipefail

PACKAGE_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORKSPACE_ROOT="$(cd "$PACKAGE_ROOT/.." && pwd)"
TOKENS_DIR="${CATBIRD_BRAND_TOKENS_DIR:-$WORKSPACE_ROOT/docs/brand/tokens}"

GEN_OUT="$PACKAGE_ROOT/Sources/CatbirdBrand/Generated"
RES_OUT="$PACKAGE_ROOT/Sources/CatbirdBrand/Resources/tokens.json"
LOCKFILE="$PACKAGE_ROOT/Scripts/PklProject.deps.json"
PKL_SWIFT_URI="package://pkg.pkl-lang.org/pkl-swift/pkl.swift@0.8.2"

if [[ ! -d "$TOKENS_DIR" ]]; then
  echo "Error: $TOKENS_DIR not found" >&2
  exit 1
fi

if [[ ! -f "$LOCKFILE" ]]; then
  echo "Error: $LOCKFILE not found" >&2
  exit 1
fi

PKL_SWIFT_SHA256="$(jq -er '.resolvedDependencies["package://pkg.pkl-lang.org/pkl-swift/pkl.swift@0"].checksums.sha256' "$LOCKFILE")"
if [[ ! "$PKL_SWIFT_SHA256" =~ ^[0-9a-f]{64}$ ]]; then
  echo "Error: invalid pkl.swift sha256 checksum in $LOCKFILE" >&2
  exit 1
fi

STAGING_DIR="$(mktemp -d "${TMPDIR:-/tmp}/catbird-brand-generate.XXXXXX")"
GEN_TMP=""
RES_TMP=""
cleanup() {
  rm -rf "$STAGING_DIR"
  if [[ -n "$GEN_TMP" && -e "$GEN_TMP" ]]; then
    rm -rf "$GEN_TMP"
  fi
  if [[ -n "$RES_TMP" && -e "$RES_TMP" ]]; then
    rm -f "$RES_TMP"
  fi
}
trap cleanup EXIT

STAGING_GEN="$STAGING_DIR/Generated"
STAGING_RES="$STAGING_DIR/tokens.json"
mkdir -p "$STAGING_GEN"

# 1. Regenerate Swift types into staging using the checksum-pinned generator,
#    then strip unused PklSwift runtime bindings for a zero-dependency package.
#    Skip the top-level Catbird.pkl — its fields are untyped module references
#    that emit AnyHashable?; consumers use the typed submodules directly.
pkl run "${PKL_SWIFT_URI}::sha256:${PKL_SWIFT_SHA256}#/gen.pkl" \
  "$TOKENS_DIR/Color.pkl" \
  "$TOKENS_DIR/Space.pkl" \
  "$TOKENS_DIR/Radius.pkl" \
  "$TOKENS_DIR/Control.pkl" \
  "$TOKENS_DIR/Type.pkl" \
  "$TOKENS_DIR/Motion.pkl" \
  "$TOKENS_DIR/Material.pkl" \
  -o "$STAGING_GEN/"

python3 "$PACKAGE_ROOT/Scripts/strip-pkl-swift.py" "$STAGING_GEN"

# 2. Regenerate the JSON snapshot resource into staging.
pkl eval "$TOKENS_DIR/Catbird.pkl" --format json | jq -S . > "$STAGING_RES"

if ! compgen -G "$STAGING_GEN/*.swift" > /dev/null; then
  echo "Error: no Swift files generated in $STAGING_GEN" >&2
  exit 1
fi

if [[ ! -s "$STAGING_RES" ]]; then
  echo "Error: generated $STAGING_RES is empty" >&2
  exit 1
fi

# 3. Swap staged outputs into place only after all commands succeed.
mkdir -p "$(dirname "$GEN_OUT")" "$(dirname "$RES_OUT")"

GEN_TMP="$(mktemp -d "$(dirname "$GEN_OUT")/.Generated.XXXXXX")"
cp -R "$STAGING_GEN/." "$GEN_TMP/"

RES_TMP="$(mktemp "$(dirname "$RES_OUT")/.tokens.json.XXXXXX")"
cp "$STAGING_RES" "$RES_TMP"

rm -rf "$GEN_OUT"
mv "$GEN_TMP" "$GEN_OUT"
GEN_TMP=""

mv "$RES_TMP" "$RES_OUT"
RES_TMP=""

echo "Regenerated:"
ls "$GEN_OUT"
echo ""
echo "Snapshot: $RES_OUT ($(wc -c < "$RES_OUT") bytes)"
