#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Makes the Flutter SDK build context for scripts/linux/Dockerfile (`--build-context flutter=<dir>`):
# the host's SDK for the pinned version, without what the Linux build never uses (Android/iOS engine
# artifacts, agent and editor folders). Files are hard-linked where the filesystem allows, so it costs
# no disk. No SDK on the host: a shallow clone of the tag plus `flutter precache --linux`, the one
# download, kept in the cache dir for the next build.
# Usage: scripts/linux/flutter-context.sh <version> <dest-dir>   (WFE_FLUTTER_SDK=<dir> overrides the SDK)
set -euo pipefail
version="$1"; dest="$2"
sdk="${WFE_FLUTTER_SDK:-$HOME/flutter-$version}"
if [[ ! -x "$sdk/bin/flutter" ]]; then
  sdk="${XDG_CACHE_HOME:-$HOME/.cache}/wfe-linux-build/flutter-sdk-$version"
  if [[ ! -x "$sdk/bin/flutter" ]]; then
    rm -rf "$sdk"
    git clone --quiet --depth 1 --branch "$version" https://github.com/flutter/flutter.git "$sdk"
    "$sdk/bin/flutter" config --no-analytics >/dev/null
    "$sdk/bin/flutter" precache --linux >/dev/null
  fi
fi
mkdir -p "$dest"
rsync -a --delete --link-dest="$sdk" \
  --exclude=/.agents --exclude=/.direnv --exclude=/.gemini --exclude=/.vscode \
  --exclude=/agent-artifacts --exclude='/bin/cache/artifacts/engine/android-*' \
  --exclude='/bin/cache/artifacts/engine/ios*' --exclude='/bin/cache/artifacts/engine/darwin*' \
  --exclude='/bin/cache/artifacts/engine/windows*' --exclude='/bin/cache/artifacts/engine/web*' \
  "$sdk/" "$dest/"
