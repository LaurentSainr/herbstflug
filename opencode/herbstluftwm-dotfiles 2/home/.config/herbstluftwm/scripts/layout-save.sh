#!/usr/bin/env bash
set -eu

CFG="$HOME/.config/herbstluftwm"
STATE="$CFG/state"
mkdir -p "$STATE"
LAYOUT="$STATE/layout.dump"

herbstclient dump > "$LAYOUT"
if command -v notify-send >/dev/null 2>&1; then
  notify-send -a "Layout" -u low "Layout saved" "$LAYOUT" || true
fi
