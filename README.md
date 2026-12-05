# HYPR SIMPLE — RED GRAPHITE

A clean, cohesive Hyprland desktop for Arch Linux. Original visual identity, restrained red accents, graphite surfaces and only practical desktop components. No imported dotfiles or bundled third-party themes.

## Design

- Original dark graphite wallpaper and matching desktop palette
- Custom HYPR SIMPLE mark and a small matching SVG icon set
- Compact Waybar with launcher, terminal, files, screenshot, workspaces, clock, system tray and status controls
- Matching Wofi launcher and SwayNotificationCenter
- Smooth Hyprland borders, blur and restrained animations
- US/RU keyboard layouts with Alt+Shift switching
- Wallpaper is installed locally and applied automatically by Hyprpaper

## Install

Run as your normal user, not with sudo:

```bash
git clone https://github.com/dagtew12rqza61-hash/hyperland.-conf-x.git
cd hyperland.-conf-x
chmod +x install.sh
./install.sh
```

Preview without changing the system:

```bash
./install.sh --dry-run
```

Install only configuration, wallpaper and icons:

```bash
./install.sh --skip-packages
```

## Shortcuts

| Shortcut | Action |
|---|---|
| Super + Enter | Terminal |
| Super + E | File manager |
| Super + D | Application launcher |
| Super + Q | Close window |
| Super + V | Toggle floating |
| Super + F | Fullscreen |
| Super + L | Lock screen |
| Super + Shift + S | Screenshot area to clipboard |
| Super + B | Notification center |
| Super + Shift + E | Power menu |
| Super + 1…0 | Switch workspace |
| Super + Shift + 1…0 | Move window to workspace |

## Safety and customization

- Existing files are backed up under `~/.local/share/hypr-simple-backup/`.
- Only official pacman packages are used. No AUR and no automatic full system upgrade.
- The installer saves a timestamped backup before replacing existing config files.
- Wallpaper: `~/.local/share/backgrounds/hypr-simple.svg`.
- Original SVG assets: `assets/`.
- Review `install.sh` and use `--dry-run` before installation.

## License

MIT
