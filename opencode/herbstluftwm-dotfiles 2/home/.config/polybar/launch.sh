#!/usr/bin/env bash
set -eu

# Wait briefly for X/session during startup
for i in 1 2 3 4 5; do
  if [ -n "${DISPLAY:-}" ]; then break; fi
  sleep 0.2
done

if [ -z "${DISPLAY:-}" ]; then
  exit 0
fi

if command -v polybar-msg >/dev/null 2>&1; then
  polybar-msg cmd quit >/dev/null 2>&1 || true
fi
killall -q polybar >/dev/null 2>&1 || true
sleep 0.2

if command -v polybar >/dev/null 2>&1; then
  polybar -q main -c "$HOME/.config/polybar/config.ini" >/tmp/polybar-main.log 2>&1 &
  disown >/dev/null 2>&1 || true
fi
