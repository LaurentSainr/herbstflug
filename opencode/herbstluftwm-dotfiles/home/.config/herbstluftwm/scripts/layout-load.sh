#!/usr/bin/env bash
set -eu

CFG="$HOME/.config/herbstluftwm"
STATE="$CFG/state"
LAYOUT="$STATE/layout.dump"

if [ -f "$LAYOUT" ]; then
  herbstclient load "$(cat "$LAYOUT")"
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "Layout" -u low "Layout loaded" "$LAYOUT" || true
  fi
else
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "Layout" -u low "Layout" "No saved layout found" || true
  fi
fi
