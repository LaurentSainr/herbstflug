#!/usr/bin/env bash
# Applies the active theme (light or dark) everywhere:
# herbstluftwm frames, polybar (via env file), dunst, rofi, wallpaper.
set -euo pipefail
HL="$HOME/.config/herbstluftwm"
STATE="$HOME/.local/state/hlwm"
mkdir -p "$STATE"
MODE="$(cat "$STATE/mode" 2>/dev/null || echo auto)"

if [ "$MODE" = auto ]; then
    NOW=$(date +%H:%M)
    # resolved by sync.py normally; fall back to a coarse civil-light window
    if python3 "$HL/themes/sync.py" 2>/dev/null; then :; fi
fi
THEME="$(cat "$STATE/theme" 2>/dev/null || echo dark)"

# --- palettes: gray scales + red only, no pure black/white -------------------
if [ "$THEME" = light ]; then
    HLM_ACTIVE=0xb71c1c        # frame border / active accent red
    HLM_NORMAL=0x9e9e9e
    HLM_BG=0xd6d6d6
    HLM_ACTIVE_IN=0xc62828     # active window border red
    HLM_INNER=0xcfcfcf
    PB_BG=#cccccc; PB_FG=#212121; PB_ACCENT=#b71c1c; PB_MUTE=#6b6b6b
    PB_URG=#8e0000; PB_BORDER=#b71c1c
    DUNST_BG=#e3e3e3; DUNST_FG=#212121; DUNST_FRAME=#b71c1c
    ROFI_BG=#e3e3e3; ROFI_FG=#212121; ROFI_SEL=#b71c1c; ROFI_SELFG=#ececec; ROFI_BORDER=#b71c1c
else
    HLM_ACTIVE=0xe53935
    HLM_NORMAL=0x4a4a4a
    HLM_BG=0x242424
    HLM_ACTIVE_IN=0xe53935
    HLM_INNER=0x2e2e2e
    PB_BG=#1f1f1f; PB_FG=#d4d4d4; PB_ACCENT=#e53935; PB_MUTE=#8a8a8a
    PB_URG=#ff5252; PB_BORDER=#e53935
    DUNST_BG=#242424; DUNST_FG=#d4d4d4; DUNST_FRAME=#e53935
    ROFI_BG=#242424; ROFI_FG=#d4d4d4; ROFI_SEL=#e53935; ROFI_SELFG=#1f1f1f; ROFI_BORDER=#e53935
fi
echo "$THEME" > "$STATE/theme"

# --- herbstluftwm -------------------------------------------------------------
herbstclient set frame_border_active_color   "$HLM_ACTIVE"
herbstclient set frame_border_normal_color   "$HLM_NORMAL"
herbstclient set frame_bg_normal_color       "$HLM_BG"
herbstclient set frame_bg_active_color       "$HLM_INNER"
herbstclient set window_border_active_color  "$HLM_ACTIVE_IN"
herbstclient set window_border_normal_color  "$HLM_NORMAL"
herbstclient set window_border_urgent_color  "$HLM_ACTIVE"

# --- polybar env --------------------------------------------------------------
cat > "$STATE/polybar.env" <<EOF
PB_BG=$PB_BG
PB_FG=$PB_FG
PB_ACCENT=$PB_ACCENT
PB_MUTE=$PB_MUTE
PB_URG=$PB_URG
PB_BORDER=$PB_BORDER
EOF

# --- dunst --------------------------------------------------------------------
mkdir -p "$HOME/.config/dunst"
sed -e "s/@BG@/$DUNST_BG/g" -e "s/@FG@/$DUNST_FG/g" -e "s/@FRAME@/$DUNST_FRAME/g" \
    "$HL/themes/dunstrc.tpl" > "$HOME/.config/dunst/dunstrc"
pkill -x dunst 2>/dev/null; dunst &

# --- rofi ---------------------------------------------------------------------
mkdir -p "$HOME/.config/rofi"
cat > "$HOME/.config/rofi/colors.rasi" <<EOF
* {
    background:     $ROFI_BG;
    foreground:     $ROFI_FG;
    selected:       $ROFI_SEL;
    selected-foreground: $ROFI_SELFG;
    border-color:   $ROFI_BORDER;
}
EOF

# --- bar + wallpaper ----------------------------------------------------------
"$HL/bar.sh"
feh --bg-scale "$HL/wallpapers/concorde-$THEME.jpg" 2>/dev/null || true
