#!/usr/bin/env bash
set -eu

if pgrep -x picom >/dev/null 2>&1; then
  pkill -x picom >/dev/null 2>&1 || true
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "Compositor" -u low "Picom" "Transparency/blur disabled" || true
  fi
else
  picom --config "$HOME/.config/picom/picom.conf" >/dev/null 2>&1 &
  disown >/dev/null 2>&1 || true
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a "Compositor" -u low "Picom" "Transparency/blur enabled" || true
  fi
fi
