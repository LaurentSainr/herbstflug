#!/usr/bin/env bash
set -eu

CFG="$HOME/.config/herbstluftwm"
STATE="$CFG/state"
THEMES="$CFG/themes"
mkdir -p "$STATE"

MODE_FILE="$STATE/mode"
CURRENT_FILE="$STATE/current"

read_mode() {
  if [ -f "$MODE_FILE" ]; then cat "$MODE_FILE"; else printf 'auto\n'; fi
}

read_current() {
  if [ -f "$CURRENT_FILE" ]; then cat "$CURRENT_FILE"; else printf 'dark\n'; fi
}

write_polybar_colors() {
  cat > "$STATE/polybar-colors.ini" <<EOF
[colors]
bg = ${BAR_BG}
bg-alt = ${BG_ALT}
bg-soft = ${BG_SOFT}
fg = ${BAR_FG}
fg-dim = ${BAR_FG_DIM}
accent = ${BAR_ACCENT}
urgent = ${BAR_URGENT}
border = ${BORDER_INACTIVE}
EOF
}

write_kitty_theme() {
  cat > "$STATE/kitty-theme.conf" <<EOF
foreground ${FG}
background ${BG}
selection_foreground ${BG}
selection_background ${FG_DIM}
cursor ${ACCENT}
cursor_text_color ${BG}
url_color ${ACCENT}
active_border_color ${ACCENT}
inactive_border_color ${BORDER_INACTIVE}
active_tab_foreground ${BG}
active_tab_background ${ACCENT}
inactive_tab_foreground ${FG_DIM}
inactive_tab_background ${BG_ALT}
color0 ${BG_DIM}
color1 ${ACCENT}
color2 #7a8a7a
color3 #a89a7a
color4 #7a8a9a
color5 #9a7a8a
color6 #7a9a9a
color7 ${FG}
color8 ${BG_SOFT}
color9 ${ACCENT_ALT}
color10 #8a9a8a
color11 #b8aa8a
color12 #8a9aaa
color13 #aa8a9a
color14 #8aaaaa
color15 ${FG_DIM}
EOF
}

write_rofi_theme() {
  cat > "$STATE/rofi-theme.rasi" <<EOF
* {
    bg: ${BG}ee;
    bg-alt: ${BG_ALT}f2;
    bg-selected: ${ACCENT}dd;
    fg: ${FG};
    fg-dim: ${FG_DIM};
    fg-selected: ${BG_DIM};
    border-color: ${BORDER_INACTIVE};
    accent: ${ACCENT};
    urgent: ${URGENT};
    background-color: transparent;
    text-color: @fg;
    border: 0;
    margin: 0;
    padding: 0;
    spacing: 0;
}
EOF
}

write_dunst() {
  mkdir -p "$HOME/.config/dunst"
  cat > "$HOME/.config/dunst/dunstrc" <<EOF
[global]
    monitor = 0
    follow = keyboard
    width = (280, 420)
    height = 300
    origin = top-right
    offset = 12x42
    scale = 0
    notification_limit = 8
    progress_bar = true
    progress_bar_height = 8
    progress_bar_frame_width = 1
    progress_bar_min_width = 150
    progress_bar_max_width = 400
    indicate_hidden = yes
    transparency = 0
    separator_height = 2
    padding = 12
    horizontal_padding = 12
    text_icon_padding = 12
    frame_width = 2
    frame_color = "${BORDER_INACTIVE}"
    separator_color = frame
    sort = yes
    font = JetBrains Mono 10
    line_height = 0
    markup = full
    format = "<b>%s</b>\n%b"
    alignment = left
    vertical_alignment = center
    show_age_threshold = 60
    ellipsize = middle
    ignore_newline = no
    stack_duplicates = true
    hide_duplicate_count = false
    show_indicators = yes
    icon_position = left
    min_icon_size = 0
    max_icon_size = 48
    sticky_history = yes
    history_length = 50
    dmenu = /usr/bin/rofi -dmenu -p dunst
    browser = /usr/bin/xdg-open
    always_run_script = true
    title = Dunst
    class = Dunst
    corner_radius = 0
    corners = all
    mouse_left_click = close_current
    mouse_middle_click = do_action, close_current
    mouse_right_click = close_all

[urgency_low]
    background = "${BG_ALT}"
    foreground = "${FG_DIM}"
    frame_color = "${BORDER_INACTIVE}"
    timeout = 4

[urgency_normal]
    background = "${BG}"
    foreground = "${FG}"
    frame_color = "${ACCENT}"
    timeout = 6

[urgency_critical]
    background = "${BG_DIM}"
    foreground = "${FG}"
    frame_color = "${URGENT}"
    timeout = 0
EOF
}

apply_theme() {
  local theme="$1"
  case "$theme" in
    dark|light) ;;
    *) echo "Unknown theme: $theme" >&2; return 1 ;;
  esac

  # shellcheck source=/dev/null
  . "$THEMES/${theme}.env"

  printf '%s\n' "$theme" > "$CURRENT_FILE"
  cp "$THEMES/${theme}.env" "$STATE/current.env"

  write_polybar_colors
  write_kitty_theme
  write_rofi_theme
  write_dunst

  if [ -n "${DISPLAY:-}" ] && command -v herbstclient >/dev/null 2>&1; then
    hc() { herbstclient "$@" >/dev/null 2>&1 || true; }
    hc attr theme.active.color "$BORDER_ACTIVE"
    hc attr theme.normal.color "$BORDER_INACTIVE"
    hc attr theme.urgent.color "$URGENT"
    hc attr theme.active.inner_color "$BG_ALT"
    hc attr theme.normal.inner_color "$BG_DIM"
    hc attr theme.urgent.inner_color "$URGENT"
    hc attr theme.active.outer_color "$BORDER_ACTIVE"
    hc attr theme.normal.outer_color "$BORDER_INACTIVE"
    hc attr theme.floating.active.color "$ACCENT_ALT"
    hc attr theme.floating.normal.color "$BORDER_INACTIVE"
    hc attr theme.floating.urgent.color "$URGENT"
    hc attr theme.background_color "$BG_DIM"
    hc set frame_border_active_color "$ACCENT"
    hc set frame_border_normal_color "$BG_ALT"
    hc set frame_bg_active_color "$BG_SOFT"
    hc set frame_bg_normal_color "$BG_DIM"
  fi

  if [ -n "${DISPLAY:-}" ] && command -v feh >/dev/null 2>&1 && [ -f "$WALLPAPER" ]; then
    feh --no-fehbg --bg-fill "$WALLPAPER" >/dev/null 2>&1 || true
  fi

  if [ -n "${DISPLAY:-}" ]; then
    if pgrep -x dunst >/dev/null 2>&1; then
      pkill -x dunst >/dev/null 2>&1 || true
      sleep 0.1
    fi
    if command -v dunst >/dev/null 2>&1; then
      dunst >/dev/null 2>&1 &
      disown >/dev/null 2>&1 || true
    fi

    if command -v polybar-msg >/dev/null 2>&1; then
      polybar-msg cmd quit >/dev/null 2>&1 || true
      sleep 0.2
    fi
    if [ -x "$HOME/.config/polybar/launch.sh" ]; then
      "$HOME/.config/polybar/launch.sh" >/dev/null 2>&1 &
      disown >/dev/null 2>&1 || true
    fi

    if command -v kitty >/dev/null 2>&1; then
      kitty @ set-colors --all --configured "$STATE/kitty-theme.conf" >/dev/null 2>&1 || true
    fi
  fi
}

set_mode() {
  local mode="$1"
  case "$mode" in
    dark|light|auto) printf '%s\n' "$mode" > "$MODE_FILE" ;;
    *) echo "Unknown mode: $mode" >&2; return 1 ;;
  esac
}

case "${1:-}" in
  apply)
    apply_theme "${2:-dark}"
    ;;
  set)
    mode="${2:-auto}"
    set_mode "$mode"
    case "$mode" in
      dark|light) apply_theme "$mode" ;;
      auto) "$CFG/scripts/theme-sync.sh" once ;;
    esac
    ;;
  mode)
    read_mode
    ;;
  current)
    read_current
    ;;
  *)
    echo "Usage: $0 {apply|set} {dark|light|auto} | mode | current" >&2
    exit 1
    ;;
esac
