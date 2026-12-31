# feat(ios): treat Low Power Mode as reduced motion

Branch: `pr/low-power-motion`

## Why

In Low Power Mode iOS cuts its own animations and lowers the display rate, but the page kept
running every transition at full cost.

## What changes

- `ZamViewController.swift`: a small `LowPowerMode` observer sets `data-low-power` on `<html>` on
  each page load and whenever the mode changes (`NSProcessInfoPowerStateDidChange`).
- `motionPreference.ts`: `reducedMotionActive()` also reports Low Power Mode, so everything that
  already respects Reduce Motion does.
- `app.css`: the Reduce Motion rule also matches `:root[data-low-power]`; spinners keep turning.
- Test in `motionPreference.test.ts`; `docs/architecture/platforms.md`.

## Testing

- `npm run check`, `npm run lint` and `npx vitest run` pass (Node 26 with
  `NODE_OPTIONS=--no-experimental-webstorage`).
- The iOS app compiles unsigned (`xcodebuild ... CODE_SIGNING_ALLOWED=NO build`), as `ios.yml`
  builds it.
- [ ] On an iPhone: turn Low Power Mode on and off from Control Center with Zam open; page
      transitions and toggles stop and start animating without a reload.

## About this pull request

Written with Claude Code (Claude Opus 5.5) and reviewed by me; the commit carries a
`Co-Authored-By` trailer.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
