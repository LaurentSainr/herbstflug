#!/usr/bin/env bash
# Save the current frame layout to layouts/ with a timestamp + 'latest'.
set -euo pipefail
HL="$HOME/.config/herbstluftwm"
dir="$HL/layouts"; mkdir -p "$dir"
ts="$(date +%Y%m%d-%H%M%S)"
herbstclient dump "" > "$dir/$ts.layout"
ln -sf "$ts.layout" "$dir/latest.layout"
notify-send "Layout saved" "$ts"
