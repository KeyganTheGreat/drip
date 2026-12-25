#!/bin/bash
# Phase 3.6: real end-to-end run of the drip binary on glados, in a sandbox home.
# Usage: e2e-glados.sh <drip-binary> <release-dir>
set -u
drip="$(realpath "$1")"; rel="$(realpath "$2")"
box="$HOME/sandbox/drip-e2e"; rm -rf "$box"; mkdir -p "$box"
export DRIP_HOME="$box/home" DRIP_BIN="$box/bin" DRIP_INDEX_URL="file://$rel/index.json"
export PATH="$DRIP_BIN:$PATH"
step() { echo; echo "\$ drip $*"; "$drip" "$@"; echo "[exit $?]"; }

step refresh
step search tree
step info btree
step install btree mrkdwn
step list
echo; echo "\$ btree -L 1 ~/projects/drip"; btree -L 1 "$HOME/projects/drip" | tail -3
echo; echo "\$ echo '# Drip *works*' | mrkdwn"; echo '# Drip *works*' | mrkdwn
step install nosuchapp
step remove btree mrkdwn
step list
echo; echo "leftover files under home/apps and bin:"; find "$DRIP_HOME/apps" "$DRIP_BIN" -mindepth 1 2>/dev/null | wc -l
