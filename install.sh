#!/usr/bin/env bash
set -Eeuo pipefail
REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${HOME}/.config"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="${HOME}/.local/share/hypr-simple-backup/${STAMP}"
DRY_RUN=0
SKIP_PACKAGES=0
YES=0
usage() { printf '%s\n' 'Usage: ./install.sh [--dry-run] [--skip-packages] [--yes] [--help]'; }
while (($#)); do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --skip-packages) SKIP_PACKAGES=1 ;;
    --yes) YES=1 ;;
    --help) usage; exit 0 ;;
    *) printf 'Unknown option: %s\n' "$1" >&2; usage; exit 2 ;;
  esac
  shift
done
if [[ $EUID -eq 0 ]]; then echo "Run as your normal user, not with sudo." >&2; exit 1; fi
command -v pacman >/dev/null 2>&1 || { echo "Arch Linux or an Arch-based system with pacman is required." >&2; exit 1; }
PACKAGES=(hyprland waybar wofi kitty thunar swaync hyprlock hypridle hyprpaper xdg-desktop-portal xdg-desktop-portal-hyprland polkit-gnome network-manager-applet pavucontrol wireplumber pipewire pipewire-pulse brightnessctl playerctl grim slurp wl-clipboard ttf-jetbrains-mono-nerd ttf-font-awesome)
if [[ $SKIP_PACKAGES -eq 0 ]]; then
  if [[ $YES -eq 0 && $DRY_RUN -eq 0 ]]; then
    printf 'Packages to install:\n'; printf '  %s\n' "${PACKAGES[@]}"
    read -r -p "Continue? [y/N] " answer
    [[ "$answer" =~ ^([yY]|[yY][eE][sS])$ ]] || { echo "Cancelled."; exit 0; }
  fi
  if [[ $DRY_RUN -eq 1 ]]; then printf '[dry-run] sudo pacman -S --needed %s\n' "${PACKAGES[*]}"; else sudo pacman -S --needed "${PACKAGES[@]}"; fi
fi
install_file() {
  local source="$1" target="$2" rel mode
  rel="${target#"$CONFIG_DIR"/}"
  if [[ -e "$target" ]]; then
    if [[ $DRY_RUN -eq 1 ]]; then printf '[dry-run] backup %s\n' "$target"; else mkdir -p "$BACKUP/$(dirname "$rel")"; cp -a "$target" "$BACKUP/$rel"; fi
  fi
  if [[ $DRY_RUN -eq 1 ]]; then printf '[dry-run] install %s -> %s\n' "$source" "$target"; else mkdir -p "$(dirname "$target")"; mode=0644; [[ "$source" == *.sh ]] && mode=0755; install -m "$mode" "$source" "$target"; fi
}
while IFS= read -r -d '' source; do
  relative="${source#"$REPO_DIR/config/"}"
  install_file "$source" "$CONFIG_DIR/$relative"
done < <(find "$REPO_DIR/config" -type f -print0 | sort -z)
if [[ $DRY_RUN -eq 1 ]]; then
  printf '[dry-run] install wallpaper and custom icon set\n'
else
  install -d "$HOME/.local/share/backgrounds" "$HOME/.local/share/icons/hypr-simple"
  install -m 0644 "$REPO_DIR/assets/wallpaper.svg" "$HOME/.local/share/backgrounds/hypr-simple.svg"
  cp -a "$REPO_DIR/assets/icons/." "$HOME/.local/share/icons/hypr-simple/"
  echo "Installation complete."
  echo "Backup: $BACKUP"
  echo "Wallpaper: $HOME/.local/share/backgrounds/hypr-simple.svg"
  echo "Custom icons: $HOME/.local/share/icons/hypr-simple/"
  echo "Log out and select Hyprland in your display manager, or start it with: Hyprland"
fi
if [[ $DRY_RUN -eq 1 ]]; then echo "Dry run complete. No changes were made."; fi
