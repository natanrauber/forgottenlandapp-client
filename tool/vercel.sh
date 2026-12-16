#!/usr/bin/env bash
set -euo pipefail

# Vercel restores node_modules between builds of a branch, so the Flutter SDK
# and pub cache live there instead of being downloaded on every build.
# Cache is per branch: each branch warms on its first build with this script.
version=3.27.0
cache="$PWD/node_modules/.cache"
flutter="$cache/flutter-$version"
export PUB_CACHE="$cache/pub-cache" BOT=true
mkdir -p "$cache" "$PUB_CACHE"

for old in "$cache"/flutter-*; do
  [ "$old" = "$flutter" ] || rm -rf "$old"
done

if [ "$(cat "$flutter/.vercel-flutter-version" 2>/dev/null)" != "$version" ]; then
  echo "Flutter $version cache miss, cloning SDK"
  rm -rf "$flutter"
  git clone --depth 1 --branch "$version" https://github.com/flutter/flutter.git "$flutter"
  printf '%s' "$version" > "$flutter/.vercel-flutter-version"
else
  echo "Flutter $version cache hit"
fi
git config --global --add safe.directory "$flutter" || true
# Vercel cache restore drops the SDK .git, so pin the version file Flutter reads instead.
printf '%s' "$version" > "$flutter/version"

case "${1:-}" in
  install) "$flutter/bin/flutter" pub get ;;
  build) "$flutter/bin/flutter" build web --release ;;
  *) echo "usage: $0 install|build" >&2; exit 2 ;;
esac
