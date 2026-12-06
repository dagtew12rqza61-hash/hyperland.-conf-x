#!/usr/bin/env bash
set -Eeuo pipefail
for cmd in hyprctl wofi python3; do
  command -v "$cmd" >/dev/null 2>&1 || exit 1
done
target="$(hyprctl -j activewindow | python3 -c 'import json,sys; print(json.load(sys.stdin).get("address", ""))')"
if [[ -z "$target" ]]; then
  notify-send "HYPR SIMPLE" "Сначала выберите окно приложения."
  exit 0
fi
choice="$(
  printf '%s\n' \
    "Переключить плавающий режим" \
    "Развернуть / восстановить" \
    "Закрепить окно на всех рабочих столах" \
    "Переместить на рабочий стол 1" \
    "Переместить на рабочий стол 2" \
    "Переместить на рабочий стол 3" \
    "Переместить на рабочий стол 4" \
    "Переместить на рабочий стол 5" \
    "Закрыть это окно" \
    "Отмена" |
    wofi --dmenu --prompt "ОКНО · ДЕЙСТВИЯ" --width 370 --height 390 --location center --no-actions
)"
[[ -n "$choice" && "$choice" != "Отмена" ]] || exit 0
case "$choice" in
  "Закрыть это окно") hyprctl dispatch closewindow "address:$target" ;;
  "Переключить плавающий режим")
    hyprctl dispatch focuswindow "address:$target"
    hyprctl dispatch togglefloating ;;
  "Развернуть / восстановить")
    hyprctl dispatch focuswindow "address:$target"
    hyprctl dispatch fullscreen ;;
  "Закрепить окно на всех рабочих столах")
    hyprctl dispatch focuswindow "address:$target"
    hyprctl dispatch pin ;;
  "Переместить на рабочий стол 1") hyprctl dispatch movetoworkspace "1,address:$target" ;;
  "Переместить на рабочий стол 2") hyprctl dispatch movetoworkspace "2,address:$target" ;;
  "Переместить на рабочий стол 3") hyprctl dispatch movetoworkspace "3,address:$target" ;;
  "Переместить на рабочий стол 4") hyprctl dispatch movetoworkspace "4,address:$target" ;;
  "Переместить на рабочий стол 5") hyprctl dispatch movetoworkspace "5,address:$target" ;;
esac
