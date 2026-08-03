#!/usr/bin/env bash
# Улучшенный установщик конфигов Hyprland + Waybar + Wofi для Arch-подобных систем.
# Поддерживает dry-run, логирование, атомарные записи и systemd --user юниты.
set -euo pipefail

PROG_NAME="$(basename "$0")"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
DEFAULT_BACKUP_DIR="${HOME}/.config/hypr_backups"
LOG_DIR="${HOME}/.local/share/hypr-install"
LOG_FILE="${LOG_DIR}/install-${TIMESTAMP}.log"
TMPDIR="$(mktemp -d)"
PKGS=(hyprland waybar wofi kitty thunar network-manager-applet pavucontrol brightnessctl grim slurp wl-clipboard xdg-desktop-portal-hyprland ttf-jetbrains-mono-nerd papirus-icon-theme nwg-dock-hyprland)

# Defaults (can be overridden by CLI)
DRY_RUN=0
ASSUME_YES=0
BACKUP_DIR="${DEFAULT_BACKUP_DIR}/${TIMESTAMP}"
SKIP_PKGS=0
ENABLE_SERVICES=0

cleanup() {
  rm -rf "${TMPDIR}"
}
trap cleanup EXIT

log() {
  mkdir -p "$(dirname "$LOG_FILE")"
  echo "[$(date +'%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

usage() {
  cat <<EOF
Usage: $PROG_NAME [options]

Options:
  --help            Show this help
  --dry-run         Do not change anything, only show what would be done
  --yes             Do not prompt (assume yes for prompts)
  --backup-dir DIR  Put backups into DIR (default: ${DEFAULT_BACKUP_DIR}/${TIMESTAMP})
  --skip-pkgs       Do not install packages (only write configs / backups)
  --enable-services Enable and start systemd --user units for waybar and nwg-dock
EOF
}

# Simple CLI parse
while [ $# -gt 0 ]; do
  case "$1" in
    --help) usage; exit 0;;
    --dry-run) DRY_RUN=1; shift;;
    --yes) ASSUME_YES=1; shift;;
    --backup-dir) BACKUP_DIR="$2"; shift 2;;
    --skip-pkgs) SKIP_PKGS=1; shift;;
    --enable-services) ENABLE_SERVICES=1; shift;;
    *)
      echo "Unknown option: $1"
      usage
      exit 1
      ;;
  esac
done

confirm() {
  local msg="${1:-Proceed?}"
  if [ "$ASSUME_YES" -eq 1 ] || [ "$DRY_RUN" -eq 1 ]; then
    return 0
  fi
  while true; do
    read -r -p "${msg} [y/N]: " ans
    case "${ans}" in
      [Yy]|[Yy][Ee][Ss]) return 0;;
      [Nn]|"" ) return 1;;
      *) echo "Please answer y or n.";;
    esac
  done
}

detect_pkg_manager() {
  if command -v pacman >/dev/null 2>&1; then
    echo "pacman"
  elif command -v paru >/dev/null 2>&1; then
    echo "paru"
  elif command -v yay >/dev/null 2>&1; then
    echo "yay"
  else
    echo ""
  fi
}

atomic_write() {
  # $1 = dest path, rest = here-doc content piped
  local dest="$1"
  local tmpf
  tmpf="$(mktemp -p "$TMPDIR" "$(basename "$dest").XXXXXX")"
  mkdir -p "$(dirname "$dest")"
  cat > "$tmpf"
  if [ "$DRY_RUN" -eq 1 ]; then
    log "[dry-run] would write file: $dest"
    rm -f "$tmpf"
  else
    mv "$tmpf" "$dest"
    log "Wrote $dest"
  fi
}

backup_if_exists() {
  local src="$1"
  if [ -e "$src" ]; then
    mkdir -p "$BACKUP_DIR"
    if [ "$DRY_RUN" -eq 1 ]; then
      log "[dry-run] would backup $src -> $BACKUP_DIR/"
    else
      # preserve attributes
      cp -a "$src" "${BACKUP_DIR}/$(basename "$src")_${TIMESTAMP}"
      log "Backed up $src -> ${BACKUP_DIR}/$(basename "$src")_${TIMESTAMP}"
    fi
  fi
}

log "Starting install script (PID $$)"
log "Options: dry-run=${DRY_RUN}, assume-yes=${ASSUME_YES}, skip-pkgs=${SKIP_PKGS}, enable-services=${ENABLE_SERVICES}"
log "Log file: ${LOG_FILE}"

PKG_MGR="$(detect_pkg_manager)"
if [ -z "$PKG_MGR" ] && [ "$SKIP_PKGS" -eq 0 ]; then
  log "No supported package manager found (pacman/paru/yay). Aborting package installation."
  SKIP_PKGS=1
fi
log "Detected package manager: ${PKG_MGR:-none}"

# Backups
log "Creating backups if configs exist..."
for d in hypr waybar wofi; do
  backup_if_exists "${HOME}/.config/${d}"
done

if [ "$DRY_RUN" -eq 0 ]; then
  # Ensure backup dir exists (unless dry-run)
  mkdir -p "$BACKUP_DIR"
fi

# Install packages
if [ "$SKIP_PKGS" -eq 0 ]; then
  if [ "$PKG_MGR" = "pacman" ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
      log "[dry-run] would run: sudo pacman -Syu --noconfirm"
      log "[dry-run] would run: sudo pacman -S --needed --noconfirm \"\${PKGS[@]}\""
    else
      if [ "$ASSUME_YES" -ne 1 ]; then
        if confirm "Perform system update (pacman -Syu) and install packages?"; then
          :
        else
          log "User aborted package installation."
          SKIP_PKGS=1
        fi
      fi
      if [ "$SKIP_PKGS" -eq 0 ]; then
        log "Updating system (pacman -Syu)..."
        sudo pacman -Syu --noconfirm | tee -a "$LOG_FILE"
        log "Installing packages via pacman..."
        sudo pacman -S --needed --noconfirm "${PKGS[@]}" | tee -a "$LOG_FILE"
      fi
    fi
  else
    # paru/yay or other AUR wrapper
    if [ "$DRY_RUN" -eq 1 ]; then
      log "[dry-run] would run: ${PKG_MGR} -S --noconfirm --needed \"\${PKGS[@]}\""
    else
      log "Installing packages via ${PKG_MGR}..."
      "${PKG_MGR}" -S --noconfirm --needed "${PKGS[@]}" | tee -a "$LOG_FILE"
    fi
  fi
else
  log "Skipping package installation (skip flag or no pkg manager)."
fi

# Create config directories
if [ "$DRY_RUN" -eq 1 ]; then
  log "[dry-run] would create dirs: ${HOME}/.config/hypr ${HOME}/.config/waybar ${HOME}/.config/wofi"
else
  mkdir -p "${HOME}/.config/hypr" "${HOME}/.config/waybar" "${HOME}/.config/wofi"
fi

# Write configs atomically
log "Writing configuration files..."
# hyprland.conf
atomic_write "${HOME}/.config/hypr/hyprland.conf" <<'HYPR'
monitor=,preferred,auto,1

exec-once=dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP
exec-once=nm-applet
exec-once=waybar
exec-once=nwg-dock-hyprland

env=XCURSOR_SIZE,24

input {
    kb_layout=us,ru
    kb_options=grp:alt_shift_toggle
    follow_mouse=1
}

general {
    gaps_in=5
    gaps_out=10
    border_size=2
    layout=dwindle
}

decoration {
    rounding=10
    blur {
        enabled=yes
        size=5
        passes=2
    }
}

animations {
    enabled=yes
}

misc {
    disable_hyprland_logo=true
    disable_splash_rendering=true
}

bind=SUPER,Q,exec,kitty
bind=SUPER,E,exec,thunar
bind=SUPER,D,exec,wofi --show drun
bind=SUPER,Return,exec,kitty
HYPR

# waybar config
atomic_write "${HOME}/.config/waybar/config" <<'WAYBAR'
{
"layer":"top",
"position":"bottom",

"modules-left":[
"custom/menu",
"hyprland/workspaces"
],

"modules-center":[
"hyprland/taskbar"
],

"modules-right":[
"tray",
"clock"
],

"custom/menu":{
"format":"",
"on-click":"wofi --show drun"
},

"hyprland/taskbar":{
"icon-size":22,
"show-active-only":false,
"format":"{icon}"
},

"clock":{
"format":"{:%H:%M}"
}

}
WAYBAR

# waybar style
atomic_write "${HOME}/.config/waybar/style.css" <<'WAYBARCSS'
*{
font-family:JetBrainsMono Nerd Font;
font-size:14px;
}

window#waybar{
background:#202020;
color:white;
}

#taskbar button{
padding:4px;
margin:2px;
border-radius:8px;
}

#taskbar button.active{
background:#4c7899;
}

#custom-menu{
padding-left:12px;
padding-right:12px;
font-size:20px;
}

#clock{
padding:0 15px;
}
WAYBARCSS

# wofi style
atomic_write "${HOME}/.config/wofi/style.css" <<'WOFICSS'
window{
background:#202020;
border-radius:12px;
}

#input{
margin:10px;
}

#entry{
padding:8px;
}
WOFICSS

# Optional: systemd --user units
if [ "$ENABLE_SERVICES" -eq 1 ]; then
  if command -v systemctl >/dev/null 2>&1; then
    log "Preparing systemd --user units for waybar and nwg-dock (if installed)..."
    UNIT_DIR="${HOME}/.config/systemd/user"
    if [ "$DRY_RUN" -eq 1 ]; then
      log "[dry-run] would create systemd user unit files in ${UNIT_DIR}"
    else
      mkdir -p "${UNIT_DIR}"
      cat > "${UNIT_DIR}/waybar.service" <<'WS'
[Unit]
Description=Waybar

[Service]
ExecStart=/usr/bin/waybar
Restart=on-failure
Environment=DISPLAY=
Environment=WAYLAND_DISPLAY=

[Install]
WantedBy=default.target
WS
      cat > "${UNIT_DIR}/nwg-dock-hyprland.service" <<'NS'
[Unit]
Description=nwg-dock for Hyprland

[Service]
ExecStart=/usr/bin/nwg-dock-hyprland
Restart=on-failure
Environment=DISPLAY=
Environment=WAYLAND_DISPLAY=

[Install]
WantedBy=default.target
NS
      log "Wrote user units to ${UNIT_DIR}"
      # reload user units and enable/start (if not dry-run)
      log "Reloading systemd --user daemon..."
      systemctl --user daemon-reload || log "systemctl --user daemon-reload failed (maybe not supported)"
      if [ "$DRY_RUN" -eq 0 ]; then
        log "Enabling and starting waybar and nwg-dock-hyprland (user services)..."
        systemctl --user enable --now waybar.service || log "Failed to enable/start waybar.service"
        systemctl --user enable --now nwg-dock-hyprland.service || log "Failed to enable/start nwg-dock-hyprland.service"
      fi
    fi
  else
    log "systemctl not found; skipping user service creation."
  fi
fi

log "All done."
log "Backups (if any) are in: ${BACKUP_DIR}"
if [ "$DRY_RUN" -eq 1 ]; then
  log "This was a dry-run; no changes were made."
else
  cat <<SUMMARY | tee -a "$LOG_FILE"
===============================
Готово.
Перезайдите в сессию Hyprland (или перезапустите Wayland приложения), чтобы изменения вступили в силу.
Backups: ${BACKUP_DIR}
Log: ${LOG_FILE}
===============================
SUMMARY
fi

exit 0
