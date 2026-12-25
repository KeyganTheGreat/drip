#!/bin/bash
# Phase 0.4 spike: the build steps from the design (3.2) for one app, as CI would run them.
# Usage: build.sh <id> <repo-url> <commit> <entry|-> <out-dir>
# Writes <out-dir>/<id>/result.json and, on success, <id>-linux-x64.tar.gz with its SHA-256.
set -u
id="$1"; repo="$2"; commit="$3"; entry="$4"; out="$(realpath -m "$5")"
work="$out/$id/src"; mkdir -p "$out/$id"; rm -rf "$work"
log="$out/$id/build.log"; : > "$log"
start=$(date +%s.%N)
status=ok; step=""
run() { step="$1"; shift; "$@" >> "$log" 2>&1 || { status=fail; return 1; }; }

run clone git init -q "$work" &&
run fetch git -C "$work" fetch -q --depth 1 "$repo" "$commit" &&
run checkout git -C "$work" checkout -q FETCH_HEAD &&
# Dependency repair ladder: no lock file -> nothing to fetch; stale lock -> `blood pkg update`.
( cd "$work" && { [ ! -f package.lock ] || blood pkg fetch >> "$log" 2>&1 || run pkg-update blood pkg update; } ) &&
( cd "$work" && if [ "$entry" = "-" ]; then run build blood build --release -o "$out/$id/bin/$id"; else run build blood build "$entry" --release -o "$out/$id/bin/$id"; fi )
[ -x "$out/$id/bin/$id" ] || status=fail

secs=$(echo "$(date +%s.%N) - $start" | bc)
sha=""; size=0
if [ "$status" = ok ]; then
  tar -C "$out/$id/bin" -czf "$out/$id/$id-linux-x64.tar.gz" "$id"
  sha=$(sha256sum "$out/$id/$id-linux-x64.tar.gz" | cut -d' ' -f1)
  size=$(stat -c %s "$out/$id/$id-linux-x64.tar.gz")
fi
err=$(tail -n 3 "$log" | tr '\n"' ' ' | cut -c1-300)
cat > "$out/$id/result.json" <<J
{"id":"$id","platform":"linux-x64","status":"$status","commit":"$commit","blood":"$(blood --version | cut -d' ' -f2)","seconds":$(printf %.1f "$secs"),"sha256":"$sha","size":$size,"error":"$( [ "$status" = ok ] || echo "$err")"}
J
cat "$out/$id/result.json"
