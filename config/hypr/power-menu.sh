#!/usr/bin/env bash
set -euo pipefail
choice="$(printf '  Lock\n  Suspend\n󰍃  Log out\n  Reboot\n  Power off' | wofi --dmenu --prompt 'Power menu' --width 280)"
case "$choice" in
  *Lock*) hyprlock ;;
  *Suspend*) systemctl suspend ;;
  *"Log out"*) hyprctl dispatch exit ;;
  *Reboot*) systemctl reboot ;;
  *"Power off"*) systemctl poweroff ;;
esac
