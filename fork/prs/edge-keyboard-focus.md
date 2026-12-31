# fix(edge): keep a focused field above the keyboard

Branch: `pr/edge-keyboard-focus`

## Why

With the edge-to-edge layout (iOS 27.1 and later), a text field near the end of a settings page
stays under the keyboard when tapped: Settings > Plugins > Repos is the easiest place to see it. The
app is resized to what the keyboard leaves and the page is pinned at the top, so iOS no longer
scrolls the field into view, and full-screen settings didn't shrink at all.

## What changes

- Full-screen settings (`.settings-dialog` on phones) are an overlay above the app, so they kept the
  whole screen's height when the app shrank. While the keyboard is up they now take the height it
  leaves, from a new `--keyboard-top` variable that `keepBarsInView` sets beside `data-keyboard`.
- `keepBarsInView` scrolls the focused field's list just enough to show it above the keyboard once
  the keyboard is up, and when another field is focused while it stays up. Only real scroll boxes
  move; the page and clipping boxes stay pinned as before. The arithmetic is `revealScroll`, with
  tests.
- Nothing changes without edge-to-edge: `fitAboveKeyboard` still does the work there.

## Testing

- `npm run check`, `npm run lint` and the `edgeToEdge` tests pass.
- Tested on a real iPhone: the Repos field in Settings > Plugins now sits above the keyboard.

## About this pull request

Written with Claude Code (Claude Opus 5.5) and reviewed by me; the commits carry a
`Co-Authored-By` trailer.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
