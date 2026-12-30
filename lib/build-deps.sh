# Sourced by build scripts. `build_deps pkg...` installs packages and, when the
# script exits, removes those that weren't installed before, so packages other
# setup relies on are left alone.

_new_build_deps=()

_remove_build_deps() {
  if ((${#_new_build_deps[@]})); then
    sudo apt-get remove -y "${_new_build_deps[@]}"
  fi
}

build_deps() {
  local p
  for p in "$@"; do
    if [ "$(dpkg-query -W -f '${Status}' "$p" 2>/dev/null)" != 'install ok installed' ]; then
      _new_build_deps+=("$p")
    fi
  done
  sudo apt-get install -y "$@"
  trap _remove_build_deps EXIT
}
