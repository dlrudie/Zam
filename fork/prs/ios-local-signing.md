# build(ios): sign with your own team from an uncommitted Local.xcconfig

Branch: `pr/ios-local-signing`

## Why

Building the iOS app with your own Apple developer team meant editing the bundle ids in the
project and the App Group in four entitlements files, then keeping those edits out of every commit.

## What changes

- New `ios/Zam.xcconfig` (included by `debug.xcconfig`, and the base of the Release configuration)
  sets `ZAM_BUNDLE_ID`, `ZAM_APP_GROUP` and `CODE_SIGN_ENTITLEMENTS`, then includes
  `ios/Local.xcconfig` if it exists. `Local.xcconfig` is git-ignored.
- The targets' bundle ids are `$(ZAM_BUNDLE_ID)` plus their suffix.
- `ios/App/Signed/*.entitlements` name the group as `$(ZAM_APP_GROUP)`, which Xcode fills in when
  it signs. The per-target entitlements keep the literal `group.moe.crafty.matrix`, because
  `ios.yml` and `scripts/repack-ios-ipa.py` sign the sideloaded IPA with them as they are.
- `AppGroup.id` reads a `ZamAppGroup` Info.plist key (from `$(ZAM_APP_GROUP)`) when AltStore has
  not published `ALTAppGroups`, which still wins.
- `ios/Zam.xcconfig` is part of the iOS shell fingerprint (`shell-hash-lib.mjs`).
- `ios/README.md` ("Signing with your own team") and `docs/architecture/platforms.md`.

## Testing

- The iOS app compiles unsigned (`xcodebuild ... CODE_SIGNING_ALLOWED=NO build`), as `ios.yml`
  builds it.
- `xcodebuild -showBuildSettings` for all four targets, Debug and Release: without
  `Local.xcconfig` every bundle id, entitlements path and group is exactly what it was before; with
  one, all of them follow it.
- The unsigned build's Info.plist and the extensions' bundle ids are unchanged.
- [ ] A build signed with a paid team on an iPhone: the share extension and the notification
      extension read the session through the App Group.

## About this pull request

Written with Claude Code (Claude Opus 5.5) and reviewed by me; the commit carries a
`Co-Authored-By` trailer.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
