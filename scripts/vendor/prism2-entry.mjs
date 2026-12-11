/**
 * prism2-entry.mjs — Prism 2 (alpha) with only Lua and Markdown, as one script.
 * scripts/vendor-prism2.sh bundles this into assets/vendor/prism2/prism2.min.js, which defines
 * `window.Prism2` (a separate name, so it can sit beside Prism 1 on a comparison page).
 *
 * Prism 2 loads languages on demand from a URL, which a file:// page cannot do. So this adds the
 * grammars it needs up front. Import paths are the package's own source files, because its `exports`
 * map only publishes the built `dist/` files.
 */
import './prism2-config.mjs';   // must come first: sets manual mode before the core reads its config
import prism from './node_modules/prismjs/src/core/prism.js';
import markup from './node_modules/prismjs/src/languages/markup.js';
import markdown from './node_modules/prismjs/src/languages/markdown.js';
import lua from './node_modules/prismjs/src/languages/lua.js';
import { restore } from './prism2-config.mjs';

for (const def of [markup, markdown, lua]) prism.languageRegistry.add(def);

restore();                  // give `window.Prism` back to whatever (Prism 1) owned it
window.Prism2 = prism;
