# feat(plugins): repos on a Forgejo or Gitea server

Branch: `pr/custom-repo-host`

## Why

Plugin, widget and theme repos can only be on GitHub. Someone who keeps their work on their own
Forgejo or Gitea server (themes, in my case) has no way to share it with other Zam users.

## What changes

- Settings > Plugins > Repos: adding a repo now asks where it is. **GitHub** (the default) takes
  `owner/repo` or a GitHub URL, as before. **Custom** takes the https URL of a repo on a Forgejo or
  Gitea server (`https://host/owner/repo`, `@branch` or `/src/branch/<branch>` for another branch;
  `https://` can be left out). Each choice refuses the other kind of address with a message saying
  which to pick.
- `repo.ts`: a ref on another server carries its `host`. Files come from the server's API,
  `/api/v1/repos/<owner>/<repo>/raw/<path>?ref=<branch or sha>`, and `commitShaApiUrl` points at
  `/api/v1/repos/<owner>/<repo>/branches/<branch>`, whose `commit.id` `commitSha.ts` reads. Pinning,
  the index format and the SHA-256 checks are unchanged.
- Keys (`repoKey`) and saved refs (new `formatRepoRef`) start with `https://<host>/`, so the same
  owner/repo on two servers stays apart. GitHub keys and refs are exactly as before, so nothing
  saved needs migrating.
- Theme presets installed from these repos keep their source: `sanitizeThemePresetSource` accepts
  the `https://<host>/` keys, with the same host rule as adding a repo (`HOST_SOURCE`, shared from
  `repo.ts`) and a length cap of its own for the host, so `owner/repo@branch` keeps its 200
  characters.
- The server must allow cross-origin requests (`[cors] ENABLED = true`), since the page fetches from
  it. When the index fetch fails without a status, the error names the server and CORS.
- Plugins with native code (`zam.native`) are not offered from these repos: the native side
  downloads from GitHub only. The native git ref fetchers are skipped for them too.
- Strings in every locale (the longer Assyrian sentences fall back to English);
  `docs/architecture/plugins.md`.

## Testing

- `npm run check`, `npm run lint` and `npx vitest run` pass (Node 26 with
  `NODE_OPTIONS=--no-experimental-webstorage`), with new tests for parsing, URLs, keys, add-repo
  validation and the branch lookup, and for Forgejo repo keys: they pass the preset source check
  and read back to themselves through `normalizeRepoRef()` and `repoKey()`, as stored keys are.
- Tested on a real iPhone against a Forgejo server: adding the repo, the error before CORS was
  enabled, then browsing and installing themes from it.
- On iPhones with edge-to-edge layout the repo field can sit under the keyboard; that is fixed
  separately in #114.

## About this pull request

Written with Claude Code (Claude Opus 5.5) and reviewed by me; the commits carry a
`Co-Authored-By` trailer.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
