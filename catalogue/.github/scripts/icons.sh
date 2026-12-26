#!/bin/bash
# Usage: tools/icons.sh <dir>
# Turns every <id>.icon.<ext> that `drip-cat icons` downloaded into <id>.rgba: 64x64, 8-bit
# RGBA, centred on a transparent square. Needs ImageMagick (`convert`). Images that fail to
# convert are skipped; the app then shows its letter tile.
set -uo pipefail
dir=$1
ok=0; bad=0
for f in "$dir"/*.icon.*; do
  [ -e "$f" ] || continue
  base=$(basename "$f"); id=${base%%.icon.*}
  if timeout 20 convert -limit memory 256MiB -limit time 15 -background none -density 300 "$f[0]" \
      -resize 64x64 -gravity center -extent 64x64 -depth 8 "rgba:$dir/$id.rgba" 2>/dev/null \
      && [ "$(stat -c %s "$dir/$id.rgba" 2>/dev/null || stat -f %z "$dir/$id.rgba")" = 16384 ]; then
    ok=$((ok + 1))
  else
    rm -f "$dir/$id.rgba"; bad=$((bad + 1))
  fi
done
echo "icons: $ok converted, $bad skipped"
