#!/bin/bash
# Usage: sign-lists.sh <build-out-dir> <release-dir>
# Writes <release-dir>/index.json (catalogue apps and their builds) and discovered.json
# (the scout's not-reviewed finds), both with relative links, both signed, plus every archive
# and README they name. Needs drip-cat on PATH and DRIP_SIGNING_KEY in the environment.
set -euo pipefail
out=$1; rel=$2
mkdir -p "$rel"
key="$RUNNER_TEMP/drip-signing.key"
umask 077; printf '%s\n' "$DRIP_SIGNING_KEY" > "$key"; umask 022
trap 'rm -f "$key"' EXIT

serial=$(date +%s)
drip-cat index apps --out "$out" --serial "$serial" --base-url .
cp "$out/index.json" "$rel/index.json"
for d in "$out"/*/; do
  cp "$d"*.readme.md "$rel"/ 2>/dev/null || true
  cp "$d"*/*.tar.gz "$rel"/ 2>/dev/null || true
done
drip-cat sign "$rel/index.json" --key "$key"

if [ -d discovered/apps ] && [ -n "$(ls discovered/apps 2>/dev/null)" ]; then
  drip-cat index discovered/apps --out discovered --serial "$serial" --base-url .
  cp discovered/index.json "$rel/discovered.json"
  cp discovered/*/*.readme.md "$rel"/ 2>/dev/null || true
  drip-cat sign "$rel/discovered.json" --key "$key"
fi
ls -la "$rel" | tail -n +2 | wc -l | xargs echo "files in the release:"
