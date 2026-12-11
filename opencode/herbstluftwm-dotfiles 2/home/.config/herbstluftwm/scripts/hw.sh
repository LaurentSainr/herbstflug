#!/usr/bin/env bash
# Runtime hardware detection helpers (no hardcoded device names).

wifi_iface() {
  local iface=""
  if command -v iw >/dev/null 2>&1; then
    iface=$(iw dev 2>/dev/null | awk '$1=="Interface"{print $2; exit}')
  fi
  if [ -z "${iface:-}" ]; then
    iface=$(find /sys/class/net -maxdepth 1 -type l -name 'wl*' -printf '%f\n' 2>/dev/null | head -n1 || true)
  fi
  printf '%s\n' "${iface:-wlan0}"
}

battery_name() {
  local bat=""
  bat=$(find /sys/class/power_supply -maxdepth 1 \( -type l -o -type d \) -name 'BAT*' -printf '%f\n' 2>/dev/null | head -n1 || true)
  printf '%s\n' "${bat:-BAT0}"
}

ac_name() {
  local ac=""
  ac=$(find /sys/class/power_supply -maxdepth 1 \( -type l -o -type d \) \( -name 'AC*' -o -name 'ADP*' -o -name 'ACAD*' -o -name 'Mains*' \) -printf '%f\n' 2>/dev/null | head -n1 || true)
  printf '%s\n' "${ac:-}"
}

backlight_name() {
  local bl=""
  bl=$(find /sys/class/backlight -maxdepth 1 \( -type l -o -type d \) -printf '%f\n' 2>/dev/null | head -n1 || true)
  printf '%s\n' "${bl:-intel_backlight}"
}
