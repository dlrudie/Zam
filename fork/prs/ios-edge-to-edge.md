# feat(ios): lay out around the clock and camera on iOS 27.1

Branch: `pr/ios-edge-to-edge`

## Why

The app gives the whole top safe area to every header bar, which leaves a wide strip of nothing next
to the clock and camera. iOS 27.1 reports the exact areas they cover
(`UIView.reservedRegions(kind: .occlusion)`), so the page can run edge to edge and move only what
would end up under one of them.

## What changes

- `ZamViewController.swift`, only on iOS 27.1 and later:
    - sets `window.__zamEdge` at document start (a `WKUserScript`), so the page lays itself out edge
      to edge from its first frame;
    - adds an invisible `OcclusionView` that reports the areas as `window.__zamOcclusions` (event
      `zam-occlusions`) and the keyboard's top edge from `keyboardLayoutGuide` as
      `window.__zamKeyboard` (event `zam-keyboard`), again after a rotation or reload;
    - stops WebKit from scrolling the page as a whole, since the page sizes itself above the keyboard.
- `src/lib/utils/edgeToEdge.ts`: sets `data-edge`; header bars, the space rail and the composer
  leave room on the side a block is on (or a bar moves down when too little would be left beside
  it); floating cards shift aside; the app is sized above the keyboard, so `fitAboveKeyboard`
  stands aside. Pure helpers are unit-tested (`edgeToEdge.test.ts`).
- `src/lib/utils/restingRect.ts`: measures a page that is still sliding in where it will rest, so
  its bars arrive already clear.
- `app.css` `:root[data-edge]` rules; `data-edge-footer` on `ProfileFooter`; `+layout.svelte`
  starts it.
- `docs/architecture/platforms.md`.

Older iOS, Android, desktop and the web never set `__zamEdge`, so nothing changes there.

## Screenshots

<!-- Before / after on an iPhone, portrait and landscape. -->

## Testing

- `npm run check`, `npm run lint` and `npx vitest run` pass (Node 26 with
  `NODE_OPTIONS=--no-experimental-webstorage`).
- The iOS app compiles unsigned (`xcodebuild ... CODE_SIGNING_ALLOWED=NO build`), as `ios.yml`
  builds it.
- [ ] On iOS 27.1: room list, a room with the keyboard open and closed, rotating, a dialog, the
      space rail, a page sliding in.
- [ ] On an older iOS: the layout is the same as before.

## About this pull request

Written with Claude Code (Claude Opus 5.5) and reviewed by me; the commit carries a
`Co-Authored-By` trailer.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
