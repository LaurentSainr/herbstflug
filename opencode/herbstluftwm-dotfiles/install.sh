#!/usr/bin/env bash
set -eu

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"

backup_if_exists() {
  local target="$1"
  if [ -e "$target" ] || [ -L "$target" ]; then
    mv "$target" "${target}.bak.${TS}"
    printf 'Backup: %s -> %s\n' "$target" "${target}.bak.${TS}"
  fi
}

install_dir() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  backup_if_exists "$dst"
  cp -r "$src" "$dst"
  printf 'Installed: %s\n' "$dst"
}

printf 'Installing herbstluftwm dotfiles...\n\n'

install_dir "$SRC/home/.config/herbstluftwm" "$HOME/.config/herbstluftwm"
install_dir "$SRC/home/.config/polybar" "$HOME/.config/polybar"
install_dir "$SRC/home/.config/picom" "$HOME/.config/picom"
install_dir "$SRC/home/.config/rofi" "$HOME/.config/rofi"
install_dir "$SRC/home/.config/dunst" "$HOME/.config/dunst"
install_dir "$SRC/home/.config/kitty" "$HOME/.config/kitty"

chmod +x "$HOME/.config/herbstluftwm/autostart"
chmod +x "$HOME/.config/herbstluftwm/scripts/"*.sh
chmod +x "$HOME/.config/herbstluftwm/scripts/sun-times.py"
chmod +x "$HOME/.config/polybar/launch.sh"

mkdir -p "$HOME/.config/herbstluftwm/state"
mkdir -p "$HOME/.config/herbstluftwm/wallpapers"
if [ ! -f "$HOME/.config/herbstluftwm/state/mode" ]; then
  printf 'auto\n' > "$HOME/.config/herbstluftwm/state/mode"
fi

# Generate initial theme/state files (safe outside X11; display actions are guarded).
"$HOME/.config/herbstluftwm/scripts/theme.sh" apply dark >/dev/null 2>&1 || true

printf '\nDone.\n'
printf 'Place wallpapers:\n'
printf '  %s\n' "$HOME/.config/herbstluftwm/wallpapers/concorde-dark.jpg"
printf '  %s\n' "$HOME/.config/herbstluftwm/wallpapers/concorde-light.jpg"
printf '\nStart an X11 herbstluftwm session after installing dependencies.\n'
