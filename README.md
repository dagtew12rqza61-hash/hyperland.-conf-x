# HYPR SIMPLE — RED GRAPHITE

[Русский](README.ru.md) · [Українська](README.uk.md) · [English](README.en.md)

A clean, lightweight Hyprland desktop for Arch Linux and Arch-based distributions. Graphite surfaces, restrained red accents, original icons and a consistent interface.

## Preview

![HYPR SIMPLE desktop preview](assets/preview.svg)

## Features

- Custom 1920×1080 wallpaper and matching SVG icons
- Compact Waybar, Wofi launcher and SwayNotificationCenter
- Hyprland animations, rounded corners, subtle blur and red focus borders
- US/RU keyboard layouts with Alt+Shift switching
- One-command language switch: Russian, Ukrainian or English
- Safe installer with timestamped backups, dry-run and package-skip options
- No AUR packages and no automatic full system upgrade

## Install

Run as your normal user, never with sudo:

```bash
git clone https://github.com/dagtew12rqza61-hash/hyperland.-conf-x.git
cd hyperland.-conf-x
./install.sh
```

Choose a language during installation:

```bash
./install.sh --lang ru
./install.sh --lang uk
./install.sh --lang en
./install.sh --lang auto
```

Change it later without reinstalling:

```bash
hypr-simple-set-language ru
hypr-simple-set-language uk
hypr-simple-set-language en
hypr-simple-set-language auto
```

Preview package actions with `./install.sh --dry-run`. Install only configuration and assets with `./install.sh --skip-packages`. Use `./install.sh --yes` for non-interactive package installation.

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

- Existing configuration files and custom assets are backed up before replacement.
- Identical configuration files are left untouched.
- Backups: `~/.local/share/hypr-simple-backup/`.
- Wallpaper: `~/.local/share/backgrounds/hypr-simple.png`.
- Language preference: `~/.config/hypr-simple/language`.
- Review `install.sh` and use `--dry-run` before installation.

## License

MIT
