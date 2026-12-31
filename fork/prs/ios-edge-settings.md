# feat(ios): keep settings pages clear of the clock and camera

Branch: `pr/ios-edge-settings`

**Depends on #<edge-to-edge PR>** ("lay out around the clock and camera"); until that is merged this
pull request also shows its commit. Review only the second commit.

## Why

Edge to edge, a settings page runs under the clock and camera too, and its rows are not bars that
can simply be padded: a page holds switches, text, fields, lists and previews.

## What changes

- `src/lib/utils/settingsClearance.ts` finds each full-width line of a settings page, and a line
  beside a block gives up the part it covers on that side, sliding there with a `translate`
  animation as it scrolls past. Text that would wrap when narrower keeps that height throughout, so
  the page never changes height while it scrolls. The scroll path reads only scroll offsets.
- Lines are measured where the page will rest, before its first frame, so a page slides in already
  clear (search icon included).
- `app.css`: settings pages cannot be dragged sideways while a line is moving.
- Test for the geometry (`settingsClearance.test.ts`); `docs/architecture/platforms.md`.

## Testing

- `npm run check`, `npm run lint` and `npx vitest run` pass (Node 26 with
  `NODE_OPTIONS=--no-experimental-webstorage`).
- [ ] On iOS 27.1: open Settings and each page, scroll past the clock in portrait and landscape,
      bounce at the top and bottom.

## About this pull request

Written with Claude Code (Claude Opus 5.5) and reviewed by me; the commit carries a
`Co-Authored-By` trailer.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
