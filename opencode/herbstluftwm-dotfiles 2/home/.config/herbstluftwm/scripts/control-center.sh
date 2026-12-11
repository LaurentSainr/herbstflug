#!/usr/bin/env bash
set -eu

CFG="$HOME/.config/herbstluftwm"
STATE="$CFG/state"

have() { command -v "$1" >/dev/null 2>&1; }

mode() {
  if [ -f "$STATE/mode" ]; then cat "$STATE/mode"; else printf 'auto\n'; fi
}

current_theme() {
  if [ -f "$STATE/current" ]; then cat "$STATE/current"; else printf 'dark\n'; fi
}

dunst_status() {
  if have dunstctl; then
    local p
    p=$(dunstctl is-paused 2>/dev/null || echo "false")
    if [ "$p" = "true" ]; then printf 'DND on'; else printf 'DND off'; fi
  else
    printf 'DND n/a'
  fi
}

picom_status() {
  if pgrep -x picom >/dev/null 2>&1; then
    printf 'Transparency on'
  else
    printf 'Transparency off'
  fi
}

wifi_status() {
  "$CFG/scripts/wifi.sh" 2>/dev/null || printf 'WIFI --'
}

vol_status() {
  "$CFG/scripts/volume.sh" status 2>/dev/null || printf 'VOL --'
}

bri_status() {
  "$CFG/scripts/brightness.sh" status 2>/dev/null || printf 'BRI --'
}

bat_status() {
  "$CFG/scripts/battery.sh" 2>/dev/null || printf 'BAT --'
}

bt_status() {
  if have bluetoothctl; then
    local powered
    powered=$(bluetoothctl show 2>/dev/null | awk -F': ' '/Powered:/{print $2; exit}')
    if [ "$powered" = "yes" ]; then
      printf 'Bluetooth on'
    else
      printf 'Bluetooth off'
    fi
  else
    printf 'Bluetooth n/a'
  fi
}

while true; do
  m=$(mode)
  t=$(current_theme)
  choice=$(printf '%s\n' \
    "Wi-Fi: $(wifi_status)" \
    "Bluetooth: $(bt_status)" \
    "Notifications: $(dunst_status)" \
    "Volume: $(vol_status)  [+5 / -5 / mute]" \
    "Brightness: $(bri_status)  [+5 / -5]" \
    "Theme: ${t} (mode: ${m})" \
    "Transparency: $(picom_status)" \
    "Eject optical drive" \
    "Lock screen" \
    "Reload WM (Mod+Alt+r)" \
    "Power: suspend" \
    "Power: reboot" \
    "Power: shutdown" \
    "Close" | rofi -dmenu -i -p "Control" -theme "$HOME/.config/herbstluftwm/state/rofi-theme.rasi")

  case "${choice:-}" in
    "Wi-Fi:"*)
      if have nmcli; then
        radio=$(nmcli -t -f WIFI g 2>/dev/null | head -n1 || true)
        if [ "$radio" = "enabled" ]; then
          nmcli radio wifi off >/dev/null 2>&1 || true
        else
          nmcli radio wifi on >/dev/null 2>&1 || true
        fi
      fi
      ;;
    "Bluetooth:"*)
      if have bluetoothctl; then
        powered=$(bluetoothctl show 2>/dev/null | awk -F': ' '/Powered:/{print $2; exit}')
        if [ "$powered" = "yes" ]; then
          bluetoothctl power off >/dev/null 2>&1 || true
        else
          bluetoothctl power on >/dev/null 2>&1 || true
        fi
      fi
      ;;
    "Notifications:"*)
      "$CFG/scripts/notification-menu.sh" toggle
      ;;
    "Volume:"*)
      action=$(printf '%s\n' "Volume +5%" "Volume -5%" "Mute toggle" "Mic mute toggle" "Back" | rofi -dmenu -i -p "Volume" -theme "$HOME/.config/herbstluftwm/state/rofi-theme.rasi")
      case "${action:-}" in
        "Volume +5%") "$CFG/scripts/volume.sh" up ;;
        "Volume -5%") "$CFG/scripts/volume.sh" down ;;
        "Mute toggle") "$CFG/scripts/volume.sh" mute ;;
        "Mic mute toggle") "$CFG/scripts/volume.sh" mic-mute ;;
        *) ;;
      esac
      ;;
    "Brightness:"*)
      action=$(printf '%s\n' "Brightness +5%" "Brightness -5%" "Back" | rofi -dmenu -i -p "Brightness" -theme "$HOME/.config/herbstluftwm/state/rofi-theme.rasi")
      case "${action:-}" in
        "Brightness +5%") "$CFG/scripts/brightness.sh" up ;;
        "Brightness -5%") "$CFG/scripts/brightness.sh" down ;;
        *) ;;
      esac
      ;;
    "Theme:"*)
      action=$(printf '%s\n' "Auto (sunrise/sunset)" "Dark" "Light" "Back" | rofi -dmenu -i -p "Theme" -theme "$HOME/.config/herbstluftwm/state/rofi-theme.rasi")
      case "${action:-}" in
        "Auto (sunrise/sunset)") "$CFG/scripts/theme.sh" set auto ;;
        "Dark") "$CFG/scripts/theme.sh" set dark ;;
        "Light") "$CFG/scripts/theme.sh" set light ;;
        *) ;;
      esac
      ;;
    "Transparency:"*)
      "$CFG/scripts/toggle-picom.sh"
      ;;
    "Eject optical drive")
      "$CFG/scripts/eject.sh"
      ;;
    "Lock screen")
      "$CFG/scripts/lock.sh" >/dev/null 2>&1 &
      disown >/dev/null 2>&1 || true
      exit 0
      ;;
    "Reload WM (Mod+Alt+r)")
      herbstclient reload
      exit 0
      ;;
    "Power: suspend")
      systemctl suspend ;;
    "Power: reboot")
      confirm=$(printf 'No\nYes' | rofi -dmenu -i -p "Reboot?" -theme "$HOME/.config/herbstluftwm/state/rofi-theme.rasi")
      [ "$confirm" = "Yes" ] && systemctl reboot ;;
    "Power: shutdown")
      confirm=$(printf 'No\nYes' | rofi -dmenu -i -p "Shutdown?" -theme "$HOME/.config/herbstluftwm/state/rofi-theme.rasi")
      [ "$confirm" = "Yes" ] && systemctl poweroff ;;
    "Close"|"" )
      exit 0
      ;;
    *)
      exit 0
      ;;
  esac
done
