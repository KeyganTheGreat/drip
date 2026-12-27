#!/bin/sh
# Installs Drip for the current user (no root): programs in ~/.local/lib/drip, commands in
# ~/.local/bin, a menu entry and icon, and the background job for automatic updates.
# Options: DRIP_PREFIX=<dir> (default ~/.local), --no-auto (no automatic updates).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
prefix=${DRIP_PREFIX:-$HOME/.local}
app="$prefix/lib/drip"
auto=1
for a in "$@"; do [ "$a" = "--no-auto" ] && auto=0; done

mkdir -p "$app" "$prefix/bin" "$prefix/share/applications" "$prefix/share/icons/hicolor/256x256/apps"
for f in drip drip-store libwgpu_native.so; do
  cp -f "$here/$f" "$app/$f.new"
  mv -f "$app/$f.new" "$app/$f"
done
chmod 755 "$app/drip" "$app/drip-store"
cp -f "$here/LICENSE" "$app/LICENSE"
rm -rf "$app/test-catalogue"   # a test build's app list must not outlive it
if [ -d "$here/test-catalogue" ]; then
  cp -r "$here/test-catalogue" "$app/test-catalogue"
fi
ln -sf "$app/drip" "$prefix/bin/drip"
ln -sf "$app/drip-store" "$prefix/bin/drip-store"
cp -f "$here/drip.png" "$prefix/share/icons/hicolor/256x256/apps/drip.png"
sed "s|@APP@|$app|g" "$here/drip.desktop" > "$prefix/share/applications/drip.desktop"

if [ "$auto" = 1 ]; then
  "$app/drip" auto on || echo "note: automatic updates could not be set up; turn them on later in Drip's Settings"
else
  "$app/drip" auto off >/dev/null 2>&1 || true
fi

echo "Drip installed in $app"
case ":$PATH:" in
  *":$prefix/bin:"*) ;;
  *) echo "note: add $prefix/bin to your PATH to run drip and installed apps by name" ;;
esac
echo "Start it from your app menu (Drip) or run: drip-store"
