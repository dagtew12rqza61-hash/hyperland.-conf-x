# HYPR SIMPLE — RED GRAPHITE

A lightweight Hyprland desktop for Arch Linux and compatible systems.

## Features

- Red graphite theme, custom wallpaper and SVG icons.
- Top Waybar and bottom dock with running-window indicators.
- Application icons in Wofi and the dock using Papirus-Dark.
- Dock: left click activates, middle click closes, right click opens the action menu.
- Dock actions: floating mode, fullscreen, pin, move to workspaces and close the focused window.
- Clicking the clock opens a compact three-month calendar.
- Three additional automotive wallpapers rendered at 1600×900.
- Wofi, SwayNC, animations, rounded corners and red active-window borders.
- US/RU/UA layouts with Alt+Shift switching.
- RU/UK/EN interface.
- Automatic config format selection based on the installed Hyprland version.
- Timestamped backups, installer lock and rollback on deployment errors.

## Compatibility

- Hyprland 0.55 and newer: native `hyprland.lua`.
- Hyprland older than 0.55: legacy `hyprland.conf`.

Before replacing the active config, the installer backs it up to `~/.local/share/hypr-simple-backup/`. Existing backups are never removed. The inactive config format is left untouched.

## Install

Run as your normal user, never with sudo:

```bash
git clone https://github.com/dagtew12rqza61-hash/hyperland.-conf-x.git
cd hyperland.-conf-x
./install.sh --lang en
```

Preview without changes: `./install.sh --dry-run`.
Skip package installation: `./install.sh --skip-packages`.
Diagnostics: `~/.local/bin/hypr-simple-doctor`.

Extra wallpapers are installed in `~/.local/share/backgrounds/` with the `hypr-simple-` prefix. The primary wallpaper is kept unchanged.

Log out and back into Hyprland after installation to start all desktop components.

## License

MIT
