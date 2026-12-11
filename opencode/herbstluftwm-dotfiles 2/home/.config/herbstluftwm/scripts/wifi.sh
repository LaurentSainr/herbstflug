#!/usr/bin/env bash
set -eu

CFG="$HOME/.config/herbstluftwm"
# shellcheck source=/dev/null
. "$CFG/scripts/hw.sh"

IFACE=$(wifi_iface)

if command -v nmcli >/dev/null 2>&1; then
  radio=$(nmcli -t -f WIFI g 2>/dev/null | head -n1 || true)
  if [ "$radio" != "enabled" ]; then
    printf 'WIFI OFF\n'
    exit 0
  fi
  ssid=$(nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1=="yes"{sub(/^yes:/,""); print; exit}')
  if [ -n "${ssid:-}" ]; then
    printf 'WIFI %s\n' "$ssid"
  else
    printf 'WIFI ON\n'
  fi
  exit 0
fi

if [ -d "/sys/class/net/$IFACE/wireless" ] || [ -n "${IFACE:-}" ]; then
  ssid=""
  if command -v iwgetid >/dev/null 2>&1; then
    ssid=$(iwgetid -r 2>/dev/null || true)
  fi
  if [ -n "${ssid:-}" ]; then
    printf 'WIFI %s\n' "$ssid"
  else
    printf 'WIFI --\n'
  fi
else
  printf 'WIFI N/A\n'
fi
