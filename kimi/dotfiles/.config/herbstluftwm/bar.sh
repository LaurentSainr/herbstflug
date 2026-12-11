#!/usr/bin/env bash
# Launch polybar with the active theme.
set -euo pipefail
HL="$HOME/.config/herbstluftwm"
STATE="$HOME/.local/state/hlwm"
mkdir -p "$STATE"
set -a; [ -f "$STATE/polybar.env" ] && . "$STATE/polybar.env"; set +a

pkill -x polybar 2>/dev/null || true
sleep 0.3
polybar --config="$HL/polybar.ini" top &
