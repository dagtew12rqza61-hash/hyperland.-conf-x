#!/usr/bin/env bash
set -Eeuo pipefail
command -v wofi >/dev/null 2>&1 || exit 1
choice="$(
  printf '%s\n' \
    "Переключить плавающий режим" \
    "Развернуть / восстановить" \
    "Закрепить на рабочих столах" \
    "Переместить на рабочий стол 1" \
    "Переместить на рабочий стол 2" \
    "Переместить на рабочий стол 3" \
    "Переместить на рабочий стол 4" \
    "Переместить на рабочий стол 5" \
    "Закрыть активное окно" |
    wofi --dmenu --prompt "Окно · действия" --width 340 --height 390 --location center --no-actions
)"
case "$choice" in
  "Переключить плавающий режим") hyprctl dispatch togglefloating ;;
  "Развернуть / восстановить") hyprctl dispatch fullscreen ;;
  "Закрепить на рабочих столах") hyprctl dispatch pin ;;
  "Переместить на рабочий стол 1") hyprctl dispatch movetoworkspace 1 ;;
  "Переместить на рабочий стол 2") hyprctl dispatch movetoworkspace 2 ;;
  "Переместить на рабочий стол 3") hyprctl dispatch movetoworkspace 3 ;;
  "Переместить на рабочий стол 4") hyprctl dispatch movetoworkspace 4 ;;
  "Переместить на рабочий стол 5") hyprctl dispatch movetoworkspace 5 ;;
  "Закрыть активное окно") hyprctl dispatch killactive ;;
esac
