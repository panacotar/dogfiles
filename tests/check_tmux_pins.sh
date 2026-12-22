#!/usr/bin/env bash
# Run with bash tests/check_tmux_pins.sh to check upstream availability.
# The offline bootstrap tests mock Git, so even a deleted commit can pass.
set -euo pipefail

cd "$(dirname "$0")/.."
source scripts/sources.sh
workdir=$(mktemp -d)
trap 'rm -rf -- "$workdir"' EXIT

sed -n "s/^set -g @plugin '\([^']*\)'.*/\1/p" conf/tmux.conf > "$workdir/plugins"
[[ -s "$workdir/plugins" ]] || { echo 'No tmux plugins found' >&2; exit 1; }
while IFS='#' read -r plugin revision; do
  clone_pinned "https://github.com/$plugin.git" "$workdir/${plugin##*/}" "$revision"
done < "$workdir/plugins"
