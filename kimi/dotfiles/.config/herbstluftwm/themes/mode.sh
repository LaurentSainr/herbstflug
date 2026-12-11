#!/usr/bin/env bash
# usage: mode.sh [auto|light|dark]
set -euo pipefail
state="$HOME/.local/state/hlwm"
mkdir -p "$state"
echo "${1:-auto}" > "$state/mode"
exec "$HOME/.config/herbstluftwm/themes/theme.sh"
