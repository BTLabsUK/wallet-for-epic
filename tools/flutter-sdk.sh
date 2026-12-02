#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Installs a Flutter SDK beside the others (~/flutter-<version>, as tools/env.sh, tools/build-apple.sh
# and app/tool/build_windows*.ps1 expect it) without cloning the framework from GitHub again. A full
# clone of github.com/flutter/flutter is about 300 MB of git; the step from one release to the next
# is a few MB (3.47.5 to 3.50.1: 12 MB). So the new SDK starts as a local clone of the newest SDK
# already on the machine and fetches only the new release's objects.
#
# Usage:
#   tools/flutter-sdk.sh install [<version>] [--precache]
#       this machine: the objects the SDKs here lack come from GitHub (the delta only).
#   tools/flutter-sdk.sh push <ssh-host> [<version>] [--precache]
#       a Mac or the Windows machine: this machine's ~/flutter-<version> (install it here first)
#       sends the missing objects as a git bundle over ssh, so GitHub is not asked at all.
# <version> defaults to scripts/linux/flutter.version. The new SDK is on branch stable at the tag
# <version>, origin https://github.com/flutter/flutter.git, like a clone with `-b stable`.
# --precache then runs `flutter precache` for that host's platforms (linux+android, macos+ios,
# windows). Those engine artifacts are built per host OS and come from Google's storage: they
# cannot be shared between machines. Without --precache the first flutter command fetches the
# Dart SDK and builds the flutter tool (pub, from ~/.pub-cache when it has the packages), and the
# first build fetches the rest.
# An SDK that is already there is left as it is. FLUTTER_SDK_SOURCE: where `install` fetches the
# tag from instead of GitHub (a path, a URL or a bundle, such as the one `push` makes).
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
upstream=https://github.com/flutter/flutter.git
usage="usage: $0 install [<version>] [--precache] | push <ssh-host> [<version>] [--precache]"
die() { echo "flutter-sdk: $*" >&2; exit 1; }

cmd="${1:-}"; shift || true
host=""
if [[ "$cmd" == push ]]; then host="${1:-}"; shift || true; [[ -n "$host" ]] || die "$usage"; fi
[[ "$cmd" == install || "$cmd" == push ]] || die "$usage"
version="" precache=0
for a in "$@"; do
  case "$a" in
    --precache) precache=1 ;;
    -*) die "$usage" ;;
    *) version="$a" ;;
  esac
done
[[ -n "$version" ]] || version="$(tr -d '[:space:]' < "$root/scripts/linux/flutter.version")"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "not a Flutter release version: $version"

# The SDKs beside the new one, newest first, that are git checkouts.
local_bases() {
  local d
  for d in "$HOME"/flutter-* "$HOME"/flutter; do
    [[ -d "$d/.git" && "$d" != "$HOME/flutter-$version" ]] && echo "$d"
  done | sort -rV
  return 0
}

install_local() {
  local dest="$HOME/flutter-$version" base tmp
  if [[ -x "$dest/bin/flutter" ]]; then
    echo "$dest is there ($(git -C "$dest" describe --tags 2>/dev/null || echo '?'))"
  else
    base="$(local_bases | head -1)"
    tmp="$dest.tmp.$$"
    trap 'rm -rf -- "$tmp"' EXIT
    if [[ -n "$base" ]]; then
      echo "flutter-sdk: $dest from $base, then the delta from $upstream"
      git clone --quiet --no-checkout --local "$base" "$tmp"
      git -C "$tmp" remote set-url origin "$upstream"
    else
      echo "flutter-sdk: no SDK here to start from: a full clone from $upstream"
      git clone --quiet --no-checkout "$upstream" "$tmp"
    fi
    git -C "$tmp" fetch --quiet --no-tags "${FLUTTER_SDK_SOURCE:-origin}" "+refs/tags/$version:refs/tags/$version"
    git -C "$tmp" update-ref refs/remotes/origin/stable "refs/tags/$version^{commit}"
    git -C "$tmp" checkout --quiet -B stable "refs/tags/$version"
    git -C "$tmp" branch --quiet --set-upstream-to=origin/stable stable
    mv -T "$tmp" "$dest"
    trap - EXIT
    echo "flutter-sdk: $dest at $(git -C "$dest" describe --tags)"
  fi
  if [[ $precache = 1 ]]; then
    local plats=(--android)
    case "$(uname -s)" in
      Linux) plats=(--linux --android) ;;
      Darwin) plats=(--macos --ios) ;;
    esac
    "$dest/bin/flutter" config --no-analytics >/dev/null
    "$dest/bin/flutter" precache "${plats[@]}"
  fi
}

push_remote() {
  local src="$HOME/flutter-$version" os bases b have="" prereq=() bundle tmp
  [[ -d "$src/.git" ]] || die "$src is missing: run '$0 install $version' here first"
  git -C "$src" rev-parse -q --verify "refs/tags/$version^{commit}" >/dev/null || die "$src has no tag $version"
  os="$(ssh -o BatchMode=yes -o ConnectTimeout=15 "$host" uname -s 2>/dev/null | tr -d '\r' || true)"
  case "$os" in
    Darwin|Linux) ;;
    *) ssh -o BatchMode=yes -o ConnectTimeout=15 "$host" 'cmd /c ver' >/dev/null 2>&1 || die "cannot reach $host over ssh"
       os=Windows ;;
  esac
  # The remote's SDKs as "<dir> <HEAD commit>": the commits this side knows are the bundle's base.
  if [[ $os == Windows ]]; then
    bases="$(ssh -o BatchMode=yes -o ConnectTimeout=15 "$host" "pwsh -NoProfile -Command \"Get-ChildItem \$env:USERPROFILE -Directory -Filter 'flutter*' | Where-Object { Test-Path (Join-Path \$_.FullName '.git') } | ForEach-Object { \$_.FullName + ' ' + (git -C \$_.FullName rev-parse HEAD) }\"" | tr -d '\r')"
  else
    bases="$(ssh -o BatchMode=yes -o ConnectTimeout=15 "$host" 'for d in "$HOME"/flutter "$HOME"/flutter-*; do [ -d "$d/.git" ] && echo "$d $(git -C "$d" rev-parse HEAD)"; done; true')"
  fi
  while read -r b c; do
    [[ -n "${c:-}" ]] || continue
    if [[ "$b" == */flutter-$version || "$b" == *\\flutter-$version ]]; then
      echo "$host already has $b"; [[ $precache = 1 ]] && remote_precache "$os"; return 0
    fi
    if git -C "$src" cat-file -e "$c^{commit}" 2>/dev/null; then
      prereq+=("^$c"); [[ -n "$have" ]] || have="$b"
    fi
  done <<<"$bases"
  tmp="$(mktemp -d "${TMPDIR:-${TMPDIR:-/tmp}}/flutter-sdk.XXXXXX")"
  trap 'rm -rf -- "$tmp"' EXIT
  bundle="$tmp/flutter-$version.bundle"
  git -C "$src" bundle create "$bundle" "refs/tags/$version" "${prereq[@]}" 2>/dev/null
  echo "flutter-sdk: $host gets $(du -h "$bundle" | cut -f1) of git${have:+ on top of $have}"
  if [[ $os == Windows ]]; then
    ssh -o BatchMode=yes -o ConnectTimeout=15 "$host" "pwsh -NoProfile -Command \"New-Item -ItemType Directory -Force \$env:TEMP\\flutter-sdk | Out-Null\""
    scp -q "$bundle" "$host:AppData/Local/Temp/flutter-sdk/"
    cat > "$tmp/install.ps1" <<PS
\$ErrorActionPreference = 'Stop'
\$dest = Join-Path \$env:USERPROFILE 'flutter-$version'
\$tmp = "\$dest.tmp"
\$bundle = Join-Path \$env:TEMP 'flutter-sdk\\flutter-$version.bundle'
if (Test-Path \$tmp) { Remove-Item -Recurse -Force \$tmp }
\$base = '$have'
if (\$base) { git clone --quiet --no-checkout --local \$base \$tmp } else { git init --quiet \$tmp; git -C \$tmp remote add origin '$upstream' }
if (\$LASTEXITCODE) { throw 'git clone failed' }
git -C \$tmp remote set-url origin '$upstream'
git -C \$tmp fetch --quiet --no-tags \$bundle '+refs/tags/${version}:refs/tags/${version}'
if (\$LASTEXITCODE) { throw 'git fetch from the bundle failed' }
git -C \$tmp update-ref refs/remotes/origin/stable 'refs/tags/${version}^{commit}'
git -C \$tmp checkout --quiet -B stable 'refs/tags/${version}'
git -C \$tmp branch --quiet --set-upstream-to=origin/stable stable
if (\$LASTEXITCODE) { throw 'git checkout failed' }
Move-Item \$tmp \$dest
Remove-Item -Force \$bundle
Write-Output ("flutter-sdk: " + \$dest + " at " + (git -C \$dest describe --tags))
PS
    scp -q "$tmp/install.ps1" "$host:AppData/Local/Temp/flutter-sdk/"
    ssh -o BatchMode=yes -o ConnectTimeout=15 "$host" "pwsh -NoProfile -File AppData/Local/Temp/flutter-sdk/install.ps1" | tr -d '\r'
    [[ $precache = 1 ]] && remote_precache Windows
  else
    scp -q "$bundle" "$host:/tmp/flutter-$version.bundle"
    ssh -o BatchMode=yes -o ConnectTimeout=15 "$host" bash -s -- "$version" "$have" "$upstream" <<'SH'
set -euo pipefail
version=$1 base=$2 upstream=$3
dest="$HOME/flutter-$version" tmp="$HOME/flutter-$version.tmp" bundle="/tmp/flutter-$version.bundle"
rm -rf -- "$tmp"
if [ -n "$base" ]; then git clone --quiet --no-checkout --local "$base" "$tmp"; else git init --quiet "$tmp"; git -C "$tmp" remote add origin "$upstream"; fi
git -C "$tmp" remote set-url origin "$upstream"
git -C "$tmp" fetch --quiet --no-tags "$bundle" "+refs/tags/$version:refs/tags/$version"
git -C "$tmp" update-ref refs/remotes/origin/stable "refs/tags/$version^{commit}"
git -C "$tmp" checkout --quiet -B stable "refs/tags/$version"
git -C "$tmp" branch --quiet --set-upstream-to=origin/stable stable
mv "$tmp" "$dest"
rm -f -- "$bundle"
echo "flutter-sdk: $dest at $(git -C "$dest" describe --tags)"
SH
    [[ $precache = 1 ]] && remote_precache "$os"
  fi
  return 0
}

# flutter precache for the remote host's platforms, in a login shell (the Mac) or pwsh (Windows).
remote_precache() {
  if [[ $1 == Windows ]]; then
    ssh -o BatchMode=yes -o ConnectTimeout=15 "$host" "pwsh -NoProfile -Command \"& (Join-Path \$env:USERPROFILE 'flutter-$version\\bin\\flutter.bat') config --no-analytics; & (Join-Path \$env:USERPROFILE 'flutter-$version\\bin\\flutter.bat') precache --windows\"" | tr -d '\r'
  else
    ssh -o BatchMode=yes -o ConnectTimeout=15 "$host" "zsh -l -c '~/flutter-$version/bin/flutter config --no-analytics >/dev/null && ~/flutter-$version/bin/flutter precache --macos --ios'"
  fi
}

case "$cmd" in
  install) install_local ;;
  push) push_remote ;;
esac
