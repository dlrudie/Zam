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

# Install dependencies only when they really changed. Every upstream release
# rewrites package-lock.json for its version number alone, so compare a
# fingerprint of the lock file without the app's own version.
# Xcode loads the Capacitor plugins straight from node_modules, so never
# delete that folder under it (npm ci would): npm install changes only the
# packages that differ, and leaves package.json and the lock file as they are.
# The fingerprint is kept inside node_modules (npm run build empties build/),
# so it goes away whenever node_modules does.
DEPS_STAMP=node_modules/.xcode-deps-stamp
DEPS=$(node -e '
    const lock = JSON.parse(require("fs").readFileSync("package-lock.json", "utf8"));
    delete lock.version;
    if (lock.packages && lock.packages[""]) delete lock.packages[""].version;
    process.stdout.write(require("crypto").createHash("sha256").update(JSON.stringify(lock)).digest("hex"));
')
SYNC=copy
if [ ! -d node_modules ]; then
    npm ci --no-audit --no-fund
    SYNC=sync
elif [ "$DEPS" != "$(cat "$DEPS_STAMP" 2>/dev/null)" ]; then
    npm install --no-save --no-audit --no-fund
    SYNC=sync
fi
printf '%s\n' "$DEPS" >"$DEPS_STAMP"

npm run build
npx cap "$SYNC" ios
# Never ship this file: it turns on web updates, which would replace this
# build's web app with the official one.
rm -f ios/App/App/public/shell-hash.json
touch "$STAMP"
if [ "$SYNC" = sync ]; then
    echo "warning: Dependencies were updated. If the build fails, use File > Packages > Reset Package Caches, then build again."
fi
