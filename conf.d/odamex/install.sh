#!/usr/bin/env bash
set -euo pipefail

if [ -e /usr/local/bin/odamex ]; then
  exit 0
fi

# shellcheck source=../../lib/build-deps.sh
. ../../lib/build-deps.sh
build_deps build-essential cmake deutex libcurl4-gnutls-dev libasound2-dev \
  libegl1-mesa-dev libcairo2-dev libgl1-mesa-dev libglu1-mesa-dev libjsoncpp-dev \
  libpango1.0-dev libpng-dev libportmidi-dev libsdl2-dev libsdl2-mixer-dev \
  libwayland-dev libx11-dev libxft-dev libzstd-dev zlib1g-dev

checkout="$(mktemp -d)"
build="$(mktemp -d)"
trap 'sudo rm -rf "$checkout" "$build"; _remove_build_deps' EXIT

git clone --quiet --branch stable https://github.com/odamex/odamex.git "$checkout"

cd "$build"
cmake "$checkout" \
  -DBUILD_SERVER=0 \
  -DBUILD_CLIENT=1 \
  -DBUILD_LAUNCHER=0 \
  -DBUILD_MASTER=0 \
  -DBUILD_OR_FAIL=1 \
  -DCMAKE_BUILD_TYPE=MinSizeRel \
  -DCMAKE_C_COMPILER=gcc \
  -DCMAKE_C_FLAGS="-O2 -w" \
  -DCMAKE_CXX_COMPILER=g++ \
  -DCMAKE_CXX_FLAGS="-O2 -w"
make -j"$(nproc)" odamex
sudo make install
