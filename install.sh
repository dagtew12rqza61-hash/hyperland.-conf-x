#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"
STAMP="$(date +%Y%m%d-%H%M%S-%N)"
BACKUP="$HOME/.local/share/hypr-simple-backup/$STAMP"
WALL_DIR="$HOME/.local/share/backgrounds"
ICON_DIR="$HOME/.local/share/icons/hypr-simple"
DRY_RUN=0
SKIP_PACKAGES=0
YES=0
LANGUAGE=auto
usage() { printf "%s\n" "Usage: ./install.sh [--lang auto|ru|uk|en] [--dry-run] [--skip-packages] [--yes] [--help]"; }
while (($#)); do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --skip-packages) SKIP_PACKAGES=1 ;;
    --yes) YES=1 ;;
    --lang) shift; [[ $# -gt 0 ]] || { echo "Missing language: ru, uk, en or auto." >&2; exit 2; }; LANGUAGE="$1"; [[ "$LANGUAGE" =~ ^(auto|ru|uk|en)$ ]] || { echo "Unsupported language: $LANGUAGE" >&2; exit 2; } ;;
    --help) usage; exit 0 ;;
    *) printf "Unknown option: %s\n" "$1" >&2; usage; exit 2 ;;
  esac
  shift
done
[[ $EUID -ne 0 ]] || { echo "Run as your normal user, not with sudo." >&2; exit 1; }
command -v pacman >/dev/null 2>&1 || { echo "Arch Linux or an Arch-based system with pacman is required." >&2; exit 1; }
PACKAGES=(hyprland waybar wofi kitty thunar swaync hyprlock hypridle hyprpaper xdg-desktop-portal xdg-desktop-portal-hyprland polkit-gnome network-manager-applet pavucontrol wireplumber pipewire pipewire-pulse brightnessctl playerctl grim slurp wl-clipboard python librsvg ttf-jetbrains-mono-nerd ttf-font-awesome)
if [[ $SKIP_PACKAGES -eq 0 ]]; then
  if [[ $YES -eq 0 && $DRY_RUN -eq 0 ]]; then
    printf "Packages to install:\n"; printf "  %s\n" "${PACKAGES[@]}"
    read -r -p "Continue? [y/N] " answer
    [[ "$answer" =~ ^([yY]|[yY][eE][sS])$ ]] || { echo "Cancelled."; exit 0; }
  fi
  if [[ $DRY_RUN -eq 1 ]]; then printf "[dry-run] sudo pacman -S --needed %s\n" "${PACKAGES[*]}"; else sudo pacman -S --needed "${PACKAGES[@]}"; fi
fi
backup_if_needed() {
  local src="$1" dst="$2" rel="$3"
  [[ -e "$dst" ]] || return 0
  if [[ -f "$dst" && -f "$src" ]] && cmp -s "$src" "$dst"; then return 1; fi
  if [[ $DRY_RUN -eq 1 ]]; then printf "[dry-run] backup %s\n" "$dst"; else mkdir -p "$BACKUP/$(dirname "$rel")"; cp -a "$dst" "$BACKUP/$rel"; fi
  return 0
}
install_config() {
  local src="$1" dst="$2" rel mode
  rel="${dst#"$CONFIG_DIR"/}"
  if backup_if_needed "$src" "$dst" "$rel"; then
    if [[ $DRY_RUN -eq 1 ]]; then printf "[dry-run] install %s -> %s\n" "$src" "$dst"; else mkdir -p "$(dirname "$dst")"; mode=0644; [[ "$src" == *.sh ]] && mode=0755; install -m "$mode" "$src" "$dst"; fi
  else printf "[skip] unchanged %s\n" "$dst"; fi
}
while IFS= read -r -d "" src; do
  rel="${src#"$ROOT/config/"}"
  install_config "$src" "$CONFIG_DIR/$rel"
done < <(find "$ROOT/config" -type f -print0 | sort -z)
if [[ $DRY_RUN -eq 1 ]]; then printf "[dry-run] render wallpaper, back up prior assets and remove obsolete project helper\n"; exit 0; fi
command -v rsvg-convert >/dev/null 2>&1 || { echo "rsvg-convert is missing; install librsvg." >&2; exit 1; }
mkdir -p "$WALL_DIR"
if [[ -e "$WALL_DIR/hypr-simple.png" ]]; then mkdir -p "$BACKUP/backgrounds"; cp -a "$WALL_DIR/hypr-simple.png" "$BACKUP/backgrounds/"; fi
rsvg-convert -w 1920 -h 1080 "$ROOT/assets/wallpaper.svg" -o "$WALL_DIR/hypr-simple.png.tmp"
mv "$WALL_DIR/hypr-simple.png.tmp" "$WALL_DIR/hypr-simple.png"
if [[ -e "$ICON_DIR" ]]; then mkdir -p "$BACKUP/icons"; cp -a "$ICON_DIR" "$BACKUP/icons/"; rm -rf "$ICON_DIR"; fi
mkdir -p "$ICON_DIR"
cp -a "$ROOT/assets/icons/." "$ICON_DIR/"
if [[ -f "$WALL_DIR/hypr-simple.svg" ]]; then mkdir -p "$BACKUP/backgrounds"; cp -a "$WALL_DIR/hypr-simple.svg" "$BACKUP/backgrounds/"; rm -f "$WALL_DIR/hypr-simple.svg"; fi
if [[ -f "$CONFIG_DIR/hypr/set-wallpaper.sh" ]]; then mkdir -p "$BACKUP/hypr"; cp -a "$CONFIG_DIR/hypr/set-wallpaper.sh" "$BACKUP/hypr/"; rm -f "$CONFIG_DIR/hypr/set-wallpaper.sh"; fi
mkdir -p "$HOME/.local/bin"
install -m 0755 "$ROOT/scripts/set-language.sh" "$HOME/.local/bin/hypr-simple-set-language"
"$HOME/.local/bin/hypr-simple-set-language" "$LANGUAGE" "$CONFIG_DIR"
echo "Installation complete."
echo "Backup: $BACKUP"
echo "Wallpaper: $WALL_DIR/hypr-simple.png"
echo "Icons: $ICON_DIR"
echo "Log out and select Hyprland, or start it with: Hyprland"
