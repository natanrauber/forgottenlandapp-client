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

for old in "$cache"/flutter-[0-9]*; do
  [ "$old" = "$flutter" ] || rm -rf "$old"
done

# Vercel cache restore drops .git, so it is stashed beside the SDK (see build).
if [ ! -f "$flutter/.git/HEAD" ] && [ -d "$cache/flutter-git" ]; then
  rm -rf "$flutter/.git"
  ln -s "$cache/flutter-git" "$flutter/.git"
fi

if [ "$(cat "$flutter/.vercel-flutter-version" 2>/dev/null)" != "$version" ] || [ ! -f "$flutter/.git/HEAD" ]; then
  echo "Flutter $version cache miss, cloning SDK"
  rm -rf "$flutter"
  git clone --depth 1 --branch "$version" https://github.com/flutter/flutter.git "$flutter"
  printf '%s' "$version" > "$flutter/.vercel-flutter-version"
else
  echo "Flutter $version cache hit"
fi
git config --global --add safe.directory "$flutter" || true
# Cache restore can lose the version tag / tool stamp, which makes Flutter
# report 0.0.0-unknown and rebuild the tool. Restore both from HEAD.
git -C "$flutter" tag -f "$version" HEAD 2>/dev/null || true
if [ -f "$flutter/bin/cache/flutter_tools.snapshot" ]; then
  printf '%s:' "$(git -C "$flutter" rev-parse HEAD)" > "$flutter/bin/cache/flutter_tools.stamp"
fi
echo "Flutter .git: $(ls -a "$flutter/.git" 2>/dev/null | tr '\n' ' ') HEAD file: $(cat "$flutter/.git/HEAD" 2>/dev/null) git-dir: $(git -C "$flutter" rev-parse --git-dir 2>/dev/null) toplevel: $(git -C "$flutter" rev-parse --show-toplevel 2>/dev/null)"
echo "Flutter SDK HEAD $(git -C "$flutter" rev-parse --short HEAD 2>/dev/null) tags: $(git -C "$flutter" tag --points-at HEAD 2>/dev/null | tr '\n' ' ')"

case "${1:-}" in
  install) "$flutter/bin/flutter" pub get ;;
  build)
    "$flutter/bin/flutter" build web --release
    rm -rf "$cache/flutter-git"
    mv "$flutter/.git" "$cache/flutter-git"
    ;;
  *) echo "usage: $0 install|build" >&2; exit 2 ;;
esac
