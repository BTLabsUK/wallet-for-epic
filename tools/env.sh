# SPDX-License-Identifier: Apache-2.0
# Toolchain environment for wallet-for-epic. Source it, do not execute it:
#   . tools/env.sh
# This file is the single place that names toolchain paths. The values are defaults; set the
# variable before sourcing to override it.
# Everything here is user-space; nothing needs sudo.

export JAVA_HOME="${JAVA_HOME:-$HOME/.local/opt/jdk-21.0.12.1+1}"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"
export ANDROID_NDK_VERSION="${ANDROID_NDK_VERSION:-28.2.13676358}"   # Flutter 3.50 default ndkVersion (unchanged since 3.47)
export ANDROID_NDK_HOME="${ANDROID_NDK_HOME:-$ANDROID_HOME/ndk/$ANDROID_NDK_VERSION}"
export ANDROID_NDK_ROOT="${ANDROID_NDK_ROOT:-$ANDROID_NDK_HOME}"   # read by CMake-based -sys crates (randomx)
# Flutter: the SDK in ~/flutter-<version> for the version in scripts/linux/flutter.version, so
# several SDKs sit side by side and each commit builds with its own; ~/flutter when that directory
# is missing. WFE_FLUTTER_ROOT picks another SDK. A FLUTTER_ROOT already set to ~/flutter or
# ~/flutter-<version> (by ~/.bashrc sourcing another checkout's env.sh) is chosen again from this
# checkout's pin; any other FLUTTER_ROOT is kept.
if [ -n "${BASH_VERSION:-}" ]; then eval '_wfe_env=${BASH_SOURCE[0]}'
elif [ -n "${ZSH_VERSION:-}" ]; then eval '_wfe_env=${(%):-%x}'
else _wfe_env=tools/env.sh; fi
_wfe_pin="$(cat "$(dirname "$_wfe_env")/../scripts/linux/flutter.version" 2>/dev/null)"
if [ -n "${WFE_FLUTTER_ROOT:-}" ]; then
  FLUTTER_ROOT="$WFE_FLUTTER_ROOT"
else
  case "${FLUTTER_ROOT:-}" in
    "" | "$HOME/flutter" | "$HOME"/flutter-[0-9]*)
      if [ -n "$_wfe_pin" ] && [ -x "$HOME/flutter-$_wfe_pin/bin/flutter" ]; then
        FLUTTER_ROOT="$HOME/flutter-$_wfe_pin"
      else
        FLUTTER_ROOT="$HOME/flutter"
      fi ;;
  esac
fi
export FLUTTER_ROOT
unset _wfe_env _wfe_pin

_wfe_path_prepend() {
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="$1:$PATH" ;;
  esac
}
_wfe_path_prepend "$HOME/.cargo/bin"
_wfe_path_prepend "$HOME/.pub-cache/bin"
_wfe_path_prepend "$ANDROID_HOME/emulator"
_wfe_path_prepend "$ANDROID_HOME/platform-tools"
_wfe_path_prepend "$ANDROID_HOME/cmdline-tools/latest/bin"
# Drop the other SDKs' bin directories first, so the chosen Flutter is the one on PATH.
_wfe_path=""
_wfe_rest="$PATH:"
while [ -n "$_wfe_rest" ]; do
  _wfe_dir="${_wfe_rest%%:*}"
  _wfe_rest="${_wfe_rest#*:}"
  case "$_wfe_dir" in
    "$FLUTTER_ROOT/bin") ;;
    "$HOME/flutter/bin" | "$HOME"/flutter-[0-9]*/bin) continue ;;
  esac
  _wfe_path="${_wfe_path:+$_wfe_path:}$_wfe_dir"
done
PATH="$_wfe_path"
unset _wfe_path _wfe_rest _wfe_dir
_wfe_path_prepend "$FLUTTER_ROOT/bin"
_wfe_path_prepend "$JAVA_HOME/bin"
unset -f _wfe_path_prepend
export PATH

# The repository to take a pinned commit from: $1 when it is set (a URL or a path), else the
# checkout $2 when it has the commit $4, else the GitHub repository $3. Checkouts of LEPIC and
# lepic-flutter next to this one are used as they are; a fresh clone takes the GitHub ones.
wfe_repo() {
  if [ -n "$1" ]; then echo "$1"
  elif git -C "$2" cat-file -e "$4^{commit}" 2>/dev/null; then echo "$2"
  else echo "$3"; fi
}
