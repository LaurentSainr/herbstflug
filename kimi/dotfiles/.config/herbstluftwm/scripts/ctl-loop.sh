#!/usr/bin/env bash
# Expandable translucent control mini-tab (rofi).
# Runs until "close" is picked; re-opens after every action.
set -euo pipefail
HL="$HOME/.config/herbstluftwm"

act() {
    case "$1" in
        "󰝝  Volume +")          wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+ ;;
        "󰝞  Volume −")          wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%- ;;
        "󰖁  Mute output")       wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
        "󰍬  Mute microphone")   wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
        "󰃞  Brightness +")      "$HL/scripts/brightness.sh" up ;;
        "󰃝  Brightness −")      "$HL/scripts/brightness.sh" down ;;
        "󰤨  Wi-Fi toggle")      nmcli radio wifi off 2>/dev/null || nmcli radio wifi on ;;
        "󰂯  Bluetooth toggle")  rfkill toggle bluetooth 2>/dev/null || true ;;
        "󰍶  Toggle transparency") "$HL/scripts/toggle-transparency.sh" >/dev/null 2>&1 || true ;;
        "󰖔  Light mode")        "$HL/themes/mode.sh" light ;;
        "󰖙  Dark mode")         "$HL/themes/mode.sh" dark ;;
        "󰔎  Auto (sun) mode")   "$HL/themes/mode.sh" auto ;;
        "󰌾  Lock")              "$HL/scripts/lock.sh" ;;
        "󰍃  Eject optical drive") eject 2>/dev/null || notify-send "Eject" "no optical drive" ;;
        "󰐥  Suspend")           systemctl suspend ;;
        "󰜉  Reboot")            systemctl reboot ;;
        "󰐥  Power off")         systemctl poweroff ;;
        "󰅖  Close")             exit 0 ;;
    esac
}

while :; do
    choice="$(printf '%s\n' \
        "󰝝  Volume +" "󰝞  Volume −" "󰖁  Mute output" "󰍬  Mute microphone" \
        "󰃞  Brightness +" "󰃝  Brightness −" \
        "󰤨  Wi-Fi toggle" "󰂯  Bluetooth toggle" \
        "󰍶  Toggle transparency" "󰖔  Light mode" "󰖙  Dark mode" "󰔎  Auto (sun) mode" \
        "󰌾  Lock" "󰍃  Eject optical drive" \
        "󰐥  Suspend" "󰜉  Reboot" "󰐥  Power off" \
        "󰅖  Close" \
        | rofi -dmenu -i -p "control" -config ~/.config/rofi/config.rasi)" || exit 0
    [ -n "$choice" ] || exit 0
    act "$choice"
done
