#!/usr/bin/env bash
# vendor-board.sh — vendor the drag and drop libraries the Kanban pages run, so they work from file://.
#
#   scripts/vendor-board.sh
#
# Packages are installed with --ignore-scripts into a throwaway directory and never run; only their built
# browser files are copied. SortableJS ships a browser build. Pragmatic drag and drop is ES modules, so it is
# bundled to one script (scripts/vendor/pdnd-entry.mjs) that sets a global, PDND.
# Output: assets/vendor/board/<lib>/ with the script and a LICENSE.
# To upgrade: change a version below, run this, then update `version`, `bytes`, `gz` and the cdn URL in
# assets/catalog.js (LIBS). The script prints the sizes.
set -euo pipefail

SORTABLE=1.15.7; PDND=4.0.1; HITBOX=3.0.0; ESBUILD=0.25.11

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/assets/vendor/board"
WORK="$(mktemp -d)"
trap '/usr/bin/trash "$WORK"' EXIT

echo "→ installing in $WORK"
cp "$ROOT/scripts/vendor/pdnd-entry.mjs" "$WORK/entry.mjs"
cd "$WORK"
npm init -y >/dev/null
npm install --ignore-scripts --no-audit --no-fund --save-exact \
  "sortablejs@$SORTABLE" "@atlaskit/pragmatic-drag-and-drop@$PDND" "@atlaskit/pragmatic-drag-and-drop-hitbox@$HITBOX" "esbuild@$ESBUILD"

mkdir -p "$OUT/sortablejs" "$OUT/pragmatic-dnd"
cp node_modules/sortablejs/Sortable.min.js "$OUT/sortablejs/Sortable.min.js"
cp node_modules/sortablejs/LICENSE "$OUT/sortablejs/LICENSE"

echo "→ bundling Pragmatic drag and drop"
npx esbuild entry.mjs --bundle --minify --format=iife --global-name=PDND --target=chrome120 --legal-comments=none \
  --outfile="$OUT/pragmatic-dnd/pdnd.min.js"
# The npm package carries no LICENSE file; the repository's is the Apache-2.0 notice, fetched once and kept in the repo.
[[ -f "$OUT/pragmatic-dnd/LICENSE" ]] || gh api repos/atlassian/pragmatic-drag-and-drop/license -q .content | base64 -d > "$OUT/pragmatic-dnd/LICENSE"

echo "✓ done. Sizes (put in catalog.js LIBS: bytes, gz):"
cd "$OUT"
for f in sortablejs/Sortable.min.js pragmatic-dnd/pdnd.min.js; do
  printf '  %-34s %8s bytes  %8s gz\n' "$f" "$(wc -c < "$f" | tr -d ' ')" "$(gzip -9 -c "$f" | wc -c | tr -d ' ')"
done
