#!/usr/bin/env bash
# Load the most recently saved layout (layouts/latest.layout).
set -euo pipefail
HL="$HOME/.config/herbstluftwm"
f="$HL/layouts/latest.layout"
if [ ! -f "$f" ]; then
    notify-send "Layout load" "no saved layout found"
    exit 1
fi
herbstclient load "$(cat "$f")"
notify-send "Layout loaded" "$(basename "$(readlink -f "$f")")"
