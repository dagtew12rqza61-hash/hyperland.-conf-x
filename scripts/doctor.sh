#!/usr/bin/env bash
set -uo pipefail
C="${1:-$HOME/.config}"
fail=0
warn=0
ok() { printf '[ OK ] %s\n' "$1"; }
bad() { printf '[FAIL] %s\n' "$1"; fail=1; }
note() { printf '[WARN] %s\n' "$1"; warn=1; }
for cmd in Hyprland waybar wofi kitty swaync hyprpaper hyprlock hypridle python3 rsvg-convert cal; do
  if command -v "$cmd" >/dev/null 2>&1; then ok "command: $cmd"; else bad "missing command: $cmd"; fi
done
if command -v Hyprland >/dev/null 2>&1; then
  version_line="$(Hyprland --version 2>/dev/null || true)"
  version="$(grep -oE '[0-9]+\.[0-9]+\.[0-9]+' <<< "$version_line" | head -n1)"
  if [[ "$version" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)$ ]]; then
    major="${BASH_REMATCH[1]}"; minor="${BASH_REMATCH[2]}"
    if (( major > 0 || minor >= 55 )); then selected="hyprland.lua"; else selected="hyprland.conf"; fi
    if [[ -s "$C/hypr/$selected" ]]; then ok "version $version uses $selected"; else bad "version $version requires $C/hypr/$selected"; fi
  else
    note "cannot parse Hyprland version"
  fi
fi
for f in hypr/hyprpaper.conf hypr/hyprlock.conf hypr/hypridle.conf waybar/config waybar/dock.json swaync/config.json; do
  if [[ -s "$C/$f" ]]; then ok "config: $f"; else bad "missing or empty: $C/$f"; fi
done
if command -v python3 >/dev/null 2>&1; then
  for f in "$C/waybar/config" "$C/waybar/dock.json" "$C/swaync/config.json"; do
    if [[ -s "$f" ]] && python3 -m json.tool "$f" >/dev/null 2>&1; then ok "valid JSON: $f"; else bad "invalid JSON: $f"; fi
  done
fi
if [[ -s "$HOME/.local/share/backgrounds/hypr-simple.png" ]]; then ok "wallpaper installed"; else note "wallpaper not found"; fi
for helper in hypr-simple-calendar hypr-simple-window-menu; do
  if [[ -x "$HOME/.local/bin/$helper" ]]; then ok "helper installed: $helper"; else bad "missing helper: $helper"; fi
done
if pacman -Qq papirus-icon-theme >/dev/null 2>&1; then ok "Papirus icon theme installed"; else note "Papirus icon theme missing; application icons may fall back"; fi
if [[ -s "$C/wofi/config" ]] && grep -q '^allow_images=trueif [[ -x "$HOME/.local/bin/hypr-simple-set-language" ]]; then ok "language switcher installed"; else note "language switcher not installed"; fi
if command -v hyprctl >/dev/null 2>&1 && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
  errors="$(hyprctl configerrors 2>&1)"
  if [[ -z "$errors" || "$errors" == "[]" ]]; then ok "Hyprland reports no config errors"; else printf '%s\n' "$errors"; bad "Hyprland config errors"; fi
else
  note "Hyprland runtime check skipped (run this inside a Hyprland session)"
fi
printf '\nSummary: %s failure(s), %s warning(s).\n' "$fail" "$warn"
(( fail == 0 ))
 "$C/wofi/config"; then ok "Wofi application icons enabled"; else bad "Wofi image support is not configured"; fi
if [[ -s "$C/waybar/dock.json" ]] && grep -q '"layer": "overlay"' "$C/waybar/dock.json"; then ok "dock uses overlay layer"; else note "dock overlay layer is not configured"; fi
if [[ -x "$HOME/.local/bin/hypr-simple-set-language" ]]; then ok "language switcher installed"; else note "language switcher not installed"; fi
if command -v hyprctl >/dev/null 2>&1 && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
  errors="$(hyprctl configerrors 2>&1)"
  if [[ -z "$errors" || "$errors" == "[]" ]]; then ok "Hyprland reports no config errors"; else printf '%s\n' "$errors"; bad "Hyprland config errors"; fi
else
  note "Hyprland runtime check skipped (run this inside a Hyprland session)"
fi
printf '\nSummary: %s failure(s), %s warning(s).\n' "$fail" "$warn"
(( fail == 0 ))
