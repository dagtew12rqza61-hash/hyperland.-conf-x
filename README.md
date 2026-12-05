# HYPR SIMPLE — RED GRAPHITE

[Русский](README.ru.md) · [Українська](README.uk.md) · [English](README.en.md)

A clean, lightweight Hyprland desktop for Arch Linux and Arch-based distributions. Graphite surfaces, restrained red accents, original icons and a consistent interface.

## Preview

![HYPR SIMPLE desktop preview](assets/preview.svg)

## Features

- Custom 1920×1080 wallpaper and matching SVG icons
- Compact Waybar top panel and a separate bottom dock with running-window indicators
- Wofi launcher and SwayNotificationCenter
- Hyprland animations, rounded corners, subtle blur and red focus borders
- US/RU/UK keyboard layouts with Alt+Shift switching
- Russian, Ukrainian and English interface
- Installer with timestamped backups, exclusive lock, validation, dry-run and deployment rollback
- No AUR packages and no automatic full system upgrade

## Install

Run as your normal user, never with sudo:

```bash
git clone https://github.com/dagtew12rqza61-hash/hyperland.-conf-x.git
cd hyperland.-conf-x
./install.sh --lang en
```

Choose a language with `./install.sh --lang ru|uk|en|auto`. Change it later with `hypr-simple-set-language ru|uk|en|auto`.

Run `./install.sh --dry-run` to validate without changing the system. Use `./install.sh --skip-packages` to deploy configuration only, or `./install.sh --yes` for non-interactive package installation.

## Maintenance

Run `hypr-simple-doctor` inside the installed system. Backups are stored in `~/.local/share/hypr-simple-backup/`. The installer never removes user backups or rewrites Git history.

## License

MIT
