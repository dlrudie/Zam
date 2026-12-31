# perf(ui): slide toggle knobs and the call window with transforms

Branch: `pr/transform-slides`

## Why

The toggle knob moved by animating its inline-start inset and the call window snapped to a side by
animating `left`/`top`. Both lay the page out on every frame, which is visible as stutter on a
120 Hz phone.

## What changes

- `ToggleSwitch.svelte`: the knob rests at the start and slides 1.25rem with `translate`, mirrored
  in right-to-left text (`mirror:`). Both sizes keep their look.
- `CallPipOverlay.svelte`: letting go puts the window at its spot at once and plays a 180 ms
  `translate` from where it was let go (Web Animations). Reduced motion skips it, as before.

## Testing

- `npm run check`, `npm run lint` and `npx vitest run` pass (Node 26 with
  `NODE_OPTIONS=--no-experimental-webstorage`).
- [ ] Toggles in Settings in both sizes, in English and in a right-to-left language.
- [ ] Dragging the call window to each side, with and without Reduce Motion.

## About this pull request

Written with Claude Code (Claude Opus 5.5) and reviewed by me; the commit carries a
`Co-Authored-By` trailer.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
