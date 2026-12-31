#!/bin/sh
# Fork only (FORK.md). Runs as the App target's first build phase, so
# Product > Run in Xcode always installs the current web app: it builds it
# (npm run build, which reads .env.local) and copies it into ios/App/App/public.
# When nothing it reads has changed since last time, it does nothing.
set -eu

cd "${SRCROOT:?}/../.."
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
export NODE_OPTIONS="--max-old-space-size=4096 --no-experimental-webstorage"

if ! command -v npm >/dev/null 2>&1; then
    echo "error: Node.js isn't installed. See fork/GUIDE.md, \"One-time setup\"."
    exit 1
fi

STAMP=build/.xcode-web-stamp
INPUTS="src static scripts package.json package-lock.json vite.config.ts svelte.config.js tailwind.config.js capacitor.config.ts .env .env.local"
if [ -f "$STAMP" ] && [ -d ios/App/App/public ] &&
    [ -z "$(find $INPUTS -newer "$STAMP" 2>/dev/null | head -n 1)" ]; then
    echo "Web app is up to date."
    exit 0
fi

# Dependencies changed (a pull from upstream): install them, and let
# Capacitor update the native plugin list too.
SYNC=copy
if [ ! -d node_modules ] || [ package-lock.json -nt node_modules/.package-lock.json ]; then
    npm ci
    SYNC=sync
fi

npm run build
npx cap "$SYNC" ios
# Never ship this file: it turns on web updates, which would replace this
# build's web app with the official one.
rm -f ios/App/App/public/shell-hash.json
touch "$STAMP"
if [ "$SYNC" = sync ]; then
    echo "warning: Capacitor plugins were updated. If the build fails, build again."
fi
