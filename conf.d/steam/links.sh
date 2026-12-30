#!/usr/bin/env bash
# Lets a sandboxed (Snap/Flatpak) app open steam:// links with Steam without
# the xdg-desktop-portal app chooser prompting every time.
#
# Usage: links.sh <portal app ID of the sandboxed app, e.g. snap.discord>
set -euo pipefail

app_id="$1"

portal() {
  gdbus call --session \
    --dest org.freedesktop.impl.portal.PermissionStore \
    --object-path /org/freedesktop/impl/portal/PermissionStore \
    --method "org.freedesktop.impl.portal.PermissionStore.$1" \
    desktop-used-apps "${@:2}"
}

for scheme in x-scheme-handler/steam x-scheme-handler/steamlink; do
  choices="$(portal Lookup "$scheme" 2>/dev/null || true)"
  if [[ "$choices" != *"'$app_id': ['steam', '3'"* ]]; then
    # [handler, times chosen, threshold to skip the chooser].
    portal SetPermission true "$scheme" "$app_id" "['steam', '3', '3']" >/dev/null
  fi
done
