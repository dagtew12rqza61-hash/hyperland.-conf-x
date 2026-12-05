# HYPR SIMPLE — RED GRAPHITE

A clean, original Hyprland desktop for Arch Linux. Graphite surfaces, restrained red accents, consistent spacing and a minimal set of useful desktop components.

## Included

- Custom 1920×1080 wallpaper, rendered to PNG during installation
- Original matching SVG brand and application icons
- Compact Waybar with app launcher, terminal, file manager, screenshot, workspaces, clock and status controls
- Matching Wofi launcher and SwayNotificationCenter
- Hyprland animations, rounded corners, subtle blur and red focus borders
- US/RU keyboard layouts with Alt+Shift switching
- Hyprpaper configuration using the current wallpaper block syntax

## Install

Run as your normal user, not with sudo:

```bash
git clone https://github.com/dagtew12rqza61-hash/hyperland.-conf-x.git
cd hyperland.-conf-x
chmod +x install.sh
./install.sh
```

Preview changes:

```bash
./install.sh --dry-run
```

Install configuration and assets without installing packages:

```bash
./install.sh --skip-packages
```

Non-interactive package installation:

```bash
./install.sh --yes
```

## Shortcuts

| Shortcut | Action |
|---|---|
| Super + Enter | Terminal |
| Super + E | File manager |
| Super + D | App launcher |
| Super + Q | Close window |
| Super + V | Toggle floating |
| Super + F | Fullscreen |
| Super + L | Lock screen |
| Super + Shift + S | Screenshot to clipboard |
| Super + B | Notification center |
| Super + Shift + E | Power menu |
| Super + 1…0 | Switch workspace |
| Super + Shift + 1…0 | Move window to workspace |

## Safety and maintenance

- Existing configuration files are backed up before replacement.
- Existing wallpaper and custom icon directory are backed up too.
- Identical configuration files are left untouched.
- Obsolete project wallpaper helper is removed after being backed up.
- No AUR packages and no automatic full system upgrade.
- Backups: `~/.local/share/hypr-simple-backup/`.
- Wallpaper: `~/.local/share/backgrounds/hypr-simple.png`.
- SVG source assets: `assets/`.
- Review `install.sh` and run `--dry-run` before installation.

## License

MIT
