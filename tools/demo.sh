#!/bin/bash
# Records the Drip window in a virtual X display while xdotool clicks through it.
# Usage: tools/demo.sh <drip-store> <out.mp4> <steps-file>
# Steps file: one per line, "click X Y", "type TEXT", "wait SECONDS", "shot FILE.png".
# DRIP_HOME / DRIP_BIN / DRIP_INDEX_URL are passed through to the app.
set -u
bin=$1; out=$2; steps=$3
d=:79
Xvfb $d -screen 0 1280x800x24 >/dev/null 2>&1 &
xp=$!
sleep 2
DISPLAY=$d "$bin" >/tmp/demo-app.log 2>&1 &
ap=$!
sleep 6
ffmpeg -loglevel error -y -f x11grab -video_size 1280x800 -framerate 15 -i $d -pix_fmt yuv420p "$out" &
fp=$!
sleep 1
while read -r cmd a b; do
  case "$cmd" in
    click) DISPLAY=$d xdotool mousemove "$a" "$b"; sleep 0.4; DISPLAY=$d xdotool click 1 ;;
    move) DISPLAY=$d xdotool mousemove "$a" "$b" ;;
    scroll) for _ in $(seq "$a"); do DISPLAY=$d xdotool click "$b"; sleep 0.05; done ;;
    type) DISPLAY=$d xdotool type --delay 120 "$a" ;;
    wait) sleep "$a" ;;
    shot) DISPLAY=$d xwd -root -silent | convert xwd:- "$a" ;;
  esac
done < "$steps"
kill -INT $fp; wait $fp 2>/dev/null
kill $ap 2>/dev/null; wait $ap 2>/dev/null
kill $xp 2>/dev/null
