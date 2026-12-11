#!/usr/bin/env bash
# vendor-codemirror.sh — build the CodeMirror 6 bundle the site loads from a plain <script> tag.
#
#   scripts/vendor-codemirror.sh
#
# CodeMirror 6 is ES modules only, so it needs a bundler once. This script does that in a throwaway
# directory (packages are installed with --ignore-scripts and never run), then copies the single minified
# file and the license into assets/vendor/codemirror/. The site itself stays build-free.
# To upgrade: change the versions below, run this, then bump `version` and `cdn` for `codemirror` in
# assets/catalog.js (LIBS) to match.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/assets/vendor/codemirror"
WORK="$(mktemp -d)"
trap '/usr/bin/trash "$WORK"' EXIT

echo "→ working in $WORK"
cp "$ROOT/scripts/vendor/codemirror-entry.mjs" "$WORK/entry.mjs"
cd "$WORK"
npm init -y >/dev/null

echo "→ installing packages (no install scripts)"
npm install --ignore-scripts --no-audit --no-fund --save-exact \
  @codemirror/state@6.5.2 @codemirror/view@6.38.6 @codemirror/commands@6.9.0 \
  @codemirror/language@6.11.3 @codemirror/autocomplete@6.19.0 @codemirror/lang-markdown@6.5.0 \
  @codemirror/legacy-modes@6.5.2 @lezer/highlight@1.2.1 esbuild@0.25.11

echo "→ bundling"
npx esbuild entry.mjs --bundle --minify --format=iife --target=chrome120 --legal-comments=none \
  --outfile=codemirror.min.js

mkdir -p "$OUT"
cp codemirror.min.js "$OUT/codemirror.min.js"
cp node_modules/@codemirror/view/LICENSE "$OUT/LICENSE"
{ echo; echo "Bundled packages (all MIT, Marijn Haverbeke and others):"; npm ls --all --parseable=false 2>/dev/null | rg -o "@(codemirror|lezer)/[a-z-]+@[0-9.]+" | sort -u; } >> "$OUT/LICENSE"

echo "✓ wrote $OUT/codemirror.min.js ($(wc -c < "$OUT/codemirror.min.js" | tr -d ' ') bytes)"
