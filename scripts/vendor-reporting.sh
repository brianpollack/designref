#!/usr/bin/env bash
# vendor-reporting.sh — vendor the libraries the General Reporting pages run, so they work from file://.
#
#   scripts/vendor-reporting.sh
#
# Packages are installed with --ignore-scripts into a throwaway directory and never run; only their
# built browser files are copied. Output: assets/vendor/reporting/<lib>/ with the script(s) and a LICENSE.
# To upgrade: change a version below, run this, then update `version`, `bytes`, `gz` and the cdn URL in
# assets/catalog.js (LIBS). The script prints the sizes.
set -euo pipefail

VEGA=6.4.2; VEGALITE=6.5.0; VEGAEMBED=7.5.0; PLOTLY=4.3.1; UPLOT=1.6.32
CYTOSCAPE=3.35.1; VISNETWORK=10.1.7; PDFMAKE=0.3.16; JSPDF=4.2.1; AUTOTABLE=5.0.9

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/assets/vendor/reporting"
WORK="$(mktemp -d)"
trap '/usr/bin/trash "$WORK"' EXIT

echo "→ installing in $WORK"
cd "$WORK"
npm init -y >/dev/null
npm install --ignore-scripts --no-audit --no-fund --save-exact \
  "vega@$VEGA" "vega-lite@$VEGALITE" "vega-embed@$VEGAEMBED" "plotly.js-basic-dist-min@$PLOTLY" "uplot@$UPLOT" \
  "cytoscape@$CYTOSCAPE" "vis-network@$VISNETWORK" "pdfmake@$PDFMAKE" "jspdf@$JSPDF" "jspdf-autotable@$AUTOTABLE"

# put <from node_modules> <to assets/vendor/reporting/...>
put() { mkdir -p "$(dirname "$OUT/$2")"; cp "node_modules/$1" "$OUT/$2"; }

# Charts
put vega/build/vega.min.js                       vega/vega.min.js
put vega/LICENSE                                 vega/LICENSE
put vega-lite/build/vega-lite.min.js             vega/vega-lite.min.js
put vega-embed/build/vega-embed.min.js           vega/vega-embed.min.js
put plotly.js-basic-dist-min/plotly-basic.min.js plotly/plotly-basic.min.js
put plotly.js-basic-dist-min/LICENSE             plotly/LICENSE
put uplot/dist/uPlot.iife.min.js                 uplot/uPlot.iife.min.js
put uplot/dist/uPlot.min.css                     uplot/uPlot.min.css
put uplot/LICENSE                                uplot/LICENSE
# Graphs
put cytoscape/dist/cytoscape.min.js              cytoscape/cytoscape.min.js
put cytoscape/LICENSE                            cytoscape/LICENSE
put vis-network/standalone/umd/vis-network.min.js vis-network/vis-network.min.js
put vis-network/LICENSE-MIT                      vis-network/LICENSE
# Reports. pdfmake gets its 24 KB standard Helvetica instead of the 855 KB Roboto file.
put pdfmake/build/pdfmake.min.js                 pdfmake/pdfmake.min.js
put pdfmake/build/standard-fonts/Helvetica.js    pdfmake/Helvetica.js
put pdfmake/LICENSE                              pdfmake/LICENSE
put jspdf/dist/jspdf.umd.min.js                  jspdf/jspdf.umd.min.js
put jspdf/LICENSE                                jspdf/LICENSE
put jspdf-autotable/dist/jspdf.plugin.autotable.min.js jspdf/jspdf.plugin.autotable.min.js
put jspdf-autotable/LICENSE.txt                  jspdf/LICENSE-autotable

echo "✓ done. Sizes (put in catalog.js LIBS: bytes, gz):"
cd "$OUT"
for f in */*.js */*.css; do
  printf '  %-40s %8s bytes  %8s gz\n' "$f" "$(wc -c < "$f" | tr -d ' ')" "$(gzip -9 -c "$f" | wc -c | tr -d ' ')"
done
