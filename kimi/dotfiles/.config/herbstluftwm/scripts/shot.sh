#!/usr/bin/env bash
# usage: shot.sh [region|full|window]
set -euo pipefail
out="$HOME/Pictures/screenshots"
mkdir -p "$out"
f="$out/$(date +%Y%m%d-%H%M%S).png"
case "${1:-region}" in
    region) maim -s "$f" ;;
    full)   maim "$f" ;;
    window) maim -i "$(xdotool getactivewindow)" "$f" ;;
esac
xclip -selection clipboard -t image/png -i "$f"
notify-send "Screenshot" "$(basename "$f") — copied to clipboard"
