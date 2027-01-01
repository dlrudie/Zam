# fix(edge): keep a repo theme's swatches still as its row slides

Branch: `pr/edge-theme-swatches`

## Why

Depends on #114: this branch is built on it, so until #114 is merged its two commits show here too.
Only the last commit, `fix(edge): keep a repo theme's swatches still as its row slides`, is new.

In Settings > Plugins > Themes on an iPhone Duo, a theme row that passes the camera moves in from
it, and keeps the height its text needs when narrower so the page never jumps (settingsClearance).
The colour swatches sat right under the description, though, so they moved down as the text wrapped
and back up as it unwrapped, which is jarring while scrolling.

## What changes

- The theme row's text column stretches to the row's height, and with the layout edge to edge
  (`:root[data-edge] .theme-swatches`) the swatches stay at its bottom. The text wraps into the
  space the row already keeps, and the swatches don't move.
- Elsewhere the row looks as before: the swatches keep their place under the description, so they
  don't drift away from it when the buttons beside them are taller. `mt-1.5` becomes `pt-1.5` so
  the gap above them stays the same either way.

## Testing

- `npm run check` and the `edgeToEdge` and `settingsClearance` tests pass.
- Tested on a real iPhone Duo: the theme rows slide past the camera with only the text wrapping,
  and the swatches stay put.

## About this pull request

Written with Claude Code (Claude Opus 5.5) and reviewed by me; the commits carry a
`Co-Authored-By` trailer.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
