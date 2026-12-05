# HYPR SIMPLE — RED GRAPHITE

A lightweight, polished Hyprland desktop for Arch Linux and compatible systems.

## Features
- Red graphite theme, custom wallpaper and original SVG icons.
- Waybar top panel, a bottom dock with running-window indicators, Wofi launcher and SwayNC notification center.
- Animations, rounded corners, subtle blur and red active-window borders.
- Russian, Ukrainian and English interface.
- Installer with timestamped backups, an exclusive lock, validation, dry-run and rollback on deployment errors.

## Install
Run as your normal user, never with sudo:

```bash
git clone https://github.com/dagtew12rqza61-hash/hyperland.-conf-x.git
cd hyperland.-conf-x
./install.sh --lang en
```

Change language: `hypr-simple-set-language en`, `hypr-simple-set-language ru`, `hypr-simple-set-language uk` or `hypr-simple-set-language auto`.

Preview changes with `./install.sh --dry-run`; skip packages with `./install.sh --skip-packages`.

## Shortcuts
- Super+Enter — terminal; Super+E — files; Super+D — app launcher.
- Super+Q — close window; Super+L — lock.
- Super+Shift+S — screenshot; Super+B — notifications.
- Super+Shift+E — power menu.

Backups: `~/.local/share/hypr-simple-backup/`.

## License
MIT
