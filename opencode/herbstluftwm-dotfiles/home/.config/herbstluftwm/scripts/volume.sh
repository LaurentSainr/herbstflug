#!/usr/bin/env bash
set -eu

have() { command -v "$1" >/dev/null 2>&1; }

vol_up() {
  if have wpctl; then
    wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+
  elif have pamixer; then
    pamixer -i 5
  elif have pactl; then
    pactl set-sink-volume @DEFAULT_SINK@ +5%
  fi
}

vol_down() {
  if have wpctl; then
    wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
  elif have pamixer; then
    pamixer -d 5
  elif have pactl; then
    pactl set-sink-volume @DEFAULT_SINK@ -5%
  fi
}

vol_mute() {
  if have wpctl; then
    wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
  elif have pamixer; then
    pamixer -t
  elif have pactl; then
    pactl set-sink-mute @DEFAULT_SINK@ toggle
  fi
}

mic_mute() {
  if have wpctl; then
    wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
  elif have pamixer; then
    pamixer --default-source -t
  elif have pactl; then
    pactl set-source-mute @DEFAULT_SOURCE@ toggle
  fi
}

status() {
  local vol="--" muted="no"
  if have wpctl; then
    local out
    out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || true)
    vol=$(printf '%s\n' "$out" | awk '{ if ($2 != "") printf "%d", ($2 * 100); else print "--" }')
    if printf '%s\n' "$out" | grep -q '\[MUTED\]'; then muted="yes"; fi
  elif have pamixer; then
    vol=$(pamixer --get-volume 2>/dev/null || echo "--")
    local m
    m=$(pamixer --get-mute 2>/dev/null || echo "false")
    [ "$m" = "true" ] && muted="yes" || muted="no"
  elif have pactl; then
    vol=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | awk -F'/' 'NR==1{gsub(/%| /,"",$2); print $2; exit}')
    [ -n "${vol:-}" ] || vol="--"
    local m
    m=$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | awk '{print $2; exit}')
    [ "$m" = "yes" ] && muted="yes" || muted="no"
  fi

  if [ "$muted" = "yes" ]; then
    printf 'VOL MUTE\n'
  else
    printf 'VOL %s%%\n' "$vol"
  fi
}

case "${1:-status}" in
  up) vol_up ;;
  down) vol_down ;;
  mute) vol_mute ;;
  mic-mute) mic_mute ;;
  status) status ;;
  *) status ;;
esac
