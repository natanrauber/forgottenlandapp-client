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

if [ "$(cat "$flutter/.vercel-flutter-version" 2>/dev/null)" != "$version" ]; then
  echo "Flutter $version cache miss, cloning SDK"
  rm -rf "$flutter"
  git clone --depth 1 --branch "$version" https://github.com/flutter/flutter.git "$flutter"
  printf '%s' "$version" > "$flutter/.vercel-flutter-version"
else
  echo "Flutter $version cache hit"
fi
git config --global --add safe.directory "$flutter" || true

# Cache restore drops the SDK .git, so git calls inside the SDK would find the
# app repo instead and Flutter would report 0.0.0-unknown. Recreate a minimal
# deterministic repo tagged with the pinned version.
if [ "$(git -C "$flutter" rev-parse --show-toplevel 2>/dev/null)" != "$(cd "$flutter" && pwd -P)" ]; then
  rm -rf "$flutter/.git"
  git -C "$flutter" init -q -b stable
  git -C "$flutter" config user.email vercel@localhost
  git -C "$flutter" config user.name Vercel
  GIT_AUTHOR_DATE=2024-12-10T00:00:00Z GIT_COMMITTER_DATE=2024-12-10T00:00:00Z \
    git -C "$flutter" commit -q --allow-empty -m "Flutter $version"
  git -C "$flutter" tag "$version"
fi
if [ -f "$flutter/bin/cache/flutter_tools.snapshot" ]; then
  printf '%s:' "$(git -C "$flutter" rev-parse HEAD)" > "$flutter/bin/cache/flutter_tools.stamp"
fi
echo "Flutter SDK HEAD $(git -C "$flutter" rev-parse --short HEAD) tags: $(git -C "$flutter" tag --points-at HEAD | tr '\n' ' ')"

# Prune SDK parts a release web build never invokes (analyze/debug/wasm
# snapshots, examples/dev/docs) so the cached node_modules is smaller to
# create, upload and restore. Runs before flutter, so a wrong prune fails
# this build without uploading cache; reverting this script recovers.
snapshots="$flutter/bin/cache/dart-sdk/bin/snapshots"
rm -rf "$flutter/examples" "$flutter/dev" "$flutter/docs" \
  "$snapshots/analysis_server.dart.snapshot" \
  "$snapshots/dartdevc.dart.snapshot" \
  "$snapshots/dart2wasm_product.snapshot" \
  "$snapshots/dds.dart.snapshot" \
  "$snapshots/dart_tooling_daemon.dart.snapshot"
echo "Cache size after prune: $(du -sh "$cache" | cut -f1)"

case "${1:-}" in
  install) "$flutter/bin/flutter" pub get ;;
  build) "$flutter/bin/flutter" build web --release ;;
  *) echo "usage: $0 install|build" >&2; exit 2 ;;
esac
