#!/usr/bin/env bash
set -Eeuo pipefail
WALLPAPER="$HOME/.local/share/backgrounds/hypr-simple.svg"
[[ -r "$WALLPAPER" ]] || exit 0
hyprctl hyprpaper preload "$WALLPAPER" >/dev/null 2>&1 || true
sleep 0.3
while read -r monitor; do
  [[ -n "$monitor" ]] && hyprctl hyprpaper wallpaper "$monitor,$WALLPAPER" >/dev/null 2>&1 || true
done < <(hyprctl monitors | awk '/^Monitor / {print $2}')
