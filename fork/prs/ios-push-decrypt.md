# feat(ios): decrypt encrypted messages for Apple push notifications

Branch: `pr/ios-push-decrypt`

**Depends on #<Apple push PR>**, which depends on #<local signing PR>; until those are merged this
pull request also shows their commits.

## Why

With Apple push, the notification service extension fetches each event, but it cannot open the
page's crypto store inside WKWebView, so every message in an encrypted room shows as "Encrypted
message".

## What changes

- `src/lib/pushKeys.ts` hands the extension the keys it needs through a new `PushKeysPlugin`
  (`ios/App/App/Plugins/`): the keys of conversations in the timelines, each new key as it arrives
  (wrapping the SDK's `onRoomKeysUpdated`), and the key to the account's server-side backup. Only
  while the app is on screen (WebKit ends IndexedDB transactions on suspend), retried on failure.
- `ios/App/Shared/PushDecrypt.swift` keeps them in the App Group, encrypted with a key in the
  keychain, and decrypts with them: Megolm, falling back to the
  `m.megolm_backup.v1.curve25519-aes-sha2` backup for messages whose key reached another device
  first. Read only: no key is created, sent or used up, so the page's encryption state cannot get
  out of step.
- `NotificationService.swift` decrypts before it builds the notification.
- Signing out clears the keys (`nativeSession.ts`). Only builds that registered for APNs hand keys
  over; the sideloaded app, which has no extension, hands over nothing.
- Tests in `pushKeys.test.ts`; `ios/README.md`, `docs/architecture/platforms.md`.

## Security notes for review

- The backup's private key leaves the web view. It is stored only in the App Group container,
  encrypted with a key held in the keychain shared by the app and its extension.
- The extension never writes to the crypto store and never sends anything but the requests the
  undecrypted path already makes.

## Testing

- `npm run check`, `npm run lint` and `npx vitest run` pass (Node 26 with
  `NODE_OPTIONS=--no-experimental-webstorage`).
- The iOS app compiles unsigned (`xcodebuild ... CODE_SIGNING_ALLOWED=NO build`), as `ios.yml`
  builds it.
- [ ] Signed build: a message in an encrypted room shows its text in the notification with the app
      closed, including one whose key arrived through key backup; after signing out, nothing decrypts.

## About this pull request

Written with Claude Code (Claude Opus 5.5) and reviewed by me; the commit carries a
`Co-Authored-By` trailer.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
