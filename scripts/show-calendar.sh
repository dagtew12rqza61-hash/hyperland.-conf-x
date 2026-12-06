#!/usr/bin/env bash
set -Eeuo pipefail
export LC_ALL="${LC_TIME:-ru_RU.UTF-8}"
if ! command -v wofi >/dev/null 2>&1; then
  notify-send "HYPR SIMPLE" "Для календаря нужен Wofi."
  exit 1
fi
if command -v cal >/dev/null 2>&1; then
  { date '+%B %Y'; printf '\n'; cal -3; } | wofi --dmenu --prompt "Календарь" --width 390 --height 280 --location center --no-actions
else
  date '+%A, %d %B %Y' | wofi --dmenu --prompt "Сегодня" --width 390 --height 100 --location center --no-actions
fi
