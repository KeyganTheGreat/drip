#!/bin/bash
# Run a GUI binary in a virtual X display for a few seconds and save a screenshot.
# Usage: xshot.sh <binary> <out.png> [seconds]
bin="$1"; out="$2"; secs="${3:-8}"
Xvfb :77 -screen 0 ${XSHOT_SIZE:-1024x600}x24 >/dev/null 2>&1 &
xp=$!
sleep 2
DISPLAY=:77 timeout $((secs + 10)) "$bin" > "${out%.png}.log" 2>&1 &
ap=$!
sleep "$secs"
DISPLAY=:77 xwd -root -silent | convert xwd:- "$out"
kill "$ap" 2>/dev/null
wait "$ap" 2>/dev/null
echo "app exit: $?" >> "${out%.png}.log"
kill "$xp" 2>/dev/null
