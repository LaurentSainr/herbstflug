#!/usr/bin/env bash
set -eu

CFG="$HOME/.config/herbstluftwm"
# shellcheck source=/dev/null
. "$CFG/scripts/hw.sh"

BAT=$(battery_name)
BASE="/sys/class/power_supply/$BAT"

if [ ! -d "$BASE" ]; then
  printf 'BAT --\n'
  exit 0
fi

cap=$(cat "$BASE/capacity" 2>/dev/null || echo 0)
status=$(cat "$BASE/status" 2>/dev/null || echo Unknown)

case "$status" in
  Charging) sym="CHR" ;;
  Discharging) sym="BAT" ;;
  Full) sym="FULL" ;;
  "Not charging") sym="AC" ;;
  *) sym="BAT" ;;
esac

printf '%s %s%%\n' "$sym" "$cap"
