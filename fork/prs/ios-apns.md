# feat(ios): Apple push for builds signed with your own team

Branch: `pr/ios-apns`

**Depends on #<local signing PR>** ("sign with your own team from an uncommitted Local.xcconfig");
until that is merged this pull request also shows its commit.

## Why

The sideloaded app cannot get APNs pushes, so iOS always went through the Bark, ntfy or push PWA
relays, even in a build signed with a paid team that could. The APNs path in `push.ts`
(`apnsPayload`, the `moe.crafty.matrix.ios` app) was there but never reached.

## What changes

- `src/lib/iosApns.ts`: registers for APNs and waits for the answer. A token means the build has
  `aps-environment`; an error (iOS refuses at once without it) or no answer in 15 s means it
  doesn't. A build that got a token once is remembered. Tested in `iosApns.test.ts`.
- `push.ts`: `initPush` asks that first. With APNs it takes `initFcm` (the plugin returns the APNs
  token there; it is lower-cased for Sygnal) with app id `VITE_IOS_APNS_APP_ID`, default
  `moe.crafty.matrix.ios`. Without it the sideloaded path runs exactly as before. A later
  registration error forgets it again.
- Settings > Notifications: with APNs, asks for the system permission instead of offering a relay.
- `ios/App/Signed/App.entitlements`: `aps-environment` and the communication and time-sensitive
  notification entitlements the extension already uses. The unsigned build's entitlements are
  unchanged, so the sideloaded IPA still has none of them.
- Docs: `ios/README.md` ("Apple push"), `docs/architecture/platforms.md`,
  `docs/architecture/notifications.md`, `.env.example`.

## Testing

- `npm run check`, `npm run lint` and `npx vitest run` pass (Node 26 with
  `NODE_OPTIONS=--no-experimental-webstorage`).
- [ ] Sideloaded (unsigned) build: Settings shows Bark / ntfy / PWA as before.
- [ ] Build signed with a paid team, against a Sygnal `apns` app: notifications arrive with the app
      closed; Settings asks for permission and shows no relay.

## About this pull request

Written with Claude Code (Claude Opus 5.5) and reviewed by me; the commit carries a
`Co-Authored-By` trailer.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
