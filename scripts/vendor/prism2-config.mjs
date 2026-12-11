/**
 * prism2-config.mjs — runs before Prism 2's core. The core reads `globalThis.Prism` (when it is a plain
 * object) as its settings, so this sets `manual: true` (never scan the page on load) and remembers what was
 * there, so the demo's own `Prism` (version 1) is not lost.
 */
const saved = globalThis.Prism;
globalThis.Prism = { manual: true };
export const restore = () => { if (saved === undefined) delete globalThis.Prism; else globalThis.Prism = saved; };
