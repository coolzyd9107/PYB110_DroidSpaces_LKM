#!/usr/bin/env bash
# Build the installable KernelSU module zip from module/.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROP="$ROOT/module/module.prop"
DIST="$ROOT/dist"

command -v zip >/dev/null 2>&1 || {
  echo "zip is required" >&2
  exit 1
}

VERSION="$(sed -n 's/^version=//p' "$PROP" | head -n 1)"
[ -n "$VERSION" ] || {
  echo "module.prop has no version=" >&2
  exit 1
}

NAME="droidspaces_lkm-${VERSION}.zip"
mkdir -p "$DIST"
rm -f "$DIST/$NAME" "$DIST/SHA256SUMS"

# The zip root must be the module root: module.prop, scripts, ko/, webroot/.
(cd "$ROOT/module" && zip -qr1 "$DIST/$NAME" .)
(cd "$DIST" && sha256sum "$NAME" > SHA256SUMS)

echo "$DIST/$NAME"
cat "$DIST/SHA256SUMS"
