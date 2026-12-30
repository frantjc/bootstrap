#!/usr/bin/env bash
set -euo pipefail

repo="$1"
version="$2"

# Reinstall unless the module for the running kernel both loads and is
# $version (install.sh stamps the version, without the "v", into the module).
# Loading matters because DKMS can report a build "installed" that the kernel
# rejects, e.g. one built against mismatched headers during a release upgrade
# ("disagrees about version of symbol module_layout").
if have="$(sudo sh -c 'modprobe xone_dongle && modinfo -F version xone_dongle' 2>/dev/null)" \
  && [ "$have" = "${version#v}" ]; then
  exit 0
fi

# shellcheck source=../../lib/build-deps.sh
. ../../lib/build-deps.sh
build_deps git curl libarchive-tools # bsdtar, for install/firmware.sh

checkout="$(mktemp -d)"
trap 'sudo rm -rf "$checkout"; _remove_build_deps' EXIT

# Not shallow: install.sh derives the version from `git describe --tags`.
git clone --quiet "$repo" "$checkout"
git -C "$checkout" checkout --quiet "$version"

# install.sh uninstalls any existing xone before reinstalling.
cd "$checkout"
sudo ./install.sh
sudo ./install/firmware.sh --skip-disclaimer
