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
TMP_FILES=()
STAGE_DIRS=()
TRANSACTION_TARGETS=()
TRANSACTION_BACKUPS=()
usage() { printf '%s\n' "Usage: ./install.sh [--lang auto|ru|uk|en] [--dry-run] [--skip-packages] [--yes] [--help]"; }
cleanup() { local f; for f in "${TMP_FILES[@]}"; do [[ -n "$f" ]] && rm -f -- "$f"; done; for f in "${STAGE_DIRS[@]}"; do [[ -n "$f" ]] && rm -rf -- "$f"; done; }
track_target() { TRANSACTION_TARGETS+=("$1"); TRANSACTION_BACKUPS+=("$2"); }
rollback() {
  local status="${1:-1}" i target backup
  set +e
  for ((i=${#TRANSACTION_TARGETS[@]}-1; i>=0; i--)); do
    target="${TRANSACTION_TARGETS[$i]}"; backup="${TRANSACTION_BACKUPS[$i]}"
    rm -rf -- "$target"
    if [[ -e "$backup" || -L "$backup" ]]; then mkdir -p "$(dirname "$target")"; cp -a -- "$backup" "$target"; fi
  done
  printf 'Installation failed; rollback attempted. Backup: %s\\n' "$BACKUP" >&2
  exit "$status"
}
on_error() { local status=$?; if (("${#TRANSACTION_TARGETS[@]}")); then rollback "$status"; fi; exit "$status"; }
trap cleanup EXIT
trap on_error ERR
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
mkdir -p "$HOME/.cache"
exec 9>"$HOME/.cache/hypr-simple-install.lock"
flock -n 9 || { echo "Another HYPR SIMPLE installation is already running." >&2; exit 1; }
command -v pacman >/dev/null 2>&1 || { echo "Arch Linux or an Arch-based system with pacman is required." >&2; exit 1; }
[[ -d "$ROOT/config" && -d "$ROOT/assets/icons" && -f "$ROOT/assets/wallpaper.svg" && -f "$ROOT/scripts/set-language.sh" ]] || { echo "Project files are incomplete. Re-clone the repository." >&2; exit 1; }
bash -n "$ROOT/scripts/set-language.sh"
while IFS= read -r -d "" file; do bash -n "$file"; done < <(find "$ROOT/config" -type f -name '*.sh' -print0)
if command -v python3 >/dev/null 2>&1; then
  while IFS= read -r -d "" file; do python3 -m json.tool "$file" >/dev/null || { echo "Invalid JSON: $file" >&2; exit 1; }; done < <(find "$ROOT/config" -type f -name '*.json' -print0)
elif [[ $SKIP_PACKAGES -eq 1 && $DRY_RUN -eq 0 ]]; then
  echo "python3 is required with --skip-packages." >&2
  exit 1
fi
PACKAGES=(hyprland waybar wofi kitty thunar swaync hyprlock hypridle hyprpaper xdg-desktop-portal xdg-desktop-portal-hyprland polkit-gnome network-manager-applet pavucontrol wireplumber pipewire pipewire-pulse brightnessctl playerctl grim slurp wl-clipboard python librsvg ttf-jetbrains-mono-nerd ttf-font-awesome papirus-icon-theme util-linux zenity gtk3 libnotify)
if [[ $SKIP_PACKAGES -eq 0 ]]; then
  if [[ $YES -eq 0 && $DRY_RUN -eq 0 ]]; then
    printf "Packages to install:\n"; printf "  %s\n" "${PACKAGES[@]}"
    read -r -p "Continue? [y/N] " answer
    [[ "$answer" =~ ^([yY]|[yY][eE][sS])$ ]] || { echo "Cancelled."; exit 0; }
  fi
  if [[ $DRY_RUN -eq 1 ]]; then printf "[dry-run] sudo pacman -S --needed %s\n" "${PACKAGES[*]}"; else sudo pacman -S --needed "${PACKAGES[@]}"; fi
fi
if [[ $DRY_RUN -eq 1 ]]; then
  printf "[dry-run] validated shell and JSON files; would back up existing configs and install assets.\n"
  exit 0
fi
for cmd in python3 rsvg-convert; do command -v "$cmd" >/dev/null 2>&1 || { printf "Required command is missing: %s\n" "$cmd" >&2; exit 1; }; done
backup_if_needed() {
  local src="$1" dst="$2" rel="$3"
  [[ -e "$dst" || -L "$dst" ]] || return 0
  if [[ -f "$dst" && -f "$src" && ! -L "$dst" ]] && cmp -s "$src" "$dst"; then return 1; fi
  mkdir -p "$BACKUP/$(dirname "$rel")"
  cp -a -- "$dst" "$BACKUP/$rel"
  return 0
}
install_config() {
  local src="$1" dst="$2" rel mode tmp
  rel="${dst#"$CONFIG_DIR"/}"
  if backup_if_needed "$src" "$dst" "$rel"; then
    track_target "$dst" "$BACKUP/$rel"
    mkdir -p "$(dirname "$dst")"
    mode=0644
    [[ "$src" == *.sh ]] && mode=0755
    tmp="$(mktemp "$(dirname "$dst")/.hypr-simple.XXXXXX")"
    TMP_FILES+=("$tmp")
    install -m "$mode" "$src" "$tmp"
    mv -f -- "$tmp" "$dst"
  else
    printf "[skip] unchanged %s\n" "$dst"
  fi
}
HYPR_VERSION_LINE="$(Hyprland --version 2>/dev/null || hyprctl version 2>/dev/null || true)"
HYPR_VERSION="$(grep -oE '[0-9]+\.[0-9]+\.[0-9]+' <<< "$HYPR_VERSION_LINE" | head -n1)"
[[ -n "$HYPR_VERSION" ]] || { echo "Cannot detect installed Hyprland version." >&2; exit 1; }
HYPR_CONFIG_NAME="$("$ROOT/scripts/select-hypr-config.sh" "$HYPR_VERSION")"
printf 'Detected Hyprland %s; installing %s.\n' "$HYPR_VERSION" "$HYPR_CONFIG_NAME"
while IFS= read -r -d "" src; do
  rel="${src#"$ROOT/config/"}"
  [[ "$rel" == "hypr/hyprland.conf" || "$rel" == "hypr/hyprland.lua" ]] && continue
  install_config "$src" "$CONFIG_DIR/$rel"
done < <(find "$ROOT/config" -type f -print0 | sort -z)
install_config "$ROOT/config/hypr/$HYPR_CONFIG_NAME" "$CONFIG_DIR/hypr/$HYPR_CONFIG_NAME"
mkdir -p "$WALL_DIR" "$(dirname "$ICON_DIR")" "$HOME/.local/bin"
wall_tmp="$(mktemp "$WALL_DIR/.hypr-simple.XXXXXX.png")"
TMP_FILES+=("$wall_tmp")
rsvg-convert -w 1920 -h 1080 "$ROOT/assets/wallpaper.svg" -o "$wall_tmp"
if [[ -e "$WALL_DIR/hypr-simple.png" || -L "$WALL_DIR/hypr-simple.png" ]]; then
  mkdir -p "$BACKUP/backgrounds"
  cp -a -- "$WALL_DIR/hypr-simple.png" "$BACKUP/backgrounds/"
fi
track_target "$WALL_DIR/hypr-simple.png" "$BACKUP/backgrounds/hypr-simple.png"
mv -f -- "$wall_tmp" "$WALL_DIR/hypr-simple.png"
while IFS= read -r -d "" wallpaper; do
  name="$(basename "${wallpaper%.svg}")"
  target="$WALL_DIR/hypr-simple-$name.png"
  tmp="$(mktemp "$WALL_DIR/.hypr-simple-extra.XXXXXX.png")"
  TMP_FILES+=("$tmp")
  rsvg-convert -w 1600 -h 900 "$wallpaper" -o "$tmp"
  if [[ -e "$target" || -L "$target" ]]; then
    mkdir -p "$BACKUP/backgrounds"
    cp -a -- "$target" "$BACKUP/backgrounds/"
  fi
  track_target "$target" "$BACKUP/backgrounds/$(basename "$target")"
  mv -f -- "$tmp" "$target"
done < <(find "$ROOT/assets/wallpapers" -maxdepth 1 -type f -name '*.svg' -print0 2>/dev/null | sort -z)
icon_stage="${ICON_DIR}.new.${BASHPID}"
icon_old="${ICON_DIR}.old.${BASHPID}"
STAGE_DIRS+=("$icon_stage" "$icon_old")
mkdir -p "$icon_stage"
cp -a "$ROOT/assets/icons/." "$icon_stage/"
if [[ -e "$ICON_DIR" || -L "$ICON_DIR" ]]; then
  mkdir -p "$BACKUP/icons"
  cp -a -- "$ICON_DIR" "$BACKUP/icons/"
  track_target "$ICON_DIR" "$BACKUP/icons/$(basename "$ICON_DIR")"
  mv -- "$ICON_DIR" "$icon_old"
  if ! mv -T -- "$icon_stage" "$ICON_DIR"; then
    mv -- "$icon_old" "$ICON_DIR"
    echo "Icon deployment failed; rolling back deployment." >&2
    rollback 1
  fi
  rm -rf -- "$icon_old"
else
  track_target "$ICON_DIR" "$BACKUP/icons/$(basename "$ICON_DIR")"
  mv -T -- "$icon_stage" "$ICON_DIR"
fi
if [[ -f "$WALL_DIR/hypr-simple.svg" ]]; then
  mkdir -p "$BACKUP/backgrounds"
  cp -a "$WALL_DIR/hypr-simple.svg" "$BACKUP/backgrounds/"
  track_target "$WALL_DIR/hypr-simple.svg" "$BACKUP/backgrounds/hypr-simple.svg"
  rm -f "$WALL_DIR/hypr-simple.svg"
fi
if [[ -f "$CONFIG_DIR/hypr/set-wallpaper.sh" ]]; then
  mkdir -p "$BACKUP/hypr"
  cp -a "$CONFIG_DIR/hypr/set-wallpaper.sh" "$BACKUP/hypr/"
  track_target "$CONFIG_DIR/hypr/set-wallpaper.sh" "$BACKUP/hypr/set-wallpaper.sh"
  rm -f "$CONFIG_DIR/hypr/set-wallpaper.sh"
fi
mkdir -p "$BACKUP/bin" "$BACKUP/state"
for helper in hypr-simple-set-language hypr-simple-doctor hypr-simple-calendar hypr-simple-window-menu hypr-simple-app-menu hypr-simple-wallpaper; do
  target="$HOME/.local/bin/$helper"
  if [[ -e "$target" || -L "$target" ]]; then cp -a -- "$target" "$BACKUP/bin/$helper"; fi
  track_target "$target" "$BACKUP/bin/$helper"
done
lang_state="$HOME/.config/hypr-simple/language"
if [[ -e "$lang_state" || -L "$lang_state" ]]; then cp -a -- "$lang_state" "$BACKUP/state/language"; fi
track_target "$lang_state" "$BACKUP/state/language"
install -m 0755 "$ROOT/scripts/set-language.sh" "$HOME/.local/bin/hypr-simple-set-language"
install -m 0755 "$ROOT/scripts/doctor.sh" "$HOME/.local/bin/hypr-simple-doctor"
install -m 0755 "$ROOT/scripts/show-calendar.sh" "$HOME/.local/bin/hypr-simple-calendar"
install -m 0755 "$ROOT/scripts/dock-window-menu.sh" "$HOME/.local/bin/hypr-simple-window-menu"
install -m 0755 "$ROOT/scripts/toggle-app-menu.sh" "$HOME/.local/bin/hypr-simple-app-menu"
install -m 0755 "$ROOT/scripts/select-wallpaper.sh" "$HOME/.local/bin/hypr-simple-wallpaper"
if [[ -f "$ROOT/assets/wallpapers/mazda-3-tcr-1600x900.webp" ]]; then
  target="$WALL_DIR/mazda-3-tcr-1600x900.webp"
  if [[ -e "$target" || -L "$target" ]]; then
    mkdir -p "$BACKUP/backgrounds"
    cp -a -- "$target" "$BACKUP/backgrounds/"
  fi
  track_target "$target" "$BACKUP/backgrounds/$(basename "$target")"
  install -m 0644 "$ROOT/assets/wallpapers/mazda-3-tcr-1600x900.webp" "$target"
fi
"$HOME/.local/bin/hypr-simple-set-language" "$LANGUAGE" "$CONFIG_DIR"
echo "Installation complete."
echo "Backup: $BACKUP"
echo "Wallpaper: $WALL_DIR/hypr-simple.png"
echo "Icons: $ICON_DIR"
echo "Hyprland config: $CONFIG_DIR/hypr/$HYPR_CONFIG_NAME"
echo "Diagnostics: $HOME/.local/bin/hypr-simple-doctor"
echo "Log out and select Hyprland, or start it with: Hyprland"
