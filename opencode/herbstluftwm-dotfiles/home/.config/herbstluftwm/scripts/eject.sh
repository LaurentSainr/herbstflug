#!/usr/bin/env bash
set -eu

eject -T 2>/dev/null || eject 2>/dev/null || true

if command -v notify-send >/dev/null 2>&1; then
  notify-send -a "Eject" -u low "Optical drive" "Eject command sent (safe fallback)" || true
fi
