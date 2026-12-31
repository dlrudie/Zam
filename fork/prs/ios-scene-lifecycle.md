# fix(ios): adopt the UIScene life cycle

Branch: `pr/ios-scene-lifecycle`

## Why

Apps built with the iOS 27 SDK must use the UIScene life cycle, or they fail to launch. Zam still
used the app-delegate window.

## What changes

- `Info.plist` gets a scene manifest naming `SceneDelegate` (in `AppDelegate.swift`, storyboard
  `Main`). `SceneDelegate` hands opened links, sign-in's return to the app among them, and user
  activities to Capacitor's `SceneDelegateProxy`.
- The view controller now loads with the scene, which a background launch (for "Mark as read") may
  never connect, so `AppDelegate` installs `NotificationActions` at launch instead of
  `ZamViewController`.
- A notification tap that arrives before Capacitor's router exists (a cold start) is held and
  handed over once it does.
- `docs/architecture/platforms.md` and `ios/README.md` describe it.

## Testing

- `npm run check`, `npm run lint` and `npx vitest run` pass (Node 26 with
  `NODE_OPTIONS=--no-experimental-webstorage`).
- The iOS app compiles unsigned (`xcodebuild ... CODE_SIGNING_ALLOWED=NO build`), as `ios.yml`
  builds it.
- [ ] On an iPhone: cold start, sign-in round trip through the browser, opening a `matrix.to` link,
      tapping a notification while the app is closed, and "Mark as read" from a notification.

## About this pull request

Written with Claude Code (Claude Opus 5.5) and reviewed by me; the commit carries a
`Co-Authored-By` trailer.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
