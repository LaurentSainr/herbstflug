#!/usr/bin/env bash
set -eu

CFG="$HOME/.config/herbstluftwm"
# shellcheck source=/dev/null
. "$CFG/scripts/hw.sh"

BL=$(backlight_name)

if command -v brightnessctl >/dev/null 2>&1; then
  case "${1:-status}" in
    up) brightnessctl -d "$BL" set +5% >/dev/null 2>&1 || true ;;
    down) brightnessctl -d "$BL" set 5%- >/dev/null 2>&1 || true ;;
    status)
      cur=$(brightnessctl -d "$BL" get 2>/dev/null || echo 0)
      max=$(brightnessctl -d "$BL" max 2>/dev/null || echo 1)
      [ "$max" -gt 0 ] || max=1
      printf 'BRI %s%%\n' $(( cur * 100 / max ))
      exit 0
      ;;
  esac
  exit 0
fi

SYS="/sys/class/backlight/$BL"
if [ ! -d "$SYS" ]; then
  printf 'BRI --\n'
  exit 0
fi

cur=$(cat "$SYS/brightness" 2>/dev/null || echo 0)
max=$(cat "$SYS/max_brightness" 2>/dev/null || echo 1)
[ "$max" -gt 0 ] || max=1
step=$(( max / 20 ))
[ "$step" -lt 1 ] && step=1

case "${1:-status}" in
  up)
    new=$(( cur + step ))
    [ "$new" -gt "$max" ] && new=$max
    printf '%s\n' "$new" > "$SYS/brightness" 2>/dev/null || true
    ;;
  down)
    new=$(( cur - step ))
    [ "$new" -lt 1 ] && new=1
    printf '%s\n' "$new" > "$SYS/brightness" 2>/dev/null || true
    ;;
  status)
    printf 'BRI %s%%\n' $(( cur * 100 / max ))
    ;;
esac
