#!/usr/bin/env bash
set -eu

CFG="$HOME/.config/herbstluftwm"
STATE="$CFG/state"

COLOR="1a1c1f"
if [ -f "$STATE/current.env" ]; then
  # shellcheck source=/dev/null
  . "$STATE/current.env"
  COLOR="${LOCK_COLOR:-1a1c1f}"
fi

COLOR="${COLOR#\#}"
exec i3lock -n -c "$COLOR"
