#!/usr/bin/env bash
set -euo pipefail

url="$1"
dir="$HOME/Documents/My Games/Pokemon/Reborn"
app_image="$dir/Game.AppImage"

if [ -e "$app_image" ]; then
  exit 0
fi

# shellcheck source=../../lib/build-deps.sh
. ../../lib/build-deps.sh
build_deps curl unzip

download="$(mktemp -d)"
trap 'rm -rf "$download"; _remove_build_deps' EXIT

curl -fsSLo "$download/reborn-linux.zip" "$url"
mkdir -p "$dir"
cd "$dir"
unzip -q "$download/reborn-linux.zip"
chmod +x "$app_image"
