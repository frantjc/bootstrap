#!/usr/bin/env bash
set -euo pipefail

url="$1"
dir="$HOME/Documents/My Games/Pokemon/Rejuvenation"
app_image="$dir/Rejuvenation.AppImage"

if [ -e "$app_image" ]; then
  exit 0
fi

# shellcheck source=../../lib/build-deps.sh
. ../../lib/build-deps.sh
# megacmd comes from a .deb rather than a repo, so it's tracked separately.
had_megacmd=true
[ "$(dpkg-query -W -f '${Status}' megacmd 2>/dev/null)" = 'install ok installed' ] || had_megacmd=false
build_deps unzip

download="$(mktemp -d)"
cleanup() {
  rm -rf "$download"
  if ! $had_megacmd; then
    # mega-get leaves a MEGAcmd server running in the background.
    mega-quit >/dev/null 2>&1 || true
    sudo apt-get remove -y megacmd
  fi
  _remove_build_deps
}
trap cleanup EXIT

if ! $had_megacmd; then
  curl -fsSLo "$download/megacmd.deb" https://mega.nz/linux/repo/xUbuntu_24.04/amd64/megacmd-xUbuntu_24.04_amd64.deb
  sudo apt-get install -y "$download/megacmd.deb"
fi

mega-get "$url" "$download"
mkdir -p "$dir"
cd "$dir"
unzip -q "$download/Rejuvenation-14.0-linux.zip"
