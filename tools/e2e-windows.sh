#!/bin/bash
# End-to-end run of drip.exe on a Windows machine (GitHub runner or Konstantin's PC, Git Bash).
# Usage: e2e-windows.sh <drip.exe> <release-dir>
# Exits non-zero on the first unexpected result, so CI fails loudly.
set -u
drip="$(cygpath -w "$(realpath "$1")")"; rel="$(realpath "$2")"
box="$(mktemp -d)"
export DRIP_HOME="$(cygpath -w "$box/home")" DRIP_BIN="$(cygpath -w "$box/bin")"
export DRIP_INDEX_URL="file://$(cygpath -m "$rel/index.json")"
fail() { echo "E2E FAILED: $*"; exit 1; }
run() { echo; echo "\$ drip $*"; "$drip" "$@"; }

run refresh || fail refresh
run search tree || fail search
run info btree || fail info
run install btree mrkdwn || fail install
run list || fail list
echo; echo "\$ btree.cmd -L 1 ."
cmd //c "$(cygpath -w "$box/bin/btree.cmd")" -L 1 . || fail "running btree through its launcher"
echo; echo "\$ echo '# Drip *works*' | mrkdwn.cmd"
out=$(echo '# Drip *works*' | cmd //c "$(cygpath -w "$box/bin/mrkdwn.cmd")")
echo "$out"
[[ "$out" == *"<em>works</em>"* ]] || fail "mrkdwn output"
run install nosuchapp && fail "unknown app was accepted"
run remove btree mrkdwn || fail remove
left=$(find "$box/home/apps" "$box/bin" -mindepth 1 2>/dev/null | wc -l)
echo; echo "leftover files: $left"
[ "$left" -eq 0 ] || fail "files left behind"
echo; echo "E2E PASSED"
