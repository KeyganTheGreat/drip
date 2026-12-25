#!/bin/sh
# Builds Drip.app from out/drip and out/drip-store, then ad-hoc signs and zips it.
# Usage: packaging/macos/make-app.sh <version> <out-dir> [test-catalogue-dir]
set -eu
version=$1; out=$2; cat=${3:-}
root=$(cd "$(dirname "$0")/../.." && pwd)
app="$out/Drip.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$root/out/drip-store" "$root/out/drip" "$app/Contents/MacOS/"
sed "s|@VERSION@|$version|g" "$root/packaging/macos/Info.plist" > "$app/Contents/Info.plist"

# Icon: an .iconset from the PNGs, then iconutil.
set_dir="$out/drip.iconset"
rm -rf "$set_dir"; mkdir -p "$set_dir"
for s in 16 32 128 256 512; do
  cp "$root/assets/drip-icon-$s.png" "$set_dir/icon_${s}x${s}.png"
done
cp "$root/assets/drip-icon-32.png" "$set_dir/icon_16x16@2x.png"
cp "$root/assets/drip-icon-64.png" "$set_dir/icon_32x32@2x.png"
cp "$root/assets/drip-icon-256.png" "$set_dir/icon_128x128@2x.png"
cp "$root/assets/drip-icon-512.png" "$set_dir/icon_256x256@2x.png"
iconutil -c icns "$set_dir" -o "$app/Contents/Resources/drip.icns"
rm -rf "$set_dir"

if [ -n "$cat" ]; then cp -R "$cat" "$app/Contents/Resources/test-catalogue"; fi
# Ad-hoc signature: required for arm64 binaries to run. Not notarized (see the README).
codesign --force --deep --sign - "$app"
codesign --verify --deep "$app"
(cd "$out" && ditto -c -k --keepParent Drip.app "Drip-$version-macos-arm64${cat:+-test}.zip")
echo "built $out/Drip-$version-macos-arm64${cat:+-test}.zip"
