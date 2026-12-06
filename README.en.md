# HYPR SIMPLE — RED GRAPHITE

A lightweight Hyprland desktop for Arch Linux and compatible systems.

## Features

- Red graphite theme, custom wallpaper and SVG icons.
- Top Waybar and bottom dock with running-window indicators.
- Application icons in Wofi and the dock using Papirus-Dark.
- Dock task click activates; middle click closes; right click minimizes/restores.
- Dedicated “⋯” button captures the active window before opening its menu and offers: floating mode, fullscreen, pin, move to workspace, and close that exact window.
- Clicking the clock opens a dark Adwaita Zenity calendar with Russian labels and month navigation. Russian month and weekday names use a generated user-local `ru_RU.UTF-8` locale when the system locale is missing.
- Three additional automotive wallpapers rendered at 1600×900.
- Wofi, SwayNC, animations, rounded corners and red active-window borders.
- US/RU/UA layouts with Alt+Shift switching. Shortcuts: Super+M opens active-window actions; Super+Shift+C opens the calendar.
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

Update an existing checkout:

```bash
git pull --ff-only origin main
./install.sh --lang en
```

Preview without changes: `./install.sh --dry-run`.
Skip package installation: `./install.sh --skip-packages` (dependencies including Zenity must already be installed).
Diagnostics: `~/.local/bin/hypr-simple-doctor`.

Extra wallpapers are installed in `~/.local/share/backgrounds/` with the `hypr-simple-` prefix. The primary wallpaper is kept unchanged.

Log out and back into Hyprland after installation.

## License

MIT
