#!/usr/bin/env bash
# Battery via /sys (BAT0..BAT1, whichever exists).
bat=""
for b in /sys/class/power_supply/BAT*; do
    [ -e "$b" ] && { bat="$b"; break; }
done
[ -n "$bat" ] || { echo "󰂑"; exit 0; }
cap="$(cat "$bat/capacity")"
st="$(cat "$bat/status")"
icon="󰁹"
[ "$st" = "Charging" ] && icon="󰂄"
[ "$st" = "Discharging" ] && [ "$cap" -le 20 ] && icon="󰁻"
[ "$st" = "Discharging" ] && [ "$cap" -le 10 ] && icon="󰁺"
echo "$icon $cap%"
