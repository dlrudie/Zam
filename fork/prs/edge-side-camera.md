# fix(edge): a camera low on one side takes only the strip beside it

Branch: `pr/edge-side-camera`

## Why

Depends on #114: this branch is built on it, so until #114 is merged its two commits show here too.
Only the last commit, `fix(edge): a camera low on one side takes only the strip beside it`, is new.

On a closed iPhone Duo held sideways with the camera in the bottom-right corner, every settings
line and the header's buttons moved in from the right edge, all the way up the screen. With the
camera in the top-left corner only the lines beside it moved, as intended.

iOS also reports a safe area down the side the camera is on. `blocksFrom` turned that into a strip
running from the top of the screen down to the lowest block in it, which is right for a camera at
the top and covers the whole side for one at the bottom.

## What changes

- `blocksFrom` takes the viewport height (`window.innerHeight`). A block whose middle is in the
  lower half takes the side strip only beside itself. Blocks at the top keep the strip from the top
  of the screen, exactly as before, as does the fallback when iOS reports nothing on that side.
- Tests for a camera column and a camera dot low on the right.

## Testing

- `npm run check` and the `edgeToEdge` and `settingsClearance` tests pass.
- Tested on a real iPhone Duo, closed and held sideways both ways and upright: settings, the header
  and the message box clear the camera, and only the lines beside it move.

## About this pull request

Written with Claude Code (Claude Opus 5.5) and reviewed by me; the commit carries a
`Co-Authored-By` trailer.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
