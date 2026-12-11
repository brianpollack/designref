/**
 * codemirror-entry.mjs — the pieces of CodeMirror 6 this site's demos use, gathered into one object.
 * scripts/vendor-codemirror.sh bundles this file into assets/vendor/codemirror/codemirror.min.js,
 * which defines `window.CM`. Add an export here only when a demo needs it: every one adds bytes.
 */
import { EditorState, Compartment } from '@codemirror/state';
import {
  EditorView, keymap, lineNumbers, highlightActiveLine, highlightActiveLineGutter, drawSelection,
} from '@codemirror/view';
import {
  defaultKeymap, history, historyKeymap, indentWithTab,
} from '@codemirror/commands';
import {
  StreamLanguage, LanguageDescription, LanguageSupport, syntaxHighlighting,
  bracketMatching, indentOnInput, foldGutter, foldKeymap,
} from '@codemirror/language';
import { closeBrackets, closeBracketsKeymap } from '@codemirror/autocomplete';
import { markdown } from '@codemirror/lang-markdown';
import { lua } from '@codemirror/legacy-modes/mode/lua';
import { classHighlighter } from '@lezer/highlight';

/** Lua as a CodeMirror language. It is a legacy (stream) mode, which is fine for coloring and indenting. */
const luaSupport = new LanguageSupport(StreamLanguage.define(lua));

/**
 * Markdown whose fenced blocks are colored by the named language: ```lua gets the Lua mode.
 * `codeLanguages` is how the Markdown parser finds a language for a fence's info string.
 */
const markdownWithLua = () => markdown({
  codeLanguages: [LanguageDescription.of({ name: 'lua', alias: ['lua'], support: luaSupport })],
});

window.CM = {
  EditorState, Compartment, EditorView, keymap, lineNumbers, highlightActiveLine, highlightActiveLineGutter,
  drawSelection, defaultKeymap, history, historyKeymap, indentWithTab, syntaxHighlighting, classHighlighter,
  bracketMatching, indentOnInput, foldGutter, foldKeymap, closeBrackets, closeBracketsKeymap,
  lua: () => luaSupport, markdown: markdownWithLua,
};
