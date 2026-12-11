#!/usr/bin/env bash
# Toggle picom (translucency) on/off.
set -euo pipefail
HL="$HOME/.config/herbstluftwm"
if pgrep -x picom >/dev/null; then
    pkill -x picom
    notify-send "Compositor" "transparency off"
else
    picom --config "$HL/picom.conf" -b
    notify-send "Compositor" "transparency on"
fi
