#!/usr/bin/env bash
# usage: brightness.sh [up|down] — sysfs (intel_backlight) with sane fallback.
set -euo pipefail
bl="/sys/class/backlight/intel_backlight"
if [ ! -e "$bl/brightness" ] && command -v brightnessctl >/dev/null; then
    case "$1" in
        up)   brightnessctl set +5% ;;
        down) brightnessctl set 5%- ;;
    esac
    exit 0
fi
[ -e "$bl/brightness" ] || { notify-send "Brightness" "no backlight control found"; exit 1; }
max=$(cat "$bl/max_brightness")
cur=$(cat "$bl/brightness")
step=$(( max / 20 ))
[ "$step" -eq 0 ] && step=1
case "$1" in
    up)   new=$(( cur + step )) ;;
    down) new=$(( cur - step )) ;;
esac
[ "$new" -lt 1 ] && new=1
[ "$new" -gt "$max" ] && new=$max
echo "$new" > "$bl/brightness" 2>/dev/null \
    || notify-send "Brightness" "permission denied — add udev rule or use brightnessctl"
