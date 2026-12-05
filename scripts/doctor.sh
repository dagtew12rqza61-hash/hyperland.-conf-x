#!/usr/bin/env bash
set -uo pipefail
C="${1:-$HOME/.config}"
fail=0
warn=0
ok() { printf '[ OK ] %s\n' "$1"; }
bad() { printf '[FAIL] %s\n' "$1"; fail=1; }
note() { printf '[WARN] %s\n' "$1"; warn=1; }
for cmd in Hyprland waybar wofi kitty swaync hyprpaper hyprlock hypridle python3 rsvg-convert; do
  if command -v "$cmd" >/dev/null 2>&1; then ok "command: $cmd"; else bad "missing command: $cmd"; fi
done
for f in hypr/hyprland.conf hypr/hyprpaper.conf hypr/hyprlock.conf hypr/hypridle.conf waybar/config swaync/config.json; do
  if [[ -s "$C/$f" ]]; then ok "config: $f"; else bad "missing or empty: $C/$f"; fi
done
if command -v python3 >/dev/null 2>&1; then
  for f in "$C/waybar/config" "$C/swaync/config.json"; do
    if [[ -s "$f" ]] && python3 -m json.tool "$f" >/dev/null 2>&1; then ok "valid JSON: $f"; else bad "invalid JSON: $f"; fi
  done
fi
if [[ -s "$HOME/.local/share/backgrounds/hypr-simple.png" ]]; then ok "wallpaper installed"; else note "wallpaper not found"; fi
if [[ -x "$HOME/.local/bin/hypr-simple-set-language" ]]; then ok "language switcher installed"; else note "language switcher not installed"; fi
if command -v hyprctl >/dev/null 2>&1 && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
  errors="$(hyprctl configerrors 2>&1)"
  if [[ -z "$errors" || "$errors" == "[]" ]]; then ok "Hyprland reports no config errors"; else printf '%s\n' "$errors"; bad "Hyprland config errors"; fi
else
  note "Hyprland runtime check skipped (run this inside a Hyprland session)"
fi
printf '\nSummary: %s failure(s), %s warning(s).\n' "$fail" "$warn"
(( fail == 0 ))
