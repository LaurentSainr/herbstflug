#!/usr/bin/env bash
set -eu

CFG="$HOME/.config/herbstluftwm"
STATE="$CFG/state"
MODE_FILE="$STATE/mode"
CURRENT_FILE="$STATE/current"

read_mode() {
  if [ -f "$MODE_FILE" ]; then cat "$MODE_FILE"; else printf 'auto\n'; fi
}

read_current() {
  if [ -f "$CURRENT_FILE" ]; then cat "$CURRENT_FILE"; else printf 'dark\n'; fi
}

desired_theme() {
  local mode
  mode=$(read_mode)
  case "$mode" in
    dark)  printf 'dark\n'; return ;;
    light) printf 'light\n'; return ;;
    auto)  ;;
    *)     printf 'dark\n'; return ;;
  esac

  local now sunrise sunset
  now=$(date +%H:%M)
  sunrise="07:00"
  sunset="19:30"

  if command -v python3 >/dev/null 2>&1 && [ -f "$CFG/scripts/sun-times.py" ]; then
    local out
    out=$(python3 "$CFG/scripts/sun-times.py" --lat 48.1486 --lon 17.1077 --tz Europe/Bratislava 2>/dev/null || true)
    if [ -n "$out" ]; then
      eval "$out"
    fi
  fi

  if [[ "$now" > "$sunrise" && "$now" < "$sunset" ]]; then
    printf 'light\n'
  else
    printf 'dark\n'
  fi
}

apply_if_needed() {
  local want have
  want=$(desired_theme)
  have=$(read_current)
  if [ "$want" != "$have" ]; then
    "$CFG/scripts/theme.sh" apply "$want"
  fi
}

case "${1:-daemon}" in
  once)
    apply_if_needed
    ;;
  daemon)
    while true; do
      apply_if_needed
      sleep 60
    done
    ;;
  *)
    echo "Usage: $0 [once|daemon]" >&2
    exit 1
    ;;
esac
