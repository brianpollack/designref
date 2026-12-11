#!/usr/bin/env bash
# vendor-prism2.sh — build the Prism 2 alpha (Lua + Markdown) as one script for the comparison page.
#
#   scripts/vendor-prism2.sh
#
# Prism 2 is published as ES modules, so it is bundled once here, in a throwaway directory (packages are
# installed with --ignore-scripts and never run). Output: assets/vendor/prism2/prism2.min.js and LICENSE.
# To upgrade: change VERSION, run this, then update `version` and the sizes for `prism2` in assets/catalog.js.
set -euo pipefail

VERSION="2.0.0-alpha.1"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/assets/vendor/prism2"
WORK="$(mktemp -d)"
trap '/usr/bin/trash "$WORK"' EXIT

echo "→ working in $WORK"
cp "$ROOT/scripts/vendor/prism2-entry.mjs" "$WORK/entry.mjs"
cp "$ROOT/scripts/vendor/prism2-config.mjs" "$WORK/prism2-config.mjs"
cd "$WORK"
npm init -y >/dev/null
npm install --ignore-scripts --no-audit --no-fund --save-exact "prismjs@$VERSION" esbuild@0.25.11

echo "→ bundling"
npx esbuild entry.mjs --bundle --minify --format=iife --target=chrome120 --legal-comments=none \
  --outfile=prism2.min.js

mkdir -p "$OUT"
cp prism2.min.js "$OUT/prism2.min.js"
cp node_modules/prismjs/LICENSE "$OUT/LICENSE"
RAW=$(wc -c < "$OUT/prism2.min.js" | tr -d ' ')
GZ=$(gzip -9 -c "$OUT/prism2.min.js" | wc -c | tr -d ' ')
echo "✓ wrote $OUT/prism2.min.js — $RAW bytes, $GZ gzipped (put these in catalog.js LIBS.prism2: bytes, gz)"
