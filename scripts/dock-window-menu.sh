#!/usr/bin/env bash
set -Eeuo pipefail
command -v wofi >/dev/null 2>&1 || exit 1
choice="$(
  printf '%s\n' \
    "Переключить плавающий режим" \
    "Развернуть / восстановить" \
    "Закрепить окно на рабочих столах" \
    "Переместить окно на рабочий стол 1" \
    "Переместить окно на рабочий стол 2" \
    "Переместить окно на рабочий стол 3" \
    "Переместить окно на рабочий стол 4" \
    "Переместить окно на рабочий стол 5" \
    "Снимок области экрана" \
    "Настройки звука" \
    "Уведомления" \
    "Меню питания" \
    "Закрыть активное окно" |
    wofi --dmenu --prompt "RED GRAPHITE · ДЕЙСТВИЯ" --width 360 --height 480 --location center --no-actions
)"
case "$choice" in
  "Переключить плавающий режим") hyprctl dispatch togglefloating ;;
  "Развернуть / восстановить") hyprctl dispatch fullscreen ;;
  "Закрепить окно на рабочих столах") hyprctl dispatch pin ;;
  "Переместить окно на рабочий стол 1") hyprctl dispatch movetoworkspace 1 ;;
  "Переместить окно на рабочий стол 2") hyprctl dispatch movetoworkspace 2 ;;
  "Переместить окно на рабочий стол 3") hyprctl dispatch movetoworkspace 3 ;;
  "Переместить окно на рабочий стол 4") hyprctl dispatch movetoworkspace 4 ;;
  "Переместить окно на рабочий стол 5") hyprctl dispatch movetoworkspace 5 ;;
  "Снимок области экрана") grim -g "$(slurp)" - | wl-copy ;;
  "Настройки звука") pavucontrol ;;
  "Уведомления") swaync-client -t ;;
  "Меню питания") bash "$HOME/.config/hypr/power-menu.sh" ;;
  "Закрыть активное окно") hyprctl dispatch killactive ;;
esac
