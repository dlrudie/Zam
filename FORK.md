# This fork

A personal fork of Zam (`az4521/Zam`) that sends its changes back as pull requests. Read this
before changing anything here. The owner works in Xcode, not the command line: their guide is
`fork/GUIDE.md`, so keep it in step with anything you change about the workflow. The guide is
private: it exists only on the owner's Mac, listed in `.git/info/exclude`, and is never committed or
pushed.

## Remotes and branches

- `origin` is the fork on GitHub, `upstream` is `az4521/Zam` (its push URL is disabled on purpose).
- `pr/*`: one branch per pull request, each **branched from `upstream/master`**, one commit each
  (or a short chain, see below). These are what get proposed upstream, so they hold nothing
  fork-only.
- `master`: `upstream/master` with every `pr/*` branch merged in (`--no-ff`), plus the fork-only
  commits listed below. The owner builds from this.
- `branding`: `master` plus the owner's own app icon, favicons and home logo. Never proposed
  upstream. Update it by merging `master` into it.

Never push, open a pull request, or change anything on GitHub unless the owner asks in this
conversation. GitHub Actions stay **disabled** on the fork: upstream's workflows publish a release
when `master` is pushed.

## Fork-only files (on `master` and `branding`, never in a `pr/*` branch)

- `FORK.md` (this file), the `@FORK.md` line in `CLAUDE.md`.
- `fork/`: `build-web.sh`, `prs/` (pull request descriptions).
- The "Build web app" Run Script phase in the App target (`project.pbxproj`), which runs
  `fork/build-web.sh` before every build: `npm run build` (Vite reads `.env.local`), then
  `npx cap copy ios` (`cap sync` after dependency changes). It skips the work when nothing it reads
  is newer than `build/.xcode-web-stamp`.

## Never commit

- `ios/Local.xcconfig` (bundle id, App Group, team, entitlements) and `.env.local` (build-time
  `VITE_*` values). Both are git-ignored; the owner keeps backups.
- `fork/GUIDE.md`, the owner's personal guide (see the top of this file).
- Personal names, emails, home-directory paths, team ids, server names (Zam's AGENTS.md rule).
- `ios/App/App/public/shell-hash.json`: it turns on web updates, which would replace this build's
  web app with the official one. Only `scripts/gen-ios-shell-hash.mjs` creates it; never run that.
  `fork/build-web.sh` deletes it if it ever appears.

## Pull requests

| Branch                      | Subject                                                                | Depends on    | PR   |
| --------------------------- | ---------------------------------------------------------------------- | ------------- | ---- |
| `pr/ios-scene-lifecycle`    | fix(ios): adopt the UIScene life cycle                                 |               | #103 |
| `pr/transform-slides`       | perf(ui): slide toggle knobs and the call window with transforms       |               | #104 |
| `pr/default-homeserver-env` | feat(config): build-time default homeserver for the apps               |               | #105 |
| `pr/low-power-motion`       | feat(ios): treat Low Power Mode as reduced motion                      |               | #106 |
| `pr/full-frame-rate`        | feat(ios): allow frame rates above 60 Hz on ProMotion iPhones          |               | #107 |
| `pr/ios-local-signing`      | build(ios): sign with your own team from an uncommitted Local.xcconfig |               | #108 |
| `pr/ios-edge-to-edge`       | feat(ios): lay out around the clock and camera on iOS 27.1             |               | #109 |
| `pr/ios-edge-settings`      | feat(ios): keep settings pages clear of the clock and camera           | edge-to-edge  | #110 |
| `pr/ios-apns`               | feat(ios): Apple push for builds signed with your own team             | local-signing | #111 |
| `pr/ios-push-decrypt`       | feat(ios): decrypt encrypted messages for Apple push notifications     | apns          | #112 |

Each one's description (what, why, how it was tested) is in `fork/prs/<branch name without pr/>.md`,
and the PR column is its number on `az4521/Zam`. A dependent branch is based on the branch it
depends on, so its pull request shows both commits until the first is merged; say so in the
description. Every pair of `pr/*` branches merges without
conflicts (`git merge-tree --write-tree` on each pair): keep it that way, so upstream can take them in
any order. In shared files, add new text at a different place from the other branches rather than
editing the same line.

Why each change exists, in short:

- **Scene life cycle**: apps built with the iOS 27 SDK must use scenes or they fail to launch.
- **Transforms**: inset and left/top animations lay the page out every frame; transforms run on the
  compositor at the display's full rate.
- **Default homeserver**: the apps never read `config.json`, so a build for your own server had no
  way to pre-fill sign-in.
- **Low Power Mode**: iOS cuts its own animations then; the page now does too.
- **Frame rate**: without `CADisableMinimumFrameDurationOnPhone` iPhone apps are held to 60 Hz. Only
  Apple's public key is used: no private WebKit switches, so nothing an App Store review would reject.
- **Local signing**: bundle ids, App Group and entitlements come from `ios/Zam.xcconfig`, overridden
  by a git-ignored `ios/Local.xcconfig`. The per-target entitlements keep the literal group because
  upstream's `ios.yml` signs the sideloaded IPA with them as they are; `ios/App/Signed/` holds the
  `$(ZAM_APP_GROUP)` versions for signed builds.
- **Edge to edge**: iOS 27.1's `reservedRegions(kind: .occlusion)` gives the exact areas under the
  clock and camera, so only what would be covered moves. Switched on at runtime by the native side
  (`window.__zamEdge`), so older iOS and every other platform are untouched.
- **Settings clearance**: settings pages hold every kind of content, so their full-width lines move
  aside individually, without changing the page height while it scrolls.
- **Apple push**: unsigned (sideloaded) builds cannot get APNs, so the app registers first and only
  uses APNs when iOS gives out a token; otherwise Bark/ntfy/PWA as before. Nothing to switch on or off.
- **Push decryption**: the notification extension cannot open the page's crypto store, so the page
  hands it the message keys (read only, kept encrypted in the App Group).

## Making a change

1. Decide whether it is for upstream (a `pr/*` branch) or fork-only (a commit on `master`).
2. For upstream: `git switch -c pr/<name> upstream/master` (after `git fetch upstream`), make the
   change, follow `AGENTS.md` and `docs/architecture/development.md` (conventional subject, prose body
   saying why, no version bump or CHANGELOG, docs in `docs/architecture/` in the same commit, every
   locale for new strings, no em dash in user-facing text), then add `fork/prs/<name>.md` on `master`.
3. Commit as the owner (their git settings) with this trailer when Claude wrote or changed it:
   `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Commits are not signed.
4. Check, from the repository root:
    - `npm run check`
    - `npx vitest run` (Node 26 needs `NODE_OPTIONS=--no-experimental-webstorage`; upstream CI uses Node 22)
    - `npm run lint` (Prettier; warnings under `.build-dd/` are the local Xcode cache, not code)
    - for native changes: `npm run build && npx cap sync ios`, then
      `xcodebuild -project ios/App/App.xcodeproj -scheme App -destination 'generic/platform=iOS' -derivedDataPath .build-dd CODE_SIGNING_ALLOWED=NO build`
5. Merge the branch into `master` with `--no-ff`, run the checks there, then merge `master` into
   `branding`.

## Following upstream

`git fetch upstream`, merge `upstream/master` into `master`, then `master` into `branding`. When a
`pr/*` branch has been merged upstream, delete it (locally and on `origin`) and its
`fork/prs/` file. When upstream has changed under an open `pr/*` branch and it no longer merges
cleanly, rebase it onto `upstream/master`; that needs a force push, so ask first.

## Working here

- Write only inside this folder. Anything that must be installed or changed elsewhere on this Mac
  (Homebrew, Xcode settings, the keychain): give the owner the steps instead.
- The npm cache is `.npm-cache/` here; `.build-dd/` is the command-line Xcode cache. Both are listed
  in `.git/info/exclude`, as is `Package.resolved`.
- To put a build on the owner's iPhone, they press Run in Xcode; the "Build web app" phase does the
  web part.
