# feat(config): build-time default homeserver for the apps

Branch: `pr/default-homeserver-env`

## Why

The apps (Android, iOS, desktop, installed PWA) never read `config.json`, so someone building them
for their own server had no way to pre-fill sign-in with it short of editing `config.ts`.

## What changes

- `INSTALLED_APP_DEFAULT_HOMESERVER` reads `VITE_DEFAULT_HOMESERVER`; unset, it is still
  `https://matrix.org`. The web build keeps using `config.json`'s `default_homeserver`, which still
  wins when present.
- Documented in `.env.example` and `SELF_HOSTING.md`; tests for both cases in `config.test.ts`.

## Testing

- `npm run check`, `npm run lint` and `npx vitest run` pass (Node 26 with
  `NODE_OPTIONS=--no-experimental-webstorage`).

## About this pull request

Written with Claude Code (Claude Opus 5.5) and reviewed by me; the commit carries a
`Co-Authored-By` trailer.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
