// Entry for the Pragmatic drag and drop bundle (scripts/vendor-board.sh). Only what the board page uses;
// esbuild turns the exports into one global, `PDND`, so the file loads from file:// with a plain <script>.
export { draggable, dropTargetForElements, monitorForElements } from '@atlaskit/pragmatic-drag-and-drop/element/adapter';
export { combine } from '@atlaskit/pragmatic-drag-and-drop/combine';
export { attachClosestEdge, extractClosestEdge } from '@atlaskit/pragmatic-drag-and-drop-hitbox/closest-edge';
