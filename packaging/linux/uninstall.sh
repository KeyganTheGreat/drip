#!/bin/sh
# Removes Drip (programs, commands, menu entry, background job). Apps installed with Drip stay
# in ~/.local/share/drip; pass --apps to remove them too.
set -eu
prefix=${DRIP_PREFIX:-$HOME/.local}
app="$prefix/lib/drip"
apps=0
for a in "$@"; do [ "$a" = "--apps" ] && apps=1; done

if [ -x "$app/drip" ]; then "$app/drip" auto off || true; fi
if [ "$apps" = 1 ] && [ -x "$app/drip" ]; then
  "$app/drip" list 2>/dev/null | while read -r id _; do
    [ "$id" = "nothing" ] || "$app/drip" remove "$id" || true
  done
fi
rm -f "$prefix/bin/drip" "$prefix/bin/drip-store"
rm -f "$prefix/share/applications/drip.desktop" "$prefix/share/icons/hicolor/256x256/apps/drip.png"
rm -rf "$app"
echo "Drip removed."
[ "$apps" = 1 ] || echo "Apps you installed with Drip are still in ${XDG_DATA_HOME:-$HOME/.local/share}/drip (run again with --apps to remove them)."
