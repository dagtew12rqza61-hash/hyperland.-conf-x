# Hypr Simple Environment

A clean, lightweight desktop-style setup for **Arch Linux and Arch-based systems** using the stable Hyprland package from the official repositories.

## Included

- Hyprland compositor with red / graphite theme
- Waybar panel with clickable icon buttons: app menu, terminal, files, browser, appearance settings, screenshot, notifications and power; plus workspaces, clock, network, audio, brightness, battery and tray
- Wofi application launcher
- SwayNotificationCenter notification center and a Wofi power menu
- Hyprlock lock screen and Hypridle idle management
- Hyprpaper wallpaper daemon
- Kitty terminal and Thunar file manager
- Screenshot, clipboard, brightness and media key bindings
- US/RU layouts with Alt+Shift switching

## Install

Run as your normal user, not as root:

```bash
git clone https://github.com/dagtew12rqza61-hash/hyperland.-conf-x.git
cd hyperland.-conf-x
./install.sh
```

Preview first: `./install.sh --dry-run`

Install config files only: `./install.sh --skip-packages`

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
| Super + Shift + S | Screenshot area to clipboard |
| Super + B | Notification center |\n| Super + Shift + E | Power menu |
| Super + 1…0 | Switch workspace |
| Super + Shift + 1…0 | Move window to workspace |

## Notes

- Existing config files are backed up under `~/.local/share/hypr-simple-backup/`.
- Official pacman packages only; no AUR packages and no automatic full system upgrade.
- Review `install.sh` before running. Use `--dry-run` to preview.
- Set your image path in `~/.config/hypr/hyprpaper.conf`.
- Monitor layout is automatic by default. Custom monitor settings can be added to `~/.config/hypr/hyprland.conf`.

## License

MIT
