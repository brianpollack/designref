#!/usr/bin/env bash
# vendor-charts.sh — vendor the charting libraries the Charts pages run, so they work from file://.
#
#   scripts/vendor-charts.sh
#
# Packages are installed with --ignore-scripts into a throwaway directory and never run; only their
# built browser files are copied. ECharts is bundled to bar charts only (scripts/vendor/echarts-entry.mjs).
# Output: assets/vendor/charts/<lib>/ with the script, a LICENSE, and for Carbon Charts its stylesheet.
# To upgrade: change a version below, run this, then update `version`, `bytes` and `gz` in assets/catalog.js
# (the script prints the numbers) and the matching cdn URL.
set -euo pipefail

CHARTJS=4.6.3; ECHARTS=6.1.0; D3=7.9.2; PLOT=0.6.19; CARBON=1.27.28; ESBUILD=0.25.11

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/assets/vendor/charts"
WORK="$(mktemp -d)"
trap '/usr/bin/trash "$WORK"' EXIT

echo "→ installing in $WORK"
cp "$ROOT/scripts/vendor/echarts-entry.mjs" "$WORK/entry.mjs"
cd "$WORK"
npm init -y >/dev/null
npm install --ignore-scripts --no-audit --no-fund --save-exact \
  "chart.js@$CHARTJS" "echarts@$ECHARTS" "d3@$D3" "@observablehq/plot@$PLOT" "@carbon/charts@$CARBON" "esbuild@$ESBUILD"

# copy <from node_modules> <to assets/vendor/charts/...>
put() { mkdir -p "$(dirname "$OUT/$2")"; cp "node_modules/$1" "$OUT/$2"; }

put chart.js/dist/chart.umd.js             chartjs/chart.umd.js
put chart.js/LICENSE.md                    chartjs/LICENSE
put d3/dist/d3.min.js                      d3/d3.min.js
put d3/LICENSE                             d3/LICENSE
put @observablehq/plot/dist/plot.umd.min.js plot/plot.umd.min.js
put @observablehq/plot/LICENSE             plot/LICENSE
put @carbon/charts/dist/umd/bundle.umd.js  carbon-charts/bundle.umd.js
put @carbon/charts/styles.min.css          carbon-charts/styles.min.css
put @carbon/charts/LICENSE.md              carbon-charts/LICENSE

echo "→ bundling ECharts (bar chart only)"
mkdir -p "$OUT/echarts"
npx esbuild entry.mjs --bundle --minify --format=iife --target=chrome120 --legal-comments=none \
  --outfile="$OUT/echarts/echarts-bar.min.js"
put echarts/LICENSE echarts/LICENSE

echo "✓ done. Sizes (put in catalog.js LIBS: bytes, gz):"
for f in chartjs/chart.umd.js d3/d3.min.js plot/plot.umd.min.js carbon-charts/bundle.umd.js carbon-charts/styles.min.css echarts/echarts-bar.min.js; do
  printf '  %-34s %8s bytes  %8s gz\n' "$f" "$(wc -c < "$OUT/$f" | tr -d ' ')" "$(gzip -9 -c "$OUT/$f" | wc -c | tr -d ' ')"
done
