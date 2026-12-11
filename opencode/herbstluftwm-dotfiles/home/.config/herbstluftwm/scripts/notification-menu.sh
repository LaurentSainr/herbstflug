#!/usr/bin/env bash
set -eu

have() { command -v "$1" >/dev/null 2>&1; }

dunst_paused() {
  if have dunstctl; then
    dunstctl is-paused 2>/dev/null || echo "false"
  else
    echo "false"
  fi
}

toggle_pause() {
  if have dunstctl; then
    dunstctl set-paused toggle >/dev/null 2>&1 || true
  fi
}

show_history() {
  if have dunstctl; then
    dunstctl history-pop >/dev/null 2>&1 || true
  fi
}

clear_history() {
  if have dunstctl; then
    dunstctl close-all >/dev/null 2>&1 || true
    dunstctl history-clear >/dev/null 2>&1 || true
  fi
}

menu() {
  local paused
  paused=$(dunst_paused)
  local dnd_label="DND: off"
  [ "$paused" = "true" ] && dnd_label="DND: on"

  local choice
  choice=$(printf '%s\n' \
    "Show latest notification" \
    "Toggle $dnd_label" \
    "Clear notifications" \
    "Open control center" \
    "Close menu" | rofi -dmenu -i -p "Notifications" -theme "$HOME/.config/herbstluftwm/state/rofi-theme.rasi")

  case "${choice:-}" in
    "Show latest notification") show_history ;;
    "Toggle DND: off"|"Toggle DND: on") toggle_pause ;;
    "Clear notifications") clear_history ;;
    "Open control center") "$HOME/.config/herbstluftwm/scripts/control-center.sh" ;;
    *) exit 0 ;;
  esac
}

case "${1:-menu}" in
  toggle) toggle_pause ;;
  history) show_history ;;
  clear) clear_history ;;
  menu|*) menu ;;
esac
